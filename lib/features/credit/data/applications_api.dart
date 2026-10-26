import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'credit_catalog.dart';

/// Farmer loan applications from the proxy catalog.
class ApplicationsApi {
  const ApplicationsApi(this.client);

  final ApiClient client;

  Future<ApiResult> list({int page = 1, int pageSize = 100}) {
    return client.get(
      ApiEndpoints.proxyApplications,
      query: <String, String>{'page': '$page', 'page_size': '$pageSize'},
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> create({
    required String loanProduct,
    required num requestedAmount,
    required String loanReason,
  }) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.proxyApplications,
      body: <String, Object?>{
        'loan_product': loanProduct,
        'requested_amount': requestedAmount,
        'loan_reason': loanReason,
      },
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> submit(String applicationId) {
    return client.send(
      method: 'POST',
      path: '${ApiEndpoints.proxyApplications}/$applicationId/submit',
      body: <String, Object?>{},
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> detail(String applicationId) {
    return client.get(
      '${ApiEndpoints.proxyApplications}/$applicationId',
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> metadata() {
    return client.get(
      ApiEndpoints.loanMetadata,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }
}

/// `data.application_id` from a created application.
String? applicationIdFromResponse(Map<String, Object?>? json) {
  if (!_success(json)) {
    return null;
  }
  final Object? data = json!['data'];
  if (data is! Map) {
    return null;
  }
  final String id = _text(data['application_id']);
  if (id.isEmpty) {
    return null;
  }
  return id;
}

bool applicationSubmitted(Map<String, Object?>? json) => _success(json);

/// One application from `GET /applications/{id}`.
CreditApplication? applicationFromDetail(Map<String, Object?>? json) {
  if (!_success(json)) {
    return null;
  }
  final Object? data = json!['data'];
  if (data is! Map) {
    return null;
  }
  return _application(data);
}

bool _success(Map<String, Object?>? json) {
  if (json == null) {
    return false;
  }
  final Object? status = json['status'];
  if (status is! String || status.trim().isEmpty) {
    return true;
  }
  return status.trim().toLowerCase() == 'success';
}

/// Reads `data` as the application list. Rows without an id are skipped.
List<CreditApplication> applicationsFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return const <CreditApplication>[];
  }
  final Object? rows = _rows(json);
  if (rows is! List) {
    return const <CreditApplication>[];
  }
  final List<CreditApplication> applications = <CreditApplication>[];
  for (final Object? row in rows) {
    final CreditApplication? application = _application(row);
    if (application != null) {
      applications.add(application);
    }
  }
  return applications;
}

Object? _rows(Map<String, Object?> json) {
  final Object? data = json['data'];
  if (data is List) {
    return data;
  }
  if (data is Map) {
    final Object? nested = data['applications'] ?? data['items'];
    if (nested is List) {
      return nested;
    }
  }
  final Object? top = json['applications'];
  if (top is List) {
    return top;
  }
  return data;
}

CreditApplication? _application(Object? row) {
  if (row is! Map) {
    return null;
  }
  final String id = _text(row['application_id']);
  if (id.isEmpty) {
    return null;
  }
  final String product = _text(row['loan_product_name']);
  final String type = _text(row['loan_type']);
  final String name = product.isNotEmpty ? product : type;
  final String amount = _grouped(
    _number(row['requested_amount'] ?? row['loan_amount']),
  );
  final String stage = _text(row['stage_label']);
  final String rawStatus = _text(row['status']);
  final _Status status = _status(
    rawStatus.isNotEmpty ? rawStatus : stage,
    successful: row['is_successful'] == true,
  );
  return CreditApplication(
    id: id,
    title: name.isEmpty ? '$amount ETB' : '$name · $amount ETB',
    subtitle: '',
    status: status.key,
    statusLabel: status.label,
    amount: amount,
    productName: name,
    loanProduct: _text(row['loan_product']),
    loanType: type,
    bank: _text(row['bank']),
    created: _text(row['creation']),
    purpose: _text(row['loan_reason']),
    currentStep: _step(row['current_step']),
  );
}

class _Status {
  const _Status(this.key, this.label);

  final String key;
  final String label;
}

_Status _status(String raw, {required bool successful}) {
  final String value = raw.toLowerCase();
  if (value.contains('repaid') || value.contains('closed')) {
    return const _Status('repaid', '');
  }
  if (successful || value.contains('approv')) {
    return const _Status('approved', '');
  }
  if (value.contains('review') || value == 'pending') {
    return const _Status('underReview', '');
  }
  final String label = raw.trim().isEmpty ? 'Submitted' : raw.trim();
  return _Status('open', label);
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

String _text(Object? value) {
  if (value is String) {
    return value.trim();
  }
  if (value is num) {
    return value.toString();
  }
  return '';
}

int _step(Object? value) {
  if (value is num) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value.trim()) ?? 0;
  }
  return 0;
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
