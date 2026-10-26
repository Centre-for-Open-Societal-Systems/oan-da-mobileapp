import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'screen_app_bar.dart';

/// Light title bar. Market, capture, and chat screens use this instead of
/// the green bar.
class LightAppBar extends StatelessWidget {
  const LightAppBar({
    super.key,
    required this.title,
    this.spoken,
    this.onBack,
    this.showReadScreen = true,
  });

  final String title;
  final String? spoken;
  final VoidCallback? onBack;
  final bool showReadScreen;

  @override
  Widget build(BuildContext context) {
    return ScreenAppBar(
      title: title,
      spoken: spoken,
      onBack: onBack,
      showReadScreen: showReadScreen,
      backgroundColor: pageBackground(context),
      foregroundColor: AppTone.ink,
      readScreenColor: AppColors.primary,
    );
  }
}
