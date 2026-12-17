import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/network/io_json_client.dart';

void main() {
  test('multipart upload sends the files part as form-data', () async {
    final HttpServer server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(server.close);
    final IoJsonClient client = IoJsonClient();
    addTearDown(client.close);

    final Future<HttpRequest> incoming = server.first;
    final Uri uri = Uri.parse(
      'http://${server.address.host}:${server.port}/attachments',
    );
    final http.MultipartRequest request = http.MultipartRequest('POST', uri);
    request.headers['accept'] = 'application/json';
    request.files.add(
      http.MultipartFile.fromBytes(
        'files',
        <int>[1, 2, 3, 4],
        filename: 'money.png',
      ),
    );
    final Future<http.StreamedResponse> sent = client.send(request);
    final HttpRequest received = await incoming;
    final String type = received.headers.contentType?.mimeType ?? '';
    final String body = utf8.decode(await received.fold<List<int>>(<int>[], (
      List<int> previous,
      List<int> chunk,
    ) {
      previous.addAll(chunk);
      return previous;
    }));
    received.response.statusCode = 200;
    await received.response.close();
    await sent;

    expect(type, 'multipart/form-data');
    expect(received.headers.contentLength, body.length);
    expect(body, contains('name="files"'));
    expect(body, contains('filename="money.png"'));
  });
}
