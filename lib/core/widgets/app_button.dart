import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Full-width action button used across the app.
///
/// [AppButton] is the green fill with white text. [AppButton.secondary] is the
/// outlined button: warm border and green text. Stack them with
/// [AppButton.gap] between.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.badge = 0,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.badge = 0,
  }) : variant = AppButtonVariant.secondary;

  /// Outlined rust action for account steps such as log out.
  const AppButton.warning({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
  }) : variant = AppButtonVariant.warning,
       badge = 0;

  /// Filled rust action for a destructive confirmation.
  const AppButton.warningFilled({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
  }) : variant = AppButtonVariant.warningFilled,
       badge = 0;

  final String label;
  final VoidCallback? onPressed;
  final IconData? leading;
  final IconData? trailing;
  final AppButtonVariant variant;

  /// Count shown after the label, such as active filters. Hidden at 0.
  final int badge;

  static const double height = 48;
  static const double gap = 16;
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final bool dark = AppTone.isDark;
    final bool primary = variant == AppButtonVariant.primary;
    final bool warningFilled = variant == AppButtonVariant.warningFilled;
    final bool warning = variant == AppButtonVariant.warning || warningFilled;
    return FilledButton(
      onPressed: onPressed,
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll<double>(0),
        shadowColor: const WidgetStatePropertyAll<Color>(Color(0x00000000)),
        overlayColor: const WidgetStatePropertyAll<Color>(Color(0x00000000)),
        splashFactory: NoSplash.splashFactory,
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(double.infinity, height),
        ),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 16),
        ),
        textStyle: const WidgetStatePropertyAll<TextStyle>(
          TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontFamilyFallback: AppTheme.fontFamilyFallback,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: _radius,
            side: primary || warningFilled
                ? BorderSide.none
                : BorderSide(
                    color: warning
                        ? AppColors.warningAction
                        : dark
                        ? AppColors.buttonBorder
                        : AppColors.homeCardBorder,
                  ),
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.disabledFill;
          }
          if (states.contains(WidgetState.pressed)) {
            if (warningFilled) {
              return AppColors.warningActionPressed;
            }
            if (primary) {
              return AppColors.buttonPressed;
            }
            return AppColors.statusFill;
          }
          if (warningFilled) {
            return AppColors.warningAction;
          }
          if (primary) {
            return AppColors.buttonFill;
          }
          return dark ? AppColors.darkCard : AppColors.screenBackground;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textPrimary;
          }
          if (warningFilled) {
            return AppColors.onFilled;
          }
          if (warning) {
            return AppColors.warningAction;
          }
          if (primary) {
            return AppColors.onFilled;
          }
          return dark ? AppColors.darkPositive : AppColors.outlinedLabel;
        }),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (leading != null) ...<Widget>[
            Icon(leading, size: 20),
            const SizedBox(width: 8),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (badge > 0) ...<Widget>[
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: primary ? AppColors.greenBackground : AppColors.primary,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                child: Text(
                  '$badge',
                  style: TextStyle(
                    fontSize: 12,
                    color: primary ? AppColors.primary : AppColors.onFilled,
                  ),
                ),
              ),
            ),
          ],
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 8),
            Icon(trailing, size: 20),
          ],
        ],
      ),
    );
  }
}

enum AppButtonVariant { primary, secondary, warning, warningFilled }

/// Two actions stacked at full width: [primary] on top, [secondary] below.
///
/// Use [AppButton] for [primary] and [AppButton.secondary] for [secondary].
/// Either may be left out when only one action applies.
class AppButtonPair extends StatelessWidget {
  const AppButtonPair({super.key, this.primary, this.secondary});

  final Widget? primary;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ?primary,
        if (primary != null && secondary != null)
          const SizedBox(height: AppButton.gap),
        ?secondary,
      ],
    );
  }
}
