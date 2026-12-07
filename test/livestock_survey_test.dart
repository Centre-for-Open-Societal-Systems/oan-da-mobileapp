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
import 'package:open_agri_net/features/reports/domain/crop_geo.dart';
import 'package:open_agri_net/features/reports/domain/livestock_intake.dart';
import 'package:open_agri_net/features/reports/domain/livestock_search.dart';
import 'package:open_agri_net/features/reports/domain/report_farmer.dart';
import 'package:open_agri_net/features/reports/presentation/report_page.dart';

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
    final LivestockIntakeForm? form = livestockIntakeFromResponse(
      _intakeBody,
    );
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

  testWidgets('livestock search loads the herd and place lists', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _LivestockScript script = _LivestockScript();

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

    await tester.enterText(find.byType(TextField), 'FR-906129387150');
    await tester.tap(find.text('Search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      script.paths,
      contains('/v1/da-services/farmers/FR-906129387150/livestock'),
    );
    expect(
      script.queries,
      containsAll(<Map<String, String>>[
        <String, String>{'level_id': 'l2', 'parent_level_value_id': 'ET01'},
        <String, String>{'level_id': 'l3', 'parent_level_value_id': 'ET0101'},
        <String, String>{'level_id': 'l4', 'parent_level_value_id': 'ET010101'},
      ]),
    );
    expect(
      find.text('Apidingijobhdjmeklj Automation Synthetic'),
      findsOneWidget,
    );
    final CropGeoLists lists = ProviderScope.containerOf(
      tester.element(find.byType(ReportPage)),
    ).read(livestockGeoListsProvider);
    expect(lists.zones.single.name, 'North Western');
    expect(lists.woredas.single.name, 'Tahtay Adiyabo');
    expect(lists.kebeles.single.name, 'Adi Hageray');

    await tester.ensureVisible(find.text('Edit'));
    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      script.paths,
      contains('/v1/da-services/livestock/intake-form'),
    );
    expect(find.text('Farmer lookup'), findsOneWidget);
    expect(find.text('FR-906129387150'), findsWidgets);
    expect(find.text('Livestock Holding'), findsNothing);
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _LivestockScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    queries.add(request.url.queryParameters);
    final bool intake = request.url.path.contains('intake-form');
    final bool livestock = request.url.path.endsWith('/livestock');
    final Object body = intake
        ? _intakeBody
        : livestock
        ? _livestockBody
        : <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'values': <Map<String, String>>[
                <String, String>{
                  'level_value_id':
                      request.url.queryParameters['level_id'] == 'l2'
                      ? 'ET0101'
                      : request.url.queryParameters['level_id'] == 'l3'
                      ? 'ET010101'
                      : 'ET01010101',
                  'level_value_mnemonic':
                      request.url.queryParameters['level_id'] == 'l2'
                      ? 'North Western'
                      : request.url.queryParameters['level_id'] == 'l3'
                      ? 'Tahtay Adiyabo'
                      : 'Adi Hageray',
                },
              ],
            },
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
