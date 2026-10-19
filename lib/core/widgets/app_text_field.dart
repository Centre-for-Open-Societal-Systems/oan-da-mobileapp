import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// Labeled text field used on forms such as Edit Profile.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.keyboardType,
    this.textInputAction,
    this.errorText,
    this.hint,
    this.obscureText = false,
    this.prefixLabel,
    this.suffixIcon,
    this.onSuffix,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? errorText;
  final String? hint;
  final bool obscureText;

  /// Short text inside the field, such as a country code.
  final String? prefixLabel;
  final IconData? suffixIcon;
  final VoidCallback? onSuffix;

  static const double radius = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.3,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.statusFill,
            prefixIcon: _prefix(),
            prefixIconConstraints: BoxConstraints(
              minWidth: prefixLabel == null ? 44 : 96,
              minHeight: 48,
            ),
            suffixIcon: suffixIcon == null
                ? null
                : GestureDetector(
                    onTap: onSuffix,
                    behavior: HitTestBehavior.opaque,
                    child: Icon(suffixIcon, color: AppColors.body, size: 20),
                  ),
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: AppColors.hint,
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
            errorText: errorText,
            errorStyle: const TextStyle(
              color: AppColors.error,
              fontSize: 12,
              height: 1.2,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: _border(BorderSide.none),
            enabledBorder: _border(BorderSide.none),
            focusedBorder: _border(const BorderSide(color: AppColors.primary)),
            errorBorder: _border(const BorderSide(color: AppColors.error)),
            focusedErrorBorder: _border(
              const BorderSide(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }

  Widget? _prefix() {
    if (prefixLabel == null) {
      if (icon == null) {
        return null;
      }
      return Icon(icon, color: AppColors.body, size: 20);
    }
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            prefixLabel!,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  static OutlineInputBorder _border(BorderSide side) {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(radius)),
      borderSide: side,
    );
  }
}
