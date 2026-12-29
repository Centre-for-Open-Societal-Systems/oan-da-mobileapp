import '../constants/api_endpoints.dart';

/// Names this app to the backend. Sign-in returns 400 without it.
abstract final class ClientHeader {
  static const String name = 'X-Client';
  static const String value = 'DA App';

  static const Map<String, String> headers = <String, String>{name: value};

  static final Set<String> _backendHosts = <String>{
    for (final String url in const <String>[
      ApiEndpoints.baseUrl,
      ApiEndpoints.consentBaseUrl,
      ApiEndpoints.grievanceBaseUrl,
      ApiEndpoints.daDevelopmentBaseUrl,
      ApiEndpoints.daStagingBaseUrl,
      ApiEndpoints.daAppQaBaseUrl,
    ])
      Uri.tryParse(url)?.host ?? '',
  };

  /// Headers for a link the backend returned, such as a photo or a signed file.
  /// Null when the link points at another host, such as storage or YouTube.
  static Map<String, String>? forUrl(String url) {
    final Uri? uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty || !_backendHosts.contains(uri.host)) {
      return null;
    }
    return headers;
  }
}
