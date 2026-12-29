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
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_queue_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_upload_page.dart';

void main() {
  testWidgets('upload evidence follows the grievance result flow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          daHomeProvider.overrideWith(_QuietHome.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DaGrievanceQueuePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DaGrievanceQueuePage), findsOneWidget);
    expect(find.text('Could not load grievances'), findsOneWidget);
    expect(find.text('0-004-0002-0'), findsNothing);
    expect(find.byType(DaGrievanceUploadPage), findsNothing);
  });

  testWidgets('saved files are listed and submit asks for a new one', (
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
        fullName: 'Suresh Saheb',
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
              client: _SavedFiles(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DaGrievanceUploadPage(ticketId: '0-C01-0004-0'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('group.png'), findsOneWidget);
    await tester.tap(find.byKey(const Key('grievance-evidence-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(DaGrievanceUploadPage), findsOneWidget);
    expect(
      find.text('Select at least one document to submit.'),
      findsOneWidget,
    );
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _SavedFiles extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': 'success',
            'data': <Object>[
              <String, Object?>{
                'file_name': 'group.png',
                'name': 'GR-ATT-002870',
                'size_bytes': 12729,
                'scan_status': 'Clean',
              },
            ],
          }),
        ),
      ),
      200,
      headers: <String, String>{'content-type': 'application/json'},
    );
  }
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _QuietHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async => const DaHomeSnapshot();
}
