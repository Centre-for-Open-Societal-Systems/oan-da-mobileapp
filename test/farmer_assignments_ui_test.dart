import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_assignments_page.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_page.dart';

void main() {
  testWidgets('assignments opens the farmers assigned list', (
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
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MyFarmersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Approvals'), findsNothing);
    expect(find.text('Assignments'), findsOneWidget);
    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerAssignmentsPage), findsOneWidget);
    expect(find.text('Agent assignment'), findsOneWidget);
    expect(find.text('Agent Assignment'), findsNothing);
    expect(find.text('Search name, farmer ID, phone ...'), findsNothing);
    expect(find.text('No farmer assigned to you yet'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('FARMERS ASSIGNED TO ME')).style,
      tester.widget<Text>(find.text('RECENT ASSIGNMENT ACTIVITY')).style,
    );
    expect(
      find.descendant(
        of: find.byType(FarmerAssignmentsPage),
        matching: find.byIcon(Icons.tune),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(FarmerAssignmentsPage),
        matching: find.byIcon(Icons.download_outlined),
      ),
      findsNothing,
    );
    expect(find.text('S. No.'), findsNothing);
    expect(find.text('RECENT ASSIGNMENT ACTIVITY'), findsOneWidget);
    expect(find.text('No farmer assigned'), findsOneWidget);
    expect(find.text('+ Assign Kebele'), findsNothing);
    expect(find.text('+ Assign Farmer'), findsNothing);
  });
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
