import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';
import 'package:open_agri_net/features/reports/domain/crop_plan_options.dart';
import 'package:open_agri_net/features/reports/domain/farmer_crops.dart';

void main() {
  test('farmer crops keep submissions and the register row', () {
    final FarmerCropList? list = farmerCropListFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'farmer_id': 'FR-913731039093',
        'crops': <Object?>[
          <String, Object?>{
            'application_reference': '2026NOV03-247353',
            'submission_id': '3ce71005-66c8-4f80-b3b5-2d85939e07cb',
            'draft_status': 'FINAL',
            'approval_status': 'PENDING',
            'display_fields': <Object?>[
              <String, Object?>{
                'field_name': 'farmer_id',
                'order': 1,
                'value': 'FR-913731039093',
              },
              <String, Object?>{
                'field_name': 'fayda_fan_id',
                'order': 2,
                'value': '5837291046283715',
              },
              <String, Object?>{
                'field_name': 'region_name',
                'order': 3,
                'value': 'Et02',
              },
              <String, Object?>{
                'field_name': 'zone_name',
                'order': 4,
                'value': 'ET0202',
              },
              <String, Object?>{
                'field_name': 'woreda_name',
                'order': 5,
                'value': 'ET020203',
              },
              <String, Object?>{
                'field_name': 'kebele_name',
                'order': 6,
                'value': 'ET02020302',
              },
              <String, Object?>{
                'field_name': 'crop_year',
                'order': 7,
                'value': '2026',
              },
              <String, Object?>{
                'field_name': 'status',
                'order': 8,
                'value': 'DRAFT',
              },
            ],
          },
          <String, Object?>{
            'application_reference': '2026NOV02-365001',
            'submission_id': '82a79413-f770-4281-aefb-47cf6fa9c320',
            'draft_status': 'DRAFT',
            'approval_status': 'PENDING',
            'display_fields': <Object?>[
              <String, Object?>{
                'field_name': 'fayda_fan_id',
                'order': 2,
                'value': '5837291046283715',
              },
              <String, Object?>{
                'field_name': 'region_name',
                'order': 3,
                'value': null,
              },
              <String, Object?>{
                'field_name': 'crop_year',
                'order': 7,
                'value': null,
              },
              <String, Object?>{
                'field_name': 'status',
                'order': 8,
                'value': null,
              },
            ],
          },
          <String, Object?>{
            'application_reference': '2026NOV02-234408',
            'submission_id': 'a49d787d-0431-4645-8ef3-748cae493ddc',
            'draft_status': 'FINAL',
            'approval_status': 'APPROVED',
            'display_fields': <Object?>[
              <String, Object?>{
                'field_name': 'region_name',
                'order': 3,
                'value': 'Tigray',
              },
              <String, Object?>{
                'field_name': 'zone_name',
                'order': 4,
                'value': 'North Western',
              },
              <String, Object?>{
                'field_name': 'woreda_name',
                'order': 5,
                'value': 'Laelay Koraro',
              },
              <String, Object?>{
                'field_name': 'kebele_name',
                'order': 6,
                'value': null,
              },
              <String, Object?>{
                'field_name': 'crop_year',
                'order': 7,
                'value': '2026',
              },
            ],
          },
          <String, Object?>{
            'functional_record_id': 'REG/S1/2026/28979',
            'record_name': 'FR-913731039093',
            'display_fields': <Object?>[
              <String, Object?>{
                'field_name': 'region_name',
                'order': 3,
                'value': 'Tigray',
              },
            ],
          },
        ],
      },
    });
    final List<FarmerCrop> crops = list!.crops;

    expect(list.farmerId, 'FR-913731039093');
    expect(crops, hasLength(4));
    expect(crops.first.reference, '2026NOV03-247353');
    expect(crops.first.submissionId, '3ce71005-66c8-4f80-b3b5-2d85939e07cb');
    expect(crops.first.draftStatus, 'FINAL');
    expect(crops.first.faydaId, '5837291046283715');
    expect(crops.first.year, '2026');
    expect(crops.first.place, 'Et02 · ET0202 · ET020203 · ET02020302');
    expect(crops.first.shown, <String>[
      '5837291046283715',
      'Et02',
      'ET0202',
      'ET020203',
      'ET02020302',
      '2026',
      'DRAFT',
    ]);
    expect(crops[1].place, isEmpty);
    expect(crops[1].year, isEmpty);
    expect(crops[1].faydaId, '5837291046283715');
    expect(crops[2].approvalStatus, 'APPROVED');
    expect(crops[2].place, 'Tigray · North Western · Laelay Koraro');
    expect(crops.last.opens, isFalse);
    expect(crops.last.reference, 'REG/S1/2026/28979');

    final CropFieldValues values = cropValuesFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'tabs': <Object?>[
          <String, Object?>{
            'records': <Object?>[
              <String, Object?>{
                'section_id': 'crop_farmer_lookup',
                'records': <Object?>[
                  <String, Object?>{'farmer_id': 'FR-913731039093'},
                ],
              },
              <String, Object?>{
                'section_id': 'cropsown_planning_details_section_01',
                'records': <Object?>[
                  <String, Object?>{
                    'land_id': '14',
                    'season': 'SEASON_BELG',
                    'is_plot_not_registered': false,
                    'cluster_details': null,
                  },
                ],
              },
            ],
          },
        ],
      },
    });
    expect(
      values.value('cropsown_planning_details_section_01', 'season'),
      'SEASON_BELG',
    );
    expect(values.value('crop_farmer_lookup', 'land_id'), '14');
    expect(
      values.value('crop_farmer_lookup', 'is_plot_not_registered'),
      'false',
    );

    final CropPlanFill plan = cropPlanFromValues(
      cropValuesFromResponse(<String, Object?>{
        'data': <String, Object?>{
          'tabs': <Object?>[
            <String, Object?>{
              'records': <Object?>[
                <String, Object?>{
                  'section_id': 'cropsown_planning_details_section_01',
                  'records': <Object?>[
                    <String, Object?>{
                      'land_id': 'TEST-LAND-e3e6b34dd142',
                      'is_plot_not_registered': true,
                      'plot_category': 'ANNUAL_CROP',
                      'ownership_type': 'OWNER',
                      'land_area': '2',
                      'soil_fertility_type': 'SF_HIGH',
                      'region': 'ET01',
                      'season': 'SEASON_MEHER',
                      'start_gc': '2026-01-01',
                      'commodity': 'CROP_TEFF',
                      'crop_category': 'CROPCAT_CEREAL',
                      'local_name': 'Synthetic maize',
                      'planned_date': '2026-11-13',
                      'seed_variety': 'VAR_TEFF_QUNCHO',
                      'planned_fertilizer_type': 'FERT_UREA',
                      'water_source': 'WS_RAINFED',
                      'da_name': 'Api Officer',
                    },
                  ],
                },
                <String, Object?>{
                  'section_id': 'cropsown_cluster_details_section_01',
                  'records': <Object?>[
                    <String, Object?>{
                      'cluster_name': 'Synthetic Cluster odogldennbecelhi',
                      'establishing_date': '2026-08-05',
                      'primary_commodity': 'CROP_TEFF',
                      'secondary_commodity': 'CROP_TEFF',
                      'fpc_type': 'GREEN',
                      'leader': 'Synthetic Leader',
                      'cluster_area_timad': '8',
                    },
                  ],
                },
              ],
            },
          ],
        },
      }),
    );
    expect(plan.text['landId'], 'TEST-LAND-e3e6b34dd142');
    expect(plan.text['cultLandId'], 'TEST-LAND-e3e6b34dd142');
    expect(plan.text['sowLandId'], 'TEST-LAND-e3e6b34dd142');
    expect(plan.text['harLandId'], 'TEST-LAND-e3e6b34dd142');
    expect(plan.picked['cultCrop'], 'Teff');
    expect(plan.picked['harCrop'], 'Teff');
    expect(plan.text['landArea'], '2');
    expect(plan.text['startGc'], '01/01/2026');
    expect(plan.text['plannedGc'], '13/11/2026');
    expect(plan.text['localName'], 'Synthetic maize');
    expect(plan.text['daName'], 'Api Officer');
    expect(plan.text['establishedGc'], '05/08/2026');
    expect(plan.text['fpcName'], 'Synthetic Cluster odogldennbecelhi');
    expect(plan.text['timad'], '8');
    expect(plan.picked['plotRegistered'], 'false');
    final Map<String, Object?> payload = cropPlanningPayload(
      farmerId: 'FR-906129387150',
      faydaId: '9000423455013585',
      cropYear: '2026',
      regionId: 'ET01',
      regionName: 'Tigray',
      zoneId: 'ET0101',
      zoneName: 'North Western',
      woredaId: 'ET010101',
      woredaName: 'Tahtay Adiyabo',
      kebeleId: 'ET01010101',
      kebeleName: 'Adi Hageray',
      text: plan.text,
      picked: plan.picked,
    );
    expect(payload['form'], 'planning');
    final List<Object?> sections = payload['sections']! as List<Object?>;
    final Map<String, Object?> planning =
        ((sections[3]! as Map<String, Object?>)['records']! as List<Object?>)
                .single
            as Map<String, Object?>;
    expect(planning['land_id'], 'TEST-LAND-e3e6b34dd142');
    expect(planning['season'], 'SEASON_MEHER');
    expect(planning['commodity'], 'CROP_TEFF');
    expect(planning['soil_fertility_type'], 'SF_HIGH');
    expect(planning['start_gc'], '2026-01-01');
    expect(planning['planned_date'], '2026-11-13');
    expect(planning['is_plot_registered'], isFalse);
    final Map<String, Object?> harvest = cropHarvestPayload(
      farmerId: 'FR-906129387150',
      faydaId: '9000423455013585',
      cropYear: '2026',
      seasonId: 'meher',
      landId: '96c7bc3d-70e6-45aa-9851-589821b84b14',
      commodity: 'Emmer Wheat',
      harvestDate: '18/11/2026',
      qtyHarvested: '2',
    );
    expect(harvest['form'], 'harvesting');
    final List<Object?> harvestSections = harvest['sections']! as List<Object?>;
    expect(
      (harvestSections[1]! as Map<String, Object?>)['section_id'],
      'cropsown_common_intake_season_section_01',
    );
    final Map<String, Object?> harvestRecord =
        ((harvestSections[2]! as Map<String, Object?>)['records']!
                    as List<Object?>)
                .single
            as Map<String, Object?>;
    expect(harvestRecord['commodity'], 'CROP_EMMER_WHEAT');
    expect(harvestRecord['harvest_date'], '2026-11-18');
    expect(harvestRecord['qty_harvested'], 2);
    expect(harvestRecord['land_id'], '96c7bc3d-70e6-45aa-9851-589821b84b14');
    expect(plan.picked['plotCategory'], 'ANNUAL_CROP');
    expect(plan.picked['soil'], 'High');
    expect(plan.picked['planRegion'], 'ET01');
    expect(plan.picked['season'], 'meher');
    expect(plan.picked['crop'], 'Teff');
    expect(plan.picked['category'], 'Cereal');
    expect(plan.picked['variety'], 'Teff Quncho');
    expect(plan.picked['fertilizer'], 'Urea');
    expect(plan.picked['water'], 'Rainfed');
    expect(plan.picked['primary'], 'Teff');
    expect(plan.picked['secondary'], 'Teff');
    expect(plan.picked['fpcType'], 'GREEN');
    expect(plan.picked['leader'], 'Synthetic Leader');
  });

  testWidgets('submit crop report loads crops and the stage forms', (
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
        token: 'token-1',
        sessionId: 'agent-session',
        csrfToken: 'csrf-1',
        pending: false,
      ),
    );
    final _CropScript script = _CropScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
          onboardingCompletedProvider.overrideWithBuild(
            (Ref ref, OnboardingNotifier notifier) => true,
          ),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pump();

    await _show(tester, find.text('Crop sown survey'));
    await tester.tap(find.text('Crop sown survey').hitTestable());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'FR-913731039093');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/farmers'));
    expect(
      script.paths,
      contains('/v1/da-services/farmers/FR-913731039093/plots'),
    );
    expect(
      script.paths,
      contains('/v1/da-services/farmers/FR-913731039093/crops'),
    );
    expect(
      script.queries.any(
        (Map<String, String> query) => query['source'] == 'submission',
      ),
      isTrue,
    );
    expect(
      script.forms,
      containsAll(<String>['cultivation', 'sowing', 'harvesting']),
    );
    expect(
      script.submissions,
      contains('3ce71005-66c8-4f80-b3b5-2d85939e07cb'),
    );
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['search_text'] == 'FR-913731039093' &&
            query['current_page'] == '1' &&
            query['page_size'] == '20',
      ),
      isTrue,
    );
    expect(find.text('2026NOV03-247353'), findsNothing);
    expect(find.text('Total plots'), findsNothing);
    expect(find.text('Genet Bekele'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(
      script.paths,
      contains('/v1/da-services/crop-sown/geo-level-values'),
    );
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l1' &&
            !query.containsKey('parent_level_value_id'),
      ),
      isTrue,
    );
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l2' &&
            query['parent_level_value_id'] == 'ET01',
      ),
      isTrue,
    );
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l3' &&
            query['parent_level_value_id'] == 'ET0101',
      ),
      isTrue,
    );
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l4' &&
            query['parent_level_value_id'] == 'ET010101',
      ),
      isTrue,
    );
    await tester.scrollUntilVisible(
      find.text('Region'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tigray'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Afar'));
    await tester.pumpAndSettle();
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l2' &&
            query['parent_level_value_id'] == 'ET02',
      ),
      isTrue,
    );
    await tester.tap(find.text('Select zone'));
    await tester.pumpAndSettle();
    expect(find.text('Awsi /Zone 1'), findsWidgets);
    expect(find.text('Kilbati /Zone2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mahi /Zone 6'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.scrollUntilVisible(
      find.text('Awsi /Zone 1'),
      -200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Awsi /Zone 1').last);
    await tester.pumpAndSettle();
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l3' &&
            query['parent_level_value_id'] == 'ET0201',
      ),
      isTrue,
    );
    await tester.tap(find.text('Select woreda'));
    await tester.pumpAndSettle();
    expect(find.text('Dubti'), findsOneWidget);
    expect(find.text('Elidar'), findsOneWidget);
    await tester.tap(find.text('Dubti'));
    await tester.pumpAndSettle();
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['level_id'] == 'l4' &&
            query['parent_level_value_id'] == 'ET020101',
      ),
      isTrue,
    );
    await tester.tap(find.text('Select kebele'));
    await tester.pumpAndSettle();
    expect(find.text('Seha Ena Guhun'), findsOneWidget);
    expect(find.text('Degabana Skoyota'), findsOneWidget);
    final ScrollableState list = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    list.position.jumpTo(0);
    await tester.pump();
    expect(find.text('Crop Sown'), findsOneWidget);
    expect(find.text('Crop Year'), findsOneWidget);
    expect(find.text('Farmer ID'), findsWidgets);
    expect(find.text('Genet Bekele'), findsWidgets);
    expect(find.text('2026'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  for (int attempt = 0; attempt < 8; attempt++) {
    if (finder.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -280));
    await tester.pump();
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _UnusedRemote implements RemoteSyncClient {
  @override
  bool get isConfigured => false;

  @override
  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch) async {
    return null;
  }
}

class _IdleScheduler implements SyncScheduler {
  @override
  Future<void> enqueue() async {}
}

class _CropScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];
  final List<String?> forms = <String?>[];
  final List<String?> submissions = <String?>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    queries.add(request.url.queryParameters);
    forms.add(request.url.queryParameters['form']);
    submissions.add(request.url.queryParameters['submission_id']);
    final Object body = request.url.path.endsWith('geo-level-values')
        ? _geoBody(request.url.queryParameters)
        : request.url.path.endsWith('/crops')
        ? (request.url.queryParameters.containsKey('submission_id')
              ? _detail
              : _list)
        : request.url.path.endsWith('/plots')
        ? _plots
        : request.url.path.endsWith('/farmers')
        ? _farmers
        : _form;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

List<Map<String, String>> _pairs(Map<String, String> names) {
  return <Map<String, String>>[
    for (final MapEntry<String, String> entry in names.entries)
      <String, String>{
        'level_value_id': entry.key,
        'level_value_mnemonic': entry.value,
      },
  ];
}

Map<String, Object?> _geoBody(Map<String, String> query) {
  final String level = query['level_id'] ?? '';
  final String parent = query['parent_level_value_id'] ?? '';
  final List<Map<String, String>> values;
  if (level == 'l1') {
    values = <Map<String, String>>[
      <String, String>{
        'level_value_id': 'ET01',
        'level_value_mnemonic': 'Tigray',
      },
      <String, String>{
        'level_value_id': 'ET02',
        'level_value_mnemonic': 'Afar',
      },
      <String, String>{
        'level_value_id': 'ET04',
        'level_value_mnemonic': 'Oromia',
      },
    ];
  } else if (level == 'l2' && parent == 'ET02') {
    values = _pairs(<String, String>{
      'ET0201': 'Awsi /Zone 1',
      'ET0202': 'Kilbati /Zone2',
      'ET0203': 'Gabi /Zone 3',
      'ET0204': 'Fanti /Zone 4',
      'ET0205': 'Hari /Zone 5',
      'ET0206': 'Mahi /Zone 6',
    });
  } else if (level == 'l2') {
    values = _pairs(<String, String>{'ET0101': 'North Western'});
  } else if (level == 'l3' && parent == 'ET0201') {
    values = _pairs(<String, String>{
      'ET020101': 'Dubti',
      'ET020102': 'Elidar',
      'ET020103': 'Asayita',
      'ET020104': 'Afambo',
      'ET020105': 'Mile',
      'ET020106': 'Chifra',
      'ET020107': 'Dubti town',
      'ET020108': 'Kori',
      'ET020109': 'Adar',
      'ET020111': 'Asayita town',
      'ET020112': 'Mile town',
      'ET020113': 'Chifra town',
      'ET020198': 'Samera Logiya town',
    });
  } else if (level == 'l4' && parent == 'ET020101') {
    values = _pairs(<String, String>{
      'ET02010102': 'Seha Ena Guhun',
      'ET02010103': 'Serdo',
      'ET02010104': 'Ayirolafina Gebelayitu',
      'ET02010105': 'Degana Borso',
      'ET02010106': 'Burumudala Ena Gayidaro',
      'ET02010107': 'Debele Ena Halebery',
      'ET02010108': 'Beyahayle',
      'ET02010109': 'Bebedeta Ena Koroliy',
      'ET02010110': 'Hanakasiy Ena Arado',
      'ET02010111': 'Detbahriy',
      'ET02010101': 'Degabana Skoyota',
    });
  } else {
    values = const <Map<String, String>>[];
  }
  return <String, Object?>{
    'status': 'success',
    'data': <String, Object?>{
      'level_id': level,
      'parent_level_value_id': parent.isEmpty ? null : parent,
      'values': values,
    },
  };
}

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmers': <Object?>[
      <String, Object?>{
        'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
        'farmer_name': 'Genet Bekele',
        'reg_id': 'FR-913731039093',
        'kebele': 'Adi Hageray',
        'woreda': 'Tahtay Adiyabo',
        'region': 'Tigray',
      },
    ],
    'page': <String, Object?>{
      'filtered_client_side': true,
      'limit': 20,
      'number_of_pages': 0,
      'page': 1,
      'page_size': 20,
      'start': 0,
    },
    'source': 'registry',
    'total': 0,
  },
};

const Map<String, Object?> _plots = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'plots': <Object?>[
      <String, Object?>{
        'area_in_hectare': 2.0,
        'current_land_use': 'AGRICULTURAL',
        'land_ownership_type': 'OWNER',
        'plot_id': '96c7bc3d-70e6-45aa-9851-589821b84b14',
        'soil_fertility': 'SF_HIGH',
      },
    ],
  },
};

const Map<String, Object?> _list = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmer_id': 'FR-913731039093',
    'crops': <Object?>[
      <String, Object?>{
        'application_reference': '2026NOV03-247353',
        'submission_id': '3ce71005-66c8-4f80-b3b5-2d85939e07cb',
        'draft_status': 'FINAL',
        'approval_status': 'PENDING',
        'display_fields': <Object?>[
          <String, Object?>{'field_name': 'region_name', 'value': 'Et02'},
          <String, Object?>{'field_name': 'crop_year', 'value': '2026'},
          <String, Object?>{'field_name': 'status', 'value': 'DRAFT'},
        ],
      },
      <String, Object?>{
        'functional_record_id': 'REG/S1/2026/28979',
        'record_name': 'FR-913731039093',
      },
    ],
  },
};

const Map<String, Object?> _detail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'submission_id': '3ce71005-66c8-4f80-b3b5-2d85939e07cb',
    'tabs': <Object?>[
      <String, Object?>{
        'records': <Object?>[
          <String, Object?>{
            'section_id': 'crop_farmer_lookup',
            'records': <Object?>[
              <String, Object?>{
                'farmer_id': 'FR-913731039093',
                'region': 'ET01',
                'zone': 'ET0101',
                'woreda': 'ET010101',
              },
            ],
          },
          <String, Object?>{
            'section_id': 'season',
            'records': <Object?>[
              <String, Object?>{'crop_year': '2026'},
            ],
          },
        ],
      },
    ],
  },
};

const Map<String, Object?> _form = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'form_id': '6be15ab9-0f1b-4c38-995f-395d52a1b17a',
    'form_mnemonic': 'Crop cultivation intake',
    'sections': <Object?>[
      <String, Object?>{
        'section_id': 'crop_farmer_lookup',
        'section_mnemonic': 'crop_farmer_lookup',
        'fields': <Object?>[
          <String, Object?>{
            'field_name': 'farmer_id',
            'label': 'Farmer ID',
            'data_type': 'string',
            'required': true,
          },
        ],
      },
      <String, Object?>{
        'section_id': 'season',
        'section_mnemonic': 'cs_common_intake_season',
        'fields': <Object?>[
          <String, Object?>{
            'field_name': 'crop_year',
            'label': 'Crop year',
            'data_type': 'string',
            'required': true,
          },
        ],
      },
    ],
  },
};
