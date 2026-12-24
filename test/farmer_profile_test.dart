import 'dart:convert';

import 'package:flutter/material.dart';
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
import 'package:open_agri_net/features/farmers/presentation/farmer_profile_page.dart';

void main() {
  testWidgets('beneficiary profile loads registry farmer data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _ProfileScript script = _ProfileScript();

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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FarmerProfilePage(
            farmer: RegistryFarmer(
              farmerId: '441863fc-7a09-48a4-aaf5-c11a3c483871',
              name: 'Genet Bekele Mulugeta',
              regId: 'FR-763298575803',
              kebele: 'Lekatit',
              woreda: 'Shire Endaslasie town',
              region: 'Tigray',
              phone: '+251977961714',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith(
          '/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/profile',
        ),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith('/farmers/FR-763298575803/plots'),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/farmers/FR-763298575803/visits') &&
            uri.queryParameters['limit'] == '50' &&
            uri.queryParameters['start'] == '0',
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/farmers/FR-763298575803/update-status'),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith('/farmers/FR-763298575803/livestock'),
      ),
      isTrue,
    );

    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Farmer profile'), findsOneWidget);
    expect(find.text('Request update'), findsNothing);
    expect(find.text('Consent'), findsNothing);
    expect(find.text('Plan visit'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Raise grievance'), findsOneWidget);
    expect(find.text('GB'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(
      find.text('Sourced from Farmer Registry · read-only'),
      findsOneWidget,
    );
    expect(find.text('Shire Endaslasie town, Tigray'), findsOneWidget);
    expect(find.text('+251977961714'), findsOneWidget);
    expect(find.text('NA'), findsOneWidget);
    expect(find.text('0.0 ha'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
    expect(
      find.text('No plots recorded in the Farmer Registry.'),
      findsNothing,
    );

    await tester.ensureVisible(find.text('Holdings'));
    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();
    expect(
      find.text('No plots recorded in the Farmer Registry.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Crop details'));
    await tester.tap(find.text('Crop details'));
    await tester.pumpAndSettle();
    expect(find.text('FR-763298575803'), findsWidgets);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(
      find.text('No crop has been recorded for this farmer yet.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Visit history'));
    await tester.tap(find.text('Visit history'));
    await tester.pumpAndSettle();
    expect(find.text('Crop Survey · Cancelled'), findsOneWidget);
    expect(find.text('Cancelled: hiuyhjknm'), findsOneWidget);
    expect(find.text('05 Nov 2026'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);

    await tester.ensureVisible(find.text('Livestock details'));
    await tester.tap(find.text('Livestock details'));
    await tester.pumpAndSettle();
    expect(find.text('No livestock on record'), findsOneWidget);
    expect(
      find.text(
        'The registry returned no livestock submissions or records for FR-763298575803. A submitted Livestock survey shows here.',
      ),
      findsOneWidget,
    );
    expect(find.text('No records'), findsOneWidget);
    expect(find.text('Tigray'), findsOneWidget);
    expect(find.text('Lekatit'), findsOneWidget);

    await tester.ensureVisible(find.text('Documents'));
    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('No documents'), findsOneWidget);

    await tester.ensureVisible(find.text('Advisory'));
    await tester.tap(find.text('Advisory'));
    await tester.pumpAndSettle();
    expect(find.text('No advisory questions yet'), findsOneWidget);
  });
}

class _ProfileScript extends http.BaseClient {
  final List<Uri> uris = <Uri>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    uris.add(request.url);
    final String path = request.url.path;
    final Object? body = path.endsWith('/profile')
        ? _profile
        : path.endsWith('/plots')
        ? _plots
        : path.endsWith('/visits')
        ? _visits
        : path.endsWith('/update-status')
        ? _status
        : path.endsWith('/livestock')
        ? _livestock
        : path.contains('/crops')
        ? _emptyCrops
        : path.endsWith('/documents') || path.endsWith('/attachments')
        ? _emptyDocuments
        : path.endsWith('/advisory')
        ? _emptyAdvisory
        : _livestock;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _profile = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
    'name': 'Genet Bekele Mulugeta',
    'reg_id': 'FR-763298575803',
    'phone': '977961714',
    'email': null,
    'kebele': 'Lekatit',
    'woreda': 'Shire Endaslasie town',
    'region': 'Tigray',
    'total_land_area': 0.0,
    'last_visit_date': null,
    'verification_state': null,
  },
};

const Map<String, Object?> _plots = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{'plots': <Object>[]},
};

const Map<String, Object?> _visits = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'total': 1,
    'visits': <Object>[
      <String, Object?>{
        'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
        'name': 'DA-VIS-2026-0000095',
        'outcome': 'Cancelled: hiuyhjknm',
        'physical_status': 'Cancelled',
        'scheduled_at': '2026-11-05 09:00:00',
        'visit_type': 'Crop Survey',
      },
    ],
  },
};

const Map<String, Object?> _status = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
    'pending_updates': <Object>[],
    'total_pending': 0,
  },
};

const Map<String, Object?> _emptyCrops = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{'crops': <Object>[]},
};

const Map<String, Object?> _emptyDocuments = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{'items': <Object>[]},
};

const Map<String, Object?> _emptyAdvisory = <String, Object?>{
  'status': 'success',
  'data': <Object>[],
};

const Map<String, Object?> _livestock = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmer_id': 'FR-763298575803',
    'livestock': <Object>[],
  },
};

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
