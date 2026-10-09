import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Pill used to turn a crop or livestock choice on and off.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = true,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected
        ? AppColors.onFilled
        : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? AppColors.buttonFill : AppColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              border: selected
                  ? null
                  : Border.all(color: AppColors.buttonBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected && showCheck) ...<Widget>[
                    const Icon(
                      Icons.check,
                      size: 16,
                      color: AppColors.onFilled,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: AppText.listSubtitle.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
