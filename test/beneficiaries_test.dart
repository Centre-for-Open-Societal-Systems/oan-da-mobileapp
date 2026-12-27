import 'dart:async';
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
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/features/farmers/presentation/add_beneficiary_page.dart';
import 'package:open_agri_net/features/farmers/presentation/beneficiaries_page.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';

void main() {
  testWidgets('beneficiaries opens the scope screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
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
          daHomeProvider.overrideWith(_QuietHome.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Model farmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Model farmer'));
    await tester.pumpAndSettle();

    expect(find.byType(BeneficiariesPage), findsOneWidget);
    expect(find.text('Add Model farmer'), findsOneWidget);
    expect(find.text('Package 1'), findsNothing);
    expect(find.text('142'), findsNothing);
    expect(find.text('No farmers match the selected filters'), findsOneWidget);
    expect(
      find.text('Clear a filter or try a different search.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Add Model farmer'));
    await tester.pumpAndSettle();
    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
    expect(find.text('Select farmers'), findsOneWidget);
    expect(find.text('Package 1'), findsWidgets);
    expect(
      find.text(
        'Only farmers linked to you appear here (Farmer Registry is the source of records).',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        "The farmer's kebele, woreda, zone and region are taken from their Farmer Registry record.",
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('add-package-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Package 4').last);
    await tester.pumpAndSettle();
    expect(find.text('Package 4'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AddBeneficiaryPage), findsNothing);
    expect(find.byType(BeneficiariesPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('add beneficiary loads the registry farmers for selection', (
    WidgetTester tester,
  ) async {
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
    final _FarmersScript script = _FarmersScript();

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
          home: AddBeneficiaryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.BaseRequest farmers = script.requests.singleWhere(
      (http.BaseRequest request) => request.url.path.endsWith('/farmers'),
    );
    expect(farmers.url.queryParameters['search_text'], 'FR-');
    expect(farmers.url.queryParameters['current_page'], '1');
    expect(farmers.url.queryParameters['page_size'], '500');
    final http.BaseRequest segments = script.requests.singleWhere(
      (http.BaseRequest request) =>
          request.url.path.endsWith('/beneficiary-segments'),
    );
    expect(segments.method, 'GET');
    expect(segments.url.queryParameters['limit'], '500');
    expect(segments.url.queryParameters['get_count'], 'true');

    await tester.tap(find.text('Select farmers'));
    await tester.pumpAndSettle();
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.textContaining('FR-763298575803'), findsOneWidget);

    expect(find.text('Select all'), findsOneWidget);
    expect(find.text('Clear all'), findsOneWidget);
    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.textContaining('+251977961714'), findsOneWidget);
    await tester.tap(find.text('Select all'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('All farmers'), findsOneWidget);
    expect(find.text('Package 4'), findsWidgets);
    expect(find.text('Livelihood grant (ATI)'), findsOneWidget);
  });

  testWidgets(
    'add form shows fallback when package title or short desc is blank',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1600);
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
      final _BlankPackageScript script = _BlankPackageScript();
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
            home: AddBeneficiaryPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No package info provided'), findsNWidgets(2));
      expect(find.text('BS-00002'), findsWidgets);
      expect(
        find.text(
          'This package has no eligibility criteria yet.\nAn administrator must add them before farmers can be added.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('add form shows eligibility criteria when the package has them', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _CriteriaPackageScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AddBeneficiaryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('tushar1'), findsWidgets);
    expect(find.text('testing'), findsOneWidget);
    expect(
      find.text('Farmer must be registered in the kebele.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'This package has no eligibility criteria yet.\nAn administrator must add them before farmers can be added.',
      ),
      findsNothing,
    );
  });

  testWidgets('add posts the registry kebele code from the signed-in DA', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Lami Kuma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _LiveKebeleScript script = _LiveKebeleScript();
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
          home: AddBeneficiaryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select farmers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('keshav mahraj'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and add'));
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();

    final http.Request post = script.requests
        .whereType<http.Request>()
        .lastWhere(
          (http.Request request) =>
              request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries'),
        );
    final Map<String, Object?> body =
        jsonDecode(post.body) as Map<String, Object?>;
    expect(body['region'], 'ET04');
    expect(body['zone'], 'ET0410');
    expect(body['woreda'], 'ET041006');
    expect(body['kebele'], '41006888010');
  });

  testWidgets('added beneficiaries appear on the main list', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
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

    final _FarmersScript script = _FarmersScript();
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
          home: BeneficiariesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No farmers match the selected filters'), findsNothing);
    expect(find.text('Package 4'), findsOneWidget);
    expect(find.text('BS-00004'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Filter active'), findsNothing);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);

    await tester.tap(find.text('Add Model farmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select farmers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Genet Bekele Mulugeta'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and add'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Model farmer added'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.byType(BeneficiariesPage), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Package 4'), findsWidgets);
    expect(find.text('1'), findsWidgets);
    expect(find.text('0'), findsNothing);
    expect(find.text('Pending verification'), findsNothing);
    final http.Request post = script.requests
        .whereType<http.Request>()
        .lastWhere(
          (http.Request request) =>
              request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries'),
        );
    expect(post.url.path, '/v1/da-services/farmer-beneficiaries');
    expect(post.url.queryParameters['limit'], isNull);
    expect(
      script.requests.any(
        (http.BaseRequest request) =>
            request.url.path.endsWith('/get_master_data'),
      ),
      isTrue,
    );
    final Map<String, Object?> body =
        jsonDecode(post.body) as Map<String, Object?>;
    expect(body['farmers'], <Object>[
      <String, Object?>{
        'farmer_id': 'FR-763298575803',
        'farmer_name': 'Genet Bekele Mulugeta',
        'confirmed_criteria': '',
      },
    ]);
    expect(body['region'], 'ET01');
    expect(body['zone'], 'ET0101');
    expect(body['woreda'], 'ET010108');
    expect(body['kebele'], 'ET01010805');
    expect(body['beneficiary_segment'], 'BS-00004');
    expect(
      script.requests.any(
        (http.BaseRequest request) =>
            request.method == 'GET' &&
            request.url.path == '/v1/da-services/farmer-beneficiaries' &&
            request.url.queryParameters['limit'] == '500' &&
            request.url.queryParameters['start'] == '0',
      ),
      isTrue,
    );
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.text('No farmers match the selected filters'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Aster');
    await tester.pumpAndSettle();
    expect(
      script.requests.any(
        (http.BaseRequest request) =>
            request.url.path.endsWith('/farmers') &&
            request.url.queryParameters['search_text'] == 'Aster' &&
            request.url.queryParameters['page_size'] == '50',
      ),
      isTrue,
    );
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsNothing);
    expect(find.text('No farmers match the selected filters'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('Genet Bekele Mulugeta'));
    await tester.pumpAndSettle();
    expect(find.text('KEBELE'), findsOneWidget);
    expect(find.text('WOREDA'), findsOneWidget);
    expect(find.text('Lekatit'), findsOneWidget);
    expect(find.text('Shire Endaslasie town'), findsOneWidget);
    expect(find.text('Just now'), findsOneWidget);
    expect(find.text('ADDED BY'), findsOneWidget);
  });

  testWidgets('already added model farmer shows only the error', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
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

    final _FarmersScript script = _FarmersScript(alreadyAdded: true);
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
          home: BeneficiariesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Model farmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select farmers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Genet Bekele Mulugeta'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and add'));
    await tester.pumpAndSettle();
    expect(
      find.text('0 farmer beneficiaries created, 1 already in the segment.'),
      findsOneWidget,
    );
    expect(find.text('Model farmer added'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Model farmer added'), findsNothing);
    expect(find.byType(AddBeneficiaryPage), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(BeneficiariesPage), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Just now'), findsNothing);
  });

  testWidgets('model farmer loads packages, beneficiaries, and farmers', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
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
    final _ModelFarmerScript script = _ModelFarmerScript();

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
          home: BeneficiariesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.Request segments = script.requests.singleWhere(
      (http.Request request) =>
          request.url.path.endsWith('/beneficiary-segments'),
    );
    expect(segments.method, 'GET');
    expect(segments.url.queryParameters['limit'], '500');
    expect(segments.url.queryParameters['get_count'], 'true');

    final http.Request linked = script.requests.singleWhere(
      (http.Request request) =>
          request.url.path.endsWith('/farmer-beneficiaries'),
    );
    expect(linked.method, 'GET');
    expect(linked.url.queryParameters['limit'], '500');
    expect(linked.url.queryParameters['start'], '0');

    expect(
      script.requests.any(
        (http.Request request) => request.url.path.endsWith('/my-team/tree'),
      ),
      isTrue,
    );

    final http.Request farmers = script.requests.singleWhere(
      (http.Request request) => request.url.path.endsWith('/farmers'),
    );
    expect(farmers.method, 'GET');
    expect(farmers.url.queryParameters['search_text'], '');
    expect(farmers.url.queryParameters['current_page'], '1');
    expect(farmers.url.queryParameters['page_size'], '50');
    expect(
      farmers.url.queryParameters['filter_by'],
      '{"kebele_code":{"eq":"41006888010"}}',
    );

    expect(find.byKey(const Key('model-farmer-packages')), findsOneWidget);
    expect(find.text('Package 1'), findsWidgets);
    expect(find.text('BS-00001'), findsOneWidget);
    expect(find.text('Filter active'), findsNothing);
    expect(find.text('Selected'), findsNothing);
    expect(find.text('View criteria'), findsWidgets);
    expect(find.text('Long Desc of Package'), findsNothing);
    expect(find.text('142'), findsNothing);
    expect(find.textContaining('photo_url'), findsNothing);
    expect(find.textContaining('minio-farmer'), findsNothing);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('No farmers match the selected filters'), findsNothing);

    await tester.drag(
      find.byKey(const Key('model-farmer-packages')),
      const Offset(-240, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Package 2'), findsWidgets);
    expect(find.text('BS-00002'), findsOneWidget);
    expect(find.text('124'), findsOneWidget);

    await tester.tap(find.text('BS-00002'));
    await tester.pump();
    expect(find.text('Filter active'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Aster Mulugeta Assefa'), findsNothing);

    await tester.drag(
      find.byKey(const Key('model-farmer-packages')),
      const Offset(240, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('BS-00001'));
    await tester.pump();
    expect(find.text('Filter active'), findsNWidgets(2));
    expect(find.text('Selected'), findsNWidgets(2));
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);

    await tester.tap(find.text('BS-00001'));
    await tester.pump();

    await tester.drag(
      find.byKey(const Key('beneficiaries-list')),
      const Offset(0, -200),
    );
    await tester.pump();
    expect(find.byKey(const Key('model-farmer-packages')), findsOneWidget);
    expect(find.text('Add Model farmer'), findsOneWidget);

    await tester.tap(find.text('View criteria').first);
    await tester.pumpAndSettle();
    expect(find.text('Eligibility Criteria'), findsOneWidget);
    expect(
      find.text(
        'This package has no eligibility criteria yet.\nAn administrator must add them before farmers can be added.',
      ),
      findsOneWidget,
    );
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Long Desc of Package'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(BeneficiariesPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('model farmer filter sheet syncs multi-select packages', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _ModelFarmerScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BeneficiariesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Filter active'), findsNothing);
    expect(find.text('Selected'), findsNothing);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);

    await tester.tap(find.text('BS-00001'));
    await tester.pump();
    await tester.ensureVisible(find.text('BS-00002'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BS-00002'));
    await tester.pump();
    expect(find.text('Filter active'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();

    expect(find.text('Advanced Filters'), findsOneWidget);
    expect(find.text('Farmer'), findsOneWidget);
    expect(find.text('All Farmers'), findsOneWidget);
    expect(find.text('Package'), findsOneWidget);
    expect(find.text('Package 1, Package 2'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);
    expect(find.text('Apply Filters'), findsOneWidget);
    expect(find.text('Kebele'), findsNothing);
    expect(find.text('Crop'), findsNothing);
    expect(find.text('Status'), findsNothing);
    expect(find.text('Date Range'), findsNothing);
    expect(find.text('2'), findsWidgets);

    await tester.tap(find.text('Package 1, Package 2'));
    await tester.pumpAndSettle();
    expect(find.text('All Packages'), findsOneWidget);
    expect(find.text('Package 1'), findsWidgets);
    expect(find.text('Package 2'), findsWidgets);

    await tester.tap(find.text('Package 2').last);
    await tester.pump();
    expect(find.text('Package 1'), findsWidgets);
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Filter active'), findsOneWidget);
    expect(find.text('Selected'), findsOneWidget);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsNothing);

    await tester.tap(find.byKey(const Key('farmer-search-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Package 1'), findsWidgets);
    await tester.tap(find.text('Reset Filters'));
    await tester.pump();
    expect(find.text('All Packages'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Filter active'), findsNothing);
    expect(find.text('Aster Mulugeta Assefa'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('model farmer shimmers until the lists arrive', (
    WidgetTester tester,
  ) async {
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
    final Completer<void> gate = Completer<void>();
    final _HoldScript script = _HoldScript(gate);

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
          home: BeneficiariesPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('model-farmer-shimmer')), findsOneWidget);
    expect(find.text('Package 1'), findsNothing);

    gate.complete();
    await tester.pump();
    await tester.pump();

    expect(find.text('Package 1'), findsWidgets);
    expect(find.text('Filter active'), findsNothing);
    expect(find.byKey(const Key('model-farmer-shimmer')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

class _HoldScript extends _ModelFarmerScript {
  _HoldScript(this.gate);

  final Completer<void> gate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await gate.future;
    return super.send(request);
  }
}

class _CriteriaPackageScript extends _FarmersScript {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.path.endsWith('/beneficiary-segments')) {
      requests.add(request);
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'status': 'success',
              'data': <Object>[
                <String, Object?>{
                  'criteria_document_name': 'tushar1-criteria',
                  'eligibility_criteria':
                      'Farmer must be registered in the kebele.',
                  'farmer_beneficiary_count': 3,
                  'long_desc': 'Long Desc of Package',
                  'name': 'BS-00008',
                  'short_desc': 'testing',
                  'title': 'tushar1',
                },
              ],
            }),
          ),
        ),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    return super.send(request);
  }
}

class _BlankPackageScript extends _FarmersScript {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.path.endsWith('/beneficiary-segments')) {
      requests.add(request);
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'status': 'success',
              'data': <Object>[
                <String, Object?>{
                  'farmer_beneficiary_count': 0,
                  'name': 'BS-00002',
                  'short_desc': null,
                  'title': null,
                },
              ],
            }),
          ),
        ),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    return super.send(request);
  }
}

class _LiveKebeleScript extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final Object body = request.url.path.endsWith('/get_master_data')
        ? _liveMaster(request)
        : request.url.path.endsWith('/beneficiary-segments')
        ? _packageSegments
        : request.url.path.endsWith('/me')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'region': <String, Object?>{'id': 'ET04', 'name': 'Oromiya'},
              'zone': <String, Object?>{
                'id': 'ET0410',
                'name': 'Misrak Hararge',
              },
              'woreda': <String, Object?>{'id': 'ET041006', 'name': 'Haremaya'},
              'kebele': <String, Object?>{
                'id': '41006888010',
                'name': 'Damota',
              },
            },
          }
        : request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries')
        ? <String, Object?>{
            'status': 'success',
            'message': '1 farmer beneficiary created.',
            'data': <String, Object?>{
              'created': <Object>['FR-7381859129'],
              'skipped': <Object>[],
            },
          }
        : request.method == 'POST' && request.url.path.endsWith('/da-agents')
        ? <String, Object?>{'status': 'success', 'data': <Object>[]}
        : request.url.path.endsWith('/profile')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'farmer_id': '6453fd84-c900-40d1-87d3-4a19f55a74bb',
              'name': 'keshav mahraj',
              'reg_id': 'FR-7381859129',
              'kebele': 'Damota',
              'woreda': 'Haremaya',
              'region': 'Oromiya',
              'zone': 'Misrak Hararge',
            },
          }
        : <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'farmers': <Object>[
                <String, Object?>{
                  'farmer_id': '6453fd84-c900-40d1-87d3-4a19f55a74bb',
                  'farmer_name': 'keshav mahraj',
                  'kebele_name': 'Damota',
                  'reg_id': 'FR-7381859129',
                  'region_name': 'Oromiya',
                  'woreda_name': 'Haremaya',
                  'zone_name': 'Misrak Hararge',
                },
              ],
              'total': 1,
            },
          };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

Map<String, Object?> _liveMaster(http.BaseRequest request) {
  final String field = request.url.queryParameters['field_name'] ?? '';
  if (field == 'region') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET04',
          'id': 'ET04',
          'name': 'Oromiya',
          'parent': 'ET',
        },
      ],
    };
  }
  if (field == 'zone') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET0410',
          'id': 'ET0410',
          'name': 'Misrak Hararge',
          'parent': 'ET04',
        },
      ],
    };
  }
  if (field == 'woreda') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET041006',
          'id': 'ET041006',
          'name': 'Haremaya',
          'parent': 'ET0410',
        },
      ],
    };
  }
  if (field == 'kebele') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET04100699',
          'id': 'ET04100699',
          'name': 'Damota',
          'parent': 'ET041006',
        },
      ],
    };
  }
  return <String, Object?>{'status': 'success', 'data': <Object>[]};
}

class _FarmersScript extends http.BaseClient {
  _FarmersScript({this.alreadyAdded = false});

  final bool alreadyAdded;
  Map<String, String> query = const <String, String>{};
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    query = request.url.queryParameters;
    final Object body = request.url.path.endsWith('/get_master_data')
        ? _modelMaster(request)
        : request.url.path.endsWith('/beneficiary-segments')
        ? _packageSegments
        : request.method == 'POST' &&
              request.url.path.endsWith('/farmer-beneficiaries')
        ? alreadyAdded
              ? <String, Object?>{
                  'status': 'success',
                  'message': '0 farmer beneficiaries created, 1 already in the segment.',
                  'data': <String, Object?>{
                    'created': <Object>[],
                    'skipped': <Object>['FR-763298575803'],
                  },
                }
              : <String, Object?>{
                  'status': 'success',
                  'message': '1 farmer beneficiaries created, 0 already in the segment.',
                  'data': <String, Object?>{
                    'created': <Object>['FR-763298575803'],
                    'skipped': <Object>[],
                  },
                }
        : request.method == 'POST' && request.url.path.endsWith('/da-agents')
        ? <String, Object?>{'status': 'success', 'data': <Object>[]}
        : request.url.path.endsWith('/profile')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
              'name': 'Genet Bekele Mulugeta',
              'reg_id': 'FR-763298575803',
              'kebele': 'Lekatit',
              'woreda': 'Shire Endaslasie town',
              'region': 'Tigray',
              'zone': 'North Western',
            },
          }
        : request.url.path.endsWith('/me')
        ? _signedInDa
        : _farmersFor(request.url.queryParameters['search_text'] ?? '');
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

Map<String, Object?> _modelMaster(http.BaseRequest request) {
  final String field = request.url.queryParameters['field_name'] ?? '';
  final String parent = request.url.queryParameters['parent'] ?? '';
  if (field == 'region') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET01',
          'field_name': 'region',
          'id': 'ET01',
          'name': 'Tigray',
          'parent': 'ET',
        },
      ],
    };
  }
  if (field == 'zone') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET0101',
          'field_name': 'zone',
          'id': 'ET0101',
          'name': 'North Western',
          'parent': 'ET01',
        },
      ],
    };
  }
  if (field == 'woreda' && parent == 'ET0101') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET010108',
          'field_name': 'woreda',
          'id': 'ET010108',
          'name': 'Shire Endaslasie town',
          'parent': 'ET0101',
        },
      ],
    };
  }
  if (field == 'kebele') {
    return <String, Object?>{
      'status': 'success',
      'data': <Object>[
        <String, Object?>{
          'code': 'ET01010805',
          'field_name': 'kebele',
          'id': 'ET01010805',
          'name': 'Lekatit',
          'parent': 'ET010108',
        },
      ],
    };
  }
  return <String, Object?>{'status': 'success', 'data': <Object>[]};
}

const Map<String, Object?> _packageSegments = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'farmer_beneficiary_count': 0,
      'name': 'BS-00004',
      'short_desc': 'Livelihood grant (ATI)',
      'title': 'Package 4',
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
      },
      <String, Object?>{
        'farmer_id': '38ef1bcb-a359-45b4-b813-dd0d2b05c864',
        'farmer_name': 'Aster Mulugeta Assefa',
        'kebele': 'Lekatit',
        'reg_id': 'FR-675618129549',
        'woreda': 'Shire Endaslasie town',
      },
    ],
    'total': 2,
  },
};

class _ModelFarmerScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final Map<String, Object?> body =
        sent.url.path.endsWith('/beneficiary-segments')
        ? _segments
        : sent.url.path.endsWith('/farmer-beneficiaries')
        ? _linked
        : sent.url.path.endsWith('/my-team/tree')
        ? _teamTree
        : sent.url.path.endsWith('/me')
        ? _signedInDa
        : _farmersFor(sent.url.queryParameters['search_text'] ?? '');
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _segments = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'farmer_beneficiary_count': 0,
      'long_desc': 'Long Desc of Package',
      'name': 'BS-00001',
      'short_desc': 'Short Desc of Package',
      'title': 'Package 1',
    },
    <String, Object?>{
      'farmer_beneficiary_count': 124,
      'long_desc': 'Long Desc of Package',
      'name': 'BS-00002',
      'short_desc': 'Short Desc of Package',
      'title': 'Package 2',
    },
  ],
};

const Map<String, Object?> _linked = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'beneficiary_segment': 'BS-00002',
      'creation': '2026-12-18 11:49:12.286088',
      'farmer_id': 'FR-763298575803',
      'farmer_name': 'Genet Bekele Mulugeta',
      'kebele': '10107101005',
      'name': 'FB-00006',
      'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
      'woreda': 'ET010108',
    },
    <String, Object?>{
      'beneficiary_segment': 'BS-00001',
      'creation': '2026-12-18 11:48:42.879351',
      'farmer_id': 'FR-675618129549',
      'farmer_name': 'Aster Mulugeta Assefa',
      'kebele': '10107101005',
      'name': 'FB-00004',
      'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
      'woreda': 'ET010108',
    },
  ],
};

const Map<String, Object?> _signedInDa = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'kebele': <String, Object?>{'id': '41006888010', 'name': 'Damota'},
    'region': <String, Object?>{'id': 'ET04', 'name': 'Oromiya'},
    'woreda': <String, Object?>{'id': 'ET041006', 'name': 'Haremaya'},
    'zone': <String, Object?>{'id': 'ET0410', 'name': 'Misrak Hararge'},
  },
};

Map<String, Object?> _farmersFor(String search) {
  final String query = search.trim().toLowerCase();
  if (query.isEmpty || query == 'fr-') {
    return _farmers;
  }
  final List<Object?> rows =
      ((_farmers['data']! as Map<String, Object?>)['farmers']!
          as List<Object?>);
  return <String, Object?>{
    'status': 'success',
    'data': <String, Object?>{
      'farmers': <Object?>[
        for (final Object? row in rows)
          if (row is Map<String, Object?> &&
              '${row['farmer_name']} ${row['reg_id']} ${row['phone']}'
                  .toLowerCase()
                  .contains(query))
            row,
      ],
    },
  };
}

const Map<String, Object?> _teamTree = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'team': 'peers',
    'tree': <String, Object?>{
      'da_id': 'DA-8742537582',
      'full_name': 'pushkar saheb',
      'user': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
      'reports': <Object>[
        <String, Object?>{
          'da_id': 'DA-9627590932',
          'full_name': 'Suresh Saheb',
          'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
          'reports': <Object>[],
        },
      ],
    },
  },
};

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _QuietHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async => const DaHomeSnapshot();
}
