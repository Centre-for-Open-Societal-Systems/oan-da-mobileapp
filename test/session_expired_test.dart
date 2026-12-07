import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/features/auth/presentation/session_expired_dialog.dart';

void main() {
  testWidgets('session expired dialog offers a primary sign-in button', (
    WidgetTester tester,
  ) async {
    var signedIn = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SessionExpiredDialog(onSignIn: () => signedIn = true),
      ),
    );

    expect(find.text('Session expired'), findsOneWidget);
    expect(
      find.text('Your session has expired. Please sign in again to continue.'),
      findsOneWidget,
    );
    final FilledButton button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Sign in again'),
    );
    expect(
      button.style?.backgroundColor?.resolve(<WidgetState>{}),
      AppColors.primary,
    );

    await tester.tap(find.text('Sign in again'));
    expect(signedIn, isTrue);
  });
}
