import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../da/data/da_services.dart';

/// Status choices from the My farmers advanced-filters dialog.
class MyFarmerFilters {
  const MyFarmerFilters({this.statuses = const <String>{}});

  final Set<String> statuses;

  bool get isEmpty => statuses.isEmpty;
}

/// Localized Active or Inactive label for a registry farmer.
String myFarmerStatusLabel(RegistryFarmer farmer, AppLocalizations l10n) {
  return farmer.active ? l10n.farmerProfileActive : l10n.consentInactive;
}

/// True when [farmer] matches the applied status filter. An empty set is All Status.
bool myFarmerPassesStatus(
  RegistryFarmer farmer,
  MyFarmerFilters filters,
  AppLocalizations l10n,
) {
  if (filters.statuses.isEmpty) {
    return true;
  }
  return filters.statuses.contains(myFarmerStatusLabel(farmer, l10n));
}

/// Full-screen advanced filters for the My farmers list.
Future<MyFarmerFilters?> showMyFarmerFiltersDialog(
  BuildContext context, {
  required MyFarmerFilters initial,
}) {
  return showDialog<MyFarmerFilters>(
    context: context,
    useSafeArea: false,
    builder: (BuildContext context) {
      return Dialog.fullscreen(
        backgroundColor: AppColors.surface,
        child: _MyFarmerFiltersDialog(initial: initial),
      );
    },
  );
}

class _MyFarmerFiltersDialog extends StatefulWidget {
  const _MyFarmerFiltersDialog({required this.initial});

  final MyFarmerFilters initial;

  @override
  State<_MyFarmerFiltersDialog> createState() => _MyFarmerFiltersDialogState();
}

class _MyFarmerFiltersDialogState extends State<_MyFarmerFiltersDialog> {
  late Set<String> _statuses = Set<String>.of(widget.initial.statuses);
  bool _open = false;

  MyFarmerFilters _current() {
    return MyFarmerFilters(statuses: Set<String>.of(_statuses));
  }

  void _toggle(String value) {
    setState(() {
      if (_statuses.contains(value)) {
        _statuses.remove(value);
      } else {
        _statuses.add(value);
      }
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
              key: const Key('my-farmer-filter-sheet'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: <Widget>[
                _FilterSelect(
                  label: l10n.visitsStatus,
                  allLabel: l10n.grievanceAllStatus,
                  searchHint: l10n.visitsSearchStatus,
                  options: <String>[
                    l10n.farmerProfileActive,
                    l10n.consentInactive,
                  ],
                  selected: _statuses,
                  open: _open,
                  onOpen: () => setState(() => _open = !_open),
                  onToggle: _toggle,
                  onAll: () => setState(_statuses.clear),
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
                        Navigator.of(context).pop(const MyFarmerFilters()),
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
    final String shown = all ? widget.allLabel : widget.selected.join(', ');
    final String needle = _query.text.trim().toLowerCase();
    final List<String> options = <String>[
      for (final String option in widget.options)
        if (needle.isEmpty || option.toLowerCase().contains(needle)) option,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.label, style: AppText.listTitle.copyWith(fontSize: 16)),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppFieldStyle.fill(!all),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: widget.open
                  ? AppColors.visitGreen
                  : AppColors.buttonBorder,
              width: widget.open ? 1.5 : 1,
            ),
          ),
          child: GestureDetector(
            key: const Key('my-farmer-status-dropdown'),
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
                      color: AppColors.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.open) ...<Widget>[
          const SizedBox(height: 8),
          DecoratedBox(
            key: const Key('my-farmer-status-panel'),
            decoration: BoxDecoration(
              color: AppColors.statusFill,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: AppColors.buttonBorder),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child: Column(
                children: <Widget>[
                  _FilterChoice(
                    label: widget.allLabel,
                    checked: all,
                    showMark: all,
                    onTap: widget.onAll,
                  ),
                  const Divider(height: 1, color: AppColors.buttonBorder),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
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
                              size: 20,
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
                  for (final String option in options) ...<Widget>[
                    const Divider(height: 1, color: AppColors.buttonBorder),
                    _FilterChoice(
                      label: option,
                      checked: widget.selected.contains(option),
                      showMark: widget.selected.contains(option),
                      onTap: () => widget.onToggle(option),
                    ),
                  ],
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ],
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
        color: checked ? AppColors.greenBackground : AppColors.statusFill,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(
                  checked ? Icons.check_box : Icons.check_box_outline_blank,
                  color: checked ? AppColors.primary : AppColors.body,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: AppText.listTitle.copyWith(
                      fontSize: 15,
                      fontWeight: checked ? FontWeight.w600 : FontWeight.w500,
                      color: checked
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (showMark)
                  const Icon(Icons.check, color: AppColors.primary, size: 20),
              ],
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
