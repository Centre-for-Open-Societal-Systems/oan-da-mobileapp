import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// Empty inputs stay white with a border. A field that has a value uses a
/// light green fill. Filled text is dark; empty text is the placeholder grey.
/// Focus uses the green caret colour on the border.
abstract final class AppFieldStyle {
  static const double radius = 16;

  static bool hasText(String? value) =>
      value != null && value.trim().isNotEmpty;

  static Color fill(bool filled) {
    if (AppTone.isDark) {
      return AppColors.darkCard;
    }
    return filled ? AppColors.greenBackground : AppColors.surface;
  }

  static Color ink(bool filled) {
    if (AppTone.isDark) {
      return filled ? AppColors.darkInk : AppColors.darkMuted;
    }
    return filled ? AppColors.textPrimary : AppColors.fieldPlaceholder;
  }

  static Color get caret =>
      AppTone.isDark ? AppColors.darkPositive : AppColors.visitGreen;

  static Color get edge =>
      AppTone.isDark ? AppColors.darkMuted : AppColors.homeCardBorder;

  static TextStyle textStyle(bool filled, {double fontSize = 15}) {
    return TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontFamilyFallback: AppTheme.fontFamilyFallback,
      color: ink(filled),
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
  }

  static BoxDecoration box(bool filled) {
    return BoxDecoration(
      color: fill(filled),
      borderRadius: const BorderRadius.all(Radius.circular(radius)),
      border: Border.all(color: edge),
    );
  }

  static InputDecoration decoration({
    required bool filled,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    BoxConstraints? prefixIconConstraints,
    BoxConstraints? suffixIconConstraints,
    String? errorText,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
    bool collapsed = false,
  }) {
    final BorderSide side = BorderSide(color: edge);
    return InputDecoration(
      isDense: true,
      isCollapsed: collapsed,
      filled: true,
      fillColor: fill(filled),
      prefixIcon: prefixIcon,
      prefixIconConstraints: prefixIconConstraints,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIconConstraints,
      hintText: hintText,
      hintStyle: textStyle(false),
      errorText: errorText,
      errorStyle: const TextStyle(
        color: AppColors.error,
        fontSize: 12,
        height: 1.2,
      ),
      contentPadding: contentPadding,
      border: _border(side),
      enabledBorder: _border(side),
      focusedBorder: _border(BorderSide(color: caret)),
      disabledBorder: _border(side),
      errorBorder: _border(const BorderSide(color: AppColors.error)),
      focusedErrorBorder: _border(const BorderSide(color: AppColors.error)),
    );
  }

  static OutlineInputBorder _border(BorderSide side) {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(radius)),
      borderSide: side,
    );
  }
}
