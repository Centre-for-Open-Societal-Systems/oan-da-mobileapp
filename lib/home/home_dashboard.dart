import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/notice_banner.dart';
import '../widgets/price_tile.dart';
import '../widgets/service_grid.dart';

/// Offline home content. Built from the active locale, with no network read.
class HomeDashboard {
  const HomeDashboard({
    required this.brandMark,
    required this.brandTitle,
    required this.notificationsLabel,
    required this.profileLabel,
    required this.welcome,
    required this.location,
    required this.liveWeather,
    required this.city,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.rain,
    required this.servicesTitle,
    required this.services,
    required this.notices,
    required this.pricesTitle,
    required this.viewAllLabel,
    required this.prices,
  });

  factory HomeDashboard.from(AppLocalizations l10n) {
    return HomeDashboard(
      brandMark: l10n.brandMark,
      brandTitle: l10n.brandTitle,
      notificationsLabel: l10n.notifications,
      profileLabel: l10n.profile,
      welcome: l10n.welcomeBack,
      location: l10n.woredaLine,
      liveWeather: l10n.liveWeather,
      city: l10n.weatherCity,
      temperature: l10n.weatherTemp,
      condition: l10n.weatherCondition,
      humidity: l10n.humidityLine,
      rain: l10n.rainChanceLine,
      servicesTitle: l10n.quickActions,
      services: <ServiceItem>[
        ServiceItem(
          id: 'weather',
          icon: Icons.wb_sunny_outlined,
          label: l10n.weatherForecast,
        ),
        ServiceItem(
          id: 'pest',
          icon: Icons.bug_report_outlined,
          label: l10n.pestId,
        ),
        ServiceItem(
          id: 'market',
          icon: Icons.shopping_cart_outlined,
          label: l10n.marketAction,
        ),
        ServiceItem(
          id: 'assistant',
          icon: Icons.chat_bubble_outline,
          label: l10n.assistantAction,
        ),
        ServiceItem(
          id: 'credit',
          icon: Icons.account_balance_outlined,
          label: l10n.navCredit,
        ),
        ServiceItem(
          id: 'consents',
          icon: Icons.shield_outlined,
          label: l10n.dataConsents,
        ),
        ServiceItem(
          id: 'grievances',
          icon: Icons.error_outline,
          label: l10n.grievances,
        ),
        ServiceItem(
          id: 'library',
          icon: Icons.menu_book_outlined,
          label: l10n.library,
        ),
        ServiceItem(id: 'faq', icon: Icons.help_outline, label: l10n.navFaq),
        ServiceItem(
          id: 'profile',
          icon: Icons.person_outline,
          label: l10n.profile,
        ),
        ServiceItem(
          id: 'settings',
          icon: Icons.settings_outlined,
          label: l10n.settings,
        ),
      ],
      notices: <NoticeBannerData>[
        NoticeBannerData(
          icon: Icons.info_outline,
          label: l10n.reviewDataSharing,
          background: AppColors.warningFill,
          foreground: AppColors.warningText,
        ),
        NoticeBannerData(
          icon: Icons.account_balance_outlined,
          label: l10n.checkCreditEligibility,
          background: AppColors.greenBackground,
          foreground: AppColors.toggleOnEnd,
        ),
      ],
      pricesTitle: l10n.trendingPrices,
      viewAllLabel: l10n.viewAll,
      prices: <PriceQuote>[
        PriceQuote(
          title: l10n.priceTeffTitle,
          subtitle: l10n.priceTeffSubtitle,
          amount: l10n.priceTeffAmount,
          unit: l10n.priceUnit,
          change: l10n.priceTeffChange,
          positive: true,
        ),
        PriceQuote(
          title: l10n.priceMaizeTitle,
          subtitle: l10n.priceMaizeSubtitle,
          amount: l10n.priceMaizeAmount,
          unit: l10n.priceUnit,
          change: l10n.priceMaizeChange,
          positive: false,
        ),
        PriceQuote(
          title: l10n.priceWheatTitle,
          subtitle: l10n.priceWheatSubtitle,
          amount: l10n.priceWheatAmount,
          unit: l10n.priceUnit,
          change: l10n.priceWheatChange,
          positive: true,
        ),
      ],
    );
  }

  final String brandMark;
  final String brandTitle;
  final String notificationsLabel;
  final String profileLabel;
  final String welcome;
  final String location;
  final String liveWeather;
  final String city;
  final String temperature;
  final String condition;
  final String humidity;
  final String rain;
  final String servicesTitle;
  final List<ServiceItem> services;
  final List<NoticeBannerData> notices;
  final String pricesTitle;
  final String viewAllLabel;
  final List<PriceQuote> prices;
}
