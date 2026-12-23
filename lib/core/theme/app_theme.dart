import 'package:flutter/material.dart';

import 'app_colors.dart';

/// High-contrast theme. Solid fills only: no shadows, tint, or opacity blends.
abstract final class AppTheme {
  /// Bundled Noto Sans. Ethiopic glyphs fall back to Noto Sans Ethiopic.
  static const String fontFamily = 'Noto Sans';
  static const List<String> fontFamilyFallback = <String>['Noto Sans Ethiopic'];

  static ThemeData light() {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onFilled,
      secondary: AppColors.primary,
      onSecondary: AppColors.onFilled,
      error: AppColors.error,
      onError: AppColors.onFilled,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    );

    const BorderSide border = BorderSide(color: AppColors.border, width: 2);
    const RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
      side: border,
    );

    final ButtonStyle filled = _filledButton(
      background: AppColors.primary,
      pressed: AppColors.primaryPressed,
    );
    final ButtonStyle danger = _filledButton(
      background: AppColors.error,
      pressed: AppColors.errorPressed,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.screenBackground,
      canvasColor: AppColors.screenBackground,
      splashFactory: NoSplash.splashFactory,
      splashColor: AppColors.surface,
      highlightColor: AppColors.surface,
      shadowColor: const Color(0x00000000),
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),
      textTheme: _textTheme,
      primaryTextTheme: _textTheme.apply(
        bodyColor: AppColors.onFilled,
        displayColor: AppColors.onFilled,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: AppColors.surface,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: false,
        constraints: BoxConstraints(minHeight: 48),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: AppColors.fieldPlaceholder,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: AppColors.visitGreen,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: AppColors.homeCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: AppColors.homeCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: AppColors.visitGreen),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: filled),
      filledButtonTheme: FilledButtonThemeData(style: filled),
      textButtonTheme: TextButtonThemeData(style: filled),
      outlinedButtonTheme: OutlinedButtonThemeData(style: danger),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          fixedSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.surface,
          elevation: 0,
          shadowColor: const Color(0x00000000),
          side: border,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onFilled,
        elevation: 0,
        highlightElevation: 0,
        extendedSizeConstraints: BoxConstraints(minWidth: 48, minHeight: 48),
        sizeConstraints: BoxConstraints.tightFor(width: 48, height: 48),
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
  }

  static ThemeData dark() {
    final ThemeData lightTheme = light();
    const Color page = AppColors.darkPage;
    const Color ink = AppColors.darkInk;
    return lightTheme.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: page,
      canvasColor: page,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.primary,
        onPrimary: AppColors.onFilled,
        secondary: AppColors.primary,
        onSecondary: AppColors.onFilled,
        error: AppColors.error,
        onError: AppColors.onFilled,
        surface: page,
        onSurface: ink,
      ),
      iconTheme: const IconThemeData(color: ink, size: 24),
      textTheme: lightTheme.textTheme.apply(bodyColor: ink, displayColor: ink),
      appBarTheme: lightTheme.appBarTheme.copyWith(
        backgroundColor: AppColors.darkCard,
        foregroundColor: ink,
        surfaceTintColor: AppColors.darkCard,
        titleTextStyle: lightTheme.appBarTheme.titleTextStyle?.copyWith(
          color: ink,
        ),
      ),
    );
  }

  static const TextTheme _textTheme = TextTheme(
    displayLarge: _body,
    displayMedium: _body,
    displaySmall: _body,
    headlineLarge: _title,
    headlineMedium: _title,
    headlineSmall: _title,
    titleLarge: _title,
    titleMedium: _body,
    titleSmall: _body,
    bodyLarge: _body,
    bodyMedium: _body,
    bodySmall: _secondary,
    labelLarge: _body,
    labelMedium: _secondary,
    labelSmall: _secondary,
  );

  static const TextStyle _title = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    color: AppColors.textPrimary,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle _body = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    color: AppColors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static const TextStyle _secondary = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    color: AppColors.textSecondary,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static ButtonStyle _filledButton({
    required Color background,
    required Color pressed,
  }) {
    return ButtonStyle(
      elevation: const WidgetStatePropertyAll<double>(0),
      shadowColor: const WidgetStatePropertyAll<Color>(Color(0x00000000)),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(AppColors.surface),
      overlayColor: const WidgetStatePropertyAll<Color>(Color(0x00000000)),
      splashFactory: NoSplash.splashFactory,
      minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
      tapTargetSize: MaterialTapTargetSize.padded,
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      textStyle: const WidgetStatePropertyAll<TextStyle>(
        TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: AppColors.border, width: 2),
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.disabledFill;
        }
        if (states.contains(WidgetState.pressed)) {
          return pressed;
        }
        return background;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textPrimary;
        }
        return AppColors.onFilled;
      }),
    );
  }
}
