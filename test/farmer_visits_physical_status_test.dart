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
import 'package:open_agri_net/features/farmers/presentation/farmer_visits_page.dart';
import 'package:open_agri_net/features/farmers/presentation/visit_filters_dialog.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';

void main() {
  test('visit status filter matches physical_status only', () {
    const DaVisit complete = DaVisit(
      name: 'DA-VIS-1',
      farmerId: 'FR-1',
      farmerName: 'Selamawit',
      kebele: 'ET01',
      purpose: 'Survey',
      uiStatus: 'Planned',
      plannerStatus: '',
      physicalStatus: 'Physical Visit Complete',
      scheduledAt: null,
    );
    const DaVisit superseded = DaVisit(
      name: 'DA-VIS-2',
      farmerId: 'FR-2',
      farmerName: 'Bekele',
      kebele: 'ET01',
      purpose: 'Survey',
      uiStatus: 'Planned',
      plannerStatus: '',
      physicalStatus: 'Superseded',
      scheduledAt: null,
    );
    const DaVisit cancelled = DaVisit(
      name: 'DA-VIS-3',
      farmerId: 'FR-3',
      farmerName: 'Aster',
      kebele: 'ET01',
      purpose: 'Survey',
      uiStatus: 'Cancelled',
      plannerStatus: '',
      physicalStatus: 'Cancelled',
      scheduledAt: null,
    );

    expect(
      visitPassesFilters(
        complete,
        const VisitFilters(statuses: <String>{'Physical Visit Complete'}),
      ),
      isTrue,
    );
    expect(
      visitPassesFilters(
        complete,
        const VisitFilters(statuses: <String>{'Cancelled'}),
      ),
      isFalse,
    );
    expect(
      visitPassesFilters(
        superseded,
        const VisitFilters(statuses: <String>{'Superseded'}),
      ),
      isTrue,
    );
    expect(
      visitPassesFilters(
        cancelled,
        const VisitFilters(statuses: <String>{'Cancelled'}),
      ),
      isTrue,
    );
    expect(
      visitPassesFilters(
        complete,
        const VisitFilters(statuses: <String>{'Superseded'}),
      ),
      isFalse,
    );
  });

  testWidgets('farmer visits list shows physical_status instead of source', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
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
        daId: 'DA-5167618350',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _VisitScript(),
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
          home: FarmerVisitsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Physical Visit Complete'), findsOneWidget);
    expect(find.text('Superseded'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);

    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000539')));
    await tester.pump();
    expect(find.text('Reschedule'), findsNothing);
    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000539')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000537')));
    await tester.pump();
    expect(find.text('Start'), findsNothing);
    expect(find.text('Reschedule'), findsNothing);
    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000537')));
    await tester.pump();

    final Rect complete = tester.getRect(find.text('Physical Visit Complete'));
    final Rect superseded = tester.getRect(find.text('Superseded'));
    final Rect cancelled = tester.getRect(find.text('Cancelled').first);
    expect(complete.right, closeTo(superseded.right, 1));
    expect(superseded.right, closeTo(cancelled.right, 1));

    final Rect arrow = tester.getRect(
      find.byKey(const Key('visit-expand-DA-VIS-2026-0000536')),
    );
    expect(arrow.left, greaterThanOrEqualTo(complete.right));
    expect(arrow.center.dy, closeTo(complete.center.dy, 12));

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelled').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Aster Mulugeta Kebede'), findsOneWidget);
    expect(find.text('Selamawit Dawit Tadesse'), findsNothing);
    expect(find.text('Bekele Mulugeta Meko'), findsNothing);
    expect(find.text('Cancelled'), findsOneWidget);
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _VisitScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    final Object body = sent.url.queryParameters.containsKey('date')
        ? _list
        : _list;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _list = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'name': 'DA-VIS-2026-0000536',
      'farmer_id': 'FR-7578273763',
      'farmer_name': 'Selamawit Dawit Tadesse',
      'physical_status': 'Physical Visit Complete',
      'ui_status': 'Completed',
      'source': 'Planned',
      'scheduled_at': '2026-12-23 11:11:00',
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0000537',
      'farmer_id': 'FR-8436759625',
      'farmer_name': 'Bekele Mulugeta Meko',
      'physical_status': 'Superseded',
      'ui_status': 'Planned',
      'source': 'Planned',
      'scheduled_at': '2026-12-23 09:00:00',
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0000538',
      'farmer_id': 'FR-2546943401',
      'farmer_name': 'Aster Mulugeta Kebede',
      'physical_status': 'Cancelled',
      'ui_status': 'Cancelled',
      'source': 'Planned',
      'scheduled_at': '2026-12-23 10:00:00',
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0000539',
      'farmer_id': 'FR-1111111111',
      'farmer_name': 'Missed Farmer',
      'physical_status': 'Missed',
      'ui_status': 'Planned',
      'source': 'Planned',
      'scheduled_at': '2026-12-23 08:00:00',
    },
  ],
};
