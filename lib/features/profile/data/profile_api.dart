import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';

/// Farmer profile from the consent proxy.
class ProfileApi {
  const ProfileApi(this.client);

  final ApiClient client;

  Future<ApiResult> load() {
    return client.get(
      ApiEndpoints.proxyProfile,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> dashboard() {
    return client.get(
      ApiEndpoints.proxyDashboard,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> refresh() {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.authRefresh,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return client.send(
      method: 'PATCH',
      path: ApiEndpoints.proxyPassword,
      body: <String, String>{
        'current_password': currentPassword,
        'new_password': newPassword,
      },
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }
}

/// `status: success` from the password update. `data` may be null.
bool passwordChanged(Map<String, Object?>? json) {
  if (json == null) {
    return false;
  }
  final Object? status = json['status'];
  return status is String && status.trim().toLowerCase() == 'success';
}

String? passwordChangedMessage(Map<String, Object?>? json) {
  if (json == null) {
    return null;
  }
  final Object? message = json['message'];
  if (message is! String) {
    return null;
  }
  final String trimmed = message.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

class FarmerDashboard {
  const FarmerDashboard({
    this.farmerId = '',
    this.landSize = '',
    this.income = '',
    this.firstName = '',
    this.lastName = '',
    this.kebele = '',
    this.woreda = '',
    this.region = '',
  });

  final String farmerId;
  final String landSize;
  final String income;
  final String firstName;
  final String lastName;
  final String kebele;
  final String woreda;
  final String region;

  String get name {
    return <String>[
      firstName,
      lastName,
    ].where((String part) => part.isNotEmpty).join(' ');
  }

  String get place {
    return <String>[
      kebele,
      woreda,
      region,
    ].where((String part) => part.isNotEmpty).join(', ');
  }
}

/// `data.farmer_profile` from the dashboard summary.
FarmerDashboard? dashboardFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return null;
  }
  final Object? status = json['status'];
  if (status is String &&
      status.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'success') {
    return null;
  }
  final Map<String, Object?>? data = _map(json['data']);
  if (data == null) {
    return null;
  }
  final Map<String, Object?>? farmer =
      _map(data['farmer_profile']) ?? _map(data['farmerProfile']);
  if (farmer == null) {
    return null;
  }
  return FarmerDashboard(
    farmerId: _first(farmer, const <String>['farmer_id', 'farmerId']),
    landSize: _joined(farmer['farmland_size_hectares']).isNotEmpty
        ? _joined(farmer['farmland_size_hectares'])
        : _joined(farmer['farmlandSizeHectares']),
    income: _first(farmer, const <String>[
      'source_of_income',
      'sourceOfIncome',
    ]),
    firstName: _first(farmer, const <String>['first_name', 'firstName']),
    lastName: _first(farmer, const <String>['last_name', 'lastName']),
    kebele: _first(farmer, const <String>['kebele']),
    woreda: _first(farmer, const <String>['woreda']),
    region: _first(farmer, const <String>['region']),
  );
}

class RemoteProfile {
  const RemoteProfile({
    this.fullName = '',
    this.gender = '',
    this.language = '',
    this.phone = '',
    this.email = '',
    this.image = '',
    this.role = '',
    this.organization = '',
    this.employeeEmail = '',
    this.memberSince = '',
  });

  final String fullName;
  final String gender;
  final String language;
  final String phone;
  final String email;
  final String image;
  final String role;
  final String organization;
  final String employeeEmail;
  final String memberSince;
}

/// `data.personal_information` and `data.account_information`.
RemoteProfile? profileFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return null;
  }
  final Object? status = json['status'];
  if (status is String &&
      status.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'success') {
    return null;
  }
  final Map<String, Object?>? data = _map(json['data']);
  if (data == null) {
    return null;
  }
  final Map<String, Object?> personal =
      _map(data['personal_information']) ??
      _map(data['personalInformation']) ??
      data;
  final Map<String, Object?> account =
      _map(data['account_information']) ??
      _map(data['accountInformation']) ??
      const <String, Object?>{};
  return RemoteProfile(
    fullName: _first(personal, const <String>['full_name', 'fullName', 'name']),
    gender: _first(personal, const <String>['gender']),
    language: _first(personal, const <String>['language']),
    phone: _first(personal, const <String>['phone_number', 'phone', 'mobile']),
    email: _first(personal, const <String>['email_address', 'email']),
    image: _first(personal, const <String>['user_image', 'userImage']),
    role: _first(account, const <String>['user_role', 'userRole', 'role']),
    organization: _first(account, const <String>['organization']),
    employeeEmail: _first(account, const <String>[
      'employee_id',
      'employee_email',
      'email',
    ]),
    memberSince: _first(account, const <String>['member_since', 'memberSince']),
  );
}

Map<String, Object?>? _map(Object? value) {
  if (value is! Map) {
    return null;
  }
  return <String, Object?>{
    for (final MapEntry<Object?, Object?> entry in value.entries)
      entry.key.toString(): entry.value,
  };
}

String _first(Map<String, Object?> section, List<String> keys) {
  for (final String key in keys) {
    final String text = _text(section[key]);
    if (text.isNotEmpty) {
      return text;
    }
  }
  return '';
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

String _joined(Object? value) {
  if (value is List) {
    return value.map(_text).where((String part) => part.isNotEmpty).join(', ');
  }
  return _text(value);
}
