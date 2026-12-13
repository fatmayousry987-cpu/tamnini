// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';

/// Onboarding page two: her name. It appears in the message to her family.
class NamePage extends StatelessWidget {
  const NamePage({
    super.key,
    required this.controller,
    required this.showError,
    required this.onSubmitted,
  });

  final TextEditingController controller;

  /// True after she pressed next with an empty field.
  final bool showError;

  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      centerVertically: true,
      children: [
        Text(
          'اسمك إيه؟',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.title.sp,
            fontWeight: FontWeight.w900,
            color: context.colors.primary,
          ),
        ),
        AppGap(AppSpacing.sm),
        Text(
          'هيظهر في الرسالة اللي هتوصل لأهلك',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.body.sp,
            color: context.colors.textMuted,
          ),
        ),
        AppGap(AppSpacing.xl),
        AppCard(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg.w,
            vertical: AppSpacing.sm.h,
          ),
          child: TextField(
            key: const ValueKey('name-field'),
            controller: controller,
            textAlign: TextAlign.start,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmitted(),
            style: TextStyle(
              fontSize: AppText.subtitle.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.text,
            ),
            decoration: InputDecoration(
              labelText: 'الاسم',
              labelStyle: TextStyle(
                fontSize: AppText.caption.sp,
                color: context.colors.textMuted,
              ),
              hintText: 'اكتبي اسمك هنا',
              hintStyle: TextStyle(
                fontSize: AppText.subtitle.sp,
                color: context.colors.textMuted,
              ),
              errorText: showError ? 'اكتبي اسمك الأول' : null,
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: context.colors.primary),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: context.colors.primary, width: 2),
              ),
            ),
          ),
        ),
        AppGap(AppSpacing.md),
        Text(
          'الاسم بيتخزن على موبايلك بس، ومش حد بيشوفه غير لما تبعتي الرسالة بإيدك.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.caption.sp,
            color: context.colors.textMuted,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
