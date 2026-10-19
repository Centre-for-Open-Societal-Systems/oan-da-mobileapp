import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/core/widgets/accessible_tap_target.dart';
import 'package:open_agri_net/features/consents/presentation/consent_provider_page.dart';
import 'package:open_agri_net/features/consents/presentation/consents_home_page.dart';
import 'package:open_agri_net/features/consents/presentation/grant_access_page.dart';
import 'package:open_agri_net/features/consents/presentation/revoke_access_page.dart';
import 'package:open_agri_net/features/consents/presentation/setup_consents_page.dart';
import 'package:open_agri_net/features/consents/presentation/sharing_history_page.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _UnusedRemote implements RemoteSyncClient {
  @override
  bool get isConfigured => false;

  @override
  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch) async {
    return null;
  }
}

class _IdleScheduler implements SyncScheduler {
  @override
  Future<void> enqueue() async {}
}

Future<void> _pop(WidgetTester tester, Finder page) async {
  await tester.tap(
    find.descendant(of: page, matching: find.byType(AccessibleTapTarget)).first,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  expect(page, findsNothing);
}

void main() {
  testWidgets('data consents grants, revokes, and reviews sharing', (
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
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('Data Consents'), 200);
    await tester.tap(find.text('Data Consents'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your data. Your choice.'), findsOneWidget);
    expect(find.text('Coop Bank of Oromia'), findsOneWidget);
    expect(find.text('2/3 · Active'), findsOneWidget);
    expect(find.text('0/2 · Inactive'), findsOneWidget);

    await tester.tap(find.text('Coop Bank of Oromia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cooperative Bank of Oromia'), findsOneWidget);
    expect(find.text('Income history'), findsOneWidget);
    expect(find.text('2 of 3 granted'), findsOneWidget);
    expect(
      find.text('Grant Income history to unlock full loan eligibility.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Grant income history'));
    await tester.pump();
    expect(find.text('3 of 3 granted'), findsOneWidget);
    expect(
      find.text('Grant Income history to unlock full loan eligibility.'),
      findsNothing,
    );

    await _pop(tester, find.byType(ConsentProviderPage));
    expect(find.text('3/3 · Active'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sharing History'), findsOneWidget);
    expect(find.text('Granted · Farm profile'), findsOneWidget);
    expect(find.text('Revoked · Transaction history'), findsOneWidget);
    await _pop(tester, find.byType(SharingHistoryPage));

    await tester.tap(find.text('Set up consents'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Choose what to share'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('SMS alerts'));
    await tester.pump();
    expect(find.text('Off'), findsNothing);
    expect(find.text('On'), findsNWidgets(3));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(SetupConsentsPage), findsNothing);

    await tester.tap(find.text('Awash Bank'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Grant Access'), findsOneWidget);
    expect(find.text('Fayda ID verification'), findsOneWidget);
    expect(find.text('CONFIRM WITH OTP'), findsOneWidget);
    expect(find.text('Resend code in 00:24'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '482915');
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text('Grant access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(GrantAccessPage), findsNothing);
    expect(find.text('2/2 · Active'), findsNWidgets(2));

    await tester.tap(find.text('Coop Bank of Oromia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Revoke all access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Revoke CBO access?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(RevokeAccessPage), findsNothing);
    expect(find.text('3 of 3 granted'), findsOneWidget);

    await tester.tap(find.text('Revoke all access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Revoke access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('0 of 3 granted'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);

    await _pop(tester, find.byType(ConsentProviderPage));
    expect(find.byType(ConsentsHomePage), findsOneWidget);
    expect(find.text('0/3 · Inactive'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
