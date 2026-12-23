import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/farmers/presentation/add_beneficiary_page.dart';

const String _criteria =
    'Provides proper food and clean drinking water to livestock.\n'
    'Cooperates with veterinary field visits.';

const LocalAccount _account = LocalAccount(
  email: 'da@example.com',
  fullName: 'DA Agent',
  phone: '',
  passwordHash: 'hash',
  token: 'token',
  pending: false,
);

void main() {
  testWidgets(
    'eligibility stays disabled until every criterion is ticked, then posts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      await AccountStore(database).save(_account);
      final _EligibilityScript script = _EligibilityScript();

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
            locale: Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: AddBeneficiaryPage(
              initialFarmers: <RegistryFarmer>[
                RegistryFarmer(
                  farmerId: '8f943833-c3f7-417d-855e-5fd7221d50cd',
                  name: 'Farmer QA Test',
                  regId: 'FR-9216058798',
                  kebele: '10102101001',
                  woreda: 'ET010112',
                  region: 'ET01',
                  zone: 'ET0101',
                  phone: '0916547856',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byType(ConfirmModelFarmerEligibilityPage), findsOneWidget);
      expect(find.text('Confirm eligibility'), findsOneWidget);
      expect(
        find.text('Livestock Health Improvement · Farmer 1 of 1'),
        findsOneWidget,
      );
      expect(find.text('Farmer QA Test'), findsOneWidget);
      expect(find.text('FR-9216058798'), findsOneWidget);
      expect(
        find.text('Tick each criterion this farmer meets:'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Provides proper food and clean drinking water to livestock.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Cooperates with veterinary field visits.'),
        findsOneWidget,
      );
      expect(find.text('Not eligible'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm and add'), findsOneWidget);
      expect(
        script.requests.any(
          (http.Request request) =>
              request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries'),
        ),
        isFalse,
      );

      await tester.tap(find.text('Confirm and add'));
      await tester.pump();
      expect(find.byType(ConfirmModelFarmerEligibilityPage), findsOneWidget);
      expect(
        script.requests.any(
          (http.Request request) =>
              request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries'),
        ),
        isFalse,
      );

      await tester.tap(find.byKey(const Key('eligibility-criterion-0')));
      await tester.pump();
      await tester.tap(find.text('Confirm and add'));
      await tester.pump();
      expect(find.byType(ConfirmModelFarmerEligibilityPage), findsOneWidget);
      expect(
        script.requests.any(
          (http.Request request) =>
              request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries'),
        ),
        isFalse,
      );

      await tester.tap(find.byKey(const Key('eligibility-criterion-1')));
      await tester.pump();
      await tester.tap(find.text('Confirm and add'));
      await tester.pumpAndSettle();

      final http.Request post = script.requests.singleWhere(
        (http.Request request) =>
            request.method == 'POST' &&
            request.url.path.endsWith('/farmer-beneficiaries'),
      );
      expect(post.url.path, '/v1/da-services/farmer-beneficiaries');
      final Map<String, Object?> body =
          jsonDecode(post.body) as Map<String, Object?>;
      expect(body['farmers'], <Object>[
        <String, Object?>{
          'farmer_id': 'FR-9216058798',
          'farmer_name': 'Farmer QA Test',
          'confirmed_criteria': _criteria,
        },
      ]);
      expect(body['beneficiary_segment'], 'BS-00010');
      expect(body['region'], 'ET01');
      expect(body['zone'], 'ET0101');
      expect(body['woreda'], 'ET010112');
      expect(body['kebele'], '10102101001');
    },
  );

  testWidgets('cancel leaves the add form without posting', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);
    final _EligibilityScript script = _EligibilityScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AddBeneficiaryPage(
            initialFarmers: <RegistryFarmer>[
              RegistryFarmer(
                farmerId: '8f943833-c3f7-417d-855e-5fd7221d50cd',
                name: 'Farmer QA Test',
                regId: 'FR-9216058798',
                kebele: '10102101001',
                woreda: 'ET010112',
                region: 'ET01',
                zone: 'ET0101',
                phone: '0916547856',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
    expect(find.byType(ConfirmModelFarmerEligibilityPage), findsNothing);
    expect(
      script.requests.any(
        (http.Request request) =>
            request.method == 'POST' &&
            request.url.path.endsWith('/farmer-beneficiaries'),
      ),
      isFalse,
    );
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _EligibilityScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final Object body = sent.url.path.endsWith('/beneficiary-segments')
        ? _segments
        : sent.method == 'POST' &&
              sent.url.path.endsWith('/farmer-beneficiaries')
        ? <String, Object?>{
            'status': 'success',
            'message':
                '1 farmer beneficiaries created, 0 already in the segment.',
            'data': <String, Object?>{
              'created': <Object>['FR-9216058798'],
              'skipped': <Object>[],
            },
          }
        : sent.url.path.endsWith('/farmers')
        ? _farmers
        : <String, Object?>{'status': 'success', 'data': <Object>[]};
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _segments = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'farmer_beneficiary_count': 0,
      'name': 'BS-00010',
      'short_desc': 'Livestock package',
      'title': 'Livestock Health Improvement',
      'eligibility_criteria': _criteria,
    },
  ],
};

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmers': <Object>[
      <String, Object?>{
        'farmer_id': '8f943833-c3f7-417d-855e-5fd7221d50cd',
        'farmer_name': 'Farmer QA Test',
        'kebele': '10102101001',
        'phone': '0916547856',
        'reg_id': 'FR-9216058798',
        'region': 'ET01',
        'zone': 'ET0101',
        'woreda': 'ET010112',
      },
    ],
    'total': 1,
  },
};
