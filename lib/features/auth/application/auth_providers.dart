import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../app/providers.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/io_json_client.dart';
import '../data/auth_api.dart';
import '../data/local_account.dart';
import '../presentation/session_expired_dialog.dart';
import 'auth_repository.dart';

final apiClientProvider = Provider<ApiClient>((Ref ref) {
  ref.keepAlive();
  final http.Client client = IoJsonClient();
  ref.onDispose(client.close);
  return ApiClient(
    client: client,
    baseUrl: ApiEndpoints.baseUrl,
    credentials: ref.watch(accountStoreProvider),
    onUnauthorized: SessionPrompt.show,
  );
});

final authGatewayProvider = Provider<AuthGateway>((Ref ref) {
  return AuthRepository(
    api: AuthApi(ref.watch(apiClientProvider)),
    accounts: ref.watch(accountStoreProvider),
    connectivity: ref.watch(connectivityPortProvider),
  );
});
