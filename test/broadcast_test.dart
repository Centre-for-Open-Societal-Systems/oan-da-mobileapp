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
import 'package:open_agri_net/core/widgets/app_checkbox.dart';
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
    expect(find.text('Compose'), findsOneWidget);
    expect(find.text('Received broadcasts'), findsOneWidget);
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();

    expect(find.text('Lekatit'), findsWidgets);
    expect(find.text('message preview'), findsOneWidget);
    expect(find.text('Now · 1 segment'), findsOneWidget);
    expect(find.text('Informational'), findsOneWidget);
    expect(find.text('All Development Agents'), findsOneWidget);
    expect(find.text('In-app'), findsOneWidget);
    expect(
      script.requests.any(
        (http.BaseRequest item) =>
            item.url.path.endsWith('/get_master_data') &&
            item.url.queryParameters['data_type'] == 'geo' &&
            item.url.queryParameters['field_name'] == 'region' &&
            item.url.queryParameters['parent'] == 'ET',
      ),
      isTrue,
    );
    final List<AppCheckbox> boxes = tester
        .widgetList<AppCheckbox>(find.byType(AppCheckbox))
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

    await tester.ensureVisible(find.byKey(const Key('broadcast-send')));
    await tester.tap(find.byKey(const Key('broadcast-send')));
    await tester.pumpAndSettle();

    expect(
      find.text('You do not have permission to perform this action.'),
      findsOneWidget,
    );
    final http.BaseRequest request = script.posts.single;
    expect(request.method, 'POST');
    expect(request.url.path, endsWith('/notifications/broadcast'));
    final Map<String, Object?> body = _body(request);
    expect(body['title'], 'Testing broadcast features');
    expect(body['body'], 'test message');
    expect(body['href'], '/notifications');
    expect(body['source'], 'Informational');
    expect(body['recipient_group'], 'Development Agents');
    expect(body['channels'], '["in_app"]');
    expect(body['kebele'], 'ET01010805');
    expect(body['client_op_id'], matches(_uuid));
    expect(body.containsKey('telegram'), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('broadcast posts in-app, SMS, and Telegram channels', (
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
    final _BroadcastScript script = _BroadcastScript(succeed: true);

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      'Testing broadcast features',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Testing broadcast features',
    );
    await tester.pump();
    await tester.ensureVisible(find.byType(AppCheckbox).at(1));
    await tester.tap(find.byType(AppCheckbox).at(1));
    await tester.pump();
    await tester.ensureVisible(find.byType(AppCheckbox).at(2));
    await tester.tap(find.byType(AppCheckbox).at(2));
    await tester.pump();

    final List<AppCheckbox> boxes = tester
        .widgetList<AppCheckbox>(find.byType(AppCheckbox))
        .toList();
    expect(boxes[0].value, isTrue);
    expect(boxes[1].value, isTrue);
    expect(boxes[2].value, isTrue);

    await tester.ensureVisible(find.byKey(const Key('broadcast-send')));
    await tester.tap(find.byKey(const Key('broadcast-send')));
    await tester.pumpAndSettle();

    final Map<String, Object?> body = _body(script.posts.single);
    expect(body['channels'], '["in_app","sms","telegram"]');
    expect(body['title'], 'Testing broadcast features');
    expect(body['body'], 'Testing broadcast features');
    expect(body['href'], '/notifications');
    expect(body['recipient_group'], 'Development Agents');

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
    await tester.tap(find.text('Compose'));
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
    await tester.ensureVisible(find.byKey(const Key('broadcast-send')));
    await tester.tap(find.byKey(const Key('broadcast-send')));
    await tester.pumpAndSettle();

    expect(find.text('Broadcast sent to 12 DA(s).'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final Map<String, Object?> first = _body(script.posts.single);
    expect(first['kebele'], 'ET01010805');
    expect(first['recipient_group'], 'Development Agents');
    expect(first['channels'], '["in_app"]');
    expect(first['source'], 'Informational');
    expect(first['href'], '/notifications');
    expect(first['title'], 'Fertiliser distribution starts Monday');
    expect(first['body'], 'Collect vouchers at the Woreda office.');

    await tester.ensureVisible(find.byKey(const Key('broadcast-send')));
    await tester.tap(find.byKey(const Key('broadcast-send')));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final Map<String, Object?> again = _body(script.posts[1]);
    expect(again['client_op_id'], first['client_op_id']);
    expect(again['kebele'], 'ET01010805');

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
    await tester.tap(find.text('Compose'));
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
    await tester.ensureVisible(find.byKey(const Key('broadcast-send')));
    await tester.tap(find.byKey(const Key('broadcast-send')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Broadcast sent to 12 DA(s).'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Open broadcast'), findsOneWidget);
    expect(find.byKey(const Key('broadcast-send')), findsNothing);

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
          'id': 'DA-BCT-2026-0000722',
          'broadcast_id': 'DA-BCT-2026-0000722',
          'title': 'Test broadcast feature',
          'body': 'this bjksdm, kd a ask dka',
          'read': false,
          'at': '2026-11-18T23:08:22.670735',
          'source': 'Knowledge',
          'recipient_group': 'Development Agents',
          'channels': <String>['in_app', 'sms'],
          'recipients': 1,
          'kebele': '41006888010',
          'woreda': 'ET041006',
          'zone': 'ET0410',
          'region': 'ET04',
          'sent_by_me': true,
          'evidence': <Object>[
            <String, Object?>{
              'document_id': '2d6kie1l5u',
              'file_name': 'Screenshot 2026-12-22 at 12.40.15 PM.png',
            },
          ],
        },
        <String, Object?>{
          'id': 'DA-BCT-2026-0000593',
          'broadcast_id': 'DA-BCT-2026-0000593',
          'title': 'testn na dsa',
          'body': 'ajdjaksbnkdsa',
          'read': true,
          'at': '2026-11-17T18:36:20.564400',
        },
        <String, Object?>{
          'id': 'DA-BCT-2026-0000165',
          'broadcast_id': 'DA-BCT-2026-0000165',
          'title': 'QA test 04 Dec 01:23: sent twice',
          'body': null,
          'at': '2026-12-04T04:23:19.769850',
        },
      ],
    );

    await tester.pumpWidget(_app(database, script));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Received broadcasts'));
    await tester.pumpAndSettle();

    final http.BaseRequest request = script.requests.firstWhere(
      (http.BaseRequest item) =>
          item.method == 'GET' && item.url.path.endsWith('/broadcasts'),
    );
    expect(request.url.queryParameters['limit'], '100');
    expect(request.url.queryParameters['start'], '0');
    expect(find.text('Received broadcasts'), findsOneWidget);
    expect(find.text('Test broadcast feature'), findsOneWidget);
    expect(find.text('this bjksdm, kd a ask dka'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('testn na dsa'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('QA test 04 Dec 01:23: sent twice'), findsOneWidget);
    expect(find.text('Broadcast-xxx-xxx-xxx'), findsNothing);

    await tester.enterText(find.byType(TextField), 'testn');
    await tester.pump();
    expect(find.text('testn na dsa'), findsOneWidget);
    expect(find.text('Test broadcast feature'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.ensureVisible(find.text('Test broadcast feature'));
    await tester.tap(find.text('Test broadcast feature'));
    await tester.pumpAndSettle();
    expect(find.text('this bjksdm, kd a ask dka'), findsWidgets);
    expect(find.text('Knowledge'), findsOneWidget);
    expect(find.text('1 · Development Agents'), findsOneWidget);
    expect(find.text('In-app, SMS'), findsOneWidget);
    expect(find.text('41006888010'), findsOneWidget);
    expect(
      find.text('Screenshot 2026-12-22 at 12.40.15 PM.png'),
      findsOneWidget,
    );
    expect(find.text('Download'), findsOneWidget);
    expect(
      script.requests.any(
        (http.BaseRequest item) =>
            item.method == 'POST' &&
            item.url.path.endsWith('/notifications/DA-NTF-000000724/read'),
      ),
      isTrue,
    );
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Read'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('broadcast-download-2d6kie1l5u')));
    await tester.pumpAndSettle();
    expect(
      script.requests.any(
        (http.BaseRequest item) =>
            item.method == 'GET' &&
            item.url.path.endsWith('/documents/2d6kie1l5u') &&
            item.url.queryParameters['registry'] == 'da-services',
      ),
      isTrue,
    );
    expect(
      script.requests.any(
        (http.BaseRequest item) =>
            item.method == 'GET' && item.url.host == 'files.example.test',
      ),
      isTrue,
    );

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
    await tester.tap(find.text('Compose'));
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
    await tester.tap(find.text('Compose'));
    await tester.pumpAndSettle();

    expect(find.text('Lekatit'), findsWidgets);
    expect(
      script.requests.any(
        (http.BaseRequest item) =>
            item.url.path.endsWith('/get_master_data') &&
            item.url.queryParameters['field_name'] == 'region' &&
            item.url.queryParameters['parent'] == 'ET',
      ),
      isTrue,
    );
    expect(
      script.requests.any(
        (http.BaseRequest item) =>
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

Map<String, Object?> _body(http.BaseRequest request) {
  if (request is http.MultipartRequest) {
    return request.fields;
  }
  return jsonDecode((request as http.Request).body) as Map<String, Object?>;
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
  final List<http.BaseRequest> requests = <http.BaseRequest>[];
  final List<http.BaseRequest> posts = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    if (request is http.MultipartRequest &&
        request.url.path.endsWith('/notifications/broadcast')) {
      posts.add(request);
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
          'recipients': 12,
        },
        'meta': <String, Object?>{'api_version': 'v1'},
      }, 200);
    }
    if (request.method == 'GET' &&
        request.url.path.endsWith('/notifications')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'id': 'DA-NTF-000000724',
            'title': 'Test broadcast feature',
            'body': 'this bjksdm, kd a ask dka',
            'kind': 'Broadcast',
            'read': false,
            'reference_name': 'DA-BCT-2026-0000722',
            'source': 'Knowledge',
          },
        ],
      }, 200);
    }
    if (request.method == 'POST' && request.url.path.endsWith('/read')) {
      posts.add(request);
      return _json(<String, Object?>{
        'status': 'success',
        'message': 'Notification marked read',
        'data': <String, Object?>{
          'id': 'DA-NTF-000000724',
          'title': 'Test broadcast feature',
          'body': 'this bjksdm, kd a ask dka',
          'kind': 'Broadcast',
          'read': true,
          'source': 'Knowledge',
          'reference_name': 'DA-BCT-2026-0000722',
        },
      }, 200);
    }
    if (request.method == 'GET' && request.url.path.contains('/documents/')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'document_id': '2d6kie1l5u',
          'registry': 'da-services',
          'url': 'https://files.example.test/evidence.png',
        },
      }, 200);
    }
    if (request.method == 'GET' && request.url.host == 'files.example.test') {
      return http.StreamedResponse(
        Stream<List<int>>.value(<int>[137, 80, 78, 71]),
        200,
        headers: const <String, String>{'content-type': 'image/png'},
      );
    }
    final http.Request sent = request as http.Request;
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
    if (request.method == 'GET' && request.url.path.endsWith('/broadcasts')) {
      return _json(<String, Object?>{
        'status': 'success',
        'message': 'Success',
        'data': notices,
        'meta': <String, Object?>{
          'api_version': 'v1',
          'limit': 100,
          'start': 0,
          'total': notices.length,
        },
      }, 200);
    }
    if (request.method == 'GET' && request.url.path.endsWith('/my-team')) {
      return _json(<String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'agents': <Object>[
            <String, Object?>{'da_id': 'DA-1', 'full_name': 'Abebe Kebede'},
            <String, Object?>{'da_id': 'DA-2', 'full_name': 'Hanna Tesfaye'},
          ],
        },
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
