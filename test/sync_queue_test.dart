import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/home/presentation/sync_queue_page.dart';

void main() {
  testWidgets('sync queue opens the device queue', (WidgetTester tester) async {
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

    tester.state<NavigatorState>(find.byType(Navigator)).push(
      MaterialPageRoute<void>(builder: (_) => const SyncQueuePage()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SyncQueuePage), findsOneWidget);
    expect(find.text('Awaiting sync'), findsWidgets);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Conflicts'), findsOneWidget);
    expect(find.text('71%'), findsOneWidget);
    expect(find.text('Device sync queue'), findsOneWidget);
    expect(find.text('Farmer update'), findsOneWidget);
    expect(find.text('Abebe Kebede · abebe-kebede'), findsOneWidget);
    expect(find.text('Conflict'), findsOneWidget);
    expect(find.text('Visit outcome'), findsOneWidget);
    expect(find.text('Failed'), findsWidgets);
    expect(find.text('Survey response'), findsOneWidget);
    expect(find.text('Grievance'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('sync-queue-search')),
      'tigist',
    );
    await tester.pump();

    expect(find.text('Grievance'), findsOneWidget);
    expect(find.text('Farmer update'), findsNothing);
    expect(find.text('Visit outcome'), findsNothing);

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
