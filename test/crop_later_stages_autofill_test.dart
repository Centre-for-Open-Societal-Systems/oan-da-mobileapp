import 'dart:async';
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
import 'package:open_agri_net/features/reports/domain/crop_intake.dart';
import 'package:open_agri_net/features/reports/presentation/crop_registry_intake_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_fields.dart';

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

  Map<String, dynamic> last(_Script script) =>
      (script.saved.last['section_payload'] as List<dynamic>).first
          as Map<String, dynamic>;

  Future<void> choose(WidgetTester tester, String current, String value) async {
    await tester.ensureVisible(find.text(current).first);
    await tester.tap(find.text(current).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(value).last);
    await tester.tap(find.text(value).last);
    await tester.pumpAndSettle();
  }

  List<Map<String, dynamic>> payload(_Script script, String id) =>
      (script.saved.lastWhere(
                (Map<String, dynamic> s) => s['section_id'] == id,
              )['section_payload']
              as List<dynamic>)
          .cast<Map<String, dynamic>>();

  for (final String stage in <String>['cultivation', 'sowing', 'harvesting']) {
    testWidgets('$stage autofills data from completed planning', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script()..stage = stage;
      await open(tester, script, stage: stage);
      expect(find.text('1234567890123456'), findsOneWidget);
      await next(tester);
      expect(find.text('9.25'), findsOneWidget);
      expect(find.text('38.75'), findsOneWidget);
      await next(tester);
      expect(find.text('Xaafii'), findsWidgets);

      await next(tester);
      final List<Map<String, dynamic>> rows = payload(
        script,
        'cropsown_${stage == 'harvesting' ? 'harvest' : stage}_details_section_01',
      );
      expect(rows, hasLength(2));
      expect(rows[0]['land_id'], 'LAND-001');
      expect(rows[0]['commodity'], 'teff');
      expect(rows[0]['local_name'], 'Xaafii');
      expect(rows[0]['scientific_name'], 'Eragrostis tef');
      expect(rows[0]['water_source'], 'WS_RAIN');
      expect(rows[0].containsKey('cultivation_type'), isFalse);
      expect(rows[1]['land_id'], 'LAND-002');
      expect(rows[1]['commodity'], 'maize');
      expect(rows[1]['local_name'], 'Boqqolloo');
      if (stage == 'cultivation') {
        expect(rows[0]['actual_crop_area'], 2);
        expect(rows[0]['actual_seed_qty'], 8);
        expect(rows[0]['actual_fertilizer_type'], 'FERT_UREA');
      } else if (stage == 'sowing') {
        expect(rows[0]['area_sown'], 2);
        expect(rows[0]['fertilizer_type'], 'FERT_UREA');
        expect(rows[0]['cluster_name'], 'Planned cluster');
      } else {
        expect(rows[0]['area_harvested'], 2);
        expect(rows[0]['qty_harvested'], 12);
      }

      final Map<String, dynamic> first = payload(
        script,
        'crop_farmer_lookup',
      ).first;
      expect(first['crop_year'], '2026');
      expect(first['production_season'], 'SEASON_MEHER');

      await next(tester);
      final Map<String, dynamic> cluster = last(script);
      expect(cluster['cluster_name'], 'Planned cluster');
      expect(cluster['primary_commodity'], 'teff');
    });
  }

  testWidgets('uses registered planning data', (WidgetTester tester) async {
    final _Script script = _Script()..registered = true;
    await open(tester, script, stage: 'cultivation');
    await next(tester);
    await next(tester);
    await next(tester);
    final List<Map<String, dynamic>> rows = payload(
      script,
      'cropsown_cultivation_details_section_01',
    );
    expect(rows.first['local_name'], 'Xaafii');
  });

  testWidgets('changing crop clears data belonging to previous crop', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await open(tester, script, stage: 'cultivation');
    await next(tester);
    await next(tester);
    await choose(tester, 'Teff', 'Maize');
    await next(tester);
    final List<Map<String, dynamic>> rows = payload(
      script,
      'cropsown_cultivation_details_section_01',
    );
    expect(rows.first['commodity'], 'maize');
    expect(rows.first.containsKey('local_name'), isFalse);
    expect(rows.first['scientific_name'], 'Zea mays');
    expect(rows.first['land_id'], 'LAND-001');
  });

  testWidgets('manual edits and cleared fields are preserved', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await open(tester, script, stage: 'cultivation');
    await next(tester);
    await next(tester);
    await tester.enterText(_fieldInput('Local Name').first, 'Edited name');
    await tester.enterText(_fieldInput('Water source').first, '');
    await tester.pumpAndSettle();
    await next(tester);
    final List<Map<String, dynamic>> rows = payload(
      script,
      'cropsown_cultivation_details_section_01',
    );
    expect(rows.first['local_name'], 'Edited name');
    expect(rows.first.containsKey('water_source'), isFalse);
  });

  testWidgets('failed history request allows manual entry', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..failHistory = true;
    await open(tester, script, stage: 'sowing');
    await next(tester);
    await next(tester);
    expect(find.text('Enter Land ID'), findsOneWidget);
    await tester.enterText(_fieldInput('Land ID').first, 'LAND-001');
    await tester.pumpAndSettle();
    await tester.enterText(_fieldInput('Local Name').first, 'Manual');
    await next(tester);
    expect(last(script)['local_name'], 'Manual');
  });

  testWidgets('livestock does not load crop planning data', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await open(tester, script, stage: 'cultivation', formName: 'livestock');
    expect(script.paths.where((String p) => p.contains('/farmers/')), isEmpty);
  });
}

Finder _fieldInput(String label) {
  return find.descendant(
    of: find.byWidgetPredicate(
      (Widget widget) => widget is ReportFieldLabel && widget.label == label,
    ),
    matching: find.byType(TextField),
  );
}

class _Script extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, dynamic>> saved = <Map<String, dynamic>>[];
  String stage = 'cultivation';
  bool farmerCoordinates = true;
  String historyLand = 'LAND-001';
  String historyCrop = 'CROP_TEFF';
  bool registered = false;
  bool failHistory = false;
  Completer<void>? gate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    paths.add(path);
    Object body = <String, Object?>{'data': <String, Object?>{}};
    if (path.endsWith('/crops')) {
      if (failHistory) {
        return http.StreamedResponse(
          Stream<List<int>>.value(utf8.encode('{"message":"Unavailable"}')),
          500,
          headers: const <String, String>{'content-type': 'application/json'},
        );
      }
      final Map<String, String> query = request.url.queryParameters;
      final List<Object?> sections = <Object?>[
        <String, Object?>{
          'section_id': 'crop_farmer_lookup',
          'records': <Object?>[
            <String, Object?>{
              'fayda_fan_id': '1234567890123456',
              'crop_year': '2026',
              'production_season': 'SEASON_MEHER',
            },
          ],
        },
        <String, Object?>{
          'section_id': 'cropsown_cropsown_location_section_03',
          'records': <Object?>[
            <String, Object?>{'latitude': 9.25, 'longitude': 38.75},
          ],
        },
        <String, Object?>{
          if (registered)
            'section_register_id': '0c0343ca-bac1-5c41-ae5d-72476fa21033'
          else
            'section_id': 'cropsown_planning_details_section_01',
          'records': <Object?>[
            <String, Object?>{
              'land_id': 'LAND-001',
              'commodity': 'CROP_TEFF',
              'local_name': 'Xaafii',
              'growth_duration_days': 95,
              'expected_yield': 12,
              'planned_area': 2,
              'planned_seed_qty': 8,
              'planned_fertilizer_type': 'Urea',
              'water_source': 'WS_RAIN',
              'season': 'SEASON_MEHER',
            },
            <String, Object?>{
              'land_id': 'LAND-002',
              'commodity': 'maize',
              'local_name': 'Boqqolloo',
              'planned_area': 1,
            },
          ],
        },
        <String, Object?>{
          if (registered)
            'section_register_id': '62098187-a3f7-517a-be6d-b25da981153e'
          else
            'section_id': 'cropsown_cluster_details_section_01',
          'records': <Object?>[
            <String, Object?>{
              'land_id': 'LAND-001',
              'cluster_name': 'Planned cluster',
              'primary_commodity': 'teff',
              'cluster_plan': 2,
            },
          ],
        },
      ];
      if (query.containsKey('submission_id') ||
          query.containsKey('internal_record_id')) {
        body = <String, Object?>{
          'data': <String, Object?>{
            'sections': query['submission_id'] == 'draft-1'
                ? <Object?>[
                    <String, Object?>{
                      'section_id': 'cropsown_planning_details_section_01',
                      'records': <Object?>[
                        <String, Object?>{
                          'land_id': 'LAND-001',
                          'commodity': 'maize',
                          'local_name': 'Draft crop',
                        },
                      ],
                    },
                  ]
                : sections,
          },
        };
      } else if (query['source'] == 'submission' && !registered) {
        body = <String, Object?>{
          'data': <String, Object?>{
            'crops': <Object?>[
              <String, Object?>{
                'submission_id': 'draft-1',
                'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
                'draft_status': 'DRAFT',
                'last_updated_at': '2026-12-27',
              },
              <String, Object?>{
                'submission_id': 'previous-1',
                'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
                'draft_status': 'FINAL',
                'last_updated_at': '2026-12-26',
              },
            ],
          },
        };
      } else if (query['source'] == 'register' && registered) {
        body = <String, Object?>{
          'data': <String, Object?>{
            'crops': <Object?>[
              <String, Object?>{'internal_record_id': 'register-1'},
            ],
          },
        };
      } else {
        body = <String, Object?>{
          'data': <String, Object?>{'crops': <Object?>[]},
        };
      }
    } else if (path == '/v1/da-services/registry_intake_form') {
      if (request.method == 'POST') {
        final String text = await request.finalize().bytesToString();
        saved.add(jsonDecode(text) as Map<String, dynamic>);
        body = <String, Object?>{
          'data': <String, Object?>{'submission_id': 'submission-1'},
        };
      } else {
        body = _stageForm(stage);
      }
    } else if (path == '/v1/da-services/farmers/farmer-1/details') {
      body = <String, Object?>{
        'data': <String, Object?>{
          'record_name': 'First Farmer',
          'foundational_id': '1234567890123456',
          if (farmerCoordinates) 'latitude': 14.4651878,
          if (farmerCoordinates) 'longitude': 37.8674749,
          'land_ownership': 'owner',
          'seed_type': 'LOCAL',
          'geo_code_hierarchy_json': <String, Object?>{
            'hierarchy': <Object?>[
              <String, Object?>{
                'level_mnemonic': 'region',
                'level_value_id': 'ET01',
              },
            ],
          },
        },
      };
    } else if (path == '/v1/da-services/farmers/farmer-1/land_details') {
      body = <String, Object?>{
        'data': <Object?>[
          <String, Object?>{
            'is_list': true,
            'records': <Object?>[
              <String, Object?>{
                'record_name': 'LAND-001',
                'area_in_hectare': 3,
                'latitude': null,
                'longitude': null,
                'soil_fertility': 'SF_MEDIUM',
                'commodity': 'teff',
                'water_source': 'WS_RAIN',
              },
              <String, Object?>{
                'record_name': 'LAND-002',
                'land_id': 'ALT-LAND-2',
                'area_in_hectare': 4,
                'latitude': 10.5,
                'longitude': 38.5,
                'land_ownership_type': 'tenant',
                'water_source': 'WS_WELL',
              },
            ],
          },
        ],
      };
    } else if (path.endsWith('/get_master_data')) {
      final String field = request.url.queryParameters['field_name'] ?? '';
      final Map<String, List<Object?>> data = <String, List<Object?>>{
        'CROP_COMMODITY': <Object?>[
          <String, Object?>{
            'id': 'teff',
            'code': 'teff',
            'name': 'Teff',
            'attributes': <String, Object?>{
              'category': 'cereals',
              'scientific_name': 'Eragrostis tef',
            },
          },
          <String, Object?>{
            'id': 'maize',
            'code': 'maize',
            'name': 'Maize',
            'attributes': <String, Object?>{
              'category': 'cereals',
              'scientific_name': 'Zea mays',
            },
          },
        ],
        'FERTILIZER_TYPE': <Object?>[
          <String, Object?>{
            'id': 'FERT_UREA',
            'code': 'FERT_UREA',
            'name': 'Urea',
          },
        ],
        'CROP_SEASON': <Object?>[
          <String, Object?>{
            'id': 'SEASON_MEHER',
            'code': 'SEASON_MEHER',
            'name': 'Meher',
            'attributes': <String, Object?>{
              'start_day': 1,
              'start_month': 6,
              'end_day': 30,
              'end_month': 9,
            },
          },
        ],
      };
      body = <String, Object?>{'data': data[field] ?? <Object?>[]};
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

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

Map<String, Object?> _column(
  String key,
  String label, {
  String widget = 'text',
  bool readOnly = false,
  String source = '',
}) => <String, Object?>{
  'column-key': key,
  'widget': widget,
  'widget-label': label,
  'widget-readonly': readOnly,
  if (source.isNotEmpty)
    'widget-data-source': <String, Object?>{
      'type': 'api',
      'params': <String, Object?>{
        'data_type': 'attribute',
        'attribute_id': source,
      },
    },
};

Map<String, Object?> _stageForm(String stage) {
  final String name = stage == 'harvesting' ? 'harvest' : stage;
  return <String, Object?>{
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
                  'widget-label': 'Fayda ID',
                },
                <String, Object?>{
                  'widget': 'text',
                  'widget-id': 'crop_year',
                  'widget-label': 'Crop year',
                },
                <String, Object?>{
                  'widget': 'text',
                  'widget-id': 'production_season',
                  'widget-label': 'Production season',
                },
              ]),
              _section(
                'cropsown_cropsown_location_section_03',
                'Crop location',
                2,
                <Object?>[
                  <String, Object?>{
                    'widget': 'geo-hierarchy',
                    'widget-id': 'location',
                  },
                  <String, Object?>{
                    'widget': 'oan-geo-point',
                    'widget-id': 'point',
                  },
                ],
              ),
              _section(
                'cropsown_${name}_details_section_01',
                'Crop details',
                3,
                <Object?>[
                  <String, Object?>{
                    'widget': 'dialog-table',
                    'widget-data-columns': <Object?>[
                      <String, Object?>{
                        ..._column('land_id', 'Land ID'),
                        'widget-required': true,
                      },
                      _column(
                        'commodity',
                        'Crop',
                        widget: 'select',
                        source: 'CROP_COMMODITY',
                      ),
                      _column('local_name', 'Local Name'),
                      _column('scientific_name', 'Scientific name'),
                      _column('water_source', 'Water source'),
                      _column('cultivation_type', 'Cultivation type'),
                      if (stage == 'cultivation') ...<Object?>[
                        _column(
                          'actual_crop_area',
                          'Actual area',
                          widget: 'number',
                        ),
                        _column(
                          'actual_seed_qty',
                          'Seed quantity',
                          widget: 'number',
                        ),
                        _column(
                          'actual_fertilizer_type',
                          'Fertilizer',
                          widget: 'select',
                          source: 'FERTILIZER_TYPE',
                        ),
                      ],
                      if (stage == 'sowing') ...<Object?>[
                        _column('area_sown', 'Area sown', widget: 'number'),
                        _column(
                          'fertilizer_type',
                          'Fertilizer',
                          widget: 'select',
                          source: 'FERTILIZER_TYPE',
                        ),
                        _column('cluster_name', 'Cluster name'),
                      ],
                      if (stage == 'harvesting') ...<Object?>[
                        _column(
                          'area_harvested',
                          'Area harvested',
                          widget: 'number',
                        ),
                        _column(
                          'qty_harvested',
                          'Quantity harvested',
                          widget: 'number',
                        ),
                      ],
                    ],
                  },
                ],
                list: true,
              ),
              _section(
                'cropsown_cultivation_cluster_details_section_01',
                'Cluster Information Details',
                4,
                <Object?>[
                  <String, Object?>{
                    'widget': 'dialog-table',
                    'widget-data-columns': <Object?>[
                      _column('land_id', 'Land ID'),
                      _column('cluster_name', 'Cluster name'),
                      _column(
                        'primary_commodity',
                        'Primary commodity',
                        widget: 'select',
                        source: 'CROP_COMMODITY',
                      ),
                    ],
                  },
                ],
                list: true,
              ),
              _section('end', 'End', 5, <Object?>[]),
            ],
          },
        ],
      },
    },
  };
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
