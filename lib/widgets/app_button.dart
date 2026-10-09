import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Full-width action button used across the app.
///
/// [AppButton] is the green fill with white text. [AppButton.secondary] is the
/// white button with a light border and green text. Stack them with
/// [AppButton.gap] between.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
  }) : variant = AppButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final IconData? leading;
  final IconData? trailing;
  final AppButtonVariant variant;

  static const double height = 48;
  static const double gap = 16;
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    final bool primary = variant == AppButtonVariant.primary;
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
          TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.2),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: _radius,
            side: primary
                ? BorderSide.none
                : const BorderSide(color: AppColors.buttonBorder),
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.disabledFill;
          }
          if (states.contains(WidgetState.pressed)) {
            return primary ? AppColors.buttonPressed : AppColors.statusFill;
          }
          return primary ? AppColors.buttonFill : AppColors.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textPrimary;
          }
          return primary ? AppColors.onFilled : AppColors.buttonFill;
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
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 8),
            Icon(trailing, size: 20),
          ],
        ],
      ),
    );
  }
}

enum AppButtonVariant { primary, secondary }
