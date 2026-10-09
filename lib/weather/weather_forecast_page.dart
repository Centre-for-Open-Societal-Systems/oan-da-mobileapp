import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/app_button.dart';
import '../widgets/city_selector.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_row.dart';
import '../widgets/section_header.dart';
import 'select_city_page.dart';
import 'weather_alerts_page.dart';
import 'weather_models.dart';
import 'weather_providers.dart';
import 'weather_scaffold.dart';

class WeatherForecastPage extends ConsumerWidget {
  const WeatherForecastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<City> city = ref.watch(selectedCityProvider);
    final AsyncValue<WeatherReport> forecast = ref.watch(cityForecastProvider);
    return WeatherScaffold(
      title: l10n.weatherForecast,
      actionLabel: '${l10n.weatherAlerts} →',
      onAction: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const WeatherAlertsPage()),
        );
      },
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          CitySelector(
            cityName: city.value?.name ?? l10n.weatherCity,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SelectCityPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          ..._body(context, ref, l10n, forecast),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    AsyncValue<WeatherReport> forecast,
  ) {
    final WeatherReport? report = forecast.value;
    if (forecast.isLoading && report == null) {
      return const <Widget>[_WeatherSkeleton()];
    }
    if (forecast.hasError && report == null) {
      return <Widget>[
        Text(l10n.weatherLoadError, style: AppText.listTitle),
        const SizedBox(height: 16),
        AppButton(
          label: l10n.retry,
          onPressed: () => ref.read(cityForecastProvider.notifier).retry(),
        ),
      ];
    }
    if (report == null) {
      return const <Widget>[_WeatherSkeleton()];
    }
    final int minutes = DateTime.now().difference(report.updatedAt).inMinutes;
    return <Widget>[
      CurrentWeatherCard(
        cityName: report.cityName,
        current: report.current,
        humidityLabel: l10n.humidityLabel,
        rainLabel: l10n.rainLabel,
      ),
      if (report.fromCache) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          l10n.updatedMinutesAgo(minutes < 0 ? 0 : minutes),
          style: AppText.meta,
        ),
      ],
      const SizedBox(height: 20),
      SectionHeader(title: l10n.sevenDayForecast),
      const SizedBox(height: 8),
      for (final DailyForecast day in report.daily) ...<Widget>[
        ForecastRow(day: day),
        const SizedBox(height: 8),
      ],
    ];
  }
}

class _WeatherSkeleton extends StatelessWidget {
  const _WeatherSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: <Widget>[
        _Block(height: 148),
        SizedBox(height: 20),
        _Block(height: 20, width: 160),
        SizedBox(height: 8),
        _Block(height: 64),
        SizedBox(height: 8),
        _Block(height: 64),
        SizedBox(height: 8),
        _Block(height: 64),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.disabledFill,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: SizedBox(height: height, width: width ?? double.infinity),
      ),
    );
  }
}
