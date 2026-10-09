import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../faq/faq_page.dart';
import '../profile/profile_page.dart';
import '../prompts/app_prompts.dart';
import '../settings/settings_page.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/brand_header.dart';
import '../widgets/notice_banner.dart';
import '../widgets/price_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/service_grid.dart';
import '../widgets/weather_card.dart';
import '../more/more_page.dart';
import '../weather/weather_forecast_page.dart';
import 'ethiopia_clock.dart';
import 'home_dashboard.dart';
import 'home_providers.dart';

/// Home screen. Content comes from [homeDashboardProvider] and stays offline.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeDashboard home = ref.watch(homeDashboardProvider);
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: Column(
        children: <Widget>[
          BrandHeader(
            mark: home.brandMark,
            title: home.brandTitle,
            notificationsLabel: home.notificationsLabel,
            profileLabel: home.profileLabel,
            onNotifications: () => AppPrompts.notifications(context, ref),
            onProfile: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const MorePage()));
            },
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _WelcomeRow(home: home),
                const SizedBox(height: 16),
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
                  onTap: (int index) {
                    switch (home.services[index].id) {
                      case 'weather':
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WeatherForecastPage(),
                          ),
                        );
                      case 'pest':
                        AppPrompts.camera(context);
                      case 'market':
                        AppPrompts.location(context);
                      case 'credit':
                        AppPrompts.submitApplication(context);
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
                    }
                  },
                ),
                const SizedBox(height: 16),
                for (
                  int index = 0;
                  index < home.notices.length;
                  index++
                ) ...<Widget>[
                  NoticeBanner(data: home.notices[index], onTap: () {}),
                  if (index != home.notices.length - 1)
                    const SizedBox(height: 10),
                ],
                const SizedBox(height: 12),
                SectionHeader(
                  title: home.pricesTitle,
                  actionLabel: home.viewAllLabel,
                  onAction: () {},
                ),
                for (final PriceQuote quote in home.prices) ...<Widget>[
                  PriceTile(quote: quote),
                  const SizedBox(height: 10),
                ],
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(home.welcome, style: AppText.welcome),
              const SizedBox(height: 4),
              Text(home.location, style: AppText.listSubtitle),
            ],
          ),
        ),
        const SizedBox(width: 12),
        EthiopiaClock(label: home.liveWeather),
      ],
    );
  }
}
