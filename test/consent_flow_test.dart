import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/consents/presentation/consent_manager_page.dart';
import 'package:open_agri_net/features/consents/presentation/consents_home_page.dart';
import 'package:open_agri_net/features/consents/presentation/revoke_access_page.dart';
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

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(builder: (_) => const ConsentsHomePage()),
        );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your data. Your choice.'), findsOneWidget);
    expect(find.text('Waiting for your access'), findsOneWidget);
    expect(find.text('Coop Bank of Oromia'), findsOneWidget);
    expect(find.text('Review'), findsWidgets);
    final Finder homeList = find.descendant(
      of: find.descendant(
        of: find.byType(ConsentsHomePage),
        matching: find.byType(ListView),
      ),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Your consents'),
      250,
      scrollable: homeList,
    );
    expect(find.text('Your consents'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Revoked'),
      250,
      scrollable: homeList,
    );
    expect(find.text('Revoked'), findsOneWidget);
    expect(find.text('Withdraw consent'), findsWidgets);

    tester.state<ScrollableState>(homeList).position.jumpTo(0);
    await tester.pump();
    await tester.tap(find.text('Review').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Share your data?'), findsOneWidget);
    expect(
      find.text('Agricultural credit scoring & loan eligibility'),
      findsOneWidget,
    );
    expect(find.text('farmer_registry'), findsOneWidget);
    expect(find.text('Farmer personal Details'), findsOneWidget);
    await tester.tap(find.text('Grant consent'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(ConsentManagerPage), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Withdraw consent'),
      250,
      scrollable: homeList,
    );
    await tester.tap(find.text('Withdraw consent').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Revoke access?'), findsOneWidget);
    expect(find.text('Active applications may be affected.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(RevokeAccessPage), findsNothing);
    expect(find.text('Revoked'), findsOneWidget);

    await tester.tap(find.text('Withdraw consent').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Revoke access'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(ConsentsHomePage), findsOneWidget);
    expect(find.text('Revoked'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
