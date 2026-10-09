import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_button.dart';

/// Centered icon, title, and message, with two actions at the bottom.
///
/// Used for logout, permission requests, and confirmations.
class PromptScreen extends StatelessWidget {
  const PromptScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
    this.iconColor = AppColors.toggleOnEnd,
    this.iconBackground = AppColors.greenBackground,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final Color iconColor;
  final Color iconBackground;

  static const double iconCircle = 88;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: iconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: iconCircle,
                        child: Icon(icon, color: iconColor, size: 32),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppText.welcome,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              AppButton(label: primaryLabel, onPressed: onPrimary),
              const SizedBox(height: AppButton.gap),
              AppButton.secondary(
                label: secondaryLabel,
                onPressed: onSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
