// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../utils/arabic_digits.dart';
import 'progress_ring.dart';

/// The countdown circle of the trip screen: the time left plus the label.
class TripCountdown extends StatelessWidget {
  const TripCountdown({
    super.key,
    required this.remaining,
    required this.progress,
  });

  /// Null when there is no trip, and then the circle shows `٠٠:٠٠`.
  final Duration? remaining;

  /// From 0 to 1. The arc follows it.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final left = remaining;

    return ProgressRing(
      progress: progress,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                left == null ? '٠٠:٠٠' : formatClock(left),
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: AppText.countdown.sp,
                  fontWeight: FontWeight.w700,
                  color: context.colors.text,
                ),
              ),
            ),
            Text(
              'دقيقة',
              style: TextStyle(
                fontSize: AppText.caption.sp,
                color: context.colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
