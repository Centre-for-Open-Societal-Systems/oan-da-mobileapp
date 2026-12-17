import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'credit_catalog.dart';

/// Gateway catalog of loan products.
class CatalogApi {
  const CatalogApi(this.client);

  final ApiClient client;

  Future<ApiResult> products({int limit = 100, int start = 0}) async {
    final ApiResult proxy = await client.get(
      ApiEndpoints.proxyCatalogProducts,
      query: <String, String>{'limit': '$limit'},
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
    if (proxy.ok && productsFromResponse(proxy.json).isNotEmpty) {
      return proxy;
    }
    return client.get(
      ApiEndpoints.catalogProducts,
      query: <String, String>{'limit': '20', 'start': '$start'},
    );
  }
}

/// Reads `data.products`. Rows without a name are skipped.
List<LoanProduct> productsFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return const <LoanProduct>[];
  }
  final Object? data = json['data'];
  if (data is! Map) {
    return const <LoanProduct>[];
  }
  final Object? rows = data['products'];
  if (rows is! List) {
    return const <LoanProduct>[];
  }
  final List<LoanProduct> products = <LoanProduct>[];
  for (final Object? row in rows) {
    final LoanProduct? product = _product(row);
    if (product != null) {
      products.add(product);
    }
  }
  return products;
}

LoanProduct? _product(Object? row) {
  if (row is! Map) {
    return null;
  }
  final String status = _text(row['status']);
  if (status.isNotEmpty && status.toLowerCase() != 'active') {
    return null;
  }
  final String id = _text(row['name']);
  final String name = _text(row['product_name']);
  if (id.isEmpty || name.isEmpty) {
    return null;
  }
  final num minAmount = _number(row['min_amount']);
  final num maxAmount = _number(row['max_amount']);
  final num minRate = _number(row['min_interest_rate']);
  final num maxRate = _number(row['max_interest_rate']);
  final int months = _number(row['tenure_months']).round();
  final String amount = _span(_grouped(minAmount), _grouped(maxAmount));
  final String rate = _span(_plain(minRate), _plain(maxRate));
  return LoanProduct(
    id: id,
    name: name,
    shortName: name,
    categoryId: _category(_text(row['category'])),
    amount: amount,
    apr: '$rate% APR',
    interest: '$rate% p.a.',
    tenure: months == 1 ? '1 month' : '$months months',
    needsIncomeConsent: false,
  );
}

String _category(String raw) {
  final String value = raw.toLowerCase();
  if (value.contains('seed')) {
    return 'seed';
  }
  if (value.contains('input')) {
    return 'input';
  }
  if (value.contains('livestock')) {
    return 'livestock';
  }
  return value.isEmpty ? 'other' : value;
}

String _span(String min, String max) {
  if (min == max) {
    return min;
  }
  return '$min–$max';
}

String _grouped(num value) {
  final bool whole = value == value.roundToDouble();
  final String digits = whole
      ? value.round().abs().toString()
      : value.abs().toString();
  final int dot = digits.indexOf('.');
  final String wholeDigits = dot < 0 ? digits : digits.substring(0, dot);
  final String fraction = dot < 0 ? '' : digits.substring(dot);
  final StringBuffer out = StringBuffer();
  for (int index = 0; index < wholeDigits.length; index++) {
    final int remaining = wholeDigits.length - index;
    if (index > 0 && remaining % 3 == 0) {
      out.write(',');
    }
    out.write(wholeDigits[index]);
  }
  out.write(fraction);
  if (value < 0) {
    return '-${out.toString()}';
  }
  return out.toString();
}

String _plain(num value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toString();
}

String _text(Object? value) {
  if (value is String) {
    return value.trim();
  }
  return '';
}

num _number(Object? value) {
  if (value is num) {
    return value;
  }
  if (value is String) {
    return num.tryParse(value.trim()) ?? 0;
  }
  return 0;
}
