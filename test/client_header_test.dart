import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/network/client_header.dart';
import 'package:open_agri_net/core/network/io_json_client.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/widgets/profile_photo.dart';
import 'package:open_agri_net/features/auth/data/auth_api.dart';
import 'package:open_agri_net/features/auth/data/password_api.dart';
import 'package:open_agri_net/features/credit/data/consent_api.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/library/data/youtube_catalog.dart';
import 'package:open_agri_net/features/profile/data/profile_api.dart';

const String _backendFile = '${ApiEndpoints.daStagingBaseUrl}/files/photo.png';
const String _storageFile = 'https://garage.example/photo.png?signature=abc';

void main() {
  late _Capture capture;
  late ApiClient client;

  setUp(() {
    capture = _Capture();
    client = ApiClient(client: capture, baseUrl: 'https://example.test');
  });

  test('the header is exactly X-Client: DA App', () {
    expect(ClientHeader.name, 'X-Client');
    expect(ClientHeader.value, 'DA App');
  });

  test('every sign-in and registration sends the header', () async {
    final AuthApi api = AuthApi(client);
    await api.agentLogin(email: 'da@example.com', password: 'x');
    await api.login(email: 'da@example.com', password: 'x');
    await api.portalLogin(email: 'da@example.com', password: 'x');
    await api.register(
      email: 'da@example.com',
      password: 'x',
      fullName: 'Lami Kuma',
      phone: '0911999888',
    );

    expect(capture.requests.map((http.BaseRequest r) => r.url.path), <String>[
      ApiEndpoints.daSsoLogin,
      ApiEndpoints.login,
      ApiEndpoints.authLogin,
      ApiEndpoints.register,
    ]);
    _expectAllSent(capture);
  });

  test('token refresh sends the header', () async {
    await ProfileApi(client).refresh();
    await ConsentApi(client).refreshSession();

    expect(capture.requests, hasLength(2));
    for (final http.BaseRequest request in capture.requests) {
      expect(request.url.path, ApiEndpoints.authRefresh);
    }
    _expectAllSent(capture);
  });

  test('password reset and its code send the header', () async {
    final PasswordApi api = PasswordApi(client);
    await api.requestForgot('da@example.com');
    await api.verifyForgot(
      username: 'da@example.com',
      otp: '123456',
      newPassword: 'x',
    );
    await api.requestChange(oldPassword: 'x', newPassword: 'y');
    await api.verifyChange('123456');

    expect(capture.requests, hasLength(4));
    _expectAllSent(capture);
  });

  test('get, post, put, patch, delete and downloads send the header', () async {
    await client.get('/v1/items');
    await client.post('/v1/items', body: <String, String>{'a': '1'});
    await client.put('/v1/items/1', body: <String, String>{'a': '1'});
    await client.patch('/v1/items/1', body: <String, String>{'a': '1'});
    await client.delete('/v1/items/1');
    await client.get('/v1/items/1/view', binary: true);

    expect(capture.requests, hasLength(6));
    _expectAllSent(capture);
  });

  test('a multipart upload sends the header and keeps its boundary', () async {
    // The widget test binding answers every HttpClient call with a 400.
    final HttpOverrides? overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);
    final HttpServer server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(() => server.close(force: true));
    final IoJsonClient io = IoJsonClient();
    addTearDown(io.close);
    List<String>? sent;
    String? type;
    server.listen((HttpRequest request) async {
      sent = request.headers[ClientHeader.name];
      type = request.headers.contentType?.toString();
      await request.drain<void>();
      await request.response.close();
    });

    await ApiClient(
      client: io,
      baseUrl: 'http://${server.address.host}:${server.port}',
    ).postForm(
      '/uploads',
      files: <({String name, List<int> bytes})>[
        (name: 'photo.png', bytes: <int>[1, 2, 3]),
      ],
    );

    expect(sent, <String>['DA App']);
    expect(type, startsWith('multipart/form-data; boundary='));
  });

  test('a signed file gets the header only on a backend host', () async {
    capture.fileUrl = _backendFile;
    expect(
      await DaServicesApi(client).broadcastDocumentBytes('doc-1'),
      isNotNull,
    );
    expect(capture.requests.last.url.toString(), _backendFile);
    _expectAllSent(capture);

    capture.fileUrl = _storageFile;
    expect(
      await DaServicesApi(client).broadcastDocumentBytes('doc-1'),
      isNotNull,
    );
    expect(capture.requests.last.url.toString(), _storageFile);
    expect(_sent(capture.requests.last), isEmpty);
  });

  test('background sync sends the header', () async {
    await http.runWithClient(
      () => HttpRemoteSyncClient(endpoint: 'https://example.test/sync/batch')
          .pushBatch(const <OutboxEntry>[
            OutboxEntry(
              entityType: 'note',
              entityId: '1',
              action: 'create',
              payloadJson: '{}',
              revision: 1,
              syncState: 'pending',
            ),
          ]),
      () => capture,
    );

    expect(capture.requests.single.url.path, '/sync/batch');
    _expectAllSent(capture);
  });

  test('YouTube does not get the header', () async {
    await expectLater(
      YoutubeChannelClient(client: capture).page(),
      throwsA(isA<YoutubeCatalogException>()),
    );
    expect(_sent(capture.requests.single), isEmpty);
  });

  test('only backend links get the header', () {
    for (final String host in <String>[
      ApiEndpoints.baseUrl,
      ApiEndpoints.consentBaseUrl,
      ApiEndpoints.grievanceBaseUrl,
      ApiEndpoints.daBaseUrl,
      ApiEndpoints.daAppQaBaseUrl,
    ]) {
      expect(ClientHeader.forUrl('$host/photo.png'), <String, String>{
        'X-Client': 'DA App',
      });
    }
    for (final String url in <String>[
      '',
      '/photo.png',
      _storageFile,
      'https://i.ytimg.com/vi/abc/hqdefault.jpg',
      'https://www.google.com/maps/search/',
      '${ApiEndpoints.daStagingBaseUrl}.example/photo.png',
    ]) {
      expect(ClientHeader.forUrl(url), isNull, reason: url);
    }
  });

  testWidgets('a photo gets the header only on a backend host', (
    WidgetTester tester,
  ) async {
    Future<Map<String, String>?> headersFor(String url) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProfilePhoto(url: url, size: 40, fallback: const Text('LK')),
        ),
      );
      final Image image = tester.widget<Image>(find.byType(Image));
      return (image.image as NetworkImage).headers;
    }

    expect(await headersFor(_backendFile), ClientHeader.headers);
    expect(await headersFor(_storageFile), isNull);
  });

  test('every network image passes the header rule', () {
    final RegExp call = RegExp(r'Image\.network\(\s*([\w.]+),\s*([^\n]*)');
    int found = 0;
    for (final File file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((File file) => file.path.endsWith('.dart'))) {
      for (final RegExpMatch match in call.allMatches(
        file.readAsStringSync(),
      )) {
        found++;
        expect(
          match.group(2),
          'headers: ClientHeader.forUrl(${match.group(1)}),',
          reason: file.path,
        );
      }
    }
    expect(found, greaterThan(0));
  });
}

List<String> _sent(http.BaseRequest request) {
  return <String>[
    for (final MapEntry<String, String> entry in request.headers.entries)
      if (entry.key.toLowerCase() == 'x-client') entry.value,
  ];
}

void _expectAllSent(_Capture capture) {
  expect(capture.requests, isNotEmpty);
  for (final http.BaseRequest request in capture.requests) {
    expect(_sent(request), <String>['DA App'], reason: '${request.url}');
  }
}

class _Capture extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];
  String fileUrl = '';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final Map<String, Object?> body = <String, Object?>{
      'status': 'success',
      'data': <String, Object?>{'url': fileUrl},
      'results': const <Object?>[],
    };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}
