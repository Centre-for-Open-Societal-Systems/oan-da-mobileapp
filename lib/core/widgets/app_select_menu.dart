import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_field_style.dart';
import '../theme/app_text.dart';
import 'app_checkbox.dart';

/// One choice in [AppSelectMenu].
class AppSelectOption {
  const AppSelectOption({
    required this.id,
    required this.label,
    this.subtitle = '',
    this.badge = '',
    this.enabled = true,
  });

  final String id;
  final String label;
  final String subtitle;
  final String badge;
  final bool enabled;
}

/// Bordered field with a separate option panel. The selected row is
/// highlighted and marked with a check.
class AppSelectMenu extends StatelessWidget {
  const AppSelectMenu({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.open,
    required this.options,
    required this.selectedId,
    required this.onOpen,
    required this.onSelect,
    this.panelHint,
    this.emphasized = false,
    this.fill,
    this.checkedIds,
    this.onTapOutside,
    this.field,
  });

  final String label;
  final String hint;
  final String value;
  final bool open;
  final List<AppSelectOption> options;
  final String selectedId;
  final VoidCallback onOpen;
  final ValueChanged<String> onSelect;
  final String? panelHint;
  final bool emphasized;
  final Color? fill;

  /// Chosen options of a field that takes several. When set, each row shows a
  /// checkbox and the field shows its whole value.
  final Set<String>? checkedIds;

  /// Called for a tap outside the field and its panel while [open].
  final VoidCallback? onTapOutside;

  /// Replaces the look of the closed field. Tapping it still calls [onOpen].
  final Widget? field;

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    final Widget menu = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label.isNotEmpty) ...<Widget>[
          Text(label, style: AppText.listTitle.copyWith(fontSize: 13)),
          const SizedBox(height: 8),
        ],
        if (field != null)
          GestureDetector(
            onTap: onOpen,
            behavior: HitTestBehavior.opaque,
            child: field,
          )
        else
          GestureDetector(
            onTap: onOpen,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              decoration: AppFieldStyle.box(filled).copyWith(
                color: fill,
                border: Border.all(
                  color: open || emphasized
                      ? AppColors.visitGreen
                      : AppFieldStyle.edge,
                  width: open || emphasized ? 1.5 : 1,
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: checkedIds == null ? 0 : 12,
                          ),
                          child: Text(
                            filled ? value : hint,
                            maxLines: checkedIds == null ? 1 : null,
                            overflow: checkedIds == null
                                ? TextOverflow.ellipsis
                                : null,
                            style: AppFieldStyle.textStyle(filled),
                          ),
                        ),
                      ),
                      Icon(
                        open
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppFieldStyle.caret,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (open) ...<Widget>[
          const SizedBox(height: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: AppColors.homeCardBorder),
            ),
            child: _optionList(),
          ),
        ],
      ],
    );
    if (!open || onTapOutside == null) {
      return menu;
    }
    return TapRegion(onTapUpOutside: (_) => onTapOutside!(), child: menu);
  }

  Widget _optionList() {
    final Widget list = Column(
      children: <Widget>[
        if (panelHint != null && panelHint!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                panelHint!,
                style: AppText.listSubtitle.copyWith(fontSize: 15),
              ),
            ),
          ),
        for (final AppSelectOption option in options)
          _AppSelectRow(
            option: option,
            selected:
                checkedIds?.contains(option.id) ?? option.id == selectedId,
            checkbox: checkedIds != null,
            onTap: option.enabled ? () => onSelect(option.id) : null,
          ),
      ],
    );
    if (options.length <= 6) {
      return list;
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 280),
      child: SingleChildScrollView(child: list),
    );
  }
}

class _AppSelectRow extends StatelessWidget {
  const _AppSelectRow({
    required this.option,
    required this.selected,
    required this.checkbox,
    required this.onTap,
  });

  final AppSelectOption option;
  final bool selected;
  final bool checkbox;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget title = Text(
      option.label,
      style: AppText.listTitle.copyWith(
        fontSize: 15,
        color: selected ? AppColors.primary : AppColors.textSecondary,
      ),
    );
    final Widget row = GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ColoredBox(
        color: selected ? AppColors.greenBackground : AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: <Widget>[
              if (checkbox) ...<Widget>[
                AppCheckbox(value: selected),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: option.subtitle.isEmpty
                    ? title
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          title,
                          const SizedBox(height: 2),
                          Text(
                            option.subtitle,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
              ),
              if (option.badge.isNotEmpty) ...<Widget>[
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.statusFill,
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(
                      option.badge,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
              if (selected && !checkbox)
                const Icon(Icons.check, color: AppColors.primary, size: 18),
            ],
          ),
        ),
      ),
    );
    if (option.enabled) {
      return checkbox ? Semantics(checked: selected, child: row) : row;
    }
    return Semantics(enabled: false, child: row);
  }
}
