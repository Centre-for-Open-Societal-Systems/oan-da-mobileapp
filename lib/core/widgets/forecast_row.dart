import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../../features/weather/data/weather_code.dart';
import '../../features/weather/data/weather_models.dart';

class ForecastRow extends StatelessWidget {
  const ForecastRow({super.key, required this.day});

  final DailyForecast day;

  @override
  Widget build(BuildContext context) {
    final WeatherVisual visual = mapWeatherCode(day.weatherCode);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.greenBackground,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: SizedBox.square(
                dimension: 40,
                child: Icon(visual.icon, color: AppColors.primary, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(day.dayName, style: AppText.listTitle),
                  const SizedBox(height: 2),
                  Text(visual.label, style: AppText.listSubtitle),
                ],
              ),
            ),
            Text(
              '${_degree(day.maxC)} / ${_degree(day.minC)}',
              style: AppText.price.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

String _degree(int? value) => value == null ? '—' : '$value°';
