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
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';

void main() {
  testWidgets('model farmer button opens the add page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);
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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('farmer-select-FR-9216058798')));
    await tester.pump();
    await tester.tap(find.text('Add to Model Farmers (1)'));
    await tester.pumpAndSettle();

    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
    expect(find.text('Add Model farmer'), findsOneWidget);
    expect(find.text('Add to Model Farmers'), findsNothing);
    expect(find.text('Farmer QA Test'), findsWidgets);
    expect(find.text('All farmers'), findsNothing);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a single visit POST includes the four location codes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);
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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PlanVisitPage(
            loadFarmers: true,
            selectedFarmers: <RegistryFarmer>[_qa],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('plan-purpose')),
        matching: find.byType(TextFormField),
      ),
      'Record the crop split',
    );
    await tester.pump();
    final Finder submit = find.byKey(const Key('plan-visit-submit'));
    await tester.scrollUntilVisible(
      submit,
      280,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('plan-visit-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(script.posts, hasLength(1));
    final Map<String, Object?> body =
        jsonDecode(script.posts.single.body) as Map<String, Object?>;
    expect(body['region_code'], 'ET01');
    expect(body['zone_code'], 'ET0101');
    expect(body['woreda_code'], 'ET010112');
    expect(body['kebele_code'], '10102101001');
    expect(body['plot_ref'], '5d96cfb9-a466-4789-9e6e-372bad66138c');
    expect(body['plot_name'], '25 ha · 20');
    expect(body['farmer_id'], 'FR-9216058798');
    expect(find.text('Visit Planned'), findsOneWidget);
    expect(find.textContaining('DA-VIS-2026-0000911'), findsOneWidget);
    expect(find.textContaining('Farmer QA Test'), findsWidgets);
    expect(find.textContaining('Crop Survey'), findsWidgets);
  });
}

const LocalAccount _account = LocalAccount(
  email: 'da@example.com',
  fullName: 'DA Agent',
  phone: '',
  passwordHash: 'hash',
  token: 'token',
  pending: false,
  serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
);

const RegistryFarmer _qa = RegistryFarmer(
  farmerId: '8f943833-c3f7-417d-855e-5fd7221d50cd',
  name: 'Farmer QA Test',
  regId: 'FR-9216058798',
  kebele: 'Adidaero',
  woreda: 'Laelay Adiyabo',
  region: 'Tigray',
  zone: 'Semen Mirab',
  phone: '0916547856',
  landHectares: 25,
);

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  final List<http.Request> posts = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request is http.Request && request.method == 'POST') {
      posts.add(request);
    }
    if (request.url.path.endsWith('/visits') && request.method == 'POST') {
      return _json(200, <String, Object?>{
        'status': 'success',
        'message': 'Visit planned',
        'data': <String, Object?>{'name': 'DA-VIS-2026-0000911'},
      });
    }
    if (request.url.path.endsWith('/land_details')) {
      return _json(200, _landDetails);
    }
    if (request.url.path.endsWith('/beneficiary-segments')) {
      return _json(200, _segments);
    }
    return _json(200, _farmers);
  }
}

http.StreamedResponse _json(int status, Map<String, Object?> body) {
  return http.StreamedResponse(
    Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
    status,
    headers: const <String, String>{'content-type': 'application/json'},
  );
}

const Map<String, Object?> _landDetails = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'is_list': false,
      'records': <Object>[
        <String, Object?>{
          'fields': <Object>[
            <String, Object?>{
              'field_name': 'functional_record_id',
              'value': 'FR-9216058798',
            },
            <String, Object?>{
              'field_name': 'record_name',
              'value': 'Farmer QA Test',
            },
            <String, Object?>{'field_name': 'kebele_name', 'value': 'Adidaero'},
            <String, Object?>{'field_name': 'total_land_area', 'value': 25.0},
            <String, Object?>{
              'field_name': 'primary_phone_number',
              'value': '0916547856',
            },
            <String, Object?>{
              'field_name': 'region',
              'value': 'Tigray',
              'value_id': 'ET01',
            },
            <String, Object?>{
              'field_name': 'zone',
              'value': 'Semen Mirab',
              'value_id': 'ET0101',
            },
            <String, Object?>{
              'field_name': 'woreda',
              'value': 'Laelay Adiyabo',
              'value_id': 'ET010112',
            },
            <String, Object?>{
              'field_name': 'kebele',
              'value': 'Adidaero',
              'value_id': '10102101001',
            },
          ],
        },
      ],
    },
    <String, Object?>{
      'is_list': true,
      'records': <Object>[
        <String, Object?>{
          'internal_record_id': '5d96cfb9-a466-4789-9e6e-372bad66138c',
          'record_name': '25 Hectare, 20',
          'land_size': 25.0,
          'area_in_hectare': 25.0,
          'unit': 'HECTARE',
          'current_land_use': '20',
          'latitude': null,
          'longitude': null,
        },
      ],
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
        'kebele': 'Adidaero',
        'phone': '0916547856',
        'reg_id': 'FR-9216058798',
        'region': 'Tigray',
        'zone': 'Semen Mirab',
        'woreda': 'Laelay Adiyabo',
        'total_land_hectares': 25,
      },
    ],
    'total': 1,
  },
};

const Map<String, Object?> _segments = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'farmer_beneficiary_count': 0,
      'name': 'BS-00001',
      'short_desc': 'Short Desc of Package',
      'title': 'Package 1',
    },
  ],
};
