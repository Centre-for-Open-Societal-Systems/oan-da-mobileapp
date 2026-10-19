import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import 'application_history_page.dart';
import 'application_page.dart';
import 'data_sharing_page.dart';
import 'loan_offers_page.dart';

class CreditHomePage extends StatelessWidget {
  const CreditHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.navCredit,
            spoken: <String>[
              l10n.navCredit,
              l10n.needLoans,
              l10n.creditIntro,
              l10n.browseLoanOffers,
              l10n.startApplication,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: <Widget>[
                const Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.primary,
                  size: 42,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.needLoans,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.creditIntro,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 20),
                MenuRow(
                  icon: Icons.account_balance_outlined,
                  label: l10n.browseLoanOffers,
                  subtitle: l10n.browseLoanOffersHint,
                  onTap: () => _open(context, const LoanOffersPage()),
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.description_outlined,
                  label: l10n.startApplication,
                  subtitle: l10n.applyInSteps,
                  onTap: () => _open(context, const ApplicationPage()),
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.shield_outlined,
                  label: l10n.manageDataSharing,
                  subtitle: l10n.lendersNeed,
                  onTap: () => _open(context, const DataSharingPage()),
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.description_outlined,
                  label: l10n.yourApplications,
                  subtitle: l10n.viewHistory,
                  onTap: () => _open(context, const ApplicationHistoryPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
