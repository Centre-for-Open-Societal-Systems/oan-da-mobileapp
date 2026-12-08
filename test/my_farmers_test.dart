import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/farmers/presentation/cancel_visit_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_assignments_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_visits_page.dart';
import 'package:open_agri_net/features/farmers/presentation/reschedule_visit_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmers_widgets.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_page.dart';
import 'package:open_agri_net/features/farmers/presentation/start_visit_page.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';

void main() {
  testWidgets('my farmers opens the menu and its screens', (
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
          daHomeProvider.overrideWith(_QuietHome.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('My farmers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My farmers'));
    await tester.pumpAndSettle();

    expect(find.byType(MyFarmersPage), findsOneWidget);
    expect(find.text('Visits'), findsOneWidget);
    expect(find.text('Assignments'), findsOneWidget);
    expect(find.text('Approvals'), findsNothing);

    await tester.tap(find.widgetWithText(FarmerMenuTile, 'My farmers'));
    await tester.pumpAndSettle();
    expect(find.byType(MyFarmersListPage), findsOneWidget);
    expect(find.text('Add new farmer'), findsNothing);
    expect(find.text('No farmers in your area yet'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Visits'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerVisitsPage), findsOneWidget);
    expect(find.text('Planned this week'), findsOneWidget);
    expect(find.text('71%'), findsOneWidget);
    expect(find.text('Lelise Gudeta'), findsWidgets);
    expect(find.text('Cancelled'), findsOneWidget);
    await _scroll(tester, const Key('farmer-visits-list'), find.text('Start'));
    await tester.tap(find.text('Start').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(StartVisitPage), findsOneWidget);
    expect(find.text('05:08 PM'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);
    expect(find.textContaining('441863fc-7a09-48a4-aaf5'), findsWidgets);

    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await _scroll(tester, const Key('farmer-visits-list'), find.text('Cancel'));
    await tester.tap(find.text('Cancel').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(CancelVisitPage), findsOneWidget);
    expect(find.text('Cancel Visit'), findsOneWidget);
    expect(find.text('Keep visit'), findsOneWidget);
    expect(find.text('XXXXX'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await _scroll(
      tester,
      const Key('farmer-visits-list'),
      find.text('Reschedule'),
    );
    await tester.tap(find.text('Reschedule').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(RescheduleVisitPage), findsOneWidget);
    expect(find.text('25/08/2026'), findsOneWidget);
    expect(find.text('09:00AM'), findsOneWidget);
    expect(
      find.textContaining('e82205bb-d7c8-4039-9fda-39e4d68be35f'),
      findsOneWidget,
    );
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerAssignmentsPage), findsOneWidget);
    expect(find.text('Farmers assigned to me'), findsOneWidget);
    expect(find.text('No farmer assigned'), findsOneWidget);
    expect(find.text('+ Assign Kebele'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

Future<void> _scroll(WidgetTester tester, Key list, Finder target) async {
  final Finder scrollable = find
      .descendant(of: find.byKey(list), matching: find.byType(Scrollable))
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollable);
  for (int attempt = 0; attempt < 12; attempt++) {
    if (target.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    state.position.jumpTo(state.position.pixels + 280);
    await tester.pump();
  }
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _QuietHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async => const DaHomeSnapshot();
}
