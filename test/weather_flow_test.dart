import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/features/weather/application/weather_providers.dart';
import 'package:open_agri_net/features/weather/data/weather_cities.dart';
import 'package:open_agri_net/features/weather/data/weather_models.dart';
import 'package:open_agri_net/features/weather/data/weather_service.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/weather/presentation/city_forecast_page.dart';
import 'package:open_agri_net/features/weather/presentation/select_city_page.dart';
import 'package:open_agri_net/features/weather/presentation/weather_alerts_page.dart';
import 'package:open_agri_net/features/weather/presentation/weather_forecast_page.dart';

class _FixedWeather extends WeatherService {
  _FixedWeather(AppDatabase database, http.Client client)
    : super(client: client, database: database);

  @override
  Future<WeatherReport> forecast(City city, {bool force = false}) async {
    final int code = switch (city.id) {
      'addis-ababa' => 2,
      'debre-markos' => 1,
      'arba-minch' => 3,
      _ => 0,
    };
    return WeatherReport(
      cityId: city.id,
      cityName: city.name,
      updatedAt: DateTime(2026, 10, 13, 9),
      current: CurrentWeather(
        temperatureC: switch (city.id) {
          'addis-ababa' => 18,
          'debre-markos' => 26,
          'arba-minch' => 12,
          _ => 23,
        },
        humidityPercent: city.id == 'arba-minch' ? 91 : 40,
        rainPercent: city.id == 'arba-minch' ? 65 : 0,
        weatherCode: code,
      ),
      hourly: <HourlyForecast>[
        for (int hour = 9; hour < 15; hour++)
          HourlyForecast(
            time: DateTime(2026, 10, 13, hour),
            temperatureC: 18,
            weatherCode: hour == 12 || hour == 13 ? 2 : 0,
          ),
      ],
      daily: <DailyForecast>[
        for (int day = 0; day < 7; day++)
          DailyForecast(
            date: DateTime(2026, 10, 12 + day),
            dayName: weekdayName(DateTime(2026, 10, 12 + day)),
            weatherCode: 1,
            maxC: 24,
            minC: 12,
          ),
      ],
    );
  }
}

void main() {
  testWidgets('weather list adds and removes cities and opens detail', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppDatabase database = AppDatabase.memory();
      final http.Client client = http.Client();
      addTearDown(database.close);
      addTearDown(client.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            weatherServiceProvider.overrideWithValue(
              _FixedWeather(database, client),
            ),
            cityCatalogProvider.overrideWith(
              (Ref ref) => decodeCities(bundledCitiesJson),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: WeatherForecastPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Location'), findsOneWidget);
      expect(find.text('Addis Ababa · Home'), findsOneWidget);
      expect(find.text('Partly Cloudy'), findsOneWidget);
      expect(find.text('18°C'), findsOneWidget);
      expect(find.text('Humidity: 40%    Rain: 0%'), findsWidgets);
      expect(find.text('Other cities'), findsOneWidget);
      expect(find.text('Debre Markos'), findsOneWidget);
      expect(find.text('Mostly Sunny'), findsOneWidget);
      expect(find.text('26°C'), findsOneWidget);
      expect(find.text('Arba Minch'), findsOneWidget);
      expect(find.text('12°C'), findsOneWidget);
      expect(
        find.text('Heavy rain expected in your area from 12 Oct - 14 Oct'),
        findsOneWidget,
      );
      expect(find.text('Add City +'), findsOneWidget);

      final ColoredBox forecastBar = tester
          .element(find.text('Weather Forecast'))
          .findAncestorWidgetOfExactType<ColoredBox>()!;
      expect(forecastBar.color, AppColors.surface);

      await tester.tap(find.text('Addis Ababa · Home'));
      await tester.pumpAndSettle();
      expect(find.byType(CityForecastPage), findsOneWidget);
      expect(find.text('7-Days Forecast'), findsOneWidget);
      expect(find.text('9AM'), findsOneWidget);
      expect(find.text('2PM'), findsOneWidget);
      expect(find.text('Monday'), findsOneWidget);
      expect(find.text('24° / 12°'), findsWidgets);
      final ColoredBox detailBar = tester
          .element(
            find.descendant(
              of: find.byType(CityForecastPage),
              matching: find.text('My Location'),
            ),
          )
          .findAncestorWidgetOfExactType<ColoredBox>()!;
      expect(detailBar.color, AppColors.surface);

      await tester.tap(
        find.descendant(
          of: find.byType(CityForecastPage),
          matching: find.byType(AppBackButton),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Weather Alerts'));
      await tester.pumpAndSettle();
      expect(find.byType(WeatherAlertsPage), findsOneWidget);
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
        find.text(
          'Advisories are sourced from the National Meteorology Agency.',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(WeatherAlertsPage),
          matching: find.byType(AppBackButton),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add City +'));
      await tester.pumpAndSettle();
      expect(find.text('Select City'), findsOneWidget);
      expect(find.text('Search 30 cities...'), findsOneWidget);
      final ColoredBox cityBar = tester
          .element(find.text('Select City'))
          .findAncestorWidgetOfExactType<ColoredBox>()!;
      expect(cityBar.color, AppColors.surface);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
        AppColors.screenBackground,
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsNWidgets(2));

      await tester.tap(find.text('Dire Dawa'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Remove Dire Dawa'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Remove Arba Minch'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Remove Arba Minch'), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(SelectCityPage),
          matching: find.byType(AppBackButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dire Dawa'), findsOneWidget);
      expect(find.text('Debre Markos'), findsOneWidget);
      expect(find.text('Arba Minch'), findsNothing);
      expect(find.text('23°C'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('home shows the agent dashboard', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    final http.Client client = http.Client();
    addTearDown(database.close);
    addTearDown(client.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          weatherServiceProvider.overrideWithValue(
            _FixedWeather(database, client),
          ),
          cityCatalogProvider.overrideWith(
            (Ref ref) => decodeCities(bundledCitiesJson),
          ),
        ],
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
