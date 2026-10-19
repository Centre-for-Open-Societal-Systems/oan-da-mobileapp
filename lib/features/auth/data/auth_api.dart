import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'local_account.dart';

/// Farmer register and login calls. Other features use [ApiClient] the same way.
class AuthApi {
  const AuthApi(this.client);

  final ApiClient client;

  Future<ApiResult> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) {
    return client.post(
      ApiEndpoints.register,
      authenticated: false,
      body: <String, String>{
        'email': email.trim(),
        'password': password,
        'full_name': fullName.trim(),
        'phone_number': farmerPhoneNumber(phone),
        'role': LocalAccount.farmerRole,
      },
    );
  }

  Future<ApiResult> login({required String email, required String password}) {
    return client.post(
      ApiEndpoints.login,
      authenticated: false,
      body: <String, String>{'usr': email.trim(), 'pwd': password},
    );
  }
}
