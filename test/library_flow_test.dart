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
import 'package:open_agri_net/core/widgets/app_choice_chip.dart';
import 'package:open_agri_net/features/library/presentation/library_resource_page.dart';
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
  testWidgets('library filters guides, videos, and tips', (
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

    await tester.scrollUntilVisible(find.text('Library'), 200);
    await tester.tap(find.text('Library'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Resource Library'), findsOneWidget);
    expect(find.text('Teff Planting Guide'), findsOneWidget);
    expect(find.text('Composting for Beginners'), findsOneWidget);
    expect(find.text('Maize Pest Management'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppChoiceChip, 'Guides'));
    await tester.pump();
    expect(find.text('Teff Planting Guide'), findsOneWidget);
    expect(find.text('Composting for Beginners'), findsNothing);
    expect(find.text('Soil Conservation'), findsOneWidget);

    await tester.tap(find.text('Teff Planting Guide'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Guide · 6 min read'), findsWidgets);
    expect(find.text('Prepare a fine seedbed'), findsOneWidget);
    expect(
      find.text(
        'Apply 25-30 kg of seed per hectare (depending on the variety).',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Download for offline'));
    await tester.tap(find.text('Download for offline'));
    await tester.pump();
    expect(find.byIcon(Icons.download_done), findsOneWidget);
    await _pop(tester, find.byType(LibraryResourcePage));

    await tester.tap(find.widgetWithText(AppChoiceChip, 'Videos'));
    await tester.pump();
    await tester.tap(find.text('Composting for Beginners'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Video · 8 min · low quality'), findsOneWidget);
    expect(find.text('8MB · low quality'), findsOneWidget);
    expect(find.text('HD'), findsOneWidget);
    expect(find.text('Transcript'), findsOneWidget);
    expect(
      find.text(
        'Streaming requires internet. Downloaded videos can be watched offline.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();
    expect(find.byIcon(Icons.pause), findsOneWidget);
    await _pop(tester, find.byType(LibraryResourcePage));

    await tester.tap(find.widgetWithText(AppChoiceChip, 'Tips'));
    await tester.pump();
    await tester.tap(find.text('Maize Pest Management'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Protect maize from pests'), findsOneWidget);
    expect(find.text('Quick tip · 2 min'), findsOneWidget);
    expect(find.text('Keep your field clean'), findsOneWidget);
    await tester.ensureVisible(find.text('Save Tip'));
    await tester.tap(find.text('Save Tip'));
    await tester.pump();
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
