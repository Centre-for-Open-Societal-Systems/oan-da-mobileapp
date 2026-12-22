import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_outcome_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_planner_page.dart';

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

Future<void> _show(WidgetTester tester, Finder finder) async {
  for (int attempt = 0; attempt < 8; attempt++) {
    if (finder.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -280));
    await tester.pump();
  }
}

Future<void> _scroll(WidgetTester tester, Key list, Finder target) async {
  final Finder scrollable = find
      .descendant(of: find.byKey(list), matching: find.byType(Scrollable))
      .first;
  final ScrollableState state = tester.state<ScrollableState>(scrollable);
  for (int attempt = 0; attempt < 12; attempt++) {
    if (target.evaluate().isNotEmpty) {
      await tester.ensureVisible(target);
      await tester.pump();
      return;
    }
    state.position.jumpTo(state.position.pixels + 280);
    await tester.pump();
  }
}

void main() {
  testWidgets('farm visit planner opens the outcome form', (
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

    await _show(tester, find.text('View calendar'));
    await tester.tap(find.text('View calendar').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final DateTime today = DateTime.now();
    expect(find.byType(VisitPlannerPage), findsOneWidget);
    expect(find.text('Visit Planner'), findsOneWidget);
    expect(find.text('Log visit outcome'), findsOneWidget);
    expect(find.text('+ Plan visit'), findsOneWidget);
    expect(find.text(_monthYear(today)), findsOneWidget);
    expect(find.text('${today.day}'), findsWidgets);
    expect(find.text('Lelise Gudeta'), findsNothing);
    expect(find.text('Abebe Kebede'), findsNothing);
    expect(find.text('Tedese Alemu'), findsNothing);
    expect(find.text('No visits on this day.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('visit-next-week')));
    await tester.pump();
    expect(find.text('No visits on this day.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('visit-prev-week')));
    await tester.pump();
    expect(find.text('No visits on this day.'), findsOneWidget);

    await tester.tap(find.text('+ Plan visit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PlanVisitPage), findsOneWidget);
    expect(find.text('Plan a field visit'), findsOneWidget);
    expect(find.text('Lelise Gudeta'), findsNothing);
    expect(find.text('Select a farmer to plan this visit.'), findsOneWidget);
    expect(find.text(_slash(_calendarDay())), findsOneWidget);
    expect(find.text('09:00AM'), findsOneWidget);
    await tester.tap(find.text('Crop survey'));
    await tester.pump();
    await tester.tap(find.byType(AppBackButton).hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(PlanVisitPage), findsNothing);
    expect(find.byType(VisitPlannerPage), findsOneWidget);

    await tester.tap(find.text('Log visit outcome'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(VisitOutcomePage), findsOneWidget);
    expect(
      find.text('Visit · Lelise Gudeta · Bako Tibe kebele · 24 Jun 08:30'),
      findsNothing,
    );
    expect(find.text('Advisory — teff rust management'), findsNothing);
    expect(find.text('Understood — will apply'), findsNothing);

    await _scroll(
      tester,
      const Key('visit-outcome-list'),
      find.text('Upload a PDF, JPG, or PNG file'),
    );
    expect(find.text('Upload a PDF, JPG, or PNG file'), findsOneWidget);
    expect(find.text('Diploma in Plant Science'), findsNothing);
    expect(find.text('Integrated Pest Management'), findsNothing);
    expect(find.text('Activity report — 2026-W45'), findsNothing);

    await _scroll(
      tester,
      const Key('visit-outcome-list'),
      find.text('Submit visit report'),
    );
    await tester.tap(find.text('Submit visit report').hitTestable());
    await tester.pumpAndSettle();

    expect(find.byType(VisitOutcomePage), findsNothing);
    expect(find.byType(VisitPlannerPage), findsOneWidget);

    await _scroll(
      tester,
      const Key('visit-planner-list'),
      find.text("Today's Visits"),
    );
    expect(find.text("Today's Visits"), findsOneWidget);
    expect(find.text('Planning ↔ actual harvest data'), findsOneWidget);
    expect(find.text('Priority List'), findsNothing);

    await tester.tap(find.text("Today's Visits"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('View visit locations'), findsOneWidget);
    expect(find.text('Bontu Roba'), findsNothing);
    expect(find.text('No visits today'), findsOneWidget);
    expect(find.text('Start visit · Abebe Kebede'), findsNothing);
    await tester.tap(find.text('View visit locations'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Visit Locations"), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text("Today's Visit Locations"), findsNothing);
    await tester.tap(find.byType(AppBackButton).hitTestable());
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Plan visit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PlanVisitPage), findsOneWidget);
    await _scroll(tester, const Key('plan-visit-list'), find.text('Cancel'));
    await tester.tap(find.text('Plan visit').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Visit Planned'), findsOneWidget);
    expect(find.textContaining('DA-VIS-2026-000129'), findsNothing);
    expect(find.text('The visit is saved. The farmer is notified by SMS.'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitPlannerPage), findsOneWidget);

    await tester.tap(find.text('+ Plan visit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _scroll(
      tester,
      const Key('plan-visit-list'),
      find.text('Save draft'),
    );
    await tester.tap(find.text('Save draft').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Draft Saved'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitPlannerPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

DateTime _calendarDay() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String _slash(DateTime day) {
  final String date = day.day.toString().padLeft(2, '0');
  final String month = day.month.toString().padLeft(2, '0');
  return '$date/$month/${day.year}';
}

String _monthYear(DateTime day) {
  const List<String> names = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${names[day.month - 1]} ${day.year}';
}
