import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/core/widgets/accessible_tap_target.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/credit/data/consent_form_picker.dart';
import 'package:open_agri_net/features/credit/presentation/application_history_page.dart';
import 'package:open_agri_net/features/credit/presentation/application_status_page.dart';
import 'package:open_agri_net/features/credit/presentation/consent_details_page.dart';
import 'package:open_agri_net/features/credit/presentation/credit_home_page.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/credit/presentation/loan_detail_page.dart';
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

Future<void> _scrollTo(WidgetTester tester, Finder page, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    220,
    scrollable: find.descendant(
      of: page,
      matching: find.byWidgetPredicate(
        (Widget widget) => widget is Scrollable && widget.axis == Axis.vertical,
      ),
    ),
  );
  await tester.pump();
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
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
  testWidgets('credit home opens offers, history, and consent', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await database.writeSetting(
      'loan_offers_cache',
      jsonEncode(<Object?>[
        <String, Object?>{
          'id': 'seed',
          'name': 'CBE Smallholder Seed Loan',
          'shortName': 'CBE Seed Loan',
          'categoryId': 'seed',
          'amount': '5,000–25,000',
          'apr': '8.5% APR',
          'interest': '8.5% p.a.',
          'tenure': '12 months',
          'needsIncomeConsent': false,
        },
        <String, Object?>{
          'id': 'input',
          'name': 'CBE Agri Input Finance',
          'shortName': 'CBE Agri Input',
          'categoryId': 'input',
          'amount': '10,000–50,000',
          'apr': '9.2% APR',
          'interest': '9.2% p.a.',
          'tenure': '18 months',
          'needsIncomeConsent': true,
        },
      ]),
    );
    await database.writeSetting(
      'application_history_cache',
      jsonEncode(<Object?>[
        <String, Object?>{
          'id': 'APP-2026-042',
          'title': 'CBE Seed Loan · 20,000 ETB',
          'subtitle': '',
          'status': 'underReview',
        },
        <String, Object?>{
          'id': 'APP-2026-031',
          'title': 'CBE Livestock · 5,000 ETB',
          'subtitle': '',
          'status': 'approved',
        },
      ]),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _ConsentScript(),
              baseUrl: 'https://gateway.test',
            ),
          ),
          consentFormPickerProvider.overrideWithValue(_PdfPicker()),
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
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: CreditHomePage.routeName),
        builder: (_) => const CreditHomePage(),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Need Loans?'), findsOneWidget);
    expect(find.text('Browse loan offers'), findsOneWidget);
    expect(find.text('Your applications'), findsOneWidget);
    expect(find.text('Manage data sharing'), findsOneWidget);
    expect(find.text('Start application'), findsNothing);
    expect(find.text('Check eligibility'), findsNothing);
    expect(find.text('Your credit score: 682'), findsNothing);

    await tester.tap(find.text('Browse loan offers'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('CBE Smallholder Seed Loan'), findsOneWidget);
    expect(find.text('Consent needed'), findsOneWidget);

    await tester.tap(find.text('CBE Agri Input Finance'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _scrollTo(tester, find.byType(LoanDetailPage), find.text('Send OTP'));
    expect(
      find.text('CBE Agri Input Finance needs your income-data consent.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send OTP'))
          .onPressed,
      isNull,
    );
    await _pop(tester, find.byType(LoanDetailPage));

    await tester.tap(find.text('Seed'));
    await tester.pump();
    expect(find.text('CBE Agri Input Finance'), findsNothing);
    expect(find.text('CBE Smallholder Seed Loan'), findsOneWidget);

    await tester.tap(find.text('CBE Smallholder Seed Loan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('8.5% p.a.'), findsOneWidget);
    expect(find.text('Consent management'), findsOneWidget);
    expect(
      find.text('Consent authorisation is required before applying.'),
      findsOneWidget,
    );

    await _scrollTo(
      tester,
      find.byType(LoanDetailPage),
      find.byKey(const Key('fayda-id-field')),
    );
    await tester.enterText(find.byKey(const Key('fayda-id-field')), '56789');
    await tester.pump();
    await tester.tap(find.text('Search'));
    await _flush(tester);
    expect(
      find.text('Matched: GIRMA TILAHUN BEKELE (+18289997752)'),
      findsOneWidget,
    );

    await _scrollTo(tester, find.byType(LoanDetailPage), find.text('Send OTP'));
    expect(find.text('Verify now with the OTP sent.'), findsNothing);
    await tester.tap(find.text('Send OTP'));
    await _flush(tester);
    expect(
      find.text('Verify now with the OTP sent to 09xxxxxx55.'),
      findsOneWidget,
    );
    await _scrollTo(
      tester,
      find.byType(LoanDetailPage),
      find.byKey(const Key('otp-field')),
    );
    await tester.enterText(find.byKey(const Key('otp-field')), '042192');
    await tester.pump();
    await _scrollTo(
      tester,
      find.byType(LoanDetailPage),
      find.text('Verify OTP'),
    );
    await tester.tap(find.text('Verify OTP'));
    await _flush(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Consent details'), findsWidgets);
    await _flush(tester);
    expect(find.text('GIRMA TILAHUN BEKELE'), findsOneWidget);
    expect(find.text('Specific consent'), findsOneWidget);
    expect(find.text('Credit Access'), findsOneWidget);

    await _scrollTo(
      tester,
      find.byType(ConsentDetailsPage),
      find.text('Attach evidence'),
    );
    await tester.tap(find.text('Attach evidence'));
    await _flush(tester);
    expect(find.text('file-sample_150kB.pdf'), findsOneWidget);

    await _scrollTo(
      tester,
      find.byType(ConsentDetailsPage),
      find.text('Select a reason'),
    );
    await tester.tap(find.text('Select a reason'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Consent reason'), findsOneWidget);
    await tester.tap(find.text('Agri Loan Processing'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Agri Loan Processing'), findsOneWidget);

    await _scrollTo(
      tester,
      find.byType(ConsentDetailsPage),
      find.text('Confirm and Submit consent'),
    );
    await tester.tap(find.text('Confirm and Submit consent'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Credit information'), findsWidgets);
    expect(find.text('17,000 ETB'), findsOneWidget);
    expect(find.text('Seeds'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('requested-amount')), '17000');
    await tester.pump();

    await tester.tap(find.text('Seeds'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Loan Purpose'), findsOneWidget);
    await tester.tap(find.text('Fertilizer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Loan Purpose'), findsNothing);
    expect(find.text('Fertilizer'), findsOneWidget);

    await tester.tap(find.text('Submit application'));
    await _flush(tester);
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(ApplicationHistoryPage), findsOneWidget);
    expect(find.text('APP-2026-042'), findsOneWidget);
    await tester.tap(find.text('APP-2026-031'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ApplicationStatusPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ApplicationStatusPage),
        matching: find.text('CBE Livestock · 5,000 ETB'),
      ),
      findsOneWidget,
    );
    await _pop(tester, find.byType(ApplicationStatusPage));
    await _pop(tester, find.byType(ApplicationHistoryPage));

    expect(find.byType(CreditHomePage), findsOneWidget);
    expect(find.text('Need Loans?'), findsOneWidget);
    expect(find.text('Consent details'), findsNothing);

    await tester.tap(find.text('Your applications'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ApplicationHistoryPage), findsOneWidget);
    expect(find.text('APP-2026-042'), findsOneWidget);
    await _pop(tester, find.byType(ApplicationHistoryPage));

    expect(find.byType(CreditHomePage), findsOneWidget);
    expect(find.text('Start application'), findsNothing);
    expect(find.text('Browse loan offers'), findsOneWidget);
    expect(find.text('Manage data sharing'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}

class _ConsentScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    final String body = switch (path) {
      ApiEndpoints.consentFarmers => _farmer,
      ApiEndpoints.consentOtp => _otp,
      ApiEndpoints.consentOtpVerify => _verified,
      ApiEndpoints.consentReasons => _reasons,
      ApiEndpoints.consentAllowedFields => _fields,
      ApiEndpoints.consentRequests => _consentSubmitted,
      ApiEndpoints.proxyApplications => _created,
      _ =>
        path.endsWith('/submit')
            ? _submitted
            : '{"success":true,"status":"success"}',
    };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      200,
    );
  }
}

const String _farmer = '''
{
  "data": {
    "farmer": {
      "id": 88,
      "name": "GIRMA TILAHUN BEKELE",
      "phone": "+18289997752"
    }
  },
  "status": "success"
}
''';

const String _otp = '''
{
  "data": {
    "consent_request": "068pkeibfm",
    "masked_phone": "09xxxxxx55",
    "transaction_id": "C210AEC96CEA4AD29CDE659C4AEBDA49"
  },
  "status": "success"
}
''';

const String _verified = '''
{
  "data": {
    "consent_request": "068pkeibfm",
    "status": "OTP Verified",
    "transaction_id": "C210AEC96CEA4AD29CDE659C4AEBDA49"
  },
  "status": "success"
}
''';

const String _reasons = '''
{
  "data": [
    {
      "description": "Description for Agri Loan Processing",
      "id": 1,
      "name": "Agri Loan Processing"
    }
  ],
  "status": "success"
}
''';

const String _fields = '''
{
  "data": [
    {"code": "101010", "id": 2, "name": "Credit Access"}
  ],
  "status": "success"
}
''';

const String _consentSubmitted = '''
{
  "data": {
    "consent_receipt": "7195fb8c",
    "consent_request": "068pkeibfm",
    "status": "Approved"
  },
  "status": "success"
}
''';

const String _created = '''
{
  "data": {"application_id": "APP-2026-00631"},
  "status": "success"
}
''';

const String _submitted = '''
{
  "data": null,
  "message": "Application submitted successfully",
  "status": "success"
}
''';

class _PdfPicker implements ConsentFormPicker {
  @override
  Future<ConsentFormFile?> pickPdf() async {
    return ConsentFormFile(
      name: 'file-sample_150kB.pdf',
      bytes: Uint8List.fromList(<int>[37, 80, 68, 70]),
    );
  }
}
