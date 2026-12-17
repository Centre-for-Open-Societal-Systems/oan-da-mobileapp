import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_repository.dart';
import 'package:open_agri_net/features/auth/data/auth_api.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';

void main() {
  test('register is saved on the phone when the network is down', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final _Script script = _Script();
    final AuthRepository repository = _repository(
      database,
      script,
      online: false,
    );

    final AuthAttempt attempt = await repository.register(
      email: 'Farmer@Test.com',
      password: 'Farm#2026',
      fullName: 'Abebe Bikila Farmer',
      phone: '0911999888',
    );

    expect(attempt.entered, isTrue);
    expect(attempt.localOnly, isTrue);
    expect(script.calls, 0);
    final LocalAccount? saved = await AccountStore(database).read();
    expect(saved?.email, 'farmer@test.com');
    expect(saved?.fullName, 'Abebe Bikila Farmer');
    expect(saved?.phone, '+251911999888');
    expect(saved?.pending, isTrue);
    expect(saved?.passwordHash, isNot('Farm#2026'));
    expect(
      saved?.passwordHash,
      hashFarmerPassword('Farmer@Test.com', 'Farm#2026'),
    );
  });

  test(
    'offline login uses the saved account and rejects an unknown one',
    () async {
      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      final _Script script = _Script();
      final AuthRepository repository = _repository(
        database,
        script,
        online: false,
      );
      await repository.register(
        email: 'farmer@test.com',
        password: 'Farm#2026',
        fullName: 'Abebe Bikila Farmer',
        phone: '911999888',
      );

      final AuthAttempt known = await repository.login(
        email: 'farmer@test.com',
        password: 'Farm#2026',
      );
      final AuthAttempt unknown = await repository.login(
        email: 'farmer@test.com',
        password: 'wrong',
      );

      expect(known.entered, isTrue);
      expect(known.localOnly, isTrue);
      expect(unknown.entered, isFalse);
      expect(unknown.block, AuthBlock.noSavedAccount);
      expect(script.calls, 0);
    },
  );

  test(
    'a rejected login stays on the form and keeps the saved account',
    () async {
      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      final _Script script = _Script(
        statusCode: 401,
        body: jsonEncode(<String, String>{
          'message': 'Incorrect email or password.',
        }),
      );
      final AuthRepository repository = _repository(
        database,
        script,
        online: true,
      );
      await AccountStore(database).save(
        LocalAccount(
          email: 'farmer@test.com',
          fullName: 'Abebe Bikila Farmer',
          phone: '+251911999888',
          passwordHash: hashFarmerPassword('farmer@test.com', 'Farm#2026'),
          pending: false,
        ),
      );

      final AuthAttempt attempt = await repository.login(
        email: 'farmer@test.com',
        password: 'Farm#2026',
      );

      expect(attempt.entered, isFalse);
      expect(attempt.message, 'Incorrect email or password.');
      expect((await AccountStore(database).read())?.token, isEmpty);
      expect(
        (await AccountStore(database).read())?.fullName,
        'Abebe Bikila Farmer',
      );
    },
  );

  test(
    'a successful login stores the token and session on the phone',
    () async {
      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      final _Script script = _Script(
        statusCode: 200,
        body: jsonEncode(<String, String>{
          'access_token': 'token-1',
          'full_name': 'Abebe Bikila Farmer',
        }),
        headers: const <String, String>{
          'set-cookie': 'sid=farmer-session; Path=/',
        },
      );
      final AuthRepository repository = _repository(
        database,
        script,
        online: true,
      );

      final AuthAttempt attempt = await repository.login(
        email: 'farmer@test.com',
        password: 'Farm#2026',
      );

      expect(attempt.entered, isTrue);
      expect(attempt.localOnly, isFalse);
      final LocalAccount? saved = await AccountStore(database).read();
      expect(saved?.token, 'token-1');
      expect(saved?.sessionId, 'farmer-session');
      expect(saved?.pending, isFalse);
      expect(saved?.fullName, 'Abebe Bikila Farmer');
      expect(await AccountStore(database).bearerToken(), 'token-1');
      expect(
        await AccountStore(database).sessionCookie(),
        'sid=farmer-session',
      );
      expect(await AccountStore(database).portalCookie(), isNull);
    },
  );

  test('portal login stores the website auth cookie', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final _PortalScript script = _PortalScript();
    final AuthRepository repository = AuthRepository(
      api: AuthApi(ApiClient(client: script, baseUrl: 'https://example.test')),
      accounts: AccountStore(database),
      connectivity: _Link(true),
    );

    final AuthAttempt attempt = await repository.login(
      email: 'farmer@a2c.com',
      password: 'Farm#2026',
    );

    expect(attempt.entered, isTrue);
    expect(script.portalBody['usr'], 'farmer@a2c.com');
    expect(script.portalBody['rememberMe'], isTrue);
    final LocalAccount? saved = await AccountStore(database).read();
    expect(saved?.authToken, 'header.payload.signature');
    expect(saved?.refreshToken, '21c20b2c2b7ef300e35d70d09dc0b24434857ab4');
    expect(await AccountStore(database).sessionCookie(), 'sid=farmer-session');
    final String? portalCookie = await AccountStore(database).portalCookie();
    expect(portalCookie, contains('auth_token=header.payload.signature'));
    expect(
      portalCookie,
      contains('refresh_token=21c20b2c2b7ef300e35d70d09dc0b24434857ab4'),
    );
    expect(portalCookie, contains('session_remember=1'));
    expect(portalCookie, contains('session_activity='));
  });

  test(
    'a pending offline account is registered on the next online sign-in',
    () async {
      final AppDatabase database = AppDatabase.memory();
      addTearDown(database.close);
      final _ByPath script = _ByPath();
      final AuthRepository repository = AuthRepository(
        api: AuthApi(
          ApiClient(client: script, baseUrl: 'https://example.test'),
        ),
        accounts: AccountStore(database),
        connectivity: _Link(true),
      );
      await AccountStore(database).save(
        LocalAccount(
          email: 'farmer@test.com',
          fullName: 'Abebe Bikila Farmer',
          phone: '+251911999888',
          passwordHash: hashFarmerPassword('farmer@test.com', 'Farm#2026'),
        ),
      );

      final AuthAttempt attempt = await repository.login(
        email: 'farmer@test.com',
        password: 'Farm#2026',
      );

      expect(script.calls, 3);
      expect(attempt.entered, isTrue);
      expect(attempt.localOnly, isFalse);
      expect((await AccountStore(database).read())?.token, 'token-2');
      expect((await AccountStore(database).read())?.pending, isFalse);
    },
  );

  test('a server failure still opens the saved account', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final _Script script = _Script(statusCode: 503, body: '');
    final AuthRepository repository = _repository(
      database,
      script,
      online: true,
    );

    final AuthAttempt attempt = await repository.register(
      email: 'farmer@test.com',
      password: 'Farm#2026',
      fullName: 'Abebe Bikila Farmer',
      phone: '+251911999888',
    );

    expect(script.calls, 1);
    expect(attempt.entered, isTrue);
    expect(attempt.localOnly, isTrue);
    expect((await AccountStore(database).read())?.pending, isTrue);
  });
}

AuthRepository _repository(
  AppDatabase database,
  _Script script, {
  required bool online,
}) {
  return AuthRepository(
    api: AuthApi(ApiClient(client: script, baseUrl: 'https://example.test')),
    accounts: AccountStore(database),
    connectivity: _Link(online),
  );
}

class _Link implements ConnectivityPort {
  _Link(this.online);

  final bool online;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _ByPath extends http.BaseClient {
  int calls = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    calls += 1;
    if (request.url.path.endsWith('/login')) {
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(
            jsonEncode(<String, String>{
              'message': 'Incorrect email or password.',
            }),
          ),
        ),
        401,
      );
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(jsonEncode(<String, String>{'access_token': 'token-2'})),
      ),
      201,
      headers: const <String, String>{
        'set-cookie': 'sid=farmer-session; Path=/',
      },
    );
  }
}

class _PortalScript extends http.BaseClient {
  Map<String, Object?> portalBody = <String, Object?>{};

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    if (sent.url.path == '/api/auth/login') {
      portalBody = jsonDecode(sent.body) as Map<String, Object?>;
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode('{"user":{"full_name":"Farmer"}}')),
        200,
        headers: const <String, String>{
          'set-cookie':
              'auth_token=header.payload.signature; Path=/; HttpOnly, '
              'refresh_token=21c20b2c2b7ef300e35d70d09dc0b24434857ab4; Path=/',
        },
      );
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, String>{
            'access_token': 'token-1',
            'full_name': 'Abebe Bikila Farmer',
          }),
        ),
      ),
      200,
      headers: const <String, String>{
        'set-cookie': 'sid=farmer-session; Path=/',
      },
    );
  }
}

class _Script extends http.BaseClient {
  _Script({
    this.statusCode = 204,
    this.body = '',
    this.headers = const <String, String>{},
  });

  final int statusCode;
  final String body;
  final Map<String, String> headers;
  int calls = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    calls += 1;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      statusCode,
      headers: headers,
    );
  }
}
