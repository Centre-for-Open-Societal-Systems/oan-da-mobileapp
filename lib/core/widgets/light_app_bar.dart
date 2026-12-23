import 'package:flutter/material.dart';

import 'screen_app_bar.dart';

/// Light title bar used across market, capture, chat, and field screens.
class LightAppBar extends StatelessWidget {
  const LightAppBar({
    super.key,
    required this.title,
    this.spoken,
    this.onBack,
    this.showReadScreen = true,
    this.centerTitle = false,
  });

  final String title;
  final String? spoken;
  final VoidCallback? onBack;
  final bool showReadScreen;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    return ScreenAppBar(
      title: title,
      spoken: spoken,
      onBack: onBack,
      showReadScreen: showReadScreen,
      centerTitle: centerTitle,
    );
  }
}
