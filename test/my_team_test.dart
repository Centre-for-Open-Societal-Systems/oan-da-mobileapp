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
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/teams/data/team_export.dart';
import 'package:open_agri_net/features/teams/presentation/advisor_detail_page.dart';
import 'package:open_agri_net/features/teams/presentation/my_team_page.dart';

void main() {
  test('download names include the export time', () {
    expect(
      stampedDownloadName('advisors.csv', DateTime(2026, 11, 20, 17, 30, 45)),
      'advisors-20261120-173045.csv',
    );
  });

  testWidgets('my teams opens the empty team and the advisor directory', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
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

    await tester.ensureVisible(find.text('My teams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My teams'));
    await tester.pumpAndSettle();

    expect(find.byType(MyTeamPage), findsOneWidget);
    expect(find.text('Advisors'), findsOneWidget);
    expect(find.text('No team members yet'), findsOneWidget);
    expect(
      find.text(
        'You will see your Kebele colleagues here once the DA Registry lists them in your Woreda.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Advisors'));
    await tester.pumpAndSettle();
    expect(find.byType(AdvisorsPage), findsOneWidget);
    expect(find.text('Dr. Alemayehu Bekele'), findsOneWidget);
    expect(find.text('ADV-0101'), findsOneWidget);
    expect(find.text('Bekele Gutema'), findsOneWidget);
    expect(find.text('Horticulture'), findsOneWidget);

    await tester.tap(find.text('Dr. Alemayehu Bekele'));
    await tester.pumpAndSettle();
    expect(find.text('MOA UNIT'), findsOneWidget);
    expect(find.text('View'), findsOneWidget);

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.byType(AdvisorDetailPage), findsOneWidget);
    expect(find.text('TA'), findsOneWidget);
    expect(find.text('Animal Health Directorate'), findsOneWidget);
    expect(find.text('Oromia'), findsOneWidget);
    expect(find.text('+251 91 245 6630'), findsOneWidget);
    expect(find.text('getachew.t@moa.gov.et'), findsOneWidget);
    expect(find.text('Call advisor'), findsOneWidget);
    expect(find.text('Email advisor'), findsOneWidget);
    expect(find.textContaining('neither the DA registry'), findsOneWidget);

    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();
    expect(find.byType(AdvisorsPage), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'irrigation');
    await tester.pump();
    expect(find.text('Meseret Haile'), findsOneWidget);
    expect(find.text('Dr. Alemayehu Bekele'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('my team lists experts from the registry', (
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
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _ExpertsScript script = _ExpertsScript();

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
          home: MyTeamPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.requests, hasLength(1));
    final http.BaseRequest request = script.requests.single;
    expect(request.method, 'GET');
    expect(request.url.path, '/v1/da-services/experts');
    expect(request.url.queryParameters['limit'], '200');
    expect(request.url.queryParameters['start'], '0');
    expect(find.text('No team members yet'), findsNothing);
    expect(find.text('yash yash'), findsOneWidget);
    expect(find.text('DA-7239732784'), findsOneWidget);
    expect(find.text('Crop production'), findsOneWidget);
    expect(find.text('Selamawit Dawit'), findsOneWidget);
    expect(find.text('DA-2760751524'), findsOneWidget);
    expect(find.text('Horticulture'), findsOneWidget);
    expect(find.text('Aster Mulugeta'), findsOneWidget);
    expect(find.text('Livestock'), findsOneWidget);
    expect(find.text('Bekele Mulugeta'), findsOneWidget);
    expect(find.text('Natural resources'), findsOneWidget);

    await tester.tap(find.text('Selamawit Dawit'));
    await tester.pumpAndSettle();
    expect(find.text('ET01'), findsOneWidget);
    expect(find.text('ET0101'), findsOneWidget);
    expect(find.text('ET010108'), findsOneWidget);
    expect(find.text('ET01010805'), findsOneWidget);
    expect(find.text('+251925577406'), findsOneWidget);
    expect(find.text('selamawit.dawit@example.org'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'aster');
    await tester.pump();
    expect(find.text('Aster Mulugeta'), findsOneWidget);
    expect(find.text('yash yash'), findsNothing);
    expect(find.text('Selamawit Dawit'), findsNothing);
    expect(find.text('Bekele Mulugeta'), findsNothing);
  });

  testWidgets('advisors load, search, and filter from the registry', (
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
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _ExpertsScript script = _ExpertsScript();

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
          home: AdvisorsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.BaseRequest list = script.requests.single;
    expect(list.method, 'GET');
    expect(list.url.path, '/v1/da-services/advisors');
    expect(list.url.queryParameters['limit'], '500');
    expect(list.url.queryParameters['start'], '0');
    expect(find.text('Selamawit Dawit'), findsOneWidget);
    expect(find.text('Dr. Alemayehu Bekele'), findsNothing);

    await tester.enterText(find.byType(TextField), 'DA-3037392369');
    await tester.pumpAndSettle();
    expect(script.requests.last.url.queryParameters['q'], 'DA-3037392369');
    expect(
      script.requests.last.url.queryParameters.containsKey('limit'),
      isFalse,
    );

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune).first);
    await tester.pumpAndSettle();
    expect(find.text('Advanced Filters'), findsOneWidget);
    expect(find.text('All Specialisations'), findsOneWidget);
    expect(find.text('All Status'), findsWidgets);

    await tester.tap(find.text('All Status').first);
    await tester.pumpAndSettle();
    expect(find.text('On leave'), findsOneWidget);
    await tester.tap(find.text('On leave'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All woredas').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ET010108').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    final Map<String, String> applied =
        script.requests.last.url.queryParameters;
    expect(script.requests.last.url.path, '/v1/da-services/advisors');
    expect(applied['status'], 'On leave');
    expect(applied['woreda'], 'ET010108');
    expect(applied.containsKey('q'), isFalse);
    expect(applied.containsKey('limit'), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('advisor view uses the directory record', (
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
    final _AdvisorsScript script = _AdvisorsScript();
    final List<Uri> links = <Uri>[];
    final List<String> exports = <String>[];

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
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdvisorsPage(
            openExternal: (Uri uri) async {
              links.add(uri);
            },
            shareExport: (String filename, List<int> bytes) async {
              exports.add('$filename\n${utf8.decode(bytes)}');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.BaseRequest list = script.requests.single;
    expect(list.method, 'GET');
    expect(list.url.path, '/v1/da-services/advisors');
    expect(list.url.queryParameters['limit'], '500');
    expect(find.text('Raju'), findsOneWidget);
    expect(find.text('ADV-0424'), findsOneWidget);
    expect(find.text('Crop protection'), findsOneWidget);
    expect(find.text('Dr. Alemayehu Bekele'), findsNothing);

    await tester.tap(find.text('Raju'));
    await tester.pumpAndSettle();
    expect(find.text('MOA UNIT'), findsOneWidget);
    expect(find.text('Crop MoA'), findsOneWidget);
    expect(find.text('et-11232'), findsOneWidget);
    expect(find.text('+251 91 234 5678'), findsOneWidget);
    expect(find.text('20 Nov 2026, 12:36'), findsOneWidget);

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.byType(AdvisorDetailPage), findsOneWidget);
    final http.BaseRequest detail = script.requests.last;
    expect(detail.method, 'GET');
    expect(detail.url.path, '/v1/da-services/advisors/ADV-0424');
    expect(detail.url.queryParameters, isEmpty);
    expect(find.text('R'), findsOneWidget);
    expect(find.text('Crop protection'), findsWidgets);
    expect(find.text('Crop MoA'), findsOneWidget);
    expect(find.text('et-3424242'), findsOneWidget);
    expect(find.text('test@gmail.com'), findsOneWidget);
    expect(find.text('Call advisor'), findsOneWidget);

    await tester.tap(find.text('Call advisor'));
    await tester.pumpAndSettle();
    expect(links.single, Uri.parse('tel:+251912345678'));

    await tester.tap(find.text('Email advisor'));
    await tester.pumpAndSettle();
    expect(links.last, Uri.parse('mailto:test@gmail.com'));

    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('list-download')));
    await tester.pumpAndSettle();
    expect(find.text('CSV file (.csv)'), findsOneWidget);
    expect(find.text('PDF document (.pdf)'), findsOneWidget);
    expect(find.text('Excel spreadsheet (.xlsx)'), findsOneWidget);
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    expect(exports.single, contains('advisors.csv'));
    expect(exports.single, contains('Raju'));
    expect(exports.single, contains('ADV-0424'));
    expect(exports.single, contains('Crop protection'));
    expect(exports.single, contains('test@gmail.com'));
  });
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _ExpertsScript extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_experts))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _experts = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <Map<String, Object?>>[
    <String, Object?>{
      'active_status': 'Active',
      'da_id': 'DA-7239732784',
      'email': 'yash88@gmail.com',
      'full_name': 'yash yash',
      'kebele': 'ET01010801',
      'language': null,
      'phone': '0911234574',
      'region': 'ET01',
      'specialisation': 'Crop production',
      'woreda': 'ET010108',
      'zone': 'ET0101',
    },
    <String, Object?>{
      'active_status': 'Active',
      'da_id': 'DA-2760751524',
      'email': 'selamawit.dawit@example.org',
      'full_name': 'Selamawit Dawit',
      'kebele': 'ET01010805',
      'language': null,
      'phone': '0925577406',
      'region': 'ET01',
      'specialisation': 'Horticulture',
      'woreda': 'ET010108',
      'zone': 'ET0101',
    },
    <String, Object?>{
      'active_status': 'Active',
      'da_id': 'DA-3037392369',
      'email': 'aster.mulugeta@example.org',
      'full_name': 'Aster Mulugeta',
      'kebele': 'ET01010805',
      'language': null,
      'phone': '0964815374',
      'region': 'ET01',
      'specialisation': 'Livestock',
      'woreda': 'ET010108',
      'zone': 'ET0101',
    },
    <String, Object?>{
      'active_status': 'Active',
      'da_id': 'DA-9391695175',
      'email': 'bekele.mulugeta@example.org',
      'full_name': 'Bekele Mulugeta',
      'kebele': 'ET01010805',
      'language': null,
      'phone': '0936065802',
      'region': 'ET01',
      'specialisation': 'Natural resources',
      'woreda': 'ET010108',
      'zone': 'ET0101',
    },
  ],
  'meta': <String, Object?>{
    'limit': 200,
    'start': 0,
    'total': 4,
    'by_specialisation': <String, int>{
      'Crop production': 1,
      'Horticulture': 1,
      'Livestock': 1,
      'Natural resources': 1,
    },
  },
};

class _AdvisorsScript extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final Object body = request.url.path.endsWith('/ADV-0424')
        ? _advisor
        : _advisors;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _advisors = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <Map<String, Object?>>[
    <String, Object?>{
      'availability': '',
      'email': 'test@gmail.com',
      'expertise': 'Crop protection',
      'id': 'ADV-0424',
      'name': 'Raju',
      'phone': '+251 91 234 5678',
      'region': 'et-11232',
      'status': 'Active',
      'unit': 'Crop MoA',
      'updated_at': '2026-11-20 12:36:04',
      'woreda': 'et-3424242',
    },
  ],
  'meta': <String, Object?>{'limit': 500, 'start': 0, 'total': 1},
};

const Map<String, Object?> _advisor = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <String, Object?>{
    'availability': '',
    'email': 'test@gmail.com',
    'expertise': 'Crop protection',
    'id': 'ADV-0424',
    'name': 'Raju',
    'phone': '+251 91 234 5678',
    'region': 'et-11232',
    'status': 'Active',
    'unit': 'Crop MoA',
    'updated_at': '2026-11-20 12:36:04',
    'woreda': 'et-3424242',
  },
};

class _QuietHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async => const DaHomeSnapshot();
}
