import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/notice_banner.dart';
import '../application/credit_consent.dart';
import '../application/loan_offers.dart';
import '../data/credit_catalog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/list_shimmer.dart';
import 'loan_offers_page.dart';

class EligibilityPage extends ConsumerWidget {
  const EligibilityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool incomeGranted = ref.watch(incomeConsentProvider);
    final List<LoanProduct> products = ref.watch(loanOffersProvider);
    final bool loading = ref.watch(loanOffersProvider.notifier).loading;
    final List<LoanProduct> ready = <LoanProduct>[
      for (final LoanProduct product in products)
        if (!product.needsIncomeConsent || incomeGranted) product,
    ];

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.checkEligibility),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                const Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.greenBackground,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 72,
                      child: Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.creditScoreTitle,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.eligibleCount(ready.length, products.length),
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 20),
                Text(l10n.eligibleForYou, style: AppText.section),
                const SizedBox(height: 8),
                if (loading && products.isEmpty)
                  const ListShimmer(key: Key('eligibility-shimmer'), rows: 3)
                else if (ready.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: EmptyState(
                      icon: Icons.account_balance_outlined,
                      title: l10n.loansEmptyTitle,
                      message: l10n.loansEmptyMessage,
                    ),
                  )
                else
                  for (final LoanProduct product in ready) ...<Widget>[
                    MenuRow(
                      icon: Icons.check,
                      label: product.name,
                      subtitle: product.apr,
                      showChevron: false,
                    ),
                    const SizedBox(height: 10),
                  ],
                if (!incomeGranted) ...<Widget>[
                  const SizedBox(height: 6),
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.info_outline,
                      label: l10n.incomeConsentBanner,
                      background: AppColors.warningFill,
                      foreground: AppColors.warningText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: l10n.grantIncomeConsent,
                    onPressed: () {
                      ref.read(incomeConsentProvider.notifier).grant();
                    },
                  ),
                ],
                const SizedBox(height: 12),
                AppButton.secondary(
                  label: l10n.browseOffers,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoanOffersPage(),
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
