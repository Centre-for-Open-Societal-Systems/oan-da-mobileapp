import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_queue_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_raise_grievance_page.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';

void main() {
  testWidgets('grievances service opens the queue', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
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

    await tester.ensureVisible(find.text('Grievances'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grievances'));
    await tester.pumpAndSettle();

    expect(find.byType(DaGrievanceQueuePage), findsOneWidget);
    expect(find.text('+ Raise grievance'), findsOneWidget);
    expect(find.text('No grievances yet'), findsOneWidget);
    expect(find.text('0-004-0002-0'), findsNothing);
    expect(find.text('45'), findsNothing);

    await tester.tap(find.text('+ Raise grievance'));
    await tester.pumpAndSettle();
    expect(find.byType(DaRaiseGrievancePage), findsOneWidget);
    expect(find.text('Raise a Grievance'), findsOneWidget);
    expect(find.text('On behalf of a farmer'), findsOneWidget);
    expect(find.text('For myself'), findsOneWidget);
    expect(find.text('FR-...'), findsNothing);
    expect(find.text('Select...'), findsOneWidget);
    expect(find.text('Short title'), findsOneWidget);
    expect(find.text('Medium'), findsNothing);
    expect(
      find.textContaining('Your area (from your account):'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Speak in your own words instead of typing. Officers will listen to the recording and route it to the right department.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('On behalf of a farmer'));
    await tester.pump();
    expect(find.text('FR-...'), findsNothing);
    expect(find.text('Select region'), findsNothing);
    expect(find.text('Select kebele'), findsNothing);
    expect(find.textContaining('FARMER ID'), findsOneWidget);
    expect(find.textContaining('FARMER NAME'), findsOneWidget);

    await tester.tap(find.text('For myself'));
    await tester.pump();
    expect(find.text('FR-...'), findsNothing);

    final Finder raise = find.descendant(
      of: find.byType(DaRaiseGrievancePage),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    await tester.scrollUntilVisible(
      find.textContaining('SERVICE CATEGORY'),
      200,
      scrollable: raise,
    );
    await tester.ensureVisible(find.textContaining('SERVICE CATEGORY'));
    await tester.tap(find.textContaining('SERVICE CATEGORY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Credit'));
    await tester.pumpAndSettle();
    expect(find.text('Credit'), findsOneWidget);

    final ScrollableState raiseScroll = tester.state<ScrollableState>(raise);
    raiseScroll.position.jumpTo(raiseScroll.position.maxScrollExtent);
    await tester.pump();
    await tester.ensureVisible(find.textContaining('consents to sharing'));
    await tester.tap(find.textContaining('consents to sharing'));
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.byType(DaRaiseGrievancePage), findsOneWidget);

    await tester.ensureVisible(find.textContaining('consents to sharing'));
    await tester.tap(find.textContaining('consents to sharing'));
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.byType(DaRaiseGrievancePage), findsNothing);
    expect(find.byType(DaGrievanceQueuePage), findsOneWidget);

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
