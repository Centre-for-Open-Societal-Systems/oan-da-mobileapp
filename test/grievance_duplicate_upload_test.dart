import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_detail_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_queue_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_upload_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_upload_result_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_upload_evidence_page.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

const String _normal = '3-C01-0001-0';
const String _duplicate = '3-C01-0002-0';
const String _linked = '3-C01-0003-0';

/// What the backend may answer when it refuses a file.
const String _rejection =
    'This ticket is a duplicate of $_normal. '
    'All further handling happens on the main ticket.';

const String _networkError =
    'Could not reach the server. Check your connection and try again.';

const String _outside = "You can't view this ticket: it is outside your area.";

/// The way QA answers for a ticket outside the user's area.
const String _refusal =
    '{"code": "PERMISSION_DENIED","message": "Not permitted to access this '
    'grievance."} Not permitted to access this grievance.';

/// Writes the queue screenshot there when it is set.
final String? _shotPath = Platform.environment['DUPLICATE_GRIEVANCE_SHOT'];

void main() {
  setUpAll(_loadFonts);

  test('the main ticket is read from the list, not possible_duplicate_of', () {
    final List<DaGrievanceTicket> tickets = grievancesFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'items': <Object>[
            <String, Object?>{'ticket_number': 'A', 'duplicate_of': _normal},
            <String, Object?>{
              'ticket_number': 'B',
              'duplicate_of': null,
              'possible_duplicate_of': _normal,
            },
          ],
        },
      },
    );
    expect(tickets.map((DaGrievanceTicket ticket) => ticket.duplicateOf), [
      _normal,
      '',
    ]);
  });

  test('only confirmed duplicates count as duplicates', () {
    bool check(String status, [String main = '']) =>
        isDuplicateGrievance(status: status, duplicateOf: main);
    expect(check('Duplicate'), isTrue);
    expect(check(' duplicate '), isTrue);
    expect(check('Duplicate', _normal), isTrue);
    expect(check('Closed', _normal), isTrue);
    for (final String status in <String>[
      '',
      'Submitted',
      'Assigned',
      'Reopened',
      'In Progress',
      'Escalated',
      'More Info Needed',
      'Rejected',
      'Resolved',
      'Closed',
      'Open',
      'Possible Duplicate',
    ]) {
      expect(check(status), isFalse, reason: status);
      expect(check(status, '  '), isFalse, reason: status);
    }
  });

  testWidgets('a normal queue card offers view and upload', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..possible = _linked;
    await _open(tester, const DaGrievanceQueuePage(), script);
    await tester.tap(find.text(_normal));
    await tester.pumpAndSettle();

    expect(find.text('View'), findsOneWidget);
    expect(find.text('EVIDENCE'), findsOneWidget);
    expect(find.text('Upload'), findsOneWidget);

    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(find.byType(DaGrievanceUploadPage), findsOneWidget);
    await _pickAndUpload(tester);
    expect(script.uploads, <String>[_normal]);
    expect(find.text('1 document uploaded'), findsOneWidget);
  });

  for (final String id in <String>[_duplicate, _linked]) {
    testWidgets('duplicate queue card $id offers view but no upload', (
      WidgetTester tester,
    ) async {
      final bool shot = id == _duplicate && _shotPath != null;
      final _Script script = _Script();
      if (shot) {
        script.rows = <String>[_normal, _duplicate];
      }
      await _open(tester, const DaGrievanceQueuePage(), script);
      await tester.tap(find.text(id));
      await tester.pumpAndSettle();

      expect(find.text('View'), findsOneWidget);
      expect(find.byKey(const Key('grievance-main-$_normal')), findsWidgets);
      expect(find.text('EVIDENCE'), findsNothing);
      expect(find.text('Upload'), findsNothing);
      if (shot) {
        await _shot(tester, _shotPath!);
      }

      // The main ticket keeps its upload.
      await tester.tap(find.text(_normal));
      await tester.pumpAndSettle();
      expect(find.text('EVIDENCE'), findsOneWidget);
      expect(find.text('Upload'), findsOneWidget);
    });
  }

  testWidgets('a bare Duplicate status hides upload too', (
    WidgetTester tester,
  ) async {
    final _Script script = _Script()..rows = <String>[_duplicate];
    script.duplicates[_duplicate] = '';
    await _open(tester, const DaGrievanceQueuePage(), script);
    await tester.tap(find.text(_duplicate));
    await tester.pumpAndSettle();
    expect(find.text('View'), findsOneWidget);
    expect(find.text('EVIDENCE'), findsNothing);
    expect(find.text('Upload'), findsNothing);
  });

  testWidgets('upload page shows a refusal and retries', (
    WidgetTester tester,
  ) async {
    const String id = _normal;
    final _Script script = _Script()..refuseUploads = true;
    await _open(tester, const DaGrievanceUploadPage(ticketId: id), script);
    expect(find.textContaining('is a duplicate'), findsNothing);
    await _pickAndUpload(tester);
    expect(find.byType(DaGrievanceUploadResultPage), findsOneWidget);
    expect(find.textContaining(_rejection), findsOneWidget);

    await tester.tap(find.text('Retry failed (1)'));
    await tester.pumpAndSettle();
    expect(find.textContaining(_rejection), findsOneWidget);
    expect(find.byType(DaGrievanceUploadResultPage), findsOneWidget);

    script.refuseUploads = false;
    await tester.tap(find.text('Retry failed (1)'));
    await tester.pumpAndSettle();
    expect(script.uploads, <String>[id, id, id]);
    expect(find.text('1 document uploaded'), findsOneWidget);
    expect(script.reads, isEmpty);
  });

  group('visit evidence', () {
    Finder choice(String id) => find.byKey(Key('visit-evidence-grievance-$id'));

    Future<void> chooseAndSubmit(WidgetTester tester, String id) async {
      await tester.tap(find.byKey(const Key('visit-evidence-id')));
      await tester.pumpAndSettle();
      expect(choice(_normal), findsOneWidget);
      expect(choice(_duplicate), findsNothing);
      expect(choice(_linked), findsNothing);
      await tester.tap(choice(id));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('visit-evidence-found')), findsOneWidget);
      await tester.tap(find.byKey(const Key('grievance-evidence-pick')));
      await tester.pumpAndSettle();
      final Finder submit = find.byKey(const Key('grievance-evidence-submit'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
    }

    testWidgets('duplicates are left out and a normal one is posted', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script();
      await _open(tester, const VisitUploadEvidencePage(), script);
      await chooseAndSubmit(tester, _normal);

      expect(script.uploads, <String>[_normal]);
      // Read once, when it is chosen.
      expect(script.reads, <String>[_normal]);
      expect(find.text('1 document uploaded'), findsOneWidget);
    });

    testWidgets('a refusal is shown', (WidgetTester tester) async {
      final _Script script = _Script()..refuseUploads = true;
      await _open(tester, const VisitUploadEvidencePage(), script);
      await chooseAndSubmit(tester, _normal);

      expect(script.uploads, <String>[_normal]);
      expect(find.textContaining(_rejection), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(VisitUploadEvidencePage), findsNothing);
    });
  });

  group('main ticket link', () {
    final Finder listLink = find.byKey(const Key('grievance-main-$_normal'));
    final Finder detailLink = find.byKey(const Key('grievance-detail-main'));

    Finder inDetail(String text) => find.descendant(
      of: find.byType(DaGrievanceDetailPage).last,
      matching: find.text(text),
    );

    testWidgets('the list links duplicates only and opens the main ticket', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script()..rows = <String>[_normal, _duplicate];
      await _open(tester, const DaGrievanceQueuePage(), script);
      expect(listLink, findsOneWidget);
      expect(tester.getSize(listLink).height, greaterThanOrEqualTo(48));
      await tester.tap(listLink);
      await tester.pumpAndSettle();

      expect(find.byType(DaGrievanceDetailPage), findsOneWidget);
      expect(inDetail(_normal), findsOneWidget);
      expect(inDetail('Assigned'), findsOneWidget);
      expect(detailLink, findsNothing);
    });

    testWidgets('possible_duplicate_of and a bare status give no link', (
      WidgetTester tester,
    ) async {
      final _Script script = _Script()
        ..rows = <String>[_normal, _duplicate]
        ..possible = _linked;
      script.duplicates[_duplicate] = '';
      await _open(tester, const DaGrievanceQueuePage(), script);
      expect(find.text(_duplicate), findsOneWidget);
      expect(find.textContaining('Duplicate of'), findsNothing);

      await tester.tap(find.text(_normal));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(DaGrievanceDetailPage), findsOneWidget);
      expect(detailLink, findsNothing);
    });

    testWidgets('the detail opens the main ticket and back returns', (
      WidgetTester tester,
    ) async {
      await _open(
        tester,
        const DaGrievanceDetailPage(
          ticket: DaGrievanceTicket.numbered(_duplicate),
        ),
        _Script(),
      );
      expect(inDetail('Duplicate'), findsOneWidget);
      expect(tester.getSize(detailLink).height, greaterThanOrEqualTo(48));
      await tester.tap(detailLink);
      await tester.pumpAndSettle();
      expect(inDetail('Assigned'), findsOneWidget);
      expect(find.text(_duplicate), findsNothing);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(inDetail('Duplicate'), findsOneWidget);
    });

    for (final (String name, int status, String message, String expected)
        in <(String, int, String, String)>[
          ('403', 403, 'Forbidden', _outside),
          ('400 that wraps a refusal', 400, _refusal, _outside),
          ('404', 404, 'Missing', 'This ticket was not found.'),
          ('500', 500, '{"code": "X"}', 'Could not load this grievance.'),
        ]) {
      testWidgets('a main ticket answered with $name shows plain text', (
        WidgetTester tester,
      ) async {
        final _Script script = _Script()
          ..rows = <String>[_duplicate]
          ..refused = (id: _normal, status: status, message: message);
        await _open(tester, const DaGrievanceQueuePage(), script);
        await tester.tap(listLink);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(inDetail(_normal), findsOneWidget);
        expect(inDetail(expected), findsOneWidget);
        expect(find.textContaining('{'), findsNothing);
      });
    }
  });

  testWidgets('a main ticket opened offline shows plain text', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      const DaGrievanceDetailPage(ticket: DaGrievanceTicket.numbered(_normal)),
      _Script(),
      online: false,
    );
    expect(find.text(_normal), findsOneWidget);
    expect(find.text(_networkError), findsOneWidget);
  });

  for (final String id in <String>[_normal, _duplicate]) {
    testWidgets('detail of $id shows its files and no upload', (
      WidgetTester tester,
    ) async {
      await _open(
        tester,
        DaGrievanceDetailPage(
          ticket: DaGrievanceTicket(
            ticketId: id,
            subject: 'Late delivery',
            category: 'Agricultural inputs',
            complainant: 'Test Farmer',
            location: 'Damota',
            status: 'Assigned',
            createdAt: '2026-12-25T08:00:00Z',
          ),
        ),
        _Script(),
      );
      final bool duplicate = id == _duplicate;
      expect(find.text('money.png'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Upload'), findsNothing);
      expect(
        find.textContaining(RegExp('duplicate of', caseSensitive: false)),
        duplicate ? findsOneWidget : findsNothing,
      );
      expect(find.text('Duplicate'), duplicate ? findsOneWidget : findsNothing);
    });
  }
}

Future<void> _pickAndUpload(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.file_upload_outlined).last);
  await tester.pumpAndSettle();
  expect(find.text('home_bg.png'), findsOneWidget);
  await tester.tap(find.text('Submit (1)'));
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  Widget page,
  _Script script, {
  bool online = true,
}) async {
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
    ),
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online(online)),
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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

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

Future<void> _shot(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    await File(path).writeAsBytes(data!.buffer.asUint8List());
  });
}

class _Online implements ConnectivityPort {
  _Online(this.online);

  final bool online;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

/// Three tickets. [duplicates] maps a ticket to its main ticket, and the detail
/// route answers from it.
class _Script extends http.BaseClient {
  final Map<String, String> duplicates = <String, String>{
    _duplicate: _normal,
    _linked: _normal,
  };
  final List<String> uploads = <String>[];

  /// Tickets whose own record was fetched.
  final List<String> reads = <String>[];
  bool refuseUploads = false;

  /// Tickets on the list. All when null.
  List<String>? rows;
  String? possible;
  ({String id, int status, String message})? refused;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final List<String> path = request.url.pathSegments;
    final String id = path.length > 3 ? path[3] : '';
    int status = 200;
    String? message;
    Object data = <Object>[];
    if (request.method == 'POST') {
      uploads.add(id);
      status = refuseUploads ? 400 : 201;
      message = refuseUploads ? _rejection : null;
      data = <Object>[
        <String, Object?>{'attachment': 'GR-ATT-2', 'file_name': 'home_bg.png'},
      ];
    } else if (path.last == 'attachments') {
      data = <Object>[
        <String, Object?>{
          'attachment': 'GR-ATT-1',
          'file_name': 'money.png',
          'mime_type': 'image/png',
          'scan_status': 'Clean',
          'size_bytes': 24599,
        },
      ];
    } else if (path.last == 'grievances') {
      data = <String, Object?>{
        'items': <Object>[
          for (final Map<String, Object?> row in <Map<String, Object?>>[
            _row(_normal, status: 'Assigned'),
            _row(_duplicate, status: 'Duplicate', main: duplicates[_duplicate]),
            _row(_linked, status: 'Closed', main: _normal),
          ])
            if (rows?.contains(row['ticket_number']) ?? true) row,
        ],
      };
    } else if (refused != null && refused!.id == id) {
      status = refused!.status;
      message = refused!.message;
    } else if (path.last == id) {
      reads.add(id);
      final String? main = duplicates[id];
      data = _row(
        id,
        status: main == null ? 'Assigned' : 'Duplicate',
        main: main,
      );
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': status < 300 ? 'success' : 'error',
            'message': message ?? (status < 300 ? 'Success' : 'Not accepted.'),
            'data': data,
          }),
        ),
      ),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }

  Map<String, Object?> _row(String id, {String? status, String? main}) =>
      <String, Object?>{
        'ticket_number': id,
        'description': 'Seeds were not delivered on time.',
        'service_category': 'Agricultural inputs',
        'submitter_name': 'Test Farmer',
        'location': 'Damota',
        'submitted_on': '2026-12-25 13:39:00',
        'status': ?status,
        'duplicate_of': main,
        'possible_duplicate_of': possible,
      };
}

base class _PickedPng extends PlatformFile {
  @override
  final Uri uri = Uri.file('/tmp/home_bg.png');

  @override
  String get name => 'home_bg.png';

  @override
  XFile get xFile => XFile(uri.toFilePath());

  @override
  int? lengthSync() => 2048;

  @override
  Future<int?> length() async => 2048;

  @override
  Future<Uint8List> readAsBytes() async =>
      Uint8List(2048)
        ..setAll(0, <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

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
  }) async => <PlatformFile>[_PickedPng()];
}
