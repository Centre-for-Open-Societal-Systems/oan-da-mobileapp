import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../../credit/application/credit_consent.dart';
import '../application/consent_grants.dart';
import '../data/consent_catalog.dart';
import 'grant_access_page.dart';
import 'consent_provider_page.dart';
import 'setup_consents_page.dart';
import 'sharing_history_page.dart';

class ConsentsHomePage extends ConsumerWidget {
  const ConsentsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ConsentGrantState grants = ref.watch(consentGrantsProvider);
    final bool income = ref.watch(incomeConsentProvider);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.dataConsents,
            spoken: <String>[
              l10n.dataConsents,
              l10n.consentHeroTitle,
              l10n.consentHeroBody,
              l10n.setUpConsents,
              l10n.consentList,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: <Widget>[
                const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primary,
                  size: 42,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.consentHeroTitle,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.consentHeroBody,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: l10n.setUpConsents,
                  leading: Icons.verified_user_outlined,
                  onPressed: () => _open(context, const SetupConsentsPage()),
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: l10n.consentList,
                  actionLabel: l10n.consentHistory,
                  onAction: () => _open(context, const SharingHistoryPage()),
                ),
                for (final ConsentOrg org in consentOrgs) ...<Widget>[
                  MenuRow(
                    icon: org.icon,
                    label: consentOrgName(l10n, org.id),
                    subtitle: consentOrgSubtitle(l10n, org.id),
                    showChevron: false,
                    trailing: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: StatusPill(
                        label: l10n.consentCountStatus(
                          grants.grantedCount(org.id, income: income),
                          org.total,
                          grants.isActive(org.id)
                              ? l10n.consentActive
                              : l10n.consentInactive,
                        ),
                        background: AppColors.greenBackground,
                        foreground: AppColors.toggleOnEnd,
                      ),
                    ),
                    onTap: () => _open(
                      context,
                      org.id == 'awash'
                          ? const GrantAccessPage()
                          : ConsentProviderPage(orgId: org.id),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                NoticeBanner(
                  data: NoticeBannerData(
                    icon: Icons.info_outline,
                    label: l10n.consentSafe,
                    background: AppColors.greenBackground,
                    foreground: AppColors.toggleOnEnd,
                  ),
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
