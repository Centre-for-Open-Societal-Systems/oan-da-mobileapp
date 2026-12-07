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
import 'package:open_agri_net/features/broadcast/presentation/broadcast_page.dart';

void main() {
  testWidgets('broadcast posts the compose form and shows a refusal', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _BroadcastScript script = _BroadcastScript();

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();

    expect(find.text('Broadcast'), findsWidgets);
    expect(find.text('Lekatit'), findsWidgets);
    expect(find.text('message preview'), findsOneWidget);
    expect(find.text('Now · 1 segment'), findsOneWidget);
    expect(find.text('Informational'), findsOneWidget);
    expect(find.text('All Development Agents'), findsOneWidget);
    expect(find.text('In-app'), findsOneWidget);
    expect(
      script.requests.any(
        (http.Request item) =>
            item.url.path.endsWith('/get_master_data') &&
            item.url.queryParameters['data_type'] == 'geo' &&
            item.url.queryParameters['field_name'] == 'region' &&
            item.url.queryParameters['parent'] == 'ET',
      ),
      isTrue,
    );
    final List<Checkbox> boxes = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .toList();
    expect(boxes[0].value, isTrue);
    expect(boxes[1].value, isFalse);
    expect(boxes[2].value, isFalse);

    await tester.enterText(
      find.byType(TextField).at(0),
      'Testing broadcast features',
    );
    await tester.enterText(find.byType(TextField).at(1), 'test message');
    await tester.pump();
    expect(find.text('test message'), findsWidgets);
    expect(find.textContaining('12 characters'), findsOneWidget);
    expect(find.textContaining('1 SMS segment'), findsOneWidget);

    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(
      find.text('You do not have permission to perform this action.'),
      findsOneWidget,
    );
    final http.Request request = script.posts.single;
    expect(request.method, 'POST');
    expect(request.url.path, endsWith('/notifications/broadcast'));
    final Map<String, Object?> body =
        jsonDecode(request.body) as Map<String, Object?>;
    expect(body['title'], 'Testing broadcast features');
    expect(body['body'], 'test message');
    expect(body['href'], '/notifications');
    expect(body['source'], 'Informational');
    expect(body['scope'], 'kebele');
    expect(body['scope_value'], 'ET01010805');
    expect(body['client_op_id'], matches(_uuid));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('broadcast sends to all DAs, a woreda, and the same client', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _BroadcastScript script = _BroadcastScript(succeed: true);

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      'Fertiliser distribution starts Monday',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Collect vouchers at the Woreda office.',
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Broadcast sent to 12 DA(s).'), findsOneWidget);
    final Map<String, Object?> first = _body(script.posts.single);
    expect(first['scope'], 'kebele');
    expect(first['scope_value'], 'ET01010805');
    expect(first['source'], 'Informational');
    expect(first['href'], '/notifications');
    expect(first['title'], 'Fertiliser distribution starts Monday');
    expect(first['body'], 'Collect vouchers at the Woreda office.');

    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    final Map<String, Object?> again = _body(script.posts[1]);
    expect(again['client_op_id'], first['client_op_id']);
    expect(again['scope'], 'kebele');
    expect(again['scope_value'], 'ET01010805');

    await tester.tap(find.text('All Development Agents'));
    await tester.pump();
    await tester.tap(find.text('All farmers'));
    await tester.pump();
    expect(find.text('All farmers'), findsOneWidget);
    expect(find.text('Bako Tibe'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('broadcast success returns home with the server message', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _BroadcastScript script = _BroadcastScript(succeed: true);

    await tester.pumpWidget(_home(database, script));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open broadcast'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      'Fertiliser distribution starts Monday',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Collect vouchers at the Woreda office.',
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Broadcast sent to 12 DA(s).'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Open broadcast'), findsOneWidget);
    expect(find.text('Send'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('received broadcasts lists broadcast notices only', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _BroadcastScript script = _BroadcastScript(
      notices: const <Object>[
        <String, Object?>{
          'id': 'DA-NTF-000000397',
          'title': 'Test broadcast feature',
          'body': 'this bjksdm, kd a ask dka',
          'kind': 'Broadcast',
          'read': false,
          'at': '2026-11-18T23:08:22.670735',
        },
        <String, Object?>{
          'id': 'DA-NTF-000000392',
          'title': 'Your contact update was approved',
          'kind': 'Approval',
          'read': false,
          'body': null,
          'at': '2026-11-18T16:28:48.567668',
        },
        <String, Object?>{
          'id': 'DA-NTF-000000383',
          'title': 'testn na dsa',
          'body': 'ajdjaksbnkdsa',
          'kind': 'Broadcast',
          'read': true,
          'at': '2026-11-17T18:36:20.564400',
        },
      ],
    );

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();

    final http.Request request = script.requests.firstWhere(
      (http.Request item) =>
          item.method == 'GET' && item.url.path.endsWith('/notifications'),
    );
    expect(request.url.queryParameters['limit'], '20');
    expect(request.url.queryParameters['start'], '0');
    expect(find.text('Received broadcasts'), findsOneWidget);
    expect(find.text('Test broadcast feature'), findsOneWidget);
    expect(find.text('this bjksdm, kd a ask dka'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Nov 18, 2026, 11:08 PM'), findsOneWidget);
    expect(find.text('testn na dsa'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Nov 17, 2026, 6:36 PM'), findsOneWidget);
    expect(find.text('Your contact update was approved'), findsNothing);
    expect(find.text('of 2 broadcasts'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), 'ajdja');
    await tester.pump();
    expect(find.text('testn na dsa'), findsOneWidget);
    expect(find.text('Test broadcast feature'), findsNothing);

    await tester.enterText(find.byType(TextField).at(2), '');
    await tester.pump();
    await tester.ensureVisible(find.text('Test broadcast feature'));
    await tester.tap(find.text('Test broadcast feature'));
    await tester.pumpAndSettle();
    expect(find.text('this bjksdm, kd a ask dka'), findsWidgets);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
    expect(find.text('Read'), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('broadcast uses the profile kebele when assignment has none', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _BroadcastScript script = _BroadcastScript(
      assignmentKebele: '',
      assignmentKebeleName: '',
    );

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();

    expect(find.text('Lekatit'), findsWidgets);
  });

  testWidgets('broadcast resolves Lekatit from the geo catalog', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _BroadcastScript script = _BroadcastScript(
      assignmentKebele: '',
      assignmentKebeleName: '',
      assignmentWoreda: '',
      profileKebele: '',
      profileKebeleName: '',
    );

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();

    expect(find.text('Lekatit'), findsWidgets);
    expect(
      script.requests.any(
        (http.Request item) =>
            item.url.path.endsWith('/get_master_data') &&
            item.url.queryParameters['field_name'] == 'region' &&
            item.url.queryParameters['parent'] == 'ET',
      ),
      isTrue,
    );
    expect(
      script.requests.any(
        (http.Request item) =>
            item.url.path.endsWith('/get_master_data') &&
            item.url.queryParameters['field_name'] == 'kebele' &&
            item.url.queryParameters['parent'] == 'ET010108',
      ),
      isTrue,
    );
  });
}

Widget _home(AppDatabase database, _BroadcastScript script) {
  return ProviderScope(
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
      home: Builder(
        builder: (BuildContext context) {
          return Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BroadcastPage(),
                  ),
                );
              },
              child: const Text('Open broadcast'),
            ),
          );
        },
      ),
    ),
  );
}

Widget _app(AppDatabase database, _BroadcastScript script) {
  return ProviderScope(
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BroadcastPage(),
    ),
  );
}

Map<String, Object?> _body(http.Request request) {
  return jsonDecode(request.body) as Map<String, Object?>;
}

final RegExp _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _BroadcastScript extends http.BaseClient {
  _BroadcastScript({
    this.succeed = false,
    this.notices = const <Object>[],
    this.assignmentKebele = 'ET01010805',
    this.assignmentKebeleName = 'Lekatit',
    this.assignmentWoreda = 'ET010108',
    this.profileKebele = 'ET01010805',
    this.profileKebeleName = 'Lekatit',
  });

  final bool succeed;
  final List<Object> notices;
  final String assignmentKebele;
  final String assignmentKebeleName;
  final String assignmentWoreda;
  final String profileKebele;
  final String profileKebeleName;
  final List<http.Request> requests = <http.Request>[];
  final List<http.Request> posts = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    if (request.url.path.endsWith('/get_master_data')) {
      final String field = request.url.queryParameters['field_name'] ?? '';
      final String parent = request.url.queryParameters['parent'] ?? '';
      final List<Map<String, Object?>> rows = switch (field) {
        'zone' => <Map<String, Object?>>[
          <String, Object?>{
            'code': 'ET0101',
            'field_name': 'zone',
            'id': 'ET0101',
            'name': 'North Western',
            'parent': parent,
          },
        ],
        'woreda' => <Map<String, Object?>>[
          <String, Object?>{
            'code': 'ET010108',
            'field_name': 'woreda',
            'id': 'ET010108',
            'name': 'Shire Endaslasie town',
            'parent': parent,
          },
        ],
        'kebele' => <Map<String, Object?>>[
          <String, Object?>{
            'code': 'ET01010805',
            'field_name': 'kebele',
            'id': 'ET01010805',
            'name': 'Lekatit',
            'parent': parent,
          },
        ],
        _ => <Map<String, Object?>>[
          <String, Object?>{
            'code': 'ET01',
            'field_name': 'region',
            'id': 'ET01',
            'name': 'Tigray',
            'parent': 'ET',
          },
        ],
      };
      return _json(<String, Object?>{'status': 'success', 'data': rows}, 200);
    }
    if (request.url.path.endsWith('/farmers')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'record_name': 'Abdulahi Shukri Zakir',
            'kebele_name': 'Lekatit',
            'region_name': 'Tigray',
            'zone_name': 'North Western',
            'woreda_name': 'Shire Endaslasie town',
          },
        ],
      }, 200);
    }
    if (request.url.path.endsWith('/profile/me')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'profile': <String, Object?>{
            'full_name': 'Selamawit Tesfaye Girma',
            'kebele': profileKebele,
            'kebele_name': profileKebeleName,
          },
        },
      }, 200);
    }
    if (request.url.path.endsWith('/assignments/me')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'assignment_id': 'DA-KAS-2026-0000351',
          'kebele': assignmentKebele,
          'kebele_name': assignmentKebeleName,
          'woreda': assignmentWoreda,
        },
      }, 200);
    }
    if (request.url.path.endsWith('/master/areas')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'code': 'ET010108',
            'level': 'Woreda',
            'name_en': 'Shire Endaslasie town',
            'name_am': '',
            'parent_area': 'ET0101',
          },
        ],
      }, 200);
    }
    if (request.method == 'GET' &&
        request.url.path.endsWith('/notifications')) {
      return _json(<String, Object?>{
        'status': 'success',
        'message': 'Success',
        'data': notices,
      }, 200);
    }
    posts.add(sent);
    if (!succeed) {
      return _json(<String, Object?>{
        'code': 'PERMISSION_DENIED',
        'details': <String, Object?>{},
        'message': 'You do not have permission to perform this action.',
        'status': 'error',
      }, 403);
    }
    return _json(<String, Object?>{
      'status': 'success',
      'message': 'Broadcast sent to 12 DA(s).',
      'data': <String, Object?>{
        'broadcast_id': 'BROADCAST_ID',
        'scope': 'all',
        'scope_value': null,
        'recipients': 12,
        'duplicate': posts.length > 1,
      },
      'meta': <String, Object?>{'api_version': 'v1'},
    }, 200);
  }

  http.StreamedResponse _json(Map<String, Object?> body, int status) {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}
