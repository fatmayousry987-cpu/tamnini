import 'package:flutter/painting.dart';

/// The design colors. Rose for the main actions, warm cream for the page.
abstract final class AppColors {
  static const Color primary = Color(0xFFC23A5E);
  static const Color primaryDark = Color(0xFF9F2C4B);
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// The terracotta accent (sun, small underline).
  static const Color secondary = Color(0xFFE2885A);

  static const Color background = Color(0xFFFCF3F1);
  static const Color surface = Color(0xFFFFFFFF);

  /// The soft pink used behind circles and pills.
  static const Color surfaceTint = Color(0xFFFBE7E9);

  static const Color text = Color(0xFF2A2220);
  static const Color textMuted = Color(0xFF7B6A66);

  static const Color success = Color(0xFF4C9A6A);

  /// The purple screen of the simulated call: a flat gradient, with white
  /// text that keeps at least 4.5:1 contrast at both ends.
  static const Color callGradientTop = Color(0xFF6C3A9C);
  static const Color callGradientBottom = Color(0xFFA83C86);
  static const Color callAvatarFill = Color(0x33FFFFFF);
  static const Color callAvatarEdge = Color(0x59FFFFFF);
  static const Color callGreen = Color(0xFF2E9E5B);
  static const Color callRed = Color(0xFFD93A3A);
  static const Color error = Color(0xFFB3261E);
  static const Color outline = Color(0xFFEFD9D6);
}
