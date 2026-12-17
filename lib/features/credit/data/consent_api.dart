import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';

/// Farmer lookup and consent OTP on the consent proxy.
class ConsentApi {
  const ConsentApi(this.client);

  final ApiClient client;

  Future<ApiResult> findFarmer(String faydaId) {
    return client.get(
      ApiEndpoints.consentFarmers,
      query: <String, String>{'fayda_id': faydaId},
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> sendOtp(String faydaId) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.consentOtp,
      body: <String, String>{'fayda_id': faydaId},
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> verifyOtp({
    required String consentRequest,
    required String otpCode,
  }) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.consentOtpVerify,
      body: <String, String>{
        'consent_request': consentRequest,
        'otp_code': otpCode,
      },
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> reasons() {
    return client.get(
      ApiEndpoints.consentReasons,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> allowedFields() {
    return client.get(
      ApiEndpoints.consentAllowedFields,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> refreshSession() {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.authRefresh,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> submitConsent({
    required String consentRequest,
    required String consentType,
    required int consentReasonId,
    required int validityMonths,
    required String filename,
    required String fileBase64,
    required List<int> allowedFieldIds,
  }) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.consentRequests,
      body: <String, Object?>{
        'consent_request': consentRequest,
        'consent_type': consentType,
        'consent_reason_id': consentReasonId,
        'validity_months': validityMonths,
        'consent_form_filename': filename,
        'consent_form_base64': fileBase64,
        'allowed_data_field_ids': allowedFieldIds,
      },
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }
}

class ConsentFarmer {
  const ConsentFarmer({
    required this.id,
    required this.name,
    required this.phone,
    this.image = '',
  });

  final String id;
  final String name;
  final String phone;

  /// Data URL or remote address from `profile_image_url`. Empty when absent.
  final String image;
}

class ConsentOtpChallenge {
  const ConsentOtpChallenge({
    required this.consentRequest,
    required this.maskedPhone,
    required this.transactionId,
  });

  final String consentRequest;
  final String maskedPhone;
  final String transactionId;
}

/// Farmer from `data.farmer`, including `profile_image_url` when present.
ConsentFarmer? farmerFromConsent(Map<String, Object?>? json) {
  if (!_accepted(json)) {
    return null;
  }
  final Object? data = json!['data'];
  if (data is! Map) {
    return null;
  }
  final Object? farmer = data['farmer'];
  if (farmer is! Map) {
    return null;
  }
  final String name = _text(farmer['name']);
  if (name.isEmpty) {
    return null;
  }
  return ConsentFarmer(
    id: _text(farmer['id']),
    name: name,
    phone: _text(farmer['phone']),
    image: _text(farmer['profile_image_url']),
  );
}

ConsentOtpChallenge? otpChallengeFromConsent(Map<String, Object?>? json) {
  if (!_accepted(json)) {
    return null;
  }
  final Object? data = json!['data'];
  if (data is! Map) {
    return null;
  }
  final String consentRequest = _text(data['consent_request']);
  if (consentRequest.isEmpty) {
    return null;
  }
  return ConsentOtpChallenge(
    consentRequest: consentRequest,
    maskedPhone: _text(data['masked_phone']),
    transactionId: _text(data['transaction_id']),
  );
}

class ConsentReason {
  const ConsentReason({
    required this.id,
    required this.name,
    required this.description,
  });

  final int id;
  final String name;
  final String description;
}

class ConsentField {
  const ConsentField({
    required this.id,
    required this.code,
    required this.name,
  });

  final int id;
  final String code;
  final String name;
}

List<ConsentReason> reasonsFromConsent(Map<String, Object?>? json) {
  return <ConsentReason>[
    for (final Object? row in _rows(json))
      if (_reason(row) case final ConsentReason reason) reason,
  ];
}

List<ConsentField> fieldsFromConsent(Map<String, Object?>? json) {
  return <ConsentField>[
    for (final Object? row in _rows(json))
      if (_field(row) case final ConsentField field) field,
  ];
}

bool consentSubmitted(Map<String, Object?>? json) {
  if (!_accepted(json)) {
    return false;
  }
  final Object? data = json!['data'];
  if (data is! Map) {
    return false;
  }
  final String status = _text(data['status']).toLowerCase();
  return status.contains('approv') || _text(data['consent_receipt']).isNotEmpty;
}

int consentValidityMonths(String durationId) {
  return switch (durationId) {
    'month2' => 2,
    'month6' => 6,
    'year1' => 12,
    _ => 1,
  };
}

List<Object?> _rows(Map<String, Object?>? json) {
  if (!_accepted(json)) {
    return const <Object?>[];
  }
  final Object? data = json!['data'];
  if (data is List) {
    return data;
  }
  return const <Object?>[];
}

ConsentReason? _reason(Object? row) {
  if (row is! Map) {
    return null;
  }
  final int? id = _int(row['id']);
  final String name = _text(row['name']);
  if (id == null || name.isEmpty) {
    return null;
  }
  return ConsentReason(
    id: id,
    name: name,
    description: _text(row['description']),
  );
}

ConsentField? _field(Object? row) {
  if (row is! Map) {
    return null;
  }
  final int? id = _int(row['id']);
  final String name = _text(row['name']);
  if (id == null || name.isEmpty) {
    return null;
  }
  return ConsentField(id: id, code: _text(row['code']), name: name);
}

int? _int(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value.trim());
  }
  return null;
}

bool otpVerified(Map<String, Object?>? json) {
  if (!_accepted(json)) {
    return false;
  }
  final Object? data = json!['data'];
  if (data is! Map) {
    return false;
  }
  return _text(data['status']).toLowerCase().contains('verified');
}

bool _accepted(Map<String, Object?>? json) {
  if (json == null) {
    return false;
  }
  final Object? status = json['status'];
  if (status is! String || status.trim().isEmpty) {
    return true;
  }
  return status.trim().toLowerCase() == 'success';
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
