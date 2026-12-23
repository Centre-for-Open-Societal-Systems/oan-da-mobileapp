import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_back_button.dart';

/// White title bar for every screen except home.
///
/// Back sits on the left, the screen title fills the rest of the bar, and a
/// divider separates the bar from the page.
class ScreenAppBar extends StatelessWidget {
  const ScreenAppBar({
    super.key,
    required this.title,
    this.spoken,
    this.onBack,
    this.backgroundColor,
    this.foregroundColor,
    this.readScreenColor = AppColors.primary,
    this.showReadScreen = true,
    this.centerTitle = false,
  });

  final String title;

  /// Kept so existing screens still compile. The Read Screen control is gone.
  final String? spoken;
  final VoidCallback? onBack;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// Kept so existing screens still compile. The Read Screen control is gone.
  final Color readScreenColor;

  /// Kept so existing screens still compile. The Read Screen control is gone.
  final bool showReadScreen;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final Color background = backgroundColor ?? AppTone.card;
    final Color foreground = foregroundColor ?? AppTone.ink;
    final Widget back = AppBackButton(
      onPressed: onBack,
      color: foreground == AppColors.onFilled ? foreground : null,
    );
    final Text titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: centerTitle ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontFamilyFallback: AppTheme.fontFamilyFallback,
        color: foreground,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ColoredBox(
          color: background,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
              child: centerTitle
                  ? SizedBox(
                      height: 48,
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 48),
                            child: titleText,
                          ),
                          Align(alignment: Alignment.centerLeft, child: back),
                        ],
                      ),
                    )
                  : Row(
                      children: <Widget>[
                        back,
                        Expanded(child: titleText),
                      ],
                    ),
            ),
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: AppTone.isDark ? AppColors.darkMuted : AppColors.buttonBorder,
        ),
      ],
    );
  }
}
