import 'dart:io';

import 'package:http/http.dart' as http;

/// Reads [HttpClientResponse.cookies], which [http.Client] can drop.
class IoJsonClient extends http.BaseClient {
  final HttpClient _inner = HttpClient();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Finalize first. A multipart request only writes its content type
    // during finalize, and the server ignores `files` without that header.
    final List<int> bytes = request is http.Request
        ? request.bodyBytes
        : await request.finalize().fold<List<int>>(<int>[], (
            List<int> previous,
            List<int> chunk,
          ) {
            previous.addAll(chunk);
            return previous;
          });
    final HttpClientRequest ioRequest = await _inner.openUrl(
      request.method,
      request.url,
    );
    request.headers.forEach((String name, String value) {
      if (name.toLowerCase() == 'content-length') {
        return;
      }
      ioRequest.headers.set(name, value);
    });
    if (bytes.isNotEmpty) {
      ioRequest.contentLength = bytes.length;
      ioRequest.add(bytes);
    }
    final HttpClientResponse ioResponse = await ioRequest.close();
    final List<int> body = await ioResponse.fold<List<int>>(<int>[], (
      List<int> previous,
      List<int> chunk,
    ) {
      previous.addAll(chunk);
      return previous;
    });
    final Map<String, String> headers = <String, String>{};
    ioResponse.headers.forEach((String key, List<String> values) {
      headers[key] = values.map((String value) => value.trimRight()).join(',');
    });
    if (ioResponse.cookies.isNotEmpty) {
      headers['set-cookie'] = ioResponse.cookies
          .map((Cookie cookie) => '${cookie.name}=${cookie.value}')
          .join(',');
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(body),
      ioResponse.statusCode,
      headers: headers,
      reasonPhrase: ioResponse.reasonPhrase,
    );
  }

  @override
  void close() {
    _inner.close(force: true);
  }
}
