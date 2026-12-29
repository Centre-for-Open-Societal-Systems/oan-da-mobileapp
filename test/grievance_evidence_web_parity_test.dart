import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:open_agri_net/features/grievances/presentation/da_grievance_upload_page.dart';
import 'package:open_agri_net/features/grievances/presentation/grievance_evidence_file.dart';
import 'package:open_agri_net/features/visits/presentation/visit_upload_evidence_page.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

const int _mb = 1024 * 1024;
final Finder _pick = find.byKey(const Key('grievance-evidence-pick'));
final Finder _submit = find.byKey(const Key('grievance-evidence-submit'));
String _room(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('grievance-evidence-room'))).data!;

void main() {
  test('sizes read as on web', () {
    expect(grievanceEvidenceSize(10), '1 KB');
    expect(grievanceEvidenceSize(600 * 1024), '600 KB');
    expect(grievanceEvidenceSize(_mb), '1.0 MB');
    expect(grievanceEvidenceSize((2.44 * _mb).round()), '2.4 MB');
  });

  testWidgets('several files are taken and each refused one says why', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()..saved = 7;
    final _Picker picker = await _open(tester, registry);
    expect(
      _room(tester),
      'This grievance already has 7 documents. You can add 3 more documents. '
      'Each document must be 10 MB or smaller.',
    );

    picker.next = <(String, int)>[
      ('a.pdf', 2048),
      ('voice.wav', 2048),
      ('empty.png', 0),
      ('big.jpg', 10 * _mb + 1),
      ('a.pdf', 2048),
      ('a.pdf', 4096),
      ('song.MP3', 2048),
      ('late.png', 2048),
    ];
    await tester.tap(_pick);
    await tester.pumpAndSettle();
    expect(find.text('Selected documents (3/3)'), findsOneWidget);
    expect(find.text('2 KB · Ready to submit'), findsNWidgets(2));
    for (final String reason in <String>[
      'voice.wav: file type not allowed (PDF, PNG, JPG, MP3 Audio only)',
      'empty.png: the file is empty',
      'big.jpg: larger than 10 MB',
      'a.pdf: already selected',
      'late.png: limit of 10 documents reached',
    ]) {
      expect(find.text(reason), findsOneWidget);
    }
    expect(find.text('Document limit reached'), findsOneWidget);
    expect(
      _room(tester),
      contains('You have reached the limit of 10 documents.'),
    );
    expect(tester.widget<InkWell>(_pick).onTap, isNull);
    expect(find.text('Submit (3)'), findsOneWidget);

    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Submit (2)'), findsOneWidget);
    expect(find.text('big.jpg: larger than 10 MB'), findsNothing);
    expect(_room(tester), contains('You can add 1 more document.'));
  });

  testWidgets('submit without files asks for one until a file is added', (
    WidgetTester tester,
  ) async {
    final _Picker picker = await _open(tester, _Registry());
    await tester.tap(_submit);
    await tester.pumpAndSettle();
    final Finder ask = find.text('Select at least one document to submit.');
    expect(ask, findsOneWidget);
    picker.next = <(String, int)>[('a.pdf', 2048)];
    await tester.tap(_pick);
    await tester.pumpAndSettle();
    expect(ask, findsNothing);
  });

  testWidgets('each file has its own result and a retry sends failed ones', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()
      ..refused = <String>{'b.png'}
      ..unattached = <String>{'c.pdf'};
    final _Picker picker = await _open(tester, registry);
    picker.next = <(String, int)>[
      ('a.pdf', 2048),
      ('b.png', 2048),
      ('c.pdf', 2048),
    ];
    await tester.tap(_pick);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit (3)'));
    await tester.pumpAndSettle();

    expect(registry.sent, <String>['a.pdf', 'b.png', 'c.pdf']);
    expect(find.text('1 document uploaded'), findsOneWidget);
    expect(
      find.text(
        '2 documents failed to upload. See the reason on each, then retry.',
      ),
      findsOneWidget,
    );
    expect(find.text('2 KB · Uploaded, scanning for viruses'), findsOneWidget);
    expect(find.text('2 KB · Not this one.'), findsOneWidget);
    expect(
      find.text('2 KB · The document was not attached. Try again.'),
      findsOneWidget,
    );

    registry
      ..refused = <String>{}
      ..unattached = <String>{};
    await tester.tap(find.text('Retry failed (2)'));
    await tester.pumpAndSettle();
    expect(registry.sent.skip(3), <String>['b.png', 'c.pdf']);
    expect(find.text('3 documents uploaded'), findsOneWidget);
    expect(find.textContaining('Retry failed'), findsNothing);
    expect(
      find.textContaining('All documents are attached to the grievance.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('offline every file shows as failed', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    final _Picker picker = await _open(tester, registry, online: false);
    picker.next = <(String, int)>[('a.pdf', 2048), ('b.png', 2048)];
    await tester.tap(_pick);
    await tester.pumpAndSettle();
    await tester.tap(_submit);
    await tester.pumpAndSettle();
    expect(registry.sent, isEmpty);
    expect(find.text('Failed'), findsNWidgets(2));
    expect(find.text('Retry failed (2)'), findsOneWidget);
    expect(find.textContaining('uploaded'), findsNothing);
  });

  testWidgets('visits upload needs a grievance and shows it', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry();
    await _open(tester, registry, page: const VisitUploadEvidencePage());
    expect(find.text('Find a grievance to upload documents'), findsOneWidget);
    expect(tester.widget<InkWell>(_pick).onTap, isNull);
    await tester.tap(_submit);
    await tester.pumpAndSettle();
    expect(
      find.text('Search a valid Grievance ID before submitting.'),
      findsOneWidget,
    );

    Future<void> choose() async {
      await tester.tap(find.byKey(const Key('visit-evidence-id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('visit-evidence-grievance-T-1')));
      await tester.pumpAndSettle();
    }

    registry.missing = true;
    await choose();
    expect(find.text('No grievance found with ID T-1.'), findsOneWidget);

    registry.missing = false;
    await choose();
    expect(find.text('Grievance found · T-1'), findsOneWidget);
    for (final String value in <String>[
      'Late delivery',
      'Credit',
      'Assigned',
      '1 Dec 2026',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(tester.widget<InkWell>(_pick).onTap, isNotNull);
  });

  testWidgets('forms and results fit a small phone in large Amharic', (
    WidgetTester tester,
  ) async {
    final _Registry registry = _Registry()
      ..saved = 2
      ..refused = <String>{'b.png'};
    final _Picker picker = await _open(
      tester,
      registry,
      size: const Size(320, 3000),
      scale: 1.3,
      locale: const Locale('am'),
    );
    picker.next = <(String, int)>[
      ('a very long file name for the evidence.pdf', 2048),
      ('b.png', 2048),
      ('c.wav', 2048),
    ];
    await tester.tap(_pick);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(_submit);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('grievance-evidence-retry')), findsOneWidget);
  });
}

Future<_Picker> _open(
  WidgetTester tester,
  _Registry registry, {
  Widget page = const DaGrievanceUploadPage(ticketId: 'T-1'),
  bool online = true,
  Size size = const Size(390, 1800),
  double scale = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final FilePickerPlatform previous = FilePickerPlatform.instance;
  final _Picker picker = _Picker();
  FilePickerPlatform.instance = picker;
  addTearDown(() => FilePickerPlatform.instance = previous);
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(
    const LocalAccount(
      email: 'da@example.com',
      fullName: 'Agent Test',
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
        connectivityPortProvider.overrideWithValue(_Connection(online)),
        apiClientProvider.overrideWithValue(
          ApiClient(
            client: registry,
            baseUrl: 'https://example.test',
            credentials: AccountStore(database),
          ),
        ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => page)),
            child: const Text('Home'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Home'));
  await tester.pumpAndSettle();
  return picker;
}

class _Connection implements ConnectivityPort {
  _Connection(this.online);

  final bool online;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Registry extends http.BaseClient {
  int saved = 0;
  bool missing = false;
  Set<String> refused = <String>{};

  /// Files answered with success but without an attachment.
  Set<String> unattached = <String>{};
  final List<String> sent = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    int status = 200;
    String message = 'Success';
    Object? data;
    const Map<String, Object?> ticket = <String, Object?>{
      'ticket_number': 'T-1',
      'subject': 'Late delivery',
      'category': 'Credit',
      'status': 'Assigned',
      'created_at': '2026-12-01 08:00:00',
    };
    if (request is http.MultipartRequest) {
      final String name = request.files.single.filename!;
      sent.add(name);
      if (refused.contains(name)) {
        status = 422;
        message = 'Not this one.';
      }
      data = <Object>[
        if (!unattached.contains(name))
          <String, Object?>{
            'attachment': 'A-${sent.length}',
            'file_name': name,
          },
      ];
    } else if (request.url.path.endsWith('/attachments')) {
      data = <Object>[
        for (int i = 0; i < saved; i++)
          <String, Object?>{
            'attachment': 'S-$i',
            'file_name': 'saved-$i.pdf',
            'scan_status': 'Clean',
          },
      ];
    } else if (request.url.path.endsWith('/T-1')) {
      status = missing ? 404 : 200;
      data = ticket;
    } else {
      data = <Object>[ticket];
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': status == 200 ? 'success' : 'error',
            'message': message,
            'data': status == 200 ? data : null,
          }),
        ),
      ),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

base class _File extends PlatformFile {
  _File(this.name, this.size) : uri = Uri.file('/tmp/$name');

  final int size;

  @override
  final Uri uri;

  @override
  final String name;

  @override
  XFile get xFile => XFile(uri.toFilePath());

  @override
  int? lengthSync() => size;

  @override
  Future<int?> length() async => size;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List(size);

  @override
  Stream<Uint8List> readAsByteStream() async* {
    yield await readAsBytes();
  }
}

class _Picker extends FilePickerPlatform with MockPlatformInterfaceMixin {
  List<(String, int)> next = const <(String, int)>[];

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
  }) async => <PlatformFile>[
    for (final (String name, int size) in next) _File(name, size),
  ];
}
