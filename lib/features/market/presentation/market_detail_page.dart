import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../data/market_catalog.dart';

class MarketDetailPage extends StatelessWidget {
  const MarketDetailPage({super.key, required this.gradeId});

  final String gradeId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MarketGrade? grade = gradeById(gradeId);
    if (grade == null) {
      return Scaffold(
        backgroundColor: pageBackground(context),
        body: LightAppBar(title: l10n.marketPrices),
      );
    }
    final bool amharic = marketAmharic(l10n);
    final String title = gradeTitle(l10n, grade);
    final String change = formatChange(grade.weeklyChange);
    final Color changeFill = grade.weeklyChange >= 0
        ? AppColors.buttonFill
        : AppColors.priceDown;
    final List<NearbyMarket> nearby = nearbyFor(grade);

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: title),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: Text(title, style: AppText.welcome)),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: changeFill,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          change,
                          style: AppText.priceChange.copyWith(
                            color: AppColors.onFilled,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.pricesFeedLine, style: AppText.listSubtitle),
                const SizedBox(height: 12),
                DetailLine(
                  label: l10n.marketField,
                  value: gradeMarketLine(l10n, grade),
                ),
                DetailLine(
                  label: l10n.priceField,
                  value: '${formatGrouped(grade.price)} ${gradeUnit(l10n, grade)}',
                ),
                DetailLine(
                  label: l10n.weeklyChange,
                  value: change,
                  valueColor: grade.weeklyChange >= 0
                      ? AppTone.positive
                      : AppTone.negative,
                ),
                DetailLine(
                  label: l10n.regionField,
                  value: regionName(l10n, grade.regionId),
                ),
                DetailLine(
                  label: l10n.lastUpdated,
                  value: grade.updatedOf(amharic),
                ),
                const SizedBox(height: 16),
                Text(l10n.nearbyMarkets, style: AppText.section),
                const SizedBox(height: 8),
                for (final NearbyMarket stop in nearby) ...<Widget>[
                  MenuRow(
                    icon: Icons.shopping_bag_outlined,
                    label: stop.nameOf(amharic),
                    subtitle: stop.hubOf(amharic),
                    showChevron: false,
                    trailing: Text(
                      formatGrouped(stop.price),
                      style: AppText.listTitle,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                AppButton.secondary(
                  label: l10n.setPriceAlert,
                  trailing: Icons.notifications_none,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.priceAlertSaved)),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
