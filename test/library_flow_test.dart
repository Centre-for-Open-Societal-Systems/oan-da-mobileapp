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
import 'package:open_agri_net/features/library/application/youtube_library.dart';
import 'package:open_agri_net/features/library/data/youtube_catalog.dart';
import 'package:open_agri_net/features/library/presentation/library_player_page.dart';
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

class _QuietCatalog implements YoutubeCatalog {
  @override
  Future<YoutubePage> page({
    String? continuation,
    String languageCode = 'en',
  }) async {
    return const YoutubePage(videos: <ChannelVideo>[]);
  }
}

class _PagedCatalog implements YoutubeCatalog {
  @override
  Future<YoutubePage> page({
    String? continuation,
    String languageCode = 'en',
  }) async {
    if (continuation == null) {
      return const YoutubePage(
        videos: <ChannelVideo>[
          ChannelVideo(
            id: 'abcdefghijk',
            title: 'First ministry video',
            duration: '6:17',
            published: '3d ago',
          ),
        ],
        continuation: 'page-2',
      );
    }
    return const YoutubePage(
      videos: <ChannelVideo>[
        ChannelVideo(
          id: 'bbcdefghijk',
          title: 'Second ministry video',
          duration: '4:02',
          published: '1w ago',
        ),
      ],
    );
  }
}

void main() {
  testWidgets('library shows only the videos chip', (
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
          youtubeCatalogProvider.overrideWithValue(_QuietCatalog()),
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
    expect(find.widgetWithText(AppChoiceChip, 'Videos'), findsOneWidget);
    expect(find.widgetWithText(AppChoiceChip, 'All'), findsNothing);
    expect(find.widgetWithText(AppChoiceChip, 'Guides'), findsNothing);
    expect(find.widgetWithText(AppChoiceChip, 'Tips'), findsNothing);
    expect(find.text('Teff Planting Guide'), findsNothing);
    expect(find.text('Maize Pest Management'), findsNothing);
    expect(find.text('Composting for Beginners'), findsNothing);
    expect(find.text('Drip Irrigation Setup'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('library loads ministry videos one page at a time', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2200);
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
          youtubeCatalogProvider.overrideWithValue(_PagedCatalog()),
          libraryPlayerBuilderProvider.overrideWithValue(
            (ChannelVideo video) => Text('Playing ${video.id}'),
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
    expect(find.text('Ministry of Agriculture videos'), findsNothing);
    expect(find.widgetWithText(AppChoiceChip, 'Videos'), findsOneWidget);
    expect(find.widgetWithText(AppChoiceChip, 'All'), findsNothing);
    expect(find.text('First ministry video'), findsOneWidget);
    expect(find.text('Video · 6:17'), findsOneWidget);
    expect(find.text('Second ministry video'), findsNothing);
    expect(find.text('Load more videos'), findsOneWidget);

    await tester.tap(find.text('Load more videos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Second ministry video'), findsOneWidget);
    expect(find.text('Load more videos'), findsNothing);

    await tester.tap(find.text('First ministry video'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Playing abcdefghijk'), findsOneWidget);
    expect(find.text('Video · 6:17 · 3d ago'), findsOneWidget);
    expect(find.text('More videos'), findsOneWidget);

    await tester.tap(find.text('Second ministry video').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Playing bbcdefghijk'), findsOneWidget);
    expect(find.text('Video · 4:02 · 1w ago'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
