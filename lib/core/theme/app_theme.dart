// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Design sizes at the 390x844 design frame. See [AppFrame.designSize].
abstract final class AppText {
  static const double countdown = 44;
  static const double title = 26;
  static const double subtitle = 17;
  static const double body = 14;
  static const double button = 16;
  static const double caption = 12;
}

/// The app theme. Cairo only, no Material default purple or blue.
ThemeData buildAppTheme() {
  final scheme = const ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.surfaceTint,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onPrimary,
    error: AppColors.error,
    onError: AppColors.onPrimary,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    outline: AppColors.outline,
  );

  const textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.countdown,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.title,
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.subtitle,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.body,
      fontWeight: FontWeight.w400,
      color: AppColors.text,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.caption,
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.button,
      fontWeight: FontWeight.w600,
      color: AppColors.onPrimary,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Cairo',
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: AppColors.background,
      elevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.text,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: AppText.subtitle,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.outline, thickness: 1),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        disabledBackgroundColor: AppColors.outline,
        disabledForegroundColor: AppColors.textMuted,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: AppText.button,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.primary),
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: AppText.button,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: AppText.body,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.text,
      contentTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: AppText.body,
        color: AppColors.surface,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );
}

/// Spacing scale from the design.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Side padding of the page.
  static const double page = 24;

  /// Corner radii.
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusPill = 28;
}
