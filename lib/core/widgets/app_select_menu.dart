import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_field_style.dart';
import '../theme/app_text.dart';

/// One choice in [AppSelectMenu].
class AppSelectOption {
  const AppSelectOption({required this.id, required this.label});

  final String id;
  final String label;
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

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label.isNotEmpty) ...<Widget>[
          Text(label, style: AppText.listTitle.copyWith(fontSize: 13)),
          const SizedBox(height: 8),
        ],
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
                      child: Text(
                        filled ? value : hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFieldStyle.textStyle(filled),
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
            label: option.label,
            selected: option.id == selectedId,
            onTap: () => onSelect(option.id),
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    fontSize: 15,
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
