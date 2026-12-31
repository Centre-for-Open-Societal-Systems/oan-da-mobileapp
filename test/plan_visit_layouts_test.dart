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
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';

const String _mediaDir =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/plan-visit';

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

  testWidgets('plan visit stays disabled with no farmer selected', (
    WidgetTester tester,
  ) async {
    await _pumpFarmers(tester);
    expect(find.text('Plan a visit / gathering'), findsOneWidget);
    await tester.tap(find.byKey(const Key('farmer-plan-visit')));
    await tester.pumpAndSettle();
    expect(find.byType(PlanVisitPage), findsNothing);
    await _shot(tester, 'disabled-button-after.png');
  });

  testWidgets('farmers are chosen in the multi-select farmer picker', (
    WidgetTester tester,
  ) async {
    await _pumpPlan(tester, farmers: <RegistryFarmer>[]);
    expect(find.text(_genet.name), findsNothing);

    await tester.tap(find.byKey(const Key('plan-farmer-picker')));
    await tester.pumpAndSettle();
    expect(find.text('Select all'), findsOneWidget);
    expect(find.text('Clear all'), findsOneWidget);
    await tester.tap(find.text(_genet.name));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text(_genet.name), findsNothing);

    await tester.tap(find.byKey(const Key('plan-farmer-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_genet.name));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text(_genet.name), findsOneWidget);
    expect(find.byKey(const Key('plan-purpose')), findsOneWidget);

    await tester.tap(find.byKey(const Key('plan-farmer-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select all'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(
      find.text('2 of 5 selected · You can select up to 5 farmers'),
      findsOneWidget,
    );
  });

  testWidgets('one farmer uses the single visit layout', (
    WidgetTester tester,
  ) async {
    await _pumpPlan(tester, farmers: <RegistryFarmer>[_genet]);
    expect(find.text('LOCATION'), findsOneWidget);
    expect(find.text('PURPOSE / OBJECTIVE *'), findsOneWidget);
    expect(find.text('VISIT TYPE*'), findsOneWidget);
    expect(
      tester
          .widget<SingleChildScrollView>(
            find.byKey(const Key('plan-visit-types')),
          )
          .scrollDirection,
      Axis.horizontal,
    );
    expect(
      tester.getTopLeft(find.text('TIME*')).dy,
      greaterThan(tester.getBottomLeft(find.text('DATE*')).dy),
    );
    expect(
      tester.getTopLeft(find.text('DURATION')).dy,
      greaterThan(tester.getBottomLeft(find.text('TIME*')).dy),
    );
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    final TextField purpose = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('plan-purpose')),
        matching: find.byType(TextField),
      ),
    );
    expect(purpose.maxLines, greaterThan(1));
    expect(
      find.text(
        'The visit type below is the same for every farmer. Date, time, duration, purpose and location are set on each farmer above.',
      ),
      findsNothing,
    );
    expect(find.text('25 ha · 20'), findsWidgets);
    expect(find.text('—'), findsWidgets);
    await _shot(tester, 'single-form-after.png');
  });

  testWidgets('two farmers use the batch visit layout', (
    WidgetTester tester,
  ) async {
    await _pumpPlan(tester, farmers: <RegistryFarmer>[_genet, _zewditu]);
    expect(
      find.text(
        'The visit type below is the same for every farmer. Date, time, duration, purpose and location are set on each farmer above.',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(find.text('DATE*', skipOffstage: false), findsNWidgets(2));
    expect(
      find.byKey(Key('plan-purpose-${_genet.farmerId}'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('plan-purpose-${_zewditu.farmerId}'), skipOffstage: false),
      findsOneWidget,
    );
    await _shot(tester, 'batch-form-after.png');
  });

  testWidgets('a farmer with no plot can still be planned', (
    WidgetTester tester,
  ) async {
    final _PlanScript script = _PlanScript(
      noPlotIds: <String>{_zewditu.farmerId},
    );
    await _pumpPlan(
      tester,
      farmers: <RegistryFarmer>[_zewditu],
      script: script,
    );
    expect(find.text('No plots registered'), findsWidgets);
    expect(
      find.text(
        'This farmer has no registered plot, so a visit cannot be planned.',
      ),
      findsNothing,
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('plan-purpose')),
        matching: find.byType(TextFormField),
      ),
      'Record the crop split',
    );
    await tester.pump();
    await _scrollTo(tester, find.byKey(const Key('plan-visit-submit')));
    await tester.tap(find.byKey(const Key('plan-visit-submit')));
    await tester.pumpAndSettle();
    final List<http.Request> visits = script.posts
        .where((http.Request request) => request.url.path.endsWith('/visits'))
        .toList();
    expect(visits, hasLength(1));
    final Map<String, Object?> body =
        jsonDecode(visits.single.body) as Map<String, Object?>;
    expect(body['farmer_id'], 'FR-297590870792');
    expect(body['plot_ref'], '');
    expect(body['plot_name'], '');
    expect(find.text('Visit Planned'), findsOneWidget);
  });

  testWidgets('a plot without a size can still be planned', (
    WidgetTester tester,
  ) async {
    final _PlanScript script = _PlanScript(
      unsizedPlotIds: <String>{_genet.farmerId},
    );
    await _pumpPlan(tester, farmers: <RegistryFarmer>[_genet], script: script);
    expect(find.text('25 ha · 20'), findsNothing);
    expect(find.text('North field'), findsWidgets);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('plan-purpose')),
        matching: find.byType(TextFormField),
      ),
      'Record the crop split',
    );
    await tester.pump();
    await _scrollTo(tester, find.byKey(const Key('plan-visit-submit')));
    await tester.tap(find.byKey(const Key('plan-visit-submit')));
    await tester.pumpAndSettle();
    final List<http.Request> visits = script.posts
        .where((http.Request request) => request.url.path.endsWith('/visits'))
        .toList();
    expect(visits, hasLength(1));
    final Map<String, Object?> body =
        jsonDecode(visits.single.body) as Map<String, Object?>;
    expect(body['plot_ref'], 'plot-genet');
    expect(body['plot_name'], 'North field');
    expect(find.text('Visit Planned'), findsOneWidget);
  });

  testWidgets('a different visit type is allowed after a duplicate', (
    WidgetTester tester,
  ) async {
    final _PlanScript script = _PlanScript(duplicateCrop: true);
    await _pumpPlan(tester, farmers: <RegistryFarmer>[_genet], script: script);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('plan-purpose')),
        matching: find.byType(TextFormField),
      ),
      'Record the crop split',
    );
    await tester.pump();
    await _scrollTo(tester, find.byKey(const Key('plan-visit-submit')));
    await tester.tap(find.byKey(const Key('plan-visit-submit')));
    await tester.pumpAndSettle();
    expect(
      find.text('A Crop Survey visit is already planned for plot 25 ha · 20.'),
      findsOneWidget,
    );
    expect(find.text('Visit Planned'), findsNothing);

    await tester.tap(find.byKey(const Key('app-error-ok')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Livestock Survey'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Livestock Survey'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('plan-visit-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Visit Planned'), findsOneWidget);
    expect(script.posts, hasLength(2));
    final Map<String, Object?> first =
        jsonDecode(script.posts.first.body) as Map<String, Object?>;
    final Map<String, Object?> second =
        jsonDecode(script.posts.last.body) as Map<String, Object?>;
    expect(first['visit_type'], 'Crop Survey');
    expect(second['visit_type'], 'Livestock Survey');
    expect(first['farmer_id'], 'FR-763298575803');
    expect(second['plot_ref'], 'plot-genet');
    expect(
      script.paths.where((String path) => path.contains('/land_details')),
      isNotEmpty,
    );
    expect(
      script.paths,
      contains('/v1/da-services/farmers/${_genet.farmerId}/land_details'),
    );
  });
}

Future<void> _pumpFarmers(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(_account);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('plan-visit-shot'),
      child: ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _PlanScript(),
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
}

Future<void> _pumpPlan(
  WidgetTester tester, {
  required List<RegistryFarmer> farmers,
  _PlanScript? script,
}) async {
  tester.view.physicalSize = const Size(390, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(_account);
  final _PlanScript client = script ?? _PlanScript();
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('plan-visit-shot'),
      child: ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: client,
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
          home: PlanVisitPage(loadFarmers: true, selectedFarmers: farmers),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('plan-visit-list')),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(target, 280, scrollable: scrollable);
  await tester.pump();
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary = tester
        .renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('plan-visit-shot')),
        );
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(_mediaDir).create(recursive: true);
    await File('$_mediaDir/$name').writeAsBytes(byteData!.buffer.asUint8List());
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

const RegistryFarmer _genet = RegistryFarmer(
  farmerId: '441863fc-7a09-48a4-aaf5-c11a3c483871',
  name: 'Genet Bekele Mulugeta',
  regId: 'FR-763298575803',
  kebele: 'Lekatit',
  woreda: 'Shire Endaslasie town',
  region: 'Tigray',
  phone: '+251977961714',
  landHectares: 25,
);

const RegistryFarmer _zewditu = RegistryFarmer(
  farmerId: '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
  name: 'Zewditu Bekele Mulugetaa',
  regId: 'FR-297590870792',
  kebele: 'Lekatit',
  woreda: 'Shire Endaslasie town',
  region: 'Tigray',
  phone: '+251979661022',
);

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _PlanScript extends http.BaseClient {
  _PlanScript({
    this.noPlotIds = const <String>{},
    this.unsizedPlotIds = const <String>{},
    this.duplicateCrop = false,
  });

  final Set<String> noPlotIds;
  final Set<String> unsizedPlotIds;
  final bool duplicateCrop;
  final List<String> paths = <String>[];
  final List<http.Request> posts = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    if (request is http.Request && request.method == 'POST') {
      posts.add(request);
    }
    if (request.url.path.endsWith('/visits') && request.method == 'POST') {
      final Map<String, Object?> body =
          jsonDecode((request as http.Request).body) as Map<String, Object?>;
      if (duplicateCrop && body['visit_type'] == 'Crop Survey') {
        return _json(409, <String, Object?>{
          'status': 'error',
          'code': 'DUPLICATE_ENTRY',
          'message':
              'A Crop Survey visit is already planned for plot 25 ha · 20.',
        });
      }
      return _json(200, <String, Object?>{
        'status': 'success',
        'message': 'Visit planned',
        'data': <String, Object?>{'name': 'DA-VIS-1'},
      });
    }
    if (request.url.path.endsWith('/land_details')) {
      final String id =
          request.url.pathSegments[request.url.pathSegments.length - 2];
      return _json(
        200,
        _landDetails(
          id,
          plots: !noPlotIds.contains(id),
          sized: !unsizedPlotIds.contains(id),
        ),
      );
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

Map<String, Object?> _landDetails(
  String id, {
  required bool plots,
  bool sized = true,
}) {
  return <String, Object?>{
    'status': 'success',
    'data': <Object>[
      <String, Object?>{
        'is_list': false,
        'records': <Object>[
          <String, Object?>{
            'functional_record_id': id == _zewditu.farmerId
                ? _zewditu.regId
                : _genet.regId,
            'record_name': id == _zewditu.farmerId
                ? _zewditu.name
                : _genet.name,
            'kebele_name': 'Lekatit',
            'total_land_area': plots && sized ? 25.0 : 0,
            'total_plots': plots ? 1 : 0,
            'primary_phone_number': '0916547856',
            'region_code': 'ET01',
            'zone_code': 'ET0101',
            'woreda_code': 'ET010108',
            'kebele_code': 'ET01010805',
          },
        ],
      },
      <String, Object?>{
        'is_list': true,
        'records': plots
            ? <Object>[
                <String, Object?>{
                  'internal_record_id': id == _zewditu.farmerId
                      ? 'plot-zewditu'
                      : 'plot-genet',
                  'record_name': sized ? '25 Hectare, 20' : 'North field',
                  if (sized) 'land_size': 25.0,
                  if (sized) 'area_in_hectare': 25.0,
                  'unit': 'HECTARE',
                  if (sized) 'current_land_use': '20',
                  'latitude': null,
                  'longitude': null,
                },
              ]
            : <Object>[],
      },
    ],
  };
}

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
        'total_land_hectares': 25,
      },
      <String, Object?>{
        'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
        'farmer_name': 'Zewditu Bekele Mulugetaa',
        'kebele': 'Lekatit',
        'phone': '+251979661022',
        'reg_id': 'FR-297590870792',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
      },
    ],
    'total': 2,
  },
};
