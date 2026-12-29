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
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_queue_page.dart';

void main() {
  testWidgets('grievances load the registry summary and ticket page', (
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
    final _Script script = _Script();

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
          home: DaGrievanceQueuePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/grievances/summary'));
    expect(script.paths, contains('/v1/da-services/grievances'));
    final Map<String, String> listQuery = script.queries.firstWhere(
      (Map<String, String> query) => query.containsKey('page'),
    );
    expect(listQuery['page'], '1');
    expect(listQuery['page_size'], '10');
    expect(listQuery['sort_by'], 'creation');
    expect(listQuery['sort_order'], 'desc');
    expect(find.text('74'), findsOneWidget);
    expect(find.text('49'), findsOneWidget);
    expect(find.text('Z-006-0001-0'), findsOneWidget);
    expect(find.text('Submitted by: IVR Caller'), findsOneWidget);
    expect(find.text('10 Nov 2026'), findsOneWidget);
    expect(find.text('Assigned'), findsWidgets);
    expect(find.text('45'), findsNothing);

    expect(find.byKey(const Key('grievance-summary-cards')), findsOneWidget);
    expect(find.text('All'), findsWidgets);
    expect(find.text('Submitted'), findsWidgets);
    expect(find.text('Reopened'), findsWidgets);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Duplicates'), findsWidgets);
    expect(find.text('Rejected'), findsWidgets);
    expect(find.text('Resolved'), findsWidgets);
    expect(find.text('Closed'), findsWidgets);
    expect(
      tester.getSize(find.byKey(const Key('grievance-summary-cards'))).height,
      lessThan(180),
    );
    expect(
      tester.getTopLeft(find.byType(TextField)).dy,
      greaterThan(
        tester
            .getBottomLeft(find.byKey(const Key('grievance-summary-cards')))
            .dy,
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('grievance-queue-list'))).dy,
      greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
    );

    final Finder list = find.descendant(
      of: find.byKey(const Key('grievance-queue-list')),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    final double searchTop = tester.getTopLeft(find.byType(TextField)).dy;
    await tester.drag(list, const Offset(0, -240));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(TextField)).dy, searchTop);
    await tester.drag(list, const Offset(0, 240));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Z-006-0001-0'),
      200,
      scrollable: list,
    );
    await tester.tap(find.text('Z-006-0001-0'));
    await tester.pumpAndSettle();
    expect(
      find.text('Grievance registered through the IVR helpline.'),
      findsOneWidget,
    );
    expect(find.text('Other'), findsWidgets);
    expect(find.text('10 Nov 2026'), findsWidgets);
    expect(find.text('Addis Kidame town, Awi, Amhara'), findsNothing);

    await tester.ensureVisible(find.text('View'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(script.paths, contains('/v1/da-services/grievances/Z-006-0001-0'));
    expect(
      script.paths,
      contains('/v1/da-services/grievances/Z-006-0001-0/timeline'),
    );
    expect(find.text('credit score is high'), findsWidgets);
    expect(find.text('0-004-0005-0'), findsOneWidget);
    expect(find.text('kebele-ET010308101005'), findsOneWidget);
    expect(find.text('9 Nov 2026'), findsOneWidget);
    expect(find.text('10 Nov 2026'), findsWidgets);
    expect(
      find.text('sanat Farmer  Testest (Individual Farmer)'),
      findsWidgets,
    );
    expect(find.text('Reopened'), findsWidgets);
    expect(find.text('Submitted'), findsWidgets);
    expect(find.text('Escalation'), findsWidgets);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Resolve'), findsWidgets);
    expect(find.text('Reopen'), findsWidgets);
    expect(find.text('Not satisfied'), findsOneWidget);
    expect(find.text('Case escalated to Senior Nodal Officer'), findsOneWidget);
    expect(find.text('Loan amount is high'), findsNothing);
    expect(find.text('null'), findsNothing);

    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'credit limit');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(script.queries.last['search'], 'credit limit');
    expect(find.text('2-004-0004-0'), findsOneWidget);
    expect(find.text('Z-006-0001-0'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('grievance filters narrow the ticket list', (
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
    final _Script script = _Script();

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
          home: DaGrievanceQueuePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Z-006-0001-0'), findsOneWidget);
    expect(find.text('2-004-0004-0'), findsOneWidget);
    expect(find.text('Submitted by: IVR Caller'), findsOneWidget);
    expect(find.text('Submitted by: sanat Farmer  Testest'), findsOneWidget);
    expect(
      script.queries.where(
        (Map<String, String> query) => query.containsKey('page'),
      ),
      everyElement(
        predicate<Map<String, String>>(
          (Map<String, String> query) => !query.containsKey('status'),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Advanced Filters'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('All Categories'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('All Statuses'), findsOneWidget);
    expect(find.text('Kebele'), findsNothing);
    expect(find.text('Crop'), findsNothing);
    expect(find.text('Date Range'), findsOneWidget);
    expect(find.text('Clear dates'), findsOneWidget);
    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
    expect(find.text('Last 30 Days'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);
    expect(find.text('Apply Filters'), findsOneWidget);

    await tester.tap(find.text('All Statuses'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Assigned')),
    );
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Advanced Filters'), findsNothing);
    expect(
      script.queries.lastWhere(
        (Map<String, String> query) => query.containsKey('page'),
      )['status'],
      'Assigned',
    );
    expect(find.text('2-004-0004-0'), findsOneWidget);
    expect(find.text('Z-006-0001-0'), findsNothing);
    expect(find.byKey(const Key('grievance-summary-cards')), findsOneWidget);
    expect(find.byKey(const Key('grievance-queue-list')), findsOneWidget);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Categories'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Credit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(find.text('2-004-0004-0'), findsOneWidget);
    expect(find.text('Z-006-0001-0'), findsNothing);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Z-006-0001-0'), findsOneWidget);
    expect(find.text('2-004-0004-0'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('in progress filter shows the ticket the registry returns', (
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
    final _Script script = _Script();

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
          home: DaGrievanceQueuePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Z-006-0001-0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Statuses'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('In Progress'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    expect(
      script.queries.lastWhere(
        (Map<String, String> query) => query.containsKey('page'),
      )['status'],
      'In Progress',
    );
    expect(find.text('Z-006-0001-0'), findsOneWidget);
    expect(find.text('Escalated'), findsWidgets);
    expect(find.text('2-004-0004-0'), findsNothing);
    expect(find.text('No grievances yet'), findsNothing);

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

class _Script extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    queries.add(request.url.queryParameters);
    final String path = request.url.path;
    final Object body = path.endsWith('/summary')
        ? _summary
        : path.endsWith('/options')
        ? _options
        : path.endsWith('/timeline')
        ? _timeline
        : path.contains('/grievances/')
        ? _detail
        : _filteredList(request.url.queryParameters);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _summary = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'cards': <Object>[
      <String, Object?>{
        'count': 74,
        'label': 'All',
        'order': 1,
        'status': 'All',
      },
      <String, Object?>{
        'count': 0,
        'label': 'Submitted',
        'order': 2,
        'status': 'Submitted',
      },
      <String, Object?>{
        'count': 49,
        'label': 'Assigned',
        'order': 3,
        'status': 'Assigned',
      },
      <String, Object?>{
        'count': 2,
        'label': 'Reopened',
        'order': 4,
        'status': 'Reopened',
      },
      <String, Object?>{
        'count': 9,
        'label': 'In Progress',
        'order': 5,
        'status': 'In Progress',
      },
      <String, Object?>{
        'count': 0,
        'label': 'Duplicates',
        'order': 6,
        'status': 'Duplicate',
      },
      <String, Object?>{
        'count': 4,
        'label': 'Rejected',
        'order': 7,
        'status': 'Rejected',
      },
      <String, Object?>{
        'count': 4,
        'label': 'Resolved',
        'order': 8,
        'status': 'Resolved',
      },
      <String, Object?>{
        'count': 6,
        'label': 'Closed',
        'order': 9,
        'status': 'Closed',
      },
    ],
  },
};

const Map<String, Object?> _options = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'service_categories': <Object>[
      <String, Object?>{'category_name': 'Credit', 'code': '004'},
      <String, Object?>{'category_name': 'Other', 'code': '000'},
    ],
  },
};

/// The live registry groups some escalated tickets under a summary status.
/// `In Progress` returns the escalated ticket even though its row status stays
/// `Escalated`. Other status filters keep rows whose status matches.
Map<String, Object?> _filteredList(Map<String, String> query) {
  final String status = query['status'] ?? '';
  final String category = query['category'] ?? '';
  final String search = query['search'] ?? '';
  final List<Object?> rows = <Object?>[
    for (final Object? row in _list['data']! as List<Object?>)
      if (row is Map<String, Object?> &&
          (status.isEmpty ||
              row['status'] == status ||
              (status == 'In Progress' &&
                  row['ticket_id'] == 'Z-006-0001-0')) &&
          (category.isEmpty || row['category'] == category) &&
          '${row['subject']}'.contains(search))
        row,
  ];
  return <String, Object?>{'status': 'success', 'data': rows};
}

const Map<String, Object?> _list = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'category': 'Other',
      'complainant_name': 'IVR Caller',
      'created_at': '2026-11-10 12:27:08.473224',
      'location': null,
      'status': 'Escalated',
      'subject': 'Grievance registered through the IVR helpline.',
      'ticket_id': 'Z-006-0001-0',
      'ticket_number': 'Z-006-0001-0',
      'crop': 'Maize',
      'administrative_hierarchy': <String, Object?>{'kebele': 'Damota'},
    },
    <String, Object?>{
      'category': 'Credit',
      'complainant_name': 'sanat Farmer  Testest',
      'created_at': '2026-11-09 18:07:15.331452',
      'location': 'Addis Kidame town, Awi, Amhara',
      'status': 'Assigned',
      'subject': 'credit limit is less than 2 lakh',
      'ticket_id': '2-004-0004-0',
      'ticket_number': '2-004-0004-0',
      'crop': 'Wheat',
      'administrative_hierarchy': <String, Object?>{
        'kebele': 'Addis Kidame town',
      },
    },
  ],
};

const Map<String, Object?> _detail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'assigned_to': 'almaz.worku@mdtb.gov.et',
    'category': 'Credit',
    'complainant_id': '',
    'complainant_name': 'sanat Farmer  Testest',
    'complainant_role': 'Individual Farmer',
    'created_at': null,
    'description': 'credit score is high',
    'region': null,
    'resolution': null,
    'sla_due_date': '2026-11-10T10:35:23.158310Z',
    'status': 'Reopened',
    'subject': 'credit score is high',
    'ticket_id': '0-004-0005-0',
    'ticket_number': '0-004-0005-0',
    'updated_at': null,
    'woreda': 'kebele-ET010308101005',
    'timeline': <Object>[
      <String, Object?>{
        'action': 'submission',
        'actor': 'sanat Farmer  Testest',
        'detail': 'credit score is high',
        'timestamp': '2026-11-09T10:22:23.042819Z',
      },
      <String, Object?>{
        'action': 'In Progress',
        'actor': 'Credit nodal officer 2',
        'detail': 'inprogress',
        'timestamp': '2026-11-09T10:25:27.787763Z',
      },
      <String, Object?>{
        'action': 'Resolve',
        'actor': 'Credit nodal officer 2',
        'detail': 'Action taken:\nThe department reviewed your grievance 0-004-0005-0.',
        'timestamp': '2026-11-09T10:33:08.583727Z',
      },
      <String, Object?>{
        'action': 'Reopen',
        'actor': 'sanat Farmer  Testest',
        'detail': 'Not satisfied',
        'timestamp': '2026-11-09T10:35:23.324330Z',
      },
      <String, Object?>{
        'action': 'escalation',
        'actor': 'Administrator',
        'detail': 'Case escalated to Senior Nodal Officer',
        'timestamp': '2026-11-10T11:32:05.378795Z',
      },
    ],
  },
};

const Map<String, Object?> _timeline = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'action': 'submission',
      'actor': 'sanat Farmer  Testest',
      'detail': 'credit score is high',
      'timestamp': '2026-11-09T10:22:23.042819Z',
    },
    <String, Object?>{
      'action': 'In Progress',
      'actor': 'Credit nodal officer 2',
      'detail': 'inprogress',
      'timestamp': '2026-11-09T10:25:27.787763Z',
    },
    <String, Object?>{
      'action': 'Resolve',
      'actor': 'Credit nodal officer 2',
      'detail':
          'Action taken:\nThe department reviewed your grievance 0-004-0005-0.',
      'timestamp': '2026-11-09T10:33:08.583727Z',
    },
    <String, Object?>{
      'action': 'Reopen',
      'actor': 'sanat Farmer  Testest',
      'detail': 'Not satisfied',
      'timestamp': '2026-11-09T10:35:23.324330Z',
    },
    <String, Object?>{
      'action': 'escalation',
      'actor': 'Administrator',
      'detail': 'Case escalated to Senior Nodal Officer',
      'timestamp': '2026-11-10T11:32:05.378795Z',
    },
  ],
};
