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
import 'package:open_agri_net/features/reports/domain/registry_intake.dart';
import 'package:open_agri_net/features/reports/presentation/crop_registry_intake_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_fields.dart';

import 'crop_intake_helpers.dart';

void main() {
  test('livestock age reads like the web form', () {
    final DateTime now = DateTime(2026, 12, 28);
    expect(registryAgeLabel('2026-12-01', now), '27 days');
    expect(registryAgeLabel('2026-12-27', now), '1 day');
    expect(registryAgeLabel('2026-11-28', now), '1 month');
    expect(registryAgeLabel('2025-12-28', now), '1 year');
    expect(registryAgeLabel('2024-10-01', now), '2 years 2 months');
    expect(registryAgeLabel('2027-01-01', now), '');
  });

  testWidgets('livestock form follows the web rules', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script();
    await _open(tester, script);

    final TextField farmer = tester.widget<TextField>(_input('Farmer ID'));
    expect(farmer.readOnly, isTrue);
    await tester.enterText(_input('Fayda ID'), 'abc');
    await _tap(tester, 'Next Step');
    expect(
      find.text('Fayda ID is not valid. Enter 12 or 16 digits.'),
      findsOneWidget,
    );
    await tester.enterText(_input('Fayda ID'), '');
    await tester.pumpAndSettle();
    expect(
      find.text('Fayda ID is not valid. Enter 12 or 16 digits.'),
      findsNothing,
    );
    await _tap(tester, 'Next Step');

    expect(
      find.text('Your area: Oromiya › Misrak Hararge › Haremaya › Damota'),
      findsOneWidget,
    );
    expect(_field('Region'), findsNothing);
    expect(_field('Kebele'), findsNothing);
    await _tap(tester, 'Next Step');

    expect(find.text('Nothing added yet'), findsOneWidget);
    await _tap(tester, 'Add livestock details');
    expect(_label(tester, 'Ear tag').required, isFalse);
    expect(
      find.descendant(
        of: _field('Vaccination status'),
        matching: find.byType(AppSelectMenu),
      ),
      findsNothing,
    );
    expect(_options(tester, 'Breed'), <String>['Local']);

    await _tap(tester, 'Select Species');
    await _tap(tester, 'Cattle');
    expect(_label(tester, 'Ear tag').required, isTrue);
    expect(_options(tester, 'Breed'), <String>['Boran']);
    await tester.enterText(_input('Ear tag'), 'ET0000000001');
    await tester.enterText(_input('Head count'), '1.5');
    await _tap(tester, 'Next Step');
    expect(find.text('Head count must be a whole number.'), findsOneWidget);
    await tester.enterText(_input('Head count'), '2');
    await _tap(tester, 'Next Step');

    await _tap(tester, 'Add breeding details');
    await _tap(tester, 'Select Animal');
    await _tap(tester, 'ET0000000001 · Cattle · 0 days');
    expect(
      find.descendant(of: _field('Species'), matching: find.text('Cattle')),
      findsOneWidget,
    );
    expect(find.text(_due()), findsOneWidget);

    await _tap(tester, 'Submit');
    expect(script.saved, isEmpty);
    await confirmIntake(tester);
    final Map<String, dynamic> holding = script.row('livestock_farmer_lookup');
    expect(holding['geo_lowest_level_value_id'], '41006888010');
    expect(holding.containsKey('region'), isFalse);
    final Map<String, dynamic> geo =
        holding['geo_code_hierarchy_json'] as Map<String, dynamic>;
    expect((geo['hierarchy'] as List<dynamic>).last, <String, Object?>{
      'level': 'kebele',
      'level_id': 'l4',
      'level_mnemonic': 'kebele',
      'level_value_id': '41006888010',
      'level_value_mnemonic': 'Damota',
    });
    expect(
      script.row(
        'livestock_livestock_location_section_03',
      )['internal_record_id'],
      'main-1',
    );
    final Map<String, dynamic> animal = script.row(
      'livestock_animal_details_section_01',
    );
    expect(animal['link_internal_record_id'], 'main-1');
    expect(animal.containsKey('age'), isFalse);
    expect(animal.containsKey('vaccination_status'), isFalse);
    final Map<String, dynamic> breeding = script.row(
      'livestock_breeding_details_section_01',
    );
    expect(breeding['species'], 'CATTLE');
    expect(breeding.containsKey('age'), isFalse);
    expect(breeding['breeding_date'], matches(r'^\d{4}-\d{2}-\d{2}$'));
    expect(find.text('Livestock Survey submitted'), findsOneWidget);
    expect(find.textContaining('Reference: REF-1.'), findsOneWidget);
    await _tap(tester, 'Done');
  });

  testWidgets('steps saved before a failure stay locked', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()
      ..refuse = 'livestock_animal_details_section_01';
    await _open(tester, script);
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Add livestock details');
    await _tap(tester, 'Select Species');
    await _tap(tester, 'Cattle');
    await tester.enterText(_input('Ear tag'), 'ET0000000001');
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Submit');
    expect(find.text('Cattle'), findsOneWidget);
    expect(find.text('ET0000000001'), findsOneWidget);
    await confirmIntake(tester);
    expect(find.text('3. Livestock details'), findsOneWidget);
    expect(find.byKey(const Key('livestock-saved-step')), findsNothing);
    expect(find.byType(AppSelectMenu), findsWidgets);

    await _tap(tester, 'Previous Step');
    expect(find.byKey(const Key('livestock-saved-step')), findsOneWidget);
    await _tap(tester, 'Previous Step');
    expect(find.byKey(const Key('livestock-saved-step')), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    script.refuse = '';
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Submit');
    await confirmIntake(tester);
    expect(
      script.saved.map((Map<String, dynamic> body) => body['section_id']),
      <String>[
        'livestock_farmer_lookup',
        'livestock_livestock_location_section_03',
        'livestock_animal_details_section_01',
      ],
    );
    expect(find.text('Livestock Survey submitted'), findsOneWidget);
    expect(
      find.textContaining(
        ' — Cattle, ear tag ET0000000001 — has been sent for approval.',
      ),
      findsOneWidget,
    );
    expect(find.text('Pending approval'), findsOneWidget);
  });
}

String _due() {
  final DateTime next = DateTime.now().add(const Duration(days: 280));
  return '${next.day.toString().padLeft(2, '0')}/'
      '${next.month.toString().padLeft(2, '0')}/${next.year}';
}

Finder _field(String label) => find.byWidgetPredicate(
  (Widget widget) => widget is ReportFieldLabel && widget.label == label,
);

ReportFieldLabel _label(WidgetTester tester, String label) =>
    tester.widget<ReportFieldLabel>(_field(label));

Finder _input(String label) =>
    find.descendant(of: _field(label), matching: find.byType(TextField));

List<String> _options(WidgetTester tester, String label) => tester
    .widget<AppSelectMenu>(
      find.descendant(of: _field(label), matching: find.byType(AppSelectMenu)),
    )
    .options
    .map((AppSelectOption option) => option.label)
    .toList();

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, _Script script) async {
  tester.view.physicalSize = const Size(500, 2400);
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
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<String>(
                MaterialPageRoute<String>(
                  builder: (_) => const CropRegistryIntakePage(
                    form: CropSownForm(
                      formId: 'form-1',
                      mnemonic: 'Livestock Intake',
                      description: 'Livestock intake',
                      registerId: 'holding',
                      registerMnemonic: 'Livestock',
                    ),
                    farmer: RegistryFarmer(
                      farmerId: 'farmer-1',
                      name: 'First Farmer',
                      regId: 'FR-7969454897',
                      kebele: '',
                      woreda: '',
                      region: '',
                      phone: '',
                    ),
                    formName: 'livestock',
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, 'Open');
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  final List<Map<String, dynamic>> saved = <Map<String, dynamic>>[];
  String refuse = '';

  Map<String, dynamic> row(String section) =>
      (saved.firstWhere(
                    (Map<String, dynamic> body) =>
                        body['section_id'] == section,
                  )['section_payload']
                  as List<dynamic>)
              .single
          as Map<String, dynamic>;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    int status = 200;
    Object body = <String, Object?>{'data': <String, Object?>{}};
    if (path == '/v1/da-services/me') {
      body = <String, Object?>{
        'data': <String, Object?>{
          'user': <String, Object?>{'name': 'Lami Kuma'},
          'region': <String, Object?>{'id': 'ET04', 'name': 'Oromiya'},
          'zone': <String, Object?>{'id': 'ET0410', 'name': 'Misrak Hararge'},
          'woreda': <String, Object?>{'id': 'ET041006', 'name': 'Haremaya'},
          'kebele': <String, Object?>{'id': '41006888010', 'name': 'Damota'},
        },
      };
    } else if (path == '/v1/da-services/registry_intake_form') {
      if (request.method == 'POST') {
        final Map<String, dynamic> sent = jsonDecode(
          await request.finalize().bytesToString(),
        ) as Map<String, dynamic>;
        if (sent['section_id'] == refuse) {
          status = 502;
          body = <String, Object?>{'message': 'Ear tag is already registered.'};
        } else {
          saved.add(sent);
          body = <String, Object?>{
            'data': <String, Object?>{
              'submission_id': 'submission-1',
              'application_reference': 'REF-1',
              'section_payloads': <Object?>[
                <String, Object?>{
                  'section_register_id': 'holding',
                  'records': <Object?>[
                    <String, Object?>{'internal_record_id': 'main-1'},
                  ],
                },
              ],
            },
          };
        }
      } else {
        body = _schema;
      }
    } else if (path == '/v1/da-services/get_master_data') {
      body = <String, Object?>{
        'data':
            _master[request.url.queryParameters['field_name']] ?? <Object>[],
      };
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, List<Object?>> _master = <String, List<Object?>>{
  'LIVESTOCK_SPECIES': <Object?>[
    <String, Object?>{
      'code': 'CATTLE',
      'name': 'Cattle',
      'attributes': <String, Object?>{
        'requires_ear_tag': true,
        'gestation_days': 280,
      },
    },
  ],
  'LIVESTOCK_BREED': <Object?>[
    <String, Object?>{'code': 'BREED_LOCAL', 'name': 'Local'},
    <String, Object?>{
      'code': 'BREED_BORAN',
      'name': 'Boran',
      'attributes': <String, Object?>{'species': 'CATTLE'},
    },
  ],
  'LIVESTOCK_VACCINATION_STATUS': <Object?>[
    <String, Object?>{'code': 'NONE', 'name': 'None'},
  ],
};

Map<String, Object?> _source(String attribute) => <String, Object?>{
  'type': 'api',
  'params': <String, Object?>{
    'attribute_id': attribute,
    'data_type': 'attribute',
  },
};

Map<String, Object?> _section(
  String id,
  int order,
  String title,
  List<Object?> widgets, {
  bool list = false,
}) => <String, Object?>{
  'section_id': id,
  'section_order': order,
  'section_register_id': list ? id : 'holding',
  'is_list': list,
  'section_ui_schema': <String, Object?>{
    'section-title': title,
    'panels': <Object?>[
      <String, Object?>{'widgets': widgets},
    ],
  },
};

final Map<String, Object?> _schema = <String, Object?>{
  'data': <String, Object?>{
    'form_id': 'form-1',
    'form_name': 'livestock',
    'register_id': 'holding',
    'intake_form': <String, Object?>{
      'form_description': 'Livestock intake',
      'tabs': <Object?>[
        <String, Object?>{
          'sections': <Object?>[
            _section('livestock_farmer_lookup', 1, 'Farmer lookup', <Object?>[
              <String, Object?>{
                'widget': 'text',
                'widget-id': 'farmer_id',
                'widget-label': 'Farmer ID',
              },
              <String, Object?>{
                'widget': 'text',
                'widget-id': 'fayda_id',
                'widget-label': 'Fayda ID',
                'widget-data-placeholder': 'Enter 12 or 16 digits',
                'widget-data-validation': <String, Object?>{
                  'pattern': r'^\d{12}$',
                  'patternMessage': 'validation_fayda_id',
                },
              },
            ]),
            _section(
              'livestock_livestock_location_section_03',
              2,
              'Location',
              <Object?>[
                <String, Object?>{
                  'widget': 'geo-hierarchy',
                  'widget-label': 'Location',
                  'widget-required': true,
                },
              ],
            ),
            _section(
              'livestock_animal_details_section_01',
              3,
              'Livestock details',
              list: true,
              <Object?>[
                <String, Object?>{
                  'widget': 'dialog-table',
                  'widget-data-dialog-title-add': 'Add livestock details',
                  'widget-data-columns': <Object?>[
                    <String, Object?>{
                      'column-key': 'species',
                      'widget': 'select',
                      'widget-label': 'Species',
                      'widget-required': true,
                      'widget-copy-attributes': <String, Object?>{
                        'attributes': <String>['requires_ear_tag'],
                        'column': 'species_rules',
                      },
                      'widget-data-source': _source('LIVESTOCK_SPECIES'),
                    },
                    <String, Object?>{
                      'column-key': 'breed',
                      'widget': 'select',
                      'widget-label': 'Breed',
                      'widget-filter-by': <String, Object?>{
                        'attribute': 'species',
                        'fallback': 'unattributed',
                        'field': 'species',
                      },
                      'widget-data-source': _source('LIVESTOCK_BREED'),
                    },
                    <String, Object?>{
                      'column-key': 'ear_tag_id',
                      'widget': 'text',
                      'widget-label': 'Ear tag',
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          <String, Object?>{
                            'action': 'require',
                            'condition': <String, Object?>{
                              'field': 'species_rules',
                              'operator': 'contains',
                              'value': 'requires_ear_tag=true',
                            },
                          },
                        ],
                      },
                    },
                    <String, Object?>{
                      'column-key': 'quantity',
                      'widget': 'number',
                      'widget-label': 'Head count',
                      'widget-data-format': <String, Object?>{
                        'numericType': 'integer',
                      },
                    },
                    <String, Object?>{
                      'column-key': 'date_of_birth',
                      'widget': 'date',
                      'widget-label': 'Date of birth',
                      'widget-data-default': 'today',
                    },
                    <String, Object?>{
                      'column-key': 'age',
                      'widget': 'oan-age',
                      'widget-label': 'Age',
                      'widget-readonly': true,
                      'widget-age-from-date': <String, Object?>{
                        'baseField': 'date_of_birth',
                      },
                    },
                    <String, Object?>{
                      'column-key': 'vaccination_status',
                      'widget': 'select',
                      'widget-label': 'Vaccination status',
                      'widget-readonly': true,
                      'widget-data-default': 'NONE',
                      'widget-data-source': _source(
                        'LIVESTOCK_VACCINATION_STATUS',
                      ),
                    },
                  ],
                },
              ],
            ),
            _section(
              'livestock_breeding_details_section_01',
              4,
              'Breeding details',
              list: true,
              <Object?>[
                <String, Object?>{
                  'widget': 'dialog-table',
                  'widget-data-dialog-title-add': 'Add breeding details',
                  'widget-data-columns': <Object?>[
                    <String, Object?>{
                      'column-key': 'ear_tag_id',
                      'widget': 'oan-animal-picker',
                      'widget-label': 'Animal',
                      'widget-autofill': <String, Object?>{
                        'fields': <String, Object?>{
                          'species': 'species',
                          'age': 'age',
                        },
                        'matchField': 'ear_tag_id',
                        'sourceSectionId':
                            'livestock_animal_details_section_01',
                      },
                    },
                    <String, Object?>{
                      'column-key': 'species',
                      'widget': 'select',
                      'widget-label': 'Species',
                      'widget-readonly': true,
                      'widget-data-source': _source('LIVESTOCK_SPECIES'),
                    },
                    <String, Object?>{
                      'column-key': 'age',
                      'widget': 'text',
                      'widget-label': 'Age',
                      'widget-readonly': true,
                    },
                    <String, Object?>{
                      'column-key': 'breeding_date',
                      'widget': 'date',
                      'widget-label': 'Breeding date',
                      'widget-data-default': 'today',
                    },
                    <String, Object?>{
                      'column-key': 'expected_calving_date',
                      'widget': 'oan-next-due-date',
                      'widget-label': 'Expected calving date',
                      'widget-date-offset': <String, Object?>{
                        'baseField': 'breeding_date',
                        'daysKey': 'gestation_days',
                        'listCode': 'LIVESTOCK_SPECIES',
                        'optionsField': 'species',
                      },
                    },
                  ],
                },
              ],
            ),
          ],
        },
      ],
    },
  },
};
