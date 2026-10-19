import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/status_screen.dart';
import '../../../core/widgets/current_weather_card.dart';
import '../../../core/widgets/forecast_row.dart';
import '../../../core/widgets/section_header.dart';
import '../application/saved_cities.dart';
import '../data/weather_models.dart';
import 'weather_scaffold.dart';

/// Hourly strip and 7-day forecast for one city.
class CityForecastPage extends ConsumerWidget {
  const CityForecastPage({super.key, required this.city, required this.home});

  final City city;
  final bool home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<WeatherReport> report = ref.watch(
      cityReportProvider(city.id),
    );
    final String title = home ? l10n.myLocation : city.name;
    final String cardTitle = home
        ? '${city.name} ${l10n.homeSuffix}'
        : city.name;

    return WeatherScaffold(
      light: true,
      title: title,
      body: report.when(
        loading: () => LoadingSkeleton(label: l10n.loadingEllipsis),
        error: (_, _) => StatusView(
          icon: Icons.info_outline,
          title: l10n.somethingWentWrong,
          message: l10n.tryAgainMoment,
          primaryLabel: l10n.retry,
          onPrimary: () => ref.invalidate(cityReportProvider(city.id)),
          tone: StatusTone.error,
        ),
        data: (WeatherReport data) {
          final List<HourlyForecast> hours = data.hourly.take(6).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: <Widget>[
              CurrentWeatherCard(
                title: cardTitle,
                current: data.current,
                humidityLabel: l10n.humidityLabel,
                rainLabel: l10n.rainLabel,
                hourly: hours,
              ),
              const SizedBox(height: 20),
              SectionHeader(title: l10n.sevenDayForecast),
              const SizedBox(height: 12),
              for (final DailyForecast day in data.daily) ...<Widget>[
                ForecastRow(day: day),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

