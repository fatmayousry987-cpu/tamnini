// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_palette.dart';

/// Keeps the app phone-sized in the middle of the window.
///
/// [ScreenUtilInit] in 5.9.3 takes the size from `View.maybeOf(context)`, that
/// is the real window, so an overridden [MediaQuery] above it has no effect.
/// This frame therefore calls `ScreenUtil.configure` with a capped
/// [MediaQueryData]: the width is at most [maxWidth], so `.w` and `.sp` are
/// measured on the capped box.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  /// The design frame of the Figma files.
  static const Size designSize = Size(390, 844);

  /// The widest box the app uses, also on tablets.
  static const double maxWidth = 480;

  /// The largest system text scale the app allows.
  static const double maxTextScale = 1.3;

  /// The key of the capped box, used by the layout test.
  static const ValueKey<String> contentKey = ValueKey<String>('app-frame-box');

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width < maxWidth ? media.size.width : maxWidth;
    final capped = media.copyWith(
      size: Size(width, media.size.height),
      textScaler: _clampText(media.textScaler),
    );

    ScreenUtil.configure(
      data: capped,
      designSize: designSize,
      splitScreenMode: true,
      minTextAdapt: true,
    );

    return ColoredBox(
      color: context.colors.background,
      child: Center(
        child: SizedBox(
          key: contentKey,
          width: width,
          child: MediaQuery(
            data: capped,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// Keeps the system text scale, but not above [maxTextScale].
  static TextScaler _clampText(TextScaler scaler) {
    final scale = scaler.scale(1);
    if (scale <= maxTextScale) return scaler;
    return TextScaler.linear(maxTextScale);
  }
}
