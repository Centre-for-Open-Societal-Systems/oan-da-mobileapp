import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/network/api_result.dart';
import 'package:open_agri_net/features/auth/data/auth_api.dart';

void main() {
  test('status codes map onto a single result', () {
    expect(apiStatusFor(200), ApiStatus.success);
    expect(apiStatusFor(201), ApiStatus.success);
    expect(apiStatusFor(204), ApiStatus.success);
    expect(apiStatusFor(400), ApiStatus.badRequest);
    expect(apiStatusFor(401), ApiStatus.unauthorized);
    expect(apiStatusFor(403), ApiStatus.forbidden);
    expect(apiStatusFor(404), ApiStatus.notFound);
    expect(apiStatusFor(409), ApiStatus.conflict);
    expect(apiStatusFor(422), ApiStatus.invalid);
    expect(apiStatusFor(429), ApiStatus.tooManyRequests);
    expect(apiStatusFor(500), ApiStatus.server);
    expect(apiStatusFor(503), ApiStatus.server);
    expect(apiStatusFor(418), ApiStatus.unexpected);
  });

  test('validation details and the session cookie are read', () {
    final ApiResult rejected = interpretResponse(
      statusCode: 400,
      body: jsonEncode(<String, Object>{
        'message': 'Validation failed',
        'details': <String, String>{
          'email': 'Invalid email address format',
          'password': 'String should have at least 8 characters',
        },
      }),
    );
    expect(rejected.ok, isFalse);
    expect(rejected.message, contains('Invalid email address format'));
    expect(rejected.message, contains('at least 8 characters'));

    final ApiResult signedIn = interpretResponse(
      statusCode: 200,
      body: jsonEncode(<String, String>{'access_token': 'token-1'}),
      headers: const <String, String>{
        'set-cookie': 'sid=farmer-session; Path=/',
      },
    );
    expect(signedIn.ok, isTrue);
    expect(signedIn.token, 'token-1');
    expect(signedIn.sessionId, 'farmer-session');

    final ApiResult portal = interpretResponse(
      statusCode: 200,
      body: '{"user":{"full_name":"Farmer"}}',
      headers: const <String, String>{
        'set-cookie':
            'auth_token=header.payload.signature; Path=/; HttpOnly, '
            'refresh_token=21c20b2c2b7ef300e35d70d09dc0b24434857ab4; Path=/',
      },
    );
    expect(portal.authToken, 'header.payload.signature');
    expect(portal.refreshToken, '21c20b2c2b7ef300e35d70d09dc0b24434857ab4');

    final ApiResult guest = interpretResponse(
      statusCode: 401,
      body: jsonEncode(<String, String>{
        'message': 'Incorrect email or password.',
      }),
      headers: const <String, String>{'set-cookie': 'sid=Guest; Path=/'},
    );
    expect(guest.status, ApiStatus.unauthorized);
    expect(guest.message, 'Incorrect email or password.');
    expect(guest.sessionId, isNull);
  });

  test('get post put patch and delete share one client', () async {
    final _Script script = _Script();
    final ApiClient client = ApiClient(
      client: script,
      baseUrl: 'https://example.test',
      credentials: _Creds(),
    );

    expect(
      (await client.get('/v1/items', query: <String, String>{'q': 'teff'})).ok,
      isTrue,
    );
    expect(script.last!.method, 'GET');
    expect(script.last!.url.queryParameters['q'], 'teff');
    expect(script.last!.headers['authorization'], 'Bearer saved-token');

    expect(
      (await client.post('/v1/items', body: <String, String>{'a': '1'})).ok,
      isTrue,
    );
    expect(script.last!.method, 'POST');
    expect(script.last!.body, '{"a":"1"}');

    expect(
      (await client.put('/v1/items/1', body: <String, String>{'a': '2'})).ok,
      isTrue,
    );
    expect(script.last!.method, 'PUT');

    expect(
      (await client.patch('/v1/items/1', body: <String, String>{'a': '3'})).ok,
      isTrue,
    );
    expect(script.last!.method, 'PATCH');

    expect((await client.delete('/v1/items/1')).ok, isTrue);
    expect(script.last!.method, 'DELETE');
    expect(script.last!.headers['authorization'], 'Bearer saved-token');

    await client.post(
      '/v1/auth/login',
      authenticated: false,
      body: <String, String>{},
    );
    expect(script.last!.headers.containsKey('authorization'), isFalse);

    await client.get(
      '/api/proxy/v1/consent/farmers',
      query: const <String, String>{'fayda_id': '56789'},
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
    expect(script.last!.headers['cookie'], contains('auth_token=jwt-token'));
    expect(script.last!.headers['authorization'], 'Bearer saved-token');

    await client.get(
      ApiEndpoints.daFarmers,
      query: const <String, String>{
        'search_text': 'FR-913731039093',
        'page': '1',
        'page_size': '20',
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
    expect(
      script.last!.headers['cookie'],
      'auth_token=jwt-token; refresh_token=rt; sid=farmer-session',
    );
    expect(script.last!.headers['authorization'], 'Bearer saved-token');
    expect(script.last!.headers.containsKey('content-type'), isFalse);
  });

  test('a dropped connection is an offline result', () async {
    final ApiClient client = ApiClient(
      client: _Script(throwOnSend: true),
      baseUrl: 'https://example.test',
    );
    final ApiResult result = await client.post(
      '/v1/auth/login',
      body: <String, String>{},
    );
    expect(result.status, ApiStatus.offline);
    expect(result.ok, isFalse);
  });

  test('register and login send the gateway fields', () async {
    final _Script script = _Script();
    final AuthApi api = AuthApi(
      ApiClient(client: script, baseUrl: 'https://example.test'),
    );

    await api.register(
      email: 'farmer@example.com',
      password: 'Farm#2026',
      fullName: 'Abebe Bikila Farmer',
      phone: '0911999888',
    );
    expect(script.last!.url.path, '/v1/auth/register');
    expect(jsonDecode(script.last!.body), <String, String>{
      'email': 'farmer@example.com',
      'password': 'Farm#2026',
      'full_name': 'Abebe Bikila Farmer',
      'phone_number': '+251911999888',
      'role': 'A2C Farmer',
    });

    await api.login(email: 'farmer@example.com', password: 'Farm#2026');
    expect(script.last!.url.path, '/v1/auth/login');
    expect(jsonDecode(script.last!.body), <String, String>{
      'usr': 'farmer@example.com',
      'pwd': 'Farm#2026',
    });
  });
}

class _Creds implements ApiCredentials {
  @override
  Future<String?> bearerToken() async => 'saved-token';

  @override
  Future<String?> csrfToken() async => null;

  @override
  Future<String?> sessionCookie() async =>
      'auth_token=jwt-token; refresh_token=rt; sid=farmer-session';

  @override
  Future<String?> portalCookie() async => null;
}

class _Script extends http.BaseClient {
  _Script({this.throwOnSend = false});

  final bool throwOnSend;
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (throwOnSend) {
      throw http.ClientException('offline');
    }
    last = request as http.Request;
    return http.StreamedResponse(Stream<List<int>>.value(utf8.encode('')), 204);
  }
}
