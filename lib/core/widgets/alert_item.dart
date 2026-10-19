import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../../features/weather/data/weather_models.dart';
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
    return Row(
      children: <Widget>[
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.greenBackground,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox.square(
            dimension: 40,
            child: Icon(_icon(alert.icon), color: AppColors.primary, size: 22),
          ),
        ),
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
    );
  }
}

IconData _icon(String name) {
  switch (name) {
    case 'bell':
      return Icons.notifications_none_outlined;
    case 'rain':
    case 'frost':
      return Icons.water_drop_outlined;
    case 'heat':
      return Icons.wb_sunny_outlined;
    default:
      return Icons.cloud_outlined;
  }
}
