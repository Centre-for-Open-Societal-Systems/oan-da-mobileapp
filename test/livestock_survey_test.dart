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
import 'package:open_agri_net/core/widgets/app_button.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/reports/domain/livestock_intake.dart';
import 'package:open_agri_net/features/reports/domain/livestock_search.dart';
import 'package:open_agri_net/features/reports/domain/report_farmer.dart';
import 'package:open_agri_net/features/reports/presentation/report_page.dart';

import 'crop_intake_helpers.dart';

void main() {
  test('livestock search reads the first farmer place ids', () {
    final LivestockSearch? found = livestockSearchFromResponse(
      _livestockBody,
      'FR-906129387150',
    );
    expect(found?.name, 'Apidingijobhdjmeklj Automation Synthetic');
    expect(found?.regionId, 'ET01');
    expect(found?.zoneId, 'ET0101');
    expect(found?.woredaId, 'ET010101');
    expect(found?.place, 'Adi Hageray · Tahtay Adiyabo · Tigray');
    expect(found?.values['farmer_id'], 'FR-906129387150');
    expect(found?.values['region'], 'Tigray');
    expect(found?.values['kebele'], 'Adi Hageray');
  });

  test('livestock intake folds lookup into the Farmer tab', () {
    final LivestockIntakeForm? form = livestockIntakeFromResponse(_intakeBody);
    expect(form?.tabs.map((LivestockIntakeTab tab) => tab.label), <String>[
      'Farmer',
      'Livestock',
    ]);
    expect(
      form?.tabs.first.sections.map(
        (LivestockIntakeSection section) => section.title,
      ),
      <String>['Farmer lookup', 'Survey personnel'],
    );
    expect(
      form?.tabs.first.sections.first.fields.map(
        (LivestockIntakeField field) => field.name,
      ),
      <String>['farmer_id'],
    );
    expect(form?.tabs[1].sections.single.addLabel, 'Add livestock details');
    expect(
      form?.tabs[1].sections.single.fields.single.choices.single.id,
      'SEX_MALE',
    );
  });

  testWidgets('livestock survey loads the registry form after Continue', (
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
        fullName: 'Lami Kuma',
        phone: '+251922034620',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _LivestockIntakeScript script = _LivestockIntakeScript();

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
          home: ReportPage(kind: ReportKind.livestock),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(script.formNames, contains('livestock'));
    expect(find.text('Select farmer'), findsOneWidget);
    expect(find.text('Search'), findsNothing);

    await tester.tap(find.text('Select farmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Farmer QA Test'));
    await tester.pumpAndSettle();
    expect(find.text('FR-9216058798'), findsWidgets);

    expect(
      tester
          .widget<AppButton>(find.byKey(const Key('livestock-continue')))
          .variant,
      AppButtonVariant.primary,
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/registry_intake_form'));
    expect(script.registryFormNames, contains('livestock'));
    expect(find.text('Farmer lookup'), findsWidgets);
    expect(find.text('FR-9216058798'), findsWidgets);
    expect(find.text('4563214569874123'), findsWidgets);

    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(script.savedSections, isEmpty);
    expect(find.text('DA name'), findsOneWidget);
    expect(find.text('Lami Kuma'), findsWidgets);

    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(script.savedSections, isEmpty);
    expect(
      find.text('Your area: Oromiya › Misrak Hararge › Haremaya › Damota'),
      findsOneWidget,
    );
    expect(find.text('Region'), findsNothing);

    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(script.savedSections, isEmpty);
    expect(find.text('Species'), findsOneWidget);
    expect(find.text('Ear tag'), findsOneWidget);
    expect(find.text('Number of animals (head count)'), findsNothing);

    await tester.tap(find.text('Select Species'));
    await tester.pumpAndSettle();
    expect(find.text('Cattle'), findsOneWidget);
    expect(find.text('Equines'), findsNothing);
    await tester.tap(find.text('Poultry'));
    await tester.pumpAndSettle();
    expect(find.text('Ear tag'), findsNothing);
    expect(
      find.text('Number of animals (head count)', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Secondary identifier', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(script.savedSections, isEmpty);
    await confirmIntake(tester);
    expect(script.savedSections, <String>[
      'livestock_farmer_lookup',
      'livestock_survey_personnel_section_02',
      'livestock_livestock_location_section_03',
      'livestock_animal_details_section_01',
    ]);
    final Map<String, Object?> location = script.savedBodies[2];
    expect(location['submission_id'], isNotNull);
    final Object? row = (location['section_payload'] as List<Object?>).first;
    expect(row, containsPair('geo_lowest_level_value_id', '41006888010'));
    expect(
      row,
      containsPair(
        'internal_record_id',
        '709ba501-c623-46ca-a352-688091b4307e',
      ),
    );
    expect(row, isNot(contains('region')));
    expect(
      (script.savedBodies.last['section_payload'] as List<Object?>).first,
      containsPair(
        'link_internal_record_id',
        '709ba501-c623-46ca-a352-688091b4307e',
      ),
    );
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _LivestockIntakeScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<String> formNames = <String>[];
  final List<String> registryFormNames = <String>[];
  final List<String> savedSections = <String>[];
  final List<Map<String, Object?>> savedBodies = <Map<String, Object?>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    if (request.method == 'POST' &&
        request.url.path == '/v1/da-services/registry_intake_form' &&
        request is http.Request) {
      final Object? decoded = jsonDecode(request.body);
      if (decoded is Map<String, Object?>) {
        savedBodies.add(decoded);
        savedSections.add(decoded['section_id']?.toString() ?? '');
      } else if (decoded is Map) {
        final Map<String, Object?> body = Map<String, Object?>.from(decoded);
        savedBodies.add(body);
        savedSections.add(body['section_id']?.toString() ?? '');
      }
    }
    final String? formName = request.url.queryParameters['form_name'];
    if (request.url.path == '/v1/da-services/get_all_intake_forms' &&
        formName != null) {
      formNames.add(formName);
    }
    if (request.url.path == '/v1/da-services/registry_intake_form' &&
        formName != null) {
      registryFormNames.add(formName);
    }
    final Object body = switch (request.url.path) {
      '/v1/da-services/get_all_intake_forms' => _livestockForms,
      '/v1/da-services/farmers' => _livestockFarmers,
      '/v1/da-services/registry_intake_form' =>
        request.method == 'POST' ? _livestockSave : _livestockSchema,
      '/v1/da-services/get_master_data' => _livestockMaster(
        request.url.queryParameters['field_name'],
      ),
      '/v1/da-services/me' => _livestockMe,
      _ => <String, Object?>{'status': 'success', 'data': <String, Object?>{}},
    };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _intakeBody = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'form_id': 'form',
    'screen_tabs': <Object?>[
      <String, Object?>{
        'key': 'lookup',
        'label': 'livestock_intake_tab',
        'sections': <Object?>[
          <String, Object?>{
            'section_id': 'lookup',
            'title': 'Farmer lookup',
            'is_list': false,
            'fields': <Object?>[
              <String, Object?>{
                'field_name': 'farmer_id',
                'label': 'Farmer ID',
                'widget': 'text',
                'required': true,
              },
              <String, Object?>{
                'field_name': 'species_rules',
                'label': 'Species rules',
                'widget': 'text',
                'rules': <Object?>[
                  <String, Object?>{
                    'action': 'hide',
                    'condition': <String, Object?>{'value': '__shown_never__'},
                  },
                ],
              },
            ],
          },
        ],
      },
      <String, Object?>{
        'key': 'farmer',
        'label': 'Farmer',
        'sections': <Object?>[
          <String, Object?>{
            'section_id': 'survey',
            'title': 'Survey personnel',
            'fields': <Object?>[
              <String, Object?>{
                'field_name': 'surveyor_name',
                'label': 'DA name',
                'widget': 'text',
                'required': true,
              },
            ],
          },
        ],
      },
      <String, Object?>{
        'key': 'livestock',
        'label': 'Livestock',
        'sections': <Object?>[
          <String, Object?>{
            'section_id': 'animals',
            'title': 'Livestock details',
            'is_list': true,
            'table': <String, Object?>{
              'dialog_title_add': 'Add livestock details',
            },
            'fields': <Object?>[
              <String, Object?>{
                'field_name': 'gender',
                'label': 'Sex',
                'widget': 'select',
                'value_key': 'value_code',
                'required': true,
                'choices': <Object?>[
                  <String, Object?>{
                    'value_code': 'SEX_MALE',
                    'value_display': 'Male',
                    'value_id': 'SEX_MALE_ID',
                  },
                ],
              },
            ],
          },
        ],
      },
    ],
  },
};

const Map<String, Object?> _livestockForms = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'form_description': 'Livestock intake',
      'form_id': 'e92e8be1-207f-518e-99c2-8bc21cc1f112',
      'form_mnemonic': 'Livestock Intake',
      'register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
      'register_mnemonic': 'Livestock',
    },
  ],
};

const Map<String, Object?> _livestockFarmers = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'functional_record_id': 'FR-9216058798',
      'record_name': 'Farmer QA Test',
      'foundational_id': '4563214569874123',
      'region_name': 'Oromiya',
      'zone_name': 'Misrak Hararge',
      'woreda_name': 'Haremaya',
      'kebele_name': 'Adele Welteha',
    },
  ],
};

const Map<String, Object?> _livestockMe = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'user': <String, Object?>{
      'name': 'Lami Kuma',
      'mobile_number': '+251922034620',
    },
    'region': <String, Object?>{'id': 'ET04', 'name': 'Oromiya'},
    'zone': <String, Object?>{'id': 'ET0410', 'name': 'Misrak Hararge'},
    'woreda': <String, Object?>{'id': 'ET041006', 'name': 'Haremaya'},
    'kebele': <String, Object?>{'id': '41006888010', 'name': 'Damota'},
  },
};

const Map<String, Object?> _livestockSave = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'submission_id': '0e614590-473a-44d1-a5ee-1ae763e02a61',
    'section_payloads': <Object?>[
      <String, Object?>{
        'is_list': false,
        'records': <Object?>[
          <String, Object?>{
            'farmer_id': 'FR-9216058798',
            'internal_record_id': '709ba501-c623-46ca-a352-688091b4307e',
          },
        ],
      },
    ],
  },
};

Map<String, Object?> _livestockMaster(String? fieldName) {
  if (fieldName == 'LIVESTOCK_SPECIES') {
    return <String, Object?>{
      'data': <Object?>[
        <String, Object?>{
          'id': 'CATTLE',
          'code': 'CATTLE',
          'name': 'Cattle',
          'attributes': <String, Object?>{
            'requires_ear_tag': true,
            'is_flock_species': false,
          },
        },
        <String, Object?>{
          'id': 'POULTRY',
          'code': 'POULTRY',
          'name': 'Poultry',
          'attributes': <String, Object?>{
            'requires_ear_tag': false,
            'is_flock_species': true,
          },
        },
        <String, Object?>{
          'id': 'EQUINES',
          'code': 'EQUINES',
          'name': 'Equines',
          'attributes': <String, Object?>{
            'requires_ear_tag': true,
            'is_flock_species': false,
          },
        },
      ],
    };
  }
  final String name = switch (fieldName) {
    'region' => 'Oromiya',
    'zone' => 'Misrak Hararge',
    'woreda' => 'Haremaya',
    'kebele' => 'Adele Welteha',
    _ => fieldName ?? 'value',
  };
  final String id = switch (fieldName) {
    'region' => 'ET04',
    'zone' => 'ET0410',
    'woreda' => 'ET041006',
    'kebele' => '41006888015',
    _ => 'ID',
  };
  return <String, Object?>{
    'data': <Object?>[
      <String, Object?>{'id': id, 'code': id, 'name': name},
    ],
  };
}

Map<String, Object?> _livestockField({
  required String id,
  required String label,
  String widget = 'text',
  bool required = false,
}) {
  return <String, Object?>{
    'widget': widget,
    'widget-id': id,
    'widget-label': label,
    'widget-required': required,
  };
}

final Map<String, Object?> _livestockSchema = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'form_id': 'e92e8be1-207f-518e-99c2-8bc21cc1f112',
    'form_name': 'livestock',
    'register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
    'intake_form': <String, Object?>{
      'form_description': 'Livestock intake',
      'tabs': <Object?>[
        <String, Object?>{
          'sections': <Object?>[
            <String, Object?>{
              'section_id': 'livestock_farmer_lookup',
              'section_order': 1,
              'section_register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
              'is_list': false,
              'section_ui_schema': <String, Object?>{
                'section-title': 'Farmer lookup',
                'section-required-for-submit': true,
                'panels': <Object?>[
                  <String, Object?>{
                    'widgets': <Object?>[
                      _livestockField(
                        id: 'farmer_id',
                        label: 'Farmer ID',
                        required: true,
                      ),
                      _livestockField(id: 'fayda_id', label: 'Fayda ID'),
                    ],
                  },
                ],
              },
            },
            <String, Object?>{
              'section_id': 'livestock_survey_personnel_section_02',
              'section_order': 2,
              'section_register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
              'is_list': false,
              'section_ui_schema': <String, Object?>{
                'section-title': 'Survey personnel',
                'panels': <Object?>[
                  <String, Object?>{
                    'widgets': <Object?>[
                      _livestockField(
                        id: 'surveyor_name',
                        label: 'DA name',
                        required: true,
                      ),
                      _livestockField(
                        id: 'surveyor_mobile_number',
                        label: 'DA mobile number',
                      ),
                    ],
                  },
                ],
              },
            },
            <String, Object?>{
              'section_id': 'livestock_livestock_location_section_03',
              'section_order': 3,
              'section_register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
              'is_list': false,
              'section_ui_schema': <String, Object?>{
                'section-title': 'Location',
                'panels': <Object?>[
                  <String, Object?>{
                    'widgets': <Object?>[
                      <String, Object?>{
                        'widget': 'geo-hierarchy',
                        'widget-label': 'Administrative hierarchy',
                        'widget-required': true,
                      },
                    ],
                  },
                ],
              },
            },
            <String, Object?>{
              'section_id': 'livestock_animal_details_section_01',
              'section_order': 4,
              'section_register_id': '041a9f79-2142-548a-a15b-a4c76fc9f6f7',
              'is_list': true,
              'section_ui_schema': <String, Object?>{
                'section-title': 'Livestock details',
                'panels': <Object?>[
                  <String, Object?>{
                    'widgets': <Object?>[
                      <String, Object?>{
                        'widget': 'dialog-table',
                        'widget-required': true,
                        'widget-data-dialog-title-add': 'Add livestock details',
                        'widget-data-columns': <Object?>[
                          <String, Object?>{
                            'column-key': 'species',
                            'widget': 'select',
                            'widget-label': 'Species',
                            'widget-required': true,
                            'widget-hide-values': <String>['EQUINES', 'OTHER'],
                            'widget-copy-attributes': <String, Object?>{
                              'attributes': <String>[
                                'requires_ear_tag',
                                'is_flock_species',
                              ],
                              'column': 'species_rules',
                            },
                            'widget-data-source': <String, Object?>{
                              'type': 'api',
                              'params': <String, Object?>{
                                'attribute_id': 'LIVESTOCK_SPECIES',
                                'data_type': 'attribute',
                              },
                            },
                          },
                          <String, Object?>{
                            'column-key': 'ear_tag_id',
                            'widget': 'text',
                            'widget-label': 'Ear tag',
                            'widget-data-options': <String, Object?>{
                              'actions': <Object?>[
                                <String, Object?>{
                                  'action': 'hide',
                                  'condition': <String, Object?>{
                                    'field': 'species_rules',
                                    'operator': 'contains',
                                    'value': 'requires_ear_tag=false',
                                  },
                                },
                              ],
                            },
                          },
                          <String, Object?>{
                            'column-key': 'secondary_identifier',
                            'widget': 'text',
                            'widget-label': 'Secondary identifier',
                            'widget-data-options': <String, Object?>{
                              'actions': <Object?>[
                                <String, Object?>{
                                  'action': 'show',
                                  'condition': <String, Object?>{
                                    'field': 'species_rules',
                                    'operator': 'contains',
                                    'value': 'requires_ear_tag=false',
                                  },
                                },
                              ],
                            },
                          },
                          <String, Object?>{
                            'column-key': 'quantity',
                            'widget': 'number',
                            'widget-label': 'Number of animals (head count)',
                            'widget-data-options': <String, Object?>{
                              'actions': <Object?>[
                                <String, Object?>{
                                  'action': 'show',
                                  'condition': <String, Object?>{
                                    'field': 'species_rules',
                                    'operator': 'contains',
                                    'value': 'is_flock_species=true',
                                  },
                                },
                              ],
                            },
                          },
                          <String, Object?>{
                            'column-key': 'species_rules',
                            'widget': 'text',
                            'widget-label': 'Species rules',
                            'widget-data-options': <String, Object?>{
                              'actions': <Object?>[
                                <String, Object?>{
                                  'action': 'hide',
                                  'condition': <String, Object?>{
                                    'field': 'species_rules',
                                    'operator': 'notEquals',
                                    'value': '__shown_never__',
                                  },
                                },
                              ],
                            },
                          },
                        ],
                      },
                    ],
                  },
                ],
              },
            },
          ],
        },
      ],
    },
  },
};

const Map<String, Object?> _livestockBody = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'farmer_id': 'FR-906129387150',
    'livestock': <Object?>[
      <String, Object?>{
        'sections': <Object?>[
          <String, Object?>{
            'records': <Object?>[
              <String, Object?>{
                'farmer_id': 'FR-906129387150',
                'farmer_name': 'Apidingijobhdjmeklj Automation Synthetic',
                'region': 'Tigray',
                'region_id': 'ET01',
                'zone': 'North Western',
                'zone_id': 'ET0101',
                'woreda': 'Tahtay Adiyabo',
                'woreda_id': 'ET010101',
                'kebele': 'Adi Hageray',
              },
            ],
          },
        ],
      },
      <String, Object?>{
        'kind': 'record',
        'farmer_name': 'Selamawit Dawitn Tadesse',
        'region_id': 'ET01',
        'zone_id': 'ET0101',
        'woreda_id': 'ET010108',
        'kebele': 'Lekatit',
      },
    ],
  },
};
