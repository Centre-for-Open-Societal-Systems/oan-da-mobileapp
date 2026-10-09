import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../weather/weather_code.dart';
import '../weather/weather_models.dart';

class ForecastRow extends StatelessWidget {
  const ForecastRow({super.key, required this.day});

  final DailyForecast day;

  @override
  Widget build(BuildContext context) {
    final WeatherVisual visual = mapWeatherCode(day.weatherCode);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(visual.icon, color: AppColors.toggleOnEnd, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(day.dayName, style: AppText.listTitle),
                  Text(visual.label, style: AppText.listSubtitle),
                ],
              ),
            ),
            Text(
              '${_degree(day.maxC)} / ${_degree(day.minC)}',
              style: AppText.price,
            ),
          ],
        ),
      ),
    );
  }
}

String _degree(int? value) => value == null ? '—' : '$value°';
