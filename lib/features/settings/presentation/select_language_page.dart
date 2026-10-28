import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_text.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../../../core/widgets/language_option_card.dart';

class SelectLanguagePage extends ConsumerWidget {
  const SelectLanguagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String code = ref.watch(appLocaleProvider).languageCode;
    return WeatherScaffold(
      title: l10n.selectLanguage,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            l10n.selectLanguageHint,
            style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 16),
          LanguageOptionCard(
            title: l10n.english,
            subtitle: l10n.english,
            selected: code == 'en',
            onTap: () {
              ref
                  .read(appLocaleProvider.notifier)
                  .setLocale(const Locale('en'));
            },
          ),
          const SizedBox(height: 10),
          LanguageOptionCard(
            title: l10n.amharic,
            selected: code == 'am',
            onTap: () {
              ref
                  .read(appLocaleProvider.notifier)
                  .setLocale(const Locale('am'));
            },
          ),
          const SizedBox(height: 10),
          LanguageOptionCard(
            title: 'Afaan Oromo',
            selected: code == 'om',
            onTap: () {
              ref
                  .read(appLocaleProvider.notifier)
                  .setLocale(const Locale('om'));
            },
          ),
        ],
      ),
    );
  }
}
