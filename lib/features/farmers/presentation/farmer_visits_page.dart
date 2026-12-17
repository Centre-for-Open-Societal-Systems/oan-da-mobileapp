import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/plan_visit_page.dart';
import '../../visits/presentation/visit_upload_evidence_page.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'cancel_visit_page.dart';
import 'farmers_widgets.dart';
import 'visit_filters_dialog.dart';
import '../../visits/presentation/visit_outcome_page.dart';
import 'reschedule_visit_page.dart';
import 'start_visit_page.dart';

const String _farmerId = '441863fc-7a09-48a4-aaf5-c11a3c483871';
const String _farmerIdShort = '441863fc-7a09-48a4-aaf5';
const String _visitName = 'DA-VIS-2026-0000145';

/// Visits arranged with farmers in the agent's scope.
class FarmerVisitsPage extends ConsumerStatefulWidget {
  const FarmerVisitsPage({super.key});

  @override
  ConsumerState<FarmerVisitsPage> createState() => _FarmerVisitsPageState();
}

class _FarmerVisitsPageState extends ConsumerState<FarmerVisitsPage> {
  final TextEditingController _search = TextEditingController();
  int? _open = 0;
  bool _checked = false;
  bool _live = false;
  bool _loading = false;
  bool _today = true;
  String? _error;
  DateTime? _filterDay;
  String? _openId;
  VisitFilters _filters = const VisitFilters();
  List<DaVisit> _rows = const <DaVisit>[];

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _prepare() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    if (account == null || account.token.isEmpty) {
      setState(() => _checked = true);
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _checked = true);
      }
      return;
    }
    setState(() {
      _checked = true;
      _live = true;
      _loading = true;
    });
    await _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final bool ranged = _filters.from != null || _filters.to != null;
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .visits(
            date: !ranged && _today ? formatIsoDate(DateTime.now()) : null,
            from: _filters.from == null ? null : formatIsoDate(_filters.from!),
            to: _filters.to == null ? null : formatIsoDate(_filters.to!),
            limit: !ranged && _today ? null : 500,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        if (result.ok) {
          _rows = visitsFromResponse(result.json);
        } else {
          _rows = const <DaVisit>[];
          _error = result.message;
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _rows = const <DaVisit>[];
        _error = null;
      });
    }
  }

  Future<void> _uploadEvidence() async {
    final String? saved = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const VisitUploadEvidencePage(),
      ),
    );
    if (!mounted || saved == null || saved.isEmpty) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved)));
  }

  List<Widget> _headerActions(
    AppLocalizations l10n, {
    required VoidCallback onPlan,
  }) {
    return <Widget>[
      Row(
        children: <Widget>[
          Expanded(
            child: _UploadEvidenceButton(
              label: l10n.visitsUploadEvidence,
              onPressed: _uploadEvidence,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(label: '+ ${l10n.planVisit}', onPressed: onPlan),
          ),
        ],
      ),
    ];
  }

  Future<void> _after(Object? result, {bool allDates = false}) async {
    if (!mounted || result == null) {
      return;
    }
    if (result is String && result.isNotEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result)));
    }
    if (allDates) {
      setState(() => _today = false);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(
              title: AppLocalizations.of(context).visitVisits,
              showReadScreen: false,
            ),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
      );
    }
    if (_live) {
      return _liveBody(context);
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<_ScopedVisit> visits = <_ScopedVisit>[
      for (final _ScopedVisit visit in _visits(l10n))
        if (query.isEmpty ||
            visit.name.toLowerCase().contains(query) ||
            visit.farmerId.toLowerCase().contains(query))
          visit,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.visitVisits, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('farmer-visits-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                ..._headerActions(
                  l10n,
                  onPlan: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PlanVisitPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersPlannedWeek,
                        value: '4',
                        color: const Color(0xFFC2410C),
                        icon: Icons.calendar_today_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersCompleted,
                        value: '1',
                        color: AppColors.primary,
                        icon: Icons.access_time,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersMissed,
                        value: '1',
                        color: AppColors.priceDown,
                        icon: Icons.warning_amber_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersOnTime,
                        value: '71%',
                        color: const Color(0xFF7C3AED),
                        icon: Icons.trending_up,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FarmerSearchBar(
                  controller: _search,
                  hint: l10n.farmersSearchHint,
                  onChanged: (_) => setState(() {}),
                  onFilter: _openFilters,
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < visits.length; index++) ...<Widget>[
                  _VisitCard(
                    visit: visits[index],
                    open: _open == index,
                    onToggle: () =>
                        setState(() => _open = _open == index ? null : index),
                    l10n: l10n,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _liveBody(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<DaVisit> shown = <DaVisit>[
      for (final DaVisit visit in _rows)
        if (_listed(visit, query)) visit,
    ];
    final _VisitTotals totals = _totals(_rows);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.visitVisits, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('farmer-visits-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                ..._headerActions(
                  l10n,
                  onPlan: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PlanVisitPage(loadFarmers: true),
                      ),
                    );
                    if (mounted) {
                      await _load();
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersPlannedWeek,
                        value: '${totals.planned}',
                        color: const Color(0xFFC2410C),
                        icon: Icons.calendar_today_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersCompleted,
                        value: '${totals.completed}',
                        color: AppColors.primary,
                        icon: Icons.access_time,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersMissed,
                        value: '${totals.missed}',
                        color: AppColors.priceDown,
                        icon: Icons.warning_amber_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FarmerStatCard(
                        label: l10n.farmersOnTime,
                        value: totals.onTime,
                        color: const Color(0xFF7C3AED),
                        icon: Icons.trending_up,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FarmerSearchBar(
                  controller: _search,
                  hint: l10n.farmersSearchHint,
                  onChanged: (_) => setState(() {}),
                  onFilter: _openFilters,
                ),
                const SizedBox(height: 12),
                _DateTabs(
                  today: l10n.visitsToday,
                  all: l10n.visitsAllDates,
                  todaySelected: _today,
                  onToday: () {
                    final bool ranged =
                        _filters.from != null || _filters.to != null;
                    if (_today && !ranged) {
                      return;
                    }
                    setState(() {
                      _today = true;
                      _filterDay = null;
                      _filters = _filters.withoutDates();
                    });
                    _load();
                  },
                  onAll: () {
                    final bool ranged =
                        _filters.from != null || _filters.to != null;
                    if (!_today && !ranged) {
                      return;
                    }
                    setState(() {
                      _today = false;
                      _filters = _filters.withoutDates();
                    });
                    _load();
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.farmersVisitsTotal(_rows.length),
                        style: AppText.listTitle.copyWith(fontSize: 16),
                      ),
                    ),
                    if (!_today)
                      _DateChip(
                        label: _filterDay == null
                            ? l10n.farmersAnyDate
                            : _dayLabel(_filterDay!),
                        onTap: _pickFilter,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  Text(_error!, style: AppText.listSubtitle)
                else if (shown.isEmpty)
                  Text(l10n.visitsEmpty, style: AppText.listSubtitle)
                else
                  for (final DaVisit visit in shown) ...<Widget>[
                    _LiveVisitCard(
                      visit: visit,
                      open: _openId == visit.name,
                      l10n: l10n,
                      onToggle: () => setState(() {
                        _openId = _openId == visit.name ? null : visit.name;
                      }),
                      onView: () => _view(visit),
                      onStart: () => _start(visit),
                      onOutcome: () => _outcome(visit),
                      onCancel: () => _cancel(visit),
                      onReschedule: () => _reschedule(visit),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _listed(DaVisit visit, String query) {
    if (!visitPassesFilters(visit, _filters)) {
      return false;
    }
    if (_filterDay != null && !_today) {
      final DateTime? at = visit.scheduledAt;
      if (at == null ||
          at.year != _filterDay!.year ||
          at.month != _filterDay!.month ||
          at.day != _filterDay!.day) {
        return false;
      }
    }
    if (query.isEmpty) {
      return true;
    }
    return <String>[
      visit.farmerName,
      visit.farmerId,
      visit.name,
      visit.purpose,
      visit.kebele,
      visit.physicalStatus,
    ].join(' ').toLowerCase().contains(query);
  }

  List<String> _choices(String Function(DaVisit visit) read) {
    final List<String> values = <String>[];
    for (final DaVisit visit in _rows) {
      final String text = read(visit).trim();
      if (text.isNotEmpty && !values.contains(text)) {
        values.add(text);
      }
    }
    return values;
  }

  Future<void> _openFilters() async {
    final VisitFilters? chosen = await showVisitFiltersDialog(
      context,
      initial: _filters,
      kebeles: _choices((DaVisit visit) => visit.kebele),
      crops: _choices((DaVisit visit) => visit.crop),
    );
    if (!mounted || chosen == null) {
      return;
    }
    final bool datesChanged =
        chosen.from != _filters.from || chosen.to != _filters.to;
    setState(() {
      _filters = chosen;
      if (chosen.from != null || chosen.to != null) {
        _today = false;
      }
    });
    if (datesChanged) {
      await _load();
    }
  }

  Future<void> _pickFilter() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _filterDay ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _filterDay = picked);
    }
  }

  Future<void> _view(DaVisit visit) async {
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .visit(visit.name);
    if (!mounted) {
      return;
    }
    final DaVisitDetail? detail = result.ok
        ? visitFromResponse(result.json)
        : null;
    if (detail == null) {
      final String message = result.message ?? '';
      if (message.isNotEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return _VisitDetailsDialog(detail: detail, l10n: l10n);
      },
    );
  }

  Future<void> _start(DaVisit visit) async {
    final Object? result = await Navigator.of(context).push(
      MaterialPageRoute<Object>(
        builder: (_) => StartVisitPage(
          farmerId: visit.farmerId,
          visitName: visit.name,
          purpose: visit.purpose,
          post: true,
        ),
      ),
    );
    await _after(result);
  }

  Future<void> _outcome(DaVisit visit) async {
    DaVisitDetail? detail;
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .visit(visit.name);
      if (result.ok) {
        detail = visitFromResponse(result.json);
      }
    } on Object {
      detail = null;
    }
    if (!mounted) {
      return;
    }
    final Object? result = await Navigator.of(context).push(
      MaterialPageRoute<Object>(
        builder: (_) => VisitOutcomePage(detail: detail),
      ),
    );
    await _after(result);
  }

  Future<void> _cancel(DaVisit visit) async {
    final Object? result = await Navigator.of(context).push(
      MaterialPageRoute<Object>(
        builder: (_) => CancelVisitPage(visitId: visit.name),
      ),
    );
    await _after(result);
  }

  Future<void> _reschedule(DaVisit visit) async {
    final Object? result = await Navigator.of(context).push(
      MaterialPageRoute<Object>(
        builder: (_) => RescheduleVisitPage(
          name: visit.farmerId,
          farmerId: visit.farmerId,
          visitName: visit.name,
          live: true,
        ),
      ),
    );
    await _after(result, allDates: true);
  }
}

List<_ScopedVisit> _visits(AppLocalizations l10n) {
  return <_ScopedVisit>[
    _ScopedVisit(
      name: l10n.planFarmerName,
      farmerId: _farmerId,
      shortId: _farmerIdShort,
      purpose: l10n.planPurposeValue,
      planned: true,
    ),
    _ScopedVisit(
      name: l10n.planFarmerName,
      farmerId: _farmerId,
      shortId: _farmerIdShort,
      purpose: l10n.planPurposeValue,
      planned: true,
    ),
    _ScopedVisit(
      name: l10n.planFarmerName,
      farmerId: _farmerId,
      shortId: _farmerIdShort,
      purpose: l10n.planPurposeValue,
      planned: false,
    ),
  ];
}

class _UploadEvidenceButton extends StatelessWidget {
  const _UploadEvidenceButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final bool dark = AppTone.isDark;
    final Color ink = dark ? AppColors.darkPositive : AppColors.primary;
    return Material(
      color: dark ? AppColors.darkCard : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: ink),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: SizedBox(
          height: AppButton.height,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.file_upload_outlined, color: ink, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopedVisit {
  const _ScopedVisit({
    required this.name,
    required this.farmerId,
    required this.shortId,
    required this.purpose,
    required this.planned,
  });

  final String name;
  final String farmerId;
  final String shortId;
  final String purpose;
  final bool planned;

  String get initials {
    final List<String> parts = name
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .toList();
    return parts.map((String part) => part[0].toUpperCase()).join();
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.open,
    required this.onToggle,
    required this.l10n,
  });

  final _ScopedVisit visit;
  final bool open;
  final VoidCallback onToggle;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool planned = visit.planned;
    final Color badge = planned ? const Color(0xFF1D4ED8) : AppColors.priceDown;
    final Color badgeFill = planned
        ? const Color(0xFFDBEAFE)
        : AppColors.surface;
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.creditFill,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: Text(
                        visit.initials,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        visit.name,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      Text(
                        visit.shortId,
                        style: AppText.listSubtitle.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: badgeFill,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: badge),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      planned ? l10n.farmersPlanned : l10n.farmersCancelled,
                      style: AppText.listTitle.copyWith(
                        fontSize: 12,
                        color: badge,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                  ),
                ),
              ],
            ),
            if (open) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 88,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.farmersVisitClock,
                          style: AppText.listTitle.copyWith(fontSize: 14),
                        ),
                        Text(
                          l10n.farmersVisitWhen,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      visit.purpose,
                      textAlign: TextAlign.right,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        color: AppTone.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  _TextAction(label: l10n.visitView, color: AppColors.primary),
                  const SizedBox(width: 16),
                  _TextAction(
                    label: l10n.visitsCancel,
                    color: AppColors.priceDown,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const CancelVisitPage(visitId: _visitName),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              VisitActionButton(
                label: l10n.visitsStart,
                icon: Icons.play_arrow,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StartVisitPage(
                        farmerId: visit.farmerId,
                        visitName: _visitName,
                        purpose: visit.purpose,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              VisitActionButton(
                label: l10n.visitsReschedule,
                icon: Icons.calendar_today_outlined,
                filled: false,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RescheduleVisitPage(
                        name: visit.name,
                        farmerId: visit.farmerId,
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.color, this.onTap});

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(
        label,
        style: AppText.listTitle.copyWith(fontSize: 14, color: color),
      ),
    );
  }
}

String _visitInitials(String title) {
  final List<String> parts = title
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .take(2)
      .toList();
  if (parts.length >= 2) {
    return parts.map((String part) => part[0].toUpperCase()).join();
  }
  final String letters = title.replaceAll(RegExp(r'[^A-Za-z]'), '');
  if (letters.isEmpty) {
    return '';
  }
  return letters.substring(0, letters.length >= 2 ? 2 : 1).toUpperCase();
}

enum _Kind { planned, progress, missed, completed, cancelled }

_Kind _kind(DaVisit visit) {
  final String status =
      '${visit.physicalStatus} ${visit.uiStatus} ${visit.plannerStatus}'
          .toLowerCase();
  if (status.contains('cancel')) {
    return _Kind.cancelled;
  }
  if (status.contains('complete')) {
    return _Kind.completed;
  }
  if (status.contains('miss') || status.contains('reschedul')) {
    return _Kind.missed;
  }
  if (status.contains('progress')) {
    return _Kind.progress;
  }
  return _Kind.planned;
}

class _VisitTotals {
  const _VisitTotals({
    required this.planned,
    required this.completed,
    required this.missed,
    required this.onTime,
  });

  final int planned;
  final int completed;
  final int missed;
  final String onTime;
}

_VisitTotals _totals(List<DaVisit> visits) {
  final DateTime now = DateTime.now();
  final DateTime start = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(Duration(days: now.weekday - 1));
  final DateTime end = start.add(const Duration(days: 7));
  var planned = 0;
  var completed = 0;
  var missed = 0;
  for (final DaVisit visit in visits) {
    switch (_kind(visit)) {
      case _Kind.completed:
        completed += 1;
        break;
      case _Kind.missed:
        missed += 1;
        break;
      case _Kind.planned:
        final DateTime? at = visit.scheduledAt;
        if (at != null) {
          final DateTime day = DateTime(at.year, at.month, at.day);
          if (!day.isBefore(start) && day.isBefore(end)) {
            planned += 1;
          }
        }
        break;
      case _Kind.progress:
      case _Kind.cancelled:
        break;
    }
  }
  return _VisitTotals(
    planned: planned,
    completed: completed,
    missed: missed,
    onTime: '—',
  );
}

class _DateTabs extends StatelessWidget {
  const _DateTabs({
    required this.today,
    required this.all,
    required this.todaySelected,
    required this.onToday,
    required this.onAll,
  });

  final String today;
  final String all;
  final bool todaySelected;
  final VoidCallback onToday;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _Tab(
            key: const Key('visits-today'),
            label: today,
            selected: todaySelected,
            onTap: onToday,
          ),
        ),
        Expanded(
          child: _Tab(
            key: const Key('visits-all-dates'),
            label: all,
            selected: !todaySelected,
            onTap: onAll,
          ),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? AppColors.creditFill : AppColors.surface,
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
              width: selected ? 3 : 1,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.listTitle.copyWith(
              color: selected ? AppColors.primary : AppColors.body,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 6),
              Text(label, style: AppText.listTitle.copyWith(fontSize: 13)),
              const Icon(Icons.expand_more, color: AppColors.body),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveVisitCard extends StatelessWidget {
  const _LiveVisitCard({
    required this.visit,
    required this.open,
    required this.l10n,
    required this.onToggle,
    required this.onView,
    required this.onStart,
    required this.onOutcome,
    required this.onCancel,
    required this.onReschedule,
  });

  final DaVisit visit;
  final bool open;
  final AppLocalizations l10n;
  final VoidCallback onToggle;
  final VoidCallback onView;
  final VoidCallback onStart;
  final VoidCallback onOutcome;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final _Kind kind = _kind(visit);
    final (Color badge, Color fill, String label) = switch (kind) {
      _Kind.cancelled => (
        AppColors.priceDown,
        AppColors.surface,
        l10n.farmersCancelled,
      ),
      _Kind.completed => (
        AppColors.primary,
        AppColors.creditFill,
        l10n.farmersCompleted,
      ),
      _Kind.missed => (
        AppColors.priceDown,
        AppColors.surface,
        l10n.farmersMissedStatus,
      ),
      _Kind.progress => (
        const Color(0xFF1D4ED8),
        const Color(0xFFDBEAFE),
        l10n.farmersInProgress,
      ),
      _Kind.planned => (
        const Color(0xFF1D4ED8),
        const Color(0xFFDBEAFE),
        l10n.farmersPlanned,
      ),
    };
    final DateTime? at = visit.scheduledAt;
    final String title = visit.farmerName.isNotEmpty
        ? visit.farmerName
        : visit.farmerId;
    final String subtitle = visit.farmerName.isEmpty
        ? visit.name
        : <String>[
            visit.farmerId,
            visit.name,
          ].where((String part) => part.isNotEmpty).join(' · ');
    final String initials = _visitInitials(title);
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.creditFill,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: Text(
                        initials,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listSubtitle.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: badge),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      label,
                      style: AppText.listTitle.copyWith(
                        fontSize: 12,
                        color: badge,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  key: Key('visit-expand-${visit.name}'),
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                  ),
                ),
              ],
            ),
            if (open) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 96,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          at == null ? '' : _clock(at),
                          style: AppText.listTitle.copyWith(fontSize: 14),
                        ),
                        Text(
                          at == null ? '' : _monthDay(at),
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      visit.purpose,
                      textAlign: TextAlign.right,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        color: AppTone.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (kind == _Kind.progress)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: VisitActionButton(
                        label: l10n.farmersLogOutcome,
                        icon: Icons.edit_outlined,
                        onPressed: onOutcome,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: VisitActionButton(
                        label: l10n.visitView,
                        icon: Icons.visibility_outlined,
                        filled: false,
                        onPressed: onView,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TextAction(
                        label: l10n.visitsCancel,
                        color: AppColors.priceDown,
                        onTap: onCancel,
                      ),
                    ),
                  ],
                )
              else ...<Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    _TextAction(
                      label: l10n.visitView,
                      color: AppColors.primary,
                      onTap: onView,
                    ),
                    if (kind == _Kind.planned) ...<Widget>[
                      const SizedBox(width: 16),
                      _TextAction(
                        label: l10n.visitsCancel,
                        color: AppColors.priceDown,
                        onTap: onCancel,
                      ),
                    ],
                  ],
                ),
                if (kind == _Kind.planned) ...<Widget>[
                  const SizedBox(height: 8),
                  VisitActionButton(
                    label: l10n.visitsStart,
                    icon: Icons.play_arrow,
                    onPressed: onStart,
                  ),
                  const SizedBox(height: 8),
                  VisitActionButton(
                    label: l10n.visitsReschedule,
                    icon: Icons.calendar_today_outlined,
                    filled: false,
                    onPressed: onReschedule,
                  ),
                ],
                if (kind == _Kind.missed) ...<Widget>[
                  const SizedBox(height: 8),
                  VisitActionButton(
                    label: l10n.visitsReschedule,
                    icon: Icons.calendar_today_outlined,
                    filled: false,
                    onPressed: onReschedule,
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _VisitDetailsDialog extends StatelessWidget {
  const _VisitDetailsDialog({required this.detail, required this.l10n});

  final DaVisitDetail detail;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String status = _detailStatus(detail, l10n);
    final bool missed = status == l10n.farmersMissedStatus;
    final Color badge = missed || status == l10n.farmersCancelled
        ? AppColors.priceDown
        : const Color(0xFF1D4ED8);
    final DateTime? at = detail.scheduledAt;
    final bool geo =
        detail.latitude != null &&
        detail.longitude != null &&
        (detail.latitude != 0 || detail.longitude != 0);
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: <Widget>[
            Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    l10n.visitDetailsTitle,
                    style: AppText.section.copyWith(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: badge),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(
                      status,
                      style: AppText.listTitle.copyWith(
                        fontSize: 12,
                        color: badge,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: const SizedBox.square(
                    dimension: 32,
                    child: Icon(Icons.close, size: 20),
                  ),
                ),
              ],
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.statusFill,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.creditFill,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 40,
                        child: Center(
                          child: Text(
                            detail.farmerId.isEmpty
                                ? ''
                                : detail.farmerId[0].toUpperCase(),
                            style: AppText.listTitle.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            detail.farmerId,
                            style: AppText.listTitle.copyWith(fontSize: 15),
                          ),
                          Text(
                            l10n.visitFarmerPlace(detail.kebele),
                            style: AppText.listSubtitle.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.visitInformation, style: AppText.section),
            _InfoLine(label: l10n.visitAgent, value: detail.daId),
            _InfoLine(label: l10n.visitPurpose, value: detail.purpose),
            _InfoLine(
              label: l10n.visitWhen,
              value: at == null ? '—' : '${_monthDay(at)}, ${_clock(at)}',
              emphasis: true,
            ),
            _InfoLine(
              label: l10n.visitPlot,
              value: detail.plotRef.isEmpty ? '—' : detail.plotRef,
            ),
            _InfoLine(label: l10n.farmerProfileKebele, value: detail.kebele),
            _InfoLine(
              label: l10n.visitDuration,
              value: l10n.visitMinutes(detail.durationMin),
              emphasis: true,
            ),
            const SizedBox(height: 8),
            Text(l10n.visitTimeline, style: AppText.section),
            for (final VisitEvent event in detail.timeline)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.circle,
                        size: 10,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(event.label, style: AppText.listTitle),
                          if (event.by.isNotEmpty)
                            Text(
                              event.by,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      _eventWhen(event.when),
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            if (geo) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                l10n.visitGeoTag(
                  detail.latitude!.toStringAsFixed(4),
                  detail.longitude!.toStringAsFixed(4),
                ),
                style: AppText.listTitle.copyWith(color: AppColors.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppText.listTitle.copyWith(
                fontSize: 13,
                color: emphasis ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _detailStatus(DaVisitDetail detail, AppLocalizations l10n) {
  final String status =
      '${detail.uiStatus} ${detail.physicalStatus} ${detail.plannerStatus}'
          .toLowerCase();
  if (status.contains('miss')) {
    return l10n.farmersMissedStatus;
  }
  if (status.contains('cancel')) {
    return l10n.farmersCancelled;
  }
  if (status.contains('complete')) {
    return l10n.farmersCompleted;
  }
  if (status.contains('progress')) {
    return l10n.farmersInProgress;
  }
  if (detail.uiStatus.isNotEmpty) {
    return detail.uiStatus;
  }
  return l10n.farmersPlanned;
}

const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _clock(DateTime at) {
  return '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
}

String _monthDay(DateTime at) {
  return '${_months[at.month - 1]} ${at.day}, ${at.year}';
}

String _dayLabel(DateTime at) {
  return '${at.day} ${_months[at.month - 1]} ${at.year}';
}

String _eventWhen(String raw) {
  final DateTime? at = DateTime.tryParse(raw);
  if (at == null) {
    return raw;
  }
  return '${at.day} ${_months[at.month - 1]}, ${_clock(at)}';
}
