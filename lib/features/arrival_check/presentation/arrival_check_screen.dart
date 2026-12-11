// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../trip/application/trip_controller.dart';
import '../../trip/domain/trip_clock.dart';
import '../../trip/domain/trip_state.dart';

/// Asks the user if she arrived, with the grace countdown.
class ArrivalCheckScreen extends StatefulWidget {
  const ArrivalCheckScreen({
    super.key,
    required this.controller,
    required this.clock,
  });

  final TripController controller;
  final Clock clock;

  @override
  State<ArrivalCheckScreen> createState() => _ArrivalCheckScreenState();
}

class _ArrivalCheckScreenState extends State<ArrivalCheckScreen> {
  late final TripClock _tripClock;
  StreamSubscription<int>? _ticker;
  bool _graceSent = false;

  @override
  void initState() {
    super.initState();
    _tripClock = widget.controller.tripClock;
    widget.controller.ensureGrace();
    _ticker = Stream<int>.periodic(
      const Duration(seconds: 1),
      (count) => count,
    ).listen((_) => _tick());
    _tick();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    // Repaint only.
    setState(() {});
    final state = widget.controller.state;
    if (state is TripArrivalPending) {
      final graceEndsAt = state.graceEndsAt;
      if (graceEndsAt == null || _graceSent) return;
      if (_tripClock.isDue(graceEndsAt)) {
        _graceSent = true;
        widget.controller.onGraceDue();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;
    final graceEndsAt = state is TripArrivalPending
        ? state.graceEndsAt
        : null;

    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        children: [
          Text(
            'انتِ كويسة؟',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
          AppGap(AppSpacing.xl),
          Center(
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
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm.w,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            graceEndsAt == null
                                ? '٠٠:٠٠'
                                : _format(_tripClock.remaining(graceEndsAt)),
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
          ),
          AppGap(AppSpacing.xl),
          Text(
            'وقت المشوار خلص',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          AppGap(AppSpacing.sm),
          Text(
            'أكدي إنك وصلتي بالسلامة',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: AppColors.textMuted,
            ),
          ),
          AppGap(AppSpacing.xl),
          AppPrimaryButton(
            label: 'أيوه، وصلت',
            onPressed: widget.controller.confirmArrival,
          ),
          AppGap(AppSpacing.md),
          AppSecondaryButton(
            label: 'لسه في الطريق · زوّدي الوقت',
            onPressed: widget.controller.extend,
          ),
          AppGap(AppSpacing.lg),
          const Center(
            child: AppPill(label: 'هنفتحلك شاشة التنبيه بعد ٥٩ ثانية'),
          ),
        ],
      ),
    );
  }

  /// Minutes and seconds in Arabic-Indic digits.
  static String _format(Duration left) {
    final minutes = left.inMinutes.toString().padLeft(2, '0');
    final seconds = (left.inSeconds % 60).toString().padLeft(2, '0');
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final text = '$minutes:$seconds';
    final buffer = StringBuffer();
    for (final char in text.split('')) {
      final index = western.indexOf(char);
      buffer.write(index == -1 ? char : arabic[index]);
    }
    return buffer.toString();
  }
}
