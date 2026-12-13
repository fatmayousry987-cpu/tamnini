// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'app_palette.dart';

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
///
/// The light theme is the design look. The dark theme uses the same layout
/// with the dark palette. Both carry the palette in `theme.extension`, so a
/// screen reads its colors with `context.colors`.
ThemeData buildAppTheme({Brightness brightness = Brightness.light}) {
  final palette = brightness == Brightness.dark
      ? AppPalette.dark
      : AppPalette.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: palette.primary,
    onPrimary: palette.onPrimary,
    primaryContainer: palette.surfaceTint,
    onPrimaryContainer: palette.primaryDark,
    secondary: palette.secondary,
    onSecondary: palette.onPrimary,
    error: palette.error,
    onError: palette.onPrimary,
    surface: palette.surface,
    onSurface: palette.text,
    outline: palette.outline,
  );

  final textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.countdown,
      fontWeight: FontWeight.w700,
      color: palette.text,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.title,
      fontWeight: FontWeight.w700,
      color: palette.primary,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.subtitle,
      fontWeight: FontWeight.w700,
      color: palette.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.body,
      fontWeight: FontWeight.w400,
      color: palette.text,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.caption,
      fontWeight: FontWeight.w400,
      color: palette.textMuted,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Cairo',
      fontSize: AppText.button,
      fontWeight: FontWeight.w600,
      color: palette.onPrimary,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Cairo',
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    canvasColor: palette.background,
    textTheme: textTheme,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      surfaceTintColor: palette.background,
      elevation: 0,
      centerTitle: true,
      foregroundColor: palette.text,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: AppText.subtitle,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
    ),
    dividerTheme: DividerThemeData(color: palette.outline, thickness: 1),
    cardTheme: CardThemeData(
      color: palette.surface,
      surfaceTintColor: palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        disabledBackgroundColor: palette.outline,
        disabledForegroundColor: palette.textMuted,
        minimumSize: const Size(64, 48),
        textStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: AppText.button,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primary,
        backgroundColor: palette.surface,
        side: BorderSide(color: palette.primary),
        minimumSize: const Size(64, 48),
        textStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: AppText.button,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.primary,
        minimumSize: const Size(48, 48),
        textStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: AppText.body,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.text,
      contentTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: AppText.body,
        color: palette.surface,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      modalBackgroundColor: palette.surface,
      surfaceTintColor: palette.surface,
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
