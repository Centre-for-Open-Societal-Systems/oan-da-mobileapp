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
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_list_page.dart';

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

  testWidgets(
    'plan visit from Visits has no Gathering option, My farmers still offers it',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      await AccountStore(database).save(_account);

      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('plan-visit-path-shot'),
          child: _app(database: database, home: const VisitListPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Plan visit'));
      await tester.pumpAndSettle();

      expect(find.byType(PlanVisitPage), findsOneWidget);
      expect(find.text('Plan visit'), findsWidgets);
      expect(find.text('Gathering (upto 20)'), findsNothing);
      expect(find.text('Plan a visit (upto 5)'), findsNothing);
      expect(find.text('Plan a gathering'), findsNothing);
      expect(find.text('Plan visit / gathering'), findsNothing);

      await _shot(tester, 'visits-only-after.png');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('plan-visit-path-shot'),
          child: _app(database: database, home: const MyFarmersListPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My farmers'), findsOneWidget);
      await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
      await tester.pump();
      await tester.tap(find.text('Plan a visit / gathering (1)'));
      await tester.pumpAndSettle();

      expect(find.byType(PlanVisitPage), findsOneWidget);
      expect(find.text('Plan visit / gathering'), findsOneWidget);
      expect(find.text('Gathering (upto 20)'), findsOneWidget);
      expect(find.text('Plan a visit (upto 5)'), findsOneWidget);

      await tester.tap(find.text('Gathering (upto 20)'));
      await tester.pumpAndSettle();

      expect(find.text('Plan a gathering'), findsOneWidget);
      expect(find.text('INVITED FARMERS*'), findsOneWidget);
      expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
      expect(find.text('TITLE*'), findsOneWidget);
      expect(find.text('PURPOSE/OBJECTIVE'), findsOneWidget);
      expect(find.text('VENUE*'), findsOneWidget);
      expect(find.text('Plan gathering'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('xxx'), findsNothing);
      expect(find.text('Enter a gathering title'), findsOneWidget);
      expect(find.text('Enter the venue'), findsOneWidget);

      await _shot(tester, 'gathering-form-after.png');
    },
  );
}

Widget _app({required AppDatabase database, required Widget home}) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      connectivityPortProvider.overrideWithValue(_Online()),
      apiClientProvider.overrideWithValue(
        ApiClient(
          client: _PathScript(),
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
      home: home,
    ),
  );
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary = tester
        .renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('plan-visit-path-shot')),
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
);

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _PathScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    final Object body = path.contains('/visits')
        ? _visits
        : path.contains('/farmers')
        ? _farmers
        : <String, Object?>{'status': 'success', 'data': <Object>[]};
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _visits = <String, Object?>{
  'status': 'success',
  'data': <Object?>[],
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
        'total_land_hectares': 2,
      },
    ],
    'total': 1,
  },
};
