// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/responsive_page.dart';
import '../utils/arabic_digits.dart';

/// The big two-tone circle of the arrival check screen with the grace time.
class GraceBadge extends StatelessWidget {
  const GraceBadge({super.key, required this.remaining});

  /// Null when there is no grace time, and then it shows `٠٠:٠٠`.
  final Duration? remaining;

  @override
  Widget build(BuildContext context) {
    final left = remaining;

    return Center(
      child: Container(
        width: 200.w,
        height: 200.w,
        decoration: const BoxDecoration(
          color: AppColors.surfaceTint,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            width: 132.w,
            height: 132.w,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 34.r,
                  color: AppColors.onPrimary,
                ),
                AppGap(AppSpacing.xs),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      left == null ? '٠٠:٠٠' : formatClock(left),
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimary,
                      ),
                    ),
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
