import 'package:flutter/material.dart';

import 'status_screen.dart';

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
    this.tone = StatusTone.success,
    this.iconColor,
    this.iconBackground,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final StatusTone tone;
  final Color? iconColor;
  final Color? iconBackground;

  @override
  Widget build(BuildContext context) {
    return StatusScreen(
      icon: icon,
      title: title,
      message: message,
      primaryLabel: primaryLabel,
      onPrimary: onPrimary,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
      tone: tone,
      iconColor: iconColor,
      iconBackground: iconBackground,
    );
  }
}
