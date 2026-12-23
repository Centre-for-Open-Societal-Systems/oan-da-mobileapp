import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// Centered error with the message and a primary OK action.
Future<void> showAppErrorAlert(BuildContext context, String message) {
  final String text = message.trim().isEmpty
      ? AppLocalizations.of(context).somethingWentWrong
      : message;
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      return AlertDialog(
        key: const Key('app-error-alert'),
        backgroundColor: AppTone.card,
        content: Text(
          text,
          textAlign: TextAlign.center,
          style: AppText.listSubtitle.copyWith(
            fontSize: 14,
            height: 1.4,
            color: AppTone.ink,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: <Widget>[
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              key: const Key('app-error-ok'),
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onFilled,
                elevation: 0,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(l10n.okAction),
            ),
          ),
        ],
      );
    },
  );
}
