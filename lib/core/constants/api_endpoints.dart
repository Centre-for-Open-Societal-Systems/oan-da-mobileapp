/// Gateway host and paths. Override the host with `--dart-define=API_BASE_URL=...`.
abstract final class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://a2c-develop-gateway.oanstaging.com',
  );

  static const String register = '/v1/auth/register';
  static const String login = '/v1/auth/login';
  static const String catalogProducts = '/v1/catalog/products';
  static const String applications = '/v1/applications';
  static const String notifications = '/v1/notifications';
  static const String markNotificationsRead = '/v1/notifications/read';
  static const String faqChat = '/api/chat';
}
