import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/credit/application/loan_offers.dart';
import 'package:open_agri_net/features/credit/data/catalog_api.dart';
import 'package:open_agri_net/features/credit/data/credit_catalog.dart';

const String _payload = '''
{
  "data": {
    "products": [
      {
        "bank": "PB-0308",
        "bank_name": "coopbank",
        "category": "smallholder-short-term-loan",
        "is_saved": true,
        "max_amount": 10000.0,
        "max_interest_rate": 12.0,
        "min_amount": 1.0,
        "min_interest_rate": 1.0,
        "name": "PROD-PB-0308-00315",
        "product_name": "Agricultue Loan Products",
        "status": "Active",
        "tenure_months": 12
      },
      {
        "bank": "PB-0170",
        "bank_name": "legel entity",
        "category": "input-scheme",
        "is_saved": false,
        "max_amount": 1111.0,
        "max_interest_rate": 12.0,
        "min_amount": 1.0,
        "min_interest_rate": 1.0,
        "name": "PROD-PB-0170-00177",
        "product_name": "input scheme loan product",
        "status": "Active",
        "tenure_months": 1
      }
    ]
  },
  "message": "Catalog retrieved successfully",
  "status": "success"
}
''';

void main() {
  test('catalog products use the loan offer fields', () async {
    final _Script script = _Script();
    final CatalogApi api = CatalogApi(
      ApiClient(
        client: script,
        baseUrl: 'https://example.test',
        credentials: _Creds(),
      ),
    );

    final List<LoanProduct> products = productsFromResponse(
      (await api.products()).json,
    );

    expect(script.last!.method, 'GET');
    expect(script.last!.url.host, 'a2c-development.oanstaging.com');
    expect(script.last!.url.path, '/api/proxy/v1/catalog/products');
    expect(script.last!.url.queryParameters, <String, String>{'limit': '100'});
    expect(script.last!.headers['authorization'], 'Bearer saved-token');
    expect(products, hasLength(2));
    expect(products.first.id, 'PROD-PB-0308-00315');
    expect(products.first.name, 'Agricultue Loan Products');
    expect(products.first.offerLine, '1–10,000 ETB · 1–12% APR · 12 months');
    expect(products.first.categoryId, 'smallholder-short-term-loan');
    expect(products.last.categoryId, 'input');
    expect(products.last.tenure, '1 month');
    expect(products.last.offerLine, '1–1,111 ETB · 1–12% APR · 1 month');
  });

  test('a refused proxy catalog falls back to the gateway catalog', () async {
    final _Split script = _Split();
    final CatalogApi api = CatalogApi(
      ApiClient(
        client: script,
        baseUrl: 'https://example.test',
        credentials: _Creds(),
      ),
    );

    final List<LoanProduct> products = productsFromResponse(
      (await api.products()).json,
    );

    expect(script.calls, hasLength(2));
    expect(script.calls.first.url.path, ApiEndpoints.proxyCatalogProducts);
    expect(script.calls.last.url.path, ApiEndpoints.catalogProducts);
    expect(script.calls.last.url.host, 'example.test');
    expect(script.calls.last.headers['authorization'], 'Bearer saved-token');
    expect(products, hasLength(2));
    expect(products.first.name, 'Agricultue Loan Products');
  });

  test('an online phone loads catalog offers without the sample list', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final ProviderContainer container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(_Link(true)),
        apiClientProvider.overrideWithValue(
          ApiClient(client: _Script(), baseUrl: 'https://example.test'),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(loanOffersProvider), isEmpty);
    expect(container.read(loanOffersProvider.notifier).loading, isTrue);
    await container.read(loanOffersProvider.notifier).refresh();

    final List<LoanProduct> offers = container.read(loanOffersProvider);
    expect(offers.first.name, 'Agricultue Loan Products');
    expect(loanById('PROD-PB-0170-00177')?.name, 'input scheme loan product');
    expect(loanById('seed')?.name, 'CBE Smallholder Seed Loan');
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
  Future<String?> csrfToken() async => null;

  @override
  Future<String?> sessionCookie() async => null;

  @override
  Future<String?> portalCookie() async => null;
}

class _Split extends http.BaseClient {
  final List<http.Request> calls = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    calls.add(sent);
    final bool proxy = sent.url.path == ApiEndpoints.proxyCatalogProducts;
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          proxy ? '{"message":"Missing Authorization Header"}' : _payload,
        ),
      ),
      proxy ? 401 : 200,
    );
  }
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
