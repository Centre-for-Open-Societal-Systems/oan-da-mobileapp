import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/local_account.dart';
import '../../faq/presentation/faq_page.dart';
import '../../profile/application/farmer_profile.dart';
import '../../profile/application/remote_profile.dart';
import '../../profile/presentation/profile_page.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../notifications/presentation/notifications_page.dart';
import '../../settings/application/app_preferences.dart';
import '../../settings/presentation/settings_page.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/brand_header.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/price_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/service_grid.dart';
import '../../../core/widgets/weather_card.dart';
import '../../consents/presentation/consents_home_page.dart';
import '../../grievances/presentation/grievances_home_page.dart';
import '../../library/presentation/library_home_page.dart';
import '../../credit/presentation/credit_home_page.dart';
import '../../market/presentation/market_home_page.dart';
import '../../market/presentation/market_prices_page.dart';
import '../../pest_id/presentation/home_screen.dart';
import '../../weather/data/weather_cities.dart';
import '../../weather/data/weather_models.dart';
import '../../weather/presentation/city_forecast_page.dart';
import '../../weather/presentation/weather_forecast_page.dart';
import '../../../core/utils/ethiopia_clock.dart';
import '../domain/home_dashboard.dart';
import '../application/home_providers.dart';

/// Home screen. Content comes from [homeDashboardProvider] and stays offline.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeDashboard home = ref.watch(homeDashboardProvider);
    final int serviceColumns = ref.watch(appPreferencesProvider).homeColumns;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String welcome = _welcomeLine(ref, l10n, home.welcome);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          BrandHeader(
            mark: home.brandMark,
            title: home.brandTitle,
            notificationsLabel: home.notificationsLabel,
            profileLabel: home.profileLabel,
            readScreenLabel: l10n.readScreen,
            spoken: <String>[
              welcome,
              home.location,
              home.liveWeather,
              home.city,
              home.temperature,
              home.condition,
              home.humidity,
              home.rain,
              home.servicesTitle,
              for (final ServiceItem item in home.services) item.label,
              for (final NoticeBannerData notice in home.notices) notice.label,
              home.pricesTitle,
              for (final PriceQuote quote in home.prices)
                '${quote.title} ${quote.amount}',
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _WelcomeRow(welcome: welcome, location: home.location),
                const SizedBox(height: 16),
                EthiopiaClock(label: home.liveWeather),
                const SizedBox(height: 8),
                WeatherCard(
                  city: home.city,
                  temperature: home.temperature,
                  condition: home.condition,
                  humidity: home.humidity,
                  rain: home.rain,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CityForecastPage(
                          city: cityById(const <City>[], City.defaultId),
                          home: true,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                SectionHeader(title: home.servicesTitle),
                const SizedBox(height: 4),
                ServiceGrid(
                  items: home.services,
                  columns: serviceColumns,
                  onTap: (int index) {
                    switch (home.services[index].id) {
                      case 'weather':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WeatherForecastPage(),
                          ),
                        );
                      case 'pest':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PestHomeScreen(),
                          ),
                        );
                      case 'market':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const MarketHomePage(),
                          ),
                        );
                      case 'credit':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            settings: const RouteSettings(
                              name: CreditHomePage.routeName,
                            ),
                            builder: (_) => const CreditHomePage(),
                          ),
                        );
                      case 'consents':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ConsentsHomePage(),
                          ),
                        );
                      case 'grievances':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const GrievancesHomePage(),
                          ),
                        );
                      case 'library':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LibraryHomePage(),
                          ),
                        );
                      case 'faq':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FaqPage(),
                          ),
                        );
                      case 'profile':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FarmerProfilePage(),
                          ),
                        );
                      case 'settings':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsPage(),
                          ),
                        );
                      case 'notifications':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const NotificationsPage(),
                          ),
                        );
                    }
                  },
                ),
                const SizedBox(height: 16),
                for (
                  int index = 0;
                  index < home.notices.length;
                  index++
                ) ...<Widget>[
                  NoticeBanner(
                    data: home.notices[index],
                    onTap: switch (home.notices[index].id) {
                      'consents' => () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ConsentsHomePage(),
                          ),
                        );
                      },
                      _ => () {},
                    },
                  ),
                  if (index != home.notices.length - 1)
                    const SizedBox(height: 10),
                ],
                const SizedBox(height: 12),
                SectionHeader(
                  title: home.pricesTitle,
                  actionLabel: home.viewAllLabel,
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MarketPricesPage(),
                      ),
                    );
                  },
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(18)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: <Widget>[
                        for (
                          int index = 0;
                          index < home.prices.length;
                          index++
                        ) ...<Widget>[
                          PriceTile(quote: home.prices[index]),
                          if (index != home.prices.length - 1)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.buttonBorder,
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeRow extends StatelessWidget {
  const _WelcomeRow({required this.welcome, required this.location});

  final String welcome;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(welcome, style: AppText.pageTitle),
        const SizedBox(height: 4),
        Text(location, style: AppText.listSubtitle),
      ],
    );
  }
}

/// Signed-in farmer name, or empty when this phone still has the sample greeting.
String _signedInName(WidgetRef ref) {
  final ProfileSnapshot? remote = ref.watch(remoteProfileProvider).value;
  final String dashName = remote?.dashboard?.name.trim() ?? '';
  if (dashName.isNotEmpty) {
    return dashName;
  }
  final String remoteName = remote?.profile?.fullName.trim() ?? '';
  if (remoteName.isNotEmpty) {
    return remoteName;
  }
  final FarmerProfile? profile = ref.watch(farmerProfileProvider).value;
  if (profile != null && profile.saved) {
    final String saved = profile.name.trim();
    if (saved.isNotEmpty) {
      return saved;
    }
  }
  return ref.watch(localAccountProvider).value?.fullName.trim() ?? '';
}

String _welcomeLine(WidgetRef ref, AppLocalizations l10n, String fallback) {
  final String name = _firstName(_signedInName(ref));
  if (name.isNotEmpty) {
    return l10n.welcomeBackNamed(name);
  }
  final bool settled =
      _settled(ref.watch(farmerProfileProvider)) &&
      _settled(ref.watch(localAccountProvider));
  if (!settled) {
    return '';
  }
  return fallback;
}

bool _settled(AsyncValue<Object?> value) {
  return value.hasValue || value.hasError;
}

String _firstName(String name) {
  final String trimmed = name.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  return trimmed.split(RegExp(r'\s+')).first;
}
