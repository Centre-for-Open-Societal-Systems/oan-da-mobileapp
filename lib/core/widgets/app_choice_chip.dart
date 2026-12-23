import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Pill used wherever the app offers a single choice in a set.
///
/// Selected chips are a green fill with white text. Unselected chips are a
/// card fill with a 1 px #E6E8EA border. The label is 12 px at weight 500,
/// with 12 px horizontal and 7 px vertical padding.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Draws a check beside the label when this chip is selected.
  final bool showCheck;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 7,
  );

  static const Color unselectedBorder = Color(0xFFE6E8EA);

  @override
  Widget build(BuildContext context) {
    final Color fill = selected ? AppColors.buttonFill : AppTone.card;
    final Color foreground = selected ? AppColors.onFilled : AppTone.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: const BorderRadius.all(Radius.circular(100)),
            border: Border.all(
              color: selected ? AppColors.buttonFill : unselectedBorder,
              width: 1,
            ),
          ),
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected && showCheck) ...<Widget>[
                  Icon(Icons.check, size: 14, color: foreground),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontFamilyFallback: AppTheme.fontFamilyFallback,
                    color: foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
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
