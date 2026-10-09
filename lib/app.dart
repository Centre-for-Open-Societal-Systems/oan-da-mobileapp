import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home/dashboard_page.dart';
import 'l10n/app_localizations.dart';
import 'providers/app_providers.dart';
import 'theme/app_theme.dart';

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
    final Locale locale = ref.watch(appLocaleProvider);
    ref.watch(offlineSyncProvider);
    return MaterialApp(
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
      home: const DashboardPage(),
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
