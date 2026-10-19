import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_button.dart';

/// How a [StatusView] paints its icon and actions.
enum StatusTone { success, warning, error }

/// Centered result used for saved, submitted, deleted, and failed outcomes.
///
/// The view fills the space it is given. [StatusScreen] places it on its own
/// page. A feature that already has a bar can put [StatusView] in the body.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.tone = StatusTone.success,
    this.iconColor,
    this.iconBackground,
    this.expanded = true,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final StatusTone tone;
  final Color? iconColor;
  final Color? iconBackground;

  /// Pins the actions to the bottom. Turn this off inside a scrolling list.
  final bool expanded;

  static const double iconCircle = 80;

  @override
  Widget build(BuildContext context) {
    final Color markColor =
        iconColor ??
        switch (tone) {
          StatusTone.warning => AppColors.warningText,
          StatusTone.error => AppColors.body,
          StatusTone.success => AppColors.toggleOnEnd,
        };
    final Color markBackground =
        iconBackground ??
        switch (tone) {
          StatusTone.warning => AppColors.warningFill,
          StatusTone.error => AppColors.statusFill,
          StatusTone.success => AppColors.greenBackground,
        };
    final Widget primary = tone == StatusTone.warning
        ? AppButton.warningFilled(label: primaryLabel, onPressed: onPrimary)
        : AppButton(label: primaryLabel, onPressed: onPrimary);
    final bool showSecondary =
        secondaryLabel != null && onSecondary != null;

    final Widget mark = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: markBackground,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: iconCircle,
            child: Icon(icon, color: markColor, size: 32),
          ),
        ),
        const SizedBox(height: 20),
        Text(title, textAlign: TextAlign.center, style: AppText.welcome),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          if (expanded) Expanded(child: Center(child: mark)) else mark,
          if (!expanded) const SizedBox(height: 20),
          primary,
          if (showSecondary) ...<Widget>[
            const SizedBox(height: AppButton.gap),
            tone == StatusTone.warning
                ? AppButton.warning(
                    label: secondaryLabel!,
                    onPressed: onSecondary,
                  )
                : AppButton.secondary(
                    label: secondaryLabel!,
                    onPressed: onSecondary,
                  ),
          ],
        ],
      ),
    );
  }
}

/// Full-page [StatusView].
class StatusScreen extends StatelessWidget {
  const StatusScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.tone = StatusTone.success,
    this.iconColor,
    this.iconBackground,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final StatusTone tone;
  final Color? iconColor;
  final Color? iconBackground;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: StatusView(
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
        ),
      ),
    );
  }
}
