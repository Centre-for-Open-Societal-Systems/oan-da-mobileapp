import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../data/consent_catalog.dart';

class SharingHistoryPage extends StatelessWidget {
  const SharingHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<ConsentHistoryItem> items = consentHistory(l10n);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.sharingHistory),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                for (final ConsentHistoryItem item in items) ...<Widget>[
                  MenuRow(
                    icon: item.icon,
                    label: item.title,
                    subtitle: item.subtitle,
                    showChevron: false,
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
