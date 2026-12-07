import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';

/// Shows the session-expired dialog on the root navigator.
///
/// [bind] is called from the app shell. A call with no navigator is ignored.
abstract final class SessionPrompt {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static bool _showing = false;
  static VoidCallback? onSignInAgain;

  static void bind({required VoidCallback onSignInAgain}) {
    SessionPrompt.onSignInAgain = onSignInAgain;
  }

  static void show() {
    if (_showing) {
      return;
    }
    final BuildContext? context = navigatorKey.currentContext;
    if (context == null) {
      return;
    }
    _showing = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return SessionExpiredDialog(
          onSignIn: () {
            _showing = false;
            onSignInAgain?.call();
            navigatorKey.currentState?.popUntil(
              (Route<void> route) => route.isFirst,
            );
          },
        );
      },
    ).whenComplete(() => _showing = false);
  }
}

/// Session-expired notice. Sign in again uses the primary green fill.
class SessionExpiredDialog extends StatelessWidget {
  const SessionExpiredDialog({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              child: Column(
                children: <Widget>[
                  Text(
                    l10n.sessionExpiredTitle,
                    textAlign: TextAlign.center,
                    style: AppText.section.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.sessionExpiredMessage,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 16,
                      height: 1.4,
                      color: AppColors.body,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.buttonBorder,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: FilledButton(
                  onPressed: onSignIn,
                  style: const ButtonStyle(
                    elevation: WidgetStatePropertyAll<double>(0),
                    backgroundColor: WidgetStatePropertyAll<Color>(
                      AppColors.primary,
                    ),
                    foregroundColor: WidgetStatePropertyAll<Color>(
                      AppColors.onFilled,
                    ),
                    overlayColor: WidgetStatePropertyAll<Color>(
                      Color(0x00000000),
                    ),
                    minimumSize: WidgetStatePropertyAll<Size>(Size(48, 44)),
                    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
                      EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    shape: WidgetStatePropertyAll<OutlinedBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                    ),
                    side: WidgetStatePropertyAll<BorderSide>(BorderSide.none),
                  ),
                  child: Text(
                    l10n.sessionExpiredAction,
                    style: AppText.listTitle.copyWith(
                      color: AppColors.onFilled,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
