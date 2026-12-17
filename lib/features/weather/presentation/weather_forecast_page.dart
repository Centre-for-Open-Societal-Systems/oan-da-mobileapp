import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/status_screen.dart';
import '../../../core/widgets/current_weather_card.dart';
import '../../../core/widgets/section_header.dart';
import '../application/saved_cities.dart';
import '../application/weather_providers.dart';
import '../data/weather_cities.dart';
import '../data/weather_models.dart';
import 'city_forecast_page.dart';
import 'select_city_page.dart';
import 'weather_alerts_page.dart';
import 'weather_scaffold.dart';

class WeatherForecastPage extends ConsumerWidget {
  const WeatherForecastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<City>> catalog = ref.watch(cityCatalogProvider);
    final AsyncValue<List<City>> saved = ref.watch(savedCitiesProvider);
    final City? home = catalog.value == null
        ? null
        : cityById(catalog.value!, City.defaultId);

    return WeatherScaffold(
      title: l10n.weatherForecast,
      body: catalog.isLoading && catalog.value == null
          ? LoadingSkeleton(label: l10n.loadingEllipsis)
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: <Widget>[
          SectionHeader(title: l10n.myLocation),
          const SizedBox(height: 12),
          if (home == null)
            const _Block(height: 108)
          else
            _CityCard(city: home, home: true),
          const SizedBox(height: 16),
          _AlertsBanner(
            label: l10n.weatherAlerts,
            detail: l10n.weatherAlertBanner,
          ),
          const SizedBox(height: 20),
          SectionHeader(title: l10n.otherCities),
          const SizedBox(height: 12),
          if (saved.isLoading && saved.value == null)
            const _Block(height: 108)
          else
            for (final City city in saved.value ?? const <City>[]) ...<Widget>[
              _CityCard(city: city, home: false),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 4),
          _AddCityButton(label: l10n.addCity),
        ],
      ),
    );
  }
}

class _CityCard extends ConsumerWidget {
  const _CityCard({required this.city, required this.home});

  final City city;
  final bool home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<WeatherReport> report = ref.watch(
      cityReportProvider(city.id),
    );
    final String title = home ? '${city.name} ${l10n.homeSuffix}' : city.name;
    return report.when(
      loading: () => const _Block(height: 108),
      error: (_, _) => StatusView(
        icon: Icons.info_outline,
        title: l10n.somethingWentWrong,
        message: l10n.tryAgainMoment,
        primaryLabel: l10n.retry,
        onPrimary: () => ref.invalidate(cityReportProvider(city.id)),
        tone: StatusTone.error,
        expanded: false,
      ),
      data: (WeatherReport data) {
        return CurrentWeatherCard(
          title: title,
          current: data.current,
          humidityLabel: l10n.humidityLabel,
          rainLabel: l10n.rainLabel,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CityForecastPage(city: city, home: home),
              ),
            );
          },
        );
      },
    );
  }
}

class _AlertsBanner extends StatelessWidget {
  const _AlertsBanner({required this.label, required this.detail});

  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WeatherAlertsPage()),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.warningFill,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            border: Border.all(color: AppColors.warningText),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warningText,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.warningText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: AppText.listSubtitle.copyWith(
                          color: AppColors.warningText,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.warningText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCityButton extends StatelessWidget {
  const _AddCityButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SelectCityPage()),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              child: Text(
                label,
                style: AppText.listTitle.copyWith(
                  color: AppColors.body,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.disabledFill,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: SizedBox(height: height, width: double.infinity),
    );
  }
}
