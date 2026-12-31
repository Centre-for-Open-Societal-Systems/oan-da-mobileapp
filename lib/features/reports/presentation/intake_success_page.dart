import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';

/// Shown after a crop sown or livestock survey is sent. Done and system back
/// both close it, which lets the form close too.
class IntakeSuccessPage extends StatelessWidget {
  const IntakeSuccessPage({
    super.key,
    required this.title,
    required this.message,
    required this.status,
    required this.doneLabel,
  });

  final String title;
  final String message;
  final String status;
  final String doneLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppTone.isDark
                              ? AppColors.primaryPressed
                              : AppColors.greenBackground,
                          child: Icon(
                            Icons.check_rounded,
                            color: AppTone.positive,
                            size: 44,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppText.pageTitle,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 14,
                            height: 1.45,
                            color: AppTone.muted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _status(),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                key: const Key('intake-success-done'),
                label: doneLabel,
                onPressed: () {
                  // A second tap during the closing animation is ignored.
                  if (ModalRoute.of(context)?.isCurrent ?? false) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _status() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.warningFill,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.warningAction,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 8, height: 8),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                status,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warningText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
