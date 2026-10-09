import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../about/about_page.dart';
import '../l10n/app_localizations.dart';
import '../profile/farmer_profile.dart';
import '../prompts/app_prompts.dart';
import '../profile/profile_page.dart';
import '../settings/settings_page.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/accessible_tap_target.dart';
import '../widgets/app_button.dart';
import '../widgets/brand_header.dart';
import '../widgets/menu_row.dart';
import '../widgets/profile_summary_card.dart';

/// Account and app links, opened from the header profile icon.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  void _open(BuildContext context, String id) {
    final Widget? page = switch (id) {
      'profile' => const FarmerProfilePage(),
      'settings' => const SettingsPage(),
      'about' => const AboutPage(),
      _ => null,
    };
    if (page == null) {
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FarmerProfile profile =
        ref.watch(farmerProfileProvider).value ?? FarmerProfile.defaults;
    final FarmerProfile shown = profile.resolved(l10n);
    final List<({String id, IconData icon, String label})> items =
        <({String id, IconData icon, String label})>[
          (
            id: 'assistant',
            icon: Icons.chat_bubble_outline,
            label: l10n.aiAssistant,
          ),
          (id: 'profile', icon: Icons.person_outline, label: l10n.myProfile),
          (
            id: 'consents',
            icon: Icons.verified_user_outlined,
            label: l10n.dataConsents,
          ),
          (id: 'grievances', icon: Icons.error_outline, label: l10n.grievances),
          (id: 'settings', icon: Icons.settings_outlined, label: l10n.settings),
          (id: 'about', icon: Icons.info_outline, label: l10n.about),
        ];

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BrandHeader(
            mark: l10n.brandMark,
            title: l10n.brandTitle,
            notificationsLabel: l10n.notifications,
            profileLabel: l10n.profile,
            onNotifications: () => AppPrompts.notifications(context, ref),
            onProfile: () {},
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
            child: Row(
              children: <Widget>[
                AccessibleTapTarget(
                  semanticLabel: MaterialLocalizations.of(context)
                      .backButtonTooltip,
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Icon(
                    Icons.arrow_back,
                    color: AppColors.textPrimary,
                  ),
                ),
                Expanded(child: Text(l10n.navMore, style: AppText.pageTitle)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: <Widget>[
                ProfileSummaryCard(name: shown.name, location: shown.location),
                const SizedBox(height: 12),
                for (final ({String id, IconData icon, String label}) item
                    in items) ...<Widget>[
                  MenuRow(
                    icon: item.icon,
                    label: item.label,
                    onTap: () => _open(context, item.id),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: AppButton.secondary(
                label: l10n.logOut,
                trailing: Icons.logout,
                onPressed: () => AppPrompts.logout(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
