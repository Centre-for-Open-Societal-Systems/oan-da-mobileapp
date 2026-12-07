import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/app/app.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/widgets/app_button.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/application/auth_repository.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/onboarding/presentation/onboarding_page.dart';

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
      LocalAccount(email: email, fullName: '', phone: '', passwordHash: 'test'),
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
  testWidgets('create account registers and opens home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await _pump(tester, database);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('CBE'), findsOneWidget);
    expect(find.text('OIB'), findsOneWidget);

    await tester.tap(find.text('Register account'));
    await tester.pump();
    expect(find.text('Create Account'), findsWidgets);
    expect(
      find.text('Register as a farmer to apply for loans.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Farmer Test');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'farmer_test@gmail.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '0911223344');
    await tester.enterText(find.byType(TextFormField).at(3), 'Farm#2026');
    await tester.enterText(find.byType(TextFormField).at(4), 'Farm#2026');
    await tester.pump();
    expect(find.text('· At least 8 characters'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Create Account'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Farmer Test'), findsOneWidget);
  });

  testWidgets('logout and delete use the amber action color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              AppButton.warning(label: 'Log Out', onPressed: () {}),
              AppButton.warningFilled(
                label: 'Delete Account',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    final List<FilledButton> buttons = tester
        .widgetList<FilledButton>(find.byType(FilledButton))
        .toList();
    expect(
      buttons[0].style?.foregroundColor?.resolve(<WidgetState>{}),
      AppColors.warningAction,
    );
    expect(
      buttons[1].style?.backgroundColor?.resolve(<WidgetState>{}),
      AppColors.warningAction,
    );
    expect(
      buttons[1].style?.foregroundColor?.resolve(<WidgetState>{}),
      AppColors.onFilled,
    );
  });

  testWidgets('onboarding uses the intro spacing and opens home', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await _pump(tester, database);

    expect(find.text('Welcome to OpenAgriNet'), findsOneWidget);
    expect(find.text('Your digital farming companion'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    expect(
      tester.getSize(find.byKey(OnboardingPage.iconKey)),
      const Size(OnboardingPage.iconSize, OnboardingPage.iconSize),
    );

    final Text title = tester.widget<Text>(find.text('Welcome to OpenAgriNet'));
    expect(title.style!.fontSize, 22);
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(title.textAlign, TextAlign.center);

    final Text body = tester.widget<Text>(
      find.text('Your digital farming companion'),
    );
    expect(body.style!.fontSize, 13);
    expect(body.style!.fontWeight, FontWeight.w400);

    _expectGap(
      tester,
      find.byKey(OnboardingPage.iconKey),
      find.text('Welcome to OpenAgriNet'),
      OnboardingPage.afterIcon,
    );
    _expectGap(
      tester,
      find.text('Welcome to OpenAgriNet'),
      find.text('Your digital farming companion'),
      OnboardingPage.afterTitle,
    );
    _expectGap(
      tester,
      find.text('Your digital farming companion'),
      find.byKey(OnboardingPage.pagerKey),
      OnboardingPage.afterBody,
    );

    await tester.tap(find.widgetWithText(AppButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('Weather & market prices'), findsOneWidget);
    expect(
      find.text('Live 7-day forecasts and daily NMIS crop prices'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(AppButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('Credit & grievances'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('You control your data'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Next'), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, 'Get Started'));
    await tester.pump();
    expect(find.text('Welcome back !'), findsOneWidget);
    expect(find.text('Welcome to OpenAgriNet'), findsNothing);

    await _signIn(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await _pump(tester, database, settle: false);
    expect(find.text('Tadesse Alemu'), findsOneWidget);
    expect(find.text('Welcome to OpenAgriNet'), findsNothing);
  });

  testWidgets('skip leaves the intro and stays on home', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await _pump(tester, database);
    await tester.tap(find.text('Skip'));
    await tester.pump();

    expect(find.text('Welcome back !'), findsOneWidget);
    expect(find.text('Welcome to OpenAgriNet'), findsNothing);
    await _signIn(tester);
  });

  testWidgets('sign in and sign up use the language pill', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await _pump(tester, database);
    await tester.tap(find.text('Skip'));
    await tester.pump();

    expect(find.text('English'), findsOneWidget);
    expect(find.text('አማርኛ'), findsOneWidget);
    expect(find.text('Afaan Oromo'), findsOneWidget);

    await tester.tap(find.text('አማርኛ'));
    await tester.pump();
    expect(find.text('እንኳን በደህና ተመለሱ !'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pump();
    expect(find.text('Welcome back !'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Register account'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Register account'));
    await tester.pump();
    expect(find.text('Create Account'), findsWidgets);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('አማርኛ'), findsOneWidget);
    expect(find.text('Afaan Oromo'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  AppDatabase database, {
  bool settle = true,
}) async {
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
  if (settle) {
    await tester.pumpAndSettle();
    return;
  }
  await tester.pump();
  await tester.pump();
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'you@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'secret');
  await tester.tap(find.widgetWithText(AppButton, 'Continue to Sign In'));
  await tester.pump();
  expect(find.text('Tadesse Alemu'), findsOneWidget);
}

void _expectGap(WidgetTester tester, Finder above, Finder below, double gap) {
  final double delta = tester.getRect(below).top - tester.getRect(above).bottom;
  expect(delta, closeTo(gap, 0.5));
}
