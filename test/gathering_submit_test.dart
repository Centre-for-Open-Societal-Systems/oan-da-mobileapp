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
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';

void main() {
  testWidgets('gathering requires both coordinates or neither, then posts', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);
    final _GatheringScript script = _GatheringScript();

    await tester.pumpWidget(_app(database: database, script: script));
    await tester.pumpAndSettle();
    await _openGathering(tester);

    await _enter(tester, 'gathering-title', 'Kebele briefing');
    await _enter(tester, 'gathering-purpose', 'Share the visit plan');
    await _enter(tester, 'gathering-venue', 'Lekatit hall');
    await _enter(tester, 'gathering-landmark', 'Near the school');
    await _enter(tester, 'gathering-latitude', '14.3125');
    await tester.pump();

    await _submit(tester);
    expect(
      find.text('Enter both latitude and longitude, or leave both empty.'),
      findsOneWidget,
    );
    expect(
      script.posts.where(
        (http.Request request) => request.url.path.endsWith('/gatherings'),
      ),
      isEmpty,
    );

    await _enter(tester, 'gathering-longitude', '38.7469');
    await tester.pump();
    expect(
      find.text('Enter both latitude and longitude, or leave both empty.'),
      findsNothing,
    );

    await _submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('Gathering planned'), findsOneWidget);

    final http.Request post = script.posts.singleWhere(
      (http.Request request) => request.url.path.endsWith('/gatherings'),
    );
    expect(post.url.path, '/v1/da-services/gatherings');
    final Map<String, Object?> body =
        jsonDecode(post.body) as Map<String, Object?>;
    expect(body['user'], 'da@example.com');
    expect(body['title'], 'Kebele briefing');
    expect(body['purpose'], 'Share the visit plan');
    expect(body['scheduled_date'], _iso(_calendarDay()));
    expect(body['scheduled_time'], _clockMinute());
    expect(body['location'], <String, Object?>{
      'name': 'Lekatit hall',
      'landmark': 'Near the school',
      'lat': 14.3125,
      'lng': 38.7469,
    });
    expect(body['farmers'], <Object>[
      <String, Object?>{
        'farmer_id': 'FR-763298575803',
        'farmer_name': 'Genet Bekele Mulugeta',
        'phone': '+251977961714',
      },
    ]);
    expect(body['notify_farmers_sms'], true);
    expect(
      body['client_op_id'],
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(body.containsKey('kebele'), isFalse);
    expect(body.containsKey('kebele_code'), isFalse);
    expect(body.containsKey('scheduled_at'), isFalse);
  });

  testWidgets('empty gathering coordinates are omitted and API errors alert', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);
    final _GatheringScript script = _GatheringScript(
      postStatus: 400,
      postMessage: 'DA DA-6737154580 has no Effective Kebele Assignment.',
    );

    await tester.pumpWidget(_app(database: database, script: script));
    await tester.pumpAndSettle();
    await _openGathering(tester);

    await _enter(tester, 'gathering-title', 'Kebele briefing');
    await _enter(tester, 'gathering-venue', 'Lekatit hall');
    await tester.pump();

    await _submit(tester);
    await tester.pumpAndSettle();

    final http.Request post = script.posts.singleWhere(
      (http.Request request) => request.url.path.endsWith('/gatherings'),
    );
    final Map<String, Object?> body =
        jsonDecode(post.body) as Map<String, Object?>;
    final Map<String, Object?> location =
        body['location']! as Map<String, Object?>;
    expect(location.containsKey('lat'), isFalse);
    expect(location.containsKey('lng'), isFalse);
    expect(find.byKey(const Key('app-error-alert')), findsOneWidget);
    expect(
      find.text('DA DA-6737154580 has no Effective Kebele Assignment.'),
      findsOneWidget,
    );
    expect(find.text('Gathering planned'), findsNothing);
  });
}

Future<void> _openGathering(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
  await tester.pump();
  await tester.tap(find.text('Plan a visit / gathering (1)'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Gathering (upto 20)'));
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final Finder field = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(TextFormField),
  );
  await tester.scrollUntilVisible(
    field,
    280,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.enterText(field, value);
}

Future<void> _submit(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Plan gathering'),
    280,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Plan gathering'));
  await tester.pump();
}

Widget _app({required AppDatabase database, required _GatheringScript script}) {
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
      locale: Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MyFarmersListPage(),
    ),
  );
}

const LocalAccount _account = LocalAccount(
  email: 'da@example.com',
  fullName: 'DA Agent',
  phone: '',
  passwordHash: 'hash',
  token: 'token',
  pending: false,
);

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _GatheringScript extends http.BaseClient {
  _GatheringScript({this.postStatus = 200, this.postMessage});

  final int postStatus;
  final String? postMessage;
  final List<http.Request> posts = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    if (sent.method == 'POST') {
      posts.add(sent);
      final Object body = postStatus == 200
          ? <String, Object?>{
              'status': 'success',
              'data': <String, Object?>{'name': 'DA-GATH-1'},
            }
          : <String, Object?>{'status': 'error', 'message': postMessage};
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
        postStatus,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_farmers))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmers': <Object>[
      <String, Object?>{
        'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
        'farmer_name': 'Genet Bekele Mulugeta',
        'kebele': 'Lekatit',
        'phone': '+251977961714',
        'reg_id': 'FR-763298575803',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
        'total_land_hectares': 2,
      },
    ],
    'total': 1,
  },
};

DateTime _calendarDay() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String _iso(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

String _clockMinute() {
  final DateTime now = DateTime.now();
  final String hour = now.hour.toString().padLeft(2, '0');
  final String minute = now.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
