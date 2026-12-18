import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../about/presentation/about_page.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/setting_switch_row.dart';
import '../application/app_preferences.dart';
import 'change_password_page.dart';
import 'select_language_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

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
                const Divider(height: 1, color: AppColors.buttonBorder),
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
                  icon: Icons.contrast,
                  title: l10n.highContrast,
                  subtitle: l10n.highContrastHint,
                  value: preferences.highContrast,
                  onChanged: (bool value) {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setHighContrast(value);
                  },
                ),
                const SizedBox(height: 10),
                SettingSwitchRow(
                  icon: Icons.dark_mode_outlined,
                  title: l10n.darkMode,
                  subtitle: l10n.darkModeHint,
                  value: preferences.darkMode,
                  onChanged: (bool value) {
                    ref.read(appPreferencesProvider.notifier).setDarkMode(value);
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
                const SizedBox(height: 10),
                SettingSwitchRow(
                  icon: Icons.record_voice_over_outlined,
                  title: l10n.readScreen,
                  subtitle: l10n.readScreenHint,
                  value: preferences.readScreen,
                  onChanged: (bool value) {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setReadScreen(value);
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
                  onTap: () {},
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
