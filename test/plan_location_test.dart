import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';

void main() {
  testWidgets('selecting location loads the visit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _VisitScript script = _VisitScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PlanVisitPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _scroll(
      tester,
      const Key('plan-visit-list'),
      find.byKey(const Key('plan-location')),
    );
    await tester.tap(find.byKey(const Key('plan-location')));
    await tester.pumpAndSettle();

    expect(script.paths, <String>[
      '/v1/da-services/visits/DA-VIS-2026-0000145',
    ]);
    expect(find.text('ET01010805 · ET030403 · ET03'), findsWidgets);
    final Finder scrollable = find
        .descendant(
          of: find.byKey(const Key('plan-visit-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    expect(find.text('FR-297590870792'), findsOneWidget);
    expect(find.text('Crop survey'), findsWidgets);
    await _scroll(tester, const Key('plan-visit-list'), find.text('Medium'));
    expect(find.text('Medium'), findsOneWidget);
    final DateTime shown = _plannedDay(DateTime(2026, 11, 5));
    await _scroll(
      tester,
      const Key('plan-visit-list'),
      find.text(_slash(shown)),
    );
    expect(find.text(_slash(shown)), findsOneWidget);
    expect(find.text('Addis Ababa'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('planning one visit sends the farmer name', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
      ),
    );
    final _PlanScript script = _PlanScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PlanVisitPage(loadFarmers: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _scroll(
      tester,
      const Key('plan-visit-list'),
      find.text('Plan visit').last,
    );
    await tester.tap(find.text('Plan visit').last);
    await tester.pumpAndSettle();

    expect(find.text('Visit Planned'), findsOneWidget);
    expect(script.body['farmer_id'], 'FR-5352471591');
    expect(script.body['farmer_name'], 'Selamawit Dawit Tadesse');
    expect(script.body['plot_ref'], 'f394b885-6987-4f60-9cd6-f191c7075e7c');
    expect(script.body['date'], _iso(_calendarDay()));
    expect(script.body['time'], '09:00');
    expect(script.body['duration_min'], 45);
    expect(script.body['priority'], 'High');
    expect(script.body['notify_farmer_sms'], true);
    expect(
      script.body['user'],
      'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
    );
  });
}

Future<void> _scroll(WidgetTester tester, Key list, Finder target) async {
  final Finder scrollable = find
      .descendant(of: find.byKey(list), matching: find.byType(Scrollable))
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollable);
  for (int attempt = 0; attempt < 12; attempt++) {
    if (target.evaluate().isNotEmpty) {
      await tester.ensureVisible(target);
      await tester.pump();
      return;
    }
    state.position.jumpTo(state.position.pixels + 280);
    await tester.pump();
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _PlanScript extends http.BaseClient {
  Map<String, Object?> body = <String, Object?>{};

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    Object payload = <String, Object?>{
      'status': 'success',
      'message': 'Visit planned',
      'data': <String, Object?>{'name': 'DA-VIS-2026-0000631'},
    };
    if (path.endsWith('/farmers')) {
      payload = <String, Object?>{
        'data': <String, Object?>{
          'farmers': <Object>[
            <String, Object?>{
              'farmer_name': 'Selamawit Dawit Tadesse',
              'reg_id': 'FR-5352471591',
              'farmer_id': 'FR-5352471591',
            },
          ],
        },
      };
    } else if (path.endsWith('/plots')) {
      payload = <String, Object?>{
        'data': <String, Object?>{
          'plots': <Object>[
            <String, Object?>{'plot': 'f394b885-6987-4f60-9cd6-f191c7075e7c'},
          ],
        },
      };
    } else if (request is http.Request) {
      body = jsonDecode(request.body) as Map<String, Object?>;
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(payload))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _VisitScript extends http.BaseClient {
  final List<String> paths = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_visit))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _visit = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'name': 'DA-VIS-2026-0000145',
    'farmer_id': 'FR-297590870792',
    'kebele': 'ET01010805',
    'woreda': 'ET030403',
    'region': 'ET03',
    'purpose':
        'Planning-round crop survey — record plot boundary and crop split',
    'priority': 'Medium',
    'visit_type': 'Crop Survey',
    'duration_min': 45,
    'scheduled_at': '2026-11-05T09:00:00',
    'location_lat': 0.0,
    'location_lng': 0.0,
    'physical_status': 'In progress',
    'planner_status': 'overdue',
  },
};

DateTime _calendarDay() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

DateTime _plannedDay(DateTime loaded) {
  final DateTime today = _calendarDay();
  final DateTime day = DateTime(loaded.year, loaded.month, loaded.day);
  return day.isBefore(today) ? today : day;
}

String _slash(DateTime day) {
  final String date = day.day.toString().padLeft(2, '0');
  final String month = day.month.toString().padLeft(2, '0');
  return '$date/$month/${day.year}';
}

String _iso(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}
