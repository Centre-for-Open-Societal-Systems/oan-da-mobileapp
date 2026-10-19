import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/notice_banner.dart';
import '../application/credit_consent.dart';
import '../data/credit_catalog.dart';
import 'application_page.dart';

class LoanDetailPage extends ConsumerWidget {
  const LoanDetailPage({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LoanProduct product = loanById(productId) ?? defaultLoan();
    final bool blocked =
        product.needsIncomeConsent && !ref.watch(incomeConsentProvider);
    final String category = switch (product.categoryId) {
      'input' => l10n.inputLoanCategory,
      'livestock' => l10n.livestockLoanCategory,
      _ => l10n.seedLoanCategory,
    };

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: product.name),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DetailLine(label: l10n.loanAmount, value: '${product.amount} ETB'),
                DetailLine(label: l10n.loanInterest, value: product.interest),
                DetailLine(label: l10n.loanTenure, value: product.tenure),
                DetailLine(label: l10n.loanProvider, value: l10n.loanBank),
                DetailLine(label: l10n.loanCategory, value: category),
                const SizedBox(height: 12),
                Text(l10n.requirements, style: AppText.section),
                const SizedBox(height: 8),
                MenuRow(
                  icon: Icons.check,
                  label: l10n.cropDataConsent,
                  showChevron: false,
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.check,
                  label: l10n.landRegistryConsent,
                  showChevron: false,
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.check,
                  label: l10n.faydaVerified,
                  showChevron: false,
                ),
                const SizedBox(height: 16),
                if (!blocked)
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.verified_user_outlined,
                      label: l10n.eligibleBanner,
                      background: AppColors.greenBackground,
                      foreground: AppColors.toggleOnEnd,
                    ),
                  )
                else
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
                  label: l10n.applyNow,
                  onPressed: blocked
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ApplicationPage(productId: product.id),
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
