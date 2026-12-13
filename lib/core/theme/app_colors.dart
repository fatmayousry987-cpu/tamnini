import 'package:flutter/painting.dart';

/// The colors of the simulated call screen.
///
/// The call screen stays dark in both themes, so its colors are fixed and do
/// not come from the theme.
abstract final class AppColors {
  /// The purple gradient of the call, deep purple to magenta.
  static const Color callGradientTop = Color(0xFF6C3A9C);
  static const Color callGradientBottom = Color(0xFFA83C86);
  static const Color callAvatarFill = Color(0x33FFFFFF);
  static const Color callAvatarEdge = Color(0x59FFFFFF);
  static const Color callGreen = Color(0xFF2E9E5B);
  static const Color callRed = Color(0xFFD93A3A);

  /// The white text and icons on the call gradient.
  static const Color callOn = Color(0xFFFFFFFF);
}
