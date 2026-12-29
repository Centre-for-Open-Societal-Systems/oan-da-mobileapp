import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../constants/api_endpoints.dart';
import '../constants/app_config.dart';
import 'api_result.dart';
import 'client_header.dart';

/// Saved farmer credentials attached to later gateway calls.
abstract class ApiCredentials {
  Future<String?> bearerToken();
  Future<String?> sessionCookie();

  /// Registry CSRF from development-agent sign-in. Other hosts ignore it.
  Future<String?> csrfToken() async => null;

  /// Website session (`auth_token`) for the consent host. Gateway calls omit it.
  Future<String?> portalCookie() async => null;
}

/// Shared JSON client for the OpenAgriNet gateway.
///
/// Feature services call [get], [post], [put], [patch], and [delete].
/// Status codes and dropped connections come back as [ApiResult].
class ApiClient {
  ApiClient({
    required this.client,
    required this.baseUrl,
    this.credentials,
    this.timeout = AppConfig.syncTimeout,
    this.onUnauthorized,
  });

  final http.Client client;
  final String baseUrl;
  final ApiCredentials? credentials;
  final Duration timeout;

  /// Called after an authenticated call is rejected. Sign-in calls are excluded.
  final void Function()? onUnauthorized;

  Future<ApiResult> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = true,
    String? baseUrl,
    bool binary = false,
    bool optional = false,
  }) {
    return send(
      method: 'GET',
      path: path,
      query: query,
      authenticated: authenticated,
      baseUrl: baseUrl,
      binary: binary,
      optional: optional,
    );
  }

  /// Multipart body. [fileField] is repeated once per file. [fields] are text
  /// parts. The JSON content type is left off so the boundary can be set.
  Future<ApiResult> postForm(
    String path, {
    Map<String, String> fields = const <String, String>{},
    String fileField = 'files',
    List<({String name, List<int> bytes})> files =
        const <({String name, List<int> bytes})>[],
    bool authenticated = true,
    String? baseUrl,
  }) async {
    final Uri? uri = _uri(path, null, baseUrl);
    if (uri == null) {
      return const ApiResult.offline(
        message: 'The service address is missing.',
      );
    }
    final http.MultipartRequest request = http.MultipartRequest('POST', uri);
    final Map<String, String> headers = await _headers(
      authenticated,
      baseUrl: baseUrl,
    );
    headers.remove('content-type');
    request.headers.addAll(headers);
    request.fields.addAll(fields);
    for (final ({String name, List<int> bytes}) file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          file.bytes,
          filename: file.name,
          contentType: _fileType(file.name),
        ),
      );
    }
    return _finish(
      request: request,
      headers: headers,
      authenticated: authenticated,
      path: path,
    );
  }

  Future<ApiResult> post(
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
  }) {
    return send(
      method: 'POST',
      path: path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<ApiResult> put(
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
  }) {
    return send(
      method: 'PUT',
      path: path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<ApiResult> patch(
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
  }) {
    return send(
      method: 'PATCH',
      path: path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<ApiResult> delete(
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
  }) {
    return send(
      method: 'DELETE',
      path: path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<ApiResult> send({
    required String method,
    required String path,
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
    String? baseUrl,
    bool binary = false,
    bool optional = false,
  }) async {
    final Uri? uri = _uri(path, query, baseUrl);
    if (uri == null) {
      return const ApiResult.offline(
        message: 'The service address is missing.',
      );
    }
    final http.Request request = http.Request(method, uri);
    final Map<String, String> headers = await _headers(
      authenticated,
      baseUrl: baseUrl,
    );
    if (body == null) {
      headers.remove('content-type');
    }
    request.headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }
    return _finish(
      request: request,
      headers: headers,
      authenticated: authenticated,
      path: path,
      binary: binary,
      optional: optional,
    );
  }

  Future<ApiResult> _finish({
    required http.BaseRequest request,
    required Map<String, String> headers,
    required bool authenticated,
    required String path,
    bool binary = false,
    bool optional = false,
  }) async {
    request.headers[ClientHeader.name] = ClientHeader.value;
    _logApi(_requestLine(request));
    try {
      final http.StreamedResponse streamed = await client
          .send(request)
          .timeout(timeout);
      final Uint8List raw = await streamed.stream.toBytes();
      final String responseBody = utf8.decode(raw, allowMalformed: true);
      _logApi(
        _responseLine(
          request,
          streamed.statusCode,
          responseBody,
          raw.length,
          binary,
        ),
      );
      final ApiResult parsed = interpretResponse(
        statusCode: streamed.statusCode,
        body: responseBody,
        headers: streamed.headers,
      );
      final ApiResult result = binary
          ? ApiResult(
              statusCode: parsed.statusCode,
              status: parsed.status,
              json: parsed.json,
              body: parsed.body,
              message: parsed.message,
              token: parsed.token,
              sessionId: parsed.sessionId,
              authToken: parsed.authToken,
              refreshToken: parsed.refreshToken,
              bytes: raw,
              contentType: streamed.headers['content-type'],
            )
          : parsed;
      final bool hadSession =
          (headers['authorization']?.isNotEmpty ?? false) ||
          (headers['cookie']?.isNotEmpty ?? false);
      if (hadSession &&
          !optional &&
          _sessionRejected(authenticated, path, result)) {
        onUnauthorized?.call();
      }
      return result;
    } on TimeoutException {
      _logApi('${request.method} ${request.url} timed out');
      return const ApiResult.offline();
    } on http.ClientException catch (error) {
      _logApi('${request.method} ${request.url} failed: $error');
      return const ApiResult.offline();
    } on Object catch (error) {
      _logApi('${request.method} ${request.url} failed: $error');
      return const ApiResult.offline();
    }
  }

  /// Raising a grievance carries the submitter's identity and story, so only
  /// its address and status code are logged.
  bool _raisesGrievance(http.BaseRequest request) =>
      request.method == 'POST' &&
      request.url.path.endsWith(ApiEndpoints.daGrievances);

  String _requestLine(http.BaseRequest request) {
    final String payload = _raisesGrievance(request)
        ? ''
        : _requestPayload(request);
    if (payload.isEmpty) {
      return '${request.method} ${request.url}';
    }
    return '${request.method} ${request.url} $payload';
  }

  String _responseLine(
    http.BaseRequest request,
    int statusCode,
    String body,
    int byteLength,
    bool binary,
  ) {
    if (binary) {
      return '${request.method} ${request.url} $statusCode <$byteLength bytes>';
    }
    if (body.isEmpty || _raisesGrievance(request)) {
      return '${request.method} ${request.url} $statusCode';
    }
    return '${request.method} ${request.url} $statusCode $body';
  }

  String _requestPayload(http.BaseRequest request) {
    if (request is http.Request) {
      return request.body;
    }
    if (request is http.MultipartRequest) {
      final String fields = request.fields.entries
          .map(
            (MapEntry<String, String> entry) => '${entry.key}=${entry.value}',
          )
          .join('&');
      final String files = request.files
          .map(
            (http.MultipartFile file) =>
                '${file.field}=${file.filename ?? 'file'} (${file.length} bytes)',
          )
          .join(', ');
      if (fields.isEmpty && files.isEmpty) {
        return '';
      }
      if (files.isEmpty) {
        return fields;
      }
      if (fields.isEmpty) {
        return 'files: $files';
      }
      return '$fields files: $files';
    }
    return '';
  }

  bool _sessionRejected(bool authenticated, String path, ApiResult result) {
    if (!authenticated || result.status != ApiStatus.unauthorized) {
      return false;
    }
    if (path.contains('/login')) {
      return false;
    }
    return true;
  }

  String _root(String host) {
    return host.endsWith('/') ? host.substring(0, host.length - 1) : host;
  }

  Uri? _uri(String path, Map<String, String>? query, [String? baseUrl]) {
    final String host = baseUrl ?? this.baseUrl;
    final String root = host.endsWith('/')
        ? host.substring(0, host.length - 1)
        : host;
    final String suffix = path.startsWith('/') ? path : '/$path';
    final Uri? uri = Uri.tryParse('$root$suffix');
    if (uri == null || !uri.hasScheme) {
      return null;
    }
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: query);
  }

  Future<Map<String, String>> _headers(
    bool authenticated, {
    String? baseUrl,
  }) async {
    final Map<String, String> headers = <String, String>{
      'accept': 'application/json',
      'content-type': 'application/json; charset=utf-8',
    };
    if (!authenticated || credentials == null) {
      return headers;
    }
    final String host = _root(baseUrl ?? this.baseUrl);
    final bool registry = host == _root(ApiEndpoints.daRegistryBaseUrl);
    if (registry) {
      // Sign-in sets `sid` and `csrf_token`. Bearer alone is rejected.
      final String? sessionCookie = await credentials!.sessionCookie();
      if (sessionCookie != null && sessionCookie.isNotEmpty) {
        headers['cookie'] = sessionCookie;
      }
      final String? csrf = await credentials!.csrfToken();
      if (csrf != null && csrf.isNotEmpty) {
        headers['x-frappe-csrf-token'] = csrf;
        headers['x-csrf-token'] = csrf;
      }
    } else {
      final bool portal =
          host == _root(ApiEndpoints.consentBaseUrl) ||
          host == _root(ApiEndpoints.grievanceBaseUrl);
      final String? portalCookie = await credentials!.portalCookie();
      final String? sessionCookie = await credentials!.sessionCookie();
      final String? cookie =
          portal && portalCookie != null && portalCookie.isNotEmpty
          ? portalCookie
          : sessionCookie;
      if (cookie != null && cookie.isNotEmpty) {
        headers['cookie'] = cookie;
      }
    }
    final String? token = await credentials!.bearerToken();
    if (token != null && token.isNotEmpty) {
      headers['authorization'] = 'Bearer $token';
    }
    return headers;
  }
}

/// Hides the value of `status_pin`, which only the submitter may see.
/// The rest of the text is unchanged.
String redactStatusPin(String text) {
  return text.replaceAllMapped(
    RegExp(
      r'''(\\*"status_pin\\*"\s*:\s*)(\\*"[^"\\]*\\*"|[^\s,}\]]+)''',
      caseSensitive: false,
    ),
    (Match match) => '${match[1]}"[hidden]"',
  );
}

/// Prints one API line in debug builds. Long bodies are split so logcat
/// keeps the whole payload. Auth headers are left off.
void _logApi(String text) {
  if (!kDebugMode) {
    return;
  }
  final String message = redactStatusPin(text);
  const int chunk = 800;
  if (message.length <= chunk) {
    debugPrint('API $message');
    return;
  }
  for (int start = 0; start < message.length; start += chunk) {
    final int end = start + chunk < message.length
        ? start + chunk
        : message.length;
    final String prefix = start == 0 ? 'API ' : 'API … ';
    debugPrint('$prefix${message.substring(start, end)}');
  }
}

/// MIME type for a grievance attachment. Unknown names stay unset.
MediaType? _fileType(String name) {
  final int dot = name.lastIndexOf('.');
  final String ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return switch (ext) {
    'png' => MediaType('image', 'png'),
    'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
    'gif' => MediaType('image', 'gif'),
    'webp' => MediaType('image', 'webp'),
    'pdf' => MediaType('application', 'pdf'),
    'mp3' => MediaType('audio', 'mpeg'),
    'm4a' || 'mp4' => MediaType('audio', 'mp4'),
    'wav' => MediaType('audio', 'wav'),
    _ => null,
  };
}
