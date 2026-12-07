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
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';

void main() {
  testWidgets('selecting location loads the visit', (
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
          home: PlanVisitPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _scroll(
      tester,
      const Key('plan-visit-list'),
      find.text('Addis Ababa'),
    );
    await tester.tap(find.text('Addis Ababa'));
    await tester.pumpAndSettle();

    expect(script.paths, <String>[
      '/v1/da-services/visits/DA-VIS-2026-0000145',
    ]);
    expect(find.text('ET01010805 · ET030403 · ET03'), findsWidgets);
    final Finder scrollable = find
        .descendant(
          of: find.byKey(const Key('plan-visit-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    expect(find.text('FR-297590870792'), findsOneWidget);
    expect(find.text('Crop survey'), findsWidgets);
    await _scroll(tester, const Key('plan-visit-list'), find.text('Medium'));
    expect(find.text('Medium'), findsOneWidget);
    await _scroll(tester, const Key('plan-visit-list'), find.text('05/11/2026'));
    expect(find.text('05/11/2026'), findsOneWidget);
    expect(find.text('Addis Ababa'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

Future<void> _scroll(WidgetTester tester, Key list, Finder target) async {
  final Finder scrollable = find
      .descendant(of: find.byKey(list), matching: find.byType(Scrollable))
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollable);
  for (int attempt = 0; attempt < 12; attempt++) {
    if (target.evaluate().isNotEmpty) {
      await tester.ensureVisible(target);
      await tester.pump();
      return;
    }
    state.position.jumpTo(state.position.pixels + 280);
    await tester.pump();
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _VisitScript extends http.BaseClient {
  final List<String> paths = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_visit))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _visit = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'name': 'DA-VIS-2026-0000145',
    'farmer_id': 'FR-297590870792',
    'kebele': 'ET01010805',
    'woreda': 'ET030403',
    'region': 'ET03',
    'purpose':
        'Planning-round crop survey — record plot boundary and crop split',
    'priority': 'Medium',
    'visit_type': 'Crop Survey',
    'duration_min': 45,
    'scheduled_at': '2026-11-05T09:00:00',
    'location_lat': 0.0,
    'location_lng': 0.0,
    'physical_status': 'In progress',
    'planner_status': 'overdue',
  },
};
