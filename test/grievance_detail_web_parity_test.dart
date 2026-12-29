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
import 'package:open_agri_net/features/grievances/presentation/da_grievance_detail_page.dart';

const DaGrievanceTicket _ticket = DaGrievanceTicket(
  ticketId: 'T-1',
  subject: 'Late delivery',
  category: 'Credit',
  complainant: 'Farmer Test',
  location: 'Test town',
  status: 'Assigned',
  createdAt: '2026-12-01T08:00:00Z',
);

void main() {
  testWidgets('the thread runs newest first with the filing and resolution', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Registry());

    final Map<String, double> tops = <String, double>{
      for (final String text in <String>[
        'Remark: “Seeds were delivered.”',
        'Asked the supplier',
        'Seeds did not arrive.',
        'No time known',
      ])
        text: tester.getTopLeft(find.text(text)).dy,
    };
    expect(tops.values.toList(), tops.values.toList()..sort());
    expect(find.text('Officer Test (Resolution)'), findsOneWidget);
    expect(find.text('Internal note'), findsOneWidget);
    expect(find.text('Farmer Test (Individual Farmer)'), findsWidgets);
    expect(find.text('Escalation'), findsOneWidget);
    expect(find.text('created event'), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('4'), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  test('the filing date is the submission entry, not the SLA start', () {
    Map<String, Object?> body({
      String? createdAt,
      List<Object> timeline = const <Object>[],
    }) => <String, Object?>{
      'data': <String, Object?>{
        'ticket_number': 'T-1',
        'created_at': createdAt,
        'sla': <String, Object?>{'sla_start_at': '2026-12-29T08:00:00Z'},
        'timeline': timeline,
      },
    };
    const Map<String, Object?> escalation = <String, Object?>{
      'entry_type': 'escalation',
      'body': 'Escalated',
      'created_on': '2026-12-29T08:00:00Z',
    };
    const Map<String, Object?> submission = <String, Object?>{
      'entry_type': 'submission',
      'body': 'Seeds did not arrive.',
      'created_on': '2026-12-25T08:00:00Z',
    };
    String? submitted(
      Map<String, Object?> json, {
      List<DaGrievanceEvent> events = const <DaGrievanceEvent>[],
    }) => grievanceDetailFromResponse(json, events: events)?.submittedLabel;

    expect(
      submitted(body(timeline: <Object>[escalation, submission])),
      '25 Dec 2026',
    );
    expect(
      submitted(body(), events: grievanceEvents(<Object>[submission])),
      '25 Dec 2026',
    );
    expect(
      submitted(
        body(createdAt: '2026-12-24T08:00:00Z', timeline: <Object>[submission]),
      ),
      '24 Dec 2026',
    );
    expect(submitted(body(timeline: <Object>[escalation])), '29 Dec 2026');
  });

  testWidgets('an escalated ticket keeps its filing at the bottom', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Registry()..slaStart = '2026-12-02T09:00:00Z');
    expect(find.text('1 Dec 2026'), findsOneWidget);
    expect(find.text('2 Dec 2026'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Seeds did not arrive.')).dy,
      greaterThan(tester.getTopLeft(find.text('Asked the supplier')).dy),
    );
  });

  testWidgets('only clean files open, the others say why', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Registry());
    expect(find.text('Evidence documents (3/10)'), findsOneWidget);
    for (final String label in <String>['Ready', 'Blocked', 'Scanning']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);
    expect(
      find.text('Failed the virus scan and cannot be opened.'),
      findsOneWidget,
    );
    expect(
      find.text('Being scanned for viruses. Refresh in a moment.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Being scanned for viruses. Open the grievance again in a moment.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.play_arrow), findsNothing);
  });

  testWidgets('the evidence section stays when empty or failed', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()..files = const <Object>[];
    await _open(tester, registry);
    expect(find.text('Evidence documents (0/10)'), findsOneWidget);
    expect(
      find.text('No evidence documents on this grievance.'),
      findsOneWidget,
    );

    registry.filesStatus = 503;
    await _refresh(tester);
    expect(find.text('Evidence documents'), findsOneWidget);
    expect(find.text('Files are away.'), findsOneWidget);
    expect(find.textContaining('/10)'), findsNothing);

    registry.filesStatus = 200;
    await _refresh(tester);
    expect(find.text('Evidence documents (0/10)'), findsOneWidget);
    expect(registry.details, 1);
  });

  testWidgets('a refused ticket replaces the list values', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Registry()..detailStatus = 403);
    expect(
      find.text("You can't view this ticket: it is outside your area."),
      findsOneWidget,
    );
    expect(find.text('Late delivery'), findsNothing);
    expect(find.textContaining('Evidence documents'), findsNothing);
  });

  testWidgets('another failure keeps the list values and says so', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Registry()..detailStatus = 503);
    expect(find.text('Late delivery'), findsOneWidget);
    expect(find.text('Service is away.'), findsOneWidget);
  });

  testWidgets('fits a small phone with large Amharic text', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Registry(),
      size: const Size(320, 2600),
      scale: 1.3,
      locale: const Locale('am'),
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _refresh(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('grievance-evidence-refresh')));
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  _Registry registry, {
  Size size = const Size(390, 2000),
  double scale = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(
    const LocalAccount(
      email: 'da@example.com',
      fullName: 'Agent Test',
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
            client: registry,
            baseUrl: 'https://example.test',
            credentials: AccountStore(database),
          ),
        ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DaGrievanceDetailPage(ticket: _ticket),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Registry extends http.BaseClient {
  int details = 0;
  int detailStatus = 200;
  int filesStatus = 200;

  /// Set for a ticket whose only own date is the restarted SLA.
  String? slaStart;
  List<Object> files = <Object>[
    for (final (String name, String scan) in const <(String, String)>[
      ('receipt.pdf', 'Clean'),
      ('photo.png', 'Infected'),
      ('letter.pdf', 'Pending'),
      ('voice.mp3', 'Pending'),
    ])
      <String, Object?>{
        'attachment': name,
        'file_name': name,
        'scan_status': scan,
        'size_bytes': 20480,
      },
  ];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    int status = 200;
    String message = 'Success';
    Object? data;
    if (path.endsWith('/attachments')) {
      status = filesStatus;
      message = 'Files are away.';
      data = files;
    } else if (path.endsWith('/timeline')) {
      data = <Object>[
        _event('created', 'created event', '2026-12-01T08:00:01Z'),
        _event('submission', 'Seeds did not arrive.', '2026-12-01T08:00:00Z'),
        _event('escalation', 'No time known', ''),
        _event('In Progress', 'Asked the supplier', '2026-12-02T08:00:00Z'),
      ];
    } else {
      details++;
      status = detailStatus;
      message = 'Service is away.';
      data = <String, Object?>{
        'ticket_id': 'T-1',
        'subject': 'Late delivery',
        'description': 'Seeds did not arrive.',
        'status': 'Resolved',
        'complainant_name': 'Farmer Test',
        'complainant_role': 'Individual Farmer',
        'created_at': slaStart == null ? '2026-12-01T08:00:00Z' : null,
        'sla': <String, Object?>{'sla_start_at': slaStart},
        'assigned_to': 'Officer Test',
        'resolution': 'Seeds were delivered.',
        'resolved_at': '2026-12-03T08:00:00Z',
      };
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': status == 200 ? 'success' : 'error',
            'message': message,
            'data': status == 200 ? data : null,
          }),
        ),
      ),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }

  Map<String, Object?> _event(String action, String detail, String time) =>
      <String, Object?>{
        'action': action,
        'actor': 'Officer Test',
        'detail': detail,
        'timestamp': time,
      };
}
