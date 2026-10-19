import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/credit/application/application_history.dart';
import 'package:open_agri_net/features/credit/data/applications_api.dart';
import 'package:open_agri_net/features/credit/data/credit_catalog.dart';

const String _payload = '''
{
  "data": [
    {
      "application_id": "APP-2026-00111",
      "bank": "PB-0090",
      "creation": "2026-09-23T14:17:36.672501+05:30",
      "is_successful": false,
      "is_terminal": false,
      "loan_amount": 12.0,
      "loan_product": "PROD-PB-0090-00097",
      "loan_product_name": "product name",
      "loan_type": "Smallholder short-term loan",
      "requested_amount": 12.0,
      "stage_label": "Submitted",
      "status": "Submitted"
    }
  ],
  "message": "Applications retrieved successfully",
  "status": "success"
}
''';

void main() {
  test('applications use the history row fields', () async {
    final _Script script = _Script();
    final ApplicationsApi api = ApplicationsApi(
      ApiClient(
        client: script,
        baseUrl: 'https://gateway.test',
        credentials: _Creds(),
      ),
    );

    final List<CreditApplication> applications = applicationsFromResponse(
      (await api.list()).json,
    );

    expect(script.last!.method, 'GET');
    expect(script.last!.url.path, '/v1/applications');
    expect(script.last!.url.queryParameters, <String, String>{
      'page': '1',
      'page_size': '100',
    });
    expect(script.last!.url.host, 'gateway.test');
    expect(script.last!.headers['authorization'], 'Bearer saved-token');
    expect(applications, hasLength(1));
    expect(applications.single.id, 'APP-2026-00111');
    expect(applications.single.title, 'product name · 12 ETB');
    expect(applications.single.status, 'open');
    expect(applications.single.statusLabel, 'Submitted');
  });

  test('an online phone replaces the sample history', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final ProviderContainer container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(_Link(true)),
        apiClientProvider.overrideWithValue(
          ApiClient(client: _Script(), baseUrl: 'https://gateway.test'),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(applicationHistoryProvider).first.id, 'APP-2026-042');
    await container.read(applicationHistoryProvider.notifier).refresh();

    final List<CreditApplication> history = container.read(
      applicationHistoryProvider,
    );
    expect(history.single.id, 'APP-2026-00111');
    expect(history.single.title, 'product name · 12 ETB');
  });
}

class _Link implements ConnectivityPort {
  _Link(this.online);

  final bool online;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Creds implements ApiCredentials {
  @override
  Future<String?> bearerToken() async => 'saved-token';

  @override
  Future<String?> sessionCookie() async => null;
}

class _Script extends http.BaseClient {
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(_payload)),
      200,
    );
  }
}
