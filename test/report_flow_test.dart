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
import 'package:open_agri_net/features/reports/presentation/farmer_edit_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_stage_page.dart';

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

Future<void> _show(WidgetTester tester, Finder finder) async {
  for (int attempt = 0; attempt < 8; attempt++) {
    if (finder.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -280));
    await tester.pump();
  }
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

    await _show(tester, find.text('Crop sown survey'));
    await tester.tap(find.text('Crop sown survey').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ReportPage), findsOneWidget);
    expect(find.text('Crop sown survey'), findsWidgets);
    expect(find.text('Find Farmer'), findsOneWidget);
    expect(find.text('Lelise Gudeta'), findsNothing);

    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(find.text('Enter a farmer ID.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'FR-88466');
    await tester.tap(find.text('Search'));
    await tester.pump();

    expect(find.text('Lelise Gudeta'), findsOneWidget);
    expect(find.text('FR-88466 · Bako Tibe, Bako T'), findsOneWidget);
    expect(find.text('Enter a farmer ID.'), findsNothing);

    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FarmerEditPage), findsOneWidget);
    expect(find.text('Crop farmer edit'), findsOneWidget);
    expect(
      find.text('12 fields auto-filled for Lelise Gudeta'),
      findsOneWidget,
    );
    expect(find.text('Change'), findsOneWidget);
    expect(find.text('Crop Sown'), findsOneWidget);
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('Farmer Identity'), findsOneWidget);
    expect(find.text('Farmer ID'), findsOneWidget);
    expect(find.text('Production Season'), findsOneWidget);
    expect(find.text('Save Draft'), findsOneWidget);
    expect(find.text('Save & Next'), findsOneWidget);
    expect(find.text('Auto-saved'), findsOneWidget);

    await tester.tap(find.text('Planning'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ReportStagePage), findsNothing);
    expect(find.text('Crop Planning Details'), findsOneWidget);
    expect(find.text('Teff'), findsWidgets);
    expect(find.text('Save & Next'), findsOneWidget);

    await tester.tap(find.text('Save & Next'));
    await tester.pump();
    expect(find.byType(FarmerEditPage), findsOneWidget);
    expect(find.text('Cultivation/ Land prep'), findsOneWidget);

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerEditPage), findsNothing);
    expect(find.text('Crop sown survey'), findsWidgets);

    await tester.tap(find.byType(AppBackButton).hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await _show(tester, find.text('Livestock survey'));
    await tester.tap(find.text('Livestock survey').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Livestock survey'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'no-such-farmer');
    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(find.text('No farmer was found for this ID.'), findsOneWidget);
    expect(find.text('Lelise Gudeta'), findsNothing);

    await tester.enterText(find.byType(TextField), 'FR-88466');
    await tester.tap(find.text('Search'));
    await tester.pump();
    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Livestock farmer edit'), findsOneWidget);
    expect(find.text('Livestock Holding'), findsOneWidget);
    expect(find.text('Herd Composition'), findsOneWidget);
    expect(find.text('Health & Vaccination'), findsOneWidget);
    expect(find.text('Feeding & Water'), findsOneWidget);
    expect(find.text('Production and Sales'), findsOneWidget);

    await tester.tap(find.text('Livestock Holding'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Livestock Holding'), findsWidgets);
    expect(find.text('Save & Continue'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
