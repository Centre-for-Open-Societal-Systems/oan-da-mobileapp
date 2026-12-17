import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../application/consent_grants.dart';
import '../data/consent_catalog.dart';
import 'consent_manager_page.dart';
import 'revoke_access_page.dart';

class ConsentsHomePage extends ConsumerWidget {
  const ConsentsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ConsentGrantState grants = ref.watch(consentGrantsProvider);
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
              l10n.consentWaiting,
              l10n.consentYours,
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
                SectionHeader(title: l10n.consentWaiting),
                const SizedBox(height: 8),
                for (final ConsentOrg org in consentOrgs) ...<Widget>[
                  _OrgCard(
                    icon: org.icon,
                    title: consentOrgName(l10n, org.id),
                    subtitle: consentOrgSubtitle(l10n, org.id),
                    trailing: _ReviewButton(
                      label: l10n.consentReview,
                      onPressed: () => _review(context, org.id),
                    ),
                    onTap: () => _review(context, org.id),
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
                const SizedBox(height: 20),
                SectionHeader(title: l10n.consentYours),
                const SizedBox(height: 8),
                for (final ConsentOrg org in consentOrgs) ...<Widget>[
                  _GrantedCard(
                    icon: org.icon,
                    title: consentOrgName(l10n, org.id),
                    subtitle: consentOrgSubtitle(l10n, org.id),
                    active: grants.isActive(org.id),
                    activeLabel: l10n.consentActive,
                    revokedLabel: l10n.consentRevoked,
                    withdrawLabel: l10n.consentWithdraw,
                    onWithdraw: () => _withdraw(context, org.id),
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

  void _review(BuildContext context, String orgId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ConsentManagerPage(orgId: orgId)),
    );
  }

  void _withdraw(BuildContext context, String orgId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RevokeAccessPage(orgId: orgId)),
    );
  }
}

class _OrgCard extends StatelessWidget {
  const _OrgCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: _cardDecoration,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: <Widget>[
              _OrgIcon(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppText.listTitle),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.listSubtitle.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _OrgIcon extends StatelessWidget {
  const _OrgIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Icon(icon, color: AppColors.toggleOnEnd, size: 22),
      ),
    );
  }
}

class _GrantedCard extends StatelessWidget {
  const _GrantedCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.activeLabel,
    required this.revokedLabel,
    required this.withdrawLabel,
    required this.onWithdraw,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final String activeLabel;
  final String revokedLabel;
  final String withdrawLabel;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDecoration,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                _OrgIcon(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: AppText.listTitle),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppText.listSubtitle.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: active ? activeLabel : revokedLabel,
                  background: active
                      ? AppColors.greenBackground
                      : AppColors.warningFill,
                  foreground: active
                      ? AppColors.toggleOnEnd
                      : AppColors.warningAction,
                ),
              ],
            ),
            if (active) ...<Widget>[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: _WithdrawButton(
                  label: withdrawLabel,
                  onPressed: onWithdraw,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const BoxDecoration _cardDecoration = BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.all(Radius.circular(18)),
  border: Border.fromBorderSide(BorderSide(color: AppColors.buttonBorder)),
);

class _ReviewButton extends StatelessWidget {
  const _ReviewButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.buttonFill,
        foregroundColor: AppColors.onFilled,
        elevation: 0,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _WithdrawButton extends StatelessWidget {
  const _WithdrawButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.warningAction,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.warningAction, width: 1.5),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}
