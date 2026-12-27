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

  Future<void> openPlanning(WidgetTester tester, _Script script) async {
    await open(tester, script);
    expect(script.paths.where((String p) => p.endsWith('/crops')), isEmpty);
    await next(tester);
    await next(tester);
  }

  Future<void> choose(WidgetTester tester, String current, String value) async {
    await tester.ensureVisible(find.text(current).first);
    await tester.tap(find.text(current).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(value).last);
    await tester.tap(find.text(value).last);
    await tester.pumpAndSettle();
  }

  testWidgets('fetches local name and remaining fields for matching crop', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID LAND-001');

    expect(find.text('Xaafii'), findsOneWidget);
    await next(tester);
    final Map<String, dynamic> land =
        script.saved.lastWhere(
              (Map<String, dynamic> s) =>
                  s['section_id'] == 'cropsown_planning_details_section_01',
            )['section_payload'][0]
            as Map<String, dynamic>;
    expect(land['local_name'], 'Xaafii');
    expect(land['growth_duration_days'], 95);
    expect(land['expected_yield'], 12);
    expect(land['planned_fertilizer_type'], 'FERT_UREA');
    expect(land['water_source'], 'WS_RAIN');
    expect(land.containsKey('planned_labor'), isFalse);
    expect(land.containsKey('planned_seed_qty'), isFalse);

    expect(find.text('Previous cluster'), findsOneWidget);
    await next(tester);
    final Map<String, dynamic> cluster = last(script);
    expect(cluster['cluster_name'], 'Previous cluster');
    expect(cluster['primary_commodity'], 'teff');
  });

  testWidgets('selects previous crop only for the matching land', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    script.historyLand = 'ALT-LAND-2';
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID ALT-LAND-2');
    expect(find.text('Xaafii'), findsOneWidget);
    await next(tester);
    final Map<String, dynamic> land = last(script);
    expect(land['land_id'], 'LAND-002');
    expect(land['commodity'], 'teff');
  });

  testWidgets('changing crop removes previous automatic crop values', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID LAND-001');
    expect(find.text('Xaafii'), findsOneWidget);

    await choose(tester, 'Teff', 'Maize');
    expect(find.text('Xaafii'), findsNothing);
    await next(tester);
    final Map<String, dynamic> land = last(script);
    expect(land['commodity'], 'maize');
    expect(land.containsKey('local_name'), isFalse);
    expect(land.containsKey('expected_yield'), isFalse);
    expect(land['scientific_name'], 'Zea mays');
  });

  testWidgets('delayed data preserves manual edits and cleared fields', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..gate = Completer<void>();
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID LAND-001');

    await tester.enterText(
      find.widgetWithText(TextField, 'Eragrostis tef'),
      '',
    );
    final Finder localField = _fieldInput('Local Name');
    await tester.ensureVisible(localField);
    await tester.enterText(localField, 'My local name');
    await tester.pump();

    script.gate!.complete();
    await tester.pumpAndSettle();
    await next(tester);
    final Map<String, dynamic> land = last(script);
    expect(land['local_name'], 'My local name');
    expect(land.containsKey('scientific_name'), isFalse);
    expect(land['growth_duration_days'], 95);
  });

  testWidgets('uses registered crop data when submissions are empty', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..registered = true;
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID LAND-001');
    expect(find.text('Xaafii'), findsOneWidget);
  });

  testWidgets('failed history request leaves manual entry available', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..failHistory = true;
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID LAND-001');
    final Finder localField = _fieldInput('Local Name');
    await tester.ensureVisible(localField);
    await tester.enterText(localField, 'Entered locally');
    await next(tester);
    final Map<String, dynamic> land = last(script);
    expect(land['local_name'], 'Entered locally');
    expect(land['scientific_name'], 'Eragrostis tef');
  });

  testWidgets('does not copy crop data from a different crop or land', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..historyCrop = 'maize';
    script.historyLand = 'OTHER-LAND';
    await openPlanning(tester, script);
    await choose(tester, 'Select Land ID', 'Land ID LAND-001');
    await next(tester);
    final Map<String, dynamic> land = last(script);
    expect(land['commodity'], 'teff');
    expect(land.containsKey('local_name'), isFalse);
    expect(land.containsKey('expected_yield'), isFalse);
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
      if (gate != null) {
        await gate!.future;
      }
      if (failHistory) {
        return http.StreamedResponse(
          Stream<List<int>>.value(utf8.encode('{"message":"Unavailable"}')),
          500,
          headers: const <String, String>{'content-type': 'application/json'},
        );
      }
      final Map<String, String> query = request.url.queryParameters;
      final Map<String, Object?> detail = <String, Object?>{
        'tabs': <Object?>[
          <String, Object?>{
            'records': <Object?>[
              <String, Object?>{
                'section_id': 'cropsown_planning_details_section_01',
                'records': <Object?>[
                  <String, Object?>{
                    'land_id': historyLand,
                    'commodity': historyCrop,
                    'local_name': 'Xaafii',
                    'growth_duration_days': 95,
                    'expected_yield': 12,
                    'planned_fertilizer_type': 'Urea',
                    'planned_labor': null,
                    'water_source': 'WS_WELL',
                  },
                ],
              },
              <String, Object?>{
                'section_id': 'cropsown_cluster_details_section_01',
                'records': <Object?>[
                  <String, Object?>{
                    'land_id': historyLand,
                    'cluster_name': 'Previous cluster',
                  },
                ],
              },
            ],
          },
        ],
      };
      if (query.containsKey('submission_id') ||
          query.containsKey('internal_record_id')) {
        body = <String, Object?>{'data': detail};
      } else if (query['source'] == 'submission' && !registered) {
        body = <String, Object?>{
          'data': <String, Object?>{
            'crops': <Object?>[
              <String, Object?>{'submission_id': 'previous-1'},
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
        body = _form;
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
                'widget-id': 'crop_year',
                'widget-label': 'Crop year',
                'widget-data-default': '2026',
              },
              <String, Object?>{
                'widget': 'text',
                'widget-id': 'production_season',
                'widget-label': 'Production season',
                'widget-data-default': 'SEASON_MEHER',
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
              'cropsown_planning_details_section_01',
              'Crop Planning Details',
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
                      'land_area',
                      'Total land area',
                      widget: 'number',
                      readOnly: true,
                    ),
                    _column('ownership_type', 'Ownership', readOnly: true),
                    _column(
                      'soil_fertility_type',
                      'Soil fertility',
                      readOnly: true,
                    ),
                    _column('region', 'Region', readOnly: true),
                    _column('latitude', 'Latitude', readOnly: true),
                    _column('longitude', 'Longitude', readOnly: true),
                    _column(
                      'season',
                      'Season',
                      widget: 'select',
                      source: 'CROP_SEASON',
                    ),
                    _column('start_gc', 'Start date', widget: 'date'),
                    _column('end_gc', 'End date', widget: 'date'),
                    _column('crop_category', 'Crop category'),
                    _column(
                      'commodity',
                      'Crop',
                      widget: 'select',
                      source: 'CROP_COMMODITY',
                    ),
                    _column('scientific_name', 'Scientific name'),
                    _column('local_name', 'Local Name'),
                    _column(
                      'growth_duration_days',
                      'Growth duration',
                      widget: 'number',
                    ),
                    _column(
                      'expected_yield',
                      'Expected yield',
                      widget: 'number',
                    ),
                    _column(
                      'planned_labor',
                      'Planned labour',
                      widget: 'number',
                    ),
                    _column(
                      'planned_seed_qty',
                      'Planned seed quantity',
                      widget: 'number',
                    ),
                    _column(
                      'planned_fertilizer_type',
                      'Fertilizer',
                      widget: 'select',
                      source: 'FERTILIZER_TYPE',
                    ),
                    _column('planned_area', 'Planned area', widget: 'number'),
                    _column('crop_latitude', 'Crop latitude', readOnly: true),
                    _column('crop_longitude', 'Crop longitude', readOnly: true),
                    _column('water_source', 'Water source'),
                    _column('seed_class', 'Seed type'),
                  ],
                },
              ],
              list: true,
            ),
            _section(
              'cropsown_cluster_details_section_01',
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

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
