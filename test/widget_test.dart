import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app.dart';
import 'package:open_agri_net/data/local/app_database.dart';
import 'package:open_agri_net/data/remote/remote_sync_client.dart';
import 'package:open_agri_net/data/sync/connectivity_port.dart';
import 'package:open_agri_net/data/sync/sync_scheduler.dart';
import 'package:open_agri_net/profile/profile_page.dart';
import 'package:open_agri_net/providers/app_providers.dart';
import 'package:open_agri_net/theme/app_colors.dart';
import 'package:open_agri_net/widgets/app_button.dart';
import 'package:open_agri_net/widgets/app_choice_chip.dart';
import 'package:open_agri_net/widgets/app_text_field.dart';
import 'package:open_agri_net/widgets/brand_header.dart';
import 'package:open_agri_net/widgets/menu_row.dart';
import 'package:open_agri_net/widgets/price_tile.dart';
import 'package:open_agri_net/widgets/service_grid.dart';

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
  testWidgets('home stays usable offline in English and Amharic', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Welcome back, Abebe'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Weather Forecast'), findsOneWidget);
    expect(find.byType(ServiceGrid), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    await tester.scrollUntilVisible(find.text('Teff'), 200);
    expect(find.text('7,800'), findsOneWidget);
    expect(find.text('+2.4%'), findsOneWidget);
    expect(find.text('-1.1%'), findsOneWidget);
    expect(find.text('Wheat'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Welcome back, Abebe'),
      -200,
    );
    expect(find.text('Welcome back, Abebe'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(BrandHeader),
        matching: find.byIcon(Icons.person_outline),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('More'), findsOneWidget);
    expect(find.text('Abebe Kebede'), findsOneWidget);
    expect(find.text('Akaki Kality, Addis Ababa'), findsOneWidget);
    expect(find.text('AI Assistant'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Welcome back, Abebe'), findsOneWidget);
    expect(find.text('Abebe Kebede'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('a price drop uses the red change color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PriceTile(
            quote: PriceQuote(
              title: 'Maize',
              subtitle: 'White · Adama',
              amount: '3,150',
              unit: 'ETB/qt',
              change: '-1.1%',
              positive: false,
            ),
          ),
        ),
      ),
    );

    final Text change = tester.widget<Text>(find.text('-1.1%'));
    expect(change.style!.color, AppColors.priceDown);
    expect(change.style!.fontWeight, FontWeight.w600);
    expect(change.style!.fontSize, 12);
  });

  testWidgets('my profile edits save and settings opens about', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: find.byType(BrandHeader),
        matching: find.byIcon(Icons.person_outline),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.widgetWithText(MenuRow, 'My Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Land Size'), findsOneWidget);
    expect(find.text('2.5 ha'), findsOneWidget);
    expect(find.text('Teff, Wheat'), findsOneWidget);
    expect(find.text('Cattle'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Edit Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AppTextField), findsNWidgets(4));
    expect(find.text('FULL NAME'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Sara Bekele');
    await tester.tap(find.widgetWithText(AppChoiceChip, 'Maize'));
    await tester.pump();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Sara Bekele'), findsWidgets);
    expect(find.text('Teff, Maize, Wheat'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(FarmerProfilePage),
        matching: find.byIcon(Icons.arrow_back),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.drag(find.byType(ListView).last, const Offset(0, -220));
    await tester.pump();
    await tester.tap(find.widgetWithText(MenuRow, 'Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('High contrast'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.widgetWithText(MenuRow, 'About OpenAgriNet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('OpenAgriNet'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsWidgets);
    expect(find.text('Terms of Service'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('prompts and language selection open from the home services', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Pest ID'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Allow camera access'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Credit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Submit application?'), findsOneWidget);
    expect(find.text('Review again'), findsOneWidget);
    await tester.tap(find.text('Review again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find.descendant(
        of: find.byType(BrandHeader),
        matching: find.byIcon(Icons.person_outline),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Log Out'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Log out?'), findsOneWidget);
    expect(
      find.text('You will need your phone number to sign back in.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Log out?'), findsNothing);

    await tester.drag(find.byType(ListView).last, const Offset(0, -220));
    await tester.pump();
    await tester.tap(find.widgetWithText(MenuRow, 'Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(MenuRow, 'Language'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Select Language'), findsOneWidget);
    expect(find.text('Amharic'), findsOneWidget);
    await tester.tap(find.text('Amharic'));
    await tester.pump();
    expect(find.text('አማርኛ'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('FAQ questions expand and collapse', (WidgetTester tester) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('FAQ'), 200);
    await tester.tap(find.text('FAQ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Crop FAQ'), findsOneWidget);
    expect(find.text('Livestock FAQ'), findsOneWidget);

    await tester.tap(find.widgetWithText(MenuRow, 'Crop FAQ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('How should I prepare my field before sowing teff?'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.expand_more).first);
    await tester.pump();
    expect(find.textContaining('crumbly seedbed'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_less).first);
    await tester.pump();
    expect(find.textContaining('crumbly seedbed'), findsNothing);

    await tester.tap(
      find.text('How should I prepare my field before sowing teff?'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Field preparation'), findsOneWidget);
    expect(find.text('Ask the Assistant'), findsOneWidget);
    expect(find.text('Seeding rate'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('home Profile and Settings open their screens', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('Profile'), 200);
    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Edit Profile'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(FarmerProfilePage),
        matching: find.byIcon(Icons.arrow_back),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.scrollUntilVisible(find.text('Settings'), 200);
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('High contrast'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
