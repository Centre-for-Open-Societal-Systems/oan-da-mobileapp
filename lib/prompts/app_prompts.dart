import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../settings/app_preferences.dart';
import '../theme/app_colors.dart';
import '../widgets/prompt_screen.dart';

/// Opens the shared [PromptScreen] for each confirmation in the app.
abstract final class AppPrompts {
  static void logout(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.logout,
        iconColor: AppColors.warningText,
        iconBackground: AppColors.warningFill,
        title: l10n.logOutQuestion,
        message: l10n.logOutMessage,
        primaryLabel: l10n.logOut,
        secondaryLabel: l10n.cancel,
        onPrimary: () {
          Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
        },
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void camera(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.photo_camera_outlined,
        title: l10n.allowCameraTitle,
        message: l10n.allowCameraMessage,
        primaryLabel: l10n.allow,
        secondaryLabel: l10n.notNow,
        onPrimary: () => Navigator.of(context).maybePop(),
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void location(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.location_on_outlined,
        title: l10n.allowLocationTitle,
        message: l10n.allowLocationMessage,
        primaryLabel: l10n.allow,
        secondaryLabel: l10n.notNow,
        onPrimary: () => Navigator.of(context).maybePop(),
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void notifications(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.notifications_none,
        title: l10n.enableNotificationsTitle,
        message: l10n.enableNotificationsMessage,
        primaryLabel: l10n.enable,
        secondaryLabel: l10n.notNow,
        onPrimary: () {
          ref.read(appPreferencesProvider.notifier).setNotifications(true);
          Navigator.of(context).maybePop();
        },
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void submitApplication(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.description_outlined,
        title: l10n.submitApplicationTitle,
        message: l10n.submitApplicationMessage,
        primaryLabel: l10n.submit,
        secondaryLabel: l10n.reviewAgain,
        onPrimary: () => Navigator.of(context).maybePop(),
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
