import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// Opens the shared success screen.
Future<T?> openAppSuccessPage<T extends Object?>(
  BuildContext context, {
  required String title,
  String message = '',
  VoidCallback? onDone,
}) {
  return Navigator.of(context).push<T>(
    MaterialPageRoute<T>(
      builder: (_) =>
          AppSuccessPage(title: title, message: message, onDone: onDone),
    ),
  );
}

/// Full-screen confirmation after a successful action.
class AppSuccessPage extends StatelessWidget {
  const AppSuccessPage({
    super.key,
    required this.title,
    required this.message,
    this.onDone,
  });

  final String title;
  final String message;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTone.isDark
          ? pageBackground(context)
          : AppColors.successCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: <Widget>[
              const Spacer(),
              DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                ),
                child: const SizedBox(
                  width: 84,
                  height: 84,
                  child: Icon(
                    Icons.check,
                    color: AppColors.visitGreen,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.listTitle.copyWith(fontSize: 20),
              ),
              if (message.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 14,
                    height: 1.4,
                    color: AppTone.ink,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: onDone ?? () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.visitGreen,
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
                  child: Text(l10n.doneAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
