import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../weather/weather_models.dart';

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity, required this.label});

  final AlertSeverity severity;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (severity) {
      AlertSeverity.high => (AppColors.warningFill, AppColors.warningText),
      AlertSeverity.medium => (
        AppColors.greenBackground,
        AppColors.toggleOnEnd,
      ),
      AlertSeverity.low => (AppColors.disabledFill, AppColors.textPrimary),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
