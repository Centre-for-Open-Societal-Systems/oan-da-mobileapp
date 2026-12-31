import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
import 'package:open_agri_net/core/widgets/app_select_menu.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/reports/data/device_location.dart';
import 'package:open_agri_net/features/reports/domain/crop_intake.dart';
import 'package:open_agri_net/features/reports/presentation/crop_registry_intake_page.dart';
import 'package:open_agri_net/features/reports/presentation/report_fields.dart';

import 'crop_intake_helpers.dart';

const String _planning = 'cropsown_planning_details_section_01';
const String _cultivation = 'cropsown_cultivation_details_section_01';
const String _infestation = 'cropsown_infestation_details_section_01';

const String _plot1 = 'Land ID PLOT-1 · Owner · Adi Hageray';
const String _plot2 = 'Land ID PLOT-2 · Tenant';

const List<String> _landLabels = <String>[
  'Is plot registered?',
  'Total land area (hectares)',
  'Ownership Type',
  'Soil Fertility',
];

void main() {
  late _Script script;
  late AppDatabase database;

  setUp(() {
    script = _Script();
    database = AppDatabase.memory();
  });
  tearDown(() => database.close());

  Future<void> open(WidgetTester tester, String stage) async {
    tester.view.physicalSize = const Size(700, 5200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    script.stage = stage;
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
        key: UniqueKey(),
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          deviceLocationProvider.overrideWithValue(() => script.locate()),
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
              registerId: '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
              registerMnemonic: 'CropSown',
            ),
            farmer: const RegistryFarmer(
              farmerId: 'farmer-1',
              name: 'First Farmer',
              regId: 'FR-1000000001',
              kebele: '',
              woreda: '',
              region: '',
              phone: '',
              foundationalId: '1234567890123456',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String label, String option) async {
    await tap(
      tester,
      find
          .descendant(of: _field(label), matching: find.byType(GestureDetector))
          .first,
    );
    await tap(
      tester,
      find.descendant(of: _field(label), matching: find.text(option)).last,
    );
  }

  Future<void> next(WidgetTester tester) =>
      tap(tester, find.textContaining('Next Step'));

  Future<void> openDetails(WidgetTester tester, String stage) async {
    await open(tester, stage);
    await next(tester);
    await choose(tester, 'Crop year', '${DateTime.now().year} EC');
    await choose(tester, 'Production season', 'Meher');
    await next(tester);
  }

  Future<void> openRow(WidgetTester tester, String stage) async {
    await openDetails(tester, stage);
    await addRow(tester);
  }

  Future<void> previous(WidgetTester tester) =>
      tap(tester, find.text('Previous Step'));

  /// Goes back to the season step, chooses there and returns to the list.
  Future<void> changeSeason(
    WidgetTester tester,
    String season, {
    String year = '',
  }) async {
    await previous(tester);
    await choose(tester, 'Production season', season);
    if (year.isNotEmpty) {
      await choose(tester, 'Crop year', '$year EC');
    }
    await next(tester);
  }

  Future<void> enterActuals(WidgetTester tester) async {
    await tap(tester, find.text('Select actual cultivation date'));
    await tap(tester, find.text('OK'));
    await tester.enterText(_input('Actual crop area (hectares)'), '6');
  }

  group('planning', () {
    testWidgets('shows the web fields and hides its helper columns', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      expect(_labels(tester), <String>[
        'Land ID',
        ..._landLabels,
        'Season',
        'Start date',
        'End date',
        'Crop Category',
        'Crop life cycle',
        'Crop',
        'Variety',
        'Local Name',
        'Scientific Name',
        'Cropping System',
        'Planned date',
        'Average growth duration (days)',
        'Planned crop area (hectares)',
        'Expected yield (quintals)',
        'Crop location',
        'Crop latitude',
        'Crop longitude',
        'Planned Labour',
        'Seed Type',
        'Seed Source',
        'Planned Seed Quantity (kg)',
        'Planned Fertilizer Type',
        'Planned Fertilizer Quantity (kg)',
        'Water Source',
        'Water application method',
        'Watering frequency',
      ]);
      expect(find.text('Choose a land'), findsOneWidget);
      expect(find.text('Select crop category'), findsOneWidget);
      expect(find.text('Enter local name'), findsOneWidget);
      expect(find.text('Select planned date'), findsOneWidget);
      expect(
        find.descendant(
          of: _field('Expected yield (quintals)'),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(_isRequired(tester, 'Land ID'), isTrue);
      expect(_isRequired(tester, 'Season'), isTrue);
      expect(_isRequired(tester, 'Crop Category'), isTrue);
      expect(_isRequired(tester, 'Crop'), isTrue);
      expect(_isRequired(tester, 'Variety'), isFalse);
    });

    testWidgets('land values are display only and dates stay editable', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      for (final String label in <String>[
        ..._landLabels,
        'Crop latitude',
        'Crop longitude',
      ]) {
        expect(_value(tester, label), '', reason: label);
        expect(_isLocked(tester, label), isTrue, reason: label);
      }
      await choose(tester, 'Land ID', _plot1);
      expect(_value(tester, 'Is plot registered?'), 'Yes');
      expect(_value(tester, 'Total land area (hectares)'), '20');
      expect(_value(tester, 'Ownership Type'), 'Owner');
      expect(_value(tester, 'Region'), 'Tigray');
      expect(_value(tester, 'Kebele'), 'Adi Hageray');
      expect(_value(tester, 'Latitude'), '14.5');
      expect(find.text('Kebele (other)'), findsNothing);
      for (final String label in <String>[
        ..._landLabels,
        'Region',
        'Zone',
        'Woreda',
        'Kebele',
        'Latitude',
        'Longitude',
      ]) {
        expect(_isLocked(tester, label), isTrue, reason: label);
      }

      expect(_value(tester, 'Season'), 'Meher');
      final int year = DateTime.now().year;
      expect(_value(tester, 'Start date'), '15/03/$year');
      expect(_value(tester, 'End date'), '30/12/$year');
      expect(_isLocked(tester, 'Season'), isTrue);
      for (final String label in <String>['Start date', 'End date']) {
        expect(_isLocked(tester, label), isFalse, reason: label);
      }
      await tap(
        tester,
        find.descendant(
          of: _field('Start date'),
          matching: find.byIcon(Icons.close),
        ),
      );
      expect(_value(tester, 'Start date'), '');
      expect(find.text('Select start date'), findsOneWidget);

      await tap(tester, _field('Ownership Type'));
      expect(find.text('Tenant'), findsNothing);
      await choose(tester, 'Land ID', _plot2);
      expect(_value(tester, 'Ownership Type'), 'Tenant');
      expect(find.text('Region'), findsNothing);
      expect(find.text('Latitude'), findsNothing);
    });

    testWidgets('requires a crop category and limits the planned area', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await tester.enterText(_input('Planned crop area (hectares)'), '30');
      await next(tester);
      expect(find.text('Crop Category is required.'), findsOneWidget);
      expect(find.text('Crop is required.'), findsOneWidget);
      expect(
        find.text(
          'Planned crop area (30 hectares) cannot be greater than Total land '
          'area (20 hectares).',
        ),
        findsOneWidget,
      );
      expect(find.text('3 fields need attention'), findsOneWidget);
    });

    testWidgets('the location button fills the crop coordinates', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      expect(
        find.text("Stand at the crop and use the device's location."),
        findsOneWidget,
      );
      await tap(tester, find.text('Use my current location'));
      expect(_value(tester, 'Crop latitude'), '9.412346');
      expect(_value(tester, 'Crop longitude'), '42.100000');
      expect(find.text('9.412346, 42.100000'), findsOneWidget);
      expect(find.text('Update to my location'), findsOneWidget);
      await tap(tester, find.text('Clear'));
      expect(_value(tester, 'Crop latitude'), '');

      script.locationProblem = 'The location could not be read.';
      await tap(tester, find.text('Use my current location'));
      expect(find.text('The location could not be read.'), findsOneWidget);
      expect(_value(tester, 'Crop latitude'), '');
    });

    testWidgets('filters crops and varieties by their parent', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Crop Category', 'Pulses');
      await tap(tester, find.text('Select crop'));
      expect(find.text('Bean'), findsOneWidget);
      expect(find.text('Teff'), findsNothing);
      await tap(tester, find.text('Bean'));
      expect(_value(tester, 'Scientific Name'), 'Phaseolus vulgaris');
      await choose(tester, 'Crop Category', 'Cereals');
      expect(find.text('Select crop'), findsOneWidget);
    });

    testWidgets('sends what the web sends', (WidgetTester tester) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await tester.enterText(_input('Planned crop area (hectares)'), '12.5');
      await tap(tester, find.text('Use my current location'));
      expect(script.saved, isEmpty);
      await submitIntake(
        tester,
        onConfirm: () {
          expect(find.text('Teff'), findsOneWidget);
          expect(find.text('PLOT-1'), findsOneWidget);
        },
      );

      final Map<String, dynamic> row = sentRows(script.saved, _planning).single;
      final int year = DateTime.now().year;
      expect(row, <String, Object?>{
        'link_internal_record_id': 'record-1',
        'land_id': 'PLOT-1',
        'is_plot_not_registered': false,
        'land_area': 20,
        'ownership_type': 'OWNER',
        'soil_fertility_type': 'SF_HIGH',
        'region': 'ET01',
        'zone': 'ET0101',
        'woreda': 'ET010101',
        'kebele': 'ET01010101',
        'latitude': '14.5',
        'longitude': '38.25',
        'season': 'MEHER',
        'start_gc': '$year-03-15',
        'end_gc': '$year-12-30',
        'crop_category': 'CEREALS',
        'commodity': 'TEFF',
        'local_name': 'Xaafii',
        'scientific_name': 'Eragrostis tef',
        'growth_duration_days': 95,
        'planned_area': 12.5,
        'crop_latitude': '9.412346',
        'crop_longitude': '42.100000',
      });
      expect(find.text('Crop Sown Survey submitted'), findsOneWidget);
    });

    testWidgets('restores a draft that was left', (WidgetTester tester) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await tester.enterText(_input('Local Name'), 'My teff');
      await tap(tester, find.text('Save Draft'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      await open(tester, 'planning');
      expect(find.text('Draft restored'), findsOneWidget);
      expect(find.text(_plot1), findsOneWidget);
      expect(find.text('My teff'), findsOneWidget);
      expect(_value(tester, 'Ownership Type'), 'Owner');
      expect(_isLocked(tester, 'Ownership Type'), isTrue);
      expect(script.saved, isEmpty);
    });
  });

  testWidgets('cultivation takes an approved plan and locks its values', (
    WidgetTester tester,
  ) async {
    await openRow(tester, 'cultivation');
    await tap(
      tester,
      find
          .descendant(
            of: find.byWidgetPredicate(
              (Widget w) =>
                  w is ReportFieldLabel && w.label == script.questionLabel,
            ),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    await tap(tester, find.text('Yes').last);
    expect(find.text('Choose a plan (land, season and crop)'), findsOneWidget);
    await tap(tester, find.text('Choose a plan (land, season and crop)'));
    await tap(
      tester,
      find.text('Land ID internal-1 · Meher · Teff · 7 hectares'),
    );
    expect(
      tester
          .widgetList<AppSelectMenu>(find.byType(AppSelectMenu))
          .any((AppSelectMenu menu) => menu.open),
      isFalse,
    );
    expect(_value(tester, 'Ownership Type'), 'Owner');
    expect(_value(tester, 'Local Name'), 'Planned teff');
    expect(_isLocked(tester, 'Local Name'), isTrue);
    expect(_isLocked(tester, 'Season'), isTrue);
    expect(_isLocked(tester, 'Crop'), isFalse);

    await enterActuals(tester);
    await submitIntake(tester);
    final Map<String, dynamic> row = sentRows(
      script.saved,
      _cultivation,
    ).single;
    expect(row['is_planning_record_created'], true);
    expect(row['land_id'], 'internal-1');
    expect(row['commodity'], 'TEFF');
    expect(row['local_name'], 'Planned teff');
  });

  testWidgets('infestation chooses its land from the sowing rows', (
    WidgetTester tester,
  ) async {
    await openRow(tester, 'sowing');
    await choose(tester, 'Cluster / non cluster status', 'Independent');
    expect(find.text('Land ID'), findsOneWidget);
    await choose(tester, 'Land ID', _plot1);
    await choose(tester, 'Actual crop name', 'Teff');
    await tap(tester, find.text('Select sowing date'));
    await tap(tester, find.text('OK'));
    await tester.enterText(_input('Area sown (hectares)'), '5');
    await next(tester);
    await tap(tester, find.text('Add Infestation Incident'));
    await choose(tester, 'Land ID', 'Land ID PLOT-1 · Teff · Independent');
    expect(_value(tester, 'Crop type affected'), 'Teff');
    await tap(tester, find.text('Submit Crop Sown Survey'));
    expect(intakeConfirmButton, findsNothing);
    expect(find.text('Type of infestation is required.'), findsOneWidget);
    await choose(tester, 'Type of infestation', 'Pest');
    await choose(tester, 'Severity Level', 'Low');
    await tap(tester, find.text('Select date of observation'));
    await tap(tester, find.text('OK'));
    await submitIntake(tester);
    final Map<String, dynamic> row = sentRows(
      script.saved,
      _infestation,
    ).single;
    expect(row['land_id'], 'PLOT-1');
    expect(row['commodity'], 'TEFF');
    expect(row['cluster_status'], 'INDEPENDENT');
    expect(row.containsKey('infestation_id'), isFalse);
  });

  group('dropdowns close after a choice', () {
    Finder menus() => find.byType(AppSelectMenu);

    bool anyOpen(WidgetTester tester) => tester
        .widgetList<AppSelectMenu>(menus())
        .any((AppSelectMenu menu) => menu.open);

    Future<void> openMenu(WidgetTester tester, Finder menu) async {
      await tap(
        tester,
        find.descendant(of: menu, matching: find.byType(GestureDetector)).first,
      );
      expect(tester.widget<AppSelectMenu>(menu).open, isTrue);
    }

    Future<void> pick(WidgetTester tester, Finder menu, String label) =>
        tap(tester, find.descendant(of: menu, matching: find.text(label)).last);

    /// Chooses in every dropdown shown, also ones a choice brings up, then
    /// sets it back to blank and chooses again. Returns how many there were.
    Future<int> chooseInAll(WidgetTester tester) async {
      int index = 0;
      for (; index < menus().evaluate().length; index++) {
        final Finder menu = menus().at(index);
        final AppSelectMenu before = tester.widget<AppSelectMenu>(menu);
        final String name = '$index ${before.hint}';
        final List<AppSelectOption> choices = before.options
            .where((AppSelectOption option) => option.id.isNotEmpty)
            .toList();
        if (choices.isEmpty) {
          continue;
        }
        // "Yes" would lock the fields of the plan; "No" leaves them open.
        final String label = choices.last.label == 'No'
            ? 'No'
            : choices.first.label;
        final bool chosen = before.value.contains(label);
        if (!chosen || before.checkedIds == null) {
          await openMenu(tester, menu);
          await pick(tester, menu, label);
          expect(anyOpen(tester), isFalse, reason: name);
          expect(
            tester.widget<AppSelectMenu>(menu).value,
            contains(label),
            reason: name,
          );
        }
        if (before.options.first.id.isEmpty) {
          await openMenu(tester, menu);
          await pick(tester, menu, before.options.first.label);
          expect(anyOpen(tester), isFalse, reason: 'blank $name');
          expect(tester.widget<AppSelectMenu>(menu).value, isEmpty);
          await openMenu(tester, menu);
          await pick(tester, menu, label);
          expect(anyOpen(tester), isFalse, reason: 'again $name');
        }
      }
      return index;
    }

    for (final String stage in <String>[
      'planning',
      'cultivation',
      'sowing',
      'harvesting',
    ]) {
      testWidgets('in every $stage field, also in a row added later', (
        WidgetTester tester,
      ) async {
        script.fillsLists = true;
        await open(tester, stage);
        await next(tester);
        expect(await chooseInAll(tester), greaterThanOrEqualTo(2));
        await next(tester);
        await addRow(tester);
        final int first = await chooseInAll(tester);
        expect(first, greaterThan(3));
        await addRow(tester);
        expect(await chooseInAll(tester), greaterThan(3));
      });
    }

    testWidgets('also where several can be chosen, which stay ticked', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'cultivation');
      const String label = 'Land Preparation Method';
      final Finder menu = find.descendant(of: _field(label), matching: menus());
      AppSelectMenu shown() => tester.widget<AppSelectMenu>(menu);

      await openMenu(tester, menu);
      await pick(tester, menu, 'Ploughing');
      expect(anyOpen(tester), isFalse);
      expect(shown().value, 'Ploughing');

      await openMenu(tester, menu);
      expect(shown().checkedIds, <String>{'PLOUGH'});
      expect(
        find.descendant(of: menu, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      await pick(tester, menu, 'Harrowing');
      expect(anyOpen(tester), isFalse);
      await openMenu(tester, menu);
      await pick(tester, menu, 'Ridging');
      expect(find.text('Ploughing, Harrowing, Ridging'), findsOneWidget);

      await openMenu(tester, menu);
      await pick(tester, menu, 'Ploughing');
      expect(anyOpen(tester), isFalse);
      expect(shown().value, 'Harrowing, Ridging');

      await openMenu(tester, menu);
      await tap(tester, find.text('First Farmer').first);
      expect(anyOpen(tester), isFalse);
      expect(shown().value, 'Harrowing, Ridging');
    });

    testWidgets('a disease type closes and keeps every choice', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'sowing');
      await choose(tester, 'Cluster / non cluster status', 'Independent');
      await choose(tester, 'Land ID', _plot1);
      await choose(tester, 'Actual crop name', 'Teff');
      await tap(tester, find.text('Select sowing date'));
      await tap(tester, find.text('OK'));
      await tester.enterText(_input('Area sown (hectares)'), '5');
      await next(tester);
      await tap(tester, find.text('Add Infestation Incident'));
      await choose(tester, 'Type of infestation', 'Disease');
      await choose(tester, 'Disease type', 'Rust');
      expect(anyOpen(tester), isFalse);
      await choose(tester, 'Disease type', 'Smut');
      expect(anyOpen(tester), isFalse);
      expect(_value(tester, 'Disease type'), 'Rust, Smut');
    });

    testWidgets('and a slow list does not open again afterwards', (
      WidgetTester tester,
    ) async {
      script.landsFail = true;
      await openRow(tester, 'planning');
      final Finder land = find.descendant(
        of: _field('Land ID'),
        matching: menus(),
      );
      final Finder field = find
          .descendant(of: land, matching: find.byType(GestureDetector))
          .first;

      script.landsFail = false;
      script.landGate = Completer<void>();
      await tap(tester, field);
      await tap(tester, field);
      expect(anyOpen(tester), isFalse);
      await choose(tester, 'Crop Category', 'Cereals');
      script.landGate!.complete();
      await tester.pumpAndSettle();
      expect(anyOpen(tester), isFalse);

      await openMenu(tester, land);
      await pick(tester, land, _plot1);
      expect(anyOpen(tester), isFalse);
      expect(tester.widget<AppSelectMenu>(land).value, _plot1);
    });
  });

  group('same as web', () {
    testWidgets('lists start empty and a required one asks for an entry', (
      WidgetTester tester,
    ) async {
      await openDetails(tester, 'planning');
      expect(find.text('Nothing added yet'), findsOneWidget);
      expect(_labels(tester), isEmpty);
      await next(tester);
      expect(find.textContaining(': at least one is needed.'), findsOneWidget);

      await addRow(tester);
      expect(find.text('Nothing added yet'), findsNothing);
      await tap(tester, find.text('Remove'));
      expect(find.text('Nothing added yet'), findsOneWidget);
    });

    for (final String stage in <String>[
      'planning',
      'cultivation',
      'sowing',
      'harvesting',
    ]) {
      testWidgets('$stage fills only what web fills', (
        WidgetTester tester,
      ) async {
        script.offersMore = true;
        await openRow(tester, stage);
        final bool dated = stage == 'planning' || stage == 'cultivation';
        if (!dated) {
          expect(_labels(tester), <String>['Cluster / non cluster status']);
          await choose(tester, 'Cluster / non cluster status', 'Independent');
        }
        final Set<String> season = <String>{
          'Season',
          if (dated) ...<String>['Start date', 'End date'],
        };
        final Set<String> status = <String>{
          if (!dated) 'Cluster / non cluster status',
        };
        if (stage == 'planning') {
          expect(_filled(tester), <String>{...status, ...season});
        } else {
          expect(
            _filled(tester),
            containsAll(<String>{
              ...status,
              ...season,
              'Land ID',
              ..._landLabels,
              if (stage == 'cultivation') ...<String>[
                'Crop Category',
                'Crop',
                'Local Name',
              ],
              if (stage != 'cultivation') 'Actual crop name',
            }),
          );
          if (stage == 'cultivation') {
            expect(_value(tester, 'Local Name'), 'Planned teff');
          } else {
            expect(_value(tester, 'Actual crop name'), 'Teff');
          }
        }

        await choose(tester, 'Land ID', _plot1);
        expect(
          _filled(tester),
          containsAll(<String>{
            ...status,
            ...season,
            'Land ID',
            ..._landLabels,
            'Region',
            'Zone',
            'Woreda',
            'Kebele',
            'Latitude',
            'Longitude',
          }),
        );
        expect(
          script.paths.any((String path) => path.endsWith('/crops')),
          isFalse,
        );
      });
    }

    testWidgets('a crop fills only its names and growth duration', (
      WidgetTester tester,
    ) async {
      script.offersMore = true;
      await openRow(tester, 'planning');
      await choose(tester, 'Crop Category', 'Cereals');
      final Set<String> before = _filled(tester);
      await choose(tester, 'Crop', 'Teff');
      expect(_filled(tester).difference(before), <String>{
        'Crop',
        'Local Name',
        'Scientific Name',
        'Average growth duration (days)',
      });
    });

    testWidgets('a draft keeps typed, chosen and cleared values', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await tester.enterText(_input('Scientific Name'), 'Typed name');
      await tester.enterText(_input('Local Name'), '');
      await tester.enterText(_input('Planned crop area (hectares)'), '4');
      await tap(
        tester,
        find.descendant(
          of: _field('Start date'),
          matching: find.byIcon(Icons.close),
        ),
      );
      final Set<String> before = _filled(tester);
      await tap(tester, find.text('Save Draft'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      script.offersMore = true;
      await open(tester, 'planning');
      expect(find.text('Draft restored'), findsOneWidget);
      expect(_filled(tester), before);
      expect(before, isNot(contains('Start date')));
      expect(before, isNot(contains('Local Name')));
      expect(_value(tester, 'Scientific Name'), 'Typed name');
      expect(_value(tester, 'Planned crop area (hectares)'), '4');
      expect(_value(tester, 'Crop'), 'Teff');
    });

    testWidgets('a later form restores its draft with the chosen plan', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'cultivation');
      await choose(tester, script.questionLabel, 'Yes');
      await tap(tester, find.text('Choose a plan (land, season and crop)'));
      await tap(
        tester,
        find.text('Land ID internal-1 · Meher · Teff · 7 hectares'),
      );
      await tester.enterText(_input('Actual Yield (quintal)'), '9');
      final Set<String> before = _filled(tester);
      await tap(tester, find.text('Save Draft'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      await open(tester, 'cultivation');
      expect(_filled(tester), before);
      expect(_value(tester, 'Actual Yield (quintal)'), '9');
      expect(_value(tester, 'Local Name'), 'Planned teff');
    });

    testWidgets('dropdowns can be set back to blank', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      expect(_value(tester, 'Scientific Name'), 'Eragrostis tef');

      await choose(tester, 'Crop', 'Select crop');
      expect(_value(tester, 'Scientific Name'), '');
      expect(_value(tester, 'Average growth duration (days)'), '');
      expect(_filled(tester), contains('Crop Category'));

      await choose(tester, 'Land ID', 'Choose a land');
      expect(_filled(tester), <String>{
        'Season',
        'Start date',
        'End date',
        'Crop Category',
      });
      expect(find.text('Region'), findsNothing);
    });

    testWidgets('the planning cluster reuses the planning land and crop', (
      WidgetTester tester,
    ) async {
      script.offersMore = true;
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await next(tester);
      expect(find.text('Nothing added yet'), findsOneWidget);
      await addRow(tester);
      expect(_filled(tester), <String>{
        'Land ID',
        'Region',
        'Zone',
        'Woreda',
        'Kebele',
        'Plot latitude',
        'Plot longitude',
        'Season',
        'Start date',
        'End date',
        'Primary commodity',
      });
      expect(find.text(_plot1), findsOneWidget);
      expect(_value(tester, 'Primary commodity'), 'Teff');
      expect(_isLocked(tester, 'Season'), isTrue);

      const String timad =
          'Total cultivated area (timad, a local unit of 0.25 hectares)';
      await tester.enterText(_input(timad), '8');
      await tester.pumpAndSettle();
      expect(_value(tester, 'Total cultivated area (hectares)'), '');
      expect(_isLocked(tester, 'Total cultivated area (hectares)'), isTrue);
    });

    testWidgets('a land is named and sent the way web does', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await tap(tester, find.text('Choose a land'));
      for (final String label in <String>[
        _plot1,
        _plot2,
        'Land ID internal-3 · owner',
        'Land ID LAND-4 · Crop Sharing',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tap(tester, find.text('Land ID internal-3 · owner'));
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await submitIntake(tester);
      expect(sentRows(script.saved, _planning).single['land_id'], 'internal-3');
    });

    testWidgets('a land that stores its kebele by name gets no parent areas', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', 'Land ID LAND-5 · owner · Adi Hageray');
      expect(_value(tester, 'Kebele'), 'Adi Hageray');
      expect(find.text('Region'), findsNothing);
      expect(find.text('Woreda'), findsNothing);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await submitIntake(tester);
      final Map<String, dynamic> row = sentRows(script.saved, _planning).single;
      expect(row['kebele'], 'Adi Hageray');
      expect(row.containsKey('region'), isFalse);
    });

    testWidgets('an earlier record found by an old record name still matches', (
      WidgetTester tester,
    ) async {
      script.planLand = 'Old plot name';
      await openRow(tester, 'cultivation');
      await choose(tester, script.questionLabel, 'No');
      await choose(tester, 'Land ID', _plot2);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      expect(
        find.textContaining('An approved record exists for this land'),
        findsOneWidget,
      );
    });

    testWidgets('a chosen plan can be set back to blank', (
      WidgetTester tester,
    ) async {
      const String hint = 'Choose a plan (land, season and crop)';
      await openRow(tester, 'cultivation');
      await choose(tester, script.questionLabel, 'Yes');
      await tap(tester, find.text(hint));
      await tap(
        tester,
        find.text('Land ID internal-1 · Meher · Teff · 7 hectares'),
      );
      expect(_value(tester, 'Local Name'), 'Planned teff');
      await choose(tester, 'Land ID', hint);
      expect(_filled(tester), isNot(contains('Local Name')));
      expect(_filled(tester), isNot(contains('Ownership Type')));
      expect(_value(tester, script.questionLabel), 'Yes');
    });

    testWidgets('harvesting shows the web fields in the web order', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'harvesting');
      await choose(tester, 'Cluster / non cluster status', 'Independent');
      expect(_labels(tester), <String>[
        'Cluster / non cluster status',
        'Is there an earlier record?',
        'Land ID',
        ..._landLabels,
        'Region',
        'Zone',
        'Woreda',
        'Kebele',
        'Latitude',
        'Longitude',
        'Season',
        'Crop life cycle',
        'Actual crop name',
        'Harvest Date',
        'Area harvested (hectares)',
        'Crop Maturity Status',
        'Quantity Harvested (quintal)',
        'Post-harvest Loss (%)',
        'Quantity Stored (quintal)',
        'Quantity Sold (quintal)',
      ]);
      expect(_isLocked(tester, 'Season'), isTrue);
      expect(_isRequired(tester, 'Quantity Harvested (quintal)'), isTrue);
    });

    testWidgets('sowing shows the web fields in the web order', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'sowing');
      await choose(tester, 'Cluster / non cluster status', 'Independent');
      expect(_labels(tester), <String>[
        'Cluster / non cluster status',
        'Is there an earlier record?',
        'Land ID',
        ..._landLabels,
        'Region',
        'Zone',
        'Woreda',
        'Kebele',
        'Latitude',
        'Longitude',
        'Season',
        'Crop life cycle',
        'Actual crop name',
        'Sowing date',
        'Area sown (hectares)',
        'Actual Fertilizer Type',
        'Actual Fertilizer Quantity (kg)',
        'Pest / Disease Occurrence',
      ]);
      expect(_isLocked(tester, 'Season'), isFalse);
    });

    testWidgets('the last step keeps submit beside previous', (
      WidgetTester tester,
    ) async {
      await openDetails(tester, 'harvesting');
      expect(
        tester.getTopLeft(find.text('Previous Step')).dx,
        lessThan(tester.getTopLeft(find.text('Submit Crop Sown Survey')).dx),
      );
      expect(
        tester.getTopLeft(find.text('Previous Step')).dy,
        closeTo(tester.getTopLeft(find.text('Submit Crop Sown Survey')).dy, 8),
      );
      expect(
        tester.getBottomLeft(find.text('Submit Crop Sown Survey')).dy,
        lessThan(tester.getTopLeft(find.text('Save Draft')).dy),
      );
      expect(
        tester.getBottomLeft(find.text('Save Draft')).dy,
        lessThan(tester.getTopLeft(find.text('Auto-saved')).dy),
      );
    });
  });

  group('the season in planning', () {
    final int year = DateTime.now().year;

    testWidgets('is locked in every row, also one added later', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await tap(tester, find.byIcon(Icons.keyboard_arrow_up));
      await addRow(tester);
      expect(_value(tester, 'Season'), 'Meher');
      expect(_isLocked(tester, 'Season'), isTrue);
      expect(_isRequired(tester, 'Season'), isTrue);
      expect(_isLocked(tester, 'Start date'), isFalse);
    });

    testWidgets('follows the season step with its dates', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await addRow(tester);
      await tap(
        tester,
        find.descendant(
          of: _field('Start date'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await changeSeason(tester, 'Belg');
      expect(_value(tester, 'Season'), 'Belg');
      expect(_isLocked(tester, 'Season'), isTrue);
      expect(_value(tester, 'Start date'), '01/02/$year');
      expect(_value(tester, 'End date'), '30/06/$year');

      await changeSeason(tester, 'Belg', year: '${year + 1}');
      expect(_value(tester, 'Start date'), '01/02/${year + 1}');
      expect(_value(tester, 'End date'), '30/06/${year + 1}');

      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await choose(tester, 'Land ID', _plot2);
      await tap(tester, find.text('Remove').first);
      await submitIntake(tester);
      final Map<String, dynamic> row = sentRows(script.saved, _planning).single;
      expect(row['season'], 'BELG');
      expect(row['start_gc'], '${year + 1}-02-01');
    });

    testWidgets('replaces another season kept in an older draft', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'planning');
      await choose(tester, 'Land ID', _plot1);
      await tap(tester, find.text('Save Draft'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final String key = _draftKey('FR-1000000001');
      final Map<String, dynamic> draft = jsonDecode(
        (await database.readSetting(key))!,
      ) as Map<String, dynamic>;
      final Map<String, dynamic> row =
          ((draft['records'] as Map<String, dynamic>)[_planning]
                      as List<dynamic>)
                  .single
              as Map<String, dynamic>;
      row['season'] = 'BELG';
      row['start_gc'] = '$year-02-01';
      row['end_gc'] = '$year-06-30';
      (draft['edited'] as Map<String, dynamic>)['$_planning:0'] = <String>[
        'season',
        'land_id',
      ];
      await database.writeSetting(key, jsonEncode(draft));

      await open(tester, 'planning');
      expect(find.text('Draft restored'), findsOneWidget);
      expect(_value(tester, 'Season'), 'Meher');
      expect(_isLocked(tester, 'Season'), isTrue);
      expect(_value(tester, 'Start date'), '15/03/$year');
      expect(find.text(_plot1), findsOneWidget);
    });

    testWidgets('stays open when it is missing', (WidgetTester tester) async {
      await open(tester, 'planning');
      await next(tester);
      await choose(tester, 'Crop year', '$year EC');
      await next(tester);
      expect(find.text('Production season is required.'), findsOneWidget);

      await choose(tester, 'Production season', 'Meher');
      await next(tester);
      await addRow(tester);
      await tap(tester, find.text('Save Draft'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final String key = _draftKey('FR-1000000001');
      await database.writeSetting(
        key,
        (await database.readSetting(key))!
            .replaceAll('"production_season":"MEHER"', '"production_season":""')
            .replaceAll('"season":"MEHER"', '"season":""'),
      );
      await open(tester, 'planning');
      expect(_value(tester, 'Season'), isNot('Meher'));
      expect(_isLocked(tester, 'Season'), isFalse);
      await choose(tester, 'Season', 'Meher');
      expect(_value(tester, 'Season'), 'Meher');
    });
  });

  group('the earlier-record question', () {
    const Set<String> season = <String>{'Season', 'Start date', 'End date'};
    const String area = 'Actual crop area (hectares)';

    Future<void> pickPlan(WidgetTester tester, String hint) async {
      await tap(tester, find.text(hint));
      await tap(tester, find.textContaining('Land ID internal-1 · Meher').last);
    }

    testWidgets('fills on Yes and empties the shared fields on No', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'cultivation');
      expect(_filled(tester), containsAll(season));
      expect(_value(tester, 'Local Name'), 'Planned teff');
      expect(_isLocked(tester, 'Local Name'), isFalse);
      await enterActuals(tester);

      await choose(tester, script.questionLabel, 'Yes');
      expect(_isRequired(tester, area), isTrue);
      await pickPlan(tester, 'Choose a plan (land, season and crop)');
      expect(_value(tester, 'Local Name'), 'Planned teff');
      expect(_value(tester, 'Crop Category'), 'Cereals');
      expect(_isLocked(tester, 'Local Name'), isTrue);
      expect(_isLocked(tester, area), isFalse);
      expect(_value(tester, area), '6');

      await choose(tester, script.questionLabel, 'No');
      expect(
        _filled(tester),
        containsAll(<String>{
          script.questionLabel,
          ...season,
          area,
          'Actual cultivation date',
          'Land ID',
          'Local Name',
        }),
      );
      for (final String label in <String>[
        'Land ID',
        'Crop Category',
        'Crop',
        'Local Name',
        'Season',
      ]) {
        expect(_isLocked(tester, label), isFalse, reason: label);
      }

      await choose(tester, 'Land ID', _plot2);
      await choose(tester, 'Crop Category', 'Cereals');
      await choose(tester, 'Crop', 'Teff');
      await tester.enterText(_input('Local Name'), 'Mine');
      await tester.enterText(_input(area), '');
      await next(tester);
      expect(find.text('$area is required.'), findsOneWidget);
      await tester.enterText(_input(area), '2');
      await submitIntake(tester);
      final Map<String, dynamic> row = sentRows(
        script.saved,
        _cultivation,
      ).single;
      expect(row['is_planning_record_created'], false);
      expect(row['local_name'], 'Mine');
      expect(row['actual_crop_area'], 2);
    });

    testWidgets('says so when there is no approved record', (
      WidgetTester tester,
    ) async {
      script.approved = false;
      await openRow(tester, 'cultivation');
      await choose(tester, script.questionLabel, 'Yes');
      expect(
        find.textContaining('There is no approved record for this crop year'),
        findsOneWidget,
      );
      expect(_filled(tester), <String>{script.questionLabel, ...season});
    });

    for (final String stage in <String>['sowing', 'harvesting']) {
      testWidgets('works the same in $stage', (WidgetTester tester) async {
        const String question = 'Is there an earlier record?';
        await openRow(tester, stage);
        await choose(tester, 'Cluster / non cluster status', 'Independent');
        final Set<String> before = _filled(tester);
        expect(_value(tester, 'Actual crop name'), 'Teff');
        expect(_isLocked(tester, 'Actual crop name'), isFalse);

        await choose(tester, question, 'Yes');
        await pickPlan(
          tester,
          'Choose an earlier record (land, season and crop)',
        );
        expect(_value(tester, 'Actual crop name'), 'Teff');
        expect(_value(tester, 'Ownership Type'), 'Owner');
        expect(_isLocked(tester, 'Ownership Type'), isTrue);

        await choose(tester, question, 'No');
        expect(_filled(tester), containsAll(<String>{...before, question}));
        expect(_isLocked(tester, 'Ownership Type'), isFalse);
      });
    }

    testWidgets('a draft with values from pending planning keeps them', (
      WidgetTester tester,
    ) async {
      await openRow(tester, 'cultivation');
      await choose(tester, 'Land ID', _plot1);
      await tap(tester, find.text('Save Draft'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final String key = _draftKey('FR-1000000001', stage: 'cultivation');
      final Map<String, dynamic> draft = jsonDecode(
        (await database.readSetting(key))!,
      ) as Map<String, dynamic>;
      final Map<String, dynamic> row =
          ((draft['records'] as Map<String, dynamic>)[_cultivation]
                      as List<dynamic>)
                  .single
              as Map<String, dynamic>;
      row['local_name'] = 'Planned teff';
      row['actual_seed_class'] = 'IMPROVED';
      draft['planning'] = <String, Object?>{
        'done': <String, String>{_cultivation: '2026|MEHER'},
        'rows': <String, Object?>{
          '$_cultivation:0': <String, Object?>{
            'plan': 'sub-1',
            'reference': 'REF-1',
            'source': 'crop:0',
            'year': '2026',
            'season': 'MEHER',
            'values': <String, String>{'local_name': 'Planned teff'},
          },
        },
      };
      await database.writeSetting(key, jsonEncode(draft));

      await open(tester, 'cultivation');
      expect(find.text('Draft restored'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      expect(find.textContaining('Filled from planning'), findsNothing);
      expect(_value(tester, 'Local Name'), 'Planned teff');
      expect(_isLocked(tester, 'Local Name'), isFalse);
      expect(_value(tester, 'Seed Type'), 'IMPROVED');
      expect(find.text(_plot1), findsOneWidget);
    });

    testWidgets('cultivation prefills a saved planning draft', (
      WidgetTester tester,
    ) async {
      script.approved = false;
      final int year = DateTime.now().year;
      await database.writeSetting(
        'cropsown_planning_form:da@example.com:FR-1000000001',
        '5bf0068c-ce19-46f8-874c-7147997f793b',
      );
      await database.writeSetting(
        _draftKey('FR-1000000001'),
        jsonEncode(<String, Object?>{
          'version': 2,
          'records': <String, Object?>{
            'cropsown_intake_season_section_01': <Object?>[
              <String, Object?>{
                'crop_year': '$year',
                'production_season': 'MEHER',
              },
            ],
            'cropsown_planning_details_section_01': <Object?>[
              <String, Object?>{
                'land_id': 'PLOT-1',
                'commodity': 'TEFF',
                'crop_category': 'CEREALS',
                'local_name': 'Draft teff',
                'season': 'MEHER',
                'seed_class': 'IMPROVED',
                'planned_fertilizer_type': 'UREA',
              },
            ],
          },
        }),
      );

      await openRow(tester, 'cultivation');
      expect(_value(tester, 'Local Name'), 'Draft teff');
      expect(_value(tester, 'Crop'), 'Teff');
      expect(_value(tester, 'Seed Type'), 'IMPROVED');
      expect(_value(tester, 'Actual Fertilizer Type'), 'UREA');
      expect(_isLocked(tester, 'Local Name'), isFalse);
      expect(_value(tester, 'Actual crop area (hectares)'), '');
      expect(find.text(_plot1), findsOneWidget);
    });
  });

  testWidgets('actual area and date block the next step and the submit', (
    WidgetTester tester,
  ) async {
    const String area = 'Actual crop area (hectares)';
    const String date = 'Actual cultivation date';
    await openRow(tester, 'cultivation');
    expect(_isRequired(tester, area), isTrue);
    expect(_isRequired(tester, date), isTrue);
    expect(_isRequired(tester, 'Actual Yield (quintal)'), isFalse);
    await choose(tester, 'Land ID', _plot1);
    await choose(tester, 'Crop Category', 'Cereals');
    await choose(tester, 'Crop', 'Teff');
    await next(tester);
    expect(find.text('$area is required.'), findsOneWidget);
    expect(find.text('$date is required.'), findsOneWidget);
    expect(find.text('2 fields need attention'), findsOneWidget);

    await enterActuals(tester);
    await next(tester);
    expect(find.text('Submit Crop Sown Survey'), findsOneWidget);

    // A draft left on the last step is checked again on Submit.
    await previous(tester);
    await tester.enterText(_input(area), '');
    await tap(tester, find.text('Save Draft'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    final String key = _draftKey('FR-1000000001', stage: 'cultivation');
    final Map<String, dynamic> draft =
        jsonDecode((await database.readSetting(key))!) as Map<String, dynamic>;
    await database.writeSetting(
      key,
      jsonEncode(<String, dynamic>{...draft, 'step': 3}),
    );
    await open(tester, 'cultivation');
    await tap(tester, find.text('Submit Crop Sown Survey'));
    expect(intakeConfirmButton, findsNothing);
    expect(find.text('$area is required.'), findsOneWidget);
    expect(script.saved, isEmpty);
  });

  for (final String stage in <String>['cultivation', 'harvesting']) {
    testWidgets('$stage hides the web helper columns', (
      WidgetTester tester,
    ) async {
      await openRow(tester, stage);
      expect(
        _labels(tester).where((String label) => label.endsWith('_ec')),
        isEmpty,
      );
    });
  }
}

Finder _field(String label) => find.byWidgetPredicate(
  (Widget widget) => widget is ReportFieldLabel && widget.label == label,
);

Finder _input(String label) =>
    find.descendant(of: _field(label), matching: find.byType(TextField));

List<String> _labels(WidgetTester tester) => tester
    .widgetList<ReportFieldLabel>(find.byType(ReportFieldLabel))
    .map((ReportFieldLabel field) => field.label)
    .toList();

bool _isRequired(WidgetTester tester, String label) =>
    tester.widget<ReportFieldLabel>(_field(label)).required;

Finder _box(String label) =>
    find.descendant(of: _field(label), matching: find.byType(ReportFieldBox));

bool _isLocked(WidgetTester tester, String label) {
  final Finder box = _box(label);
  return box.evaluate().isNotEmpty &&
      tester.widget<ReportFieldBox>(box).disabled &&
      tester.widget<ReportFieldBox>(box).onTap == null &&
      find
          .descendant(of: box, matching: find.byType(TextField))
          .evaluate()
          .isEmpty;
}

String _value(WidgetTester tester, String label) =>
    _valueIn(tester, _field(label));

String _valueIn(WidgetTester tester, Finder label) {
  final Finder box = find.descendant(
    of: label,
    matching: find.byType(ReportFieldBox),
  );
  if (box.evaluate().isNotEmpty) {
    final ReportFieldBox field = tester.widget<ReportFieldBox>(box);
    return field.controller?.text ?? field.text;
  }
  return tester
          .widget<Text>(
            find.descendant(of: label, matching: find.byType(Text)).last,
          )
          .data ??
      '';
}

/// Labels of the shown fields that hold a value.
Set<String> _filled(WidgetTester tester) => <String>{
  for (final ReportFieldLabel field in tester.widgetList<ReportFieldLabel>(
    find.byType(ReportFieldLabel),
  ))
    if (!RegExp(r"^($|Select |Enter |Choose |Stand at the crop|0$)")
        .hasMatch(_valueIn(tester, find.byWidget(field))))
      field.label,
};

String _draftKey(String farmer, {String stage = 'planning'}) {
  final Map<String, dynamic> form = jsonDecode(
    File('test/fixtures/crop_intake/$stage.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return <String>[
    'cropsown_draft',
    ApiEndpoints.daRegistryBaseUrl,
    'da@example.com',
    '${(form['data'] as Map<String, dynamic>)['form_id']}',
    farmer,
  ].join(':');
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

/// Answers with the web's own form definitions from `fixtures/crop_intake`.
class _Script extends http.BaseClient {
  final List<Map<String, dynamic>> saved = <Map<String, dynamic>>[];
  final List<String> paths = <String>[];
  String stage = 'planning';
  String planLand = 'internal-1';

  /// Also offers values the web leaves alone: coordinates and crops of the
  /// farmer, and crop values of the land.
  bool offersMore = false;
  String locationProblem = '';

  /// Gives every list some choices, also those no other test looks at.
  bool fillsLists = false;
  bool landsFail = false;
  Completer<void>? landGate;
  String questionLabel = '';

  /// Whether the registry holds an approved earlier record.
  bool approved = true;

  Future<({double latitude, double longitude})> locate() async {
    if (locationProblem.isNotEmpty) {
      throw DeviceLocationException(locationProblem);
    }
    return (latitude: 9.4123456, longitude: 42.1);
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    final Map<String, String> query = request.url.queryParameters;
    paths.add(path);
    Object? data = <String, Object?>{};
    if (path.endsWith('/registry_intake_form') && request.method == 'POST') {
      final Map<String, dynamic> body = jsonDecode(
        await request.finalize().bytesToString(),
      ) as Map<String, dynamic>;
      saved.add(body);
      data = <String, Object?>{
        'submission_id': 'submission-1',
        'section_payloads': <Object?>[
          <String, Object?>{
            'section_register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
            'records': <Object?>[
              <String, Object?>{'internal_record_id': 'record-1'},
            ],
          },
        ],
      };
    } else if (path.endsWith('/registry_intake_form')) {
      final String text = File('test/fixtures/crop_intake/$stage.json')
          .readAsStringSync();
      questionLabel = _labelOf(jsonDecode(text), 'is_planning_record_created');
      data = (jsonDecode(text) as Map<String, dynamic>)['data'];
    } else if (path.endsWith('/registry_intake_form/search')) {
      data = <Object?>[
        if (approved)
          <String, Object?>{
            'internal_record_id': 'earlier-1',
            'farmer_id': 'FR-1000000001',
          },
      ];
    } else if (path.endsWith('/section_records')) {
      data = <Object?>[_earlierRow(query['section_register_id'] ?? '')];
    } else if (path.endsWith('/land_details')) {
      await landGate?.future;
      if (landsFail) {
        return http.StreamedResponse(const Stream<List<int>>.empty(), 500);
      }
      data = <Object?>[
        <String, Object?>{
          'is_list': true,
          'records': <Object?>[
            for (final Map<String, Object?> land in _lands)
              <String, Object?>{...land, if (offersMore) ..._extra},
          ],
        },
      ];
    } else if (path.endsWith('/details')) {
      data = <String, Object?>{
        'foundational_id': '1234567890123456',
        if (offersMore) ...<String, Object?>{
          ..._extra,
          'latitude': 9.25,
          'longitude': 38.75,
        },
      };
    } else if (path.endsWith('/crops')) {
      data = <String, Object?>{
        'crops': <Object?>[
          if (offersMore)
            <String, Object?>{
              ..._extra,
              'submission_id': 'crop-1',
              'land_id': 'PLOT-1',
            },
        ],
      };
    } else if (path.endsWith('/me')) {
      data = <String, Object?>{
        for (final (String level, String id, String name) in _area)
          level: <String, Object?>{'id': id, 'name': name},
      };
    } else if (path.endsWith('/get_master_data')) {
      final List<Object?> values = _master(query['field_name'] ?? '');
      data = values.isEmpty && fillsLists
          ? <Object?>[
              for (final String name in <String>['First', 'Second'])
                <String, Object?>{
                  'id': name.toUpperCase(),
                  'code': name.toUpperCase(),
                  'name': '$name choice',
                  'attributes': <String, Object?>{},
                },
            ]
          : values;
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(jsonEncode(<String, Object?>{'data': data})),
      ),
      200,
      headers: const <String, String>{
        'content-type': 'application/json; charset=utf-8',
      },
    );
  }

  Map<String, Object?> _earlierRow(String register) {
    if (register == '6b06a95a-9a6c-5a33-a33d-c1625716c59c') {
      return <String, Object?>{
        'farmer_id': 'FR-1000000001',
        'crop_year': '${DateTime.now().year}',
        'production_season': 'MEHER',
        'record_status': 'ACTIVE',
      };
    }
    return <String, Object?>{
      'internal_record_id': 'plan-1',
      'record_status': 'ACTIVE',
      'land_id': planLand,
      'commodity': 'TEFF',
      'crop_category': 'CEREALS',
      'local_name': 'Planned teff',
      'season': 'MEHER',
      'start_gc': '${DateTime.now().year}-04-01',
      'end_gc': '${DateTime.now().year}-11-30',
      'planned_area': 7,
      'land_area': 20,
      'ownership_type': 'OWNER',
    };
  }
}

const List<(String, String, String)> _area = <(String, String, String)>[
  ('region', 'ET01', 'Tigray'),
  ('zone', 'ET0101', 'Central'),
  ('woreda', 'ET010101', 'Adwa'),
];

const Map<String, Object?> _extra = <String, Object?>{
  'commodity': 'TEFF',
  'crop_category': 'CEREALS',
  'plot_category': 'ANNUAL',
  'local_name': 'Xaafii',
  'seed_class': 'LOCAL',
  'planned_area': 2,
  'expected_yield': 12,
  'growth_duration_days': 95,
  'fertilizer_type': 'UREA',
  'water_source': 'WS_RAIN',
  'cluster_name': 'Earlier cluster',
  'crop_latitude': '9.1',
  'crop_longitude': '38.1',
};

const List<Map<String, Object?>> _lands = <Map<String, Object?>>[
  <String, Object?>{
    'record_name': 'Flamen',
    'land_id': 'PLOT-1',
    'internal_record_id': 'internal-1',
    'area_in_hectare': 20,
    'land_ownership_type': 'OWNER',
    'soil_fertility': 'SF_HIGH',
    'land_kebele': 'ET01010101',
    'latitude': 14.5,
    'longitude': 38.25,
  },
  <String, Object?>{
    'record_name': 'Old plot name',
    'land_id': 'PLOT-2',
    'internal_record_id': 'internal-2',
    'area_in_hectare': 3,
    'land_ownership_type': 'TENANT',
  },
  <String, Object?>{
    'record_name': 'Flamen',
    'internal_record_id': 'internal-3',
    'land_ownership_type': 'owner',
  },
  <String, Object?>{
    'record_name': 'Flamen',
    'functional_record_id': 'LAND-4',
    'internal_record_id': 'internal-4',
    'land_ownership_type': 'CROP_SHARING',
  },
  <String, Object?>{
    'record_name': 'Flamen',
    'land_id': 'LAND-5',
    'land_ownership_type': 'owner',
    'land_kebele': 'Adi Hageray',
  },
];

String _labelOf(Object? node, String key) {
  if (node is Map) {
    if (node['column-key'] == key) {
      return node['widget-label'].toString();
    }
    for (final Object? child in node.values) {
      final String found = _labelOf(child, key);
      if (found.isNotEmpty) {
        return found;
      }
    }
  } else if (node is List) {
    for (final Object? child in node) {
      final String found = _labelOf(child, key);
      if (found.isNotEmpty) {
        return found;
      }
    }
  }
  return '';
}

List<Object?> _master(String field) {
  Map<String, Object?> value(
    String code,
    String name, [
    Map<String, Object?> attributes = const <String, Object?>{},
  ]) => <String, Object?>{
    'id': code,
    'code': code,
    'name': name,
    'attributes': attributes,
  };
  return switch (field) {
    'CROP_YEAR' => <Object?>[
      for (final int year in <int>[
        DateTime.now().year,
        DateTime.now().year + 1,
      ])
        value('$year', '$year EC'),
    ],
    'CROP_SEASON' => <Object?>[
      value('MEHER', 'Meher', <String, Object?>{
        'start_month': 3,
        'start_day': 15,
        'end_month': 12,
        'end_day': 30,
      }),
      value('BELG', 'Belg', <String, Object?>{
        'start_month': 2,
        'start_day': 1,
        'end_month': 6,
        'end_day': 30,
      }),
    ],
    'CROP_CATEGORY' => <Object?>[
      value('CEREALS', 'Cereals'),
      value('PULSES', 'Pulses'),
    ],
    'CROP_COMMODITY' => <Object?>[
      value('TEFF', 'Teff', <String, Object?>{
        'category': 'cereal',
        'local_name': 'Xaafii',
        'scientific_name': 'Eragrostis tef',
        'growth_duration_days': 95,
      }),
      value('BEAN', 'Bean', <String, Object?>{
        'category': 'pulse',
        'scientific_name': 'Phaseolus vulgaris',
      }),
    ],
    'LAND_OWNERSHIP_TYPE' => <Object?>[
      value('OWNER', 'Owner'),
      value('TENANT', 'Tenant'),
    ],
    'CLUSTER_STATUS' => <Object?>[
      value('INDEPENDENT', 'Independent'),
      value('CLUSTERED', 'Clustered'),
    ],
    'INFESTATION_TYPE' => <Object?>[
      value('PEST', 'Pest'),
      value('INFT_DISEASE', 'Disease'),
    ],
    'CROP_DISEASE' => <Object?>[value('RUST', 'Rust'), value('SMUT', 'Smut')],
    'LAND_PREPARATION_METHOD' => <Object?>[
      value('PLOUGH', 'Ploughing'),
      value('HARROW', 'Harrowing'),
      value('RIDGE', 'Ridging'),
    ],
    'INFESTATION_SEVERITY' => <Object?>[value('LOW', 'Low')],
    'region' => <Object?>[value('ET01', 'Tigray')],
    'zone' => <Object?>[value('ET0101', 'Central')],
    'woreda' => <Object?>[value('ET010101', 'Adwa')],
    'kebele' => <Object?>[value('ET01010101', 'Adi Hageray')],
    _ => <Object?>[],
  };
}
