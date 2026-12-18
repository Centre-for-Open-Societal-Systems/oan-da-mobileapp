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
import 'package:open_agri_net/features/broadcast/presentation/broadcast_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_assignments_page.dart';
import 'package:open_agri_net/features/notifications/presentation/notifications_page.dart';
import 'package:open_agri_net/features/profile/presentation/da_demographics_page.dart';
import 'package:open_agri_net/features/surveys/presentation/survey_page.dart';

void main() {
  testWidgets('home notifications lists every registry notice', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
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
          home: NotificationsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.Request request = script.requests.single;
    expect(request.method, 'GET');
    expect(request.url.path, '/v1/da-services/notifications');
    expect(request.url.queryParameters['limit'], '500');
    expect(request.url.queryParameters['start'], '0');
    expect(find.text('Test broadcast feature'), findsOneWidget);
    expect(find.text('Your contact update was approved'), findsOneWidget);
    expect(find.text('View all Notifications'), findsOneWidget);
    expect(find.text('Search notifications here ...'), findsNothing);
    expect(find.text('Broadcast'), findsNothing);
    expect(find.text('Approval'), findsNothing);
    expect(find.byKey(const Key('notice-unread')), findsNWidgets(2));

    await tester.tap(find.text('View all Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Search notifications here ...'), findsOneWidget);
    expect(find.text('All types'), findsOneWidget);
    expect(find.text('Any time'), findsOneWidget);
    expect(find.text('Broadcast'), findsOneWidget);
    expect(find.text('Approval'), findsOneWidget);
    expect(find.textContaining('2 unread'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NotificationBrowsePage),
        matching: find.byKey(const Key('notice-unread')),
      ),
      findsNWidgets(2),
    );

    await tester.tap(find.text('Mark all read').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(NotificationBrowsePage),
        matching: find.byKey(const Key('notice-unread')),
      ),
      findsNothing,
    );
    expect(find.text('Test broadcast feature'), findsWidgets);
    expect(find.textContaining('0 unread'), findsOneWidget);

    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();
    expect(find.byType(NotificationBrowsePage), findsNothing);
    expect(find.byKey(const Key('notice-unread')), findsNothing);
    final http.Request marked = script.requests.last;
    expect(marked.method, 'POST');
    expect(marked.url.host, 'da-app.qa.oanstaging.com');
    expect(marked.url.path, '/v1/da-services/notifications/read-all');
    expect(marked.body, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('mark all read on the preview clears unread notices', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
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
          home: NotificationsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notice-unread')), findsNWidgets(2));

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notice-unread')), findsNothing);
    expect(find.text('Test broadcast feature'), findsOneWidget);
    final http.Request marked = script.requests.last;
    expect(marked.method, 'POST');
    expect(marked.url.host, 'da-app.qa.oanstaging.com');
    expect(marked.url.path, '/v1/da-services/notifications/read-all');
    expect(marked.body, isEmpty);

    await tester.tap(find.text('Your contact update was approved'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(DaChangeRequestsPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  test('a notification opens its service instead of a dialog', () {
    expect(
      pageForRegistryNotice(
        kind: 'Approval',
        title: 'A change to your family members was requested',
        message: '',
      ),
      isA<DaChangeRequestsPage>(),
    );
    expect(
      pageForRegistryNotice(
        kind: 'Task',
        title: 'New survey: Survey testing -17dec',
        message: 'Satisfaction survey',
      ),
      isA<SurveyPage>(),
    );
    expect(
      pageForRegistryNotice(
        kind: 'Assignment',
        title: 'Assigned to Adi Hageray',
        message: '',
      ),
      isA<FarmerAssignmentsPage>(),
    );
    expect(
      pageForRegistryNotice(
        kind: 'Broadcast',
        title: 'Test broadcast feature',
        message: '',
      ),
      isA<BroadcastPage>(),
    );
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_notices))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _notices = <String, Object?>{
  'status': 'success',
  'data': <Object>[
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
  ],
};
