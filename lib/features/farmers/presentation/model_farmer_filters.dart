import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';

/// Farmer and package choices from the model farmer filter sheet.
class ModelFarmerFilters {
  const ModelFarmerFilters({
    this.farmerKey,
    this.packageIds = const <String>{},
  });

  final String? farmerKey;
  final Set<String> packageIds;

  int get activeCount {
    int count = packageIds.length;
    if (farmerKey != null && farmerKey!.isNotEmpty) {
      count += 1;
    }
    return count;
  }
}

class ModelFarmerFilterOption {
  const ModelFarmerFilterOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// Full-screen farmer and package filters for the model farmer list.
Future<ModelFarmerFilters?> showModelFarmerFilters(
  BuildContext context, {
  required ModelFarmerFilters initial,
  required List<ModelFarmerFilterOption> farmers,
  required List<ModelFarmerFilterOption> packages,
  ValueChanged<ModelFarmerFilters>? onReset,
}) {
  return showDialog<ModelFarmerFilters>(
    context: context,
    useSafeArea: false,
    builder: (BuildContext context) {
      return Dialog.fullscreen(
        backgroundColor: AppColors.surface,
        child: _ModelFarmerFiltersDialog(
          initial: initial,
          farmers: farmers,
          packages: packages,
          onReset: onReset,
        ),
      );
    },
  );
}

class _ModelFarmerFiltersDialog extends StatefulWidget {
  const _ModelFarmerFiltersDialog({
    required this.initial,
    required this.farmers,
    required this.packages,
    this.onReset,
  });

  final ModelFarmerFilters initial;
  final List<ModelFarmerFilterOption> farmers;
  final List<ModelFarmerFilterOption> packages;
  final ValueChanged<ModelFarmerFilters>? onReset;

  @override
  State<_ModelFarmerFiltersDialog> createState() =>
      _ModelFarmerFiltersDialogState();
}

class _ModelFarmerFiltersDialogState extends State<_ModelFarmerFiltersDialog> {
  late String? _farmerKey = widget.initial.farmerKey;
  late final Set<String> _packageIds = <String>{...widget.initial.packageIds};
  String? _open;

  ModelFarmerFilters get _current => ModelFarmerFilters(
    farmerKey: _farmerKey,
    packageIds: Set<String>.of(_packageIds),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = _current.activeCount;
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
              key: const Key('model-farmer-filter-sheet'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: <Widget>[
                _SingleSelect(
                  label: l10n.beneficiariesFarmerField,
                  allLabel: l10n.beneficiariesAllFarmersFilter,
                  options: widget.farmers,
                  selectedId: _farmerKey,
                  open: _open == 'farmer',
                  onOpen: () => setState(() {
                    _open = _open == 'farmer' ? null : 'farmer';
                  }),
                  onSelect: (String? id) => setState(() {
                    _farmerKey = id;
                    _open = null;
                  }),
                ),
                const SizedBox(height: 16),
                _MultiSelect(
                  label: l10n.beneficiariesSegment,
                  allLabel: l10n.beneficiariesAllPackages,
                  options: widget.packages,
                  selectedIds: _packageIds,
                  open: _open == 'package',
                  onOpen: () => setState(() {
                    _open = _open == 'package' ? null : 'package';
                  }),
                  onClear: () => setState(() {
                    _packageIds.clear();
                  }),
                  onToggle: (String id) => setState(() {
                    if (!_packageIds.add(id)) {
                      _packageIds.remove(id);
                    }
                  }),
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
                  child: _SheetButton(
                    label: l10n.advisorResetFilters,
                    filled: false,
                    onTap: () {
                      setState(() {
                        _farmerKey = null;
                        _packageIds.clear();
                        _open = null;
                      });
                      widget.onReset?.call(const ModelFarmerFilters());
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SheetButton(
                    label: l10n.advisorApplyFilters,
                    filled: true,
                    count: count,
                    onTap: () => Navigator.of(context).pop(_current),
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

class _SingleSelect extends StatelessWidget {
  const _SingleSelect({
    required this.label,
    required this.allLabel,
    required this.options,
    required this.selectedId,
    required this.open,
    required this.onOpen,
    required this.onSelect,
  });

  final String label;
  final String allLabel;
  final List<ModelFarmerFilterOption> options;
  final String? selectedId;
  final bool open;
  final VoidCallback onOpen;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    String shown = allLabel;
    if (selectedId != null && selectedId!.isNotEmpty) {
      for (final ModelFarmerFilterOption option in options) {
        if (option.id == selectedId) {
          shown = option.label;
          break;
        }
      }
    }
    final bool chosen = selectedId != null && selectedId!.isNotEmpty;
    return _FilterField(
      label: label,
      shown: shown,
      chosen: chosen,
      open: open,
      onOpen: onOpen,
      children: <Widget>[
        _Choice(
          label: allLabel,
          selected: !chosen,
          onTap: () => onSelect(null),
        ),
        for (final ModelFarmerFilterOption option in options)
          _Choice(
            label: option.label,
            selected: option.id == selectedId,
            onTap: () => onSelect(option.id),
          ),
      ],
    );
  }
}

class _MultiSelect extends StatelessWidget {
  const _MultiSelect({
    required this.label,
    required this.allLabel,
    required this.options,
    required this.selectedIds,
    required this.open,
    required this.onOpen,
    required this.onClear,
    required this.onToggle,
  });

  final String label;
  final String allLabel;
  final List<ModelFarmerFilterOption> options;
  final Set<String> selectedIds;
  final bool open;
  final VoidCallback onOpen;
  final VoidCallback onClear;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final List<String> labels = <String>[
      for (final ModelFarmerFilterOption option in options)
        if (selectedIds.contains(option.id)) option.label,
    ];
    final bool chosen = labels.isNotEmpty;
    return _FilterField(
      label: label,
      shown: chosen ? labels.join(', ') : allLabel,
      chosen: chosen,
      open: open,
      onOpen: onOpen,
      children: <Widget>[
        _Choice(label: allLabel, selected: !chosen, onTap: onClear),
        for (final ModelFarmerFilterOption option in options)
          _Choice(
            label: option.label,
            selected: selectedIds.contains(option.id),
            onTap: () => onToggle(option.id),
          ),
      ],
    );
  }
}

class _FilterField extends StatelessWidget {
  const _FilterField({
    required this.label,
    required this.shown,
    required this.chosen,
    required this.open,
    required this.onOpen,
    required this.children,
  });

  final String label;
  final String shown;
  final bool chosen;
  final bool open;
  final VoidCallback onOpen;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppText.listTitle.copyWith(fontSize: 16)),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppFieldStyle.fill(chosen),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: open ? AppColors.visitGreen : AppColors.buttonBorder,
              width: open ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: <Widget>[
              GestureDetector(
                onTap: onOpen,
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
                            style: AppFieldStyle.textStyle(
                              chosen,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Icon(
                          open
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.body,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (open) ...children,
            ],
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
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
      child: ColoredBox(
        color: selected ? AppColors.greenBackground : AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check, color: AppColors.primary, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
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
                if (filled && count > 0) ...<Widget>[
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Color(0xFF3E8F5C),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 22,
                      child: Center(
                        child: Text(
                          '$count',
                          style: AppText.listTitle.copyWith(
                            fontSize: 12,
                            color: AppColors.onFilled,
                          ),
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
