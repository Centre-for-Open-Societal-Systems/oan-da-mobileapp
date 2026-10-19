import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../about/presentation/about_page.dart';
import '../../consents/presentation/consents_home_page.dart';
import '../../grievances/presentation/grievances_home_page.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../profile/application/farmer_profile.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../profile/presentation/profile_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/profile_summary_card.dart';
import '../../../core/widgets/screen_app_bar.dart';

/// Account and app links, opened from the header profile icon.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  void _open(BuildContext context, String id) {
    final Widget? page = switch (id) {
      'profile' => const FarmerProfilePage(),
      'consents' => const ConsentsHomePage(),
      'grievances' => const GrievancesHomePage(),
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
      backgroundColor: pageBackground(context),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ScreenAppBar(
            title: l10n.navMore,
            spoken: <String>[
              l10n.navMore,
              shown.name,
              shown.location,
              for (final ({String id, IconData icon, String label}) item
                  in items)
                item.label,
              l10n.logOut,
            ].join('. '),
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
                onPressed: () => AppPrompts.logout(context, ref),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
