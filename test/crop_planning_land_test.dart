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
import 'package:open_agri_net/core/widgets/app_select_menu.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/reports/domain/crop_intake.dart';
import 'package:open_agri_net/features/reports/presentation/crop_registry_intake_page.dart';

import 'crop_intake_helpers.dart';

const String _first = 'Land ID internal-1 · Owner · Adi Hageray';
const String _second = 'Land ID internal-2 · Tenant · Adi Hageray';

void main() {
  Future<void> open(
    WidgetTester tester,
    _Script script, {
    String stage = 'planning',
    String formName = 'cropsown',
    String foundationalId = '',
  }) async {
    tester.view.physicalSize = const Size(500, 1400);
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
        token: 'token-1',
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
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CropRegistryIntakePage(
            form: CropSownForm(
              formId: 'form-1',
              mnemonic: 'Crop $stage intake',
              description: '$stage intake form',
              registerId: 'register-1',
              registerMnemonic: 'CropSown',
            ),
            farmer: RegistryFarmer(
              farmerId: 'farmer-1',
              name: 'First Farmer',
              regId: 'FR-1',
              kebele: '',
              woreda: '',
              region: '',
              phone: '',
              foundationalId: foundationalId,
            ),
            formName: formName,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.textContaining('Next Step'));
    await tester.pumpAndSettle();
  }

  testWidgets('planning fills Fayda and submits the selected land', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await open(tester, script);

    expect(find.text('1234567890123456'), findsOneWidget);
    expect(script.paths, contains('/v1/da-services/farmers/farmer-1/details'));
    expect(
      script.paths,
      contains('/v1/da-services/farmers/farmer-1/land_details'),
    );

    await next(tester);
    await addRow(tester);
    expect(find.byType(AppSelectMenu), findsOneWidget);

    await tester.tap(find.text('Choose a land'));
    await tester.pumpAndSettle();
    expect(find.text(_first), findsOneWidget);
    expect(find.text(_second), findsOneWidget);
    await tester.tap(find.text(_second));
    await tester.pumpAndSettle();

    await next(tester);
    await addRow(tester);
    final Finder clusterLand = find.byType(EditableText);
    expect(
      tester.widget<EditableText>(clusterLand).controller.text,
      'internal-2',
    );
    await tester.enterText(clusterLand, 'internal-1');
    expect(script.saved, isEmpty);
    await submitIntake(tester);
    expect(
      sentRows(script.saved, 'crop_farmer_lookup').first,
      containsPair('fayda_fan_id', '1234567890123456'),
    );
    final Map<String, dynamic> land = sentRows(
      script.saved,
      'cropsown_planning_details_section_01',
    ).first;
    expect(land['land_id'], 'internal-2');
    expect(land['land_area'], 2);
    expect(
      sentRows(script.saved, 'cropsown_cluster_details_section_01').first,
      containsPair('land_id', 'internal-1'),
    );
  });

  testWidgets('planning displays and submits the land ID of the plot', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..distinctLandId = true;
    await open(tester, script);
    await next(tester);
    await addRow(tester);
    await tester.tap(find.text('Choose a land'));
    await tester.pumpAndSettle();
    expect(
      find.text('Land ID TL81000001 · Owner · Adi Hageray'),
      findsOneWidget,
    );
    expect(find.text(_second), findsOneWidget);
    await tester.tap(find.text('Land ID TL81000001 · Owner · Adi Hageray'));
    await tester.pumpAndSettle();
    expect(
      find.text('Land ID TL81000001 · Owner · Adi Hageray'),
      findsOneWidget,
    );
    await submitIntake(tester);
    expect(
      sentRows(script.saved, 'cropsown_planning_details_section_01').first,
      containsPair('land_id', 'TL81000001'),
    );
  });

  testWidgets('planning uses the selected farmer Fayda when details omit it', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..detailsFayda = null;
    await open(tester, script, foundationalId: '6543210987654321');
    expect(find.text('6543210987654321'), findsOneWidget);
  });

  testWidgets('planning does not take Fayda from earlier crop records', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..detailsFayda = null;
    await open(tester, script);
    expect(find.text('1111222233334444'), findsNothing);
  });

  testWidgets('planning selects the only land and fills its area', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..singleLand = true;
    await open(tester, script);
    await next(tester);
    await addRow(tester);
    expect(find.text(_first), findsOneWidget);
    expect(find.text('Choose a land'), findsNothing);
    expect(find.text('0'), findsWidgets);
    await submitIntake(tester);
    expect(
      sentRows(script.saved, 'cropsown_planning_details_section_01').first,
      containsPair('land_id', 'internal-1'),
    );
  });

  testWidgets('changing farmer loads that farmer and clears previous land', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await open(tester, script);
    await next(tester);
    await addRow(tester);
    await tester.tap(find.text('Choose a land'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_second));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second Farmer'));
    await tester.pumpAndSettle();

    expect(find.text('9999888877776666'), findsOneWidget);
    expect(find.text('1234567890123456'), findsNothing);
    await next(tester);
    await addRow(tester);
    expect(find.byType(AppSelectMenu), findsOneWidget);
    expect(find.text('Land ID internal-3 · Other Kebele'), findsOneWidget);
    expect(find.text(_second), findsNothing);
    await submitIntake(tester);
    expect(
      sentRows(script.saved, 'cropsown_planning_details_section_01').first,
      containsPair('land_id', 'internal-3'),
    );
  });

  for (final (String stage, String formName) in <(String, String)>[
    ('cultivation', 'cropsown'),
    ('sowing', 'cropsown'),
    ('harvesting', 'cropsown'),
    ('planning', 'livestock'),
  ]) {
    testWidgets('$formName $stage keeps the existing land input', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script()..landRules = false;
      await open(tester, script, stage: stage, formName: formName);
      expect(
        script.paths.any((String path) => path.contains('/farmers/')),
        isFalse,
      );
      await next(tester);
      if (formName == 'cropsown') {
        await addRow(tester);
      }
      expect(find.byType(AppSelectMenu), findsNothing);
      expect(
        find.text(formName == 'cropsown' ? 'Enter land id' : 'Enter Land ID'),
        findsOneWidget,
      );
    });
  }
}

class _Script extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, dynamic>> saved = <Map<String, dynamic>>[];
  String? detailsFayda = '1234567890123456';
  bool distinctLandId = false;
  bool landRules = true;
  bool singleLand = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    paths.add(path);
    Object body = <String, Object?>{'data': <String, Object?>{}};
    if (path == '/v1/da-services/registry_intake_form') {
      if (request.method == 'POST') {
        final String text = await request.finalize().bytesToString();
        saved.add(jsonDecode(text) as Map<String, dynamic>);
        body = <String, Object?>{
          'data': <String, Object?>{'submission_id': 'submission-1'},
        };
      } else {
        body = _form(landRules: landRules);
      }
    } else if (path == '/v1/da-services/farmers') {
      body = <String, Object?>{
        'data': <Object?>[
          <String, Object?>{
            'internal_record_id': 'farmer-2',
            'functional_record_id': 'FR-2',
            'record_name': 'Second Farmer',
            'record_status': 'ACTIVE',
          },
        ],
      };
    } else if (path == '/v1/da-services/farmers/farmer-1/details') {
      body = <String, Object?>{
        'data': <String, Object?>{
          'record_name': 'First Farmer',
          'foundational_id': detailsFayda,
        },
      };
    } else if (path == '/v1/da-services/farmers/farmer-2/details') {
      body = <String, Object?>{
        'data': <String, Object?>{
          'record_name': 'Second Farmer',
          'foundational_id': '9999888877776666',
        },
      };
    } else if (path == '/v1/da-services/farmers/farmer-1/land_details') {
      body = _land(<Object?>[
        <String, Object?>{
          'record_name': 'LAND-001',
          if (distinctLandId) 'land_id': 'TL81000001',
          'internal_record_id': 'internal-1',
          'current_land_use': 'AGRICULTURAL',
          'area_in_hectare': 0,
          'land_kebele': 'Adi Hageray',
          'land_ownership_type': 'OWNER',
        },
        if (!singleLand)
          <String, Object?>{
            'record_name': 'LAND-002',
            'internal_record_id': 'internal-2',
            'current_land_use': 'GRAZING',
            'area_in_hectare': 2,
            'land_kebele': 'Adi Hageray',
            'land_ownership_type': 'TENANT',
          },
      ]);
    } else if (path == '/v1/da-services/farmers/farmer-2/land_details') {
      body = _land(<Object?>[
        <String, Object?>{
          'record_name': 'LAND-OTHER',
          'internal_record_id': 'internal-3',
          'current_land_use': 'FOREST',
          'area_in_hectare': 3,
          'land_kebele': 'Other Kebele',
        },
      ]);
    } else if (path == '/v1/da-services/farmers/FR-1/crops') {
      body = <String, Object?>{
        'data': <String, Object?>{
          'crops': <Object?>[
            <String, Object?>{
              'submission_id': 'crop-1',
              'display_fields': <Object?>[
                <String, Object?>{
                  'field_name': 'fayda_fan_id',
                  'value': '1111222233334444',
                },
              ],
            },
          ],
        },
      };
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

Map<String, Object?> _land(List<Object?> plots) => <String, Object?>{
  'data': <Object?>[
    <String, Object?>{
      'is_list': false,
      'records': <Object?>[
        <String, Object?>{'record_name': 'Farmer summary'},
      ],
    },
    <String, Object?>{'is_list': true, 'records': plots},
  ],
};

Map<String, Object?> _section(
  String id,
  String title,
  int order,
  List<Object?> widgets, {
  bool list = false,
  bool required = true,
}) => <String, Object?>{
  'section_id': id,
  'section_order': order,
  'section_register_id': 'register-$id',
  'is_list': list,
  'section_ui_schema': <String, Object?>{
    'section-title': title,
    'section-required-for-submit': required,
    'panels': <Object?>[
      <String, Object?>{'widgets': widgets},
    ],
  },
};

/// The planning form, with the land rules web reads when [landRules] is set.
Map<String, Object?> _form({required bool landRules}) => <String, Object?>{
  'data': <String, Object?>{
    'form_id': 'form-1',
    'form_name': 'cropsown',
    'intake_form': <String, Object?>{
      'tabs': <Object?>[
        <String, Object?>{
          'sections': <Object?>[
            _section('crop_farmer_lookup', 'Farmer lookup', 1, <Object?>[
              <String, Object?>{
                'widget': 'text',
                'widget-id': 'farmer_id',
                'widget-label': 'Farmer ID',
              },
              <String, Object?>{
                'widget': 'text',
                'widget-id': 'fayda_fan_id',
                'widget-label': 'Fayda Alias Number (FAN)',
              },
            ]),
            _section(
              'cropsown_planning_details_section_01',
              'Crop Planning Details',
              2,
              <Object?>[
                <String, Object?>{
                  'widget': 'dialog-table',
                  'widget-data-columns': <Object?>[
                    <String, Object?>{
                      if (landRules) 'oan-land-picker': true,
                      'column-key': 'land_id',
                      'widget': 'text',
                      'widget-label': 'Land ID',
                      'widget-required': true,
                    },
                    <String, Object?>{
                      if (landRules) 'oan-fill': 'land',
                      'column-key': 'land_area',
                      'widget': 'number',
                      'widget-label': 'Total land area',
                      'widget-readonly': true,
                    },
                  ],
                },
              ],
              list: true,
            ),
            _section(
              'cropsown_cluster_details_section_01',
              'Cluster Information Details',
              3,
              <Object?>[
                <String, Object?>{
                  'widget': 'dialog-table',
                  'widget-data-columns': <Object?>[
                    <String, Object?>{
                      'column-key': 'land_id',
                      'widget': 'text',
                      'widget-label': 'Land ID',
                      'widget-required': true,
                    },
                  ],
                },
              ],
              list: true,
              required: false,
            ),
          ],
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
