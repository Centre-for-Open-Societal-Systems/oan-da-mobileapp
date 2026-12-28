import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/constants/api_endpoints.dart';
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
  late AppDatabase database;

  Future<void> setUpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    database = AppDatabase.memory();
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
  }

  Future<void> open(
    WidgetTester tester,
    _Script script, {
    String fayda = '',
  }) async {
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
                    builder: (_) => CropRegistryIntakePage(
                      form: const CropSownForm(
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
                        foundationalId: fayda,
                      ),
                      formName: 'livestock',
                      finalizeOnConfirm: true,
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
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    final NavigatorState navigator = tester.state<NavigatorState>(
      find.byType(Navigator),
    );
    navigator.pop();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  String tabCount(WidgetTester tester, String title) {
    final Finder tab = find.ancestor(
      of: find.text(title),
      matching: find.byType(Row),
    );
    final Iterable<Text> texts = tester.widgetList<Text>(
      find.descendant(of: tab.first, matching: find.byType(Text)),
    );
    return texts.last.data ?? '';
  }

  testWidgets('livestock validates, counts, restores, and submits', (
    WidgetTester tester,
  ) async {
    await setUpApp(tester);
    final _Script script = _Script();
    await open(tester, script);

    expect(tabCount(tester, 'Livestock details'), '0');
    await tap(tester, 'Save & Next');
    await tap(tester, 'Save & Next');
    expect(find.text('3. Livestock details'), findsOneWidget);

    await tap(tester, 'Save & Next');
    expect(find.text('3. Livestock details'), findsOneWidget);
    expect(find.byKey(const Key('livestock-intake-error')), findsOneWidget);
    expect(find.text('2 fields need attention'), findsOneWidget);
    expect(find.text('Species is required.'), findsOneWidget);
    expect(find.text('Sex is required.'), findsOneWidget);

    await tap(tester, 'Select Species');
    await tap(tester, 'Cattle');
    expect(tabCount(tester, 'Livestock details'), '1');
    expect(find.text('Species is required.'), findsNothing);
    await tester.enterText(_input('Ear tag'), 'ET0000000001');
    await tester.pumpAndSettle();
    await tap(tester, 'Select Sex');
    await tap(tester, 'Male');
    await tap(tester, 'Save & Next');
    expect(find.text('4. Vital event details'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);

    expect(script.saved, isEmpty);

    await tap(tester, 'Add vital event details');
    expect(find.text('ET0000000001 · Cattle'), findsNothing);
    await tap(tester, 'e.g. ET0000000123');
    await tap(tester, 'ET0000000001 · Cattle');

    await close(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Draft restored'), findsOneWidget);
    expect(find.text('4. Vital event details'), findsOneWidget);
    expect(find.text('ET0000000001 · Cattle'), findsOneWidget);
    expect(tabCount(tester, 'Livestock details'), '1');

    await tap(tester, 'Submit');
    expect(find.text('Event type is required.'), findsOneWidget);
    await tap(tester, 'Select Event type');
    await tap(tester, 'Mortality');
    await tap(tester, 'Submit');
    expect(script.saved, isEmpty);
    await tap(tester, 'Confirm & submit →');
    expect(
      script.saved.map((Map<String, dynamic> body) => body['section_id']),
      <String>[
        'livestock_farmer_lookup',
        'livestock_survey_personnel_section_02',
        'livestock_animal_details_section_01',
        'livestock_vital_event_details_section_01',
      ],
    );
    expect(script.saved.first['submission_id'], isNull);
    expect(script.saved.last['submission_id'], 'submission-1');
    final Map<String, dynamic> holding =
        (script.saved.first['section_payload'] as List<dynamic>).single
            as Map<String, dynamic>;
    expect(holding['farmer_id'], 'FR-7969454897');
    expect(holding['surveyor_name'], 'Lami Kuma');
    final Map<String, dynamic> animal =
        (script.saved[2]['section_payload'] as List<dynamic>).single
            as Map<String, dynamic>;
    expect(animal['registration_date'], matches(r'^\d{4}-\d{2}-\d{2}$'));
    expect(script.finalized, 1);
    expect(find.text('Livestock Survey submitted'), findsOneWidget);
    await tap(tester, 'Done');
    expect(find.text('Open'), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('1. Farmer lookup'), findsOneWidget);
    expect(tabCount(tester, 'Livestock details'), '0');
  });

  testWidgets('livestock autofills only what the web form fills', (
    WidgetTester tester,
  ) async {
    await setUpApp(tester);
    final _Script script = _Script()..history = true;
    await open(tester, script, fayda: '1234567890123456');

    expect(find.text('1234567890123456'), findsOneWidget);
    expect(_input('Fayda ID'), findsNothing);
    await tap(tester, 'Save & Next');
    expect(find.text('Lami Kuma'), findsOneWidget);
    expect(find.text('Woreda Lead'), findsNothing);
    expect(find.text('+251911000000'), findsNothing);
    await tap(tester, 'Save & Next');

    expect(find.text('3. Livestock details'), findsOneWidget);
    expect(tabCount(tester, 'Livestock details'), '0');
    expect(find.text('ET0000000009'), findsNothing);
    expect(find.text('Select Species'), findsOneWidget);
    final DateTime now = DateTime.now();
    expect(
      find.text(
        '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}',
      ),
      findsOneWidget,
    );

    await tap(tester, 'Select Species');
    await tap(tester, 'Poultry');
    await tester.enterText(_input('Secondary identifier'), 'FLOCK-1');
    await tester.pumpAndSettle();
    await tap(tester, 'Select Sex');
    await tap(tester, 'Male');
    await tap(tester, 'Add livestock details');
    expect(find.text('ET0000000009'), findsNothing);
    expect(tabCount(tester, 'Livestock details'), '1');
    await tap(tester, 'Remove');
    await tap(tester, 'Save & Next');

    await tap(tester, 'Add vital event details');
    expect(find.text('FLOCK-1 · Poultry'), findsNothing);
    await tap(tester, 'e.g. ET0000000123');
    await tap(tester, 'FLOCK-1 · Poultry');
    expect(find.text('Mortality'), findsNothing);
    expect(find.text('Earlier note'), findsNothing);
    await tap(tester, 'Select Event type');
    await tap(tester, 'Mortality');
    expect(find.text('Earlier note'), findsNothing);

    await tap(tester, 'Submit');
    await tap(tester, 'Confirm & submit →');
    final List<dynamic> animals =
        script.saved[2]['section_payload'] as List<dynamic>;
    expect(animals, hasLength(1));
    expect(
      (animals.single as Map<String, dynamic>)['secondary_identifier'],
      'FLOCK-1',
    );
  });

  testWidgets('an older draft drops animals copied from earlier surveys', (
    WidgetTester tester,
  ) async {
    await setUpApp(tester);
    const String animals = 'livestock_animal_details_section_01';
    await database.writeSetting(
      'livestock_draft:${ApiEndpoints.daRegistryBaseUrl}:da@example.com:'
      'form-1:FR-7969454897',
      jsonEncode(<String, Object?>{
        'step': 2,
        'submission_id': 'submission-1',
        'records': <String, Object?>{
          'livestock_farmer_lookup': <Object?>[
            <String, Object?>{'farmer_id': 'FR-7969454897'},
          ],
          'livestock_survey_personnel_section_02': <Object?>[
            <String, Object?>{'surveyor_name': 'Lami Kuma'},
          ],
          animals: <Object?>[
            <String, Object?>{
              'species': 'CATTLE',
              'ear_tag_id': 'ET0000000009',
              'gender': 'SEX_FEMALE',
            },
            <String, Object?>{
              'species': 'POULTRY',
              'secondary_identifier': 'FLOCK-1',
              'gender': 'SEX_MALE',
            },
          ],
        },
        'autofilled': <String, Object?>{
          '$animals:0': <String>['species', 'ear_tag_id', 'gender'],
          '$animals:1': <String>['species', 'secondary_identifier', 'gender'],
        },
        'initialized': <String>[
          'livestock_farmer_lookup',
          'livestock_survey_personnel_section_02',
          animals,
        ],
      }),
    );
    await open(tester, _Script()..history = true);

    expect(find.text('3. Livestock details'), findsOneWidget);
    expect(tabCount(tester, 'Livestock details'), '0');
    expect(find.text('ET0000000009'), findsNothing);
    expect(find.text('Select Species'), findsOneWidget);
  });

  testWidgets('start over discards the livestock draft', (
    WidgetTester tester,
  ) async {
    await setUpApp(tester);
    final _Script script = _Script();
    await open(tester, script);
    await tap(tester, 'Save & Next');
    await tap(tester, 'Start over');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('1. Farmer lookup'), findsOneWidget);
  });
}

Finder _input(String label) {
  return find.descendant(
    of: find.byWidgetPredicate(
      (Widget widget) => widget is ReportFieldLabel && widget.label == label,
    ),
    matching: find.byType(TextField),
  );
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  final List<Map<String, dynamic>> saved = <Map<String, dynamic>>[];
  bool history = false;
  int finalized = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    Object body = <String, Object?>{'data': <String, Object?>{}};
    if (path == '/v1/da-services/registry_intake_form') {
      if (request.method == 'POST') {
        saved.add(
          jsonDecode(await request.finalize().bytesToString())
              as Map<String, dynamic>,
        );
        body = <String, Object?>{
          'data': <String, Object?>{'submission_id': 'submission-1'},
        };
      } else {
        body = _schema;
      }
    } else if (path == '/v1/da-services/registry_intake_form/finalize') {
      finalized++;
    } else if (path == '/v1/da-services/get_master_data') {
      body = <String, Object?>{
        'data':
            _master[request.url.queryParameters['field_name']] ?? <Object>[],
      };
    } else if (history && path == '/v1/da-services/farmers/farmer-1/details') {
      body = <String, Object?>{
        'data': <String, Object?>{'foundational_id': '1234567890123456'},
      };
    } else if (history && path == '/v1/da-services/agents/my-team') {
      body = <String, Object?>{
        'data': <String, Object?>{
          'reports_to': <String, Object?>{'full_name': 'Woreda Lead'},
        },
      };
    } else if (history &&
        path == '/v1/da-services/farmers/FR-7969454897/livestock') {
      body = _history;
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, List<Object?>> _master = <String, List<Object?>>{
  'LIVESTOCK_SPECIES': <Object?>[
    <String, Object?>{
      'code': 'CATTLE',
      'name': 'Cattle',
      'attributes': <String, Object?>{'requires_ear_tag': true},
    },
    <String, Object?>{
      'code': 'POULTRY',
      'name': 'Poultry',
      'attributes': <String, Object?>{'requires_ear_tag': false},
    },
  ],
  'LIVESTOCK_SEX': <Object?>[
    <String, Object?>{'code': 'SEX_MALE', 'name': 'Male'},
    <String, Object?>{'code': 'SEX_FEMALE', 'name': 'Female'},
  ],
  'LIVESTOCK_VITAL_EVENT_TYPE': <Object?>[
    <String, Object?>{'code': 'BIRTH', 'name': 'Birth'},
    <String, Object?>{'code': 'MORTALITY', 'name': 'Mortality'},
  ],
};

const Map<String, Object?> _history = <String, Object?>{
  'data': <String, Object?>{
    'livestock': <Object?>[
      <String, Object?>{
        'kind': 'record',
        'internal_record_id': 'h1',
        'farmer_id': 'FR-7969454897',
        'supervisor_name': 'Woreda Lead',
        'supervisor_mobile_number': '+251911000000',
      },
      <String, Object?>{
        'kind': 'record',
        'register_id': 'animals',
        'link_internal_record_id': 'h1',
        'species': 'CATTLE',
        'ear_tag_id': 'ET0000000009',
        'gender': 'Female',
      },
      <String, Object?>{
        'kind': 'record',
        'register_id': 'animals',
        'link_internal_record_id': 'h1',
        'species': 'POULTRY',
        'secondary_identifier': 'FLOCK-1',
        'gender': 'SEX_MALE',
      },
      <String, Object?>{
        'kind': 'record',
        'register_id': 'vital',
        'link_internal_record_id': 'h1',
        'ear_tag_id': 'FLOCK-1',
        'event_type': 'MORTALITY',
        'notes': 'Earlier note',
      },
    ],
  },
};

Map<String, Object?> _source(String attribute) => <String, Object?>{
  'type': 'api',
  'params': <String, Object?>{
    'attribute_id': attribute,
    'data_type': 'attribute',
  },
};

Map<String, Object?> _rule(
  String action,
  String field,
  String operator, [
  Object? value,
]) => <String, Object?>{
  'action': action,
  'condition': <String, Object?>{
    'field': field,
    'operator': operator,
    'value': ?value,
  },
};

Map<String, Object?> _section(
  String id,
  int order,
  String title,
  String register,
  List<Object?> widgets, {
  bool list = false,
}) => <String, Object?>{
  'section_id': id,
  'section_order': order,
  'section_register_id': register,
  'is_list': list,
  'section_ui_schema': <String, Object?>{
    'section-title': title,
    'panels': <Object?>[
      <String, Object?>{'widgets': widgets},
    ],
  },
};

Map<String, Object?> _text(String id, String label, {bool required = false}) =>
    <String, Object?>{
      'widget': 'text',
      'widget-id': id,
      'widget-label': label,
      'widget-required': required,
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
            _section('livestock_farmer_lookup', 1, 'Farmer lookup', 'holding', [
              _text('farmer_id', 'Farmer ID', required: true),
              _text('fayda_id', 'Fayda ID'),
            ]),
            _section(
              'livestock_survey_personnel_section_02',
              2,
              'Survey personnel',
              'holding',
              [
                _text('surveyor_name', 'DA name', required: true),
                _text('supervisor_name', 'Supervisor name'),
                _text('supervisor_mobile_number', 'Supervisor mobile number'),
              ],
            ),
            _section(
              'livestock_animal_details_section_01',
              3,
              'Livestock details',
              'animals',
              list: true,
              <Object?>[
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
                      'widget-copy-attributes': <String, Object?>{
                        'attributes': <String>['requires_ear_tag'],
                        'column': 'species_rules',
                      },
                      'widget-data-source': _source('LIVESTOCK_SPECIES'),
                    },
                    <String, Object?>{
                      'column-key': 'ear_tag_id',
                      'widget': 'text',
                      'widget-label': 'Ear tag',
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          _rule(
                            'hide',
                            'species_rules',
                            'contains',
                            'requires_ear_tag=false',
                          ),
                          _rule(
                            'require',
                            'species_rules',
                            'contains',
                            'requires_ear_tag=true',
                          ),
                        ],
                      },
                    },
                    <String, Object?>{
                      'column-key': 'secondary_identifier',
                      'widget': 'text',
                      'widget-label': 'Secondary identifier',
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          _rule(
                            'show',
                            'species_rules',
                            'contains',
                            'requires_ear_tag=false',
                          ),
                          _rule(
                            'require',
                            'species_rules',
                            'contains',
                            'requires_ear_tag=false',
                          ),
                        ],
                      },
                    },
                    <String, Object?>{
                      'column-key': 'gender',
                      'widget': 'select',
                      'widget-label': 'Sex',
                      'widget-required': true,
                      'widget-data-source': _source('LIVESTOCK_SEX'),
                    },
                    <String, Object?>{
                      'column-key': 'registration_date',
                      'widget': 'date',
                      'widget-label': 'Registration date',
                      'widget-data-default': 'today',
                      'widget-required': true,
                    },
                    <String, Object?>{
                      'column-key': 'species_rules',
                      'widget': 'text',
                      'widget-label': 'Species rules',
                      'widget-readonly': true,
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          _rule(
                            'hide',
                            'species_rules',
                            'notEquals',
                            '__shown_never__',
                          ),
                        ],
                      },
                    },
                  ],
                },
              ],
            ),
            _section(
              'livestock_vital_event_details_section_01',
              4,
              'Vital event details',
              'vital',
              list: true,
              <Object?>[
                <String, Object?>{
                  'widget': 'dialog-table',
                  'widget-data-dialog-title-add': 'Add vital event details',
                  'widget-data-columns': <Object?>[
                    <String, Object?>{
                      'column-key': 'ear_tag_id',
                      'widget': 'oan-animal-picker',
                      'widget-label': 'Ear tag / secondary identifier',
                      'widget-data-placeholder': 'e.g. ET0000000123',
                      'widget-autofill': <String, Object?>{
                        'fields': <String, Object?>{'species': 'species'},
                        'matchField': 'ear_tag_id',
                        'sourceSectionId':
                            'livestock_animal_details_section_01',
                      },
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          _rule('require', 'ear_tag_id', 'empty'),
                        ],
                      },
                      'widget-option-filter': <Object?>[
                        <String, Object?>{
                          'field': 'gender',
                          'operator': 'in',
                          'value': <String>['SEX_FEMALE'],
                          'when': <String, Object?>{
                            'field': 'event_type',
                            'operator': 'equals',
                            'value': 'BIRTH',
                          },
                        },
                      ],
                    },
                    <String, Object?>{
                      'column-key': 'species',
                      'widget': 'select',
                      'widget-label': 'Species',
                      'widget-readonly': true,
                      'widget-data-source': _source('LIVESTOCK_SPECIES'),
                    },
                    <String, Object?>{
                      'column-key': 'event_type',
                      'widget': 'select',
                      'widget-label': 'Event type',
                      'widget-data-source': _source(
                        'LIVESTOCK_VITAL_EVENT_TYPE',
                      ),
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          _rule('require', 'event_type', 'empty'),
                        ],
                      },
                    },
                    <String, Object?>{
                      'column-key': 'notes',
                      'widget': 'text',
                      'widget-label': 'Notes',
                      'widget-data-options': <String, Object?>{
                        'actions': <Object?>[
                          _rule('show', 'event_type', 'notEmpty'),
                        ],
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
