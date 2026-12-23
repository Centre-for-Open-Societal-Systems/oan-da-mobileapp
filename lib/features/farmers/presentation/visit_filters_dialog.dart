import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../da/data/da_services.dart';

/// Status values shown in the visits filter. Labels come from l10n.
const List<String> visitFilterStatuses = <String>[
  'in_progress',
  'complete',
  'missed',
  'cancelled',
];

/// Choices from the visits advanced-filters dialog.
class VisitFilters {
  const VisitFilters({
    this.kebeles = const <String>{},
    this.crops = const <String>{},
    this.statuses = const <String>{},
    this.from,
    this.to,
    this.preset,
  });

  final Set<String> kebeles;
  final Set<String> crops;
  final Set<String> statuses;
  final DateTime? from;
  final DateTime? to;

  /// `today`, `yesterday`, `last7`, or `last30` when a chip set the range.
  final String? preset;

  bool get isEmpty =>
      kebeles.isEmpty &&
      crops.isEmpty &&
      statuses.isEmpty &&
      from == null &&
      to == null;

  VisitFilters withoutDates() {
    return VisitFilters(kebeles: kebeles, crops: crops, statuses: statuses);
  }
}

/// Full-screen advanced filters for the visits list.
Future<VisitFilters?> showVisitFiltersDialog(
  BuildContext context, {
  required VisitFilters initial,
  required List<String> kebeles,
  required List<String> crops,
}) {
  return showDialog<VisitFilters>(
    context: context,
    useSafeArea: false,
    builder: (BuildContext context) {
      return Dialog.fullscreen(
        backgroundColor: AppColors.surface,
        child: _VisitFiltersDialog(
          initial: initial,
          kebeles: kebeles,
          crops: crops,
        ),
      );
    },
  );
}

bool visitPassesFilters(DaVisit visit, VisitFilters filters) {
  if (filters.kebeles.isNotEmpty && !filters.kebeles.contains(visit.kebele)) {
    return false;
  }
  if (filters.crops.isNotEmpty && !filters.crops.contains(visit.crop)) {
    return false;
  }
  if (filters.statuses.isNotEmpty &&
      !filters.statuses.any((String id) => _statusHit(visit, id))) {
    return false;
  }
  final DateTime? at = visit.scheduledAt;
  if (filters.from != null || filters.to != null) {
    if (at == null) {
      return false;
    }
    final DateTime day = DateTime(at.year, at.month, at.day);
    if (filters.from != null) {
      final DateTime from = DateTime(
        filters.from!.year,
        filters.from!.month,
        filters.from!.day,
      );
      if (day.isBefore(from)) {
        return false;
      }
    }
    if (filters.to != null) {
      final DateTime to = DateTime(
        filters.to!.year,
        filters.to!.month,
        filters.to!.day,
      );
      if (day.isAfter(to)) {
        return false;
      }
    }
  }
  return true;
}

bool _statusHit(DaVisit visit, String id) {
  final String raw =
      '${visit.physicalStatus} ${visit.uiStatus} ${visit.plannerStatus}'
          .toLowerCase();
  return switch (id) {
    'in_progress' => raw.contains('progress'),
    'complete' => raw.contains('complete'),
    'missed' => raw.contains('miss') || raw.contains('reschedul'),
    'cancelled' => raw.contains('cancel'),
    _ => raw.contains(id.toLowerCase()),
  };
}

String visitStatusLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'in_progress' => l10n.farmersInProgress,
    'complete' => l10n.visitsStatusComplete,
    'missed' => l10n.farmersMissedStatus,
    'cancelled' => l10n.farmersCancelled,
    _ => id,
  };
}

class _VisitFiltersDialog extends StatefulWidget {
  const _VisitFiltersDialog({
    required this.initial,
    required this.kebeles,
    required this.crops,
  });

  final VisitFilters initial;
  final List<String> kebeles;
  final List<String> crops;

  @override
  State<_VisitFiltersDialog> createState() => _VisitFiltersDialogState();
}

class _VisitFiltersDialogState extends State<_VisitFiltersDialog> {
  late Set<String> _kebeles = Set<String>.of(widget.initial.kebeles);
  late Set<String> _crops = Set<String>.of(widget.initial.crops);
  late Set<String> _statuses = Set<String>.of(widget.initial.statuses);
  late DateTime? _from = widget.initial.from;
  late DateTime? _to = widget.initial.to;
  late String? _preset = widget.initial.preset;
  String? _open;

  VisitFilters _current() {
    return VisitFilters(
      kebeles: Set<String>.of(_kebeles),
      crops: Set<String>.of(_crops),
      statuses: Set<String>.of(_statuses),
      from: _from,
      to: _to,
      preset: _preset,
    );
  }

  void _toggle(Set<String> selected, String value) {
    setState(() {
      if (selected.contains(value)) {
        selected.remove(value);
      } else {
        selected.add(value);
      }
    });
  }

  Future<void> _pickDate({required bool from}) async {
    final DateTime initial = (from ? _from : _to) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _preset = null;
      if (from) {
        _from = picked;
        if (_to != null && _day(_to!).isBefore(_day(picked))) {
          _to = picked;
        }
      } else {
        _to = picked;
        if (_from != null && _day(_from!).isAfter(_day(picked))) {
          _from = picked;
        }
      }
    });
  }

  void _applyPreset(String preset) {
    final DateTime today = _day(DateTime.now());
    final (DateTime from, DateTime to) = switch (preset) {
      'yesterday' => (
        today.subtract(const Duration(days: 1)),
        today.subtract(const Duration(days: 1)),
      ),
      'last7' => (today.subtract(const Duration(days: 6)), today),
      'last30' => (today.subtract(const Duration(days: 29)), today),
      _ => (today, today),
    };
    setState(() {
      if (_preset == preset) {
        _preset = null;
        _from = null;
        _to = null;
        return;
      }
      _preset = preset;
      _from = from;
      _to = to;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: <Widget>[
                const Icon(Icons.tune, color: AppColors.textPrimary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.visitsAdvanced,
                    style: AppText.listTitle.copyWith(fontSize: 20),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.buttonBorder),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: <Widget>[
                _FilterSelect(
                  label: l10n.visitsKebele,
                  allLabel: l10n.visitsAllKebele,
                  searchHint: l10n.visitsSearchKebele,
                  options: widget.kebeles,
                  selected: _kebeles,
                  open: _open == 'kebele',
                  onOpen: () => setState(() {
                    _open = _open == 'kebele' ? null : 'kebele';
                  }),
                  onToggle: (String value) => _toggle(_kebeles, value),
                  onAll: () => setState(_kebeles.clear),
                ),
                const SizedBox(height: 16),
                _FilterSelect(
                  label: l10n.visitsCrop,
                  allLabel: l10n.visitsAllCrop,
                  searchHint: l10n.visitsSearchCrop,
                  options: widget.crops,
                  selected: _crops,
                  open: _open == 'crop',
                  onOpen: () => setState(() {
                    _open = _open == 'crop' ? null : 'crop';
                  }),
                  onToggle: (String value) => _toggle(_crops, value),
                  onAll: () => setState(_crops.clear),
                ),
                const SizedBox(height: 16),
                _FilterSelect(
                  label: l10n.visitsStatus,
                  allLabel: l10n.visitsAllStatus,
                  searchHint: l10n.visitsSearchStatus,
                  options: visitFilterStatuses,
                  selected: _statuses,
                  open: _open == 'status',
                  labelOf: (String id) => visitStatusLabel(l10n, id),
                  onOpen: () => setState(() {
                    _open = _open == 'status' ? null : 'status';
                  }),
                  onToggle: (String value) => _toggle(_statuses, value),
                  onAll: () => setState(_statuses.clear),
                ),
                const SizedBox(height: 16),
                _DateRangeCard(
                  l10n: l10n,
                  from: _from,
                  to: _to,
                  preset: _preset,
                  onFrom: () => _pickDate(from: true),
                  onTo: () => _pickDate(from: false),
                  onPreset: _applyPreset,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.buttonBorder),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _FilterButton(
                    label: l10n.advisorResetFilters,
                    filled: false,
                    onTap: () =>
                        Navigator.of(context).pop(const VisitFilters()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FilterButton(
                    label: l10n.advisorApplyFilters,
                    filled: true,
                    onTap: () => Navigator.of(context).pop(_current()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

String _dateLabel(DateTime day) {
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
  return '${months[day.month - 1]} ${day.day}, ${day.year}';
}

class _DateRangeCard extends StatelessWidget {
  const _DateRangeCard({
    required this.l10n,
    required this.from,
    required this.to,
    required this.preset,
    required this.onFrom,
    required this.onTo,
    required this.onPreset,
  });

  final AppLocalizations l10n;
  final DateTime? from;
  final DateTime? to;
  final String? preset;
  final VoidCallback onFrom;
  final VoidCallback onTo;
  final ValueChanged<String> onPreset;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.statusFill,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.visitsDateRange,
              style: AppText.listTitle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _DateField(
                    caption: l10n.visitsDateFrom,
                    value: from == null ? '' : _dateLabel(from!),
                    onTap: onFrom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateField(
                    caption: l10n.visitsDateTo,
                    value: to == null ? '' : _dateLabel(to!),
                    onTap: onTo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _PresetChip(
                  label: l10n.visitsToday,
                  selected: preset == 'today',
                  onTap: () => onPreset('today'),
                ),
                _PresetChip(
                  label: l10n.visitsYesterday,
                  selected: preset == 'yesterday',
                  onTap: () => onPreset('yesterday'),
                ),
                _PresetChip(
                  label: l10n.visitsLast7Days,
                  selected: preset == 'last7',
                  onTap: () => onPreset('last7'),
                ),
                _PresetChip(
                  label: l10n.visitsLast30Days,
                  selected: preset == 'last30',
                  onTap: () => onPreset('last30'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.caption,
    required this.value,
    required this.onTap,
  });

  final String caption;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool filled = value.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(caption, style: AppText.listSubtitle.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: AppColors.buttonBorder),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: AppColors.body,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        filled ? value : caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle.copyWith(
                          fontSize: 13,
                          color: filled
                              ? AppColors.textPrimary
                              : AppColors.fieldPlaceholder,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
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
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(
            color: selected ? AppColors.visitGreen : AppColors.buttonBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: AppText.listTitle.copyWith(
              fontSize: 14,
              color: selected ? AppColors.visitGreen : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterSelect extends StatefulWidget {
  const _FilterSelect({
    required this.label,
    required this.allLabel,
    required this.searchHint,
    required this.options,
    required this.selected,
    required this.open,
    required this.onOpen,
    required this.onToggle,
    required this.onAll,
    this.labelOf,
  });

  final String label;
  final String allLabel;
  final String searchHint;
  final List<String> options;
  final Set<String> selected;
  final bool open;
  final VoidCallback onOpen;
  final ValueChanged<String> onToggle;
  final VoidCallback onAll;
  final String Function(String value)? labelOf;

  @override
  State<_FilterSelect> createState() => _FilterSelectState();
}

class _FilterSelectState extends State<_FilterSelect> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool all = widget.selected.isEmpty;
    final String shown = all
        ? widget.allLabel
        : widget.selected
              .map((String value) => widget.labelOf?.call(value) ?? value)
              .join(', ');
    final String needle = _query.text.trim().toLowerCase();
    final List<String> options = <String>[
      for (final String option in widget.options)
        if (needle.isEmpty ||
            (widget.labelOf?.call(option) ?? option).toLowerCase().contains(
              needle,
            ))
          option,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.label, style: AppText.listTitle.copyWith(fontSize: 16)),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: widget.open
                  ? AppColors.visitGreen
                  : AppColors.buttonBorder,
              width: widget.open ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: <Widget>[
              GestureDetector(
                onTap: widget.onOpen,
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            shown,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFieldStyle.textStyle(!all, fontSize: 15),
                          ),
                        ),
                        Icon(
                          widget.open
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.body,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.open) ...<Widget>[
                _FilterChoice(
                  label: widget.allLabel,
                  checked: all,
                  showMark: all,
                  onTap: widget.onAll,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: ListenableBuilder(
                    listenable: _query,
                    builder: (BuildContext context, Widget? _) {
                      final bool filled = AppFieldStyle.hasText(_query.text);
                      return TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        style: AppFieldStyle.textStyle(filled, fontSize: 14),
                        decoration: AppFieldStyle.decoration(
                          filled: filled,
                          hintText: widget.searchHint,
                          prefixIcon: Icon(
                            Icons.search,
                            size: 18,
                            color: AppFieldStyle.ink(filled),
                          ),
                          suffixIcon: SearchClearButton(
                            controller: _query,
                            onCleared: () => setState(() {}),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView(
                    shrinkWrap: true,
                    children: <Widget>[
                      for (final String option in options)
                        _FilterChoice(
                          label: widget.labelOf?.call(option) ?? option,
                          checked: widget.selected.contains(option),
                          onTap: () => widget.onToggle(option),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChoice extends StatelessWidget {
  const _FilterChoice({
    required this.label,
    required this.checked,
    required this.onTap,
    this.showMark = false,
  });

  final String label;
  final bool checked;
  final bool showMark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ColoredBox(
        color: checked ? AppColors.greenBackground : AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(
                checked ? Icons.check_box : Icons.check_box_outline_blank,
                color: checked ? AppColors.primary : AppColors.body,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    fontSize: 15,
                    fontWeight: checked ? FontWeight.w600 : FontWeight.w500,
                    color: checked
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (showMark)
                const Icon(Icons.check, color: AppColors.primary, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(
            color: filled ? AppColors.primary : AppColors.visitGreen,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Text(
              label,
              style: AppText.listTitle.copyWith(
                fontSize: 15,
                color: filled ? AppColors.onFilled : AppColors.visitGreen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
