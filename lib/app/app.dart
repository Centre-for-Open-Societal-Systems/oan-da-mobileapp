import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/application/farmer_session.dart';
import '../features/auth/data/local_account.dart';
import '../features/auth/presentation/session_expired_dialog.dart';
import '../features/settings/application/app_preferences.dart';
import 'providers.dart';
import 'router.dart';

class OpenAgriApp extends ConsumerStatefulWidget {
  const OpenAgriApp({super.key});

  @override
  ConsumerState<OpenAgriApp> createState() => _OpenAgriAppState();
}

class _OpenAgriAppState extends ConsumerState<OpenAgriApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(offlineSyncProvider).onReconnect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Locale stored = ref.watch(appLocaleProvider);
    // Afaan Oromo is offered on sign-in. Copy stays in English until that
    // locale has its own strings.
    final Locale locale = stored.languageCode == 'am'
        ? const Locale('am')
        : const Locale('en');
    final bool darkMode = ref.watch(appPreferencesProvider).darkMode;
    AppTone.brightness = darkMode ? Brightness.dark : Brightness.light;
    SessionPrompt.bind(
      onSignInAgain: () {
        ref.read(accountStoreProvider).clearSecrets();
        ref.read(farmerSessionProvider.notifier).signOut();
      },
    );
    ref.watch(offlineSyncProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (BuildContext context) {
        return AppLocalizations.of(context).appTitle;
      },
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (Locale? device, Iterable<Locale> supported) {
        if (device == null) {
          return const Locale('en');
        }
        for (final Locale candidate in supported) {
          if (candidate.languageCode == device.languageCode) {
            return candidate;
          }
        }
        return const Locale('en');
      },
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}

class StorageFailureApp extends StatelessWidget {
  const StorageFailureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Builder(
        builder: (BuildContext context) {
          return Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(AppLocalizations.of(context).storageError),
            ),
          );
        },
      ),
    );
  }
}
