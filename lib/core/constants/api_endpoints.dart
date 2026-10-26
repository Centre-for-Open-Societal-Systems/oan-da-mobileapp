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

  /// Consent proxy. Separate from the gateway host.
  static const String consentBaseUrl = String.fromEnvironment(
    'CONSENT_API_BASE_URL',
    defaultValue: 'https://a2c-development.oanstaging.com',
  );

  /// Grievance proxy. Separate from the gateway and consent hosts.
  static const String grievanceBaseUrl = String.fromEnvironment(
    'GRIEVANCE_API_BASE_URL',
    defaultValue: 'https://grievance-dev.oanstaging.com',
  );

  static const String consentFarmers = '/api/proxy/v1/consent/farmers';
  static const String consentOtp = '/api/proxy/v1/consent/otp';
  static const String consentOtpVerify = '/api/proxy/v1/consent/otp/verify';
  static const String consentReasons = '/api/proxy/v1/consent/reasons';
  static const String consentAllowedFields =
      '/api/proxy/v1/consent/allowed-fields';
  static const String consentRequests = '/api/proxy/v1/consent/requests';
  static const String authLogin = '/api/auth/login';
  static const String authRefresh = '/api/auth/refresh';
  static const String proxyApplications = '/api/proxy/v1/applications';
  static const String proxyProfile = '/api/proxy/v1/me/profile';
  static const String proxyDashboard = '/api/proxy/v1/me/dashboard';
  static const String proxyPassword = '/api/proxy/v1/me/password';
  static const String proxyCatalogProducts = '/api/proxy/v1/catalog/products';
  static const String loanMetadata = '/api/proxy/v1/loan-applications/metadata';
  static const String grievances = '/api/proxy/api/v1/grievances';
  static const String administrativeAreas =
      '/api/proxy/api/v1/administrative-areas';
  static const String serviceProviders = '/api/proxy/api/v1/service-providers';
}
