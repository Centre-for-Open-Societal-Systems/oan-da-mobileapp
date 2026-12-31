import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/reports/domain/report_farmer.dart';
import 'package:open_agri_net/features/reports/presentation/farmer_edit_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_page.dart';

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

Future<void> _openReport(WidgetTester tester, ReportKind kind) async {
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(MaterialPageRoute<void>(builder: (_) => ReportPage(kind: kind)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('crop and livestock reports find a farmer and open edit', (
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

    await _openReport(tester, ReportKind.crop);

    expect(find.byType(ReportPage), findsOneWidget);
    expect(find.text('Crop sown survey'), findsWidgets);
    expect(find.text('Find Farmer'), findsOneWidget);
    expect(find.text('Select farmer'), findsOneWidget);
    expect(find.text('Search'), findsNothing);
    expect(find.text('Lelise Gudeta'), findsNothing);

    await tester.tap(find.text('Select farmer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('No farmers found.'), findsOneWidget);
    expect(find.byType(FarmerEditPage), findsNothing);
    expect(find.text('Search name, farmer ID, phone ...'), findsOneWidget);
    expect(find.text('Select all'), findsNothing);
    expect(find.text('Clear all'), findsNothing);
    expect(find.text('Apply'), findsNothing);

    await tester.tap(find.text('Cancel').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byType(AppBackButton).hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await _openReport(tester, ReportKind.livestock);

    expect(find.text('Livestock survey'), findsWidgets);
    expect(find.text('Select farmer'), findsOneWidget);
    expect(find.text('Search'), findsNothing);

    await tester.tap(find.text('Select farmer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('No farmers found.'), findsOneWidget);
    expect(find.byType(FarmerEditPage), findsNothing);
    expect(find.text('Select all'), findsNothing);
    expect(find.text('Apply'), findsNothing);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
