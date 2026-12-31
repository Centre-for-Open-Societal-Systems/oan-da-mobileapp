import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/network/api_result.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/core/widgets/light_app_bar.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_profile_avatar.dart';
import 'package:open_agri_net/features/reports/domain/crop_intake.dart';
import 'package:open_agri_net/features/reports/domain/registry_intake_error.dart';
import 'package:open_agri_net/features/reports/presentation/crop_registry_intake_page.dart';
import 'package:open_agri_net/features/reports/presentation/intake_confirm_page.dart';
import 'package:open_agri_net/features/reports/presentation/intake_success_page.dart';

import 'crop_intake_helpers.dart';

const String _refused =
    'The Livestock Registry did not accept this step: Ear tag ET1 is already '
    'registered. Please correct it and submit again.';
const String _unreachable =
    'The Livestock Registry could not be reached, so we could not send the '
    'survey for approval. Please try again in a few minutes.';

ApiResult _result(int status, Map<String, Object?> body) =>
    interpretResponse(statusCode: status, body: jsonEncode(body));

void main() {
  group('describeRegistryIntakeError', () {
    test('shows the backend message ahead of details', () {
      expect(
        describeRegistryIntakeError(
          _result(502, <String, Object?>{
            'message': _refused,
            'details': <String, Object?>{
              'registry_message': 'Ear tag ET1 is already registered',
            },
          }),
        ),
        _refused,
      );
    });

    test('replaces the old fixed messages', () {
      String describe(int status, String message, [String? reason]) =>
          describeRegistryIntakeError(
            _result(status, <String, Object?>{
              'message': message,
              if (reason != null)
                'details': <String, Object?>{'registry_message': reason},
            }),
          );
      expect(
        describe(502, 'Registry could not complete the request.'),
        'The registry could not complete the request and did not say why. '
        'Please try again; if it keeps failing, contact support.',
      );
      expect(
        describe(502, 'Registry could not complete the request.', 'Bad tag'),
        'The registry did not accept the survey: Bad tag',
      );
      expect(
        describe(403, 'Registry access is not there. Contact Admin.'),
        'You do not have access to this registry. '
        'Please contact your administrator.',
      );
      expect(
        describe(500, 'Registry is not configured.'),
        'This survey is not set up yet. Please contact your administrator.',
      );
      for (final int status in <int>[503, 504]) {
        expect(
          describe(status, 'Registry is unavailable. Try again shortly.'),
          'The registry could not be reached. '
          'Please try again in a few minutes.',
        );
      }
      expect(
        describe(401, 'Unauthorized'),
        'Your session has ended. Please sign in again.',
      );
      expect(
        describeRegistryIntakeError(const ApiResult.offline()),
        'Could not reach the server. Check your connection and try again.',
      );
      expect(
        describeRegistryIntakeError(
          interpretResponse(statusCode: 503, body: ''),
        ),
        'The registry could not be reached. '
        'Please try again in a few minutes.',
      );
    });
  });

  group('describeIntakeSubmitError', () {
    final ApiResult refused = _result(502, <String, Object?>{
      'message': _refused,
    });

    test('names the failed step and the steps kept', () {
      expect(
        describeIntakeSubmitError(
          IntakeSubmitError(refused, step: 'Breeding details', saved: 6),
        ),
        '"Breeding details" was not saved. $_refused '
        'The 6 steps saved before it are kept and will not be sent again.',
      );
      expect(
        describeIntakeSubmitError(
          IntakeSubmitError(refused, step: 'Location', saved: 1),
        ),
        '"Location" was not saved. $_refused '
        'The step saved before it is kept and will not be sent again.',
      );
      expect(
        describeIntakeSubmitError(
          IntakeSubmitError(refused, step: 'Farmer lookup', saved: 0),
        ),
        '"Farmer lookup" was not saved. $_refused',
      );
    });

    test('explains a failed send for approval', () {
      expect(
        describeIntakeSubmitError(
          IntakeSubmitError(
            _result(503, <String, Object?>{'message': _unreachable}),
            step: null,
            saved: 3,
          ),
        ),
        'Every step was saved, but the survey was not sent for approval. '
        '$_unreachable Your saved steps are kept: submit again to retry.',
      );
    });

    test('ends the reason with a full stop', () {
      expect(
        describeIntakeSubmitError(
          IntakeSubmitError(
            _result(502, <String, Object?>{
              'message': 'Registry could not complete the request.',
              'details': <String, Object?>{'registry_message': 'Bad tag'},
            }),
            step: 'Livestock details',
            saved: 0,
          ),
        ),
        '"Livestock details" was not saved. '
        'The registry did not accept the survey: Bad tag.',
      );
    });
  });

  for (final String form in <String>['livestock', 'cropsown']) {
    final bool livestock = form == 'livestock';
    final String survey = livestock ? 'Livestock Survey' : 'Crop Sown Survey';
    final String submit = livestock ? 'Submit' : 'Submit Crop Sown Survey';

    testWidgets('$form explains a form that could not be loaded', (
      WidgetTester tester,
    ) async {
      await _open(tester, _Script(form)..failLoad = true);
      expect(find.text(_refused), findsOneWidget);
    });

    testWidgets('$form reviews the request and returns with entries kept', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script(form);
      await _open(tester, script);
      await _tap(tester, 'Next Step');
      await _tap(tester, 'Next Step');
      await _tap(tester, 'Add details');
      await tester.enterText(find.byType(TextField).last, 'Note');
      await tester.pumpAndSettle();

      for (final Finder leave in <Finder>[
        find.byType(AppBackButton),
        find.byKey(const Key('intake-confirm-cancel')),
      ]) {
        await _tap(tester, submit);
        expect(find.byType(IntakeConfirmPage), findsOneWidget);
        expect(tester.widget<LightAppBar>(find.byType(LightAppBar)).title, '');
        expect(find.byType(FarmerProfileAvatar), findsOneWidget);
        expect(find.text('Submit $survey for First Farmer?'), findsOneWidget);
        expect(find.text('First Farmer — FR-7969454897'), findsOneWidget);
        expect(find.text('Farmer ID, DA name'), findsOneWidget);
        expect(find.text('Details (1 record)'), findsOneWidget);
        expect(find.text('Submission date'), findsOneWidget);
        expect(
          tester.getTopLeft(intakeConfirmButton).dy,
          lessThan(
            tester
                .getTopLeft(find.byKey(const Key('intake-confirm-cancel')))
                .dy,
          ),
        );

        await tester.ensureVisible(leave);
        await tester.pumpAndSettle();
        await tester.tap(leave);
        await tester.pumpAndSettle();
        expect(find.byType(IntakeConfirmPage), findsNothing);
        expect(find.text('Note'), findsOneWidget);
        expect(script.saved, isEmpty);
        expect(script.finalized, 0);
      }
    });

    for (final bool back in <bool>[false, true]) {
      testWidgets('$form leaves the success screen with '
          '${back ? 'system back' : 'Done'}', (WidgetTester tester) async {
        await _open(tester, _Script(form));
        await _tap(tester, 'Next Step');
        await _tap(tester, 'Next Step');
        await _tap(tester, submit);
        await confirmIntake(tester);

        expect(find.byType(IntakeSuccessPage), findsOneWidget);
        expect(find.byType(LightAppBar), findsNothing);
        expect(find.text('$survey submitted'), findsOneWidget);
        expect(
          find.text(
            'The form for First Farmer (FR-7969454897) has been sent for '
            'approval.',
          ),
          findsOneWidget,
        );
        expect(find.text('Pending approval'), findsOneWidget);

        if (back) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        } else {
          await _tap(tester, 'Done');
        }
        expect(find.byType(IntakeSuccessPage), findsNothing);
        expect(
          find.byType(CropRegistryIntakePage, skipOffstage: false),
          findsNothing,
        );
      });
    }

    testWidgets('$form explains a refused section save', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script(form)..refuse = 'details';
      await _open(tester, script);
      await _tap(tester, 'Next Step');
      await _tap(tester, 'Next Step');
      await _tap(tester, 'Add details');
      await tester.enterText(find.byType(TextField).last, 'Note');
      await tester.pumpAndSettle();
      expect(script.saved, isEmpty);
      await _tap(tester, submit);
      await confirmIntake(tester);

      expect(find.text('$survey not submitted'), findsOneWidget);
      expect(
        find.text(
          '"Details" was not saved. $_refused '
          'The 2 steps saved before it are kept and will not be sent again.',
        ),
        findsOneWidget,
      );
      expect(script.finalized, 0);

      script.refuse = '';
      await _tap(tester, submit);
      expect(find.text('$survey not submitted'), findsNothing);
      await confirmIntake(tester);
      expect(script.saved, <String>['lookup', 'personnel', 'details']);
      expect(script.finalized, 1);
      expect(script.saved.where((String id) => id == 'lookup'), hasLength(1));
    });

    testWidgets('$form explains a failed send for approval', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script(form)..failFinalize = true;
      await _open(tester, script);
      await _tap(tester, 'Next Step');
      await _tap(tester, 'Next Step');
      await _tap(tester, submit);
      await confirmIntake(tester);

      expect(script.finalized, 1);
      expect(find.text('$survey not submitted'), findsOneWidget);
      expect(
        find.text(
          'Every step was saved, but the survey was not sent for approval. '
          '$_unreachable Your saved steps are kept: submit again to retry.',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('cropsown retry keeps leading steps already saved', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script('cropsown')..refuse = 'personnel';
    await _open(tester, script);
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Submit Crop Sown Survey');
    await confirmIntake(tester);
    expect(
      find.text(
        '"Personnel" was not saved. $_refused '
        'The step saved before it is kept and will not be sent again.',
      ),
      findsOneWidget,
    );
    expect(find.text('2. Personnel'), findsOneWidget);
    script.refuse = '';
    await _tap(tester, 'Next Step');
    await _tap(tester, 'Submit Crop Sown Survey');
    await confirmIntake(tester);
    expect(script.saved, <String>['lookup', 'personnel']);
    expect(script.finalized, 1);
  });
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, _Script script) async {
  tester.view.physicalSize = const Size(500, 1600);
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
        home: CropRegistryIntakePage(
          form: const CropSownForm(
            formId: 'form-1',
            mnemonic: 'Intake',
            description: 'Intake',
            registerId: 'holding',
            registerMnemonic: 'Holding',
          ),
          farmer: const RegistryFarmer(
            farmerId: 'farmer-1',
            name: 'First Farmer',
            regId: 'FR-7969454897',
            kebele: '',
            woreda: '',
            region: '',
            phone: '',
          ),
          formName: script.form,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  _Script(this.form);

  final String form;
  final List<String> saved = <String>[];
  String refuse = '';
  bool failFinalize = false;
  bool failLoad = false;
  int finalized = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    int status = 200;
    Object body = <String, Object?>{'data': <String, Object?>{}};
    if (path == '/v1/da-services/registry_intake_form') {
      if (request.method == 'POST') {
        final Map<String, dynamic> sent = jsonDecode(
          await request.finalize().bytesToString(),
        ) as Map<String, dynamic>;
        final String id = sent['section_id'] as String;
        if (id == refuse) {
          status = 502;
          body = <String, Object?>{
            'message': _refused,
            'details': <String, Object?>{
              'registry_message': 'Ear tag ET1 is already registered',
            },
          };
        } else {
          saved.add(id);
          body = <String, Object?>{
            'data': <String, Object?>{'submission_id': 'submission-1'},
          };
        }
      } else if (failLoad) {
        status = 502;
        body = <String, Object?>{
          'message': _refused,
          'details': <String, Object?>{
            'registry_message': 'Ear tag ET1 is already registered',
          },
        };
      } else {
        body = _schema(form);
      }
    } else if (path == '/v1/da-services/registry_intake_form/finalize') {
      finalized++;
      if (failFinalize) {
        status = 503;
        body = <String, Object?>{
          'message': _unreachable,
          'details': <String, Object?>{'registry_message': 'Timed out'},
        };
      }
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

Map<String, Object?> _section(
  String id,
  int order,
  String title,
  Map<String, Object?> widget, {
  bool list = false,
}) => <String, Object?>{
  'section_id': id,
  'section_order': order,
  'section_register_id': list ? 'details-register' : 'holding',
  'is_list': list,
  'section_ui_schema': <String, Object?>{
    'section-title': title,
    'panels': <Object?>[
      <String, Object?>{
        'widgets': <Object?>[widget],
      },
    ],
  },
};

Map<String, Object?> _schema(String form) => <String, Object?>{
  'data': <String, Object?>{
    'form_id': 'form-1',
    'form_name': form,
    'register_id': 'holding',
    'intake_form': <String, Object?>{
      'form_description': 'Intake',
      'tabs': <Object?>[
        <String, Object?>{
          'sections': <Object?>[
            _section('lookup', 1, 'Farmer lookup', <String, Object?>{
              'widget': 'text',
              'widget-id': 'farmer_id',
              'widget-label': 'Farmer ID',
            }),
            _section('personnel', 2, 'Personnel', <String, Object?>{
              'widget': 'text',
              'widget-id': 'surveyor_name',
              'widget-label': 'DA name',
            }),
            _section('details', 3, 'Details', <String, Object?>{
              'widget': 'dialog-table',
              'widget-data-dialog-title-add': 'Add details',
              'widget-data-columns': <Object?>[
                <String, Object?>{
                  'column-key': 'notes',
                  'widget': 'text',
                  'widget-label': 'Notes',
                },
              ],
            }, list: true),
          ],
        },
      ],
    },
  },
};
