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
import 'package:open_agri_net/features/credit/presentation/credit_home_page.dart';
import 'package:open_agri_net/features/credit/presentation/loan_detail_page.dart';
import 'package:open_agri_net/features/credit/presentation/loan_offers_page.dart';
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
  testWidgets('credit opens offers and a three-step application', (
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

    await tester.tap(find.text('Credit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Need Loans?'), findsOneWidget);
    expect(find.text('Check eligibility'), findsNothing);
    expect(find.text('Your credit score: 682'), findsNothing);

    await tester.tap(find.text('Browse loan offers'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('CBE Smallholder Seed Loan'), findsOneWidget);
    expect(find.text('Consent needed'), findsOneWidget);

    await tester.tap(find.text('Seed'));
    await tester.pump();
    expect(find.text('CBE Agri Input Finance'), findsNothing);
    expect(find.text('CBE Smallholder Seed Loan'), findsOneWidget);

    await tester.tap(find.text('CBE Smallholder Seed Loan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('8.5% p.a.'), findsOneWidget);
    expect(find.text("You're eligible — credit score 682."), findsOneWidget);
    expect(find.text('Apply now'), findsOneWidget);

    await _pop(tester, find.byType(LoanDetailPage));
    await _pop(tester, find.byType(LoanOffersPage));

    expect(find.byType(CreditHomePage), findsOneWidget);
    await tester.tap(find.text('Start application'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Abebe Bekele Tadesse'), findsOneWidget);
    expect(find.text('Application · Step 1 of 3'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Application · Step 2 of 3'), findsOneWidget);
    expect(find.text('20,000'), findsOneWidget);
    expect(find.text('Fertilizer'), findsOneWidget);

    await tester.tap(find.text('Fertilizer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Loan Purpose'), findsOneWidget);
    await tester.tap(find.text('Seeds'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Loan Purpose'), findsNothing);
    await tester.tap(find.text('Review application'));
    await tester.pump();
    expect(find.text('Application · Step 3 of 3'), findsOneWidget);
    expect(find.text('CBE Seed Loan'), findsOneWidget);
    expect(find.text('Seeds'), findsWidgets);
    expect(find.text('Abebe B. Tadesse'), findsOneWidget);

    await tester.tap(find.text('Submit application'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Submit application?'), findsOneWidget);
    expect(find.text('CBE Seed Loan · 20,000 ETB'), findsOneWidget);
    await tester.tap(find.text('Review again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Submit application?'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
