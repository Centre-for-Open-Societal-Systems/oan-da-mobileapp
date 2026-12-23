import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/farmers/presentation/add_beneficiary_page.dart';

const String _unchecked =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/model-farmer-eligibility/unchecked-after.png';
const String _checked =
    '/Users/harpreetkaur/Library/Application Support/Cursor/AgentStores/cursor_agent_stores/bc-22a9def5-ca55-4f7e-a11f-022ec67db933/files/media/model-farmer-eligibility/checked-after.png';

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

void main() {
  setUpAll(_loadFonts);

  testWidgets('capture eligibility unchecked and checked', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('style-shot'),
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
          home: const ConfirmModelFarmerEligibilityPage(
            farmers: <RegistryFarmer>[
              RegistryFarmer(
                farmerId: '8f943833-c3f7-417d-855e-5fd7221d50cd',
                name: 'Farmer QA Test',
                regId: 'FR-9216058798',
                kebele: 'Adidaero',
                woreda: 'Laelay Adiyabo',
                region: 'Tigray',
                phone: '0916547856',
              ),
            ],
            packageName: 'Livestock Health Improvement',
            criteria:
                'Provides proper food and clean drinking water to livestock.\n'
                'Cooperates with veterinary field visits.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Confirm and add'), findsOneWidget);
    expect(find.text('Not eligible'), findsNothing);
    await _shot(tester, _unchecked);

    await tester.tap(find.byKey(const Key('eligibility-criterion-0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('eligibility-criterion-1')));
    await tester.pumpAndSettle();
    await _shot(tester, _checked);
  });
}
