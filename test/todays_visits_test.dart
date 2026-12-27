import 'dart:convert';

import 'package:flutter/material.dart';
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
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/visits/presentation/todays_visits_page.dart';

void main() {
  testWidgets('today visits lists the day and opens a stop in maps', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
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
    double? openedLat;
    double? openedLng;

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
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TodaysVisitsPage(
            openMaps: (double latitude, double longitude) async {
              openedLat = latitude;
              openedLng = longitude;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/visits'));
    expect(script.paths, contains('/v1/da-services/get_master_data'));
    expect(
      script.queries.firstWhere(
        (Map<String, String> query) => query.containsKey('date'),
      )['date'],
      formatIsoDate(DateTime.now()),
    );
    expect(find.text('FR-906129387150'), findsOneWidget);
    expect(find.text('FR-675618129549'), findsOneWidget);
    expect(find.text('Planned arrival · 09:00'), findsWidgets);
    expect(find.text('Not yet confirmed'), findsWidgets);
    expect(find.text('unknown'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Bontu Roba'), findsNothing);
    expect(find.text('Start visit · Abebe Kebede'), findsNothing);

    await tester.tap(find.text('View visit locations'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Visit Locations"), findsOneWidget);
    expect(
      find.textContaining('in the order you arranged them'),
      findsOneWidget,
    );
    expect(
      find.text('Planned arrival · 09:00 · Damota kebele'),
      findsWidgets,
    );
    expect(find.textContaining('ET01010805'), findsNothing);
    expect(find.text('0.0000°N, 0.0000°E'), findsWidgets);
    expect(find.text('9.0300°N, 38.7400°E'), findsOneWidget);

    await tester.tap(find.text('Open in maps').last);
    await tester.pump();
    expect(openedLat, 9.03);
    expect(openedLng, 38.74);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Visit Locations"), findsNothing);
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _VisitScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    queries.add(request.url.queryParameters);
    final Object body = request.url.path.endsWith('/get_master_data')
        ? <String, Object?>{
            'status': 'success',
            'data': <Object>[
              <String, Object?>{
                'code': '41006888010',
                'id': '41006888010',
                'name': 'Damota',
                'parent': 'ET041006',
                'field_name': 'kebele',
              },
            ],
          }
        : _visits;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _visits = <String, Object?>{
  'status': 'success',
  'data': <Map<String, Object?>>[
    <String, Object?>{
      'name': 'DA-VIS-2026-0000201',
      'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
      'reg_id': 'FR-906129387150',
      'kebele': '41006888010',
      'woreda': 'ET041006',
      'ui_status': 'Unknown',
      'confirmation_status': 'unknown',
      'planner_status': 'planned',
      'physical_status': 'Planned',
      'scheduled_at': '2026-11-16T09:00:00',
      'location_lat': 0,
      'location_lng': 0,
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0000202',
      'farmer_id': 'FR-675618129549',
      'kebele': '41006888010',
      'woreda': 'ET041006',
      'ui_status': 'Planned',
      'physical_status': 'Planned',
      'scheduled_at': '2026-11-16T09:00:00',
      'location_lat': 9.03,
      'location_lng': 38.74,
    },
  ],
};
