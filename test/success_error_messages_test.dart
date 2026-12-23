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
import 'package:open_agri_net/core/widgets/app_success_page.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/farmers/presentation/add_beneficiary_page.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';

const String _successShot =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/success-screen-after.png';

const String _errorShot =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/error-alert-after.png';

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

  testWidgets('a success action opens the success screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openAddFromMyFarmers(tester, failAdd: false);
    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.text('All farmers'), findsNothing);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Farmer must be registered in the kebele.'));
    await tester.pump();
    await tester.tap(find.text('Confirm and add'));
    await tester.pumpAndSettle();

    expect(find.byType(AppSuccessPage), findsOneWidget);
    expect(find.text('Model farmer added'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await _shot(tester, _successShot);
  });

  testWidgets('an API error shows the centered alert with OK and no snackbar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openAddFromMyFarmers(tester, failAdd: true);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.text('All farmers'), findsNothing);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Farmer must be registered in the kebele.'));
    await tester.pump();
    await tester.tap(find.text('Confirm and add'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app-error-alert')), findsOneWidget);
    expect(
      find.text('Farmer is not eligible for this package.'),
      findsOneWidget,
    );
    expect(find.text('OK'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(AppSuccessPage), findsNothing);
    await _shot(tester, _errorShot);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-error-alert')), findsNothing);
    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
  });
}

Future<void> _openAddFromMyFarmers(
  WidgetTester tester, {
  required bool failAdd,
}) async {
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(_account);
  final _Script script = _Script(failAdd: failAdd);

  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('style-shot'),
      child: ProviderScope(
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
  await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
  await tester.pump();
  await tester.tap(find.text('Add to Model Farmers (1)'));
  await tester.pumpAndSettle();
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

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  _Script({required this.failAdd});

  final bool failAdd;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    if (failAdd &&
        request.method == 'POST' &&
        path.endsWith('/farmer-beneficiaries')) {
      return _json(422, <String, Object?>{
        'status': 'error',
        'message': 'Farmer is not eligible for this package.',
      });
    }
    final Object body = path.endsWith('/beneficiary-segments')
        ? _segments
        : path.endsWith('/get_master_data')
        ? _modelMaster(request)
        : request.method == 'POST' && path.endsWith('/farmer-beneficiaries')
        ? <String, Object?>{
            'status': 'success',
            'message': '1 farmer beneficiary created.',
            'data': <String, Object?>{
              'created': <Object>['FR-763298575803'],
              'skipped': <Object>[],
            },
          }
        : request.method == 'POST' && path.endsWith('/da-agents')
        ? _daAgents
        : path.endsWith('/profile')
        ? _profile
        : path.endsWith('/me')
        ? _me
        : _farmers;
    return _json(200, body);
  }
}

http.StreamedResponse _json(int status, Object body) {
  return http.StreamedResponse(
    Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
    status,
    headers: const <String, String>{'content-type': 'application/json'},
  );
}

Map<String, Object?> _modelMaster(http.BaseRequest request) {
  final String field = request.url.queryParameters['field_name'] ?? '';
  final String parent = request.url.queryParameters['parent'] ?? '';
  if (field == 'region') {
    return _masterRows(<Map<String, Object?>>[
      <String, Object?>{
        'code': 'ET01',
        'field_name': 'region',
        'id': 'ET01',
        'name': 'Tigray',
        'parent': 'ET',
      },
    ]);
  }
  if (field == 'zone') {
    return _masterRows(<Map<String, Object?>>[
      <String, Object?>{
        'code': 'ET0101',
        'field_name': 'zone',
        'id': 'ET0101',
        'name': 'North Western',
        'parent': 'ET01',
      },
    ]);
  }
  if (field == 'woreda' && parent == 'ET0101') {
    return _masterRows(<Map<String, Object?>>[
      <String, Object?>{
        'code': 'ET010108',
        'field_name': 'woreda',
        'id': 'ET010108',
        'name': 'Shire Endaslasie town',
        'parent': 'ET0101',
      },
    ]);
  }
  if (field == 'kebele') {
    return _masterRows(<Map<String, Object?>>[
      <String, Object?>{
        'code': 'ET01010805',
        'field_name': 'kebele',
        'id': 'ET01010805',
        'name': 'Lekatit',
        'parent': 'ET010108',
      },
    ]);
  }
  return _masterRows(const <Map<String, Object?>>[]);
}

Map<String, Object?> _masterRows(List<Map<String, Object?>> rows) {
  return <String, Object?>{
    'status': 'success',
    'message': 'Success',
    'data': rows,
  };
}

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

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmers': <Object>[
      <String, Object?>{
        'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
        'farmer_name': 'Genet Bekele Mulugeta',
        'kebele': 'Lekatit',
        'phone': '+251977961714',
        'reg_id': 'FR-763298575803',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
        'zone': 'North Western',
        'total_land_hectares': 2,
      },
      <String, Object?>{
        'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
        'farmer_name': 'Zewditu Bekele Mulugetaa',
        'kebele': 'Lekatit',
        'phone': '+251979661022',
        'reg_id': 'FR-297590870792',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
        'zone': 'North Western',
      },
    ],
    'total': 2,
  },
};

const Map<String, Object?> _profile = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
    'name': 'Genet Bekele Mulugeta',
    'reg_id': 'FR-763298575803',
    'kebele': 'ET01010805',
    'woreda': 'Shire Endaslasie town',
    'region': 'Tigray',
    'zone': 'North Western',
  },
};

const Map<String, Object?> _me = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'region': <String, Object?>{'id': 'ET01', 'name': 'Tigray'},
    'zone': <String, Object?>{'id': 'ET0101', 'name': 'North Western'},
    'woreda': <String, Object?>{
      'id': 'ET010108',
      'name': 'Shire Endaslasie town',
    },
    'kebele': <String, Object?>{'id': 'ET01010805', 'name': 'Lekatit'},
    'user': <String, Object?>{
      'name': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
    },
  },
};

const Map<String, Object?> _daAgents = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'da_id': 'DA-9627590932',
      'full_name': 'DA Agent',
      'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
      'region': 'Tigray',
      'woreda': 'Shire Endaslasie town',
      'zone': 'North Western',
      'kebele': 'Lekatit',
    },
  ],
};
