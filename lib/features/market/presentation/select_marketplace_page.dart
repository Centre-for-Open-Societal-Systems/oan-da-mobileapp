import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/option_row.dart';
import '../data/market_catalog.dart';

class SelectMarketplacePage extends StatelessWidget {
  const SelectMarketplacePage({super.key, this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.selectMarketplace),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                for (final Marketplace market in marketplaces) ...<Widget>[
                  OptionRow(
                    title: market.nameOf(marketAmharic(l10n)),
                    subtitle: marketplaceLine(l10n, market, withDays: false),
                    selected: market.id == selectedId,
                    bordered: market.id != selectedId,
                    onTap: () => Navigator.of(context).pop(market.id),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
