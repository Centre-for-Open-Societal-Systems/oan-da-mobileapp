import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';

/// Password change and reset calls on the development-agent host.
class PasswordApi {
  const PasswordApi(this.client);

  final ApiClient client;

  /// Starts a signed-in password change. The registry texts a 6-digit code.
  Future<ApiResult> requestChange({
    required String oldPassword,
    required String newPassword,
  }) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daPasswordChange,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
      body: <String, String>{
        'old_password': oldPassword,
        'new_password': newPassword,
      },
    );
  }

  /// Confirms the signed-in password change with the texted code.
  Future<ApiResult> verifyChange(String otp) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daPasswordChangeVerify,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
      body: <String, String>{'otp': otp.trim()},
    );
  }

  /// Starts a forgotten-password reset. No session is required.
  Future<ApiResult> requestForgot(String username) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daPasswordForgot,
      authenticated: false,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
      body: <String, String>{'username': username.trim()},
    );
  }

  /// Sets a new password with the texted code.
  Future<ApiResult> verifyForgot({
    required String username,
    required String otp,
    required String newPassword,
  }) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daPasswordVerify,
      authenticated: false,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
      body: <String, String>{
        'username': username.trim(),
        'otp': otp.trim(),
        'new_password': newPassword,
      },
    );
  }
}

/// `status: success`. Forgot-password verify returns `data: null`.
bool passwordSucceeded(Map<String, Object?>? json) {
  final Object? status = json?['status'];
  return status is String && status.trim().toLowerCase() == 'success';
}

/// Masked phone from `data.destination`, such as `+251911****63`.
String passwordDestination(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is! Map) {
    return '';
  }
  final Object? destination = data['destination'];
  if (destination is! String) {
    return '';
  }
  return destination.trim();
}

/// Registry error code, such as `USER_NOT_FOUND`.
String passwordErrorCode(Map<String, Object?>? json) {
  final Object? direct = json?['code'];
  if (direct is String && direct.trim().isNotEmpty) {
    return direct.trim();
  }
  final Object? error = json?['error'];
  if (error is Map) {
    final Object? code = error['code'];
    if (code is String && code.trim().isNotEmpty) {
      return code.trim();
    }
  }
  final Object? data = json?['data'];
  if (data is Map) {
    final Object? code = data['code'];
    if (code is String && code.trim().isNotEmpty) {
      return code.trim();
    }
  }
  return '';
}

/// Forgot-password hides these so the form does not reveal the account.
bool passwordForgotHidden(ApiResult result) {
  final String code = passwordErrorCode(result.json);
  return code == 'USER_NOT_FOUND' || code == 'NO_MOBILE';
}

const int passwordMinLength = 8;
const int passwordResendSeconds = 60;

bool passwordOtpOk(String otp) => RegExp(r'^\d{6}$').hasMatch(otp.trim());
