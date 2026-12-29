import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_select_menu.dart';

/// Choices from the grievance advanced-filters dialog.
class GrievanceFilters {
  const GrievanceFilters({
    this.category = '',
    this.status = '',
    this.location = '',
    this.from,
    this.to,
    this.preset,
  });

  /// Empty means every category.
  final String category;

  /// Empty means every status.
  final String status;

  /// The location as the registry sends it, a name or an area code.
  final String location;
  final DateTime? from;
  final DateTime? to;

  /// `today`, `yesterday`, `last7`, or `last30` when a chip set the range.
  final String? preset;

  /// These filters with another status, for the summary cards.
  GrievanceFilters withStatus(String status) {
    return GrievanceFilters(
      category: category,
      status: status,
      location: location,
      from: from,
      to: to,
      preset: preset,
    );
  }

  bool get isEmpty =>
      category.isEmpty &&
      status.isEmpty &&
      location.isEmpty &&
      from == null &&
      to == null;

  /// Category, status, location, and date range each count as one filter.
  int get activeCount {
    int count = 0;
    if (category.isNotEmpty) {
      count++;
    }
    if (status.isNotEmpty) {
      count++;
    }
    if (location.isNotEmpty) {
      count++;
    }
    if (from != null || to != null) {
      count++;
    }
    return count;
  }
}

/// Full-screen advanced filters for the grievance queue.
Future<GrievanceFilters?> showGrievanceFiltersDialog(
  BuildContext context, {
  required GrievanceFilters initial,
  required List<String> categories,
  required List<AppSelectOption> statuses,
  List<AppSelectOption> locations = const <AppSelectOption>[],
}) {
  return showDialog<GrievanceFilters>(
    context: context,
    useSafeArea: false,
    builder: (BuildContext context) {
      return Dialog.fullscreen(
        backgroundColor: AppColors.surface,
        child: _GrievanceFiltersDialog(
          initial: initial,
          categories: categories,
          statuses: statuses,
          locations: locations,
        ),
      );
    },
  );
}

class _GrievanceFiltersDialog extends StatefulWidget {
  const _GrievanceFiltersDialog({
    required this.initial,
    required this.categories,
    required this.statuses,
    required this.locations,
  });

  final GrievanceFilters initial;
  final List<String> categories;
  final List<AppSelectOption> statuses;
  final List<AppSelectOption> locations;

  @override
  State<_GrievanceFiltersDialog> createState() =>
      _GrievanceFiltersDialogState();
}

class _GrievanceFiltersDialogState extends State<_GrievanceFiltersDialog> {
  late String _category = widget.initial.category;
  late String _status = widget.initial.status;
  late String _location = widget.initial.location;
  late DateTime? _from = widget.initial.from;
  late DateTime? _to = widget.initial.to;
  late String? _preset = widget.initial.preset;
  String? _open;

  GrievanceFilters _current() {
    return GrievanceFilters(
      category: _category,
      status: _status,
      location: _location,
      from: _from,
      to: _to,
      preset: _preset,
    );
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

  void _clearDates() {
    setState(() {
      _from = null;
      _to = null;
      _preset = null;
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
    final int count = _current().activeCount;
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
                    l10n.farmersAdvancedFilters,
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
                if (widget.categories.isNotEmpty) ...<Widget>[
                  AppSelectMenu(
                    key: const Key('grievance-filter-category'),
                    label: l10n.grievanceCategory,
                    hint: l10n.grievanceAllCategories,
                    value: _category,
                    open: _open == 'category',
                    options: <AppSelectOption>[
                      AppSelectOption(
                        id: '',
                        label: l10n.grievanceAllCategories,
                      ),
                      for (final String category in widget.categories)
                        AppSelectOption(id: category, label: category),
                    ],
                    selectedId: _category,
                    onOpen: () => setState(() {
                      _open = _open == 'category' ? null : 'category';
                    }),
                    onSelect: (String id) => setState(() {
                      _category = id;
                      _open = null;
                    }),
                  ),
                  const SizedBox(height: 16),
                ],
                if (widget.statuses.isNotEmpty) ...<Widget>[
                  AppSelectMenu(
                    key: const Key('grievance-filter-status'),
                    label: l10n.visitsStatus,
                    hint: l10n.grievanceAllStatuses,
                    value: _labelOf(widget.statuses, _status),
                    open: _open == 'status',
                    options: <AppSelectOption>[
                      AppSelectOption(id: '', label: l10n.grievanceAllStatuses),
                      ...widget.statuses,
                    ],
                    selectedId: _status,
                    onOpen: () => setState(() {
                      _open = _open == 'status' ? null : 'status';
                    }),
                    onSelect: (String id) => setState(() {
                      _status = id;
                      _open = null;
                    }),
                  ),
                  const SizedBox(height: 16),
                ],
                if (widget.locations.isNotEmpty) ...<Widget>[
                  AppSelectMenu(
                    key: const Key('grievance-filter-location'),
                    label: l10n.grievanceLocation,
                    hint: l10n.grievanceAllLocations,
                    panelHint: l10n.grievanceOneLocation,
                    value: _labelOf(widget.locations, _location),
                    open: _open == 'location',
                    options: <AppSelectOption>[
                      AppSelectOption(
                        id: '',
                        label: l10n.grievanceAllLocations,
                      ),
                      ...widget.locations,
                    ],
                    selectedId: _location,
                    onOpen: () => setState(() {
                      _open = _open == 'location' ? null : 'location';
                    }),
                    onSelect: (String id) => setState(() {
                      _location = id;
                      _open = null;
                    }),
                  ),
                  const SizedBox(height: 16),
                ],
                _DateRangeCard(
                  l10n: l10n,
                  from: _from,
                  to: _to,
                  preset: _preset,
                  onFrom: () => _pickDate(from: true),
                  onTo: () => _pickDate(from: false),
                  onClearFrom: () => setState(() {
                    _from = null;
                    _preset = null;
                  }),
                  onClearTo: () => setState(() {
                    _to = null;
                    _preset = null;
                  }),
                  onClearDates: _clearDates,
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
                  flex: 2,
                  child: _FilterButton(
                    label: l10n.advisorResetFilters,
                    filled: false,
                    onTap: () =>
                        Navigator.of(context).pop(const GrievanceFilters()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: _FilterButton(
                    label: l10n.advisorApplyFilters,
                    filled: true,
                    count: count,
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

String _labelOf(List<AppSelectOption> options, String id) {
  for (final AppSelectOption option in options) {
    if (option.id == id) {
      return option.label;
    }
  }
  return id;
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
  return '${day.day} ${months[day.month - 1]} ${day.year}';
}

class _DateRangeCard extends StatelessWidget {
  const _DateRangeCard({
    required this.l10n,
    required this.from,
    required this.to,
    required this.preset,
    required this.onFrom,
    required this.onTo,
    required this.onClearFrom,
    required this.onClearTo,
    required this.onClearDates,
    required this.onPreset,
  });

  final AppLocalizations l10n;
  final DateTime? from;
  final DateTime? to;
  final String? preset;
  final VoidCallback onFrom;
  final VoidCallback onTo;
  final VoidCallback onClearFrom;
  final VoidCallback onClearTo;
  final VoidCallback onClearDates;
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
            Row(
              children: <Widget>[
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.visitGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.grievanceDateRange,
                    style: AppText.listTitle.copyWith(fontSize: 16),
                  ),
                ),
                GestureDetector(
                  key: const Key('grievance-filter-clear-dates'),
                  onTap: onClearDates,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    l10n.grievanceClearDates,
                    style: AppText.listTitle.copyWith(
                      fontSize: 13,
                      color: AppColors.visitGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _DateField(
                    caption: l10n.visitsDateFrom,
                    placeholder: l10n.grievanceFromDate,
                    value: from == null ? '' : _dateLabel(from!),
                    onTap: onFrom,
                    onClear: onClearFrom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateField(
                    caption: l10n.visitsDateTo,
                    placeholder: l10n.grievanceToDate,
                    value: to == null ? '' : _dateLabel(to!),
                    onTap: onTo,
                    onClear: onClearTo,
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
                  label: l10n.grievanceLast7Days,
                  selected: preset == 'last7',
                  onTap: () => onPreset('last7'),
                ),
                _PresetChip(
                  label: l10n.grievanceLast30Days,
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
    required this.placeholder,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  final String caption;
  final String placeholder;
  final String value;
  final VoidCallback onTap;
  final VoidCallback onClear;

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
              color: AppFieldStyle.fill(filled),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(
                color: filled ? AppColors.visitGreen : AppColors.buttonBorder,
                width: filled ? 1.5 : 1,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: filled ? AppColors.visitGreen : AppColors.body,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        filled ? value : placeholder,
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
                    if (filled)
                      GestureDetector(
                        onTap: onClear,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: AppColors.body,
                          ),
                        ),
                      ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: AppColors.body,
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

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.count = 0,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;
  final int count;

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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(
                      fontSize: 15,
                      color: filled ? AppColors.onFilled : AppColors.visitGreen,
                    ),
                  ),
                ),
                if (count > 0) ...<Widget>[
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: filled
                          ? AppColors.greenBackground
                          : AppColors.visitGreen,
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      child: Text(
                        '$count',
                        style: AppText.listTitle.copyWith(
                          fontSize: 12,
                          color: filled
                              ? AppColors.visitGreen
                              : AppColors.onFilled,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
