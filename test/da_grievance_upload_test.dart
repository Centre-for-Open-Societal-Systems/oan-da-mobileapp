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
import 'package:open_agri_net/features/grievances/presentation/da_grievance_upload_result_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_upload_success_page.dart';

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

    final Finder list = find.descendant(
      of: find.byKey(const Key('grievance-queue-list')),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('0-004-0002-0').first,
      200,
      scrollable: list,
    );
    await tester.tap(find.text('0-004-0002-0').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Upload'), 200, scrollable: list);
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();

    expect(find.byType(DaGrievanceUploadPage), findsOneWidget);
    expect(find.text('Upload evidence'), findsWidgets);
    expect(find.text('EVIDENCE DOCUMENTS *'), findsOneWidget);
    expect(find.text('Upload a file PDF/ JPG/ PNG'), findsOneWidget);
    expect(find.text('Diploma in Plant Science'), findsOneWidget);
    expect(find.text('Climate-Smart Agriculture'), findsOneWidget);
    expect(find.text('Integrated Pest Management'), findsOneWidget);
    expect(find.text('Remove'), findsNWidgets(3));

    await tester.tap(find.widgetWithText(FilledButton, 'Upload'));
    await tester.pumpAndSettle();
    expect(find.byType(DaGrievanceUploadResultPage), findsOneWidget);
    expect(find.text('2 documents successfully submitted'), findsOneWidget);
    expect(
      find.text(
        '1 document failed to submit. You can retry the failed document.',
      ),
      findsOneWidget,
    );
    expect(find.text('Submission results (3 documents)'), findsOneWidget);
    expect(find.text('Submitted'), findsNWidgets(2));
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('Retry failed(1)'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry failed(1)'));
    await tester.pumpAndSettle();
    expect(find.byType(DaGrievanceUploadSuccessPage), findsOneWidget);
    expect(find.text('Documents uploaded'), findsOneWidget);
    expect(
      find.textContaining('Supporting documents for grievance 0-004-0002-0'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.byType(DaGrievanceQueuePage), findsOneWidget);
    expect(find.byType(DaGrievanceUploadPage), findsNothing);
  });

  testWidgets('upload stays disabled until a new file is added', (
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
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Upload'))
          .onPressed,
      isNull,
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
