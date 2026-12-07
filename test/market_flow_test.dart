import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/market/presentation/market_detail_page.dart';
import 'package:open_agri_net/features/market/presentation/market_home_page.dart';
import 'package:open_agri_net/features/market/presentation/market_prices_page.dart';
import 'package:open_agri_net/features/market/presentation/marketplaces_page.dart';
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
  testWidgets('market prices filter and open a grade', (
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

    final BuildContext home = tester.element(find.byType(DashboardPage));
    Navigator.of(home).push(
      MaterialPageRoute<void>(builder: (_) => const MarketHomePage()),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Market Place'), findsOneWidget);
    expect(
      find.text('Buy quality farm inputs and sell your produce'),
      findsOneWidget,
    );
    expect(find.text('Sell produce'), findsNothing);
    expect(find.text('View cart'), findsNothing);
    expect(find.text('Animals, milk, etc.'), findsNothing);
    expect(find.text('Livestock'), findsOneWidget);

    await tester.tap(find.text('Crops'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Market Prices'), findsOneWidget);
    expect(find.text('Prices as of 5 Oct 2026 · NMIS feed'), findsOneWidget);
    expect(find.text('All regions'), findsOneWidget);
    expect(find.text('White · Ehil Berenda, Addis'), findsOneWidget);
    expect(find.text('7,800'), findsOneWidget);
    expect(find.text('+2.4%'), findsOneWidget);
    expect(find.text('-3.5%'), findsOneWidget);

    await tester.ensureVisible(find.text('Oromia'));
    await tester.pump();
    await tester.tap(find.text('Oromia'));
    await tester.pump();
    expect(find.text('White · Ehil Berenda, Addis'), findsNothing);
    expect(find.text('Bread · Adama/Nazret'), findsOneWidget);
    expect(find.text('Washed · Jimma'), findsOneWidget);

    await tester.ensureVisible(find.text('All regions'));
    await tester.pump();
    await tester.tap(find.text('All regions'));
    await tester.pump();
    await tester.tap(find.text('White · Ehil Berenda, Addis'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Teff — White'), findsWidgets);
    expect(find.text('Ehil Berenda, Addis'), findsOneWidget);
    expect(find.text('Addis Ababa'), findsWidgets);
    expect(find.text('18 Sep 2026'), findsOneWidget);
    expect(find.text('Adama/Nazret'), findsOneWidget);
    expect(find.text('Set price alert'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(MarketDetailPage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Market Prices'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(MarketPricesPage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Market Place'), findsOneWidget);

    await tester.tap(find.text('Livestock'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ox'), findsOneWidget);
    expect(find.text('Live animal · Ehil Berenda, Addis'), findsOneWidget);
    expect(find.text('ETB/head'), findsWidgets);
    await tester.ensureVisible(find.text('Chicken'));
    expect(find.text('ETB/bird'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(MarketPricesPage).last,
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Market Places'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ehil Berenda Grain Market'), findsOneWidget);
    expect(find.text('Addis Ababa · Crops · Daily'), findsOneWidget);
    expect(find.text('Sidama · Crops · Mon/Thu'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(MarketplacesPage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Market Place'), findsOneWidget);
    expect(find.text('Sell produce'), findsNothing);
    expect(find.text('View cart'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

}
