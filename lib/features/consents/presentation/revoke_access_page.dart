import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../credit/application/credit_consent.dart';
import '../application/consent_grants.dart';
import '../data/consent_catalog.dart';

class RevokeAccessPage extends ConsumerWidget {
  const RevokeAccessPage({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String shortName = consentOrgShortName(l10n, orgId);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.revokeAccessTitle),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.warningFill,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 72,
                      child: Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.warningText,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.revokeAccessQuestion(shortName),
                    textAlign: TextAlign.center,
                    style: AppText.welcome,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.revokeAccessBody,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                children: <Widget>[
                  AppButton(
                    label: l10n.revokeAccess,
                    onPressed: () {
                      ref.read(consentGrantsProvider.notifier).revoke(orgId);
                      if (orgId == 'cbo') {
                        ref
                            .read(incomeConsentProvider.notifier)
                            .setGranted(false);
                      }
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: AppButton.gap),
                  AppButton.secondary(
                    label: l10n.cancel,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
