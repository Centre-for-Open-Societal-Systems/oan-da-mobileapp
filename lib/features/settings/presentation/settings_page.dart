import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../about/presentation/about_page.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_text.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/menu_row.dart';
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
    final String languageName = locale.languageCode == 'am'
        ? l10n.amharic
        : l10n.english;

    return WeatherScaffold(
      title: l10n.settings,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          _SectionLabel(l10n.accessibility),
          MenuRow(
            icon: Icons.language,
            label: l10n.language,
            trailing: Text(languageName, style: AppText.listSubtitle),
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
            title: l10n.highContrast,
            subtitle: l10n.highContrastHint,
            value: preferences.highContrast,
            onChanged: (bool value) {
              ref.read(appPreferencesProvider.notifier).setHighContrast(value);
            },
          ),
          const SizedBox(height: 10),
          SettingSwitchRow(
            title: l10n.darkMode,
            subtitle: l10n.darkModeHint,
            value: preferences.darkMode,
            onChanged: (bool value) {
              ref.read(appPreferencesProvider.notifier).setDarkMode(value);
            },
          ),
          const SizedBox(height: 10),
          SettingSwitchRow(
            title: l10n.notifications,
            subtitle: l10n.notificationsHint,
            value: preferences.notifications,
            onChanged: (bool value) {
              if (value) {
                AppPrompts.notifications(context, ref);
                return;
              }
              ref.read(appPreferencesProvider.notifier).setNotifications(false);
            },
          ),
          const SizedBox(height: 10),
          SettingSwitchRow(
            title: l10n.readScreen,
            subtitle: l10n.readScreenHint,
            value: preferences.readScreen,
            onChanged: (bool value) {
              ref.read(appPreferencesProvider.notifier).setReadScreen(value);
            },
          ),
          const SizedBox(height: 20),
          _SectionLabel(l10n.dataAndAccount),
          MenuRow(
            icon: Icons.info_outline,
            label: l10n.aboutApp,
            subtitle: l10n.appVersion(AppConfig.version),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutPage()),
              );
            },
          ),
          const SizedBox(height: 10),
          MenuRow(
            icon: Icons.lock_outline,
            label: l10n.security,
            subtitle: l10n.securityHint,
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
            onTap: () {},
          ),
          const SizedBox(height: 20),
          AppButton.warning(
            label: l10n.logOut,
            leading: Icons.logout,
            onPressed: () => AppPrompts.logout(context, ref),
          ),
        ],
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
