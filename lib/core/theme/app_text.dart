import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// Shared text styles. Ink follows [AppTone] so light pages stay
/// dark-on-white and dark pages stay light-on-black.
abstract final class AppText {
  static TextStyle get pageTitle => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.ink,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static TextStyle get welcome => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.ink,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static TextStyle get section => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.ink,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static TextStyle get serviceLabel => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.ink,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static TextStyle get listTitle => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.ink,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static TextStyle get listSubtitle => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.muted,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  static TextStyle get price => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.ink,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static TextStyle get priceUnit => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.muted,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );

  static const TextStyle priceChange = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static TextStyle get meta => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppTone.muted,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.4,
  );

  static const TextStyle onGreen = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontFamilyFallback: AppTheme.fontFamilyFallback,
    color: AppColors.onFilled,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );
}
