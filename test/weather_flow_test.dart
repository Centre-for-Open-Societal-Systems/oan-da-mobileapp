import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/weather/presentation/weather_alerts_page.dart';

void main() {
  testWidgets('weather alerts show the bundled advisories', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: WeatherAlertsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Active advisories'), findsOneWidget);
    expect(find.text('Heavy Rain Warning'), findsOneWidget);
    expect(find.text('Addis Ababa · Next 24h'), findsOneWidget);
    expect(find.text('Frost Advisory'), findsOneWidget);
    expect(find.text('Bale highlands · Tonight'), findsOneWidget);
    expect(find.text('Heat Alert'), findsOneWidget);
    expect(find.text('Afar lowlands · 3 days'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(
      find.text('Advisories are sourced from the National Meteorology Agency.'),
      findsOneWidget,
    );
    expect(find.byType(AppBackButton), findsOneWidget);
  });

  testWidgets('home shows the agent dashboard', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tadesse Alemu'), findsNothing);
    expect(find.text('Search here'), findsOneWidget);
    expect(find.text("Today's Plan"), findsOneWidget);
    expect(find.text('Crop sown survey'), findsOneWidget);
    expect(find.text('Check-In'), findsOneWidget);
    expect(find.byKey(const Key('home-card-toggle')), findsNothing);
    expect(find.byIcon(Icons.keyboard_arrow_up), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.textContaining('Meher season'),
      ),
      findsOneWidget,
    );
    final Offset identityBefore = tester.getTopLeft(
      find.textContaining('Meher season'),
    );
    final Offset searchBefore = tester.getTopLeft(find.text('Search here'));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -180),
    );
    await tester.pump();
    expect(
      tester.getTopLeft(find.textContaining('Meher season')).dy,
      lessThan(identityBefore.dy),
    );
    expect(tester.getTopLeft(find.text('Search here')).dy, searchBefore.dy);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search here'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('My farmers'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('My farmers'), findsOneWidget);
    expect(find.text('Search here'), findsOneWidget);
    expect(find.text('Addis Ababa'), findsNothing);
  });
}
