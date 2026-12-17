import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_services_page.dart';

void main() {
  testWidgets('services lists credit applications and opens a view', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FarmerServicesPage(
            name: 'Selamawit Dawitn Tadesse',
            farmerId: 'FR-906129387150',
            place: 'Adama woreda, Oromia',
            phone: '+251 91 234 5678',
            email: 'almaz.wolde@moa.gov.et',
            woreda: 'Adama',
            kebele: 'Boku',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamawit Dawitn Tadesse'), findsOneWidget);
    expect(find.text('FR-906129387150'), findsWidgets);
    expect(find.text('Credit applications'), findsOneWidget);
    expect(find.text('3 for FR-906129387150'), findsOneWidget);
    expect(find.text('APP-2026-0001'), findsOneWidget);
    expect(find.text('Document verification'), findsOneWidget);
    expect(find.text('Disbursement'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('+ New Credit Application'), findsOneWidget);

    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();

    expect(find.text('APPLICATION APP-2026-0001'), findsOneWidget);
    expect(find.text('Selamawit Dawitn Tadesse'), findsOneWidget);
    expect(find.text('MORE DETAILS'), findsOneWidget);
    expect(find.text('+251 91 234 5678'), findsOneWidget);
    expect(find.text('Teff'), findsOneWidget);
    expect(find.text('Lead credit information'), findsOneWidget);
    expect(find.text('2 for FR-906129387150'), findsOneWidget);
    expect(find.text('CL-000311'), findsOneWidget);
    expect(find.text('Fertilizer and improved teff seed'), findsOneWidget);
    expect(find.text('CL-000312'), findsOneWidget);
  });
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
