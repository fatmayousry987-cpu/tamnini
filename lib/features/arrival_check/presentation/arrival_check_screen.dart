// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../shared/utils/arabic_digits.dart';
import '../../../shared/widgets/grace_badge.dart';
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
    final graceEndsAt = state is TripArrivalPending ? state.graceEndsAt : null;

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
              color: context.colors.primary,
            ),
          ),
          AppGap(AppSpacing.xl),
          GraceBadge(
            remaining: graceEndsAt == null
                ? null
                : _tripClock.remaining(graceEndsAt),
          ),
          AppGap(AppSpacing.xl),
          Text(
            'وقت المشوار خلص',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: context.colors.text,
            ),
          ),
          AppGap(AppSpacing.sm),
          Text(
            'أكدي إنك وصلتي بالسلامة',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: context.colors.textMuted,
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
          Center(
            child: AppPill(
              label:
                  'هنفتحلك شاشة التنبيه بعد '
                  '${arabicDigits(AppConfig.arrivalCheckGraceSeconds.toString())} '
                  'ثانية',
            ),
          ),
        ],
      ),
    );
  }
}
