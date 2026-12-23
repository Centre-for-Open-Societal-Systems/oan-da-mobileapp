import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../../features/profile/application/farmer_profile.dart';
import '../../features/pest_id/data/pest_camera_access.dart';
import '../../features/pest_id/presentation/camera_prompt.dart';
import '../../features/pest_id/presentation/capture_screen.dart';
import '../../app/providers.dart';
import '../../features/settings/application/app_preferences.dart';
import '../../features/auth/application/farmer_session.dart';
import '../../features/auth/data/local_account.dart';
import '../theme/app_colors.dart';
import '../widgets/prompt_screen.dart';
import '../widgets/status_screen.dart';

/// Opens the shared [PromptScreen] for each confirmation in the app.
abstract final class AppPrompts {
  static void logout(BuildContext context, WidgetRef ref) {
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
          () async {
            await clearSignedInUser(ref);
            await ref.read(farmerSessionProvider.notifier).signOut();
            if (context.mounted) {
              Navigator.of(context)
                  .popUntil((Route<void> route) => route.isFirst);
            }
          }();
        },
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void deleteAccount(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.delete_outline,
        tone: StatusTone.warning,
        title: l10n.deleteAccountQuestion,
        message: l10n.deleteAccountMessage,
        primaryLabel: l10n.deleteAccount,
        secondaryLabel: l10n.cancel,
        onPrimary: () {
          ref.read(farmerProfileProvider.notifier).clear();
          ref.read(accountStoreProvider).clear();
          ref.read(farmerSessionProvider.notifier).signOut();
          Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
        },
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static Future<void> camera(BuildContext context, WidgetRef ref) async {
    final bool granted = await PestCameraAccess.isGranted(
      ref.read(appDatabaseProvider),
    );
    if (!context.mounted) {
      return;
    }
    _open(
      context,
      granted ? const PestIdentifyPage() : const PestCameraPrompt(),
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

  static void submitApplication(
    BuildContext context, {
    String? message,
    VoidCallback? onSubmitted,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _open(
      context,
      PromptScreen(
        icon: Icons.description_outlined,
        title: l10n.submitApplicationTitle,
        message: message ?? l10n.submitApplicationMessage,
        primaryLabel: l10n.submit,
        secondaryLabel: l10n.reviewAgain,
        onPrimary: () {
          Navigator.of(context).maybePop();
          onSubmitted?.call();
        },
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    );
  }

  static void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
