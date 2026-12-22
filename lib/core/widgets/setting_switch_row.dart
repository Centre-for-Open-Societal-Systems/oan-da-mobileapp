import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_toggle.dart';

/// Title, short hint, and [AppToggle] on a white card.
class SettingSwitchRow extends StatelessWidget {
  const SettingSwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppText.listTitle),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppText.listSubtitle),
                  ],
                ),
              ),
            ),
            AppToggle(
              value: value,
              onChanged: onChanged,
              semanticLabel: '$title. $subtitle',
            ),
          ],
        ),
      ),
    );
  }
}
