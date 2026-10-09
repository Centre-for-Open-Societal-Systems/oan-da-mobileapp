import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../weather/weather_models.dart';
import 'severity_badge.dart';

class AlertItem extends StatelessWidget {
  const AlertItem({
    super.key,
    required this.alert,
    required this.severityLabel,
  });

  final WeatherAlert alert;
  final String severityLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Icon(_icon(alert.icon), color: AppColors.toggleOnEnd, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(alert.title, style: AppText.listTitle),
                  const SizedBox(height: 2),
                  Text(alert.subtitle, style: AppText.listSubtitle),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SeverityBadge(severity: alert.severity, label: severityLabel),
          ],
        ),
      ),
    );
  }
}

IconData _icon(String name) {
  switch (name) {
    case 'rain':
      return Icons.water_drop_outlined;
    case 'frost':
      return Icons.ac_unit;
    case 'heat':
      return Icons.wb_sunny_outlined;
    default:
      return Icons.cloud_outlined;
  }
}
