import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/features/profile/data/profile_api.dart';

void main() {
  test('profile uses the proxy and the account fields', () async {
    final _Script script = _Script();
    final ProfileApi api = ProfileApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final RemoteProfile? profile = profileFromResponse((await api.load()).json);

    expect(script.last!.method, 'GET');
    expect(script.last!.url.host, 'a2c-development.oanstaging.com');
    expect(script.last!.url.path, ApiEndpoints.proxyProfile);
    expect(profile?.fullName, 'Farmer');
    expect(profile?.gender, '');
    expect(profile?.language, 'en');
    expect(profile?.phone, '0999999999');
    expect(profile?.email, 'farmer@a2c.com');
    expect(profile?.image, '');
    expect(profile?.role, 'Farmer');
    expect(profile?.organization, 'OpenAgriNet');
    expect(profile?.employeeEmail, 'farmer@a2c.com');
    expect(profile?.email, 'farmer@a2c.com');
    expect(profile?.memberSince, 'September 2026');
  });

  test('password update patches the proxy', () async {
    final _PasswordScript script = _PasswordScript();
    final ProfileApi api = ProfileApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final result = await api.changePassword(
      currentPassword: 'farmer@1234',
      newPassword: 'farmer@1234',
    );

    expect(script.last!.method, 'PATCH');
    expect(script.last!.url.host, 'a2c-development.oanstaging.com');
    expect(script.last!.url.path, ApiEndpoints.proxyPassword);
    expect(jsonDecode(script.last!.body), <String, Object?>{
      'current_password': 'farmer@1234',
      'new_password': 'farmer@1234',
    });
    expect(result.ok, isTrue);
    expect(passwordChanged(result.json), isTrue);
    expect(
      passwordChangedMessage(result.json),
      'Password changed successfully.',
    );
  });

  test('dashboard fills the farmer profile fields', () async {
    final _DashboardScript script = _DashboardScript();
    final ProfileApi api = ProfileApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final FarmerDashboard? farmer = dashboardFromResponse(
      (await api.dashboard()).json,
    );

    expect(script.last!.method, 'GET');
    expect(script.last!.url.host, 'a2c-development.oanstaging.com');
    expect(script.last!.url.path, ApiEndpoints.proxyDashboard);
    expect(farmer?.farmerId, '88');
    expect(farmer?.landSize, '1.2, 0.2, 0.1');
    expect(
      farmer?.income,
      'Crop Production, Government/ NGO support, Livestock Production',
    );
    expect(farmer?.name, 'GIRMA TILAHUN BEKELE');
    expect(farmer?.place, 'Shiro Meda, Wereda 01, Addis Ababa');
  });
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

class _PasswordScript extends http.BaseClient {
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(_password)),
      200,
    );
  }
}

class _DashboardScript extends http.BaseClient {
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(_dashboard)),
      200,
    );
  }
}

const String _dashboard = '''
{
  "data": {
    "farmer_profile": {
      "farmer_id": "88",
      "farmland_size_hectares": "1.2, 0.2, 0.1",
      "first_name": "GIRMA",
      "kebele": "Shiro Meda",
      "last_name": "TILAHUN BEKELE",
      "region": "Addis Ababa",
      "source_of_income": "Crop Production, Government/ NGO support, Livestock Production",
      "woreda": "Wereda 01"
    }
  },
  "message": "Dashboard summary retrieved successfully",
  "status": "success"
}
''';

const String _password = '''
{
  "data": null,
  "message": "Password changed successfully.",
  "meta": {},
  "status": "success"
}
''';

const String _payload = '''
{
  "data": {
    "account_information": {
      "employee_id": "farmer@a2c.com",
      "member_since": "September 2026",
      "organization": "OpenAgriNet",
      "user_role": "Farmer"
    },
    "personal_information": {
      "email_address": "farmer@a2c.com",
      "full_name": "Farmer ",
      "gender": null,
      "language": "en",
      "phone_number": "0999999999",
      "user_image": null
    }
  },
  "message": "Success",
  "status": "success"
}
''';
