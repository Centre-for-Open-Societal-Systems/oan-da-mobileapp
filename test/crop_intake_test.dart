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
import 'package:open_agri_net/features/reports/domain/crop_intake.dart';
import 'package:open_agri_net/features/reports/domain/report_farmer.dart';
import 'package:open_agri_net/features/reports/presentation/report_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_intake_form.dart';

import 'crop_intake_helpers.dart';

void main() {
  test(
    'crop sown forms keep cultivation, harvesting, planning, and sowing',
    () {
      final List<CropSownForm> forms = cropSownFormsFromResponse(
        <String, Object?>{
          'data': <Object?>[
            <String, Object?>{
              'form_description': 'Cultivation intake form',
              'form_id': '6be15ab9-0f1b-4c38-995f-395d52a1b17a',
              'form_mnemonic': 'Crop cultivation intake',
              'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              'register_mnemonic': 'CropSown',
            },
            <String, Object?>{
              'form_description': 'Harvesting intake form',
              'form_id': '52150a37-153d-496d-9cd9-2a3815d6e13b',
              'form_mnemonic': 'Crop harvesting intake',
              'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              'register_mnemonic': 'CropSown',
            },
            <String, Object?>{
              'form_description': 'Planning intake form',
              'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
              'form_mnemonic': 'Crop planning intake',
              'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              'register_mnemonic': 'CropSown',
            },
            <String, Object?>{
              'form_description': 'Sowing intake form',
              'form_id': '4a7c2c98-0ffb-41d8-8fea-f22349823675',
              'form_mnemonic': 'Crop sowing intake',
              'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              'register_mnemonic': 'CropSown',
            },
          ],
        },
      );
      expect(forms, hasLength(4));
      expect(forms.first.formId, '6be15ab9-0f1b-4c38-995f-395d52a1b17a');
      expect(
        forms.map((CropSownForm form) => form.mnemonic),
        containsAll(<String>[
          'Crop cultivation intake',
          'Crop harvesting intake',
          'Crop planning intake',
          'Crop sowing intake',
        ]),
      );
    },
  );

  test('planning intake keeps labeled fields and their choices', () {
    final CropIntakeForm form = cropIntakeFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
        'form_mnemonic': 'Crop planning intake',
        'sections': <Object?>[
          <String, Object?>{
            'section_id': 'crop_farmer_lookup',
            'section_mnemonic': 'crop_farmer_lookup',
            'is_list': false,
            'fields': <Object?>[
              <String, Object?>{
                'field_name': 'created_at',
                'label': null,
                'data_type': 'datetime',
                'readonly': true,
              },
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
            'section_mnemonic': 'cs_intake_season',
            'fields': <Object?>[
              <String, Object?>{
                'field_name': 'production_season',
                'label': 'Production season',
                'data_type': 'string',
                'required': true,
                'choices': <Object?>[
                  <String, String>{
                    'value_display': 'Meher (main rains)',
                    'value_id': 'SEASON_MEHER',
                  },
                  <String, String>{
                    'value_display': 'Belg (short rains)',
                    'value_id': 'SEASON_BELG',
                  },
                ],
              },
              <String, Object?>{
                'field_name': 'cropping_system',
                'label': 'Cropping System',
                'data_type': 'string',
                'options': <Object?>[
                  <String, String>{
                    'label': 'Mono Cropping',
                    'value': 'MONO_CROPPING',
                  },
                ],
              },
            ],
          },
        ],
      },
    });

    expect(form.formId, '5bf0068c-ce19-46f8-874c-7147997f793b');
    expect(form.mnemonic, 'Crop planning intake');
    expect(form.sections, hasLength(2));
    expect(form.sections.first.title, 'Crop Farmer Lookup');
    expect(form.sections.first.fields.single.name, 'farmer_id');
    expect(form.sections.first.fields.single.required, isTrue);
    expect(form.sections[1].title, 'Intake Season');
    expect(form.sections[1].fields.first.choices.first.id, 'SEASON_MEHER');
    expect(form.sections[1].fields.last.choices.single.label, 'Mono Cropping');
  });

  testWidgets('submit crop report loads the planning intake form', (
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
        pending: false,
      ),
    );
    final _IntakeScript script = _IntakeScript();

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

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const ReportPage(kind: ReportKind.crop),
          ),
        );
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/get_all_intake_forms'));
    expect(
      script.paths,
      isNot(contains('/v1/da-services/crop-sown/intake-form')),
    );

    await tester.tap(find.text('Select farmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registry Farmer'));
    await tester.pumpAndSettle();
    expect(find.text('Select form'), findsOneWidget);
    await tester.tap(find.text('Select form'));
    await tester.pumpAndSettle();
    expect(find.text('Planning intake form'), findsOneWidget);
    await tester.tap(find.text('Planning intake form'));
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/registry_intake_form'));
    expect(find.text('Farmer lookup'), findsWidgets);
    expect(find.text('Farmer ID'), findsOneWidget);
    expect(find.text('FR-88466'), findsWidgets);
    expect(find.byType(ReportIntakeForm), findsNothing);

    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(find.text('Crop year'), findsOneWidget);
    expect(script.paths, contains('/v1/da-services/get_master_data'));
    await tester.tap(find.text('Select crop year'));
    await tester.pumpAndSettle();
    expect(find.text('2019 Ethiopian calendar (2026)'), findsOneWidget);
    await tester.tap(find.text('2019 Ethiopian calendar (2026)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select production season'));
    await tester.pumpAndSettle();
    expect(find.text('Meher (main rains)'), findsOneWidget);
    expect(find.text('Belg (short rains)'), findsOneWidget);
    expect(find.text('Irrigation (dry season)'), findsOneWidget);
    expect(
      script.farmerQueries,
      contains(
        predicate<Map<String, String>>(
          (Map<String, String> query) =>
              query['search_text'] == '' &&
              query['current_page'] == '1' &&
              query['page_size'] == '50',
        ),
      ),
    );

    await tester.tap(find.text('Meher (main rains)'));
    await tester.pumpAndSettle();
    await submitIntake(
      tester,
      onConfirm: () {
        expect(find.text('Crop year / season'), findsOneWidget);
        expect(
          find.text('2019 Ethiopian calendar (2026) / Meher (main rains)'),
          findsOneWidget,
        );
      },
    );
    expect(
      script.paths,
      contains('/v1/da-services/registry_intake_form/finalize'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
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

class _IntakeScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<String?> forms = <String?>[];
  final List<Map<String, String>> farmerQueries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    forms.add(request.url.queryParameters['form']);
    if (request.url.path == '/v1/da-services/farmers') {
      farmerQueries.add(Map<String, String>.from(request.url.queryParameters));
    }
    final Object body =
        request.url.path == '/v1/da-services/get_all_intake_forms'
        ? _intakeForms
        : request.url.path == '/v1/da-services/farmers'
        ? _farmers
        : request.url.path == '/v1/da-services/registry_intake_form/finalize'
        ? _cropFinalize
        : request.url.path == '/v1/da-services/registry_intake_form'
        ? (request.method == 'POST' ? _cropSave : _registryForm)
        : request.url.path == '/v1/da-services/get_master_data'
        ? _masterData(request.url.queryParameters['field_name'])
        : request.url.path == '/v1/da-services/me'
        ? _me
        : _payload;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _intakeForms = <String, Object?>{
  'data': <Object?>[
    <String, Object?>{
      'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
      'form_mnemonic': 'Crop planning intake',
      'form_description': 'Planning intake form',
      'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
      'register_mnemonic': 'CropSown',
    },
    <String, Object?>{
      'form_id': '6be15ab9-0f1b-4c38-995f-395d52a1b17a',
      'form_mnemonic': 'Crop cultivation intake',
      'form_description': 'Cultivation intake form',
    },
    <String, Object?>{
      'form_id': '52150a37-153d-496d-9cd9-2a3815d6e13b',
      'form_mnemonic': 'Crop harvesting intake',
      'form_description': 'Harvesting intake form',
    },
    <String, Object?>{
      'form_id': '4a7c2c98-0ffb-41d8-8fea-f22349823675',
      'form_mnemonic': 'Crop sowing intake',
      'form_description': 'Sowing intake form',
    },
  ],
  'status': 'success',
};

const Map<String, Object?> _farmers = <String, Object?>{
  'data': <String, Object?>{
    'farmers': <Object?>[
      <String, Object?>{
        'functional_record_id': 'FR-88466',
        'farmer_id': 'FR-88466',
        'farmer_name': 'Registry Farmer',
        'foundational_id': '4563214569874123',
        'kebele': 'Bako',
        'woreda': 'Tibe',
      },
    ],
  },
};

const Map<String, Object?> _me = <String, Object?>{
  'data': <String, Object?>{
    'user': <String, Object?>{'full_name': 'DA Agent', 'mobile': '0911000000'},
  },
};

Map<String, Object?> _masterData(String? fieldName) {
  if (fieldName == 'CROP_SEASON') {
    return <String, Object?>{
      'data': <Object?>[
        <String, Object?>{
          'id': 'SEASON_MEHER',
          'code': 'SEASON_MEHER',
          'name': 'Meher (main rains)',
        },
        <String, Object?>{
          'id': 'SEASON_BELG',
          'code': 'SEASON_BELG',
          'name': 'Belg (short rains)',
        },
        <String, Object?>{
          'id': 'SEASON_IRRIGATION',
          'code': 'SEASON_IRRIGATION',
          'name': 'Irrigation (dry season)',
        },
      ],
    };
  }
  return <String, Object?>{
    'data': <Object?>[
      <String, Object?>{
        'id': '2026',
        'code': '2026',
        'name': '2019 Ethiopian calendar (2026)',
      },
    ],
  };
}

const Map<String, Object?> _registryForm = <String, Object?>{
  'data': <String, Object?>{
    'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
    'form_name': 'cropsown',
    'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
    'intake_form': <String, Object?>{
      'form_description': 'Planning intake form',
      'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
      'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
      'tabs': <Object?>[
        <String, Object?>{
          'sections': <Object?>[
            <String, Object?>{
              'section_id': 'crop_farmer_lookup',
              'section_order': 1,
              'section_register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              'is_list': false,
              'section_ui_schema': <String, Object?>{
                'section-title': 'Farmer lookup',
                'panels': <Object?>[
                  <String, Object?>{
                    'widgets': <Object?>[
                      <String, Object?>{
                        'widget': 'text',
                        'widget-id': 'farmer_id',
                        'widget-label': 'Farmer ID',
                        'widget-required': true,
                        'widget-data-path':
                            '6b06a95a-9a6c-5a33-a33d-c1625716c59c.farmer_id',
                      },
                      <String, Object?>{
                        'widget': 'text',
                        'widget-id': 'fayda_id',
                        'widget-label': 'Fayda ID (FAN or FIN)',
                        'widget-data-path':
                            '6b06a95a-9a6c-5a33-a33d-c1625716c59c.fayda_id',
                      },
                    ],
                  },
                ],
              },
            },
            <String, Object?>{
              'section_id': 'cropsown_common_intake_season_section_01',
              'section_order': 2,
              'section_register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              'is_list': false,
              'section_ui_schema': <String, Object?>{
                'section-title': 'Production season',
                'panels': <Object?>[
                  <String, Object?>{
                    'widgets': <Object?>[
                      <String, Object?>{
                        'widget': 'select',
                        'widget-id': 'crop_year',
                        'widget-label': 'Crop year',
                        'widget-required': true,
                        'widget-data-source': <String, Object?>{
                          'type': 'api',
                          'params': <String, Object?>{
                            'attribute_id': 'CROP_YEAR',
                            'data_type': 'attribute',
                          },
                        },
                      },
                      <String, Object?>{
                        'widget': 'select',
                        'widget-id': 'production_season',
                        'widget-label': 'Production season',
                        'widget-required': true,
                        'widget-data-source': <String, Object?>{
                          'type': 'api',
                          'params': <String, Object?>{
                            'attribute_id': 'CROP_SEASON',
                            'data_type': 'attribute',
                          },
                        },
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

const Map<String, Object?> _cropSave = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'submission_id': 'crop-submission-1',
    'section_payloads': <Object?>[
      <String, Object?>{
        'is_list': false,
        'records': <Object?>[
          <String, Object?>{
            'farmer_id': 'FR-88466',
            'internal_record_id': 'crop-record-1',
          },
        ],
      },
    ],
  },
};

const Map<String, Object?> _cropFinalize = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{'application_reference': 'CROP-REF-1'},
};

const Map<String, Object?> _payload = <String, Object?>{
  'data': <String, Object?>{
    'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
    'form_mnemonic': 'Crop planning intake',
    'sections': <Object?>[
      <String, Object?>{
        'section_mnemonic': 'crop_farmer_lookup',
        'section_id': 'crop_farmer_lookup',
        'fields': <Object?>[
          <String, Object?>{
            'field_name': 'farmer_id',
            'label': 'Farmer ID',
            'data_type': 'string',
            'required': true,
            'readonly': false,
          },
        ],
      },
      <String, Object?>{
        'section_mnemonic': 'cs_intake_season',
        'section_id': 'season',
        'fields': <Object?>[
          <String, Object?>{
            'field_name': 'crop_year',
            'label': 'Crop year',
            'data_type': 'string',
            'required': true,
          },
          <String, Object?>{
            'field_name': 'production_season',
            'label': 'Production season',
            'data_type': 'string',
            'required': true,
            'choices': <Object?>[
              <String, String>{
                'value_display': 'Meher (main rains)',
                'value_id': 'SEASON_MEHER',
              },
            ],
          },
        ],
      },
    ],
  },
};
