import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../weather/weather_code.dart';
import '../weather/weather_models.dart';

/// Green current-conditions card used on the forecast screen.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.cityName,
    required this.current,
    required this.humidityLabel,
    required this.rainLabel,
  });

  final String cityName;
  final CurrentWeather current;
  final String humidityLabel;
  final String rainLabel;

  @override
  Widget build(BuildContext context) {
    final WeatherVisual visual = mapWeatherCode(current.weatherCode);
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.greenSurfaceGradient,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          cityName,
                          style: AppText.onGreen.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _degrees(current.temperatureC),
                          style: AppText.onGreen.copyWith(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                        Text(visual.label, style: AppText.onGreen),
                      ],
                    ),
                  ),
                  Icon(visual.icon, color: AppColors.onFilled, size: 40),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '$humidityLabel: ${_percent(current.humidityPercent)}    $rainLabel: ${_percent(current.rainPercent)}',
                style: AppText.onGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _degrees(int? value) => value == null ? '—' : '$value°C';

String _percent(int? value) => value == null ? '—' : '$value%';
