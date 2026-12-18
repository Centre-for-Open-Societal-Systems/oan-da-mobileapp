import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// White action row used on More and other lists.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.showChevron = true,
    this.subtitleMaxLines = 2,
    this.labelMaxLines = 1,
    this.showSubtitle = false,
    this.showIcon = true,
    this.showIconWell = true,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final bool showChevron;
  final int subtitleMaxLines;
  final int labelMaxLines;
  final bool showSubtitle;
  final bool showIcon;
  final bool showIconWell;
  final VoidCallback? onTap;

  static const double iconBox = 40;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: <Widget>[
                  if (showIcon) ...<Widget>[
                    if (showIconWell)
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AppColors.greenBackground,
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        child: SizedBox(
                          width: iconBox,
                          height: iconBox,
                          child: Icon(
                            icon,
                            color: AppColors.toggleOnEnd,
                            size: 22,
                          ),
                        ),
                      )
                    else
                      Icon(icon, color: AppColors.primary, size: 22),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          label,
                          maxLines: labelMaxLines,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle,
                        ),
                        if (showSubtitle && subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: subtitleMaxLines,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle,
                          ),
                        ],
                      ],
                    ),
                  ),
                  ?trailing,
                  if (showChevron)
                    Icon(Icons.chevron_right, color: AppTone.muted, size: 22),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
