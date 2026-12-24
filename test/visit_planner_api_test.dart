import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';

void main() {
  testWidgets('start farm visit loads the month and the selected day', (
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
        daId: 'DA-5167618350',
      ),
    );
    final _VisitScript script = _VisitScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pumpAndSettle();

    await _show(tester, find.text('View calendar'));
    await tester.tap(find.text('View calendar').hitTestable());
    await tester.pumpAndSettle();

    final DateTime today = DateTime.now();
    final Map<String, String> month = script.queries.singleWhere(
      (Map<String, String> query) =>
          query.containsKey('from') && query['da_id'] == 'DA-5167618350',
    );
    final Map<String, String> day = script.queries.singleWhere(
      (Map<String, String> query) =>
          query.containsKey('date') &&
          !query.containsKey('from') &&
          query['da_id'] == 'DA-5167618350',
    );
    expect(month['from'], formatIsoDate(DateTime(today.year, today.month)));
    expect(
      month['to'],
      formatIsoDate(DateTime(today.year, today.month + 1, 0)),
    );
    expect(month['da_id'], 'DA-5167618350');
    expect(month['limit'], '500');
    expect(day['date'], formatIsoDate(today));
    expect(day['da_id'], 'DA-5167618350');
    expect(
      script.queries.where(
        (Map<String, String> query) => query['da_id'] == 'DA-5167618350',
      ),
      hasLength(2),
    );

    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);
    expect(find.text('FR-297590870792'), findsNothing);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('DUE TODAY'), findsOneWidget);
    expect(find.text('13:44'), findsNothing);
    expect(find.text('Log visit outcome'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('start farm visit shows split scheduled date and time', (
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
        daId: 'DA-5167618350',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _SplitVisitScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pumpAndSettle();

    await _show(tester, find.text('View calendar'));
    await tester.tap(find.text('View calendar').hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);
    expect(find.text('11:11'), findsOneWidget);
    expect(find.text('Log visit outcome'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  for (int attempt = 0; attempt < 8; attempt++) {
    if (finder.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -280));
    await tester.pump();
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _UnusedRemote implements RemoteSyncClient {
  @override
  bool get isConfigured => false;

  @override
  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch) async {
    return null;
  }
}

class _IdleScheduler implements SyncScheduler {
  @override
  Future<void> enqueue() async {}
}

class _VisitScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    if (request.url.path.endsWith('/visits')) {
      queries.add(request.url.queryParameters);
    }
    if (request.url.path.endsWith('/farmers')) {
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(jsonEncode(_farmers))),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/gatherings')) {
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(
            jsonEncode(const <String, Object?>{
              'status': 'success',
              'data': <Object>[],
            }),
          ),
        ),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    final bool month = request.url.queryParameters.containsKey('from');
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(jsonEncode(month ? _month : _dayOrEmpty(request))),
      ),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

Map<String, Object?> _dayOrEmpty(http.BaseRequest request) {
  if (request.url.queryParameters.containsKey('date')) {
    return _day;
  }
  return const <String, Object?>{
    'status': 'success',
    'data': <String, Object?>{},
  };
}

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmers': <Object>[
      <String, Object?>{
        'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
        'farmer_name': 'Zewditu Bekele Mulugetaa',
        'reg_id': 'FR-297590870792',
      },
    ],
  },
};

const Map<String, Object?> _month = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'farmer_id': 'FR-763298575803',
      'kebele': 'ET01010805',
      'purpose': 'Planning-round crop survey',
      'ui_status': 'Completed',
      'planner_status': 'completed',
      'physical_status': 'Physical Visit Complete',
      'scheduled_at': '2026-11-04T13:00:00',
    },
    <String, Object?>{
      'farmer_id': 'FR-297590870792',
      'kebele': 'ET01010805',
      'purpose': 'Planning-round crop survey',
      'ui_status': 'Planned',
      'planner_status': 'overdue',
      'physical_status': 'In progress',
      'scheduled_at': '2026-11-05T09:00:00',
    },
  ],
};

const Map<String, Object?> _day = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'farmer_id': 'FR-297590870792',
      'kebele': 'ET01010805',
      'purpose': 'Planning-round crop survey',
      'ui_status': 'Planned',
      'planner_status': 'overdue',
      'name': 'DA-VIS-2026-0001296',
      'physical_status': 'In progress',
      'scheduled_at': '2026-11-05T09:00:00',
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0001295',
      'farmer_id': 'FR-297590870792',
      'farmer_name': 'Zewditu Bekele Mulugetaa',
      'kebele': 'ET01010805',
      'purpose': 'Plan test visit',
      'ui_status': 'Planned',
      'planner_status': 'scheduled',
      'physical_status': 'Superseded',
      'scheduled_at': '2026-11-05T13:44:00',
    },
  ],
};

class _SplitVisitScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.path.endsWith('/farmers')) {
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(jsonEncode(_farmers))),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    final DateTime today = DateTime.now();
    final String date =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': 'success',
            'data': <Object?>[
              <String, Object?>{
                'farmer_id': 'FR-297590870792',
                'farmer_name': 'Zewditu Bekele Mulugetaa',
                'kebele': 'ET01010805',
                'purpose': 'Planning-round crop survey',
                'ui_status': 'Planned',
                'planner_status': 'scheduled',
                'physical_status': 'Planned',
                'scheduled_date': date,
                'scheduled_time': '11:11:00',
              },
            ],
          }),
        ),
      ),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}
