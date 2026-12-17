import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/setting_switch_row.dart';
import '../../../core/widgets/status_pill.dart';
import '../../credit/application/credit_consent.dart';
import '../application/consent_grants.dart';
import '../data/consent_catalog.dart';
import 'revoke_access_page.dart';

class ConsentProviderPage extends ConsumerWidget {
  const ConsentProviderPage({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ConsentOrg org = consentOrgById(orgId);
    final ConsentGrantState grants = ref.watch(consentGrantsProvider);
    final bool income = ref.watch(incomeConsentProvider);
    final bool active = grants.isActive(orgId);
    final bool showIncomePrompt = orgId == 'cbo' && active && !income;
    final int granted = grants.grantedCount(orgId, income: income);

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: consentOrgName(l10n, orgId)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        consentOrgDetailName(l10n, orgId),
                        style: AppText.welcome,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      label: active ? l10n.consentActive : l10n.consentInactive,
                      background: active
                          ? AppColors.buttonFill
                          : AppColors.greenBackground,
                      foreground: active
                          ? AppColors.onFilled
                          : AppColors.toggleOnEnd,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  consentOrgDetailSubtitle(l10n, orgId),
                  style: AppText.listSubtitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                DetailLine(
                  label: l10n.lastDataShared,
                  value: consentLastShared(l10n, orgId),
                ),
                DetailLine(
                  label: l10n.consentStatusLabel,
                  value: l10n.consentGrantedLine(granted, org.total),
                  valueColor: AppColors.primary,
                ),
                const SizedBox(height: 8),
                SectionHeader(title: l10n.dataYouShare),
                const SizedBox(height: 4),
                for (final String shareId in org.shareIds) ...<Widget>[
                  SettingSwitchRow(
                    title: consentShareTitle(l10n, shareId),
                    subtitle: consentShareHint(l10n, shareId),
                    value: shareId == 'income'
                        ? income
                        : grants.share(orgId, shareId),
                    onChanged: (bool value) =>
                        _setShare(ref, shareId, value, income),
                  ),
                  const SizedBox(height: 10),
                ],
                if (showIncomePrompt) ...<Widget>[
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.warning_amber_outlined,
                      label: l10n.incomeHistoryBanner,
                      background: AppColors.warningFill,
                      foreground: AppColors.warningText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: l10n.grantIncomeHistory,
                    leading: Icons.verified_user_outlined,
                    onPressed: () => _setShare(ref, 'income', true, income),
                  ),
                  const SizedBox(height: AppButton.gap),
                ],
                AppButton.secondary(
                  label: l10n.revokeAllAccess,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RevokeAccessPage(orgId: orgId),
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

  void _setShare(WidgetRef ref, String shareId, bool value, bool income) {
    if (shareId == 'income') {
      ref.read(incomeConsentProvider.notifier).setGranted(value);
    } else {
      ref.read(consentGrantsProvider.notifier).setShare(orgId, shareId, value);
    }
    if (orgId != 'cbo') {
      return;
    }
    final ConsentGrantState grants = ref.read(consentGrantsProvider);
    final bool incomeNow = shareId == 'income' ? value : income;
    final bool stillShared =
        incomeNow || grants.share('cbo', 'crop') || grants.share('cbo', 'land');
    ref.read(consentGrantsProvider.notifier).markActive('cbo', stillShared);
  }
}
