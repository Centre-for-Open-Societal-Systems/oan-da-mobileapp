import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../credit/application/credit_consent.dart';
import '../application/consent_grants.dart';
import '../data/consent_catalog.dart';

class ConsentManagerPage extends ConsumerStatefulWidget {
  const ConsentManagerPage({super.key, required this.orgId});

  final String orgId;

  @override
  ConsumerState<ConsentManagerPage> createState() => _ConsentManagerPageState();
}

class _ConsentManagerPageState extends ConsumerState<ConsentManagerPage> {
  bool _registry = true;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.consentManagerTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l10n.consentShareQuestion, style: AppText.welcome),
                        const SizedBox(height: 4),
                        Text(
                          consentOrgDetailSubtitle(l10n, widget.orgId),
                          style: AppText.listSubtitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: AppColors.buttonBorder),
                        const SizedBox(height: 14),
                        Text(
                          l10n.consentAccessBySource.toUpperCase(),
                          style: AppText.meta,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Checkbox(
                              value: _registry,
                              activeColor: AppColors.primary,
                              onChanged: (bool? value) {
                                setState(() => _registry = value ?? false);
                              },
                            ),
                            Expanded(
                              child: Text(
                                l10n.consentFarmerRegistry,
                                style: AppText.listTitle.copyWith(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.statusFill,
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            child: Text(
                              l10n.consentFarmerDetails,
                              style: AppText.listTitle.copyWith(fontSize: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                NoticeBanner(
                  data: NoticeBannerData(
                    icon: Icons.verified_user_outlined,
                    label: l10n.consentGrantNotice,
                    background: AppColors.greenBackground,
                    foreground: AppColors.toggleOnEnd,
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: l10n.consentGrant,
                  leading: Icons.verified_user_outlined,
                  onPressed: _grant,
                ),
                const SizedBox(height: AppButton.gap),
                AppButton.warning(
                  label: l10n.consentDecline,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _grant() {
    ref.read(consentGrantsProvider.notifier).markActive(widget.orgId, true);
    if (widget.orgId == 'cbo') {
      ref.read(incomeConsentProvider.notifier).setGranted(true);
    }
    Navigator.of(context).pop();
  }
}
