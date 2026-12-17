import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/core/widgets/accessible_tap_target.dart';
import 'package:open_agri_net/core/widgets/app_button.dart';
import 'package:open_agri_net/core/widgets/app_choice_chip.dart';
import 'package:open_agri_net/features/grievances/presentation/grievance_detail_page.dart';
import 'package:open_agri_net/features/grievances/presentation/grievances_home_page.dart';
import 'package:open_agri_net/features/grievances/presentation/submit_grievance_page.dart';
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

Future<void> _pop(WidgetTester tester, Finder page) async {
  await tester.tap(
    find.descendant(of: page, matching: find.byType(AccessibleTapTarget)).first,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  expect(page, findsNothing);
}

void main() {
  testWidgets('grievances filter, submit, and track by reference', (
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
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: GrievancesHomePage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('We are here to help!'), findsOneWidget);
    expect(find.text('Unauthorized data sharing'), findsOneWidget);
    expect(find.text('Seed batch germination'), findsOneWidget);

    await tester.ensureVisible(
      find.widgetWithText(AppChoiceChip, 'In Progress'),
    );
    await tester.tap(find.widgetWithText(AppChoiceChip, 'In Progress'));
    await tester.pump();
    expect(find.text('Unauthorized data sharing'), findsOneWidget);
    expect(find.text('Seed batch germination'), findsNothing);

    await tester.ensureVisible(find.widgetWithText(AppChoiceChip, 'All'));
    await tester.tap(find.widgetWithText(AppChoiceChip, 'All'));
    await tester.pump();
    await tester.tap(find.text('Unauthorized data sharing'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ADDI-AKAK-CRED-12345'), findsOneWidget);
    expect(
      find.text(
        'My crop yield data was shared with a third party without my consent. I only found out when a lender referenced figures I never gave them directly.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Synced with the national Grievance Service.'),
      findsOneWidget,
    );
    expect(find.text('Assigned to officer'), findsOneWidget);
    await _pop(tester, find.byType(GrievanceDetailPage));

    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pump();
    await tester.tap(find.text('Submit Grievance').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Submitter Identity'), findsOneWidget);
    expect(find.text('Individual Farmer'), findsOneWidget);
    expect(find.text('Mobile App'), findsOneWidget);
    expect(find.text('Enter full name'), findsOneWidget);
    expect(find.text('+19-3456678990'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Abebe');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.ensureVisible(find.text('Save & Continue'));
    await tester.tap(find.text('Save & Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Grievance Details'), findsOneWidget);
    expect(find.text('Credit'), findsOneWidget);
    expect(find.text('Data Misuse / Consent Violation'), findsOneWidget);
    expect(find.text('Addis Ababa'), findsOneWidget);
    expect(find.text('Akaki Kality'), findsOneWidget);
    expect(find.text('Kebele 01'), findsOneWidget);
    expect(find.text('Select zone'), findsOneWidget);

    await tester.tap(find.text('Credit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Loans & data sharing'), findsOneWidget);
    await tester.tap(find.text('Markets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(SubmitGrievancePage), findsOneWidget);
    expect(find.text('Markets'), findsOneWidget);

    await tester.tap(find.text('Service issue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Types available for the Markets category'),
      findsOneWidget,
    );
    await tester.tap(find.text('Price Dispute'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.text('Addis Ababa'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Oromia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Adama'), findsOneWidget);

    await tester.tap(find.text('Adama'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Woreda · Oromia'), findsOneWidget);
    await tester.tap(find.text('Bishoftu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Late price board',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    final Finder formList = find.descendant(
      of: find.byType(SubmitGrievancePage),
      matching: find.byType(ListView),
    );
    final Finder formScroll = find.descendant(
      of: formList,
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Save & Continue'),
      250,
      scrollable: formScroll,
    );
    await tester.ensureVisible(find.text('Save & Continue'));
    await tester.pump();
    await tester.tap(find.text('Save & Continue'));
    await tester.pump();
    tester.state<ScrollableState>(formScroll).position.jumpTo(0);
    await tester.pump();
    expect(
      find.text('Your ticket will be issued when you submit'),
      findsOneWidget,
    );
    expect(find.text('Abebe'), findsOneWidget);
    expect(find.text('Late price board'), findsOneWidget);
    expect(find.text('No file attached'), findsOneWidget);
    final Finder submit = find.widgetWithText(AppButton, 'Submit Grievance');
    await tester.scrollUntilVisible(submit, 250, scrollable: formScroll);
    await tester.ensureVisible(submit);
    await tester.pump();
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(SubmitGrievancePage), findsNothing);
    expect(find.text('Late price board'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.text('Track Grievance').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Track by reference'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ADDI-AKAK-CRED-12345');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text('Track'));
    await tester.pump();
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('14 Apr 2026'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
