import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/farmers/presentation/add_beneficiary_page.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';

const String _planShot =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/plan-visit/single-form-style-after.png';

const String _modelShot =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/model-farmer-from-my-farmers-after.png';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Noto Sans', <String>[
    'assets/fonts/NotoSans-Regular.ttf',
    'assets/fonts/NotoSans-Medium.ttf',
    'assets/fonts/NotoSans-SemiBold.ttf',
    'assets/fonts/NotoSans-Bold.ttf',
  ]);
  await load('MaterialIcons', <String>['fonts/MaterialIcons-Regular.otf']);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('single plan visit form with the plot list open', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('style-shot'),
        child: ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            connectivityPortProvider.overrideWithValue(_Online()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                client: _Script(),
                baseUrl: 'https://example.test',
                credentials: AccountStore(database),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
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
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('plan-purpose')),
        matching: find.byType(TextFormField),
      ),
      'Visit the registered plot',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('plan-priority-reason')),
        matching: find.byType(TextFormField),
      ),
      'Testing phase',
    );
    await tester.pump();

    final Finder plot = find.byKey(
      const Key('plan-plot-8f943833-c3f7-417d-855e-5fd7221d50cd'),
    );
    await tester.ensureVisible(plot);
    await tester.tap(plot);
    await tester.pumpAndSettle();

    expect(find.text('Select a plot'), findsOneWidget);
    expect(find.text('25 ha · 20'), findsWidgets);
    expect(find.byIcon(Icons.check), findsWidgets);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await _shot(tester, _planShot);
  });

  testWidgets('my farmers opens add model farmer with the selection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 980);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(_account);

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('style-shot'),
        child: ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            connectivityPortProvider.overrideWithValue(_Online()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                client: _Script(extraFarmers: true),
                baseUrl: 'https://example.test',
                credentials: AccountStore(database),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const MyFarmersListPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('farmer-select-FR-9216058798')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('farmer-select-FR-1122334455')));
    await tester.pump();
    await tester.tap(find.text('Add to Model Farmers (2)'));
    await tester.pumpAndSettle();

    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
    expect(find.text('Add Model farmer'), findsOneWidget);
    expect(find.text('2 farmers selected'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    await _shot(tester, _modelShot);
  });
}

Future<void> _shot(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary = tester
        .renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('style-shot')),
        );
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final File file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(byteData!.buffer.asUint8List());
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
  _Script({this.extraFarmers = false});

  final bool extraFarmers;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.path.endsWith('/land_details')) {
      return _json(200, _landDetails);
    }
    if (request.url.path.endsWith('/beneficiary-segments')) {
      return _json(200, _segments);
    }
    return _json(200, extraFarmers ? _threeFarmers : _farmers);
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

const Map<String, Object?> _threeFarmers = <String, Object?>{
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
      <String, Object?>{
        'farmer_id': 'b7c1d2e3-4455-6677-8899-aabbccddeeff',
        'farmer_name': 'ttt ttt tttt',
        'kebele': 'Adidaero',
        'phone': '0911000000',
        'reg_id': 'FR-1122334455',
        'region': 'Tigray',
        'zone': 'Semen Mirab',
        'woreda': 'Laelay Adiyabo',
        'total_land_hectares': 1,
      },
      <String, Object?>{
        'farmer_id': 'c8d2e3f4-5566-7788-99aa-bbccddeeff00',
        'farmer_name': 'Other Farmer',
        'kebele': 'Adidaero',
        'phone': '0912000000',
        'reg_id': 'FR-9988776655',
        'region': 'Tigray',
        'zone': 'Semen Mirab',
        'woreda': 'Laelay Adiyabo',
        'total_land_hectares': 2,
      },
    ],
    'total': 3,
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
      'eligibility_criteria': 'Farmer must be registered in the kebele.',
    },
  ],
};
