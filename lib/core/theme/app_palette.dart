// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// The colors of one theme. Every screen reads them from the theme, so the
/// light and the dark look use the same names.
///
/// The light values are the design colors, so the light theme looks exactly
/// as it did before the dark theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.onPrimary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceTint,
    required this.text,
    required this.textMuted,
    required this.success,
    required this.error,
    required this.outline,
  });

  /// The light theme: the design colors.
  static const AppPalette light = AppPalette(
    primary: Color(0xFFC23A5E),
    primaryDark: Color(0xFF9F2C4B),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFE2885A),
    background: Color(0xFFFCF3F1),
    surface: Color(0xFFFFFFFF),
    surfaceTint: Color(0xFFFBE7E9),
    text: Color(0xFF2A2220),
    textMuted: Color(0xFF7B6A66),
    success: Color(0xFF4C9A6A),
    error: Color(0xFFB3261E),
    outline: Color(0xFFEFD9D6),
  );

  /// The dark theme: warm dark browns with the same rose family.
  ///
  /// Every pair of text and its background keeps at least 4.5:1, and the
  /// white text on `primary` keeps 4.8:1.
  static const AppPalette dark = AppPalette(
    primary: Color(0xFFC2456A),
    primaryDark: Color(0xFFF2A8BE),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFE2885A),
    background: Color(0xFF1A1416),
    surface: Color(0xFF241B1E),
    surfaceTint: Color(0xFF3A2A2F),
    text: Color(0xFFF6EDEB),
    textMuted: Color(0xFFC4B2AE),
    success: Color(0xFF6FCB90),
    error: Color(0xFFB3261E),
    outline: Color(0xFF4A3A3E),
  );

  /// The main rose of every action.
  final Color primary;

  /// The deeper rose used as text on [surfaceTint].
  final Color primaryDark;

  /// The text and the icons on [primary].
  final Color onPrimary;

  /// The terracotta accent: the sun and the small underline.
  final Color secondary;

  /// The page behind the cards.
  final Color background;

  /// The cards.
  final Color surface;

  /// The soft rose behind circles, pills and switches.
  final Color surfaceTint;

  /// The main text.
  final Color text;

  /// The quiet text under the main text.
  final Color textMuted;

  /// The green of a good result.
  final Color success;

  /// The red of the SOS button and of the errors.
  final Color error;

  /// The lines and the borders.
  final Color outline;

  @override
  AppPalette copyWith({
    Color? primary,
    Color? primaryDark,
    Color? onPrimary,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceTint,
    Color? text,
    Color? textMuted,
    Color? success,
    Color? error,
    Color? outline,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      error: error ?? this.error,
      outline: outline ?? this.outline,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
    );
  }
}

/// `context.colors` is the palette of the current theme.
extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
