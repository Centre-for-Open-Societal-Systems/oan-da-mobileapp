import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
import 'package:open_agri_net/features/grievances/data/grievance_files.dart';
import 'package:open_agri_net/features/grievances/presentation/da_raise_grievance_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_widgets.dart';

void main() {
  testWidgets('raise grievance for myself fills options and the kebele', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girm',
        phone: '+251 91 234 5678',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        kebele: 'Kutaber',
      ),
    );
    final _Script script = _Script();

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: DaRaiseGrievancePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(script.paths, contains('/v1/da-services/grievances/options'));
    expect(script.paths, contains('/v1/da-services/get_master_data'));
    expect(_regionCalls(script), 1);
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['data_type'] == 'geo' &&
            query['field_name'] == 'region' &&
            query['parent'] == 'ET' &&
            query['current_page'] == '1' &&
            query['page_size'] == '500' &&
            query['search'] == '',
      ),
      isTrue,
    );
    // The account's region is in the list. Its zone is not, so it is asked for.
    expect(find.text('Select region'), findsNothing);
    expect(find.text('Select zone'), findsOneWidget);
    expect(find.text('Select the zone first'), findsOneWidget);
    expect(find.text('Select the woreda first'), findsOneWidget);
    expect(find.text('Medium'), findsNothing);
    expect(
      find.textContaining('Your area (from your account):'),
      findsOneWidget,
    );
    expect(find.text('Selamawit Tesfaye Girm'), findsOneWidget);
    expect(find.text('+251 91 234 5678'), findsOneWidget);
    expect(find.text('FR-...'), findsNothing);
    expect(find.text('Development Agent'), findsOneWidget);
    expect(find.text('Credit'), findsOneWidget);
    expect(find.text('Interest Rate Discrepancy'), findsNothing);

    await tester.tap(find.text('On behalf of a farmer'));
    await tester.pumpAndSettle();
    expect(_regionCalls(script), 1);
    expect(find.text('Individual Farmer'), findsOneWidget);
    expect(find.text('FR-...'), findsNothing);
    expect(find.text('Select region'), findsNothing);
    expect(find.text('Medium'), findsNothing);
    expect(
      find.textContaining('Your area (from your account):'),
      findsOneWidget,
    );
    expect(find.textContaining('FARMER ID'), findsOneWidget);
    expect(find.textContaining('FARMER NAME'), findsOneWidget);
    expect(find.text('Short title'), findsOneWidget);

    tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(DaRaiseGrievancePage),
            matching: find.byWidgetPredicate(
              (Widget widget) =>
                  widget is Scrollable &&
                  axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
            ),
          ),
        )
        .position
        .jumpTo(0);
    await tester.pump();
    await tester.tap(find.text('For myself'));
    await tester.pumpAndSettle();
    expect(find.text('FR-...'), findsNothing);
    expect(find.text('Development Agent'), findsOneWidget);
    expect(find.text('Select region'), findsNothing);
    expect(find.text('Medium'), findsNothing);

    final Finder list = find.descendant(
      of: find.byType(DaRaiseGrievancePage),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pump();
    await tester.ensureVisible(find.textContaining('SERVICE CATEGORY'));
    await tester.tap(find.textContaining('SERVICE CATEGORY'));
    await tester.pumpAndSettle();
    expect(find.text('Credit'), findsWidgets);
    expect(find.text('Fertilizer'), findsOneWidget);
    expect(find.text('Out of scope'), findsNothing);
    await tester.tap(find.text('Credit').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.textContaining('GRIEVANCE TYPE'));
    await tester.tap(find.textContaining('GRIEVANCE TYPE'));
    await tester.pumpAndSettle();
    expect(find.text('Interest Rate Discrepancy'), findsOneWidget);
    expect(find.text('Loan Disbursement Delay'), findsOneWidget);
    expect(find.text('Fertilizer insufficient'), findsNothing);
    expect(find.text('Boundary'), findsNothing);
    await tester.tap(find.text('Interest Rate Discrepancy'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Record'));
    await tester.tap(find.text('Record'));
    await tester.pump();
    expect(find.text('Recording 0:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Recording 0:01'), findsOneWidget);
    expect(
      find.text('Subject must contain at least 20 characters.'),
      findsOneWidget,
    );
    expect(
      find.text('Description must contain at least 20 characters.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(find.text('0:00 / 0:01'), findsOneWidget);
    expect(
      find.text('Subject must contain at least 20 characters.'),
      findsOneWidget,
    );
    expect(
      find.text('Description must contain at least 20 characters.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(find.text('Record'), findsOneWidget);
    expect(
      find.text('Subject must contain at least 20 characters.'),
      findsOneWidget,
    );
    expect(
      find.text('Description must contain at least 20 characters.'),
      findsOneWidget,
    );

    await tester.ensureVisible(hintField('Short title'));
    await tester.enterText(hintField('Short title'), 'testing raise grievence');
    await tester.enterText(
      hintField('What happened, where, and when'),
      'testing.................',
    );
    await tester.enterText(
      hintField('What resolution the submitter is seeking'),
      'grievence testing reult',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('raise grievance for myself fills the agent place', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girm',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        kebele: 'ET01010805',
        region: 'Tigray',
      ),
    );
    final _Script script = _Script(withProfile: true);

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: DaRaiseGrievancePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Development Agent'), findsOneWidget);
    expect(find.text('Selamawit Tesfaye Girm'), findsOneWidget);
    expect(find.text('0911234432'), findsOneWidget);
    expect(
      script.paths.any((String path) => path.endsWith('/profile/my_profile')),
      isTrue,
    );
    expect(
      find.textContaining('Your area (from your account):'),
      findsOneWidget,
    );
    expect(find.textContaining('Tigray'), findsWidgets);
    expect(find.textContaining('North Western'), findsWidgets);
    expect(find.textContaining('Shire Endaslasie town'), findsWidgets);
    expect(find.textContaining('Lekatit'), findsWidgets);
    expect(find.text('Select region'), findsNothing);
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['field_name'] == 'zone' && query['parent'] == 'ET01',
      ),
      isTrue,
    );
    expect(
      script.queries.any(
        (Map<String, String> query) =>
            query['field_name'] == 'woreda' && query['parent'] == 'ET0101',
      ),
      isTrue,
    );

    await tester.scrollUntilVisible(
      find.textContaining('GRIEVANCE TYPE'),
      300,
      scrollable: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
    await tester.tap(find.textContaining('GRIEVANCE TYPE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interest Rate Discrepancy'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(hintField('Short title'));
    await tester.enterText(hintField('Short title'), 'short subject');
    await tester.enterText(
      hintField('What happened, where, and when'),
      'too short',
    );
    await tester.ensureVisible(find.textContaining('Submit anonymously'));
    await tester.tap(find.textContaining('Submit anonymously'));
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    expect(
      find.text('Subject must contain at least 20 characters.'),
      findsOneWidget,
    );
    expect(
      find.text('Description must contain at least 20 characters.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<VisitActionButton>(
            find.widgetWithText(VisitActionButton, 'Submit'),
          )
          .enabled,
      isFalse,
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(script.methods, isNot(contains('POST')));

    await tester.enterText(hintField('Short title'), 'testing raise grievence');
    await tester.enterText(
      hintField('What happened, where, and when'),
      'testing.................',
    );
    await tester.enterText(
      hintField('What resolution the submitter is seeking'),
      'grievence testing reult',
    );
    await tester.ensureVisible(find.text('Submit'));
    expect(
      tester
          .widget<VisitActionButton>(
            find.widgetWithText(VisitActionButton, 'Submit'),
          )
          .enabled,
      isTrue,
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(
      find.text('The grievance could not be submitted. Try again.'),
      findsNothing,
    );
    expect(find.text('Submitted to the Grievance Service'), findsOneWidget);
    expect(find.textContaining('2-004-0006-0'), findsWidgets);
    expect(find.text('Done'), findsOneWidget);
    expect(script.methods, contains('POST'));
    expect(script.paths, contains('/v1/da-services/grievances'));
    final Map<String, Object?> posted =
        jsonDecode(script.posted.single) as Map<String, Object?>;
    expect(posted['subject'], 'testing raise grievence');
    expect(posted['description'], 'testing.................');
    expect(posted.containsKey('priority'), isFalse);
    expect(posted['raised_for'], 'Self');
    expect(posted.containsKey('farmer_id'), isFalse);
    expect(posted['submitter_type'], 'Development Agent');
    expect(posted['submitter_name'], 'Selamawit Tesfaye Girm');
    expect(posted['contact_mobile'], '+251911234432');
    expect(posted.containsKey('contact_email'), isFalse);
    expect(posted['administrative_area'], 'ET01010805');
    expect(posted['administrative_unit'], 'Lekatit');
    expect(posted['service_category'], 'Credit');
    expect(posted['grievance_type'], 'Interest Rate Discrepancy');
    expect(posted['desired_outcome'], 'grievence testing reult');
    expect(posted['consent_given'], 1);
    expect(posted['is_anonymous'], 1);
    expect(posted.containsKey('skip_duplicate_check'), isFalse);
    expect(
      posted['client_op_id'],
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });

  testWidgets('a voice grievance skips the duplicate check', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girm',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        kebele: 'ET01010805',
        region: 'Tigray',
      ),
    );
    final _Script script = _Script(withProfile: true);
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
          home: DaRaiseGrievancePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(hintField('Short title'), 'testing raise grievence');
    await tester.pump();

    bool canSubmit() => tester
        .widget<VisitActionButton>(
          find.widgetWithText(VisitActionButton, 'Submit'),
        )
        .enabled;
    expect(canSubmit(), isFalse);

    final dynamic recorder = tester.widget(
      find.byWidgetPredicate(
        (Widget widget) => widget.runtimeType.toString() == '_VoiceNote',
      ),
    );
    final ValueChanged<Uint8List?> record =
        recorder.onChanged as ValueChanged<Uint8List?>;
    final Uint8List clip = grievanceWavFromPcm(
      Uint8List(3200),
      sampleRate: 16000,
      channels: 1,
    );
    record(clip);
    await tester.pump();
    expect(
      find.text('Optional: a voice recording is attached.'),
      findsOneWidget,
    );
    expect(canSubmit(), isTrue);

    record(null);
    await tester.pump();
    expect(canSubmit(), isFalse);

    record(clip);
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    final Map<String, Object?> posted =
        jsonDecode(script.posted.single) as Map<String, Object?>;
    expect(posted['skip_duplicate_check'], '1');
    expect(posted['description'], grievanceVoiceDescription);
    expect(posted['subject'], 'testing raise grievence');
    expect(posted['submitter_type'], 'Development Agent');
    expect(script.files.single.field, 'files');
    expect(script.files.single.contentType.mimeType, 'audio/wav');
    expect(find.text('Submitted to the Grievance Service'), findsOneWidget);
  });

  testWidgets('an account without a place asks for the area', (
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
        fullName: 'Selamawit Tesfaye Girm',
        phone: '+251 91 234 5678',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _Script script = _Script(withPlace: false);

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: DaRaiseGrievancePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Your area (from your account):'), findsNothing);
    expect(find.text('Select region'), findsOneWidget);
    expect(find.text('Select the region first'), findsOneWidget);
    expect(find.text('Select the zone first'), findsOneWidget);
    expect(find.text('Select the woreda first'), findsOneWidget);

    Future<void> pick(String level, String name) async {
      await tester.tap(find.byKey(Key('raise-area-$level')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    await pick('region', 'Tigray');
    await pick('zone', 'North Western');
    await pick('woreda', 'Shire Endaslasie town');
    await pick('kebele', 'Lekatit');
    expect(find.text('Lekatit'), findsOneWidget);

    await pick('region', 'Oromia');
    expect(find.text('Lekatit'), findsNothing);
    expect(find.text('Select zone'), findsOneWidget);
    expect(find.text('Select the zone first'), findsOneWidget);

    await tester.tap(find.text('On behalf of a farmer'));
    await tester.pumpAndSettle();
    expect(find.text('Individual Farmer'), findsOneWidget);
    expect(find.text('Select region'), findsOneWidget);
    expect(find.text('Medium'), findsNothing);
  });

  testWidgets('farmer id opens the farmer list and fills the name', (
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
        fullName: 'Selamawit Tesfaye Girm',
        phone: '+251 91 234 5678',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _Script script = _Script(withFarmers: true);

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
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: DaRaiseGrievancePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('On behalf of a farmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('FARMER ID'));
    await tester.pumpAndSettle();
    expect(find.text('Search name, Farmer-ID or phone'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugeta'), findsOneWidget);
    expect(find.text('FR-7921760323 · Lekatit'), findsOneWidget);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('raise-farmer-search')),
      'Genet',
    );
    await tester.pump();
    expect(find.text('Zewditu Bekele Mulugeta'), findsNothing);
    expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('raise-farmer-search')), '');
    await tester.pump();
    await tester.tap(find.text('Zewditu Bekele Mulugeta'));
    await tester.pumpAndSettle();
    expect(find.text('FR-7921760323'), findsOneWidget);
    expect(find.text('Zewditu Bekele Mulugeta'), findsOneWidget);
    expect(
      script.queries.any(
        (Map<String, String> query) => query['search_text'] == '',
      ),
      isTrue,
    );
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

int _regionCalls(_Script script) {
  var count = 0;
  for (var index = 0; index < script.paths.length; index++) {
    final bool master = script.paths[index].endsWith('/get_master_data');
    final Map<String, String> query = script.queries[index];
    if (master && query['field_name'] == 'region' && query['parent'] == 'ET') {
      count++;
    }
  }
  return count;
}

Finder hintField(String hint) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is TextField && widget.decoration?.hintText == hint,
  );
}

class _Script extends http.BaseClient {
  _Script({
    this.withProfile = false,
    this.withFarmers = false,
    this.withPlace = true,
  });

  final bool withProfile;
  final bool withFarmers;
  final bool withPlace;
  final List<String> paths = <String>[];
  final List<String> methods = <String>[];
  final List<String> posted = <String>[];
  final List<http.MultipartFile> files = <http.MultipartFile>[];
  final List<Map<String, String>> queries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    methods.add(request.method);
    queries.add(request.url.queryParameters);
    if (request is http.MultipartRequest) {
      posted.add(jsonEncode(request.fields));
      files.addAll(request.files);
    } else if (request is http.Request && request.method == 'POST') {
      posted.add(request.body);
    }
    final String path = request.url.path;
    final String parent = request.url.queryParameters['parent'] ?? '';
    final String field = request.url.queryParameters['field_name'] ?? '';
    final Object body = request.method == 'POST'
        ? _created
        : path.endsWith('/options')
        ? _options
        : path.endsWith('/get_master_data')
        ? _master(field, parent)
        : path.endsWith('/farmers')
        ? (withFarmers ? _farmers : _emptyList)
        : path.endsWith('/profile/my_profile') && withProfile
        ? _profile
        : withPlace
        ? _me
        : const <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{},
          };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _created = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <String, Object?>{
    'message': 'Grievance submitted',
    'sync_state': 'synced',
    'ticket_id': '2-004-0006-0',
    'ticket_number': '2-004-0006-0',
  },
};

const Map<String, Object?> _me = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'user': <String, String>{
      'name': 'Selamawit Tesfaye Girm',
      'phone': '+251 91 234 5678',
    },
    'agent': <String, String>{'kebele': 'Kutaber', 'woreda': 'woreda-ET030403'},
  },
};

const Map<String, Object?> _options = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'categories': <Object>[
      <String, Object?>{
        'code': '004',
        'label': 'Credit',
        'value': 'Credit',
        'subcategories': <String>[
          'Interest Rate Discrepancy',
          'Loan Disbursement Delay',
        ],
      },
      <String, Object?>{
        'label': 'Fertilizer',
        'value': 'Fertilizer',
        'subcategories': <String>[
          'Fertilizer insufficient',
          'Fertilizer out of MFD date',
        ],
      },
    ],
    'submitter_types': <Object>[
      <String, Object?>{'code': 'DA', 'type_name': 'Development Agent'},
      <String, Object?>{'code': 'IND', 'type_name': 'Individual Farmer'},
    ],
  },
};

Map<String, Object?> _master(String field, String parent) {
  final List<Map<String, Object?>> rows = switch (field) {
    'zone' when parent == 'ET01' => <Map<String, Object?>>[
      _geo('ET0101', 'North Western', 'zone', parent),
    ],
    'zone' => <Map<String, Object?>>[
      _geo('ET1401', 'Addis Ababa', 'zone', parent),
      _geo('ET1402', 'Addis Ketema Subcity', 'zone', parent),
      _geo('ET1407', 'Yeka Subcity', 'zone', parent),
    ],
    'woreda' when parent == 'ET0101' => <Map<String, Object?>>[
      _geo('ET010108', 'Shire Endaslasie town', 'woreda', parent),
    ],
    'woreda' => <Map<String, Object?>>[
      _geo('ET140108', 'Addis Ketema Sub City', 'woreda', parent),
      _geo('ET140107', 'Yeka Sub City', 'woreda', parent),
    ],
    'kebele' when parent == 'ET010108' => <Map<String, Object?>>[
      _geo('ET01010805', 'Lekatit', 'kebele', parent),
    ],
    'kebele' => <Map<String, Object?>>[
      _geo('ET140108101008', '8', 'kebele', parent),
    ],
    _ => <Map<String, Object?>>[
      _geo('ET14', 'Addis Ababa', 'region', 'ET'),
      _geo('ET03', 'Amhara', 'region', 'ET'),
      _geo('ET04', 'Oromia', 'region', 'ET'),
      _geo('ET01', 'Tigray', 'region', 'ET'),
    ],
  };
  return <String, Object?>{'status': 'success', 'data': rows};
}

Map<String, Object?> _geo(
  String code,
  String name,
  String field,
  String parent,
) {
  return <String, Object?>{
    'code': code,
    'field_name': field,
    'id': code,
    'name': name,
    'parent': parent,
    'sort_order': 0,
  };
}

const Map<String, Object?> _emptyList = <String, Object?>{
  'status': 'success',
  'data': <Object>[],
};

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
      'farmer_name': 'Zewditu Bekele Mulugeta',
      'reg_id': 'FR-7921760323',
      'kebele': 'Lekatit',
      'phone': '+251977961714',
      'region_name': 'Tigray',
      'zone_name': 'North Western',
      'woreda_name': 'Shire Endaslasie town',
      'kebele_name': 'Lekatit',
    },
    <String, Object?>{
      'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
      'farmer_name': 'Genet Bekele Mulugeta',
      'reg_id': 'FR-2016385394',
      'kebele': 'Lekatit',
      'phone': '+251979661022',
      'region_name': 'Tigray',
      'zone_name': 'North Western',
      'woreda_name': 'Shire Endaslasie town',
      'kebele_name': 'Lekatit',
    },
  ],
};

const Map<String, Object?> _profile = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'profile': <String, Object?>{
      'full_name': 'Selamawit Tesfaye Girm',
      'alternate_number': '+251911222666',
      'mobile': '0911234432',
      'region_name': 'Tigray',
      'zone_name': 'North Western',
      'woreda_name': 'Shire Endaslasie town',
      'kebele': 'ET01010805',
      'kebele_name': 'Lekatit',
      'da_id': 'DA-5167618350',
    },
  },
};
