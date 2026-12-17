import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../../features/weather/data/weather_models.dart';

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity, required this.label});

  final AlertSeverity severity;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (severity) {
      AlertSeverity.high => (AppColors.warningFill, AppColors.warningText),
      AlertSeverity.medium => (AppColors.creditFill, AppColors.primary),
      AlertSeverity.low => (AppColors.greenBackground, AppColors.toggleOnEnd),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
