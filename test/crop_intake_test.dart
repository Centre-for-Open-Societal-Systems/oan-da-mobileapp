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

void main() {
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

    tester.state<NavigatorState>(find.byType(Navigator)).push(
      MaterialPageRoute<void>(
        builder: (_) => const ReportPage(kind: ReportKind.crop),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/crop-sown/intake-form'));
    expect(script.forms, contains('planning'));

    await tester.enterText(find.byType(TextField), 'FR-88466');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Crop Sown'), findsOneWidget);
    expect(find.text('Production Season'), findsOneWidget);
    expect(find.text('FR-88466'), findsWidgets);
    expect(find.byType(ReportIntakeForm), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select production season'));
    await tester.pumpAndSettle();
    expect(find.text('Meher'), findsOneWidget);
    expect(find.text('Belg'), findsOneWidget);
    expect(find.text('Irrigation'), findsOneWidget);
    await tester.tap(find.text('Meher'));
    await tester.pumpAndSettle();
    expect(find.text('Meher'), findsOneWidget);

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

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    forms.add(request.url.queryParameters['form']);
    final Object body = request.url.path == '/v1/da-services/farmers'
        ? _farmers
        : _payload;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _farmers = <String, Object?>{
  'data': <String, Object?>{
    'farmers': <Object?>[
      <String, Object?>{
        'functional_record_id': 'FR-88466',
        'farmer_id': 'FR-88466',
        'farmer_name': 'Registry Farmer',
        'kebele': 'Bako',
        'woreda': 'Tibe',
      },
    ],
  },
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
