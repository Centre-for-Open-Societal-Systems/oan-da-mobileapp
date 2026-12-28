import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
import 'package:open_agri_net/features/grievances/presentation/da_raise_grievance_page.dart';

void main() {
  Future<void> open(WidgetTester tester, _Script script) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girm',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        kebele: 'ET01010805',
        region: 'Tigray',
      ),
    );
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
          home: DaRaiseGrievancePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<Map<String, Object?>> submit(
    WidgetTester tester,
    _Script script,
  ) async {
    await tester.ensureVisible(hintField('Short title'));
    await tester.enterText(
      hintField('Short title'),
      'A sufficiently long grievance subject',
    );
    await tester.enterText(
      hintField('What happened, where, and when'),
      'A sufficiently long grievance description',
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    return jsonDecode(script.posted.single) as Map<String, Object?>;
  }

  Future<void> choose(WidgetTester tester, String field, String option) async {
    await tester.ensureVisible(find.textContaining(field));
    await tester.tap(find.textContaining(field));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option));
    await tester.pumpAndSettle();
  }

  testWidgets('leaves the type unchosen and submits the first type', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(withProfile: true);
    await open(tester, script);
    expect(find.text('GRIEVANCE TYPE'), findsOneWidget);
    expect(find.text('Select...'), findsOneWidget);
    expect(find.text('Interest Rate Discrepancy'), findsNothing);
    expect(find.text('Other'), findsNothing);

    await tester.ensureVisible(find.textContaining('GRIEVANCE TYPE'));
    await tester.tap(find.textContaining('GRIEVANCE TYPE'));
    await tester.pumpAndSettle();
    expect(find.text('Other'), findsNothing);
    expect(find.text('Interest Rate Discrepancy'), findsOneWidget);
    await tester.tap(find.text('Loan Disbursement Delay'));
    await tester.pumpAndSettle();
    expect(find.text('Loan Disbursement Delay'), findsOneWidget);

    await tester.ensureVisible(find.textContaining('SERVICE CATEGORY'));
    await tester.tap(find.textContaining('SERVICE CATEGORY'));
    await tester.pumpAndSettle();
    expect(find.text('Land and tenure'), findsOneWidget);
    expect(find.text('Land and Tenure'), findsNothing);
    await tester.tap(find.text('Land and tenure'));
    await tester.pumpAndSettle();
    expect(find.text('Select...'), findsOneWidget);
    expect(find.text('Boundary'), findsNothing);

    final Map<String, Object?> posted = await submit(tester, script);
    expect(posted['service_category'], 'Land and tenure');
    expect(posted['grievance_type'], 'Boundary');
  });

  testWidgets('submits Other when the category offers it', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(withProfile: true);
    await open(tester, script);
    await choose(tester, 'SERVICE CATEGORY', 'Other');
    expect(find.text('Select...'), findsOneWidget);

    final Map<String, Object?> posted = await submit(tester, script);
    expect(posted['service_category'], 'Other');
    expect(posted['grievance_type'], 'Other');
  });

  testWidgets('keeps a chosen type when the same category is picked', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(withProfile: true);
    await open(tester, script);
    await choose(tester, 'GRIEVANCE TYPE', 'Loan Disbursement Delay');
    await choose(tester, 'SERVICE CATEGORY', 'Credit');
    expect(find.text('Loan Disbursement Delay'), findsOneWidget);

    final Map<String, Object?> posted = await submit(tester, script);
    expect(posted['grievance_type'], 'Loan Disbursement Delay');
  });

  testWidgets(
    'merged category keeps the original category of a selected type',
    (WidgetTester tester) async {
      final _Script script = _Script(withProfile: true);
      await open(tester, script);
      await tester.ensureVisible(find.textContaining('SERVICE CATEGORY'));
      await tester.tap(find.textContaining('SERVICE CATEGORY'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Land and tenure'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.textContaining('GRIEVANCE TYPE'));
      await tester.tap(find.textContaining('GRIEVANCE TYPE'));
      await tester.pumpAndSettle();
      expect(find.text('Boundary'), findsOneWidget);
      expect(find.text('BOUNDARY'), findsNothing);
      await tester.tap(find.text('Boundary Dispute'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(hintField('Short title'));
      await tester.enterText(
        hintField('Short title'),
        'A sufficiently long grievance subject',
      );
      await tester.enterText(
        hintField('What happened, where, and when'),
        'A sufficiently long grievance description',
      );
      await tester.pump();
      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      final Map<String, Object?> posted =
          jsonDecode(script.posted.single) as Map<String, Object?>;
      expect(posted['service_category'], 'Land and Tenure');
      expect(posted['grievance_type'], 'Boundary Dispute');
    },
  );

  test('removes repeated grievance tickets and preserves distinct tickets', () {
    final List<DaGrievanceTicket> tickets = grievancesFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'items': <Object?>[
            <String, Object?>{'ticket_number': 'GR-1', 'subject': 'Same issue'},
            <String, Object?>{'ticket_number': 'GR-1', 'subject': 'Same issue'},
            <String, Object?>{'ticket_number': 'GR-2', 'subject': 'Same issue'},
          ],
        },
      },
    );
    expect(tickets.map((DaGrievanceTicket ticket) => ticket.ticketId), <String>[
      'GR-1',
      'GR-2',
    ]);
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

Finder hintField(String hint) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is TextField && widget.decoration?.hintText == hint,
  );
}

class _Script extends http.BaseClient {
  _Script({this.withProfile = false});

  final bool withProfile;
  final List<String> paths = <String>[];
  final List<String> methods = <String>[];
  final List<String> posted = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    methods.add(request.method);
    queries.add(request.url.queryParameters);
    if (request is http.MultipartRequest) {
      posted.add(jsonEncode(request.fields));
    } else if (request is http.Request && request.method == 'POST') {
      posted.add(request.body);
    }
    final String path = request.url.path;
    final String parent = request.url.queryParameters['parent'] ?? '';
    final String field = request.url.queryParameters['field_name'] ?? '';
    final Object body = request.method == 'POST'
        ? _created
        : path.endsWith('/options')
        ? _options
        : path.endsWith('/get_master_data')
        ? _master(field, parent)
        : path.endsWith('/farmers')
        ? _emptyList
        : path.endsWith('/profile/my_profile') && withProfile
        ? _profile
        : _me;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _created = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <String, Object?>{
    'message': 'Grievance submitted',
    'sync_state': 'synced',
    'ticket_id': '2-004-0006-0',
    'ticket_number': '2-004-0006-0',
  },
};

const Map<String, Object?> _me = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'user': <String, String>{
      'name': 'Selamawit Tesfaye Girm',
      'phone': '+251 91 234 5678',
    },
    'agent': <String, String>{'kebele': 'Kutaber', 'woreda': 'woreda-ET030403'},
  },
};

const Map<String, Object?> _options = <String, Object?>{
  'data': <String, Object?>{
    'service_categories': <Object>[
      <String, Object?>{'category_name': 'Credit', 'sort_order': 1},
      <String, Object?>{'category_name': 'Land and tenure', 'sort_order': 2},
      <String, Object?>{'category_name': 'Land and Tenure', 'sort_order': 3},
      <String, Object?>{'category_name': 'Other', 'sort_order': 4},
    ],
    'grievance_types': <Object>[
      <String, Object?>{
        'service_category': 'Credit',
        'type_name': 'Interest Rate Discrepancy',
      },
      <String, Object?>{
        'service_category': 'Credit',
        'type_name': 'Loan Disbursement Delay',
      },
      <String, Object?>{
        'service_category': 'Land and tenure',
        'type_name': 'Boundary',
      },
      <String, Object?>{
        'service_category': 'Land and Tenure',
        'type_name': 'BOUNDARY',
      },
      <String, Object?>{
        'service_category': 'Land and Tenure',
        'type_name': 'Boundary Dispute',
      },
      <String, Object?>{'service_category': 'Other', 'type_name': 'General'},
      <String, Object?>{'service_category': 'Other', 'type_name': 'Other'},
    ],
    'submitter_types': <Object>[
      <String, Object?>{'code': 'DA', 'type_name': 'Development Agent'},
    ],
  },
};

Map<String, Object?> _master(String field, String parent) {
  final List<Map<String, Object?>> rows = switch (field) {
    'zone' when parent == 'ET01' => <Map<String, Object?>>[
      _geo('ET0101', 'North Western', 'zone', parent),
    ],
    'zone' => <Map<String, Object?>>[
      _geo('ET1401', 'Addis Ababa', 'zone', parent),
      _geo('ET1402', 'Addis Ketema Subcity', 'zone', parent),
      _geo('ET1407', 'Yeka Subcity', 'zone', parent),
    ],
    'woreda' when parent == 'ET0101' => <Map<String, Object?>>[
      _geo('ET010108', 'Shire Endaslasie town', 'woreda', parent),
    ],
    'woreda' => <Map<String, Object?>>[
      _geo('ET140108', 'Addis Ketema Sub City', 'woreda', parent),
      _geo('ET140107', 'Yeka Sub City', 'woreda', parent),
    ],
    'kebele' when parent == 'ET010108' => <Map<String, Object?>>[
      _geo('ET01010805', 'Lekatit', 'kebele', parent),
    ],
    'kebele' => <Map<String, Object?>>[
      _geo('ET140108101008', '8', 'kebele', parent),
    ],
    _ => <Map<String, Object?>>[
      _geo('ET14', 'Addis Ababa', 'region', 'ET'),
      _geo('ET03', 'Amhara', 'region', 'ET'),
      _geo('ET04', 'Oromia', 'region', 'ET'),
      _geo('ET01', 'Tigray', 'region', 'ET'),
    ],
  };
  return <String, Object?>{'status': 'success', 'data': rows};
}

Map<String, Object?> _geo(
  String code,
  String name,
  String field,
  String parent,
) {
  return <String, Object?>{
    'code': code,
    'field_name': field,
    'id': code,
    'name': name,
    'parent': parent,
    'sort_order': 0,
  };
}

const Map<String, Object?> _emptyList = <String, Object?>{
  'status': 'success',
  'data': <Object>[],
};

const Map<String, Object?> _profile = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'profile': <String, Object?>{
      'full_name': 'Selamawit Tesfaye Girm',
      'alternate_number': '+251911222666',
      'mobile': '0911234432',
      'region_name': 'Tigray',
      'zone_name': 'North Western',
      'woreda_name': 'Shire Endaslasie town',
      'kebele': 'ET01010805',
      'kebele_name': 'Lekatit',
      'da_id': 'DA-5167618350',
    },
  },
};
