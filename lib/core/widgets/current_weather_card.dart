import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../../features/weather/data/weather_code.dart';
import '../../features/weather/data/weather_models.dart';

/// Green conditions card. The list uses the summary. The detail page also
/// shows the next hours inside the same card.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.title,
    required this.current,
    required this.humidityLabel,
    required this.rainLabel,
    this.hourly = const <HourlyForecast>[],
    this.onTap,
  });

  final String title;
  final CurrentWeather current;
  final String humidityLabel;
  final String rainLabel;
  final List<HourlyForecast> hourly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final WeatherVisual visual = mapWeatherCode(current.weatherCode);
    final Widget card = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppColors.greenSurfaceGradient,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: AppText.onGreen.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _titleCase(visual.label),
                            style: AppText.onGreen.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _degreesC(current.temperatureC),
                      style: AppText.onGreen.copyWith(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ],
                ),
                if (hourly.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (final HourlyForecast hour in hourly)
                        _Hour(hour: hour),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '$humidityLabel: ${_percent(current.humidityPercent)}    $rainLabel: ${_percent(current.rainPercent)}',
            style: AppText.listSubtitle.copyWith(fontSize: 12, height: 1.2),
          ),
        ),
      ],
    );

    return RepaintBoundary(
      child: Semantics(
        button: onTap != null,
        label: title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: card,
        ),
      ),
    );
  }
}

class _Hour extends StatelessWidget {
  const _Hour({required this.hour});

  final HourlyForecast hour;

  @override
  Widget build(BuildContext context) {
    final WeatherVisual visual = mapWeatherCode(hour.weatherCode);
    return Column(
      children: <Widget>[
        Text(
          formatHourLabel(hour.time),
          style: AppText.onGreen.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Icon(visual.icon, color: AppColors.onFilled, size: 18),
        const SizedBox(height: 8),
        Text(
          _degrees(hour.temperatureC),
          style: AppText.onGreen.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

/// `9AM`, `12PM`, `1PM`.
String formatHourLabel(DateTime time) {
  final int hour = time.hour;
  final int shown = hour % 12 == 0 ? 12 : hour % 12;
  final String suffix = hour < 12 ? 'AM' : 'PM';
  return '$shown$suffix';
}

String _titleCase(String value) {
  return value
      .split(' ')
      .map((String word) {
        if (word.isEmpty) {
          return word;
        }
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}

String _degreesC(int? value) => value == null ? '—' : '$value°C';

String _degrees(int? value) => value == null ? '—' : '$value°';

String _percent(int? value) => value == null ? '—' : '$value%';
