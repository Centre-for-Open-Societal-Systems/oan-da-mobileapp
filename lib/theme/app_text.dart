import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// Shared text styles. Weights stay on the device font so Ethiopic glyphs
/// do not need a downloaded typeface.
abstract final class AppText {
  static const TextStyle pageTitle = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.textPrimary,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle welcome = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle section = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static const TextStyle serviceLabel = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.textPrimary,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static const TextStyle listTitle = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static const TextStyle listSubtitle = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );

  static const TextStyle price = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle priceUnit = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.body,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );

  static const TextStyle priceChange = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.body,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.4,
  );

  static const TextStyle onGreen = TextStyle(
    fontFamily: AppTheme.fontFamily,
    color: AppColors.onFilled,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.3,
  );
}
