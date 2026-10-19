import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/core/widgets/app_choice_chip.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';
import 'package:open_agri_net/features/weather/presentation/weather_alerts_page.dart';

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
  testWidgets('notifications inbox filters and opens the weather alert', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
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

    await tester.scrollUntilVisible(find.text('Notifications'), 200);
    await tester.ensureVisible(find.text('Notifications'));
    await tester.pump();
    await tester.tap(find.text('Notifications'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Action needed'), findsOneWidget);
    expect(find.text('New updates'), findsOneWidget);
    expect(find.text('Heavy rain expected'), findsWidgets);
    expect(find.text('Teff price increased'), findsOneWidget);
    expect(find.text('Your data has been updated'), findsOneWidget);
    expect(find.widgetWithText(AppChoiceChip, 'Data Consents'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppChoiceChip, 'Weather'));
    await tester.pump();
    expect(find.text('Teff price increased'), findsNothing);
    expect(find.text('New updates'), findsNothing);
    expect(find.text('Heavy rain expected'), findsOneWidget);

    await tester.tap(find.text('Heavy rain expected'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WeatherAlertsPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
