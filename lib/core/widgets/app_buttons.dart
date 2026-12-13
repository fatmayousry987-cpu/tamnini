// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_palette.dart';
import '../theme/app_theme.dart';

/// The main pill button of the design.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl.w,
          vertical: AppSpacing.lg.h,
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.button.sp,
          fontWeight: FontWeight.w600,
          color: context.colors.onPrimary,
        ),
      ),
    );
  }
}

/// The outlined pill button of the design.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl.w,
          vertical: AppSpacing.lg.h,
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.button.sp,
          fontWeight: FontWeight.w600,
          color: context.colors.primary,
        ),
      ),
    );
  }
}

/// A solid soft-pink pill with a dark rose label and an optional icon.
///
/// The label is at least 16 sp and semibold, and the dark rose text on the
/// pink fill keeps a 6:1 contrast, so the button reads clearly.
class AppTintedButton extends StatelessWidget {
  const AppTintedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// The height in design units, scaled by the screen.
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height.h,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: context.colors.surfaceTint,
          foregroundColor: context.colors.primaryDark,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20.r, color: context.colors.primaryDark),
              SizedBox(width: AppSpacing.sm.w),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppText.button.sp,
                  fontWeight: FontWeight.w600,
                  color: context.colors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The small pink pill of the design, used for hints and labels.
class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    this.icon,
    this.centered = true,
  });

  final String label;
  final IconData? icon;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md.w,
        vertical: AppSpacing.sm.h,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceTint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16.r, color: context.colors.primary),
            SizedBox(width: AppSpacing.xs.w),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: centered ? TextAlign.center : TextAlign.start,
              style: TextStyle(
                fontSize: AppText.caption.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A white rounded card with padding, like the design blocks.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
        border: Border.all(color: context.colors.outline),
      ),
      child: child,
    );
  }
}
