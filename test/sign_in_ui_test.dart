import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/application/auth_repository.dart';
import 'package:open_agri_net/features/auth/application/farmer_session.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/auth/presentation/sign_in_landing_page.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _UnusedRemote implements RemoteSyncClient {
  @override
  bool get isConfigured => false;

  @override
  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch) async {
    return null;
  }
}

class _IdleScheduler implements SyncScheduler {
  @override
  Future<void> enqueue() async {}
}

class _AllowAuth implements AuthGateway {
  @override
  Future<AuthAttempt> login({
    required String email,
    required String password,
  }) async {
    return AuthAttempt.enter(
      LocalAccount(
        email: email,
        fullName: 'Tadesse Alemu',
        phone: '',
        passwordHash: 'test',
      ),
      localOnly: true,
    );
  }

  @override
  Future<AuthAttempt> agentLogin({
    required String email,
    required String password,
  }) {
    return login(email: email, password: password);
  }

  @override
  Future<AuthAttempt> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    return AuthAttempt.enter(
      LocalAccount(
        email: email,
        fullName: fullName,
        phone: phone,
        passwordHash: 'test',
      ),
      localOnly: true,
    );
  }
}

void main() {
  testWidgets('landing shows ministry branding and opens the form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await _pumpSignedOut(tester, database);

    expect(find.text('MINISTRY OF AGRICULTURE'), findsOneWidget);
    expect(
      find.text('Federal Democratic Republic of Ethiopia'),
      findsOneWidget,
    );
    expect(find.textContaining('Every plot'), findsOneWidget);
    expect(find.text('OpenAgriNet — Development Agent Portal'), findsOneWidget);
    expect(find.text('Official Government Secure Portal'), findsOneWidget);

    await tester.tap(find.byKey(SignInLandingPage.signInButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('ETHIOPIA AGENT PORTAL'), findsOneWidget);
    expect(find.text('OpenAgriNet'), findsWidgets);
    expect(find.text('Sign in to your account'), findsOneWidget);
    expect(
      find.text('Enter your credentials to access the DA portal.'),
      findsOneWidget,
    );
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);
    expect(find.text('Contact your administrator.'), findsOneWidget);
    expect(find.text('Ministry of Agriculture — Ethiopia'), findsOneWidget);
  });

  testWidgets('form signs in with existing auth behavior', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await _pumpSignedOut(tester, database);

    await tester.tap(find.byKey(SignInLandingPage.signInButtonKey));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'agent@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Tadesse Alemu'), findsOneWidget);
  });

  testWidgets('contact administrator opens guidance', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await _pumpSignedOut(tester, database);

    await tester.tap(find.byKey(SignInLandingPage.signInButtonKey));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Contact your administrator.'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Contact your administrator.'));
    await tester.pumpAndSettle();

    expect(find.text('Request Portal Access'), findsOneWidget);
    expect(find.textContaining('Full name'), findsOneWidget);
    expect(find.textContaining('Woreda / office'), findsOneWidget);
    expect(find.text('Send request'), findsOneWidget);
  });

  testWidgets('forgot password opens the reset screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await _pumpSignedOut(tester, database);

    await tester.tap(find.byKey(SignInLandingPage.signInButtonKey));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Forgot password?'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(
      find.text("Enter your username and we'll send you a one-time code."),
      findsOneWidget,
    );
    expect(find.textContaining('Username'), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);
  });
}

Future<void> _pumpSignedOut(WidgetTester tester, AppDatabase database) async {
  await database.writeSetting(OnboardingNotifier.storageKey, 'true');
  await database.writeSetting(FarmerSessionNotifier.storageKey, 'out');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(_Offline()),
        remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
        syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
        authGatewayProvider.overrideWithValue(_AllowAuth()),
      ],
      child: const OpenAgriApp(),
    ),
  );
  await tester.pumpAndSettle();
}
