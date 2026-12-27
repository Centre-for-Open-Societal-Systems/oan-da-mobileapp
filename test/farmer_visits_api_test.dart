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
import 'package:open_agri_net/features/visits/presentation/visit_outcome_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_widgets.dart';
import 'package:open_agri_net/features/visits/presentation/visit_upload_evidence_page.dart';

void main() {
  testWidgets('my farmer visits loads today, all dates, and visit actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1800);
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
          home: FarmerVisitsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.Request today = script.requests.first;
    expect(today.method, 'GET');
    expect(today.url.path, '/v1/da-services/visits');
    expect(today.url.queryParameters.containsKey('da_id'), isFalse);
    expect(today.url.queryParameters['date'], isNotEmpty);
    expect(today.url.queryParameters.containsKey('limit'), isFalse);
    expect(find.text('Upload Evidence'), findsOneWidget);
    expect(find.text('+ Plan visit'), findsOneWidget);
    await tester.tap(find.text('Upload Evidence'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitUploadEvidencePage), findsOneWidget);
    expect(find.text('Upload evidence'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitUploadEvidencePage), findsNothing);
    final Rect upload = tester.getRect(find.text('Upload Evidence'));
    final Rect plan = tester.getRect(find.text('+ Plan visit'));
    expect(upload.center.dy, closeTo(plan.center.dy, 4));
    expect(plan.left, greaterThan(upload.right));
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('All dates'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('For today'), findsNWidgets(4));
    final List<Size> cardSizes = tester
        .widgetList<VisitSummaryCard>(find.byType(VisitSummaryCard))
        .map((VisitSummaryCard card) => tester.getSize(find.byWidget(card)))
        .toList();
    expect(cardSizes, hasLength(4));
    expect(
      cardSizes.every(
        (Size size) =>
            size.width == cardSizes.first.width &&
            size.height == cardSizes.first.height,
      ),
      isTrue,
    );
    expect(find.text('No visits for this date'), findsOneWidget);
    expect(find.byIcon(Icons.download_outlined), findsNothing);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.text('Advanced Filters'), findsOneWidget);
    expect(find.text('Kebele'), findsNothing);
    expect(find.text('Crop'), findsNothing);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Date range'), findsOneWidget);
    expect(find.text('Last 30 days'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);
    expect(find.text('Apply Filters'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Search status...'), findsOneWidget);
    expect(find.text('Physical Visit Complete'), findsOneWidget);
    expect(find.text('Superseded'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('In progress'), findsNothing);
    expect(find.text('Missed'), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Advanced Filters'), findsNothing);

    await tester.tap(find.byKey(const Key('visits-all-dates')));
    await tester.pumpAndSettle();

    final http.Request all = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'GET' &&
          request.url.path == '/v1/da-services/visits',
    );
    expect(all.url.queryParameters.containsKey('da_id'), isFalse);
    expect(all.url.queryParameters['limit'], '500');
    expect(all.url.queryParameters.containsKey('date'), isFalse);
    expect(find.text('FR-906129387150'), findsWidgets);
    expect(find.text('For all dates'), findsNWidgets(4));
    expect(find.text('Planned'), findsWidgets);
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000353')));
    await tester.pump();
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('Nov 16, 2026'), findsOneWidget);
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();

    final http.Request detail = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'GET' &&
          request.url.path.endsWith('/visits/DA-VIS-2026-0000353'),
    );
    expect(detail.method, 'GET');
    expect(find.text('Visit Details'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Selamawit Dawit Tadesse'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text('SD')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Farmer : Damota kebele'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('FR-906129387150'),
      ),
      findsOneWidget,
    );
    expect(find.text('Farmer ID'), findsOneWidget);
    expect(find.text('Visit type'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Crop Survey'),
      ),
      findsOneWidget,
    );
    expect(find.text('Purpose'), findsOneWidget);
    expect(find.text('Priority'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text('Medium')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Location (lat, lng)'),
      ),
      80,
      scrollable: find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Location (lat, lng)'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text('0, 0')),
      findsOneWidget,
    );
    expect(find.text('Visit ID'), findsNothing);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('DA-5167618350'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.descendant(of: find.byType(Dialog), matching: find.text('Damota')),
      80,
      scrollable: find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(Scrollable),
      ),
    );
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text('Damota')),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('41006888010'),
      ),
      findsNothing,
    );
    expect(find.text('Planned'), findsWidgets);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Visit Details'), findsNothing);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final http.Request start = script.requests.lastWhere(
      (http.Request request) => request.url.path.endsWith('/start'),
    );
    final Map<String, Object?> startBody =
        jsonDecode(start.body) as Map<String, Object?>;
    expect(start.method, 'POST');
    expect(startBody['farmer_present'], true);
    expect(startBody['client_op_id'], isNotEmpty);
    final Map<String, Object?> gps = startBody['gps']! as Map<String, Object?>;
    expect(gps.containsKey('lat'), isTrue);
    expect(gps.containsKey('lng'), isTrue);
    expect(gps.containsKey('accuracy_m'), isTrue);

    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000385')));
    await tester.pump();
    await tester.tap(find.text('Log outcome'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitOutcomePage), findsOneWidget);
    final http.Request outcome = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'GET' &&
          request.url.path.endsWith('/visits/DA-VIS-2026-0000385'),
    );
    expect(outcome.method, 'GET');
    expect(find.text('Start farm visit'), findsOneWidget);
    expect(find.text('Log visit outcome'), findsOneWidget);
    expect(find.text('Crop Survey'), findsOneWidget);
    expect(find.text('None'), findsOneWidget);
    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();
    expect(find.text('Follow-up visit'), findsOneWidget);
    expect(find.text('Task'), findsOneWidget);
    await tester.tap(find.text('Task'));
    await tester.pumpAndSettle();
    expect(find.text('Task'), findsOneWidget);
    expect(find.text('Follow-up visit'), findsNothing);
    expect(find.textContaining('Planning-round crop survey'), findsWidgets);
    expect(find.textContaining('Selamawit Dawit Tadesse'), findsOneWidget);
    expect(find.text('Understood — will apply'), findsNothing);
    expect(find.text('Save draft'), findsOneWidget);
    expect(find.text('Submit visit report'), findsOneWidget);
    expect(find.text('Activity report — 2026-W45'), findsNothing);
    expect(find.text('Crop'), findsWidgets);
    await tester.enterText(find.byType(TextFormField).at(2), 'test response');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'Armyworm infestation — inspect and agree next steps',
    );
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'Advise- do irrigation',
    );
    await tester.enterText(
      find.byType(TextFormField).at(5),
      '50 KG DAP voucher redeemed',
    );
    await tester.enterText(find.byType(TextFormField).at(6), 'follow up');
    await tester.ensureVisible(find.text('Submit visit report'));
    await tester.tap(find.text('Submit visit report'));
    await tester.pumpAndSettle();
    final http.Request submitted = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'POST' && request.url.path.endsWith('/submit'),
    );
    expect(submitted.url.path, endsWith('/visits/DA-VIS-2026-0000353/submit'));
    final Map<String, Object?> submittedBody =
        jsonDecode(submitted.body) as Map<String, Object?>;
    expect(
      submittedBody['purpose'],
      'Planning-round crop survey — record plot boundary and crop split',
    );
    expect(submittedBody['farmer_response'], 'test response');
    expect(
      submittedBody['observed'],
      'Armyworm infestation — inspect and agree next steps',
    );
    expect(submittedBody['advice_given'], 'Advise- do irrigation');
    expect(submittedBody['inputs_actions'], '50 KG DAP voucher redeemed');
    expect(submittedBody['client_op_id'], isNotEmpty);
    final Map<String, Object?> next =
        submittedBody['next_action']! as Map<String, Object?>;
    expect(next['type'], 'Task');
    expect(next['note'], 'follow up');
    expect(next['date'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    expect(find.byType(VisitOutcomePage), findsNothing);
    expect(find.byType(FarmerVisitsPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000356')));
    await tester.pump();
    expect(find.text('Start'), findsNothing);
    expect(find.text('Reschedule'), findsNothing);

    await tester.tap(find.byKey(const Key('visit-expand-DA-VIS-2026-0000353')));
    await tester.pump();
    await tester.tap(find.text('Reschedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select a reason'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agent schedule conflict'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final http.Request moved = script.requests.lastWhere(
      (http.Request request) => request.url.path.endsWith('/reschedule'),
    );
    final Map<String, Object?> movedBody =
        jsonDecode(moved.body) as Map<String, Object?>;
    expect(moved.url.path, endsWith('/visits/DA-VIS-2026-0000353/reschedule'));
    final DateTime now = DateTime.now();
    final String nowIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    expect(movedBody['scheduled_date'], nowIso);
    expect(movedBody['scheduled_time'], '09:00');
    expect(movedBody['reason'], 'Agent schedule conflict');
    expect(movedBody.containsKey('date'), isFalse);
    expect(movedBody.containsKey('time'), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _VisitScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final String path = sent.url.path;
    final Object body = sent.method == 'POST'
        ? <String, Object?>{'status': 'success', 'message': 'Visit updated'}
        : path.endsWith('/get_master_data')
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
        : path.endsWith('/DA-VIS-2026-0000353') ||
              path.endsWith('/DA-VIS-2026-0000385')
        ? _detail
        : sent.url.queryParameters.containsKey('date')
        ? _empty
        : _list;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _empty = <String, Object?>{
  'status': 'success',
  'data': <Object>[],
};

const Map<String, Object?> _list = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'name': 'DA-VIS-2026-0000353',
      'farmer_id': 'FR-906129387150',
      'kebele': 'ET01010805',
      'purpose':
          'Planning-round crop survey — record plot boundary and crop split',
      'physical_status': 'Planned',
      'scheduled_at': '2026-11-16 09:00:00',
      'duration_min': 45,
      'da_id': 'DA-5167618350',
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0000385',
      'farmer_id': 'FR-763438326514',
      'kebele': 'ET01010805',
      'purpose':
          'Planning-round crop survey — record plot boundary and crop split',
      'physical_status': 'In progress',
      'scheduled_at': '2026-11-17 09:00:00',
      'duration_min': 45,
    },
    <String, Object?>{
      'name': 'DA-VIS-2026-0000356',
      'farmer_id': 'FR-512145929324',
      'kebele': 'ET01010805',
      'purpose':
          'Planning-round crop survey — record plot boundary and crop split',
      'physical_status': 'Missed',
      'scheduled_at': '2026-11-16 09:00:00',
      'duration_min': 45,
    },
  ],
};

const Map<String, Object?> _detail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'name': 'DA-VIS-2026-0000353',
    'farmer_id': 'FR-906129387150',
    'kebele': '41006888010',
    'woreda': 'ET041006',
    'da_id': 'DA-5167618350',
    'purpose':
        'Planning-round crop survey — record plot boundary and crop split',
    'physical_status': 'Planned',
    'ui_status': 'Planned',
    'planner_status': 'overdue',
    'scheduled_at': '2026-11-16T09:00:00',
    'duration_min': 45,
    'farmer_name': 'Selamawit Dawit Tadesse',
    'visit_type': 'Crop Survey',
    'priority': 'Medium',
    'plot_ref': null,
    'location_lat': 0.0,
    'location_lng': 0.0,
    'timeline': <Object>[
      <String, Object?>{
        'by': 'agent@iam.internal',
        'done': true,
        'label': 'Planned',
        'when': '2026-11-16T10:28:31.054322',
      },
    ],
  },
};
