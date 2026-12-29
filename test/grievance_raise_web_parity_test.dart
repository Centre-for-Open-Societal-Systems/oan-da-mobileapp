import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/network/api_result.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/grievances/data/grievance_web_rules.dart';
import 'package:open_agri_net/features/grievances/presentation/da_raise_grievance_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_widgets.dart';

const String _subject = 'Seed delivered late to the kebele';
const String _story = 'The seed came three weeks after the rain started.';

void main() {
  test('mobile numbers become +251 numbers', () {
    for (final String value in <String>[
      '0911234567',
      '911234567',
      '+251 91 123 4567',
      '251-911-234-567',
      '(0)911.234.567',
    ]) {
      expect(grievanceMobile(value), '+251911234567', reason: value);
    }
    expect(grievanceMobile('0711234567'), '+251711234567');
    for (final String value in <String>[
      '',
      '12345',
      '0811234567',
      '09112345678',
    ]) {
      expect(grievanceMobile(value), isNull, reason: value);
    }
  });

  test('emails and roles follow the portal', () {
    expect(grievanceEmailValid('name@example.org'), isTrue);
    expect(grievanceEmailValid('name@example'), isFalse);
    expect(grievanceEmailValid('na me@example.org'), isFalse);
    expect(grievanceRole('Executive'), GrievanceRole.executive);
    expect(grievanceRole('Administrator'), GrievanceRole.other);
    expect(grievanceRole('Development Agent'), GrievanceRole.agent);
    expect(grievanceRole(''), GrievanceRole.agent);
  });

  test('the status PIN is read only for a sensitive grievance', () {
    GrievanceReceipt receipt(Object? sensitive, Object? pin) =>
        GrievanceReceipt.fromResponse(
          ApiResult(
            statusCode: 200,
            status: ApiStatus.success,
            json: <String, Object?>{
              'data': <String, Object?>{
                'ticket_id': 'internal',
                'ticket_number': '1-001-0001-0',
                'is_sensitive': sensitive,
                'status_pin': pin,
              },
            },
          ),
        );
    for (final Object sensitive in <Object>[true, 1, '1', ' True ']) {
      expect(receipt(sensitive, '4821').statusPin, '4821');
    }
    expect(receipt(true, 4821).statusPin, '4821');
    for (final Object? sensitive in <Object?>[false, 0, null, 'no']) {
      expect(receipt(sensitive, '4821').statusPin, isEmpty);
    }
    expect(receipt(false, null).ticket, '1-001-0001-0');
    expect(receipt(false, null).pending, isFalse);
  });

  test('logs hide the status PIN and nothing else', () {
    expect(
      redactStatusPin('{"ticket_id":"A-1","status_pin":"4821","x":"4821"}'),
      '{"ticket_id":"A-1","status_pin":"[hidden]","x":"4821"}',
    );
    expect(
      redactStatusPin('{"status_pin" : 4821}'),
      '{"status_pin" : "[hidden]"}',
    );
    final String nested = jsonEncode(<String, String>{
      'message': '{"status_pin": "4821", "code": 7}',
    });
    expect(redactStatusPin(nested), isNot(contains('4821')));
    expect(redactStatusPin(nested), contains('code'));
  });

  testWidgets('a refusal keeps the form open and offline does too', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()
      ..answer = (400, <String, Object?>{'message': 'Kebele is not covered.'});
    final _Connection connection = _Connection();
    await _open(tester, server, connection: connection);
    await _fill(tester);
    await _submit(tester);

    expect(find.text('Grievance not submitted'), findsOneWidget);
    expect(find.text('Kebele is not covered.'), findsOneWidget);
    expect(find.text(_story), findsOneWidget);

    connection.online = false;
    final int sent = server.posted.length;
    await _submit(tester);
    expect(server.posted, hasLength(sent));
    expect(
      find.text(
        'Could not reach the server. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.text(_story), findsOneWidget);
    expect(find.text('Save draft'), findsNothing);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('a queued grievance says so', (WidgetTester tester) async {
    final _Server server = _Server()
      ..answer = (
        200,
        <String, Object?>{
          'data': <String, Object?>{
            'sync_state': 'pending',
            'queue_ref': 'Q-17',
          },
        },
      );
    await _open(tester, server);
    await _fill(tester);
    await _submit(tester);
    expect(find.text('Queued for the Grievance Service'), findsOneWidget);
    expect(
      find.text(
        'The Grievance Service is temporarily unavailable. It is forwarded '
        'automatically; the external case ID is assigned then.',
      ),
      findsOneWidget,
    );
    expect(find.text('Reference: Q-17'), findsOneWidget);
    expect(find.text('Your status PIN'), findsNothing);
  });

  testWidgets('a sensitive grievance shows its PIN and never logs it', (
    WidgetTester tester,
  ) async {
    final List<String> logs = <String>[];
    final DebugPrintCallback print = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => logs.add(message ?? '');
    try {
      final _Server server = _Server()
        ..answer = (
          200,
          <String, Object?>{
            'data': <String, Object?>{
              'ticket_number': '1-001-0001-0',
              'is_sensitive': true,
              'status_pin': '738291',
            },
          },
        );
      await _open(tester, server);
      await _fill(tester);
      await _submit(tester);
    } finally {
      debugPrint = print;
    }
    expect(find.text('Submitted to the Grievance Service'), findsOneWidget);
    expect(find.text('Your status PIN'), findsOneWidget);
    expect(find.text('738291'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Status PIN 7 3 8 2 9 1')),
      findsOneWidget,
    );
    expect(find.text('Reference: 1-001-0001-0'), findsOneWidget);
    final String printed = logs.join('\n');
    expect(
      printed,
      matches(RegExp(r'API POST \S+/v1/da-services/grievances 200(\n|$)')),
    );
    for (final String secret in <String>[
      '738291',
      'status_pin',
      '1-001-0001-0',
      _subject,
      _story,
      'submitter_name',
      'contact_mobile',
    ]) {
      expect(printed, isNot(contains(secret)), reason: secret);
    }
  });

  test('raising a grievance with files prints no details', () async {
    final List<String> logs = <String>[];
    final DebugPrintCallback print = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => logs.add(message ?? '');
    try {
      final _Server server = _Server()
        ..answer = (400, <String, Object?>{'message': 'Refused $_story'});
      final ApiClient client = ApiClient(
        client: server,
        baseUrl: 'https://example.test',
      );
      final ApiResult result = await DaServicesApi(client).raiseGrievance(
        <String, Object?>{'subject': _subject, 'description': _story},
        files: <({String name, List<int> bytes})>[
          (name: 'my-land.pdf', bytes: <int>[1, 2, 3]),
        ],
      );
      expect(result.message, 'Refused $_story');
      server.answer = (200, <String, Object?>{'message': 'Also kept'});
      await client.post('/v1/other', body: <String, Object?>{'kept': 'yes'});
    } finally {
      debugPrint = print;
    }
    final String printed = logs.join('\n');
    for (final String detail in <String>[_subject, _story, 'my-land.pdf']) {
      expect(printed, isNot(contains(detail)), reason: detail);
    }
    expect(printed, contains('/v1/other {"kept":"yes"}'));
    expect(printed, contains('Also kept'));
  });

  testWidgets('consent is optional and an email is checked', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await _open(tester, server);
    await _fill(tester);
    final Finder email = find.descendant(
      of: find.byKey(const Key('raise-email')),
      matching: find.byType(TextField),
    );
    expect(find.text('Optional.'), findsOneWidget);
    await tester.enterText(email, 'name@example');
    await tester.pump();
    expect(
      find.text('Enter a valid email address, e.g. name@example.org.'),
      findsOneWidget,
    );
    expect(_canSubmit(tester), isFalse);
    await tester.enterText(email, 'name@example.org');
    await tester.tap(find.textContaining('consents to sharing'));
    await tester.pump();
    expect(_canSubmit(tester), isTrue);
    await _submit(tester);

    final Map<String, Object?> posted = server.posted.single;
    expect(posted['contact_email'], 'name@example.org');
    expect(posted['consent_given'], 0);
    expect(posted['contact_mobile'], '+251911234567');
    expect(posted['administrative_area'], 'ET01010805');
    expect(posted['administrative_unit'], 'Lekatit');
  });

  testWidgets('for a farmer the DA name is locked and no priority is sent', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server();
    await _open(tester, server, phone: '12345');
    await tester.tap(find.text('On behalf of a farmer'));
    await tester.pumpAndSettle();
    expect(find.text('Your name, from your DA record.'), findsOneWidget);
    expect(find.text('Ethiopian mobile, e.g. 0911234567.'), findsOneWidget);
    await tester.tap(find.textContaining('FARMER ID'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zewditu Bekele'));
    await tester.pumpAndSettle();
    await _fill(tester);
    expect(_canSubmit(tester), isFalse);
    final Finder mobile = find.descendant(
      of: find.byKey(const Key('raise-mobile')),
      matching: find.byType(TextField),
    );
    await tester.enterText(mobile, '0811');
    await tester.pump();
    expect(_canSubmit(tester), isFalse);
    await tester.enterText(mobile, '0911 000 111');
    await tester.pump();
    await _submit(tester);

    final Map<String, Object?> posted = server.posted.single;
    expect(posted['raised_for'], 'Farmer');
    expect(posted['farmer_id'], 'FR-7921760323');
    expect(posted['submitter_type'], 'Individual Farmer');
    expect(posted['submitter_name'], 'Selamawit Tesfaye');
    expect(posted['contact_mobile'], '+251911000111');
    expect(posted.containsKey('priority'), isFalse);
  });

  testWidgets('failed categories and areas are explained', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()..broken = true;
    await _open(tester, server);
    expect(find.text('Categories unavailable'), findsOneWidget);
    expect(find.text('Service is down'), findsOneWidget);
    expect(
      find.text('Could not load the areas. Please try again.'),
      findsOneWidget,
    );
    expect(_canSubmit(tester), isFalse);
  });

  testWidgets('the shortest description comes from the registry', (
    WidgetTester tester,
  ) async {
    final _Server server = _Server()..minDescription = 60;
    await _open(tester, server);
    await _fill(tester);
    expect(
      find.text('Description must contain at least 60 characters.'),
      findsOneWidget,
    );
    expect(_canSubmit(tester), isFalse);
  });
}

bool _canSubmit(WidgetTester tester) => tester
    .widget<VisitActionButton>(find.widgetWithText(VisitActionButton, 'Submit'))
    .enabled;

Future<void> _fill(WidgetTester tester) async {
  Finder field(String hint) => find.byWidgetPredicate(
    (Widget widget) =>
        widget is TextField && widget.decoration?.hintText == hint,
  );
  await tester.enterText(field('Short title'), _subject);
  await tester.enterText(field('What happened, where, and when'), _story);
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text('Submit'));
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  _Server server, {
  _Connection? connection,
  String phone = '0911234567',
}) async {
  tester.view.physicalSize = const Size(390, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(
    LocalAccount(
      email: 'da@example.com',
      fullName: 'Selamawit Tesfaye',
      phone: phone,
      passwordHash: 'hash',
      token: 'token',
      pending: false,
      kebele: 'ET01010805',
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(connection ?? _Connection()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            client: server,
            baseUrl: 'https://example.test',
            credentials: AccountStore(database),
          ),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DaRaiseGrievancePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Connection implements ConnectivityPort {
  bool online = true;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Server extends http.BaseClient {
  final List<Map<String, Object?>> posted = <Map<String, Object?>>[];
  (int, Map<String, Object?>) answer = (
    200,
    <String, Object?>{
      'data': <String, Object?>{'ticket_number': '1-001-0001-0'},
    },
  );
  bool broken = false;
  int? minDescription;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    final Map<String, String> query = request.url.queryParameters;
    int status = 200;
    Object? data = <String, Object?>{};
    Map<String, Object?>? body;
    if (request.method == 'POST' && request is http.Request) {
      posted.add(jsonDecode(request.body) as Map<String, Object?>);
      (status, body) = answer;
    } else if (request is http.MultipartRequest) {
      (status, body) = answer;
    } else if (broken) {
      status = 503;
      body = <String, Object?>{'message': 'Service is down'};
    } else if (path.endsWith('/options')) {
      data = <String, Object?>{
        'min_description_length': ?minDescription,
        'categories': <Object>[
          <String, Object?>{
            'label': 'Inputs',
            'subcategories': <String>['Late delivery'],
          },
        ],
        'submitter_types': <Object>[
          <String, Object?>{'code': 'DA', 'type_name': 'Development Agent'},
          <String, Object?>{'code': 'IND', 'type_name': 'Individual Farmer'},
        ],
      };
    } else if (path.endsWith('/get_master_data')) {
      final (String code, String name) = switch (query['field_name']) {
        'region' => ('ET01', 'Tigray'),
        'zone' => ('ET0101', 'North Western'),
        'woreda' => ('ET010108', 'Shire Endaslasie town'),
        _ => ('ET01010805', 'Lekatit'),
      };
      data = <Object>[
        <String, Object?>{'code': code, 'name': name},
      ];
    } else if (path.endsWith('/farmers')) {
      data = <Object>[
        <String, Object?>{
          'farmer_id': 'uuid-1',
          'farmer_name': 'Zewditu Bekele',
          'reg_id': 'FR-7921760323',
        },
      ];
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(jsonEncode(body ?? <String, Object?>{'data': data})),
      ),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}
