import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/auth/presentation/session_expired_dialog.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_services_page.dart';

void main() {
  test('credit parsers read the nested data envelope', () {
    final DaCreditApplicationPage page = creditApplicationsFromResponse(
      _listBody,
    );
    expect(page.hasNext, isFalse);
    expect(page.items.single.applicationId, 'APP-2026-00349');
    expect(page.items.single.leadId, 'LD-0345');
    expect(page.items.single.product, 'Livestock Loan');
    expect(page.items.single.bank, 'PB-0090');
    expect(page.items.single.applicant, 'Abdi Tolera');
    expect(creditAmountLabel(page.items.single.loanAmount), 'ETB 78,000');

    final DaCreditProfile? profile = creditProfileFromResponse(_profileBody);
    expect(profile?.woreda, "Ada'a");
    expect(profile?.kebele, 'Dhankaka');
    expect(profile?.stageId, 'submitted-642419');
    expect(profile?.supportingDocuments, isEmpty);

    final List<DaLeadCredit> leads = leadCreditsFromResponse(_leadBody);
    expect(leads.single.id, 'LCR-2026-00348');
    expect(
      leads.single.purpose,
      'Fattening of 10 Arsi oxen for the Easter market',
    );
    expect(
      creditWhenLabel(leads.single.createdAt, leads.single.createdBy),
      '31 Oct 2026, 04:41 · tigistalemayehu21@gmail.com',
    );
  });

  // Restore this test when credit applications are loaded again.
  testWidgets('services loads applications then profile and lead credit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Suresh Saheb',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _Script script = _Script();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FarmerServicesPage(
            name: 'Abdi Tolera',
            farmerId: 'FR-459940330417',
            place: "Dhankaka, Ada'a",
            phone: '',
            email: '',
            woreda: '',
            kebele: '',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('APP-2026-00349'), findsOneWidget);
    expect(find.text('Livestock Loan'), findsOneWidget);
    expect(find.text('ETB 78,000'), findsOneWidget);
    expect(find.text('PB-0090'), findsOneWidget);
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('1 for FR-459940330417'), findsOneWidget);
    expect(script.paths, <String>[
      '/v1/da-services/farmers/FR-459940330417/credit-applications',
    ]);

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();

    expect(find.text('APPLICATION APP-2026-00349'), findsOneWidget);
    expect(find.text('Abdi Tolera'), findsWidgets);
    expect(find.text("Ada'a"), findsOneWidget);
    expect(find.text('Dhankaka'), findsOneWidget);
    expect(find.text('LCR-2026-00348'), findsOneWidget);
    expect(
      find.text('Fattening of 10 Arsi oxen for the Easter market'),
      findsOneWidget,
    );
    expect(
      find.text('31 Oct 2026, 04:41 · tigistalemayehu21@gmail.com'),
      findsOneWidget,
    );
    expect(script.paths, <String>[
      '/v1/da-services/farmers/FR-459940330417/credit-applications',
      '/v1/da-services/farmers/FR-459940330417/credit-applications/APP-2026-00349/full-profile',
      '/v1/da-services/farmers/FR-459940330417/leads/LD-0345/credit-info',
    ]);
  }, skip: true);
  testWidgets(
    'services opens without requesting credit applications and keeps the session',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      await AccountStore(database).save(
        const LocalAccount(
          email: 'da@example.com',
          fullName: 'Suresh Saheb',
          phone: '',
          passwordHash: 'hash',
          token: 'token',
          pending: false,
        ),
      );
      final _Script script = _Script()..unauthorized = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            connectivityPortProvider.overrideWithValue(_Online()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                client: script,
                baseUrl: 'https://example.test',
                credentials: AccountStore(database),
              ),
            ),
          ],
          child: MaterialApp(
            navigatorKey: SessionPrompt.navigatorKey,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const FarmerServicesPage(
              name: 'Abdi Tolera',
              farmerId: 'FR-459940330417',
              place: "Dhankaka, Ada'a",
              phone: '',
              email: '',
              woreda: '',
              kebele: '',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(script.paths, isEmpty);
      expect(
        find.text('No credit applications for this farmer yet'),
        findsOneWidget,
      );
      expect(find.byType(SessionExpiredDialog), findsNothing);
      expect((await AccountStore(database).read())?.token, 'token');
    },
  );
}

const Map<String, Object?> _listBody = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'status': 'success',
    'data': <Object>[
      <String, Object?>{
        'application_id': 'APP-2026-00349',
        'lead_id': 'LD-0345',
        'farmer_id': 'FR-459940330417',
        'status': 'Submitted',
        'stage_label': 'Submitted',
        'loan_amount': 78000.0,
        'bank': 'PB-0090',
        'loan_product_name': 'Livestock Loan',
        'first_name': 'Abdi',
        'last_name': 'Tolera',
      },
    ],
    'pagination': <String, Object?>{'has_next': false},
  },
};

const Map<String, Object?> _profileBody = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'status': 'success',
    'data': <String, Object?>{
      'application_id': 'APP-2026-00349',
      'farmer_id': 'FR-459940330417',
      'status': 'Submitted',
      'stage_id': 'submitted-642419',
      'loan_amount': 78000.0,
      'first_name': 'Abdi',
      'last_name': 'Tolera',
      'woreda': "Ada'a",
      'kebele': 'Dhankaka',
      'farmer_data': <String, Object?>{},
      'supporting_documents': <Object>[],
    },
  },
};

const Map<String, Object?> _leadBody = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'status': 'success',
    'data': <Object>[
      <String, Object?>{
        'name': 'LCR-2026-00348',
        'loan_amount': 78000.0,
        'loan_type': 'Livestock Loan',
        'purpose_message': 'Fattening of 10 Arsi oxen for the Easter market',
        'created_by': 'tigistalemayehu21@gmail.com',
        'creation': '2026-10-31 04:41:00',
      },
    ],
  },
};

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  final List<String> paths = <String>[];
  bool unauthorized = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    paths.add(path);
    if (unauthorized) {
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'code': 'AUTHENTICATION_ERROR',
              'message': 'A2C authentication failed. Sign in again.',
            }),
          ),
        ),
        401,
        headers: <String, String>{'content-type': 'application/json'},
      );
    }
    final Object body = path.endsWith('/credit-info')
        ? _leadBody
        : path.endsWith('/full-profile')
        ? _profileBody
        : _listBody;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: <String, String>{'content-type': 'application/json'},
    );
  }
}
