import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../faq/presentation/faq_page.dart';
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
              home.welcome,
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
                _WelcomeRow(home: home),
                const SizedBox(height: 16),
                EthiopiaClock(label: home.liveWeather),
                const SizedBox(height: 8),
                WeatherCard(
                  city: home.city,
                  temperature: home.temperature,
                  condition: home.condition,
                  humidity: home.humidity,
                  rain: home.rain,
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
  const _WelcomeRow({required this.home});

  final HomeDashboard home;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(home.welcome, style: AppText.pageTitle),
        const SizedBox(height: 4),
        Text(home.location, style: AppText.listSubtitle),
      ],
    );
  }
}
