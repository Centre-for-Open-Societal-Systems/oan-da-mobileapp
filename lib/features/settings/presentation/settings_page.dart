import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../about/presentation/about_page.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/export/export_delivery.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/setting_switch_row.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../application/app_preferences.dart';
import 'change_password_page.dart';
import 'select_language_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.shareExport});

  final Future<void> Function(String filename, List<int> bytes)? shareExport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = ref.watch(appLocaleProvider);
    final AppPreferences preferences = ref.watch(appPreferencesProvider);
    final String languageName = switch (locale.languageCode) {
      'am' => l10n.amharic,
      'om' => 'Afaan Oromo',
      _ => l10n.english,
    };

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.settings,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _SectionLabel(l10n.accessibility),
                MenuRow(
                  icon: Icons.language,
                  label: l10n.language,
                  showChevron: false,
                  showIconWell: false,
                  trailing: _LanguagePill(label: languageName),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SelectLanguagePage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                SettingSwitchRow(
                  icon: Icons.dark_mode_outlined,
                  title: l10n.darkMode,
                  subtitle: l10n.darkModeHint,
                  value: preferences.darkMode,
                  onChanged: (bool value) {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setDarkMode(value);
                  },
                ),
                const SizedBox(height: 10),
                SettingSwitchRow(
                  icon: Icons.notifications_none,
                  title: l10n.notifications,
                  subtitle: l10n.notificationsHint,
                  value: preferences.notifications,
                  onChanged: (bool value) {
                    if (value) {
                      AppPrompts.notifications(context, ref);
                      return;
                    }
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setNotifications(false);
                  },
                ),
                const SizedBox(height: 20),
                _SectionLabel(l10n.dataAndAccount),
                MenuRow(
                  icon: Icons.info_outline,
                  label: l10n.aboutApp,
                  subtitle: l10n.appVersion(AppConfig.version),
                  showIcon: false,
                  showSubtitle: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AboutPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.lock_outline,
                  label: l10n.security,
                  subtitle: l10n.securityHint,
                  showIcon: false,
                  showSubtitle: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ChangePasswordPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.download_outlined,
                  label: l10n.exportMyData,
                  subtitle: l10n.exportMyDataHint,
                  showIcon: false,
                  showSubtitle: true,
                  onTap: () => _exportMyData(context, ref, shareExport),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => AppPrompts.logout(context, ref),
                  icon: const Icon(Icons.logout, size: 18),
                  label: Text(l10n.logOut),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.priceDown,
                    backgroundColor: AppTone.card,
                    side: const BorderSide(color: AppColors.buttonBorder),
                    elevation: 0,
                    minimumSize: const Size.fromHeight(48),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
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

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: AppText.listSubtitle.copyWith(
                color: AppColors.visitGreen,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.visitGreen,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(text.toUpperCase(), style: AppText.meta),
    );
  }
}

Future<void> _exportMyData(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(String filename, List<int> bytes)? shareExport,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final LocalAccount? account = await ref.read(accountStoreProvider).read();
  DaOwnProfile? profile;
  try {
    if (account != null &&
        account.token.isNotEmpty &&
        await ref.read(connectivityPortProvider).isOnline) {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .profileMe();
      if (result.ok) {
        profile = daOwnProfileFromResponse(result.json);
      }
    }
  } on Object {
    profile = null;
  }
  if (!context.mounted) {
    return;
  }
  final String name = profile != null && profile.fullName.isNotEmpty
      ? profile.fullName
      : (account?.fullName ?? '');
  final String email = profile != null && profile.email.isNotEmpty
      ? profile.email
      : (account?.email ?? '');
  final String phone = profile != null && profile.mobile.isNotEmpty
      ? profile.mobile
      : (account?.phone ?? '');
  final String daId = profile != null && profile.daId.isNotEmpty
      ? profile.daId
      : (account?.daId ?? '');
  final String kebele = profile != null && profile.kebeleName.isNotEmpty
      ? profile.kebeleName
      : (account?.kebele ?? '');
  final String woreda = profile != null && profile.woredaName.isNotEmpty
      ? profile.woredaName
      : (account?.woreda ?? '');
  final String region = profile != null && profile.regionName.isNotEmpty
      ? profile.regionName
      : (account?.region ?? '');
  return deliverTableExport(
    context,
    baseName: 'my-data',
    title: l10n.exportMyData,
    headers: const <String>[
      'Name',
      'DA ID',
      'Email',
      'Phone',
      'Kebele',
      'Woreda',
      'Region',
      'Role',
    ],
    rows: <List<String>>[
      <String>[
        name,
        daId,
        email,
        phone,
        kebele,
        woreda,
        region,
        account?.role ?? '',
      ],
    ],
    shareExport: shareExport,
  );
}
