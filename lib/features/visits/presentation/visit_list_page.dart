import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/export_delivery.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/cancel_visit_page.dart';
import '../data/visit_export.dart';
import 'plan_visit_page.dart';
import 'visit_widgets.dart';

/// Registry visit list for one day, opened from the dashboard calendar.
class VisitListPage extends ConsumerStatefulWidget {
  const VisitListPage({super.key, this.shareExport});

  final Future<void> Function(String filename, List<int> bytes)? shareExport;

  @override
  ConsumerState<VisitListPage> createState() => _VisitListPageState();
}

class _VisitListPageState extends ConsumerState<VisitListPage> {
  final TextEditingController _search = TextEditingController();
  late DateTime _day = DateTime.now();
  bool _allDates = false;
  bool _loading = true;
  String? _error;
  String? _status;
  String? _openName;
  List<DaVisit> _visits = const <DaVisit>[];

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted && !_loading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final ApiResult result = await api.visitsAll(
        date: _allDates ? null : formatIsoDate(_day),
      );
      final List<DaVisit> rows = result.ok
          ? await api.visitsWithKebeleNames(visitsFromResponse(result.json))
          : const <DaVisit>[];
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        if (result.ok) {
          _visits = rows;
        } else {
          _visits = const <DaVisit>[];
          _error = result.message;
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _visits = const <DaVisit>[];
        _error = null;
      });
    }
  }

  Future<void> _export(List<DaVisit> visits) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return deliverTableExport(
      context,
      baseName: 'visits',
      headers: visitExportHeaders,
      rows: visitExportRows(visits, l10n),
      title: l10n.visitVisits,
      shareExport: widget.shareExport,
    );
  }

  Future<void> _pickStatus() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? next = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final String? status in <String?>[
                null,
                'Planned',
                'Completed',
                'Missed',
                'Rescheduled',
              ])
                ListTile(
                  title: Text(status ?? l10n.visitsAllDates),
                  onTap: () => Navigator.of(context).pop(status ?? ''),
                ),
            ],
          ),
        );
      },
    );
    if (next == null || !mounted) {
      return;
    }
    setState(() => _status = next.isEmpty ? null : next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<DaVisit> shown = <DaVisit>[
      for (final DaVisit visit in _visits)
        if (_matches(visit, _search.text, _status)) visit,
    ];
    final VisitCounts counts = visitCounts(_visits);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.visitVisits),
          Expanded(
            child: ListView(
              key: const Key('visit-list'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: <Widget>[
                _PlanButton(
                  label: l10n.planVisit,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PlanVisitPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                _CountGrid(l10n: l10n, counts: counts),
                const SizedBox(height: 14),
                _SearchRow(
                  hint: l10n.visitsSearchHint,
                  controller: _search,
                  filterLabel: l10n.visitsAdvanced,
                  downloadLabel: l10n.visitsDownload,
                  onFilter: _pickStatus,
                  onDownload: () => _export(shown),
                ),
                const SizedBox(height: 12),
                _DateTabs(
                  today: l10n.visitsToday,
                  allDates: l10n.visitsAllDates,
                  allSelected: _allDates,
                  onToday: () {
                    setState(() {
                      _day = DateTime.now();
                      _allDates = false;
                    });
                    _load();
                  },
                  onAllDates: () {
                    setState(() => _allDates = true);
                    _load();
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.visitsListTotal(shown.length),
                  style: AppText.listTitle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ListShimmer(key: Key('visit-list-shimmer'), rows: 4),
                  )
                else if (_error != null)
                  Text(
                    _error!,
                    style: AppText.listSubtitle.copyWith(fontSize: 14),
                  )
                else if (shown.isEmpty)
                  Text(
                    l10n.visitsEmpty,
                    style: AppText.listSubtitle.copyWith(fontSize: 14),
                  )
                else
                  for (final DaVisit visit in shown) ...<Widget>[
                    _VisitCard(
                      visit: visit,
                      l10n: l10n,
                      expanded: _openName == visit.name,
                      onToggle: () => setState(() {
                        _openName = _openName == visit.name ? null : visit.name;
                      }),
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
}

bool _matches(DaVisit visit, String query, String? status) {
  if (status != null &&
      visit.uiStatus.toLowerCase() != status.toLowerCase() &&
      visit.physicalStatus.toLowerCase() != status.toLowerCase()) {
    return false;
  }
  final String needle = query.trim().toLowerCase();
  if (needle.isEmpty) {
    return true;
  }
  final String when = visit.scheduledAt == null
      ? ''
      : formatIsoDate(visit.scheduledAt!);
  return <String>[
    visit.name,
    visit.farmerName,
    visit.farmerId,
    visit.regId,
    visit.kebele,
    visit.purpose,
    visit.uiStatus,
    when,
  ].any((String field) => field.toLowerCase().contains(needle));
}

String _visitWhen(DateTime at) {
  const List<String> months = <String>[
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
  final String day = at.day.toString().padLeft(2, '0');
  final String hour = at.hour.toString().padLeft(2, '0');
  final String minute = at.minute.toString().padLeft(2, '0');
  return '${months[at.month - 1]} $day, ${at.year} - $hour:$minute';
}

class _PlanButton extends StatelessWidget {
  const _PlanButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.add, color: AppColors.onFilled, size: 18),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    color: AppColors.onFilled,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountGrid extends StatelessWidget {
  const _CountGrid({required this.l10n, required this.counts});

  final AppLocalizations l10n;
  final VisitCounts counts;

  @override
  Widget build(BuildContext context) {
    final String rate = counts.onTimePercent == null
        ? l10n.visitsDash
        : '${counts.onTimePercent}%';
    final List<_CountSpec> specs = <_CountSpec>[
      _CountSpec(
        label: l10n.visitsPlannedWeek,
        value: '${counts.planned}',
        accent: const Color(0xFFE08A1E),
        icon: Icons.calendar_today_outlined,
      ),
      _CountSpec(
        label: l10n.visitsCompletedCount,
        value: '${counts.completed}',
        accent: AppColors.primary,
        icon: Icons.access_time,
      ),
      _CountSpec(
        label: l10n.visitsMissed,
        value: '${counts.missed}',
        accent: const Color(0xFFDC2626),
        icon: Icons.warning_amber_outlined,
      ),
      _CountSpec(
        label: l10n.visitsOnTime,
        value: rate,
        accent: const Color(0xFF7C3AED),
        icon: Icons.trending_up,
      ),
    ];
    return Column(
      children: <Widget>[
        for (int row = 0; row < specs.length; row += 2) ...<Widget>[
          if (row != 0) const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: _CountCard(spec: specs[row])),
              const SizedBox(width: 10),
              Expanded(child: _CountCard(spec: specs[row + 1])),
            ],
          ),
        ],
      ],
    );
  }
}

class _CountSpec {
  const _CountSpec({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final IconData icon;
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.spec});

  final _CountSpec spec;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: ColoredBox(
                color: spec.accent,
                child: const SizedBox(width: 4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          spec.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          spec.value,
                          style: AppText.pageTitle.copyWith(
                            fontSize: 26,
                            color: AppTone.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(spec.icon, color: spec.accent, size: 22),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.hint,
    required this.controller,
    required this.filterLabel,
    required this.downloadLabel,
    required this.onFilter,
    required this.onDownload,
  });

  final String hint;
  final TextEditingController controller;
  final String filterLabel;
  final String downloadLabel;
  final VoidCallback onFilter;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: ListenableBuilder(
            listenable: controller,
            builder: (BuildContext context, Widget? _) {
              final bool filled = AppFieldStyle.hasText(controller.text);
              return DecoratedBox(
                decoration: AppFieldStyle.box(filled),
                child: TextField(
                  controller: controller,
                  style: AppFieldStyle.textStyle(filled),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppFieldStyle.textStyle(false),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: AppFieldStyle.ink(filled),
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    filled: false,
                    suffixIcon: SearchClearButton(controller: controller),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 4),
        _IconTap(icon: Icons.tune, label: filterLabel, onTap: onFilter),
        _IconTap(
          key: const Key('visit-list-download'),
          icon: Icons.download_outlined,
          label: downloadLabel,
          onTap: onDownload,
        ),
      ],
    );
  }
}

class _IconTap extends StatelessWidget {
  const _IconTap({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 22, color: AppTone.ink),
        ),
      ),
    );
  }
}

class _DateTabs extends StatelessWidget {
  const _DateTabs({
    required this.today,
    required this.allDates,
    required this.allSelected,
    required this.onToday,
    required this.onAllDates,
  });

  final String today;
  final String allDates;
  final bool allSelected;
  final VoidCallback onToday;
  final VoidCallback onAllDates;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _DateTab(label: today, selected: !allSelected, onTap: onToday),
        ),
        Expanded(
          child: _DateTab(
            label: allDates,
            selected: allSelected,
            onTap: onAllDates,
          ),
        ),
      ],
    );
  }
}

class _DateTab extends StatelessWidget {
  const _DateTab({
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
          color: selected ? AppColors.greenBackground : AppColors.surface,
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.listTitle.copyWith(
              fontSize: 14,
              color: selected ? AppColors.primary : AppColors.body,
            ),
          ),
        ),
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.l10n,
    required this.expanded,
    required this.onToggle,
  });

  final DaVisit visit;
  final AppLocalizations l10n;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final String name = visit.farmerName.isNotEmpty
        ? visit.farmerName
        : (visit.farmerLabel.isEmpty ? l10n.visitsDash : visit.farmerLabel);
    final String meta = <String>[
      visit.farmerId,
      visit.name,
    ].where((String part) => part.isNotEmpty).join(' · ');
    final ({String label, Color color}) status = _visitStatus(visit, l10n);
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        child: Column(
          children: <Widget>[
            GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: <Widget>[
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.greenBackground,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Center(
                        child: Text(
                          _initials(name),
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
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle.copyWith(fontSize: 15),
                        ),
                        if (meta.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle.copyWith(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (status.label.isNotEmpty) ...<Widget>[
                    const SizedBox(width: 8),
                    Flexible(child: _StatusPill(status.label, status.color)),
                  ],
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                    size: 22,
                  ),
                ],
              ),
            ),
            if (expanded) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _ActionPill(
                    label: l10n.visitsStart,
                    icon: Icons.check,
                    foreground: AppColors.onFilled,
                    background: AppColors.primary,
                    border: AppColors.primary,
                  ),
                  _ActionPill(
                    label: l10n.visitView,
                    icon: Icons.visibility_outlined,
                    foreground: AppColors.primary,
                    background: AppColors.surface,
                    border: AppColors.primary,
                    onTap: () => _showVisit(context, visit, l10n),
                  ),
                  if (!_visitMissed(visit))
                    _ActionPill(
                      label: l10n.visitsReschedule,
                      icon: Icons.calendar_today_outlined,
                      foreground: AppTone.ink,
                      background: AppColors.surface,
                      border: AppColors.buttonBorder,
                    ),
                  _ActionPill(
                    label: l10n.visitsCancel,
                    icon: Icons.close,
                    foreground: AppColors.priceDown,
                    background: AppColors.surface,
                    border: AppColors.priceDown,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CancelVisitPage(visitId: visit.name),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

bool _visitMissed(DaVisit visit) {
  final String status = visit.physicalStatus.trim().isNotEmpty
      ? visit.physicalStatus
      : visit.uiStatus;
  return status.toLowerCase().contains('miss');
}

({String label, Color color}) _visitStatus(
  DaVisit visit,
  AppLocalizations l10n,
) {
  final String physical = visit.physicalStatus.trim();
  if (physical.isNotEmpty) {
    return (label: physical, color: _statusColor(physical));
  }
  final String raw = visit.uiStatus.trim();
  final String lower = raw.toLowerCase();
  if (lower.contains('complete')) {
    return (label: l10n.visitsCompletedCount, color: AppColors.primary);
  }
  if (lower.contains('planned')) {
    return (label: l10n.farmersPlanned, color: const Color(0xFF2563EB));
  }
  if (lower == 'unknown' || lower.isEmpty) {
    return (label: l10n.visitsNotConfirmed, color: AppColors.body);
  }
  return (label: raw, color: AppColors.body);
}

Color _statusColor(String raw) {
  final String lower = raw.toLowerCase();
  if (lower.contains('complete')) {
    return AppColors.primary;
  }
  if (lower.contains('planned')) {
    return const Color(0xFF2563EB);
  }
  return AppColors.body;
}

String _initials(String name) {
  final List<String> parts = name
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty && !part.startsWith('FR-'))
      .toList();
  if (parts.isEmpty) {
    return '';
  }
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return '${parts[0].substring(0, 1)}${parts[1].substring(0, 1)}'.toUpperCase();
}

void _showVisit(BuildContext context, DaVisit visit, AppLocalizations l10n) {
  final String when = visit.scheduledAt == null
      ? l10n.visitsDash
      : _visitWhen(visit.scheduledAt!);
  showModalBottomSheet<void>(
    context: context,
    builder: (BuildContext context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(visit.name, style: AppText.listTitle),
              const SizedBox(height: 8),
              Text(when, style: AppText.listSubtitle),
              const SizedBox(height: 8),
              Text(
                visit.purpose.isEmpty ? l10n.visitsDash : visit.purpose,
                style: AppText.listSubtitle.copyWith(
                  fontSize: 14,
                  height: 1.35,
                  color: AppTone.ink,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: color),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: AppText.listTitle.copyWith(fontSize: 12, color: color),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
    required this.border,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;
  final Color border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(color: border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    fontSize: 13,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
