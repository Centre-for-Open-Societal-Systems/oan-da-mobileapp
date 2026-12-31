import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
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
          '/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/details',
        ),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith(
          '/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/land_details',
        ),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/visits') &&
            uri.queryParameters['farmer_id'] == 'FR-763298575803' &&
            uri.queryParameters['limit'] == '50' &&
            uri.queryParameters['start'] == '0',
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
    expect(find.text('Farmer profile'), findsNothing);
    expect(
      find.text('No plots recorded in the Farmer Registry.'),
      findsOneWidget,
    );
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith(
          '/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/land_details',
        ),
      ),
      isTrue,
    );
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Crop details'));
    await tester.tap(find.text('Crop details'));
    await tester.pumpAndSettle();
    expect(find.text('FR-763298575803'), findsWidgets);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(
      find.text('No crop has been recorded for this farmer yet.'),
      findsNothing,
    );
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/farmers/FR-763298575803/crops') &&
            uri.queryParameters['source'] == 'submission',
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/farmers/FR-763298575803/crops') &&
            uri.queryParameters['source'] == 'register',
      ),
      isTrue,
    );
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Visit history'));
    await tester.tap(find.text('Visit history'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Crop Survey · Cancelled'), findsOneWidget);
    expect(find.text('Cancelled: hiuyhjknm'), findsOneWidget);
    expect(find.text('05 Nov 2026'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Livestock details'));
    await tester.tap(find.text('Livestock details'));
    await tester.pumpAndSettle();
    expect(find.text('No livestock on record'), findsNothing);
    expect(find.text('No records'), findsOneWidget);
    expect(find.text('Tigray'), findsOneWidget);
    expect(find.text('Lekatit'), findsOneWidget);
    await tester.ensureVisible(find.text('Livestock').last);
    await tester.tap(find.text('Livestock').last);
    await tester.pumpAndSettle();
    expect(find.text('No livestock on record'), findsOneWidget);
    expect(
      find.text(
        'The registry returned no livestock submissions or records for FR-763298575803. A submitted Livestock survey shows here.',
      ),
      findsOneWidget,
    );
    expect(find.text('Ear Tag Replacement'), findsOneWidget);
    expect(find.text('OLD EAR TAG'), findsOneWidget);
    expect(
      find.text('The Livestock API does not provide this yet.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Imports & Audit'));
    await tester.tap(find.text('Imports & Audit'));
    await tester.pumpAndSettle();
    expect(find.text('Import Batch Details'), findsOneWidget);
    expect(find.text('Audit Log Details'), findsOneWidget);
    expect(find.text('BATCH ID'), findsOneWidget);
    expect(find.text('SESSION ID'), findsOneWidget);
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith('/farmers/FR-763298575803/livestock'),
      ),
      isTrue,
    );
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Documents'));
    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('No documents'), findsOneWidget);
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith('/farmers/FR-763298575803/documents'),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith('/farmers/FR-763298575803/attachments'),
      ),
      isTrue,
    );
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Advisory'));
    await tester.tap(find.text('Advisory'));
    await tester.pumpAndSettle();
    expect(find.text('No advisory questions yet'), findsOneWidget);
    expect(find.text('Awaiting answer'), findsOneWidget);
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith('/farmers/FR-763298575803/advisory'),
      ),
      isTrue,
    );
  });

  testWidgets('farmer profile actions keep this farmer selected', (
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

    expect(find.text('Credit applications'), findsOneWidget);

    await tester.tap(find.text('Plan visit'));
    await tester.pumpAndSettle();
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.byKey(const Key('plan-farmer-picker')), findsNothing);
    expect(find.text('Remove'), findsNothing);
    expect(find.text('No plots registered', skipOffstage: false), findsWidgets);
    expect(
      find.text(
        'This farmer has no registered plot, so a visit cannot be planned.',
      ),
      findsNothing,
    );
    expect(
      script.uris.any(
        (Uri uri) => uri.path.endsWith(
          '/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/land_details',
        ),
      ),
      isTrue,
    );
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/farmers') &&
            uri.queryParameters['search_text'] == '' &&
            uri.queryParameters['page_size'] == '50',
      ),
      isTrue,
    );
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Services - Genet Bekele Mulugeta'), findsOneWidget);
    expect(
      script.uris.any((Uri uri) => uri.path.contains('/credit-applications')),
      isFalse,
    );
    expect(
      find.text('No credit applications for this farmer yet'),
      findsOneWidget,
    );
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Raise grievance'));
    await tester.pumpAndSettle();
    expect(find.text('FR-763298575803'), findsWidgets);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.text("From the farmer's profile."), findsWidgets);
    expect(find.text('On behalf of a farmer'), findsOneWidget);
  });
}

class _ProfileScript extends http.BaseClient {
  final List<Uri> uris = <Uri>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    uris.add(request.url);
    final String path = request.url.path;
    final Object? body = path.endsWith('/details')
        ? _details
        : path.endsWith('/land_details')
        ? _landDetails
        : path.endsWith('/visits')
        ? _visits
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

const Map<String, Object?> _details = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'internal_record_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
    'record_name': 'Genet Bekele Mulugeta',
    'functional_record_id': 'FR-763298575803',
    'primary_phone_number': '+251977961714',
    'email': null,
    'kebele_name': 'Lekatit',
    'woreda_name': 'Shire Endaslasie town',
    'region_name': 'Tigray',
    'total_land_area': 0.0,
    'total_plots': 0,
    'record_status': 'ACTIVE',
  },
};

const Map<String, Object?> _landDetails = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'is_list': false,
      'records': <Object>[
        <String, Object?>{'total_land_area': 0.0, 'total_plots': 0},
      ],
    },
    <String, Object?>{'is_list': true, 'records': <Object>[]},
  ],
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
