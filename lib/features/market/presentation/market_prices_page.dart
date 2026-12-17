import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/price_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../data/market_catalog.dart';
import 'market_detail_page.dart';

/// NMIS prices for crops or livestock. The region filter stays on this phone.
class MarketPricesPage extends ConsumerStatefulWidget {
  const MarketPricesPage({super.key, this.crops = true});

  final bool crops;

  @override
  ConsumerState<MarketPricesPage> createState() => _MarketPricesPageState();
}

class _MarketPricesPageState extends ConsumerState<MarketPricesPage> {
  String? _regionId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> regions = <String>[
      l10n.regionAll,
      for (final String id in priceFilterRegionIds) regionName(l10n, id),
    ];
    final int regionIndex = _regionId == null
        ? 0
        : priceFilterRegionIds.indexOf(_regionId!) + 1;
    final List<MarketGrade> visible = <MarketGrade>[
      for (final MarketGrade grade in marketGrades)
        if (grade.crop == widget.crops &&
            (_regionId == null || grade.regionId == _regionId))
          grade,
    ];
    final String title = widget.crops ? l10n.crops : l10n.livestock;

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: title),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                SectionHeader(
                  title: l10n.marketPrices,
                  titleStyle: AppText.section,
                  actionLabel: l10n.refresh,
                  onAction: () => setState(() => _regionId = null),
                ),
                Text(l10n.pricesAsOf, style: AppText.listSubtitle),
                const SizedBox(height: 12),
                ChipStrip(
                  labels: regions,
                  selectedIndex: regionIndex < 0 ? 0 : regionIndex,
                  padding: EdgeInsets.zero,
                  onSelected: (int index) {
                    setState(() {
                      _regionId = index == 0
                          ? null
                          : priceFilterRegionIds[index - 1];
                    });
                  },
                ),
                const SizedBox(height: 8),
                if (visible.isEmpty) ...<Widget>[
                  const SizedBox(height: 36),
                  EmptyState(
                    icon: Icons.shopping_cart_outlined,
                    title: l10n.noResults,
                    message: l10n.noResultsMessage,
                  ),
                  const SizedBox(height: 24),
                  AppButton.secondary(
                    label: l10n.clearFilters,
                    onPressed: () => setState(() => _regionId = null),
                  ),
                ],
                for (final MarketGrade grade in visible)
                  PriceTile(
                    quote: PriceQuote(
                      title: gradeName(l10n, grade),
                      subtitle: gradeSubtitle(l10n, grade),
                      amount: formatGrouped(grade.price),
                      unit: gradeUnit(l10n, grade),
                      change: formatChange(grade.weeklyChange),
                      positive: grade.weeklyChange >= 0,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MarketDetailPage(gradeId: grade.id),
                        ),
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
