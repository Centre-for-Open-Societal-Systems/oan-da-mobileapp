import 'dart:convert';
import 'dart:typed_data';

/// Outcome of one HTTP call. Screens read [message] and [status].
enum ApiStatus {
  success,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  invalid,
  tooManyRequests,
  server,
  offline,
  unexpected,
}

class ApiResult {
  const ApiResult({
    required this.statusCode,
    required this.status,
    this.json,
    this.body = '',
    this.message,
    this.token,
    this.sessionId,
    this.authToken,
    this.refreshToken,
    this.bytes,
    this.contentType,
  });

  const ApiResult.offline({this.message})
    : statusCode = 0,
      status = ApiStatus.offline,
      json = null,
      body = '',
      token = null,
      sessionId = null,
      authToken = null,
      refreshToken = null,
      bytes = null,
      contentType = null;

  final int statusCode;
  final ApiStatus status;
  final Map<String, Object?>? json;
  final String body;
  final String? message;
  final String? token;
  final String? sessionId;

  /// Portal session cookies. The consent host reads `auth_token`, not a bearer.
  final String? authToken;
  final String? refreshToken;

  /// Raw body for a file response such as an attachment view.
  final Uint8List? bytes;
  final String? contentType;

  bool get ok => status == ApiStatus.success;
}

/// Maps every HTTP status the gateway can return onto [ApiStatus].
ApiStatus apiStatusFor(int statusCode) {
  if (statusCode >= 200 && statusCode < 300) {
    return ApiStatus.success;
  }
  return switch (statusCode) {
    400 => ApiStatus.badRequest,
    401 => ApiStatus.unauthorized,
    403 => ApiStatus.forbidden,
    404 => ApiStatus.notFound,
    409 => ApiStatus.conflict,
    422 => ApiStatus.invalid,
    429 => ApiStatus.tooManyRequests,
    >= 500 && < 600 => ApiStatus.server,
    _ => ApiStatus.unexpected,
  };
}

/// Reads a completed response. Transport failures never reach this function.
ApiResult interpretResponse({
  required int statusCode,
  required String body,
  Map<String, String> headers = const <String, String>{},
}) {
  final ApiStatus status = apiStatusFor(statusCode);
  final Map<String, Object?>? json = _jsonObject(body);
  final String? message = status == ApiStatus.success
      ? null
      : _message(json, body, status);
  return ApiResult(
    statusCode: statusCode,
    status: status,
    json: json,
    body: body,
    message: message,
    token: json == null ? null : _token(json),
    sessionId: _sessionId(headers),
    authToken: _cookie(headers, 'auth_token'),
    refreshToken: _cookie(headers, 'refresh_token'),
  );
}

Map<String, Object?>? _jsonObject(String body) {
  final String trimmed = body.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  try {
    final Object? decoded = jsonDecode(trimmed);
    if (decoded is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in decoded.entries)
        entry.key.toString(): entry.value,
    };
  } on Object {
    return null;
  }
}

String? _message(Map<String, Object?>? json, String body, ApiStatus status) {
  final String? details = _details(json?['details']);
  if (details != null) {
    return details;
  }
  final Object? message = json?['message'];
  if (message is String && message.trim().isNotEmpty) {
    return message.trim();
  }
  final String plain = body.trim();
  if (plain.isNotEmpty && plain.length <= 180 && !plain.startsWith('<')) {
    return plain;
  }
  return switch (status) {
    ApiStatus.badRequest ||
    ApiStatus.invalid => 'Some details need correcting.',
    ApiStatus.unauthorized => 'Incorrect email or password.',
    ApiStatus.forbidden => 'You do not have access.',
    ApiStatus.notFound => 'That service was not found.',
    ApiStatus.conflict => 'An account with these details already exists.',
    ApiStatus.tooManyRequests => 'Too many attempts. Wait and try again.',
    ApiStatus.server => 'The service is unavailable.',
    _ => 'The request could not be completed.',
  };
}

String? _details(Object? details) {
  if (details is! Map || details.isEmpty) {
    return null;
  }
  final List<String> parts = <String>[];
  for (final Object? value in details.values) {
    if (value is String && value.trim().isNotEmpty) {
      parts.add(value.trim());
      continue;
    }
    if (value is List) {
      for (final Object? item in value) {
        if (item is String && item.trim().isNotEmpty) {
          parts.add(item.trim());
        }
      }
    }
  }
  if (parts.isEmpty) {
    return null;
  }
  return parts.join('\n');
}

String? _token(Map<String, Object?> json) {
  const List<String> keys = <String>[
    'access_token',
    'accessToken',
    'token',
    'api_key',
    'apiKey',
  ];
  for (final String key in keys) {
    final Object? value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  for (final String nested in <String>['data', 'user', 'message']) {
    final Object? value = json[nested];
    if (value is Map) {
      final String? found = _token(<String, Object?>{
        for (final MapEntry<Object?, Object?> entry in value.entries)
          entry.key.toString(): entry.value,
      });
      if (found != null) {
        return found;
      }
    }
  }
  return null;
}

/// Session cookie from the gateway. The guest cookie is not a farmer session.
String? _sessionId(Map<String, String> headers) {
  String? raw;
  for (final MapEntry<String, String> entry in headers.entries) {
    if (entry.key.toLowerCase() == 'set-cookie') {
      raw = entry.value;
      break;
    }
  }
  if (raw == null || raw.isEmpty) {
    return null;
  }
  final RegExpMatch? match = RegExp(r'sid=([^;,\s]+)').firstMatch(raw);
  final String? sid = match?.group(1);
  if (sid == null || sid.isEmpty || sid.toLowerCase() == 'guest') {
    return null;
  }
  return sid;
}

/// One cookie value from every `Set-Cookie` header.
String? _cookie(Map<String, String> headers, String name) {
  final StringBuffer raw = StringBuffer();
  for (final MapEntry<String, String> entry in headers.entries) {
    if (entry.key.toLowerCase() == 'set-cookie') {
      raw.write(entry.value);
      raw.write(',');
    }
  }
  final RegExpMatch? match = RegExp('$name=([^;,\\s]+)')
      .firstMatch(raw.toString());
  final String? value = match?.group(1);
  if (value == null || value.isEmpty) {
    return null;
  }
  return value;
}
