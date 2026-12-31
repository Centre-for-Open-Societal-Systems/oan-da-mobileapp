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
import 'package:open_agri_net/features/farmers/data/farmer_detail_data.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_detail_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_detail_widgets.dart';

void main() {
  test('land details give a holdings summary and plot fields', () {
    final FarmerHoldings holdings = farmerHoldingsFromResponse(_land);
    expect(holdings.totalPlots, 1);
    expect(holdings.totalArea, 20);
    expect(holdings.ownedArea, 20);
    expect(holdings.rentedArea, 0);
    expect(holdings.farmingType, 'crop_farming');
    final HoldingPlot plot = holdings.plots.single;
    expect(plot.landId, 'Test/45621/4562');
    expect(plot.base.kebele, 'Ademeti');
    expect(plot.certificate, isTrue);
    expect(plot.gps, isEmpty);
    expect(farmerHoldingsFromResponse(null).isEmpty, isTrue);
  });

  testWidgets('holdings show the summary and one card per plot', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script((Uri uri) => (200, _land));
    await _open(tester, script, FarmerProfileSection.holdings);
    expect(
      script.uris.single.path,
      '/v1/da-services/farmers/internal-1/land_details',
    );
    expect(find.text('Holdings summary'), findsOneWidget);
    expect(find.byType(FarmerDetailCard), findsNWidgets(2));
    expect(find.text('Test/45621/4562'), findsOneWidget);
    expect(find.text('Not recorded'), findsOneWidget);
    expect(find.text('01 Dec 2026'), findsOneWidget);

    await _tab(tester, 'Plot 1: 20 Hectare, Test');
    expect(find.text('Holdings summary'), findsNothing);
    expect(find.byType(FarmerDetailCard), findsOneWidget);
  });

  testWidgets('plot numbers stay stable when filtered and are localized', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(
      (Uri uri) => (
        200,
        _body(<Object>[
          <String, Object?>{
            'is_list': true,
            'records': <Object>[
              <String, Object?>{'record_name': 'North'},
              <String, Object?>{'record_name': 'South'},
            ],
          },
        ]),
      ),
    );
    await _open(
      tester,
      script,
      FarmerProfileSection.holdings,
      locale: const Locale('am'),
    );
    expect(find.text('እርሻ 1: North'), findsNWidgets(2));
    await _tab(tester, 'እርሻ 2: South');
    expect(
      tester.widget<FarmerDetailCard>(find.byType(FarmerDetailCard)).title,
      'እርሻ 2: South',
    );
  });

  testWidgets('a failed holdings call can be retried', (
    WidgetTester tester,
  ) async {
    bool fail = true;
    final _Script script = _Script(
      (Uri uri) => fail
          ? (500, <String, Object?>{'message': 'down'})
          : (200, <String, Object?>{'data': <Object>[]}),
    );
    await _open(tester, script, FarmerProfileSection.holdings);
    expect(find.text('Could not load these details.'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(
      find.text('No plots recorded in the Farmer Registry.'),
      findsOneWidget,
    );
  });

  testWidgets('crop stages load from the register tab', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script((Uri uri) {
      final Map<String, String> query = uri.queryParameters;
      if (uri.path.endsWith('/intake-form')) {
        return (200, _schema);
      }
      if (query['source'] == 'register') {
        return (200, _register);
      }
      if (query['tab_id'] == 'cropsown_planning_tab') {
        return (200, _planning);
      }
      return (200, _body(<String, Object?>{'crops': <Object>[]}));
    });
    await _open(tester, script, FarmerProfileSection.crops);
    expect(find.text('CS-1'), findsOneWidget);
    expect(find.text('CROP SOWN ID'), findsOneWidget);

    await _tab(tester, 'Planning');
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.queryParameters['internal_record_id'] == 'rec-1' &&
            uri.queryParameters['tab_id'] == 'cropsown_planning_tab',
      ),
      isTrue,
    );
    expect(find.text('Crop Planning Details'), findsOneWidget);
    expect(find.byType(FarmerDetailRecords), findsNothing);
    expect(find.text('Teff'), findsOneWidget);

    await _tab(tester, 'Crop Sown');
    expect(find.text('Belg'), findsOneWidget);

    await _tab(tester, 'Sowing');
    expect(find.text('No records'), findsOneWidget);

    await _tab(tester, 'Production');
    expect(find.text('Production summary'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('No records'), findsNothing);
  });

  testWidgets('a holdings summary without plots shows no empty card', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(
      (Uri uri) => (
        200,
        _body(<Object>[
          <String, Object?>{
            'is_list': false,
            'records': <Object>[
              <String, Object?>{'total_land_area': 4.0},
            ],
          },
        ]),
      ),
    );
    await _open(tester, script, FarmerProfileSection.holdings);
    expect(find.text('Holdings summary'), findsOneWidget);
    expect(
      find.text('No plots recorded in the Farmer Registry.'),
      findsNothing,
    );
  });

  testWidgets('livestock tabs hide empty cards beside records', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(
      (Uri uri) => (
        200,
        _body(<String, Object?>{
          'livestock': <Object>[
            <String, Object?>{
              'application_reference': 'LS-1',
              'sections': <Object>[
                <String, Object?>{
                  'section_id': 'livestock_vaccination_details_section_01',
                  'records': <Object>[
                    <String, Object?>{'ear_tag_id': 'ET1'},
                  ],
                },
              ],
            },
          ],
        }),
      ),
    );
    await _open(tester, script, FarmerProfileSection.livestock);
    await _tab(tester, 'Health & Vaccination');
    expect(find.text('Vaccination Details · ET1'), findsOneWidget);
    expect(find.text('No records'), findsNothing);
    await _tab(tester, 'Breeding & Vital Events');
    expect(find.text('No records'), findsNWidgets(2));
  });

  testWidgets('crop stages fall back to the newest submission', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script((Uri uri) {
      final Map<String, String> query = uri.queryParameters;
      if (uri.path.endsWith('/intake-form')) {
        return (200, _schema);
      }
      if (query['source'] == 'submission') {
        return (
          200,
          _body(<String, Object?>{
            'crops': <Object>[
              <String, Object?>{
                'submission_id': 'sub-1',
                'form_id': 'form-1',
                'application_reference': 'APP-1',
                'approval_status': 'PENDING',
              },
            ],
          }),
        );
      }
      if (query['submission_id'] == 'sub-1') {
        return (200, _planning);
      }
      return (404, <String, Object?>{'message': 'none'});
    });
    await _open(tester, script, FarmerProfileSection.crops);
    expect(find.text('Farmer Identity'), findsOneWidget);
    expect(find.text('Crop history'), findsNothing);
    expect(find.text('APP-1'), findsNothing);
    await _tab(tester, 'Planning');
    expect(find.text('Teff'), findsOneWidget);
  });

  testWidgets('planning records are titled like the web', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script((Uri uri) {
      final Map<String, String> query = uri.queryParameters;
      if (uri.path.endsWith('/intake-form')) {
        return (
          200,
          _body(<String, Object?>{
            'form_id': 'form-1',
            'sections': <Object>[
              <String, Object?>{
                'section_id': 'cropsown_planning_details_section_01',
                'fields': <Object>[
                  <String, Object?>{'field_name': 'land_id', 'label': 'Land'},
                  <String, Object?>{'field_name': 'commodity', 'label': 'Crop'},
                  <String, Object?>{'field_name': 'created_at', 'label': null},
                  <String, Object?>{
                    'field_name': 'variety',
                    'label': 'Variety',
                  },
                ],
              },
            ],
          }),
        );
      }
      if (query['source'] == 'register') {
        return (200, _register);
      }
      if (query['tab_id'] == 'cropsown_planning_tab') {
        return (
          200,
          _body(<String, Object?>{
            'tabs': <Object>[
              <String, Object?>{
                'records': <Object>[
                  <String, Object?>{
                    'section_id': 'cropsown_planning_details_section_01',
                    'records': <Object>[
                      for (final String crop in <String>['Cowpea', 'Maize'])
                        <String, Object?>{
                          'land_id': null,
                          'commodity': crop,
                          'created_at': '2026-12-01T10:30:00',
                          'variety': 'Local $crop',
                        },
                    ],
                  },
                ],
              },
            ],
          }),
        );
      }
      return (200, _body(<String, Object?>{'crops': <Object>[]}));
    });
    await _open(tester, script, FarmerProfileSection.crops);
    await _tab(tester, 'Planning');
    expect(
      find.text('Record 1 · Crop Cowpea · Created at 01 Dec 2026, 10:30'),
      findsOneWidget,
    );
    final Finder second = find.text(
      'Record 2 · Crop Maize · Created at 01 Dec 2026, 10:30',
    );
    expect(find.text('Local Cowpea'), findsOneWidget);
    Color? titleColor(Finder title) => tester.widget<Text>(title).style?.color;
    expect(
      titleColor(find.textContaining('Record 1')),
      titleColor(find.textContaining('Record 2')),
    );
    final Finder chevron = find.descendant(
      of: find.byType(FarmerDetailRecords),
      matching: find.byIcon(Icons.expand_more),
    );
    expect(
      tester.widget<Icon>(chevron).color,
      tester.widget<Icon>(find.byIcon(Icons.chevron_right)).color,
    );
    expect(find.text('Local Maize'), findsNothing);
    await tester.tap(second);
    await tester.pumpAndSettle();
    expect(find.text('Local Maize'), findsOneWidget);
    await tester.tap(second);
    await tester.pumpAndSettle();
    expect(find.text('Local Maize'), findsNothing);
    await tester.tap(find.text('Crop Planning Details'));
    await tester.pumpAndSettle();
    expect(second, findsNothing);
  });

  testWidgets('planning cluster records also expand and collapse', (
    WidgetTester tester,
  ) async {
    const String cluster = 'cropsown_cluster_details_section_01';
    final _Script script = _Script((Uri uri) {
      final Map<String, String> query = uri.queryParameters;
      if (uri.path.endsWith('/intake-form')) {
        return (
          200,
          _body(<String, Object?>{
            'form_id': 'form-1',
            'sections': <Object>[
              <String, Object?>{
                'section_id': cluster,
                'fields': <Object>[
                  <String, Object?>{'field_name': 'cluster', 'label': 'Name'},
                ],
              },
            ],
          }),
        );
      }
      if (query['source'] == 'register') {
        return (200, _register);
      }
      if (query['tab_id'] == 'cropsown_planning_tab') {
        return (
          200,
          _body(<String, Object?>{
            'tabs': <Object>[
              <String, Object?>{
                'records': <Object>[
                  <String, Object?>{
                    'section_id': cluster,
                    'records': <Object>[
                      <String, Object?>{'cluster': 'North'},
                      <String, Object?>{'cluster': 'South'},
                    ],
                  },
                ],
              },
            ],
          }),
        );
      }
      return (200, _body(<String, Object?>{'crops': <Object>[]}));
    });
    await _open(tester, script, FarmerProfileSection.crops);
    await _tab(tester, 'Planning');
    expect(find.text('Cluster Information Details'), findsOneWidget);
    expect(find.text('Record 1 · Name North'), findsOneWidget);
    expect(find.text('North'), findsOneWidget);
    expect(find.text('South'), findsNothing);
    await tester.tap(find.text('Record 2 · Name South'));
    await tester.pumpAndSettle();
    expect(find.text('South'), findsOneWidget);
  });

  testWidgets('documents are grouped by the endpoint they came from', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(
      (Uri uri) => uri.path.endsWith('/documents')
          ? (
              200,
              _body(<String, Object?>{
                'items': <Object>[
                  <String, Object?>{
                    'file_name': 'letter.pdf',
                    'document_type': 'Evidence',
                    'ticket_number': 'GR-7',
                    'uploaded_on': '2026-12-01',
                  },
                ],
              }),
            )
          : (
              200,
              _body(<Object>[
                <String, Object?>{
                  'name': 'field.jpg',
                  'kind': 'photo',
                  'visit_id': 'VIS-3',
                  'captured_at': '2026-12-02 10:00:00',
                },
              ]),
            ),
    );
    await _open(tester, script, FarmerProfileSection.documents);
    expect(find.text('GR-7'), findsOneWidget);
    expect(find.text('VIS-3'), findsOneWidget);
    expect(find.text('02 Dec 2026, 10:00'), findsOneWidget);
    await _tab(tester, 'Grievance documents 1');
    expect(find.text('letter.pdf'), findsOneWidget);
    expect(find.text('field.jpg'), findsNothing);
  });

  testWidgets('advisory questions filter by answer', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script(
      (Uri uri) => (
        200,
        _body(<Object>[
          <String, Object?>{'question': 'When to sow?', 'answer': 'In June'},
          <String, Object?>{'question': 'Which seed?', 'answer': null},
        ]),
      ),
    );
    await _open(tester, script, FarmerProfileSection.advisory);
    expect(find.text('In June'), findsOneWidget);
    await _tab(tester, 'Awaiting answer');
    expect(find.text('Which seed?'), findsOneWidget);
    expect(find.text('When to sow?'), findsNothing);
    expect(find.text('Answer to be added during the visit'), findsOneWidget);
  });
}

Map<String, Object?> _body(Object data) => <String, Object?>{
  'status': 'success',
  'data': data,
};

final Map<String, Object?> _land = _body(<Object>[
  <String, Object?>{
    'is_list': false,
    'records': <Object>[
      <String, Object?>{
        'farming_type': 'crop_farming',
        'land_ownership': 'owner',
        'total_land_area': 20.0,
        'total_land_owned_area': 20.0,
        'total_land_rent_area': 0.0,
        'total_plots': 1,
      },
    ],
  },
  <String, Object?>{
    'is_list': true,
    'records': <Object>[
      <String, Object?>{
        'area_in_hectare': 20.0,
        'certificate_provided': true,
        'current_land_use': 'Test',
        'land_id': 'Test/45621/4562',
        'land_kebele': 'Ademeti',
        'land_ownership_type': 'owner',
        'latitude': null,
        'longitude': null,
        'record_name': '20 Hectare, Test',
        'year_of_acquisition': '2026-12-01',
      },
    ],
  },
]);

final Map<String, Object?> _register = _body(<String, Object?>{
  'crops': <Object>[
    <String, Object?>{
      'internal_record_id': 'rec-1',
      'functional_record_id': 'CS-1',
      'record_name': 'Crop 2026',
      'approval_status': 'APPROVED',
    },
  ],
});

final Map<String, Object?> _schema = _body(<String, Object?>{
  'form_id': 'form-1',
  'sections': <Object>[
    <String, Object?>{
      'section_id': 'cropsown_planning_details_section_01',
      'section_mnemonic': 'cs_planning_details',
      'is_list': true,
      'fields': <Object>[
        <String, Object?>{
          'field_name': 'commodity',
          'label': 'Crop',
          'data_type': 'string',
          'choices': <Object>[
            <String, Object?>{'value_id': 'CROP_TEFF', 'value_display': 'Teff'},
          ],
        },
      ],
    },
  ],
});

final Map<String, Object?> _planning = _body(<String, Object?>{
  'tabs': <Object>[
    <String, Object?>{
      'records': <Object>[
        <String, Object?>{
          'section_id': 'cropsown_intake_season_section_01',
          'records': <Object>[
            <String, Object?>{'production_season': 'SEASON_BELG'},
          ],
        },
        <String, Object?>{
          'section_id': 'cropsown_planning_details_section_01',
          'records': <Object>[
            <String, Object?>{'commodity': 'CROP_TEFF'},
          ],
        },
      ],
    },
  ],
});

Future<void> _tab(WidgetTester tester, String label) async {
  final Finder chip = find.descendant(
    of: find.byType(FarmerDetailTabs),
    matching: find.text(label),
  );
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  _Script script,
  FarmerProfileSection section, {
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(400, 2400);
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
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FarmerProfileSectionPage(
          section: section,
          farmer: const RegistryFarmer(
            farmerId: 'FR-1',
            name: 'Genet Bekele',
            regId: 'FR-1',
            kebele: 'Lekatit',
            woreda: 'Shire',
            region: 'Tigray',
            phone: '',
          ),
          name: 'Genet Bekele',
          regId: 'FR-1',
          region: 'Tigray',
          woreda: 'Shire',
          kebele: 'Lekatit',
          internalId: 'internal-1',
          registryStatus: 'ACTIVE',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Script extends http.BaseClient {
  _Script(this.reply);

  final (int, Map<String, Object?>) Function(Uri uri) reply;
  final List<Uri> uris = <Uri>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    uris.add(request.url);
    final (int status, Map<String, Object?> body) = reply(request.url);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
