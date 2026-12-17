import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/screen_app_bar.dart';
import 'market_prices_page.dart';
import 'marketplaces_page.dart';

/// Entry for checking prices and market places.
class MarketHomePage extends StatelessWidget {
  const MarketHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.marketPlace,
            spoken: <String>[
              l10n.marketPlace,
              l10n.marketPlaceTitle,
              l10n.marketPlaceSubtitle,
              l10n.crops,
              l10n.livestock,
              l10n.marketPlaces,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
              children: <Widget>[
                const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.primary,
                  size: 42,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.marketPlaceTitle,
                  textAlign: TextAlign.center,
                  style: AppText.welcome,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.marketPlaceSubtitle,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle,
                ),
                const SizedBox(height: 20),
                _LinkCard(
                  rows: <_Link>[
                    _Link(
                      title: l10n.crops,
                      subtitle: l10n.cropsHint,
                      page: const MarketPricesPage(),
                    ),
                    _Link(
                      title: l10n.livestock,
                      page: const MarketPricesPage(crops: false),
                    ),
                    _Link(
                      title: l10n.marketPlaces,
                      subtitle: l10n.marketPlacesHint,
                      page: const MarketplacesPage(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Link {
  const _Link({required this.title, this.subtitle, required this.page});

  final String title;
  final String? subtitle;
  final Widget page;
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.rows});

  final List<_Link> rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < rows.length; index++) ...<Widget>[
            if (index > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.buttonBorder),
            _LinkRow(link: rows[index]),
          ],
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.link});

  final _Link link;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: link.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => link.page),
          );
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(link.title, style: AppText.listTitle),
                      if (link.subtitle != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(link.subtitle!, style: AppText.listSubtitle),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppTone.muted, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
