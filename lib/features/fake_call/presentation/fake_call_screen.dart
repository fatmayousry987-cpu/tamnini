// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../shared/utils/arabic_digits.dart';
import '../data/fake_call_ringer.dart';

/// The simulated incoming call. It never touches the phone's call system.
///
/// She slides the handle to answer, or taps decline. Ending the call goes back
/// to the trip. The ringtone and the vibration run on the Android side, and
/// stop on answer, on decline, on leave, and when the app goes to the back.
class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({
    super.key,
    required this.callerName,
    required this.soundAndVibration,
    this.clock = const SystemClock(),
    this.ringer = const FakeCallRinger(),
  });

  /// The slide track, for tests.
  static const Key answerTrackKey = ValueKey<String>('fake-call-track');

  /// The round handle she drags.
  static const Key answerHandleKey = ValueKey<String>('fake-call-handle');

  static const Key declineKey = ValueKey<String>('fake-call-decline');
  static const Key endCallKey = ValueKey<String>('fake-call-end');
  static const Key timerKey = ValueKey<String>('fake-call-timer');

  final String callerName;

  /// False when she turned sound and vibration off in the settings.
  final bool soundAndVibration;

  final Clock clock;
  final FakeCallRinger ringer;

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen>
    with WidgetsBindingObserver {
  bool _answered = false;
  DateTime? _answeredAt;
  Timer? _ticker;

  /// True while the phone side is ringing, so it is stopped once.
  bool _ringing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.soundAndVibration) {
      _ringing = true;
      unawaited(widget.ringer.start());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopRinging();
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The phone must never ring while the app is in the back.
    if (state != AppLifecycleState.resumed) _stopRinging();
  }

  void _stopRinging() {
    if (!_ringing) return;
    _ringing = false;
    unawaited(widget.ringer.stop());
  }

  void _decline() {
    _stopRinging();
    Navigator.of(context).maybePop();
  }

  void _answer() {
    if (_answered) return;
    _stopRinging();
    setState(() {
      _answered = true;
      _answeredAt = widget.clock.nowUtc();
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _endCall() {
    _stopRinging();
    _ticker?.cancel();
    Navigator.of(context).maybePop();
  }

  /// mm:ss since she answered, with Arabic-Indic digits.
  String get _elapsedText {
    final answeredAt = _answeredAt;
    if (answeredAt == null) return '٠٠:٠٠';
    final elapsed = widget.clock.nowUtc().difference(answeredAt);
    final seconds = elapsed.inSeconds < 0 ? 0 : elapsed.inSeconds;
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return arabicDigits('$minutes:$rest');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.callBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.page.w,
              vertical: AppSpacing.lg.h,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.lg.h * 2,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _answered
                    ? _inCallChildren()
                    : _ringingChildren(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _ringingChildren() {
    return [
      Text(
        'مكالمة واردة',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.body.sp,
          color: AppColors.onPrimary.withValues(alpha: 0.75),
        ),
      ),
      AppGap(AppSpacing.xxl),
      _Avatar(name: widget.callerName),
      AppGap(AppSpacing.lg),
      _CallerName(name: widget.callerName),
      AppGap(AppSpacing.xs),
      Text(
        'موبايل',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.caption.sp,
          color: AppColors.onPrimary.withValues(alpha: 0.7),
        ),
      ),
      AppGap(AppSpacing.xxl),
      _SlideToAnswer(onAnswered: _answer),
      AppGap(AppSpacing.lg),
      _RoundCallButton(
        key: FakeCallScreen.declineKey,
        color: AppColors.callRed,
        icon: Icons.close,
        tooltip: 'رفض',
        onPressed: _decline,
      ),
      AppGap(AppSpacing.xs),
      Text(
        'رفض',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.caption.sp,
          color: AppColors.onPrimary.withValues(alpha: 0.85),
        ),
      ),
    ];
  }

  List<Widget> _inCallChildren() {
    return [
      Text(
        'مكالمة وهمية',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.body.sp,
          color: AppColors.onPrimary.withValues(alpha: 0.75),
        ),
      ),
      AppGap(AppSpacing.xxl),
      _Avatar(name: widget.callerName),
      AppGap(AppSpacing.lg),
      _CallerName(name: widget.callerName),
      AppGap(AppSpacing.xs),
      Text(
        'موبايل',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.caption.sp,
          color: AppColors.onPrimary.withValues(alpha: 0.7),
        ),
      ),
      AppGap(AppSpacing.lg),
      Text(
        _elapsedText,
        key: FakeCallScreen.timerKey,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontSize: AppText.title.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimary,
        ),
      ),
      AppGap(AppSpacing.xxl),
      _RoundCallButton(
        key: FakeCallScreen.endCallKey,
        color: AppColors.callRed,
        icon: Icons.call_end,
        tooltip: 'إنهاء',
        onPressed: _endCall,
      ),
      AppGap(AppSpacing.xs),
      Text(
        'إنهاء',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppText.caption.sp,
          color: AppColors.onPrimary.withValues(alpha: 0.85),
        ),
      ),
    ];
  }
}

/// The big pink circle with the first letter of the caller name.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '؟' : trimmed.substring(0, 1);

    return Center(
      child: Container(
        width: 156.r,
        height: 156.r,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.callAvatarRing,
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 130.r,
          height: 130.r,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.callAvatar,
            shape: BoxShape.circle,
          ),
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 54.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.callBackground,
            ),
          ),
        ),
      ),
    );
  }
}

/// The caller name, large, on one line.
class _CallerName extends StatelessWidget {
  const _CallerName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 1,
        style: TextStyle(
          fontSize: AppText.title.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.onPrimary,
        ),
      ),
    );
  }
}

/// A round call action with its label under it.
class _RoundCallButton extends StatelessWidget {
  const _RoundCallButton({
    super.key,
    required this.color,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Color color;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 30.r),
        color: AppColors.onPrimary,
        style: IconButton.styleFrom(
          backgroundColor: color,
          fixedSize: Size(64.r, 64.r),
          shape: const CircleBorder(),
        ),
      ),
    );
  }
}

/// The track with the text «اسحبي للرد» and the handle she drags to answer.
class _SlideToAnswer extends StatefulWidget {
  const _SlideToAnswer({required this.onAnswered});

  final VoidCallback onAnswered;

  @override
  State<_SlideToAnswer> createState() => _SlideToAnswerState();
}

class _SlideToAnswerState extends State<_SlideToAnswer> {
  /// How far the handle went, from 0 at the start to 1 at the end.
  double _fraction = 0;

  /// The answer point: most of the track, so a light touch does not answer.
  static const double _answerAt = 0.85;

  void _onDrag(DragUpdateDetails details, double travel) {
    if (travel <= 0) return;
    // Right to left: a left drag grows the fraction.
    final next = (_fraction - details.delta.dx / travel).clamp(0.0, 1.0);
    setState(() => _fraction = next);
    if (next >= _answerAt) {
      setState(() => _fraction = 1);
      widget.onAnswered();
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if (_fraction < _answerAt) setState(() => _fraction = 0);
  }

  @override
  Widget build(BuildContext context) {
    final height = 60.h;
    final handle = 52.r;
    final inset = 4.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final travel = constraints.maxWidth - handle - inset * 2;
        return SizedBox(
          key: FakeCallScreen.answerTrackKey,
          height: height,
          width: double.infinity,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (details) => _onDrag(details, travel),
            onHorizontalDragEnd: _onDragEnd,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.callTrack,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    'اسحبي للرد',
                    style: TextStyle(
                      fontSize: AppText.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
                Positioned.directional(
                  textDirection: TextDirection.rtl,
                  start: inset + _fraction * travel,
                  top: (height - handle) / 2,
                  child: GestureDetector(
                    key: FakeCallScreen.answerHandleKey,
                    onHorizontalDragUpdate: (details) =>
                        _onDrag(details, travel),
                    onHorizontalDragEnd: _onDragEnd,
                    child: Container(
                      width: handle,
                      height: handle,
                      decoration: const BoxDecoration(
                        color: AppColors.callGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.call,
                        size: 26.r,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
