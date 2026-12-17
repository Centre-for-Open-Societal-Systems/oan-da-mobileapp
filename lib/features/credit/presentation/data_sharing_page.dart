import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/setting_switch_row.dart';
import '../application/credit_consent.dart';

class DataSharingPage extends ConsumerWidget {
  const DataSharingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool income = ref.watch(incomeConsentProvider);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.manageDataSharing),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                SettingSwitchRow(
                  title: l10n.cropDataConsent,
                  subtitle: l10n.lendersNeed,
                  value: true,
                  onChanged: (_) {},
                ),
                const SizedBox(height: 10),
                SettingSwitchRow(
                  title: l10n.landRegistryConsent,
                  subtitle: l10n.lendersNeed,
                  value: true,
                  onChanged: (_) {},
                ),
                const SizedBox(height: 10),
                SettingSwitchRow(
                  title: l10n.grantIncomeConsent,
                  subtitle: l10n.incomeConsentBanner,
                  value: income,
                  onChanged: (bool value) {
                    ref.read(incomeConsentProvider.notifier).setGranted(value);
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
