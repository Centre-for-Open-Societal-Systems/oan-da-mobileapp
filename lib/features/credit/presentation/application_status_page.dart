import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/status_pill.dart';
import '../data/credit_catalog.dart';

class ApplicationStatusPage extends StatelessWidget {
  const ApplicationStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LoanProduct seed = defaultLoan();
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.applicationStatus),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('APP-2026-042', style: AppText.section),
                    ),
                    StatusPill(
                      label: l10n.underReview,
                      background: AppColors.buttonFill,
                      foreground: AppColors.onFilled,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${seed.name} · ${l10n.applicationAmount} ETB',
                  style: AppText.listTitle,
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.applicationNote} · ${l10n.purposeFertilizer}',
                  style: AppText.listSubtitle,
                ),
                const SizedBox(height: 20),
                Text(l10n.progress, style: AppText.section),
                const SizedBox(height: 8),
                MenuRow(
                  icon: Icons.check,
                  label: l10n.progressSubmitted,
                  subtitle: l10n.progressSubmittedDetail,
                  showChevron: false,
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.check,
                  label: l10n.underReview,
                  subtitle: l10n.progressReviewDetail,
                  showChevron: false,
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.description_outlined,
                  label: l10n.progressAssessment,
                  subtitle: l10n.progressPending,
                  showChevron: false,
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.description_outlined,
                  label: l10n.progressApproval,
                  subtitle: l10n.progressPending,
                  showChevron: false,
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.account_balance_outlined,
                  label: l10n.progressDisbursement,
                  subtitle: l10n.progressPending,
                  showChevron: false,
                ),
                const SizedBox(height: 16),
                NoticeBanner(
                  data: NoticeBannerData(
                    icon: Icons.info_outline,
                    label: l10n.disbursementNote,
                    background: AppColors.warningFill,
                    foreground: AppColors.warningText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
