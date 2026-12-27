import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/password_api.dart';
import 'package:open_agri_net/features/auth/presentation/account_access_dialogs.dart';
import 'package:open_agri_net/features/settings/presentation/change_password_page.dart';

void main() {
  test('password change asks for a code, then confirms it', () async {
    final _PasswordScript script = _PasswordScript();
    final PasswordApi api = PasswordApi(
      ApiClient(client: script, baseUrl: 'https://example.test'),
    );

    final change = await api.requestChange(
      oldPassword: 'Pass1234',
      newPassword: 'password',
    );
    expect(script.last!.method, 'POST');
    expect(script.last!.url.host, 'da-services.qa.oanstaging.com');
    expect(script.last!.url.path, '/v1/da-services/password/change');
    expect(jsonDecode(script.last!.body), <String, Object?>{
      'old_password': 'Pass1234',
      'new_password': 'password',
    });
    expect(passwordDestination(change.json), '+251911****63');

    script.body = <String, Object?>{
      'status': 'success',
      'message': 'Password changed',
    };
    final verified = await api.verifyChange('123456');
    expect(script.last!.url.path, '/v1/da-services/password/change/verify');
    expect(jsonDecode(script.last!.body), <String, Object?>{'otp': '123456'});
    expect(verified.ok, isTrue);
  });

  test('forgot password posts the username, then the new password', () async {
    final _PasswordScript script = _PasswordScript()
      ..body = <String, Object?>{
        'status': 'success',
        'message': 'OTP sent to +251936****91.',
        'data': <String, Object?>{'destination': '+251936****91'},
      };
    final PasswordApi api = PasswordApi(
      ApiClient(client: script, baseUrl: 'https://example.test'),
    );

    final forgot = await api.requestForgot('da_nnwo@yopmail.com');
    expect(script.last!.method, 'POST');
    expect(script.last!.url.path, '/v1/da-services/password/forgot');
    expect(jsonDecode(script.last!.body), <String, Object?>{
      'username': 'da_nnwo@yopmail.com',
    });
    expect(passwordDestination(forgot.json), '+251936****91');

    script.body = <String, Object?>{
      'data': null,
      'message': 'Password updated. Sign in with your new password.',
      'meta': <String, Object?>{'api_version': 'v1'},
      'status': 'success',
    };
    final reset = await api.verifyForgot(
      username: 'da_nnwo@yopmail.com',
      otp: '654321',
      newPassword: 'password',
    );
    expect(script.last!.method, 'POST');
    expect(script.last!.url.path, '/v1/da-services/password/verify');
    expect(jsonDecode(script.last!.body), <String, Object?>{
      'username': 'da_nnwo@yopmail.com',
      'otp': '654321',
      'new_password': 'password',
    });
    expect(reset.ok, isTrue);
    expect(passwordSucceeded(reset.json), isTrue);
    expect(reset.json?['data'], isNull);
  });

  testWidgets('change password sends a code before asking for it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final _PasswordScript script = _PasswordScript();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(client: script, baseUrl: 'https://example.test'),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChangePasswordPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Enter your current password and choose a new one.'),
      findsOneWidget,
    );
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('ONE-TIME CODE'), findsNothing);

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Pass1234');
    await tester.enterText(fields.at(1), 'password');
    await tester.enterText(fields.at(2), 'password');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    expect(script.last!.url.path, '/v1/da-services/password/change');
    expect(
      find.text('Enter the 6-digit code we sent to your phone.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'A code has been sent to +251911****63, your registered phone number.',
      ),
      findsOneWidget,
    );
    expect(find.text('ONE-TIME CODE'), findsOneWidget);
    expect(find.text('Change password'), findsWidgets);
    expect(find.textContaining('Resend code in'), findsOneWidget);
  });

  testWidgets('forgot password moves to the code and new password', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final _PasswordScript script = _PasswordScript()
      ..body = <String, Object?>{
        'status': 'success',
        'message': 'OTP sent to +251936****91.',
        'data': <String, Object?>{'destination': '+251936****91'},
      };
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(client: script, baseUrl: 'https://example.test'),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ForgotPasswordDialog()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'da_nnwo@yopmail.com');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    expect(script.last!.url.path, '/v1/da-services/password/forgot');
    expect(
      find.text('Enter the 6-digit code we sent and choose a new password.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'If an account exists for da_nnwo@yopmail.com, a code has been sent to its registered phone number.',
      ),
      findsOneWidget,
    );
    expect(find.text('Reset password'), findsOneWidget);
  });
}

class _PasswordScript extends http.BaseClient {
  http.Request? last;
  Map<String, Object?> body = <String, Object?>{
    'status': 'success',
    'message': 'OTP sent to +251911****63.',
    'data': <String, Object?>{'destination': '+251911****63'},
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}
