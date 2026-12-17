import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_images.dart';
import '../../about/presentation/about_page.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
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
    final String languageName = switch (locale.languageCode) {
      'am' => l10n.amharic,
      'om' => 'Afaan Oromo',
      _ => l10n.english,
    };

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
          _HomeLayoutCard(
            columns: preferences.homeColumns,
            title: l10n.homeScreenLayout,
            hint: l10n.homeScreenLayoutHint,
            onChanged: (int value) {
              ref.read(appPreferencesProvider.notifier).setHomeColumns(value);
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

class _HomeLayoutCard extends StatelessWidget {
  const _HomeLayoutCard({
    required this.columns,
    required this.title,
    required this.hint,
    required this.onChanged,
  });

  final int columns;
  final String title;
  final String hint;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: AppText.listTitle),
            const SizedBox(height: 2),
            Text(hint, style: AppText.listSubtitle),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _LayoutChoice(
                    selected: columns == 3,
                    label: l10n.threePerRow,
                    hint: l10n.threePerRowHint,
                    asset: AppImages.homeLayout3,
                    onTap: () => onChanged(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LayoutChoice(
                    selected: columns == 4,
                    label: l10n.fourPerRow,
                    hint: l10n.fourPerRowHint,
                    asset: AppImages.homeLayout4,
                    onTap: () => onChanged(4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LayoutChoice extends StatelessWidget {
  const _LayoutChoice({
    required this.selected,
    required this.label,
    required this.hint,
    required this.asset,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final String hint;
  final String asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = AppTone.isDark;
    final Color fill = selected
        ? (dark ? AppColors.toggleOnEnd : AppColors.greenBackground)
        : (dark ? AppColors.darkPage : AppColors.surface);
    final Color border = selected
        ? (dark ? AppColors.darkPositive : AppColors.primary)
        : AppColors.buttonBorder;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label. $hint',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: border, width: selected ? 1.5 : 1),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
            child: Column(
              children: <Widget>[
                _GridMark(
                  asset: asset,
                  color: selected
                      ? (dark ? AppColors.darkPositive : AppColors.primary)
                      : AppTone.ink,
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GridMark extends StatelessWidget {
  const _GridMark({required this.asset, required this.color});

  final String asset;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: 32,
      height: 32,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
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
