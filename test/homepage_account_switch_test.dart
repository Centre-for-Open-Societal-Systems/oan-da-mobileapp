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
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/auth/presentation/sign_in_landing_page.dart';
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/features/onboarding/application/onboarding_status.dart';
import 'package:open_agri_net/features/profile/presentation/profile_page.dart';
import 'package:open_agri_net/features/settings/presentation/settings_page.dart';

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

/// Saves the signed-in development agent the same way a successful login does.
class _AccountAuth implements AuthGateway {
  _AccountAuth(this.accountsOf);

  final AccountStore Function() accountsOf;

  static const String secondEmail = 'tigist.da@example.com';
  static const String firstName = 'Abebe Kebede';
  static const String secondName = 'Tigist Bekele Alemu';

  @override
  Future<AuthAttempt> login({required String email, required String password}) {
    return agentLogin(email: email, password: password);
  }

  @override
  Future<AuthAttempt> agentLogin({
    required String email,
    required String password,
  }) async {
    final String trimmed = email.trim().toLowerCase();
    final LocalAccount account = LocalAccount(
      email: trimmed,
      fullName: secondName,
      phone: '',
      passwordHash: hashFarmerPassword(trimmed, password),
      role: 'Development Agent',
      token: 'session-b',
      pending: false,
    );
    await accountsOf().save(account);
    return AuthAttempt.enter(account, localOnly: false);
  }

  @override
  Future<AuthAttempt> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) {
    return agentLogin(email: email, password: password);
  }
}

void main() {
  testWidgets('homepage shows the newly signed-in account name', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await database.writeSetting(OnboardingNotifier.storageKey, 'true');
    await AccountStore(database).save(
      LocalAccount(
        email: 'abebe.da@example.com',
        fullName: _AccountAuth.firstName,
        phone: '',
        passwordHash: hashFarmerPassword('abebe.da@example.com', 'secret'),
        role: 'Development Agent',
        token: 'session-a',
        pending: false,
      ),
    );

    late final ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
          authGatewayProvider.overrideWithValue(
            _AccountAuth(() => container.read(accountStoreProvider)),
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(OpenAgriApp)),
    );

    expect(find.text(_AccountAuth.firstName), findsOneWidget);
    expect(find.text(_AccountAuth.secondName), findsNothing);
    expect(find.byKey(const Key('home-arti-logo')), findsOneWidget);
    expect(
      container.read(daHomeProvider).value?.agentName,
      _AccountAuth.firstName,
    );

    await _logOut(tester);
    await _signIn(tester, _AccountAuth.secondEmail);

    expect(
      container.read(daHomeProvider).value?.agentName,
      _AccountAuth.secondName,
    );
    expect(find.text(_AccountAuth.secondName), findsOneWidget);
    expect(find.text(_AccountAuth.firstName), findsNothing);
    expect(find.byType(OpenAgriApp), findsOneWidget);
  });

  testWidgets('homepage ignores a stale DA home name in the same session', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await database.writeSetting(OnboardingNotifier.storageKey, 'true');
    await AccountStore(database).save(
      LocalAccount(
        email: 'lami.da@example.com',
        fullName: 'Lami Kuma',
        phone: '',
        passwordHash: hashFarmerPassword('lami.da@example.com', 'secret'),
        role: 'Development Agent',
        token: 'session-a',
        pending: false,
      ),
    );

    late final ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          remoteSyncClientProvider.overrideWithValue(_UnusedRemote()),
          syncSchedulerProvider.overrideWithValue(_IdleScheduler()),
          daHomeProvider.overrideWith(_StaleHome.new),
          authGatewayProvider.overrideWithValue(
            _AccountAuth(() => container.read(accountStoreProvider)),
          ),
        ],
        child: const OpenAgriApp(),
      ),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(OpenAgriApp)),
    );

    expect(find.text('Lami Kuma'), findsOneWidget);

    await _logOut(tester);
    await _signIn(tester, _AccountAuth.secondEmail);

    expect(container.read(daHomeProvider).value?.agentName, 'Lami Kuma');
    expect(find.text(_AccountAuth.secondName), findsOneWidget);
    expect(find.text('Lami Kuma'), findsNothing);
    expect(find.byType(OpenAgriApp), findsOneWidget);
  });
}

class _StaleHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async {
    ref.keepAlive();
    return const DaHomeSnapshot(
      agentName: 'Lami Kuma',
      roleLabel: 'Development Agent',
    );
  }
}

Future<void> _signIn(WidgetTester tester, String email) async {
  await tester.tap(find.byKey(SignInLandingPage.signInButtonKey));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), 'secret');
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
}

Future<void> _logOut(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Profile'));
  await tester.pumpAndSettle();
  expect(find.byType(FarmerProfilePage), findsOneWidget);
  await tester.scrollUntilVisible(
    find.text('Settings'),
    200,
    scrollable: find
        .descendant(
          of: find.byType(FarmerProfilePage),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsPage), findsOneWidget);
  await tester.scrollUntilVisible(
    find.text('Log Out'),
    200,
    scrollable: find
        .descendant(
          of: find.byType(SettingsPage),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.tap(find.text('Log Out'));
  await tester.pumpAndSettle();
  expect(find.text('Log out?'), findsOneWidget);
  await tester.tap(find.text('Log Out').last);
  await tester.pumpAndSettle();
  expect(find.byType(SignInLandingPage), findsOneWidget);
}
