// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  /// The finger is on the SOS button right now.
  bool _fingerDown = false;

  /// The hold finished while the finger was still down. The alert goes out
  /// when the finger is lifted, so the screen is never removed under it.
  bool _holdDone = false;

  /// Stops the alert from going out twice when both paths fire.
  bool _escalated = false;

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
    _holdDone = false;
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
    _fingerDown = true;
    _hold.forward();
  }

  /// Called when the finger goes up or the touch is cancelled.
  void _cancelHold() {
    _fingerDown = false;

    if (_holdDone) {
      _holdDone = false;
      _hold.reset();
      _escalate();
      return;
    }

    if (!_hold.isCompleted) {
      _hold.reset();
    }
  }

  void _onHoldStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _markHoldDone();
  }

  /// The SOS button says the hold is complete.
  void _onActivate() {
    if (_fingerDown) {
      _markHoldDone();
    } else {
      _escalate();
    }
  }

  /// No navigation here: the finger is still on the button.
  void _markHoldDone() {
    if (_holdDone || _escalated) return;
    _holdDone = true;
    unawaited(HapticFeedback.heavyImpact());
    if (mounted) setState(() {});
  }

  void _escalate() {
    if (_escalated) return;
    _escalated = true;
    widget.controller.escalate(isSos: true);
    // Allows a new try if the user comes back to this screen.
    Future<void>.delayed(const Duration(seconds: 2), () {
      _escalated = false;
    });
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
                    onActivate: _onActivate,
                  ),
                ),
                AppGap(AppSpacing.sm),
                Text(
                  _holdDone
                      ? 'سيبي إيدك عشان نجهزلك الرسالة'
                      : 'اضغطي مطولًا ٣ ثواني',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    fontWeight: _holdDone ? FontWeight.w700 : FontWeight.w400,
                    color: _holdDone
                        ? context.colors.primary
                        : context.colors.textMuted,
                  ),
                ),
                AppGap(AppSpacing.lg),
                _EqualButton(
                  child: AppTintedButton(
                    key: TripScreen.fakeCallKey,
                    label: 'مكالمة وهمية',
                    icon: Icons.phone_in_talk,
                    onPressed: () => context.push('/fake-call'),
                  ),
                ),
                AppGap(AppSpacing.md),
                _EqualButton(
                  child: AppPrimaryButton(
                    label: 'وصلت بالسلامة',
                    onPressed: widget.controller.confirmArrival,
                  ),
                ),
                AppGap(AppSpacing.md),
                _EqualButton(
                  child: AppSecondaryButton(
                    label: 'محتاجة وقت إضافي',
                    onPressed: widget.controller.extend,
                  ),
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

/// Gives the three trip buttons the same width and height.
class _EqualButton extends StatelessWidget {
  const _EqualButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, height: 56.h, child: child);
  }
}
