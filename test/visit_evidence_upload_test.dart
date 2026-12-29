import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_visits_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_upload_evidence_page.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Writes the result screenshot there when it is set.
final String? _resultShot = Platform.environment['VISIT_EVIDENCE_SHOT'];

const int _pngBytes = 1258291;

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Noto Sans', <String>[
    'assets/fonts/NotoSans-Regular.ttf',
    'assets/fonts/NotoSans-Medium.ttf',
    'assets/fonts/NotoSans-SemiBold.ttf',
    'assets/fonts/NotoSans-Bold.ttf',
  ]);
  await load('MaterialIcons', <String>['fonts/MaterialIcons-Regular.otf']);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('visits search loads a grievance and submit shows the result', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final FilePickerPlatform previous = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _PngPicker();
    addTearDown(() => FilePickerPlatform.instance = previous);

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
        daId: 'DA-5167618350',
      ),
    );
    final _EvidenceScript script = _EvidenceScript();

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('visit-evidence-shot'),
        child: ProviderScope(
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
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const FarmerVisitsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload Evidence'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitUploadEvidencePage), findsOneWidget);
    expect(find.text('Upload evidence'), findsWidgets);
    expect(find.text('Select a grievance'), findsOneWidget);
    expect(find.text('Search'), findsNothing);
    expect(find.text('EVIDENCE DOCUMENTS *'), findsOneWidget);
    expect(find.text('Find a grievance to upload documents'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.byKey(const Key('visit-evidence-id')));
    await tester.pumpAndSettle();
    expect(find.text('Select grievance'), findsOneWidget);
    expect(
      find.byKey(const Key('visit-evidence-grievance-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('visit-evidence-grievance-0-003-0001-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('visit-evidence-grievance-0-003-0002-0')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('visit-evidence-grievance-search')),
      '0002',
    );
    await tester.pump();
    expect(
      find.byKey(const Key('visit-evidence-grievance-0-003-0001-0')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('visit-evidence-grievance-0-003-0002-0')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('visit-evidence-grievance-search')),
      '0-003-0001-0',
    );
    await tester.pump();
    expect(
      find.byKey(const Key('visit-evidence-grievance-0-003-0001-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('visit-evidence-grievance-0-003-0002-0')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('visit-evidence-grievance-0-003-0001-0')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(VisitUploadEvidencePage), findsOneWidget);
    expect(find.text('Select grievance'), findsNothing);

    expect(
      script.paths,
      containsAll(<String>[
        '/v1/da-services/grievances',
        '/v1/da-services/grievances/0-003-0001-0',
        '/v1/da-services/grievances/0-003-0001-0/attachments',
      ]),
    );
    expect(find.text('Grievance found · 0-003-0001-0'), findsOneWidget);
    expect(
      find.text('Grievance verified. You can now upload documents.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Attach supporting documents to grievance'),
      findsOneWidget,
    );
    expect(find.text('0-003-0001-0'), findsWidgets);
    expect(find.text('voice-note-20261209-184331.wav'), findsOneWidget);
    expect(find.text('money.png'), findsOneWidget);
    expect(find.text('team-members-20261209-184523.pdf'), findsOneWidget);
    expect(find.text('18 KB · Ready'), findsOneWidget);
    expect(find.text('24 KB · Ready'), findsOneWidget);
    expect(find.text('86 KB · Ready'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('grievance-evidence-pick')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grievance-evidence-pick')));
    await tester.pumpAndSettle();
    expect(find.text('home_bg.png'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('grievance-evidence-submit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('grievance-evidence-submit')));
    await tester.pumpAndSettle();

    final http.BaseRequest uploaded = script.requests.lastWhere(
      (http.BaseRequest request) =>
          request.method == 'POST' &&
          request.url.path ==
              '/v1/da-services/grievances/0-003-0001-0/attachments',
    );
    expect(uploaded, isA<http.MultipartRequest>());
    final http.MultipartRequest form = uploaded as http.MultipartRequest;
    expect(form.files.single.field, 'files');
    expect(form.files.single.filename, 'home_bg.png');

    expect(find.text('Evidence submission result'), findsOneWidget);
    expect(find.text('1 document uploaded'), findsOneWidget);
    expect(
      find.text('1.2 MB · Uploaded, scanning for viruses'),
      findsOneWidget,
    );
    expect(find.text('Close'), findsOneWidget);
    expect(find.textContaining('Livestock'), findsNothing);
    expect(find.textContaining('SMS'), findsNothing);
    if (_resultShot != null) {
      await _shot(tester, _resultShot!);
    }
  });
}

Future<void> _shot(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary = tester
        .renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('visit-evidence-shot')),
        );
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final File file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(byteData!.buffer.asUint8List());
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

base class _PickedPng extends PlatformFile {
  _PickedPng() : uri = Uri.file('/tmp/home_bg.png');

  @override
  final Uri uri;

  @override
  String get name => 'home_bg.png';

  @override
  XFile get xFile => XFile(uri.toFilePath());

  @override
  int? lengthSync() => _pngBytes;

  @override
  Future<int?> length() async => _pngBytes;

  @override
  Future<Uint8List> readAsBytes() async {
    final Uint8List bytes = Uint8List(_pngBytes);
    bytes[0] = 0x89;
    bytes[1] = 0x50;
    bytes[2] = 0x4E;
    bytes[3] = 0x47;
    bytes[4] = 0x0D;
    bytes[5] = 0x0A;
    bytes[6] = 0x1A;
    bytes[7] = 0x0A;
    return bytes;
  }

  @override
  Stream<Uint8List> readAsByteStream() async* {
    yield await readAsBytes();
  }
}

class _PngPicker extends FilePickerPlatform with MockPlatformInterfaceMixin {
  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus status)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    return <PlatformFile>[_PickedPng()];
  }
}

class _EvidenceScript extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  List<String> get paths =>
      requests.map((http.BaseRequest request) => request.url.path).toList();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final String path = request.url.path;
    final Object body;
    if (request.method == 'POST' && path.endsWith('/attachments')) {
      body = <String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'attachment': 'GR-ATT-009001',
            'file_name': 'home_bg.png',
            'mime_type': 'image/png',
            'scan_status': 'Pending',
            'size_bytes': _pngBytes,
          },
        ],
      };
    } else if (path.endsWith('/attachments')) {
      body = <String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'attachment': 'GR-ATT-008801',
            'file_name': 'voice-note-20261209-184331.wav',
            'mime_type': 'audio/wav',
            'scan_status': 'Clean',
            'size_bytes': 18432,
          },
          <String, Object?>{
            'attachment': 'GR-ATT-008802',
            'file_name': 'money.png',
            'mime_type': 'image/png',
            'scan_status': 'Clean',
            'size_bytes': 24599,
          },
          <String, Object?>{
            'attachment': 'GR-ATT-008803',
            'file_name': 'team-members-20261209-184523.pdf',
            'mime_type': 'application/pdf',
            'scan_status': 'Clean',
            'size_bytes': 88210,
          },
        ],
      };
    } else if (path == '/v1/da-services/grievances') {
      body = <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'items': <Object>[
            <String, Object?>{
              'ticket_number': '0-003-0001-0',
              'status': 'Escalated',
              'grievance_type_name': 'Payment Failure',
              'service_category': 'Payments',
              'description': 'Payment did not arrive.',
              'location': 'Addis Ababa',
            },
            <String, Object?>{
              'ticket_number': '0-003-0002-0',
              'status': 'Open',
              'grievance_type_name': 'Seed shortage',
              'service_category': 'Inputs',
              'description': 'Seed was not delivered.',
              'location': 'Addis Ababa',
            },
          ],
        },
      };
    } else if (path.endsWith('/grievances/0-003-0001-0')) {
      body = <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'ticket_number': '0-003-0001-0',
          'status': 'Escalated',
          'grievance_type_name': 'Payment Failure',
          'service_category': 'Payments',
          'created_at': '2026-12-09 18:43:00',
          'description': 'Payment did not arrive.',
          'attachments': <Object>[],
          'timeline': <Object>[],
          'location': 'Addis Ababa',
          'assigned_to': 'nodal.officer@example.test',
        },
      };
    } else {
      body = <String, Object?>{'status': 'success', 'data': <Object>[]};
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}
