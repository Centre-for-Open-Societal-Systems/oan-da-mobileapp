import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/status_pill.dart';
import '../application/credit_consent.dart';
import '../application/loan_offers.dart';
import '../data/credit_catalog.dart';
import 'loan_detail_page.dart';

class LoanOffersPage extends ConsumerStatefulWidget {
  const LoanOffersPage({super.key});

  @override
  ConsumerState<LoanOffersPage> createState() => _LoanOffersPageState();
}

class _LoanOffersPageState extends ConsumerState<LoanOffersPage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool incomeGranted = ref.watch(incomeConsentProvider);
    final List<LoanProduct> products = ref.watch(loanOffersProvider);
    final bool loading = ref.watch(loanOffersProvider.notifier).loading;
    final List<String> labels = <String>[
      l10n.pestFilterAll,
      l10n.loanFilterSeed,
      l10n.loanFilterInput,
      l10n.livestock,
    ];
    final List<String?> ids = <String?>[null, 'seed', 'input', 'livestock'];
    final List<LoanProduct> visible = <LoanProduct>[
      for (final LoanProduct product in products)
        if (_category == null || product.categoryId == _category) product,
    ];

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.loanOffers),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                ChipStrip(
                  labels: labels,
                  selectedIndex: ids.indexOf(_category),
                  padding: EdgeInsets.zero,
                  onSelected: (int index) =>
                      setState(() => _category = ids[index]),
                ),
                const SizedBox(height: 16),
                if (loading && visible.isEmpty)
                  const ListShimmer(key: Key('loan-offers-shimmer'), rows: 3)
                else if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: EmptyState(
                      icon: Icons.account_balance_outlined,
                      title: l10n.loansEmptyTitle,
                      message: l10n.loansEmptyMessage,
                    ),
                  )
                else
                  for (final LoanProduct product in visible) ...<Widget>[
                    MenuRow(
                      icon: Icons.account_balance_outlined,
                      label: product.name,
                      subtitle: product.offerLine,
                      showChevron: false,
                      trailing: _OfferBadge(
                        needsConsent:
                            product.needsIncomeConsent && !incomeGranted,
                        eligible: l10n.loanEligible,
                        consent: l10n.consentNeeded,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LoanDetailPage(productId: product.id),
                          ),
                        );
                      },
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

class _OfferBadge extends StatelessWidget {
  const _OfferBadge({
    required this.needsConsent,
    required this.eligible,
    required this.consent,
  });

  final bool needsConsent;
  final String eligible;
  final String consent;

  @override
  Widget build(BuildContext context) {
    if (needsConsent) {
      return StatusPill(
        label: consent,
        background: AppColors.warningFill,
        foreground: AppColors.warningText,
      );
    }
    return StatusPill(
      label: eligible,
      background: AppColors.greenBackground,
      foreground: AppColors.toggleOnEnd,
    );
  }
}
