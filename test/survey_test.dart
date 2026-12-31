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
import 'package:open_agri_net/features/surveys/presentation/survey_page.dart';

void main() {
  testWidgets('survey list loads the registry surveys', (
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
    final _SurveyScript script = _SurveyScript();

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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SurveyPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.requests, hasLength(2));
    final http.BaseRequest request = script.requests.firstWhere(
      (http.BaseRequest item) => item.url.path.endsWith('/surveys'),
    );
    final http.BaseRequest farmers = script.requests.firstWhere(
      (http.BaseRequest item) => item.url.path.endsWith('/farmers'),
    );
    expect(request.method, 'GET');
    expect(request.url.path, '/v1/da-services/surveys');
    expect(request.url.queryParameters['limit'], '200');
    expect(request.url.queryParameters['start'], '0');
    expect(farmers.method, 'GET');
    expect(farmers.url.queryParameters['search_text'], 'FR-');
    expect(farmers.url.queryParameters['current_page'], '1');
    expect(farmers.url.queryParameters['page_size'], '1');
    expect(find.text('Megha Mishra'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Satisfaction · template FSS-T7-v1.0'), findsOneWidget);
    expect(find.text('No surveys'), findsNothing);

    await tester.tap(find.text('Megha Mishra'));
    await tester.pumpAndSettle();
    expect(find.text('13 Nov 2026 → 27 Nov 2026'), findsOneWidget);
    expect(find.text('English · Amharic'), findsOneWidget);
    expect(find.text('0 of 20'), findsOneWidget);
    expect(find.text('Collect response'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pump();
    expect(find.text('Megha Mishra'), findsNothing);
    expect(find.text('No surveys'), findsOneWidget);
  });

  testWidgets('collect response posts the farmer answers', (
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
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _SurveyScript script = _SurveyScript();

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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SurveyPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Megha Mishra'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Collect response'));
    await tester.pumpAndSettle();

    final http.BaseRequest detail = script.requests.firstWhere(
      (http.BaseRequest item) =>
          item.url.path == '/v1/da-services/surveys/DA-SRV-2026-0000337',
    );
    final http.BaseRequest farmers = script.requests.lastWhere(
      (http.BaseRequest item) => item.url.path.endsWith('/farmers'),
    );
    expect(detail.method, 'GET');
    expect(farmers.url.queryParameters['page_size'], '500');
    expect(farmers.url.queryParameters['search_text'], 'FR-');
    expect(find.text('New sample'), findsWidgets);
    expect(find.text('Select a farmer to begin'), findsOneWidget);
    expect(find.text('3 questions · consent is taken first.'), findsOneWidget);
    expect(find.text('0 of 6 farmers'), findsOneWidget);

    await tester.tap(find.text('Select farmer...'));
    await tester.pumpAndSettle();
    expect(find.text('FR-906129387150'), findsOneWidget);
    await tester.tap(find.text('Selamawit Dawitn Tadesse'));
    await tester.pumpAndSettle();
    expect(find.text('FR-906129387150'), findsWidgets);
    expect(find.text('Lekatit'), findsWidgets);
    expect(find.textContaining('consents to take part'), findsOneWidget);

    await tester.tap(find.text('Farmer consents — continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();
    expect(find.textContaining('test que 1'), findsOneWidget);
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 answered'), findsOneWidget);

    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('one'));
    await tester.tap(find.text('two'));
    await tester.tap(find.text('three'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 3 answered'), findsOneWidget);

    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();
    expect(find.text('Some questions still need an answer'), findsOneWidget);
    expect(find.text('This question needs an answer.'), findsOneWidget);
    expect(
      script.requests.where((http.BaseRequest item) => item.method == 'POST'),
      isEmpty,
    );

    await tester.enterText(
      find.byKey(const Key('survey-text-p6')),
      'Test survey feature.',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();

    final http.Request posted = script.requests.lastWhere(
      (http.BaseRequest item) => item.method == 'POST',
    ) as http.Request;
    expect(
      posted.url.path,
      '/v1/da-services/surveys/DA-SRV-2026-0000337/responses',
    );
    final Map<String, dynamic> body =
        jsonDecode(posted.body) as Map<String, dynamic>;
    expect(body['farmer_id'], 'FR-906129387150');
    expect(body['kebele'], 'Lekatit');
    final RegExp stamp = RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$');
    expect(body['started_at'], matches(stamp));
    expect(body['completed_at'], matches(stamp));
    expect(
      (body['started_at'] as String).compareTo(body['completed_at'] as String),
      lessThanOrEqualTo(0),
    );
    expect(body['consent'], 'granted');
    expect(body['sync_state'], 'Synced');
    expect(body['client_op_id'], startsWith('rsp-'));
    expect(posted.body.contains('DA-5167618350'), isFalse);
    final Map<String, dynamic> answers =
        body['answers'] as Map<String, dynamic>;
    expect(answers.keys, unorderedEquals(<String>['p4', 'p5', 'p6']));
    expect(answers['p4'], '5');
    expect(answers['p5'], <String>['one', 'two', 'three']);
    expect(answers['p6'], 'Test survey feature.');
    expect(find.textContaining('outside DA'), findsOneWidget);

    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();
    final http.Request retried = script.requests.lastWhere(
      (http.BaseRequest item) => item.method == 'POST',
    ) as http.Request;
    final Map<String, dynamic> again =
        jsonDecode(retried.body) as Map<String, dynamic>;
    expect(again['client_op_id'], body['client_op_id']);
    expect(again['completed_at'], body['completed_at']);
  });

  testWidgets('answered farmers are marked and cannot be chosen', (
    WidgetTester tester,
  ) async {
    final _AnsweredScript script = _AnsweredScript();
    await _openCollect(tester, script);

    await tester.tap(find.text('Select farmer...'));
    await tester.pumpAndSettle();
    expect(find.text('answered'), findsNWidgets(2));
    expect(find.text('FR-7969454897'), findsOneWidget);

    await tester.tap(find.text('Juli Sachin Shreya'));
    await tester.tap(find.text('Megha Shankar'));
    await tester.pumpAndSettle();
    expect(find.text('answered'), findsNWidgets(2));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Select a farmer to begin'), findsOneWidget);

    await tester.tap(find.text('Select farmer...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vedant Vasant'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('survey-text-p1')), 'Hoe');
    await tester.pump();
    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();

    expect(script.posted.single['farmer_id'], 'FR-5816325618');
    expect(script.posted.single['answers'], <String, Object?>{'p1': 'Hoe'});
    expect(find.text('Response submitted'), findsOneWidget);
    expect(script.detailLoads, 2);
    expect(script.listLoads, 2);
    expect(find.text('3 of 3 farmers'), findsOneWidget);

    await tester.tap(find.text('Vedant Vasant (FR-5816325618) — Damota'));
    await tester.pumpAndSettle();
    expect(find.text('answered'), findsNWidgets(3));
    await tester.tap(find.text('Vedant Vasant'));
    await tester.pumpAndSettle();
    expect(find.text('answered'), findsNWidgets(3));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Response submitted'), findsOneWidget);
  });

  testWidgets('a saved response stays answered if the refresh fails', (
    WidgetTester tester,
  ) async {
    final _AnsweredScript script = _AnsweredScript()..failRefresh = true;
    await _openCollect(tester, script);
    await tester.tap(find.text('Select farmer...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vedant Vasant'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('survey-text-p1')), 'Hoe');
    await tester.pump();
    await tester.tap(find.byKey(const Key('survey-next')));
    await tester.pumpAndSettle();
    expect(find.text('Response submitted'), findsOneWidget);

    await tester.tap(find.text('Vedant Vasant (FR-5816325618) — Damota'));
    await tester.pumpAndSettle();
    expect(find.text('answered'), findsNWidgets(3));
  });
}

Future<void> _openCollect(WidgetTester tester, http.BaseClient script) async {
  tester.view.physicalSize = const Size(400, 2400);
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SurveyPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Megha Mishra'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Collect response'));
  await tester.pumpAndSettle();
}

class _AnsweredScript extends http.BaseClient {
  final List<String> answered = <String>['FR-7969454897', 'internal-3'];
  final List<Map<String, dynamic>> posted = <Map<String, dynamic>>[];
  bool failRefresh = false;
  int detailLoads = 0;
  int listLoads = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    int status = 200;
    Object body = _surveys;
    if (path.endsWith('/responses')) {
      final Map<String, dynamic> sent =
          jsonDecode((request as http.Request).body) as Map<String, dynamic>;
      posted.add(sent);
      answered.add(sent['farmer_id'] as String);
      body = <String, Object?>{
        'data': null,
        'message': 'Survey response saved',
        'status': 'success',
      };
    } else if (path.endsWith('/farmers')) {
      body = <String, Object?>{
        'status': 'success',
        'data': <Map<String, Object?>>[
          for (final (String id, String reg, String name)
              in <(String, String, String)>[
                ('internal-1', 'FR-7969454897', 'Juli Sachin Shreya'),
                ('internal-2', 'FR-5816325618', 'Vedant Vasant'),
                ('internal-3', 'FR-9258172320', 'Megha Shankar'),
              ])
            <String, Object?>{
              'internal_record_id': id,
              'functional_record_id': reg,
              'record_name': name,
              'kebele_name': 'Damota',
            },
        ],
        'meta': <String, Object?>{'total': 3},
      };
    } else if (path.contains('/surveys/')) {
      detailLoads++;
      if (failRefresh && detailLoads > 1) {
        status = 500;
        body = <String, Object?>{'message': 'Unavailable'};
      } else {
        body = <String, Object?>{
          'status': 'success',
          'data': <String, Object?>{
            'id': 'DA-SRV-2026-0000337',
            'name': 'Agricultural Inputs Service',
            'status': 'Open',
            'answered': answered,
            'collected': answered.length,
            'parameters': <Map<String, Object?>>[
              <String, Object?>{
                'id': 'p1',
                'order': 1,
                'prompt': 'What equipments you get',
                'required': true,
                'type': 'text',
              },
            ],
          },
        };
      }
    } else if (path.endsWith('/surveys')) {
      listLoads++;
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _SurveyScript extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final String path = request.url.path;
    final int status = path.endsWith('/responses') ? 403 : 200;
    final Object? body = path.endsWith('/responses')
        ? _denied
        : path.endsWith('/farmers')
        ? _farmers
        : path.contains('/surveys/')
        ? _detail
        : _surveys;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _surveys = <String, Object?>{
  'status': 'success',
  'data': <Map<String, Object?>>[
    <String, Object?>{
      'answered': <Object>[],
      'collected': 0,
      'id': 'DA-SRV-2026-0000337',
      'languages': <String>['English', 'Amharic'],
      'name': 'Megha Mishra',
      'queued': 0,
      'status': 'Open',
      'targetFarmers': 20,
      'templateVersion': 'FSS-T7-v1.0',
      'type': 'Satisfaction',
      'window': <String, String>{'close': '27 Nov 2026', 'open': '13 Nov 2026'},
      'window_close': '2026-11-27',
      'window_open': '2026-11-13',
    },
  ],
};

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmers': <Map<String, Object?>>[
      <String, Object?>{
        'farmer_id': '9a2ddcb2-1d06-451c-9c09-5151f8107b14',
        'farmer_name': 'Selamawit Dawitn Tadesse',
        'kebele': 'Lekatit',
        'reg_id': 'FR-906129387150',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
      },
    ],
    'total': 6,
  },
};

const Map<String, Object?> _detail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'collected': 0,
    'estMinutes': 4,
    'id': 'DA-SRV-2026-0000337',
    'languages': <String>['English'],
    'name': 'New sample',
    'status': 'Open',
    'targetFarmers': 20,
    'templateVersion': 'FSS-T9-v1.0',
    'type': 'Satisfaction',
    'window': <String, String>{'close': '01 Dec 2026', 'open': '17 Nov 2026'},
    'parameters': <Map<String, Object?>>[
      <String, Object?>{
        'helper': 'A declined consent ends the response.',
        'id': 'p1',
        'order': 1,
        'prompt': 'The farmer consents to take part in this survey and understands responses are used to improve extension services.',
        'required': true,
        'type': 'consent',
      },
      <String, Object?>{
        'id': 'p2',
        'order': 2,
        'prefill': 'Farmer Registry',
        'prompt': 'Farmer ID',
        'required': true,
        'type': 'auto',
      },
      <String, Object?>{
        'id': 'p3',
        'order': 3,
        'prefill': 'DA assignment',
        'prompt': 'Kebele',
        'required': true,
        'type': 'auto',
      },
      <String, Object?>{
        'helper': '1 = very dissatisfied · 5 = very satisfied',
        'id': 'p4',
        'order': 4,
        'prompt': 'test que 1',
        'required': true,
        'type': 'rating',
      },
      <String, Object?>{
        'id': 'p5',
        'options': <String>['one', 'two', 'three', 'four'],
        'order': 5,
        'prompt': 'test que 2',
        'required': true,
        'type': 'multi',
      },
      <String, Object?>{
        'id': 'p6',
        'order': 6,
        'prompt': 'test que three',
        'required': true,
        'type': 'text',
      },
    ],
  },
};

const Map<String, Object?> _denied = <String, Object?>{
  'code': 'PERMISSION_DENIED',
  'details': <String, Object?>{},
  'message': "Farmer 9a2ddcb2-1d06-451c-9c09-5151f8107b14 is in Woreda Shire Endaslasie town, outside DA DA-5167618350's Woreda.",
  'status': 'error',
};
