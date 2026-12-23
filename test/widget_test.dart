import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/pest_id/presentation/analyzing_screen.dart';
import 'package:open_agri_net/features/pest_id/data/image_source_service.dart';
import 'package:open_agri_net/features/pest_id/presentation/capture_screen.dart';
import 'package:open_agri_net/features/credit/presentation/credit_home_page.dart';
import 'package:open_agri_net/features/pest_id/presentation/home_screen.dart';
import 'package:open_agri_net/features/pest_id/presentation/result_screen.dart';
import 'package:open_agri_net/features/profile/application/farmer_profile.dart';
import 'package:open_agri_net/features/profile/presentation/profile_page.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/widgets/app_toggle.dart';
import 'package:open_agri_net/core/widgets/setting_switch_row.dart';
import 'package:open_agri_net/core/widgets/accessible_tap_target.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/core/widgets/app_button.dart';
import 'package:open_agri_net/core/widgets/app_choice_chip.dart';
import 'package:open_agri_net/core/widgets/menu_row.dart';
import 'package:open_agri_net/core/widgets/price_tile.dart';
import 'package:open_agri_net/core/widgets/screen_app_bar.dart';
import 'package:open_agri_net/features/faq/presentation/faq_page.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/settings/presentation/settings_page.dart';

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

class _FakePestPhotos implements PestPhotoPicker {
  PestPhotoSource? last;

  @override
  Future<Uint8List?> pick(PestPhotoSource source) async {
    last = source;
    return Uint8List.fromList(_png);
  }

  @override
  Future<Uint8List?> recover() async => null;
}

const List<int> _png = <int>[
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  31,
  21,
  196,
  137,
  0,
  0,
  0,
  13,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  248,
  15,
  4,
  0,
  0,
  1,
  0,
  1,
  15,
  208,
  212,
  205,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
];

Future<void> _popPage(WidgetTester tester, Finder page) async {
  await tester.tap(
    find.descendant(of: page, matching: find.byType(AccessibleTapTarget)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  expect(page, findsNothing);
}

int _serviceColumns(WidgetTester tester) {
  final Iterable<Row> rows = tester.widgetList<Row>(
    find.descendant(
      of: find.byKey(DashboardPage.servicesKey),
      matching: find.byType(Row),
    ),
  );
  for (final Row row in rows) {
    final int columns = row.children.whereType<Expanded>().length;
    if (columns == 3) {
      return columns;
    }
  }
  return 0;
}

Future<void> _openAccount(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Profile'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _push(WidgetTester tester, Widget page) async {
  final BuildContext context = tester.element(find.byType(DashboardPage));
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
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
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Search here'), findsOneWidget);
    expect(find.text('Tadesse Alemu'), findsNothing);
    expect(find.text('TA'), findsNothing);
    expect(find.text('Development Agent · Bako Tibe'), findsNothing);
    expect(find.textContaining('Bako Tibe kebele'), findsNothing);
    expect(find.textContaining('Meher season'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Last 30 days'), findsOneWidget);
    expect(find.text('Visits completed'), findsOneWidget);
    expect(find.text('Follow ups completed'), findsOneWidget);
    expect(find.text('Advisories completed'), findsOneWidget);
    expect(find.text('Raised grievances'), findsOneWidget);
    expect(find.text("Today's Attendance"), findsOneWidget);
    expect(find.text('Check-In'), findsOneWidget);
    expect(find.text("Today's Plan"), findsOneWidget);
    expect(find.text('Nothing planned for today'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Crop sown survey'), findsOneWidget);
    expect(find.text('Your services'), findsOneWidget);
    expect(find.text('My farmers'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('Assistant'), findsNothing);
    expect(find.text('Welcome back, Abebe!'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Survey'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Survey'), findsOneWidget);
    expect(find.text('Grievances'), findsOneWidget);
    expect(find.text('Lifecycle.mng'), findsNothing);
    expect(find.text('My leave'), findsNothing);
    expect(find.text('Team leave'), findsNothing);
    expect(find.text('Performance'), findsNothing);
    expect(find.text('Training'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('home greets the signed-in farmer by name', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await database.writeSetting(
      'farmer_profile',
      const FarmerProfile(
        name: 'Sara Bekele',
        faydaId: 'FY-1',
        location: 'Adama',
        landHectares: '1',
        cropIds: <String>['teff'],
        livestockIds: <String>[],
        saved: true,
      ).encode(),
    );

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
    await tester.pump();

    expect(find.text('Sara Bekele'), findsOneWidget);
    expect(find.text('SB'), findsOneWidget);
    expect(find.text('Development Agent · Adama'), findsOneWidget);
    expect(find.textContaining('Adama · Meher season'), findsOneWidget);
    expect(find.text('Tadesse Alemu'), findsNothing);
    expect(find.text('Welcome back, Abebe!'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('settings shows only the accessibility and account rows', (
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

    expect(_serviceColumns(tester), 3);

    await _push(tester, const SettingsPage());

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('High contrast'), findsNothing);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('Read Screen'), findsNothing);
    expect(find.text('About OpenAgriNet'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);
    expect(find.text('Manage your passwords'), findsOneWidget);
    expect(find.text('Export my data'), findsOneWidget);
    expect(find.text('Download a copy of your records'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
    expect(find.text('Home screen layout'), findsNothing);
    expect(find.text('4 per row'), findsNothing);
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
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await _openAccount(tester);

    expect(find.byType(FarmerProfilePage), findsOneWidget);
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Log Out'), findsNothing);
    expect(find.text('Demographics & personal details'), findsOneWidget);
    expect(find.text('Land Holdings'), findsNothing);
    expect(find.text('2.5 ha'), findsNothing);
    expect(find.text('Source of income'), findsNothing);
    expect(find.text('Account information'), findsNothing);
    expect(find.text('Delete Account'), findsNothing);
    expect(find.text('Crops Grown'), findsNothing);
    expect(find.text('Livestock Owned'), findsNothing);
    expect(find.text('Tap to change photo'), findsNothing);
    expect(find.text('FULL NAME'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(FarmerProfilePage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await _push(tester, const SettingsPage());
    expect(find.text('ACCESSIBILITY'), findsOneWidget);
    expect(find.text('High contrast'), findsNothing);
    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('Hear on-screen text in your language'), findsNothing);

    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.widgetWithText(MenuRow, 'About OpenAgriNet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('OpenAgriNet'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsWidgets);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Licenses'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Help & support'), findsOneWidget);

    await tester.tap(find.text('Terms of Service'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('SAMPLE — Terms of Service'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Licenses'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('SAMPLE — Licenses'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Privacy Policy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('SAMPLE — Privacy Policy'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Help & support'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('SAMPLE — Help & support'), findsOneWidget);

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
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await _push(tester, const PestHomeScreen());
    expect(find.text('Identify a new pest'), findsOneWidget);
    await tester.tap(find.text('Identify a new pest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Allow camera access'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Allow camera access'), findsNothing);
    await _popPage(tester, find.byType(PestHomeScreen));

    await _push(tester, const CreditHomePage());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Need Loans?'), findsOneWidget);
    expect(find.text('Browse loan offers'), findsOneWidget);
    await _popPage(tester, find.byType(CreditHomePage));

    await _openAccount(tester);
    await tester.scrollUntilVisible(
      find.text('Settings'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(FarmerProfilePage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Settings'));
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Log Out'));
    await tester.pump();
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

    await tester.tap(
      find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find.descendant(
        of: find.byType(FarmerProfilePage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _push(tester, const SettingsPage());
    await tester.scrollUntilVisible(
      find.widgetWithText(MenuRow, 'Language'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.widgetWithText(MenuRow, 'Language'));
    await tester.pump();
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

  testWidgets('FAQ questions open their article', (WidgetTester tester) async {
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

    final BuildContext context = tester.element(find.byType(DashboardPage));
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FaqPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Crop FAQ'), findsOneWidget);
    expect(find.text('Livestock FAQ'), findsOneWidget);

    await tester.tap(find.widgetWithText(MenuRow, 'Crop FAQ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Why is adequate soil moisture important before sowing teff?'),
      findsOneWidget,
    );
    expect(
      find.text('What is the recommended row spacing for maize?'),
      findsNothing,
    );

    await tester.tap(find.widgetWithText(AppChoiceChip, 'Maize'));
    await tester.pump();
    expect(
      find.text('What is the maturity period for lowland maize varieties?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(AppChoiceChip, 'Teff'));
    await tester.pump();
    await tester.tap(
      find.text('Why is adequate soil moisture important before sowing teff?'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Teff'), findsWidgets);
    expect(
      find.text(
        'This answer loads when the phone is connected. It stays on this phone after that.',
      ),
      findsOneWidget,
    );
    expect(find.text('Ask the Assistant'), findsNothing);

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
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await _openAccount(tester);
    expect(find.byType(FarmerProfilePage), findsOneWidget);
    expect(find.text('Log Out'), findsNothing);
    expect(find.text('Demographics & personal details'), findsOneWidget);
    expect(find.text('Account information'), findsNothing);
    expect(find.text('Delete Account'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(FarmerProfilePage),
        matching: find.byType(AppBackButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await _push(tester, const SettingsPage());
    expect(find.text('High contrast'), findsNothing);
    expect(find.text('Read Screen'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('Pest ID asks again after Not now and identifies offline', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    final _FakePestPhotos photos = _FakePestPhotos();
    addTearDown(database.close);
    addTearDown(() => AppTone.brightness = Brightness.light);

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
          pestPhotoPickerProvider.overrideWithValue(photos),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await _push(tester, const PestHomeScreen());
    expect(find.text('Identify a new pest'), findsOneWidget);

    await tester.tap(find.text('Identify a new pest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Allow camera access'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Allow camera access'), findsNothing);
    expect(find.text('Identify a new pest'), findsOneWidget);
    expect(await database.readSetting('pest_camera_access'), isNull);

    await tester.tap(find.text('Identify a new pest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Allow camera access'), findsOneWidget);

    await tester.tap(find.text('Allow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Take a clear photo'), findsOneWidget);
    expect(find.text('On-device model · Pest-ID v4'), findsNothing);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      AppColors.screenBackground,
    );

    await tester.tap(find.text('Capture'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(photos.last, PestPhotoSource.camera);
    expect(find.text('Analyzing image...'), findsOneWidget);
    expect(
      find.text('Matching against 18 pest & disease classes'),
      findsOneWidget,
    );
    expect(find.text('On-device model · Pest-ID v4'), findsOneWidget);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Pod borer (Helicoverpa)'), findsOneWidget);
    expect(find.text('92% match'), findsOneWidget);
    expect(find.text('Save to history'), findsOneWidget);

    await tester.tap(find.text('Save to history'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved on this phone'), findsOneWidget);
    final List<FarmRecord> saved = await database
        .select(database.farmRecords)
        .get();
    expect(saved.single.note, contains('Pod borer'));

    await _popPage(tester, find.byType(PestResultPage));
    await _popPage(tester, find.byType(PestAnalyzingPage));

    await tester.tap(find.text('Upload from gallery'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(photos.last, PestPhotoSource.gallery);
    expect(find.text('Analyzing image...'), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Pod borer (Helicoverpa)'), findsOneWidget);
    await _popPage(tester, find.byType(PestResultPage));
    await _popPage(tester, find.byType(PestAnalyzingPage));

    await _popPage(tester, find.byType(PestIdentifyPage));
    await _popPage(tester, find.byType(PestHomeScreen));
    expect(find.text('Search here'), findsOneWidget);
    expect(find.text('Tadesse Alemu'), findsNothing);

    expect(await database.readSetting('pest_camera_access'), 'granted');
    await _push(tester, const PestHomeScreen());
    expect(find.text('Allow camera access'), findsNothing);
    expect(find.text('Identify a new pest'), findsOneWidget);

    await tester.tap(find.text('Identify a new pest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Allow camera access'), findsNothing);
    expect(find.text('Take a clear photo'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('dark mode turns every screen background black', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    addTearDown(() => AppTone.brightness = Brightness.light);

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
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      const Color(0xFFF6F7F8),
    );

    await _push(tester, const SettingsPage());
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xFFF6F7F8),
    );

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(SettingSwitchRow, 'Dark mode'),
        matching: find.byType(AppToggle),
      ),
    );
    await tester.pump();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xFF000000),
    );

    await tester.tap(find.byType(AppBackButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      const Color(0xFF000000),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('assistant is hidden from the home screen', (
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
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Assistant'), findsNothing);
    expect(find.text('AI Assistant'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('screens other than home use the white app bar', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    addTearDown(() => AppTone.brightness = Brightness.light);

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

    expect(find.byType(ScreenAppBar), findsNothing);
    expect(find.text('Read Screen'), findsNothing);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FarmerProfilePage), findsOneWidget);
    expect(find.byType(ScreenAppBar), findsOneWidget);
    expect(find.text('More'), findsNothing);
    expect(find.text('Log Out'), findsNothing);
    final Finder profileTitle = find.descendant(
      of: find.byType(ScreenAppBar),
      matching: find.text('My profile'),
    );
    final ColoredBox bar = tester
        .element(profileTitle)
        .findAncestorWidgetOfExactType<ColoredBox>()!;
    expect(bar.color, AppColors.surface);
    expect(
      tester.widget<Text>(profileTitle).style?.color,
      AppColors.textPrimary,
    );
    expect(find.byType(AppBackButton), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
