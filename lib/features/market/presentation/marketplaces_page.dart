import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../data/market_catalog.dart';

class MarketplacesPage extends StatelessWidget {
  const MarketplacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool amharic = marketAmharic(l10n);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.marketplaces),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                Text(l10n.browseMarkets, style: AppText.listSubtitle),
                const SizedBox(height: 12),
                for (final Marketplace market in marketplaces) ...<Widget>[
                  MenuRow(
                    icon: Icons.shopping_bag_outlined,
                    label: market.nameOf(amharic),
                    subtitle: marketplaceLine(l10n, market, withDays: true),
                    showSubtitle: true,
                    onTap: () {},
                  ),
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
