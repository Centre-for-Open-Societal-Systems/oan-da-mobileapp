import 'dart:async';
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
import 'package:open_agri_net/features/grievances/presentation/da_grievance_queue_page.dart';

const String _kebele = 'kebele-ET010308101005';
const String _uuid = 'c0b776f0-67f9-4ea1-a627-9c4642d047b9';

void main() {
  testWidgets('scrolling adds each page once until every row is listed', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    expect(registry.lists.single, <String, String>{
      'page': '1',
      'page_size': '10',
      'sort_by': 'creation',
      'sort_order': 'desc',
    });

    expect(await _scrollAll(tester), <String>[
      for (int i = 24; i > 0; i--) 'T-$i',
    ]);
    expect(registry.pages, <String>['1', '2', '3']);
    await tester.drag(_list, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(registry.pages, hasLength(3));
    for (final String gone in <String>['Previous', 'Next', 'per page', '25']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    expect(find.textContaining('Showing'), findsNothing);
    expect(
      tester.getBottomLeft(_list).dy -
          tester.getBottomLeft(find.text('10 Nov 2026').last).dy,
      lessThan(45),
    );
  });

  testWidgets('a tall screen fills itself', (WidgetTester tester) async {
    final _Registry registry = _Registry();
    await _open(tester, registry, size: const Size(390, 4000));
    expect(registry.pages, <String>['1', '2', '3']);
    expect(find.text('T-1'), findsOneWidget);
  });

  testWidgets('one request at a time, with a loader', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    final Completer<void> slow = registry.hold = Completer<void>();
    await tester.drag(_list, const Offset(0, -2000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('grievance-more-loading')), findsOneWidget);
    for (int i = 0; i < 3; i++) {
      await tester.drag(_list, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(registry.pages, <String>['1', '2']);
    registry.hold = null;
    slow.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('grievance-more-loading')), findsNothing);
    expect(await _scrollAll(tester), hasLength(24));
    expect(registry.pages, <String>['1', '2', '3']);
  });

  testWidgets('a failed page keeps the rows and is retried on request', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()..failPage = '2';
    await _open(tester, registry);
    expect(await _scrollAll(tester), hasLength(10));
    await tester.drag(_list, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(registry.pages, <String>['1', '2']);
    expect(
      find.text('Grievance Service is currently unavailable.'),
      findsOneWidget,
    );
    expect(find.text('Could not load grievances'), findsNothing);

    registry.failPage = null;
    await _tap(tester, find.text('Retry'));
    expect(find.byKey(const Key('grievance-more-failed')), findsNothing);
    expect(await _scrollAll(tester), hasLength(24));
    expect(registry.pages, <String>['1', '2', '2', '3']);
  });

  testWidgets('a page lost to the connection loads when it returns', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    final _Online connection = _Online();
    addTearDown(connection.changes.close);
    await _open(tester, registry, connection: connection);
    connection.online = false;
    expect(await _scrollAll(tester), hasLength(10));
    expect(
      find.text(
        'Could not reach the server. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(registry.pages, <String>['1']);
    connection.online = true;
    connection.changes.add(true);
    await tester.pumpAndSettle();
    expect(await _scrollAll(tester), hasLength(24));
  });

  testWidgets('a late page of the old query is dropped', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    final Completer<void> slow = registry.hold = Completer<void>();
    await tester.drag(_list, const Offset(0, -2000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(registry.pages, <String>['1', '2']);

    registry.hold = null;
    await tester.tap(find.byKey(const Key('grievance-card-Closed')));
    await tester.pumpAndSettle();
    slow.complete();
    await tester.pumpAndSettle();
    expect(await _scrollAll(tester), <String>[
      for (int i = 12; i > 0; i--) 'C-$i',
    ]);
    expect(registry.pages, <String>['1', '2', '1', '2']);
    expect(registry.lists.last['status'], 'Closed');
  });

  testWidgets('a grievance filed meanwhile does not repeat a row', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    registry.total = 25;
    expect(await _scrollAll(tester), <String>[
      for (int i = 24; i > 0; i--) 'T-$i',
    ]);
  });

  testWidgets('pulling down reloads page one of the same query', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    await _tap(tester, find.byKey(const Key('grievance-card-Closed')));
    await tester.enterText(find.byType(TextField), 'seed');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await _scrollAll(tester);
    expect(registry.lists.last['page'], '2');
    await _top(tester);

    final Completer<void> slow = registry.hold = Completer<void>();
    final int before = registry.lists.length;
    await tester.fling(_list, const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    expect(find.text('C-12'), findsOneWidget);
    registry.hold = null;
    slow.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    expect(registry.lists, hasLength(before + 1));
    expect(registry.lists.last['page'], '1');
    expect(registry.lists.last['status'], 'Closed');
    expect(registry.lists.last['search'], 'seed');
    expect(await _scrollAll(tester), hasLength(12));
  });

  testWidgets('a short, empty, or failed list can be pulled too', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()..total = 1;
    await _open(tester, registry);
    expect(find.text('T-1'), findsOneWidget);

    registry.total = 0;
    await _pull(tester);
    expect(registry.pages, <String>['1', '1']);
    expect(find.text('No grievances yet'), findsOneWidget);

    registry.down = true;
    await _pull(tester);
    expect(find.text('Could not load grievances'), findsOneWidget);

    registry
      ..down = false
      ..total = 2;
    await _pull(tester);
    expect(find.text('T-2'), findsOneWidget);
    expect(registry.pages, <String>['1', '1', '1', '1']);
  });

  testWidgets('the newest come first and nothing offers a sort', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    expect(find.text('Sort by'), findsNothing);
    expect(find.byIcon(Icons.unfold_more), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);
    final Finder list = find.byKey(const Key('grievance-queue-list'));
    expect(
      tester.getTopLeft(find.text('Ticket ID').first).dy -
          tester.getTopLeft(list).dy,
      lessThan(20),
    );

    await _scrollAll(tester);
    await _tap(tester, find.byKey(const Key('grievance-card-Closed')));
    await tester.enterText(find.byType(TextField), 'seed');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Refresh'));
    expect(registry.lists, hasLength(6));
    for (final Map<String, String> query in registry.lists) {
      expect(query['sort_by'], 'creation');
      expect(query['sort_order'], 'desc');
    }
    expect(registry.lists.last['status'], 'Closed');
    expect(registry.lists.last['search'], 'seed');
  });

  testWidgets('cards and search work together from page 1', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    await _scrollAll(tester);
    expect(registry.lists.last['page'], '3');

    await _tap(tester, find.byKey(const Key('grievance-card-Closed')));
    expect(registry.lists.last['status'], 'Closed');
    expect(registry.lists.last['page'], '1');
    expect(find.text('24'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const Key('grievance-card-Closed')))
          .getSemanticsData()
          .flagsCollection
          .isSelected
          .toString(),
      contains('isTrue'),
    );

    final int before = registry.lists.length;
    await tester.enterText(find.byType(TextField), 'fr-12');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'fr-123');
    await tester.pump(const Duration(milliseconds: 399));
    expect(registry.lists.length, before);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(registry.lists.length, before + 1);
    expect(registry.lists.last['farmer_id'], 'fr-123');
    expect(registry.lists.last.containsKey('search'), isFalse);
    expect(registry.lists.last['status'], 'Closed');

    await tester.enterText(find.byType(TextField), 'nothing');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(registry.lists.last['search'], 'nothing');
    expect(registry.lists.last.containsKey('farmer_id'), isFalse);
    expect(
      find.text('No grievances match the selected filters'),
      findsOneWidget,
    );

    await _tap(tester, find.byKey(const Key('grievance-card-All')));
    expect(registry.lists.last.containsKey('status'), isFalse);
  });

  testWidgets('rows show the farmer apart from the submitter', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);

    expect(find.text('Farmer: Abebe Test'), findsWidgets);
    expect(find.text('FR-1'), findsWidgets);
    expect(find.text('Farmer: FR-2'), findsWidgets);
    expect(find.text('Farmer: —'), findsWidgets);
    expect(find.text('Submitted by: Agent Test'), findsWidgets);
    expect(registry.farmerSearches..sort(), <String>['FR-1', 'FR-2']);
    expect(registry.farmerFilters, <String>{'{"record_status":{"eq":"ALL"}}'});

    await _scrollAll(tester);
    await _top(tester);
    await _pull(tester);
    expect(registry.farmerSearches, hasLength(2));
    expect(find.text('Farmer: Abebe Test'), findsWidgets);
  });

  testWidgets('the list loads on while farmer names are pending', (
    WidgetTester tester,
  ) async {
    final Completer<void> slow = Completer<void>();
    final _Registry registry = _Registry()
      ..total = 12
      ..holdFarmers = slow;
    await _open(tester, registry, size: const Size(390, 4000));
    expect(find.text('Farmer: Loading...'), findsWidgets);
    expect(registry.pages, <String>['1', '2']);
    expect(find.text('T-1'), findsOneWidget);
    slow.complete();
    await tester.pumpAndSettle();
    expect(find.text('Farmer: Abebe Test'), findsWidgets);
  });

  testWidgets('a failed farmer lookup shows the id and is asked again', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()
      ..total = 2
      ..farmersDown = true;
    await _open(tester, registry);
    expect(find.text('Farmer: FR-1'), findsOneWidget);
    expect(find.text('Farmer: Agent Test'), findsNothing);

    registry.farmersDown = false;
    await _pull(tester);
    expect(find.text('Farmer: Abebe Test'), findsOneWidget);
    expect(registry.farmerSearches, hasLength(4));
  });

  testWidgets('an anonymous grievance keeps its farmer unnamed', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()
      ..total = 2
      ..anonymous.add(1);
    await _open(tester, registry);
    expect(find.text('Farmer: Abebe Test'), findsNothing);
    expect(find.text('Farmer: FR-1'), findsOneWidget);
    expect(registry.farmerSearches, <String>['FR-2']);
  });

  testWidgets('a farmer known by UUID is named from the detail record', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()
      ..total = 1
      ..farmerOf = (_) => _uuid;
    await _open(tester, registry);
    expect(find.text('Farmer: Chaltu Test'), findsOneWidget);
    expect(find.text(_uuid), findsOneWidget);
  });

  testWidgets('location filter names areas and sends the raw value', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('grievance-filter-location')));
    expect(find.text('One location at a time.'), findsOneWidget);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Damota Test'),
      ),
    );
    await _tap(tester, find.text('Apply Filters'));
    expect(registry.lists.last['location'], _kebele);
  });

  testWidgets('an agent of one kebele has no location filter', (
    WidgetTester tester,
  ) async {
    await _open(tester, _Registry(agentKebele: 'ET010308101005'));
    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('grievance-filter-status')), findsOneWidget);
    expect(find.byKey(const Key('grievance-filter-location')), findsNothing);
  });

  testWidgets('a failed load is told apart from an empty list', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()..down = true;
    await _open(tester, registry);
    expect(find.text('Could not load grievances'), findsOneWidget);
    expect(find.text('No grievances yet'), findsNothing);
    expect(find.textContaining('API: Synced'), findsNothing);

    registry.down = false;
    await _tap(tester, find.text('Retry').last);
    expect(find.text('T-24'), findsOneWidget);
    expect(find.textContaining('API: Synced'), findsOneWidget);
    expect(find.text('Could not load grievances'), findsNothing);
  });

  testWidgets('a late answer does not replace a newer list', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry);
    final Completer<void> slow = Completer<void>();
    registry.hold = slow;
    await tester.tap(find.byKey(const Key('grievance-card-Closed')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    registry.hold = null;
    await tester.enterText(find.byType(TextField), 'nothing');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(
      find.text('No grievances match the selected filters'),
      findsOneWidget,
    );
    slow.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('No grievances match the selected filters'),
      findsOneWidget,
    );
  });

  testWidgets('an executive only reads', (WidgetTester tester) async {
    await _open(tester, _Registry(), role: 'Executive');
    expect(find.text('+ Raise grievance'), findsNothing);
    await _tap(tester, find.text('T-24'));
    expect(find.text('View'), findsOneWidget);
    expect(find.text('Upload'), findsNothing);
  });

  testWidgets('fits a small phone with large Amharic text', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _Registry(),
      size: const Size(320, 640),
      scale: 1.3,
      locale: const Locale('am'),
    );
    expect(tester.takeException(), isNull);
    expect(await _scrollAll(tester), hasLength(24));
    expect(tester.takeException(), isNull);
  });
}

final Finder _list = find.byKey(const Key('grievance-queue-list'));

/// Ticket numbers from top to bottom, loading pages as the end is reached.
Future<List<String>> _scrollAll(WidgetTester tester) async {
  await _top(tester);
  final Set<String> seen = <String>{};
  int quiet = 0;
  while (quiet < 3) {
    final List<String> shown = <String>[
      for (final Element element in find.byType(Text).evaluate())
        if ((element.widget as Text).data case final String text
            when RegExp(r'^[TC]-\d+$').hasMatch(text))
          text,
    ];
    expect(shown.toSet(), hasLength(shown.length));
    quiet = seen.containsAll(shown) ? quiet + 1 : 0;
    seen.addAll(shown);
    await tester.drag(_list, const Offset(0, -150));
    await tester.pumpAndSettle();
  }
  return seen.toList();
}

/// Without a drag, which would also refresh.
Future<void> _top(WidgetTester tester) async {
  tester
      .state<ScrollableState>(
        find.descendant(of: _list, matching: find.byType(Scrollable)).first,
      )
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();
}

Future<void> _pull(WidgetTester tester) async {
  await tester.fling(_list, const Offset(0, 300), 1000);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('grievance-queue-list')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await _reveal(tester, finder);
  } else {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  _Registry registry, {
  String role = 'Development Agent',
  Size size = const Size(390, 900),
  double scale = 1,
  Locale locale = const Locale('en'),
  _Online? connection,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(
    LocalAccount(
      email: 'da@example.com',
      fullName: 'Agent Test',
      phone: '',
      passwordHash: 'hash',
      token: 'token',
      pending: false,
      role: role,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(connection ?? _Online()),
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
        home: const DaGrievanceQueuePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() async => tester.pumpWidget(const SizedBox.shrink()));
}

class _Online implements ConnectivityPort {
  final StreamController<bool> changes = StreamController<bool>.broadcast();
  bool online = true;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => changes.stream;
}

class _Registry extends http.BaseClient {
  _Registry({this.agentKebele});

  final String? agentKebele;

  /// Queries of the visible list, without the one that collects locations.
  final List<Map<String, String>> lists = <Map<String, String>>[];
  final List<String> farmerSearches = <String>[];
  final Set<String> farmerFilters = <String>{};
  final Set<int> anonymous = <int>{};
  String? Function(int i)? farmerOf;
  bool farmersDown = false;
  Completer<void>? holdFarmers;
  Iterable<String> get pages =>
      lists.map((Map<String, String> query) => query['page']!);
  bool down = false;

  /// Page that answers 503 while the others load.
  String? failPage;
  int total = 24;
  Completer<void>? hold;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    final Map<String, String> query = request.url.queryParameters;
    int code = 200;
    Object? body;
    if (path.endsWith('/grievances/summary')) {
      body = <String, Object?>{
        'cards': <Object>[
          for (final (int order, (String, int) card) in const <(String, int)>[
            ('All', 24),
            ('Closed', 6),
            ('Assigned', 18),
          ].indexed)
            <String, Object?>{
              'status': card.$1,
              'label': card.$1,
              'count': card.$2,
              'order': order,
            },
        ],
      };
    } else if (path.endsWith('/grievances/options')) {
      body = <String, Object?>{
        'service_categories': <Object>[
          <String, Object?>{'category_name': 'Credit', 'code': '004'},
        ],
      };
    } else if (path.endsWith('/grievances')) {
      int count = total;
      bool failed = down;
      if (query['page_size'] == '100') {
        body = _rows('T', total, 1, 100);
      } else {
        lists.add(query);
        await hold?.future;
        final bool closed = query['status'] == 'Closed';
        count = query['search'] == 'nothing'
            ? 0
            : closed
            ? 12
            : total;
        body = _rows(
          closed ? 'C' : 'T',
          count,
          int.parse(query['page']!),
          int.parse(query['page_size']!),
        );
        failed = down || query['page'] == failPage;
        if (failed) {
          code = 503;
        }
      }
      return _answer(code, <String, Object?>{
        'status': 'success',
        'data': failed ? null : body,
        if (failed) 'message': 'Grievance Service is currently unavailable.',
        'meta': <String, Object?>{'total': count},
      });
    } else if (path.contains('master')) {
      body = <Object>[
        if (query.values.contains('kebele'))
          <String, Object?>{
            'id': 'ET010308101005',
            'code': 'ET010308101005',
            'name': 'Damota Test',
          },
      ];
    } else if (path.endsWith('/farmers/$_uuid/details')) {
      body = <String, Object?>{
        'internal_record_id': _uuid,
        'functional_record_id': 'FR-9',
        'first_name': 'Chaltu',
        'last_name': 'Test',
      };
    } else if (path.contains('farmers')) {
      final String wanted = query['search_text'] ?? '';
      final String filter = query['filter_by'] ?? '';
      if (wanted.startsWith('FR-') || wanted == _uuid) {
        farmerSearches.add(wanted);
        farmerFilters.add(filter);
        await holdFarmers?.future;
        if (farmersDown) {
          code = 503;
        }
      }
      body = <Object>[
        // Only a search over every record status finds this farmer.
        if (wanted == 'FR-1' && filter.contains('ALL'))
          <String, Object?>{
            'internal_record_id': 'f-1',
            'functional_record_id': 'FR-1',
            'record_name': 'Abebe Test',
            'record_status': 'INACTIVE',
          },
      ];
    } else if (path.contains('assignment') && agentKebele != null) {
      body = <String, Object?>{'kebele': agentKebele};
    } else {
      body = <String, Object?>{};
    }
    return _answer(code, <String, Object?>{'status': 'success', 'data': body});
  }

  List<Object> _rows(String mark, int count, int page, int size) => <Object>[
    for (
      int i = count - (page - 1) * size;
      i > 0 && i > count - page * size;
      i--
    )
      <String, Object?>{
        'ticket_id': '$mark-$i',
        'ticket_number': '$mark-$i',
        'status': 'Assigned',
        'category': 'Credit',
        'subject': 'Loan question $i',
        'complainant_name': 'Agent Test',
        'farmer_id': farmerOf != null
            ? farmerOf!(i)
            : i % 3 == 0
            ? null
            : 'FR-${i % 3}',
        'is_anonymous': anonymous.contains(i),
        'location': i.isEven ? _kebele : 'Test town',
        'created_at': '2026-11-10 12:27:08',
      },
  ];

  http.StreamedResponse _answer(int code, Object body) => http.StreamedResponse(
    Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
    code,
    headers: const <String, String>{'content-type': 'application/json'},
  );
}
