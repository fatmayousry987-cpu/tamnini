// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_palette.dart';

/// The red SOS circle with a hold ring around it.
///
/// The screen owns [hold]. The button only reports the press and the release.
/// A finger that moves does not cancel the hold, and a screen reader can
/// activate it as a normal button.
class SosButton extends StatelessWidget {
  const SosButton({
    super.key,
    required this.hold,
    required this.onHoldStart,
    required this.onHoldEnd,
    this.onActivate,
  });

  static const double size = 124;

  /// From 0 to 1 while the user holds the button.
  final Animation<double> hold;

  final VoidCallback onHoldStart;

  /// Called on release and when the press is cancelled.
  final VoidCallback onHoldEnd;

  /// The screen reader action, without a hold.
  final VoidCallback? onActivate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: 'زرار الاستغاثة، اضغطي مطوّلاً ٣ ثواني',
      onTap: onActivate,
      child: Listener(
        // A listener ignores movement, so a moving finger keeps the hold.
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => onHoldStart(),
        onPointerUp: (_) => onHoldEnd(),
        onPointerCancel: (_) => onHoldEnd(),
        child: ExcludeSemantics(
          child: SizedBox(
            width: size.w,
            height: size.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: hold,
                  builder: (context, _) {
                    return SizedBox(
                      width: size.w,
                      height: size.w,
                      child: CircularProgressIndicator(
                        value: hold.value,
                        strokeWidth: 6.r,
                        color: context.colors.primary,
                        backgroundColor: context.colors.surfaceTint,
                      ),
                    );
                  },
                ),
                CircleAvatar(
                  radius: 50.r,
                  backgroundColor: colors.error,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SOS',
                        style: TextStyle(
                          color: colors.onError,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'استغاثة',
                        style: TextStyle(
                          color: colors.onError,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
