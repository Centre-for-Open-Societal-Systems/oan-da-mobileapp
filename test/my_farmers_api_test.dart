import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/farmers/presentation/add_beneficiary_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_assignments_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_profile_page.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_page.dart';

void main() {
  testWidgets('my farmers loads the first registry page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    final _FarmerScript script = _FarmerScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.paths, <String>['/v1/da-services/farmers']);
    expect(script.queries.single['search_text'], '');
    expect(script.queries.single['current_page'], '1');
    expect(script.queries.single['page_size'], '10');
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.textContaining('FR-763298575803'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);
    expect(find.text('No farmers in your area yet'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zewditu');
    await tester.pump();
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('opening a farmer loads profile details first', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    final _DetailScript script = _DetailScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Plan a visit / gathering'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    expect(
      find.textContaining('FR-763298575803 · +251977961714'),
      findsOneWidget,
    );
    expect(find.textContaining('minio'), findsNothing);

    await tester.tap(find.text('Genet Bekele Mulugeta'));
    await tester.pumpAndSettle();

    expect(find.byType(FarmerProfilePage), findsOneWidget);
    expect(find.text('Farmer profile'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.text('Shire Endaslasie town, Tigray'), findsOneWidget);
    expect(find.text('+251977961714'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('farmer-profile-list')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings summary'), findsOneWidget);
    expect(find.text('Plot 1'), findsNWidgets(2));
    expect(find.text('Agricultural'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('OWNERSHIP'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
    expect(find.text('2.0 ha'), findsNWidgets(2));
    expect(
      script.paths,
      containsAll(<String>[
        '/v1/da-services/farmers/FR-763298575803/profile',
        '/v1/da-services/farmers/FR-763298575803/update-status',
        '/v1/da-services/farmers/FR-763298575803/photo',
        '/v1/da-services/farmers/FR-763298575803/plots',
        '/v1/da-services/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/details',
        '/v1/da-services/farmers/441863fc-7a09-48a4-aaf5-c11a3c483871/land_details',
        '/v1/da-services/visits',
      ]),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('selected farmers can be added to a model package', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    final _AddScript script = _AddScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add to Model Farmers (1)'), findsNothing);

    await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
    await tester.pump();

    expect(find.text('Add to Model Farmers (1)'), findsOneWidget);
    expect(find.byType(FarmerProfilePage), findsNothing);

    await tester.tap(find.text('Add to Model Farmers (1)'));
    await tester.pumpAndSettle();

    final http.Request segments = script.requests.singleWhere(
      (http.Request request) =>
          request.url.path.endsWith('/beneficiary-segments'),
    );
    expect(segments.method, 'GET');
    expect(segments.url.queryParameters['limit'], '500');
    expect(segments.url.queryParameters['get_count'], 'true');
    expect(find.byType(AddBeneficiaryPage), findsOneWidget);
    expect(find.text('Add Model farmer'), findsOneWidget);
    expect(find.text('Add to Model Farmers'), findsNothing);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and add'));
    await tester.pumpAndSettle();
    expect(
      find.text('0 farmer beneficiaries created, 1 already in the segment.'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Model farmer added'), findsNothing);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Model farmer added'), findsNothing);
    expect(find.byType(AddBeneficiaryPage), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MyFarmersListPage), findsOneWidget);
    expect(find.text('Add to Model Farmers (1)'), findsOneWidget);
    expect(
      script.requests.any(
        (http.Request request) => request.url.path.endsWith('/get_master_data'),
      ),
      isTrue,
    );
    final http.Request post = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'POST' &&
          request.url.path.endsWith('/farmer-beneficiaries'),
    );
    expect(post.url.path, '/v1/da-services/farmer-beneficiaries');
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
    expect(body['beneficiary_segment'], 'BS-00001');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('view opens the farmer profile from the expanded row', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
              client: _DetailScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
    await tester.pump();

    expect(find.text('KEBELE'), findsOneWidget);
    expect(find.text('LAND'), findsOneWidget);
    expect(find.text('PLOTS'), findsOneWidget);
    expect(find.text('APPROVED DATE'), findsOneWidget);
    expect(find.text('Lekatit'), findsOneWidget);
    expect(find.text('2 ha'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('12 Nov 2026'), findsOneWidget);
    expect(find.byType(FarmerProfilePage), findsNothing);

    await tester.tap(find.byKey(const Key('farmer-view-FR-763298575803')));
    await tester.pumpAndSettle();

    expect(find.byType(FarmerProfilePage), findsOneWidget);
    expect(find.text('Farmer profile'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('plan visit posts the selected farmer and visit type', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    final _VisitScript script = _VisitScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('farmer-select-FR-297590870792')));
    await tester.pump();
    await tester.tap(find.text('Plan a visit / gathering (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Plan a field visit'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);
    expect(
      find.text('2 of 5 selected · You can select up to 5 farmers'),
      findsOneWidget,
    );
    expect(find.text('Advisory'), findsOneWidget);
    await tester.tap(find.text('Crop survey'));
    await tester.pump();
    await tester.tap(find.text('Services'));
    await tester.pump();
    await tester.tap(find.text('Follow-up'));
    await tester.pump();
    await tester.tap(find.text('Crop survey'));
    await tester.pump();

    await tester.drag(
      find.byKey(const Key('plan-visit-list')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan visit').last);
    await tester.pumpAndSettle();

    expect(find.text('Visit Planned'), findsOneWidget);
    final http.Request post = script.requests.singleWhere(
      (http.Request request) =>
          request.method == 'POST' && request.url.path.endsWith('/visits'),
    );
    final Map<String, Object?> body =
        jsonDecode(post.body) as Map<String, Object?>;
    expect(body['user'], 'da@example.com');
    final List<Object?> visits = body['visits']! as List<Object?>;
    expect(visits, hasLength(2));
    final Map<String, Object?> first = visits[0]! as Map<String, Object?>;
    final Map<String, Object?> second = visits[1]! as Map<String, Object?>;
    expect(first['farmer_id'], 'FR-763298575803');
    expect(first['farmer_name'], 'Genet Bekele Mulugeta');
    expect(second['farmer_id'], 'FR-297590870792');
    expect(second['farmer_name'], 'Zewditu Bekele Mulugetaa');
    expect(first['date'], _iso(_calendarDay()));
    expect(first['time'], '09:00');
    expect(first['visit_type'], 'Crop Survey');
    expect(first['duration_min'], 45);
    expect(first['priority'], 'High');
    expect(first['notify_farmer_sms'], true);
    expect(first['plot_ref'], '96c7bc3d-70e6-45aa-9851-589821b84b14');
    expect(second['plot_ref'], '96c7bc3d-70e6-45aa-9851-589821b84b14');
    expect(first['client_op_id'], endsWith('-FR-763298575803'));
    expect(second['client_op_id'], endsWith('-FR-297590870792'));
    expect(
      (first['client_op_id']! as String).replaceFirst('-FR-763298575803', ''),
      (second['client_op_id']! as String).replaceFirst('-FR-297590870792', ''),
    );
    expect(first['purpose'], '');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('gathering posts the invited farmers', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    final _VisitScript script = _VisitScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('farmer-select-FR-763298575803')));
    await tester.pump();
    await tester.tap(find.text('Plan a visit / gathering (1)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gathering (upto 20)'));
    await tester.pumpAndSettle();
    expect(find.text('Plan a gathering'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('gathering-title')),
        matching: find.byType(TextFormField),
      ),
      'gathering title',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('gathering-venue')),
        matching: find.byType(TextFormField),
      ),
      'kebele meeting',
    );
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Plan gathering'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Plan gathering'));
    await tester.pumpAndSettle();

    expect(find.text('Gathering planned'), findsOneWidget);
    final http.Request post = script.requests.singleWhere(
      (http.Request request) =>
          request.method == 'POST' && request.url.path.endsWith('/gatherings'),
    );
    final Map<String, Object?> body =
        jsonDecode(post.body) as Map<String, Object?>;
    expect(body['user'], 'da@example.com');
    expect(body['title'], 'gathering title');
    expect(body['purpose'], '');
    expect(body['scheduled_date'], _iso(_calendarDay()));
    expect(body['scheduled_time'], _clockMinute());
    expect(body['notify_farmers_sms'], true);
    expect(
      body['client_op_id'],
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(body['location'], <String, Object?>{
      'name': 'kebele meeting',
      'landmark': '',
    });
    expect(body['farmers'], <Object>[
      <String, Object?>{
        'farmer_id': 'FR-763298575803',
        'farmer_name': 'Genet Bekele Mulugeta',
        'phone': '+251977961714',
      },
    ]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('my farmers menu stays on the three destinations', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
              client: _FarmerScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MyFarmersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My farmers'), findsWidgets);
    expect(find.text('Visits'), findsOneWidget);
    expect(find.text('Assignments'), findsOneWidget);
    expect(find.byIcon(Icons.groups), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
    expect(find.byIcon(Icons.assignment), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsNothing);
    expect(find.text('Zewditu Bekele Mulugetaa'), findsNothing);
    expect(find.textContaining('FR-763298575803'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('assignments lists woredas from the master areas registry', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Suresh Saheb',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
      ),
    );
    final _AreaScript script = _AreaScript();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: FarmerAssignmentsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      script.paths,
      containsAll(<String>[
        '/v1/da-services/da-agents',
        '/v1/da-services/assignments',
        '/v1/da-services/farmer-assignments',
      ]),
    );
    expect(script.paths.first, '/v1/da-services/da-agents');
    final int agentsIndex = script.paths.indexOf('/v1/da-services/da-agents');
    expect(script.methods[agentsIndex], 'POST');
    expect(script.bodies[agentsIndex]['limit'], 500);
    expect(script.bodies[agentsIndex]['start'], 0);
    expect(script.bodies[agentsIndex]['include_attendance'], isFalse);
    expect(script.bodies[agentsIndex]['region'], isEmpty);
    expect(script.bodies[agentsIndex]['da_id'], isEmpty);
    final int assignmentsIndex = script.paths.indexOf(
      '/v1/da-services/assignments',
    );
    expect(script.methods[assignmentsIndex], 'GET');
    expect(script.queries[assignmentsIndex]['limit'], '500');
    final int farmersIndex = script.paths.indexOf(
      '/v1/da-services/farmer-assignments',
    );
    expect(script.methods[farmersIndex], 'GET');
    expect(
      script.queries[farmersIndex]['agent'],
      'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
    );
    expect(script.queries[farmersIndex]['limit'], '500');
    expect(script.queries[farmersIndex]['start'], '0');
    expect(
      script.rawQueries[farmersIndex],
      contains('agent=c0e3abdf63a54a8de3af9ef5dba34fc8%40iam.internal'),
    );
    expect(find.text("Couldn't load this list"), findsNothing);
    expect(find.text('Agent assignment'), findsOneWidget);
    expect(find.text('Agent Assignment'), findsNothing);
    expect(find.text('FARMERS ASSIGNED TO ME'), findsOneWidget);
    expect(find.text('Suresh Saheb'), findsWidgets);
    expect(find.text('DA-9627590932'), findsNWidgets(3));
    expect(find.text('Active'), findsNothing);
    expect(find.text('Kebele Assigned:'), findsNothing);
    expect(find.text('Farmer Assigned:'), findsNWidgets(3));
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.text('Bekele Aster Mulugeta'), findsWidgets);
    expect(find.text('Selamawit Dawit Tadesse'), findsWidgets);
    expect(find.text('GB'), findsOneWidget);
    expect(find.text('08 Dec 2026'), findsNothing);
    expect(find.byIcon(Icons.expand_more), findsNWidgets(3));
    expect(find.text('RECENT ASSIGNMENT ACTIVITY'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta assigned to you'), findsOneWidget);
    expect(find.text('8 Dec · 12:08 PM'), findsOneWidget);
    expect(find.text('Lekatit Kebele assigned to you'), findsWidgets);
    expect(find.text('7 Dec'), findsOneWidget);
    expect(find.text('+ Assign Kebele'), findsNothing);

    await tester.tap(find.byIcon(Icons.expand_more).first);
    await tester.pumpAndSettle();
    expect(find.text('08 Dec 2026'), findsOneWidget);
    expect(find.text('07 Dec 2026'), findsNothing);
    expect(find.text('ACTION'), findsOneWidget);
    expect(find.text('View'), findsOneWidget);
    expect(find.text('pushkar saheb'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('08 Dec 2026')).textAlign,
      TextAlign.right,
    );
    expect(
      tester.widget<Text>(find.text('pushkar saheb')).textAlign,
      TextAlign.right,
    );
    expect(tester.widget<Text>(find.text('View')).textAlign, TextAlign.right);
    expect(
      tester.widget<Text>(find.text('ASSIGNED ON')).textAlign,
      isNot(TextAlign.right),
    );

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerProfilePage), findsOneWidget);
    expect(find.text('Farmer profile'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();
    expect(find.byType(FarmerAssignmentsPage), findsOneWidget);
    expect(find.text('Approvals'), findsNothing);

    await tester.enterText(find.byType(TextField), 'bako');
    await tester.pump();
    expect(find.text('Genet Bekele Mulugeta'), findsNothing);
    expect(find.text('Genet Bekele Mulugeta assigned to you'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('No farmer assigned to you yet'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Genet');
    await tester.pump();
    expect(find.text('Genet Bekele Mulugeta'), findsWidgets);
    expect(find.text('Farmer Assigned:'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta assigned to you'), findsOneWidget);
    expect(find.text('Bekele Aster Mulugeta'), findsNothing);
  });

  testWidgets('assignments without farmers hide search and show a card', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Suresh Saheb',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
      ),
    );
    final _AreaScript script = _AreaScript()..noFarmers = true;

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: FarmerAssignmentsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/farmer-assignments'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('No farmer assigned to you yet'), findsOneWidget);
    expect(find.text('Lekatit Kebele assigned to you'), findsWidgets);
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _FarmerScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    queries.add(request.url.queryParameters);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_farmers))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _DetailScript extends http.BaseClient {
  final List<String> paths = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    final String path = request.url.path;
    final Object body = path.endsWith('/details')
        ? _details
        : path.endsWith('/land_details')
        ? _landDetails
        : path.endsWith('/profile')
        ? _profile
        : path.endsWith('/update-status')
        ? _status
        : path.endsWith('/photo')
        ? _photo
        : path.endsWith('/plots')
        ? _plots
        : path.endsWith('/visits')
        ? _visits
        : path.endsWith('/livestock')
        ? _livestock
        : _farmers;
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
    'total_land_area': 2.0,
    'total_plots': 1,
    'record_status': 'ACTIVE',
  },
};

const Map<String, Object?> _landDetails = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'is_list': false,
      'records': <Object>[
        <String, Object?>{'total_land_area': 2.0, 'total_plots': 1},
      ],
    },
    <String, Object?>{
      'is_list': true,
      'records': <Object>[
        <String, Object?>{
          'area_in_hectare': 2.0,
          'current_land_use': 'AGRICULTURAL',
          'land_kebele': null,
          'land_ownership_type': 'OWNER',
          'plot_id': '96c7bc3d-70e6-45aa-9851-589821b84b14',
          'soil_fertility': 'SF_HIGH',
        },
      ],
    },
  ],
};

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
    'total_land_area': 2.0,
    'last_visit_date': null,
    'verification_state': null,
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

const Map<String, Object?> _photo = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'document_id': 'dbef46ff-d9b8-4042-a3c7-60954cec1ad4',
    'photo_url': 'https://example.test/farmer-photo.jpg',
  },
};

const Map<String, Object?> _plots = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'plots': <Object>[
      <String, Object?>{
        'area_in_hectare': 2.0,
        'current_land_use': 'AGRICULTURAL',
        'land_kebele': null,
        'land_ownership_type': 'OWNER',
        'plot_id': '96c7bc3d-70e6-45aa-9851-589821b84b14',
        'soil_fertility': 'SF_HIGH',
      },
    ],
  },
};

const Map<String, Object?> _visits = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{'total': 0, 'visits': <Object>[]},
};

const Map<String, Object?> _livestock = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{'livestock': <Object>[]},
};

class _VisitScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final Object body = sent.method == 'POST'
        ? jsonDecode(sent.body) as Object
        : sent.url.path.endsWith('/plots')
        ? _plots
        : _farmers;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _AddScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final Object body = sent.url.path.endsWith('/beneficiary-segments')
        ? _segments
        : sent.url.path.endsWith('/get_master_data')
        ? _modelMaster(sent)
        : sent.method == 'POST' &&
              sent.url.path.endsWith('/farmer-beneficiaries')
        ? <String, Object?>{
            'status': 'success',
            'message':
                '0 farmer beneficiaries created, 1 already in the segment.',
            'data': <String, Object?>{
              'created': <Object>[],
              'skipped': <Object>['FR-763298575803'],
            },
          }
        : sent.method == 'POST' && sent.url.path.endsWith('/da-agents')
        ? _daAgents
        : sent.url.path.endsWith('/profile')
        ? <String, Object?>{
            ..._profile,
            'data': <String, Object?>{
              ...(_profile['data']! as Map<String, Object?>),
              'zone': 'North Western',
            },
          }
        : sent.url.path.endsWith('/me')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'region': <String, Object?>{'id': 'ET01', 'name': 'Tigray'},
              'zone': <String, Object?>{
                'id': 'ET0101',
                'name': 'North Western',
              },
              'woreda': <String, Object?>{
                'id': 'ET010108',
                'name': 'Shire Endaslasie town',
              },
              'kebele': <String, Object?>{
                'id': 'ET01010805',
                'name': 'Lekatit',
              },
              'user': <String, Object?>{
                'name': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
              },
            },
          }
        : _farmers;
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
        'code': 'ET0102',
        'field_name': 'zone',
        'id': 'ET0102',
        'name': 'Central',
        'parent': 'ET01',
      },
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

Map<String, Object?> _modelAreas(http.BaseRequest request) {
  final String level = request.url.queryParameters['level'] ?? '';
  if (level == 'Kebele') {
    return <String, Object?>{
      'status': 'success',
      'message': 'Success',
      'data': <Object>[
        <String, Object?>{
          'boundary_ref': null,
          'code': 'ET01010805',
          'level': 'Kebele',
          'name_am': 'Lekatit',
          'name_en': 'Lekatit',
          'parent_area': 'ET010108',
        },
        <String, Object?>{
          'boundary_ref': null,
          'code': 'TIG-NW-SHIRE-LEK',
          'level': 'Kebele',
          'name_am': null,
          'name_en': 'Lekatit',
          'parent_area': 'TIG-NW-SHIRE',
        },
      ],
    };
  }
  return <String, Object?>{
    'status': 'success',
    'message': 'Success',
    'data': <Object>[
      <String, Object?>{
        'boundary_ref': null,
        'code': 'ET010108',
        'level': 'Woreda',
        'name_am': null,
        'name_en': 'Shire Endaslasie town',
        'parent_area': 'ET0101',
      },
      <String, Object?>{
        'boundary_ref': null,
        'code': 'TIG-NW-SHIRE',
        'level': 'Woreda',
        'name_am': null,
        'name_en': 'Shire Endaslasie town',
        'parent_area': 'TIG-NW',
      },
    ],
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
    },
  ],
};

class _AreaScript extends http.BaseClient {
  bool noFarmers = false;
  final List<String> paths = <String>[];
  final List<String> methods = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];
  final List<String> rawQueries = <String>[];
  final List<Map<String, Object?>> bodies = <Map<String, Object?>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    methods.add(request.method);
    queries.add(request.url.queryParameters);
    rawQueries.add(request.url.query);
    Map<String, Object?> payload = const <String, Object?>{};
    if (request is http.Request && request.body.isNotEmpty) {
      final Object? decoded = jsonDecode(request.body);
      if (decoded is Map) {
        payload = <String, Object?>{
          for (final MapEntry<Object?, Object?> entry in decoded.entries)
            entry.key.toString(): entry.value,
        };
      }
    }
    bodies.add(payload);
    final String path = request.url.path;
    final Object body = path.endsWith('/da-agents')
        ? _daAgents
        : path.endsWith('/my-team/tree')
        ? _teamTree
        : path.endsWith('/my-team')
        ? _team
        : path.endsWith('/farmer-assignments')
        ? (noFarmers
              ? <String, Object?>{
                  'status': 'success',
                  'data': <String, Object?>{'assignments': <Object>[]},
                }
              : _farmerAssignments)
        : path.endsWith('/assignments')
        ? _kebeleAssignments
        : path.endsWith('/farmers')
        ? _farmers
        : _areas;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _daAgents = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'da_id': 'DA-9627590932',
      'designation': 'DA',
      'farmer_count': 3,
      'full_name': 'Suresh Saheb',
      'kebele': 'Lekatit',
      'name': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
      'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
      'region': 'Tigray',
      'woreda': 'Shire Endaslasie town',
      'zone': 'North Western',
      'specialisation': 'Crop',
      'mobile_number': '+251900000000',
      'fayda_id': 'FY-1',
      'parent_da_hierarchy': null,
      'is_group': false,
    },
  ],
};

const Map<String, Object?> _team = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'agents': <Object>[
      <String, Object?>{
        'da_id': 'DA-9627590932',
        'full_name': 'Suresh Saheb',
        'kebele': 'ET01010805',
        'kebele_name': 'Lekatit',
        'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        'woreda': 'ET010108',
        'woreda_name': 'Shire Endaslasie town',
      },
    ],
    'reports_to': <String, Object?>{
      'full_name': 'pushkar saheb',
      'user': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
    },
    'total': 1,
  },
};

const Map<String, Object?> _teamTree = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'tree': <String, Object?>{
      'da_id': 'DA-8742537582',
      'designation': 'SUPERVISOR',
      'full_name': 'pushkar saheb',
      'user': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
      'reports': <Object>[
        <String, Object?>{
          'da_id': 'DA-9627590932',
          'full_name': 'Suresh Saheb',
          'kebele': 'ET01010805',
          'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
          'reports': <Object>[],
        },
      ],
    },
  },
};

const Map<String, Object?> _kebeleAssignments = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'agent': 'Suresh Saheb',
      'assigned_by': 'pushkar saheb',
      'assignment_id': 'DA-KAS-2026-0000033',
      'assignment_status': 'Effective',
      'da_id': 'DA-9627590932',
      'effective_date': '2026-12-07',
      'farmers': 0,
      'kebele': 'ET01010805',
      'status': 'Active',
      'woreda': 'ET010108',
    },
    <String, Object?>{
      'agent': 'Suresh Saheb',
      'assigned_by': 'Guest',
      'assignment_id': 'DA-KAS-2026-0000005',
      'assignment_status': 'Superseded',
      'da_id': 'DA-9627590932',
      'effective_date': '2026-12-05',
      'farmers': 0,
      'kebele': 'ET01010805',
      'status': 'Active',
      'woreda': 'ET010108',
    },
  ],
};

const Map<String, Object?> _farmerAssignments = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'assignments': <Object>[
      <String, Object?>{
        'agent': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        'agent_name': 'Suresh Saheb',
        'assigned_at': '2026-12-08 12:08:35.783933',
        'assigned_by': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
        'da_id': 'DA-9627590932',
        'farmer_id': 'b9c3b334-6cce-4992-9532-b1ae8064af2a',
        'farmer_name': 'Genet Bekele Mulugeta',
        'id': 'FA-2026-0000039',
        'kebele': 'ET01010805',
      },
      <String, Object?>{
        'agent_name': 'Suresh Saheb',
        'assigned_at': '2026-12-07 20:58:45.725985',
        'assigned_by': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
        'farmer_id': 'e5aee145-2c4a-4e03-bd49-baefc9580415',
        'farmer_name': 'Bekele Aster Mulugeta',
        'id': 'FA-2026-0000035',
      },
      <String, Object?>{
        'agent_name': 'Suresh Saheb',
        'assigned_at': '2026-12-05 19:38:29.128134',
        'assigned_by': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
        'farmer_id': '1f8c4fe6-a324-4b18-9031-94bfce6460b2',
        'farmer_name': 'Selamawit Dawit Tadesse',
        'id': 'FA-2026-0000007',
      },
    ],
    'total': 3,
  },
};

const Map<String, Object?> _assignment = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <String, Object?>{
    'agent': 'Selamawit Tesfaye Girma',
    'assigned_by': null,
    'assignment_id': 'DA-KAS-2026-0000351',
    'assignment_status': 'Effective',
    'da_id': 'DA-5167618350',
    'effective_date': '2026-11-01',
    'farmers': null,
    'kebele': 'ET01010805',
    'kebele_name': 'Lekatit',
    'woreda': 'ET030403',
  },
};

const Map<String, Object?> _areas = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <Map<String, Object?>>[
    <String, Object?>{
      'boundary_ref': null,
      'code': 'ET03-W02',
      'level': 'Woreda',
      'name_am': null,
      'name_en': 'Ankober',
      'parent_area': 'ET03-Z02',
    },
    <String, Object?>{
      'boundary_ref': null,
      'code': 'ET04-W01',
      'level': 'Woreda',
      'name_am': null,
      'name_en': 'Bako Tibe',
      'parent_area': 'ET04-Z01',
    },
    <String, Object?>{
      'boundary_ref': null,
      'code': 'ET040101',
      'level': 'Woreda',
      'name_am': null,
      'name_en': 'Mana Sibu',
      'parent_area': 'ET0401',
    },
    <String, Object?>{
      'boundary_ref': null,
      'code': 'ET010108',
      'level': 'Woreda',
      'name_am': null,
      'name_en': 'Shire Endaslasie town',
      'parent_area': 'ET0101',
    },
    <String, Object?>{
      'boundary_ref': null,
      'code': 'TIG-NW-SHIRE',
      'level': 'Woreda',
      'name_am': null,
      'name_en': 'Shire Endaslasie town',
      'parent_area': 'TIG-NW',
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
        'total_land_hectares': 2,
        'total_plots': 1,
        'registered_at': '2026-11-12 15:48:13.449306',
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

DateTime _calendarDay() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String _iso(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

String _clockMinute() {
  final DateTime now = DateTime.now();
  final String hour = now.hour.toString().padLeft(2, '0');
  final String minute = now.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
