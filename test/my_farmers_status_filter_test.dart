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

const String _screenshotPath =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/my-farmers-status-filter-after.png';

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
  testWidgets('my farmers status filter applies Active, Inactive, and Reset', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _loadFonts();

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _StatusScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: RepaintBoundary(
          key: const Key('my-farmers-filter-shot'),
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

    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Advanced Filters'), findsOneWidget);
    expect(find.text('All Status'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);
    expect(find.text('Apply Filters'), findsOneWidget);

    await tester.tap(find.byKey(const Key('my-farmer-status-dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('Search status...'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('Inactive'), findsWidgets);
    final Rect panel = tester.getRect(
      find.byKey(const Key('my-farmer-status-panel')),
    );
    final Rect active = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('my-farmer-status-panel')),
        matching: find.text('Active'),
      ),
    );
    final Rect inactive = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('my-farmer-status-panel')),
        matching: find.text('Inactive'),
      ),
    );
    expect(panel.contains(active.center), isTrue);
    expect(panel.contains(inactive.center), isTrue);

    await tester.enterText(find.byType(TextField).last, 'inact');
    await tester.pump();
    expect(find.text('Inactive'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const Key('my-farmer-filter-sheet')),
        matching: find.text('Active'),
      ),
      findsNothing,
    );
    await tester.enterText(find.byType(TextField).last, '');
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      final RenderRepaintBoundary boundary = tester
          .renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('my-farmers-filter-shot')),
          );
      final ui.Image image = await boundary.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory(
        '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media',
      ).create(recursive: true);
      await File(_screenshotPath).writeAsBytes(byteData!.buffer.asUint8List());
    });

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('my-farmer-filter-sheet')),
        matching: find.text('Inactive'),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Advanced Filters'), findsNothing);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('my-farmer-status-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('my-farmer-filter-sheet')),
        matching: find.text('Active'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsNothing);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('my-farmer-status-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byKey(const Key('my-farmer-filter-sheet')),
            matching: find.text('Active'),
          )
          .last,
    );
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('my-farmer-filter-sheet')),
        matching: find.text('Inactive'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Genet Bekele Mulugeta'), findsNothing);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _StatusScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_farmers))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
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
        'status': 'Active',
      },
      <String, Object?>{
        'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
        'farmer_name': 'Zewditu Bekele Mulugetaa',
        'kebele': 'Lekatit',
        'phone': '+251979661022',
        'reg_id': 'FR-297590870792',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
        'status': 'Inactive',
      },
    ],
    'total': 2,
  },
};
