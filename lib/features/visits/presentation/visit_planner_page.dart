import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/auth_api.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../domain/farm_visit.dart';
import '../../farmers/presentation/farmer_visits_page.dart';
import 'day_visit_log.dart';
import 'plan_visit_page.dart';
import 'todays_visits_page.dart';
import 'visit_outcome_page.dart';
import 'visit_widgets.dart';

/// Week planner for a development agent's farm visits.
class VisitPlannerPage extends ConsumerStatefulWidget {
  const VisitPlannerPage({super.key});

  @override
  ConsumerState<VisitPlannerPage> createState() => _VisitPlannerPageState();
}

class _VisitPlannerPageState extends ConsumerState<VisitPlannerPage> {
  late DateTime _day = DateTime.now();
  bool _earliestFirst = true;
  bool _live = false;
  bool _loading = true;
  bool _showLog = true;
  String _daId = '';
  bool _namesLoaded = false;
  Map<String, String> _names = const <String, String>{};
  List<DaVisit> _monthVisits = const <DaVisit>[];
  List<DaVisit> _dayVisits = const <DaVisit>[];
  List<DaGathering> _gatherings = const <DaGathering>[];

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    String daId = account.daId;
    if (daId.isEmpty) {
      try {
        final DaAgent? profile = agentFromMe(
          (await AuthApi(ref.read(apiClientProvider)).agentProfile()).json,
        );
        daId = profile?.daId ?? '';
        if (daId.isNotEmpty) {
          await ref
              .read(accountStoreProvider)
              .save(account.copyWith(daId: daId));
        }
      } on Object {
        daId = '';
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _live = true;
      _daId = daId;
      _day = DateTime.now();
      _loading = true;
    });
    await _load(month: true, day: true);
  }

  Future<void> _load({required bool month, required bool day}) async {
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final ({String from, String to}) range = _monthRange(_day);
    final bool needNames = !_namesLoaded;
    try {
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        if (month)
          api.visitsAll(
            from: range.from,
            to: range.to,
            daId: _daId,
            limit: 500,
          ),
        if (day) api.visitsAll(date: formatIsoDate(_day), daId: _daId),
        if (day) api.gatherings(date: formatIsoDate(_day)),
        if (needNames) api.farmersAll(searchText: 'FR-', pageSize: 500),
      ]);
      if (!mounted) {
        return;
      }
      var index = 0;
      List<DaVisit> monthVisits = _monthVisits;
      List<DaVisit> dayVisits = _dayVisits;
      List<DaGathering> gatherings = _gatherings;
      Map<String, String> names = _names;
      var namesLoaded = _namesLoaded;
      if (month) {
        monthVisits = results[index].ok
            ? visitsFromResponse(results[index].json)
            : const <DaVisit>[];
        index += 1;
      }
      if (day) {
        dayVisits = results[index].ok
            ? visitsFromResponse(results[index].json)
            : const <DaVisit>[];
        index += 1;
        gatherings = results[index].ok
            ? gatheringsFromResponse(results[index].json)
            : const <DaGathering>[];
        index += 1;
      }
      if (needNames) {
        namesLoaded = true;
        names = results[index].ok
            ? _farmerNames(farmersFromResponse(results[index].json))
            : const <String, String>{};
      }
      monthVisits = await api.visitsWithKebeleNames(monthVisits);
      dayVisits = await api.visitsWithKebeleNames(dayVisits);
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _monthVisits = monthVisits;
        _dayVisits = dayVisits;
        _gatherings = gatherings;
        _namesLoaded = namesLoaded;
        _names = names;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    }
  }

  void _shift(int days) {
    final DateTime next = _day.add(Duration(days: days));
    final bool monthChanged =
        next.year != _day.year || next.month != _day.month;
    setState(() {
      _day = next;
      _gatherings = const <DaGathering>[];
      _showLog = true;
    });
    if (_live) {
      _load(month: monthChanged, day: true);
    }
  }

  void _select(DateTime day) {
    final bool monthChanged = day.year != _day.year || day.month != _day.month;
    setState(() {
      _day = day;
      _gatherings = const <DaGathering>[];
      _showLog = true;
    });
    if (_live) {
      _load(month: monthChanged, day: true);
    }
  }

  Future<void> _openOutcome(DaVisit? visit) async {
    if (!_live || visit == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const VisitOutcomePage()));
      return;
    }
    await _openOutcomeByName(visit.name);
  }

  Future<void> _openOutcomeByName(String name) async {
    if (name.trim().isEmpty) {
      return;
    }
    DaVisitDetail? detail;
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final ApiResult result = await api.visit(name);
      if (result.ok) {
        final DaVisitDetail? parsed = visitFromResponse(result.json);
        detail = parsed == null ? null : await api.detailWithKebeleName(parsed);
      }
    } on Object {
      detail = null;
    }
    if (!mounted || detail == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => VisitOutcomePage(detail: detail)),
    );
    if (mounted && _live) {
      await _load(month: true, day: true);
    }
  }

  bool _hasEntry(DateTime day) {
    final bool visit = _monthVisits.any(
      (DaVisit item) =>
          _onPlanner(item.physicalStatus) &&
          item.scheduledAt != null &&
          _sameDay(item.scheduledAt!, day),
    );
    if (visit) {
      return true;
    }
    return _gatherings.any(
      (DaGathering item) =>
          item.scheduledAt != null && _sameDay(item.scheduledAt!, day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final DateTime week = startOfWeek(_day);
    final String month = _monthLabel(Localizations.localeOf(context), _day);
    const List<FarmVisit> agenda = <FarmVisit>[];
    final List<DayLogEntry> log = _live
        ? _dayLog(_dayVisits, _gatherings, _names, _earliestFirst)
        : const <DayLogEntry>[];
    final bool showLog = _live && _showLog && log.isNotEmpty;
    final DaVisit? outcomeVisit = _live ? _inProgressVisit(_dayVisits) : null;
    final bool showOutcome = !_live || outcomeVisit != null;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.startFarmVisit,
            centerTitle: true,
            showReadScreen: false,
            spoken: <String>[
              l10n.startFarmVisit,
              l10n.visitPlanner,
              l10n.logVisitOutcome,
              l10n.planVisit,
              month,
              l10n.todaysVisits,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              key: const Key('visit-planner-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            SvgPicture.asset(
                              AppImages.calendar,
                              width: 32,
                              height: 32,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.visitPlanner,
                              style: AppText.listTitle.copyWith(fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            if (showOutcome) ...<Widget>[
                              Expanded(
                                child: VisitActionButton(
                                  label: l10n.logVisitOutcome,
                                  filled: false,
                                  onPressed: () => _openOutcome(outcomeVisit),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: VisitActionButton(
                                label: '+ ${l10n.planVisit}',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const PlanVisitPage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            _WeekShift(
                              key: const Key('visit-prev-week'),
                              icon: Icons.chevron_left,
                              onTap: () => _shift(-7),
                            ),
                            Text(
                              month,
                              style: AppText.listTitle.copyWith(fontSize: 16),
                            ),
                            _WeekShift(
                              key: const Key('visit-next-week'),
                              icon: Icons.chevron_right,
                              onTap: () => _shift(7),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.homeCardBorder,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            for (int index = 0; index < 7; index++)
                              Expanded(
                                child: _DayCell(
                                  letter: material.narrowWeekdays[index],
                                  date: week.add(Duration(days: index)),
                                  selected: _sameDay(
                                    week.add(Duration(days: index)),
                                    _day,
                                  ),
                                  marked: _hasEntry(
                                    week.add(Duration(days: index)),
                                  ),
                                  onTap: () =>
                                      _select(week.add(Duration(days: index))),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (!showLog)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              children: <Widget>[
                                SizedBox(
                                  width:
                                      VisitTimeRail.timeWidth +
                                      VisitTimeRail.gap,
                                  child: Text(
                                    l10n.visitTime,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    l10n.visitVisits,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: l10n.visitVisits,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _earliestFirst = !_earliestFirst,
                                    ),
                                    behavior: HitTestBehavior.opaque,
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: SvgPicture.asset(
                                        AppImages.sortIcon,
                                        width: 24,
                                        height: 24,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (!showLog) const SizedBox(height: 8),
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: ListShimmer(
                              key: Key('visit-planner-shimmer'),
                              rows: 3,
                            ),
                          )
                        else if (showLog)
                          DayVisitLog(
                            entries: log,
                            onOpenLog: (DayLogEntry entry) {
                              if (entry.canLogOutcome && entry.id.isNotEmpty) {
                                _openOutcomeByName(entry.id);
                                return;
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const FarmerVisitsPage(),
                                ),
                              );
                            },
                            onSort: () => setState(
                              () => _earliestFirst = !_earliestFirst,
                            ),
                          )
                        else if (agenda.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              l10n.visitNone,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          )
                        else
                          VisitTimeRail(
                            child: Column(
                              children: <Widget>[
                                for (final FarmVisit visit
                                    in agenda) ...<Widget>[
                                  _VisitRow(visit: visit, l10n: l10n),
                                  const SizedBox(height: 10),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _MenuCard(
                  asset: AppImages.todaysVisit,
                  title: l10n.todaysVisits,
                  subtitle: l10n.todaysVisitsHint,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TodaysVisitsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _monthLabel(Locale locale, DateTime day) {
  const List<String> english = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  const List<String> amharic = <String>[
    'ጃንዩወሪ',
    'ፌብሩወሪ',
    'ማርች',
    'ኤፕሪል',
    'ሜይ',
    'ጁን',
    'ጁላይ',
    'ኦገስት',
    'ሴፕቴምበር',
    'ኦክቶበር',
    'ኖቬምበር',
    'ዲሴምበር',
  ];
  final List<String> names = locale.languageCode == 'am' ? amharic : english;
  return '${names[day.month - 1]} ${day.year}';
}

class _WeekShift extends StatelessWidget {
  const _WeekShift({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, color: AppColors.body, size: 22),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.letter,
    required this.date,
    required this.selected,
    required this.onTap,
    this.marked = false,
  });

  final String letter;
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;
  final bool marked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${date.day}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: <Widget>[
            Text(
              letter,
              style: AppText.listSubtitle.copyWith(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.textPrimary : AppColors.body,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox.square(
              dimension: 36,
              child: DecoratedBox(
                decoration: selected
                    ? const BoxDecoration(
                        color: AppColors.confirmFill,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      )
                    : const BoxDecoration(),
                child: Center(
                  child: Text(
                    '${date.day}',
                    style: AppText.listTitle.copyWith(
                      color: selected
                          ? AppColors.onFilled
                          : AppColors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
            if (marked) ...<Widget>[
              const SizedBox(height: 4),
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: 5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

({String from, String to}) _monthRange(DateTime day) {
  final DateTime start = DateTime(day.year, day.month, 1);
  final DateTime end = DateTime(day.year, day.month + 1, 0);
  return (from: formatIsoDate(start), to: formatIsoDate(end));
}

String _displayName(DaVisit visit, Map<String, String> names) {
  if (_isPersonName(visit.farmerName, visit)) {
    return visit.farmerName;
  }
  for (final String key in <String>[visit.regId, visit.farmerId]) {
    final String known = names[key] ?? '';
    if (known.isNotEmpty) {
      return known;
    }
  }
  return visit.farmerLabel;
}

bool _isPersonName(String value, DaVisit visit) {
  if (value.isEmpty || value == visit.farmerId || value == visit.regId) {
    return false;
  }
  return !value.startsWith('FR-');
}

Map<String, String> _farmerNames(List<RegistryFarmer> farmers) {
  final Map<String, String> names = <String, String>{};
  for (final RegistryFarmer farmer in farmers) {
    final String name = farmer.name;
    if (name.isEmpty || name == farmer.regId || name == farmer.farmerId) {
      continue;
    }
    if (name.startsWith('FR-')) {
      continue;
    }
    if (farmer.regId.isNotEmpty) {
      names[farmer.regId] = name;
    }
    if (farmer.farmerId.isNotEmpty) {
      names[farmer.farmerId] = name;
    }
  }
  return names;
}

List<DayLogEntry> _dayLog(
  List<DaVisit> visits,
  List<DaGathering> gatherings,
  Map<String, String> names,
  bool earliestFirst,
) {
  final List<DayLogEntry> entries =
      <DayLogEntry>[
        for (final DaVisit visit in visits)
          if (_onPlanner(visit.physicalStatus))
            DayLogEntry(
              time: _clock(visit.scheduledAt),
              title: _displayName(visit, names),
              place: visit.kebele,
              kind: DayLogKind.visit,
              status: _logStatus(
                ui: visit.uiStatus,
                physical: visit.physicalStatus,
                planner: visit.plannerStatus,
              ),
              id: visit.name,
              canLogOutcome:
                  visit.physicalStatus.trim().toLowerCase() == 'in progress',
            ),
        for (final DaGathering gathering in gatherings)
          DayLogEntry(
            time: _clock(gathering.scheduledAt),
            title: gathering.label,
            place: gathering.place,
            kind: DayLogKind.gathering,
            status: _logStatus(
              ui: gathering.uiStatus,
              physical: gathering.physicalStatus,
              planner: gathering.plannerStatus,
            ),
            id: gathering.name,
          ),
      ]..sort((DayLogEntry a, DayLogEntry b) {
        final int order = a.time.compareTo(b.time);
        return earliestFirst ? order : -order;
      });
  return entries;
}

String _clock(DateTime? at) {
  if (at == null) {
    return '';
  }
  return '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
}

bool _onPlanner(String physical) {
  final String status = physical.trim().toLowerCase();
  return status != 'cancelled' &&
      status != 'rescheduled' &&
      status != 'superseded';
}

DaVisit? _inProgressVisit(List<DaVisit> visits) {
  for (final DaVisit visit in visits) {
    if (_onPlanner(visit.physicalStatus) &&
        visit.physicalStatus.trim().toLowerCase() == 'in progress' &&
        visit.name.trim().isNotEmpty) {
      return visit;
    }
  }
  return null;
}

DayLogStatus _logStatus({
  required String ui,
  required String physical,
  required String planner,
}) {
  final VisitStatus status = _entryStatus(
    ui: ui,
    physical: physical,
    planner: planner,
  );
  return switch (status) {
    VisitStatus.completed => DayLogStatus.completed,
    VisitStatus.dueToday => DayLogStatus.overdue,
    VisitStatus.scheduled => DayLogStatus.scheduled,
  };
}

VisitStatus _entryStatus({
  required String ui,
  required String physical,
  required String planner,
}) {
  ui = ui.toLowerCase();
  physical = physical.toLowerCase();
  planner = planner.toLowerCase();
  if (ui.contains('complete') ||
      physical.contains('complete') ||
      planner == 'completed') {
    return VisitStatus.completed;
  }
  if (planner == 'overdue' || physical.contains('progress')) {
    return VisitStatus.dueToday;
  }
  return VisitStatus.scheduled;
}

class _VisitRow extends StatelessWidget {
  const _VisitRow({required this.visit, required this.l10n, this.onTap});

  final FarmVisit visit;
  final AppLocalizations l10n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool scheduled = visit.status == VisitStatus.scheduled;
    final bool completed = visit.status == VisitStatus.completed;
    final Color fill = scheduled
        ? AppColors.visitGreen
        : completed
        ? AppColors.greenBackground
        : AppColors.surface;
    final Color name = switch (visit.status) {
      VisitStatus.scheduled => AppColors.onFilled,
      VisitStatus.dueToday => AppColors.textPrimary,
      VisitStatus.completed => AppColors.visitGreen,
    };
    final Color place = scheduled ? AppColors.onFilled : AppColors.body;
    final String badge = switch (visit.status) {
      VisitStatus.scheduled => l10n.visitScheduled,
      VisitStatus.dueToday => l10n.visitDueToday,
      VisitStatus.completed => l10n.visitCompleted,
    };
    final Color badgeInk = scheduled || completed
        ? AppColors.visitGreen
        : AppColors.visitDue;
    final Color badgeFill = scheduled || completed
        ? AppColors.greenBackground
        : AppColors.surface;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: VisitTimeRail.timeWidth,
            child: Text(
              visit.time,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: VisitTimeRail.gap),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                border: scheduled
                    ? null
                    : Border.all(color: AppColors.homeCardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            visit.farmer,
                            style: AppText.listTitle.copyWith(
                              color: name,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              SvgPicture.asset(
                                AppImages.locationBlack,
                                width: 12,
                                height: 12,
                                colorFilter: ColorFilter.mode(
                                  place,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  visit.place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.listSubtitle.copyWith(
                                    color: place,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: badgeFill,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(
                          color: scheduled
                              ? AppColors.greenBackground
                              : badgeInk,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          badge,
                          style: AppText.listTitle.copyWith(
                            color: badgeInk,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String asset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: visitCardDecoration(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                SvgPicture.asset(asset, width: 32, height: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppText.listSubtitle.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.body,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
