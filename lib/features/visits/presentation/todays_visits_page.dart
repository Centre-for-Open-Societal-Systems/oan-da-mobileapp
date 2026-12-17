import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import 'visit_outcome_page.dart';
import 'visit_widgets.dart';

/// Opens the visit coordinate in Google Maps.
Future<void> openVisitInMaps(double latitude, double longitude) {
  final Uri uri = Uri.https('www.google.com', '/maps/search/', <String, String>{
    'api': '1',
    'query': '$latitude,$longitude',
  });
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Visits arranged for today, opened from Today's Visits.
class TodaysVisitsPage extends ConsumerStatefulWidget {
  const TodaysVisitsPage({super.key, this.openMaps});

  final Future<void> Function(double latitude, double longitude)? openMaps;

  @override
  ConsumerState<TodaysVisitsPage> createState() => _TodaysVisitsPageState();
}

class _TodaysVisitsPageState extends ConsumerState<TodaysVisitsPage> {
  bool? _live;
  List<DaVisit> _visits = const <DaVisit>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    if (account == null ||
        account.token.isEmpty ||
        !await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _live = false);
      }
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .visits(date: formatIsoDate(DateTime.now()));
      if (!mounted) {
        return;
      }
      if (result.ok) {
        setState(() {
          _visits = visitsFromResponse(result.json);
          _live = true;
        });
        return;
      }
    } on Object {
      // The sample list stays when today's visits cannot be loaded.
    }
    if (mounted) {
      setState(() => _live = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool live = _live ?? false;
    final String arranged = live
        ? l10n.todaysVisitsFor(_arrangedDay(DateTime.now()))
        : l10n.todaysVisitsArranged;
    final List<_ArrangedVisit> visits = <_ArrangedVisit>[
      _ArrangedVisit(
        initials: 'LG',
        name: l10n.planFarmerName,
        arrival: l10n.plannedArrival('08:30'),
        status: l10n.confirmedMorning,
        completed: l10n.visitCompletedLabel,
      ),
      _ArrangedVisit(
        initials: 'BR',
        name: l10n.farmerBontu,
        arrival: l10n.plannedArrival('10:00'),
        status: l10n.tentativeSms,
        tentative: true,
      ),
      _ArrangedVisit(
        initials: 'CD',
        name: l10n.farmerChaltu,
        arrival: l10n.plannedArrival('13:30'),
        status: l10n.confirmedAfternoon,
      ),
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.todaysVisitsScreen,
            centerTitle: true,
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('todays-visits-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: 40,
                                child: Icon(
                                  Icons.place_outlined,
                                  color: AppColors.onFilled,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.todaysVisitsScreen,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    arranged,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        VisitActionButton(
                          label: l10n.viewVisitLocations,
                          icon: Icons.qr_code_scanner,
                          onPressed: () => live
                              ? showTodayLocations(
                                  context,
                                  _visits,
                                  openMaps: widget.openMaps ?? openVisitInMaps,
                                )
                              : showVisitLocationsSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.creditFill,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.visitsArrangeNote,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (live)
                  for (
                    int index = 0;
                    index < _visits.length;
                    index++
                  ) ...<Widget>[
                    _RegistryVisit(number: index + 1, visit: _visits[index]),
                    const SizedBox(height: 10),
                  ]
                else ...<Widget>[
                  for (final _ArrangedVisit visit in visits) ...<Widget>[
                    _VisitCard(visit: visit),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 8),
                  VisitActionButton(
                    label: l10n.startVisitFarmer,
                    icon: Icons.play_arrow_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const VisitOutcomePage(),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrangedVisit {
  const _ArrangedVisit({
    required this.initials,
    required this.name,
    required this.arrival,
    required this.status,
    this.completed,
    this.tentative = false,
  });

  final String initials;
  final String name;
  final String arrival;
  final String status;
  final String? completed;
  final bool tentative;
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit});

  final _ArrangedVisit visit;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = visit.tentative
        ? AppColors.warningText
        : AppColors.primary;
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.buttonBorder),
                ),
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
                  const SizedBox(height: 2),
                  Text(
                    visit.arrival,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  _StatusChip(label: visit.status, color: statusColor),
                  if (visit.completed != null) ...<Widget>[
                    const SizedBox(height: 6),
                    _StatusChip(
                      label: visit.completed!,
                      color: AppColors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool alert = color == AppColors.warningText;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: alert ? AppColors.warningFill : AppColors.creditFill,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          textAlign: TextAlign.right,
          style: AppText.listTitle.copyWith(fontSize: 11, color: color),
        ),
      ),
    );
  }
}

class _RegistryVisit extends StatelessWidget {
  const _RegistryVisit({required this.number, required this.visit});

  final int number;
  final DaVisit visit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String clock = _visitClock(visit.scheduledAt);
    final bool done = _visitDone(visit);
    final String confirmation = visit.confirmation.trim().toLowerCase();
    final String status = done
        ? l10n.visitCompletedLabel
        : (confirmation.isEmpty || confirmation == 'unknown'
              ? l10n.visitsNotConfirmed
              : visit.confirmation);
    final Color statusColor = done
        ? AppColors.primary
        : const Color(0xFFC2410C);
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: <Widget>[
            _NumberBadge(number: number),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    visit.farmerLabel,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  if (clock.isNotEmpty)
                    Text(
                      l10n.plannedArrival(clock),
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: _OutlineChip(label: status, color: statusColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 32,
        child: Center(
          child: Text(
            '$number',
            style: AppText.listTitle.copyWith(
              color: AppColors.onFilled,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineChip extends StatelessWidget {
  const _OutlineChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: color),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          textAlign: TextAlign.right,
          style: AppText.listTitle.copyWith(fontSize: 11, color: color),
        ),
      ),
    );
  }
}

/// Locations for the visits loaded for today. Open in maps leaves the app.
Future<void> showTodayLocations(
  BuildContext context,
  List<DaVisit> visits, {
  required Future<void> Function(double latitude, double longitude) openMaps,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final String day = _arrangedDay(DateTime.now());
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.screenBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext sheetContext) {
      final double height = MediaQuery.sizeOf(sheetContext).height * 0.8;
      return SafeArea(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.todaysVisitLocations,
                        style: AppText.listTitle.copyWith(fontSize: 18),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  l10n.todaysVisitOrder(visits.length, day),
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: <Widget>[
                      for (
                        int index = 0;
                        index < visits.length;
                        index++
                      ) ...<Widget>[
                        _MapStop(
                          number: index + 1,
                          visit: visits[index],
                          mapsLabel: l10n.openInMaps,
                          onMaps: () {
                            final DaVisit visit = visits[index];
                            openMaps(visit.latitude ?? 0, visit.longitude ?? 0);
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(l10n.close),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _MapStop extends StatelessWidget {
  const _MapStop({
    required this.number,
    required this.visit,
    required this.mapsLabel,
    required this.onMaps,
  });

  final int number;
  final DaVisit visit;
  final String mapsLabel;
  final VoidCallback onMaps;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String clock = _visitClock(visit.scheduledAt);
    final String arrival = clock.isEmpty ? '' : l10n.plannedArrival(clock);
    final String place = visit.kebele.isEmpty
        ? ''
        : l10n.placeKebele(visit.kebele);
    final String detail = <String>[
      arrival,
      place,
    ].where((String part) => part.isNotEmpty).join(' · ');
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _NumberBadge(number: number),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    visit.farmerLabel,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  if (detail.isNotEmpty)
                    Text(
                      detail,
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                  Text(
                    _coordinates(visit.latitude, visit.longitude),
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            VisitPill(
              label: mapsLabel,
              icon: Icons.place_outlined,
              onTap: onMaps,
            ),
          ],
        ),
      ),
    );
  }
}

/// Numbered stops for the day's visits. Open in maps stays on this sheet.
Future<void> showVisitLocationsSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.screenBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (var index = 0; index < 3; index++) ...<Widget>[
                _LocationRow(
                  number: index + 1,
                  name: l10n.planFarmerName,
                  place: l10n.visitPlaceBako,
                  mapsLabel: l10n.openInMaps,
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
              VisitActionButton(
                label: l10n.doneAction,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.number,
    required this.name,
    required this.place,
    required this.mapsLabel,
  });

  final int number;
  final String name;
  final String place;
  final String mapsLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.greenBackground,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 36,
                child: Center(
                  child: Text(
                    '$number',
                    style: AppText.listTitle.copyWith(fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name, style: AppText.listTitle.copyWith(fontSize: 15)),
                  Text(
                    place,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            VisitPill(
              label: mapsLabel,
              icon: Icons.place_outlined,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

String _arrangedDay(DateTime day) {
  const List<String> weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  const List<String> months = <String>[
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
  return '${weekdays[day.weekday - 1]} ${day.day} ${months[day.month - 1]} ${day.year}';
}

String _visitClock(DateTime? at) {
  if (at == null) {
    return '';
  }
  final String hour = at.hour.toString().padLeft(2, '0');
  final String minute = at.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

bool _visitDone(DaVisit visit) {
  return visit.uiStatus.toLowerCase() == 'completed' ||
      visit.physicalStatus.toLowerCase() == 'completed';
}

String _coordinates(double? latitude, double? longitude) {
  final double lat = latitude ?? 0;
  final double lng = longitude ?? 0;
  final String north = lat >= 0 ? 'N' : 'S';
  final String east = lng >= 0 ? 'E' : 'W';
  return '${lat.abs().toStringAsFixed(4)}°$north, ${lng.abs().toStringAsFixed(4)}°$east';
}
