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
    await tester.tap(find.textContaining('Save & Next'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'planning fills Fayda and submits the selected plot record name',
    (WidgetTester tester) async {
      final _Script script = _Script();
      await open(tester, script);

      expect(find.text('1234567890123456'), findsOneWidget);
      expect(
        script.paths,
        contains('/v1/da-services/farmers/farmer-1/details'),
      );
      expect(
        script.paths,
        contains('/v1/da-services/farmers/farmer-1/land_details'),
      );

      await next(tester);
      expect(
        (script.saved.first['section_payload'] as List<dynamic>).first,
        containsPair('fayda_fan_id', '1234567890123456'),
      );
      expect(find.byType(AppSelectMenu), findsOneWidget);
      expect(
        tester
            .widgetList<EditableText>(find.byType(EditableText))
            .where((EditableText field) => !field.readOnly),
        isEmpty,
      );

      await tester.tap(find.text('Select Land ID'));
      await tester.pumpAndSettle();
      expect(find.text('Land ID LAND-001'), findsOneWidget);
      expect(find.text('Land ID LAND-002'), findsOneWidget);
      await tester.tap(find.text('Land ID LAND-002'));
      await tester.pumpAndSettle();

      await next(tester);
      final Map<String, dynamic> land =
          (script.saved.last['section_payload'] as List<dynamic>).first
              as Map<String, dynamic>;
      expect(land['land_id'], 'LAND-002');
      expect(land['land_area'], 2);

      expect(find.text('LAND-002'), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );
      await next(tester);
      expect(
        (script.saved.last['section_payload'] as List<dynamic>).first,
        containsPair('land_id', 'LAND-002'),
      );
    },
  );

  testWidgets(
    'planning displays the plot land ID and submits its record name',
    (WidgetTester tester) async {
      final _Script script = _Script()..distinctLandId = true;
      await open(tester, script);
      await next(tester);
      await tester.tap(find.text('Select Land ID'));
      await tester.pumpAndSettle();
      expect(find.text('Land ID TL81000001'), findsOneWidget);
      expect(find.text('Land ID LAND-002'), findsOneWidget);
      await tester.tap(find.text('Land ID TL81000001'));
      await tester.pumpAndSettle();
      expect(find.text('Land ID TL81000001'), findsOneWidget);
      await next(tester);
      expect(
        (script.saved.last['section_payload'] as List<dynamic>).first,
        containsPair('land_id', 'LAND-001'),
      );
    },
  );

  testWidgets('planning uses the selected farmer Fayda when details omit it', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..detailsFayda = null;
    await open(tester, script, foundationalId: '6543210987654321');
    expect(find.text('6543210987654321'), findsOneWidget);
  });

  testWidgets('planning falls back to Fayda from farmer crop records', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..detailsFayda = null;
    await open(tester, script);
    expect(find.text('1111222233334444'), findsOneWidget);
  });

  testWidgets('changing farmer loads that farmer and clears previous land', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await open(tester, script);
    await next(tester);
    await tester.tap(find.text('Select Land ID'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Land ID LAND-002'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second Farmer'));
    await tester.pumpAndSettle();

    expect(find.text('9999888877776666'), findsOneWidget);
    expect(find.text('1234567890123456'), findsNothing);
    await next(tester);
    expect(find.byType(AppSelectMenu), findsOneWidget);
    expect(
      tester
          .widgetList<EditableText>(find.byType(EditableText))
          .where((EditableText field) => !field.readOnly),
      isEmpty,
    );
    await tester.tap(find.text('Select Land ID'));
    await tester.pumpAndSettle();
    expect(find.text('Land ID LAND-OTHER'), findsOneWidget);
    expect(find.text('Land ID LAND-002'), findsNothing);
    await tester.tap(find.text('Land ID LAND-OTHER'));
    await tester.pumpAndSettle();
    await next(tester);
    expect(
      (script.saved.last['section_payload'] as List<dynamic>).first,
      containsPair('land_id', 'LAND-OTHER'),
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
      final _Script script = _Script();
      await open(tester, script, stage: stage, formName: formName);
      expect(
        script.paths.any((String path) => path.contains('/farmers/')),
        formName == 'cropsown',
      );
      await next(tester);
      expect(find.byType(AppSelectMenu), findsNothing);
      expect(find.text('Enter Land ID'), findsOneWidget);
    });
  }
}

class _Script extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, dynamic>> saved = <Map<String, dynamic>>[];
  String? detailsFayda = '1234567890123456';
  bool distinctLandId = false;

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
        body = _form;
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
          'fayda_fan_id': detailsFayda,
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
}) => <String, Object?>{
  'section_id': id,
  'section_order': order,
  'section_register_id': 'register-$id',
  'is_list': list,
  'section_ui_schema': <String, Object?>{
    'section-title': title,
    'section-required-for-submit': true,
    'panels': <Object?>[
      <String, Object?>{'widgets': widgets},
    ],
  },
};

final Map<String, Object?> _form = <String, Object?>{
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
                      'column-key': 'land_id',
                      'widget': 'text',
                      'widget-label': 'Land ID',
                      'widget-required': true,
                    },
                    <String, Object?>{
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
