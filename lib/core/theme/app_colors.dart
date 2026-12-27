import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Solid WCAG 2.1 AA pairs. No alpha blending and no runtime mixes.
abstract final class AppColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF1F2937);
  static const Color hint = Color(0xFF374151);
  static const Color primary = Color(0xFF00632F);
  static const Color homeIcon = Color(0xFF008240);
  static const Color primaryPressed = Color(0xFF052E16);
  static const Color greenBackground = Color(0xFFE3F4EA);
  static const Color serviceBackground = Color(0xFFE3EBE2);
  static const Color body = Color(0xFF6B6F76);
  static const Color toggleOff = Color(0xFFCBD5E1);
  static const Color toggleOnStart = Color(0xFF0A7A3C);
  static const Color toggleOnEnd = Color(0xFF00632F);

  /// On-state track. Two solid stops, lighter at the top.
  static const LinearGradient toggleOnGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[toggleOnStart, toggleOnEnd],
  );

  /// Weather and other green surfaces. Both stops keep white text at 4.5:1.
  static const LinearGradient greenSurfaceGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[toggleOnStart, primary],
  );

  static const Color screenBackground = Color(0xFFF6F7F8);

  /// Cream fill for the shared success screen.
  static const Color successCream = Color(0xFFF2EFE4);
  static const Color homeBackground = Color(0xFFF6F7F8);
  static const Color homeCardBorder = Color(0xFFE4DFCF);
  static const Color darkPage = Color(0xFF000000);
  static const Color darkCard = Color(0xFF111827);
  static const Color darkInk = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFFE5E7EB);
  static const Color darkPositive = Color(0xFF86EFAC);
  static const Color darkNegative = Color(0xFFFCA5A5);
  static const Color priceDown = Color(0xFFDC2626);

  /// Check-out fill. Dark text on this yellow stays readable.
  static const Color checkOutFill = Color(0xFFFFDB00);

  /// Check-in fill on the green home header. White stays clear of that green.
  static const Color checkInFill = surface;
  static const Color buttonFill = Color(0xFF00632F);
  static const Color buttonPressed = Color(0xFF004A23);
  static const Color buttonBorder = Color(0xFFE6E8EA);

  /// Filled confirmation action. Matches the check-in and check-out screens.
  static const Color confirmFill = Color(0xFF00632F);

  /// Label on an outlined button.
  static const Color outlinedLabel = Color(0xFF00632F);

  /// Scheduled visit card, and the green ink on light visit badges.
  static const Color visitGreen = Color(0xFF00632F);

  /// Due-today visit badge.
  static const Color visitDue = Color(0xFFAB2323);

  /// Vertical rule between a visit time and its card.
  static const Color visitRail = Color(0xFFFAF9F9);

  /// Placeholder and empty-field text.
  static const Color fieldPlaceholder = Color(0xFF6B6F76);
  static const Color error = Color(0xFF7F1D1D);
  static const Color errorPressed = Color(0xFF450A0A);
  static const Color onFilled = Color(0xFFFFFFFF);
  static const Color appBar = Color(0xFF111827);
  static const Color disabledFill = Color(0xFFE5E7EB);
  static const Color statusFill = Color(0xFFF3F4F6);
  static const Color border = Color(0xFF111827);
  static const Color warningFill = Color(0xFFFBECCF);
  static const Color warningText = Color(0xFF7C2D12);

  /// Logout and delete. White text on this fill stays above 4.5:1.
  static const Color warningAction = Color(0xFFB45309);
  static const Color warningActionPressed = Color(0xFF7C2D12);
  static const Color highBadgeFill = Color(0xFFFEE2E2);
  static const Color creditFill = greenBackground;

  /// Foreground painted on background. Checked by unit tests at 4.5:1.
  static const List<(Color, Color)> contrastPairs = <(Color, Color)>[
    (textPrimary, surface),
    (textSecondary, surface),
    (body, surface),
    (body, screenBackground),
    (textPrimary, screenBackground),
    (primary, screenBackground),
    (textPrimary, successCream),
    (primary, successCream),
    (visitGreen, successCream),
    (textPrimary, greenBackground),
    (toggleOnEnd, greenBackground),
    (priceDown, surface),
    (textPrimary, checkOutFill),
    (primary, checkInFill),
    (hint, surface),
    (onFilled, primary),
    (onFilled, primaryPressed),
    (onFilled, buttonFill),
    (onFilled, buttonPressed),
    (onFilled, confirmFill),
    (outlinedLabel, surface),
    (outlinedLabel, screenBackground),
    (onFilled, visitGreen),
    (visitGreen, greenBackground),
    (visitDue, surface),
    (buttonFill, surface),
    (buttonFill, statusFill),
    (onFilled, error),
    (onFilled, errorPressed),
    (onFilled, appBar),
    (textPrimary, disabledFill),
    (textPrimary, statusFill),
    (warningText, warningFill),
    (warningAction, surface),
    (warningAction, statusFill),
    (onFilled, warningAction),
    (onFilled, warningActionPressed),
    (error, highBadgeFill),
    (primary, creditFill),
    (darkInk, darkPage),
    (darkMuted, darkPage),
    (darkInk, darkCard),
    (darkMuted, darkCard),
    (darkPositive, darkPage),
    (darkPositive, darkCard),
    (darkNegative, darkCard),
  ];
}

/// Screen fill for the active theme. Reading it subscribes the widget to
/// theme changes, so a dark-mode toggle repaints pages that are already open.
Color pageBackground(BuildContext context) {
  // Depend on the theme so an already-open page repaints when dark mode changes.
  Theme.of(context);
  return AppTone.page;
}

/// Light pages use the screen background. Dark pages are black. Set from
/// the app theme before each build so text and cards stay readable.
abstract final class AppTone {
  static Brightness brightness = Brightness.light;

  static bool get isDark => brightness == Brightness.dark;

  static Color get page =>
      isDark ? AppColors.darkPage : AppColors.screenBackground;

  static Color get card => isDark ? AppColors.darkCard : AppColors.surface;

  static Color get ink => isDark ? AppColors.darkInk : AppColors.textPrimary;

  static Color get muted => isDark ? AppColors.darkMuted : AppColors.body;

  static Color get link => isDark ? AppColors.darkPositive : AppColors.primary;

  static Color get positive =>
      isDark ? AppColors.darkPositive : AppColors.primary;

  static Color get negative =>
      isDark ? AppColors.darkNegative : AppColors.priceDown;
}

/// Relative luminance contrast, WCAG 2.1.
double contrastRatio(Color foreground, Color background) {
  final double lighter = _luminance(foreground);
  final double darker = _luminance(background);
  final double l1 = lighter > darker ? lighter : darker;
  final double l2 = lighter > darker ? darker : lighter;
  return (l1 + 0.05) / (l2 + 0.05);
}

double _luminance(Color color) {
  final int argb = color.toARGB32();
  final double r = _linearize(((argb >> 16) & 0xFF) / 255);
  final double g = _linearize(((argb >> 8) & 0xFF) / 255);
  final double b = _linearize((argb & 0xFF) / 255);
  return (0.2126 * r) + (0.7152 * g) + (0.0722 * b);
}

double _linearize(double channel) {
  if (channel <= 0.04045) {
    return channel / 12.92;
  }
  return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}
