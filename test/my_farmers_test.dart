import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_assignments_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_visits_page.dart';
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
    expect(find.byIcon(Icons.groups), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
    expect(find.byIcon(Icons.assignment), findsOneWidget);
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
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('For today'), findsNWidgets(4));
    expect(find.text('Lelise Gudeta'), findsNothing);
    expect(find.text('No visits for this date'), findsOneWidget);
    expect(find.byType(StartVisitPage), findsNothing);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerAssignmentsPage), findsOneWidget);
    expect(find.text('Agent assignment'), findsOneWidget);
    expect(find.text('No farmer assigned'), findsOneWidget);
    expect(find.text('+ Assign Kebele'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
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
