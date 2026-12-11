// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../application/trip_controller.dart';
import '../domain/trip_clock.dart';
import '../domain/trip_progress.dart';
import '../domain/trip_state.dart';

/// The live trip. Shows the countdown from `endsAt` and the two buttons.
class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.controller, required this.clock});

  final TripController controller;
  final Clock clock;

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
    widget.controller.escalate();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;
    final endsAt = state is TripActive ? state.endsAt : null;

    return Scaffold(
      body: ResponsivePage(
        topPadding: AppSpacing.md.h,
        children: [
          // The map area of the design. No map tiles in this step.
          AspectRatio(
            aspectRatio: 1.35,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFEDE5DC),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    right: 0,
                    left: 0,
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md.w),
                      child: const AppPill(
                        label: 'موقعك بيتسجل عشان يتبعت في الرسالة',
                        icon: Icons.my_location,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.xl.h,
                    right: 0,
                    left: 0,
                    child: Icon(
                      Icons.location_on,
                      size: 44.r,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppGap(AppSpacing.md),
          AppCard(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            child: Column(
              children: [
                Text(
                  'باقي على الوصول',
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    color: AppColors.textMuted,
                  ),
                ),
                AppGap(AppSpacing.sm),
                _ProgressRing(
                  progress: _progress(state),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            endsAt == null
                                ? '٠٠:٠٠'
                                : _format(_tripClock.remaining(endsAt)),
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: AppText.countdown.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        Text(
                          'دقيقة',
                          style: TextStyle(
                            fontSize: AppText.caption.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppGap(AppSpacing.lg),
                Center(child: _SosButton(hold: _hold, state: this)),
                AppGap(AppSpacing.sm),
                Text(
                  'اضغطي مطولًا ٣ ثواني',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: AppColors.textMuted,
                  ),
                ),
                AppGap(AppSpacing.lg),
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

/// The countdown circle. The arc follows the trip progress.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196.w,
      height: 196.w,
      child: CustomPaint(
        painter: _RingPainter(progress: progress, stroke: 6.r),
        child: Center(child: child),
      ),
    );
  }
}

/// Track and arc of the progress ring. State never comes from the arc.
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.stroke});

  final double progress;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(0.0, size.shortestSide / 2 - stroke / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.surfaceTint;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.stroke != stroke;
  }
}

/// Hold for a few seconds, with a progress ring.
class _SosButton extends StatelessWidget {
  const _SosButton({required this.hold, required this.state});

  final AnimationController hold;
  final _TripScreenState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTapDown: (_) => state._startHold(),
      onTapUp: (_) => state._cancelHold(),
      onTapCancel: state._cancelHold,
      child: SizedBox(
        width: 124.w,
        height: 124.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: hold,
              builder: (context, _) {
                return SizedBox(
                  width: 124.w,
                  height: 124.w,
                  child: CircularProgressIndicator(
                    value: hold.value,
                    strokeWidth: 6.r,
                    color: AppColors.primary,
                    backgroundColor: AppColors.surfaceTint,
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
    );
  }
}
