import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import 'package:open_agri_net/features/visits/presentation/visit_list_page.dart';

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

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _VisitListScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_visitList))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _visitList = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'farmer_id': 'FR-670527974506',
      'farmer_name': 'Abdulahi Shukri Zakir',
      'name': 'DA-VIS-2026-0000577',
      'physical_status': 'Missed',
      'is_missed': 0,
      'completed_at': null,
      'ui_status': 'Planned',
      'scheduled_at': '2026-11-30 09:00:00',
    },
    <String, Object?>{
      'farmer_id': 'FR-980574031704',
      'farmer_name': 'Kedija Jemal Redwan',
      'name': 'DA-VIS-2026-0000578',
      'physical_status': 'Physical Visit Complete',
      'is_missed': 0,
      'completed_at': '2026-11-30 10:15:00',
      'ui_status': 'Planned',
      'scheduled_at': '2026-11-30 09:00:00',
    },
  ],
};

void main() {
  test('visits parse physical_status when is_missed is 0', () {
    final List<DaVisit> visits = visitsFromResponse(
      Map<String, Object?>.from(_visitList),
    );
    expect(visits, hasLength(2));
    expect(visits.first.physicalStatus, 'Missed');
    expect(visits[1].physicalStatus, 'Physical Visit Complete');
  });

  testWidgets('visits list shows physical_status even when is_missed is 0', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _loadFonts();

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _VisitListScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RepaintBoundary(
            key: Key('visit-list-shot'),
            child: VisitListPage(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('Physical Visit Complete'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);

    const String screenshotPath =
        '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/visits-physical-status-after.png';
    await tester.runAsync(() async {
      final RenderRepaintBoundary boundary = tester
          .renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('visit-list-shot')),
          );
      final ui.Image image = await boundary.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory(
        '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media',
      ).create(recursive: true);
      await File(screenshotPath).writeAsBytes(byteData!.buffer.asUint8List());
    });
  });
}
