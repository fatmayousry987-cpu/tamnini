// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/trip_countdown.dart';
import '../application/trip_controller.dart';
import '../domain/trip_clock.dart';
import '../domain/trip_progress.dart';
import '../domain/trip_state.dart';

/// The live trip. Shows the countdown from `endsAt` and the two buttons.
class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.controller, required this.clock});

  final TripController controller;
  final Clock clock;

  /// The simulated call button.
  static const Key fakeCallKey = ValueKey<String>('trip-fake-call');

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold;
  late final TripClock _tripClock;

  /// Repaints the screen. It never decides the state.
  StreamSubscription<int>? _ticker;

  bool _dueSent = false;

  @override
  void initState() {
    super.initState();
    _tripClock = TripClock(widget.clock);
    _hold = AnimationController(
      vsync: this,
      duration: const Duration(seconds: AppConfig.sosHoldSeconds),
    )..addStatusListener(_onHoldStatus);
    _ticker = Stream<int>.periodic(
      const Duration(milliseconds: 250),
      (count) => count,
    ).listen((_) => _tick());
    _tick();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _hold.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    // Repaint only.
    setState(() {});
    final state = widget.controller.state;
    if (state is TripActive && !_dueSent && _tripClock.isDue(state.endsAt)) {
      _dueSent = true;
      widget.controller.onDue();
    }
  }

  void _startHold() {
    _hold.forward();
  }

  void _cancelHold() {
    if (!_hold.isCompleted) {
      _hold.reset();
    }
  }

  void _onHoldStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _hold.reset();
    widget.controller.escalate(isSos: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;
    final endsAt = state is TripActive ? state.endsAt : null;

    return Scaffold(
      body: ResponsivePage(
        topPadding: AppSpacing.md.h,
        children: [
          AppCard(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            child: Column(
              children: [
                Text(
                  'باقي على الوصول',
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    color: context.colors.textMuted,
                  ),
                ),
                AppGap(AppSpacing.sm),
                TripCountdown(
                  remaining: endsAt == null
                      ? null
                      : _tripClock.remaining(endsAt),
                  progress: _progress(state),
                ),
                AppGap(AppSpacing.lg),
                Center(
                  child: SosButton(
                    hold: _hold,
                    onHoldStart: _startHold,
                    onHoldEnd: _cancelHold,
                    onActivate: () => widget.controller.escalate(isSos: true),
                  ),
                ),
                AppGap(AppSpacing.sm),
                Text(
                  'اضغطي مطولًا ٣ ثواني',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: context.colors.textMuted,
                  ),
                ),
                AppGap(AppSpacing.lg),
                AppTintedButton(
                  key: TripScreen.fakeCallKey,
                  label: 'مكالمة وهمية',
                  icon: Icons.phone_in_talk,
                  onPressed: () => context.push('/fake-call'),
                ),
                AppGap(AppSpacing.md),
                AppPrimaryButton(
                  label: 'وصلت بالسلامة',
                  onPressed: widget.controller.confirmArrival,
                ),
                AppGap(AppSpacing.md),
                AppSecondaryButton(
                  label: 'محتاجة وقت إضافي',
                  onPressed: widget.controller.extend,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Ring progress from the start time. Full when there is no start time.
  double _progress(TripState state) {
    if (state is! TripActive) return 1;
    return tripProgress(
      startedAt: state.startedAt,
      endsAt: state.endsAt,
      remaining: _tripClock.remaining(state.endsAt),
    );
  }
}
