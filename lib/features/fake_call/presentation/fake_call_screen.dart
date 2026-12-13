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
/// She taps the green button to answer, or the red one to decline. Ending the
/// call goes back to the trip. The ringtone and the vibration run on the
/// Android side, and stop on answer, on decline, on leave, and when the app
/// goes to the back.
class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({
    super.key,
    required this.callerName,
    required this.soundAndVibration,
    this.clock = const SystemClock(),
    this.ringer = const FakeCallRinger(),
  });

  /// The green answer button.
  static const Key answerKey = ValueKey<String>('fake-call-answer');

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
      backgroundColor: AppColors.callGradientTop,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.callGradientTop, AppColors.callGradientBottom],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.page.w,
                vertical: AppSpacing.xl.h,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.xl.h * 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: _answered
                          ? _inCallChildren()
                          : _ringingChildren(),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: AppSpacing.xl.h),
                      child: _answered
                          ? Center(
                              child: _CallAction(
                                key: FakeCallScreen.endCallKey,
                                color: AppColors.callRed,
                                icon: Icons.call_end,
                                label: 'إنهاء',
                                onPressed: _endCall,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // In RTL the first child sits on the right,
                                // so the green button is on the right.
                                _CallAction(
                                  key: FakeCallScreen.answerKey,
                                  color: AppColors.callGreen,
                                  icon: Icons.call,
                                  label: 'رد',
                                  onPressed: _answer,
                                ),
                                _CallAction(
                                  key: FakeCallScreen.declineKey,
                                  color: AppColors.callRed,
                                  icon: Icons.call_end,
                                  label: 'رفض',
                                  onPressed: _decline,
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _ringingChildren() {
    return [
      _ScreenLabel(text: 'مكالمة واردة'),
      AppGap(AppSpacing.xl),
      _Avatar(name: widget.callerName),
      AppGap(AppSpacing.lg),
      _CallerName(name: widget.callerName),
      AppGap(AppSpacing.xs),
      _CallTypeLabel(text: 'موبايل'),
    ];
  }

  List<Widget> _inCallChildren() {
    return [
      _ScreenLabel(text: 'مكالمة وهمية'),
      AppGap(AppSpacing.xl),
      _Avatar(name: widget.callerName),
      AppGap(AppSpacing.lg),
      _CallerName(name: widget.callerName),
      AppGap(AppSpacing.xs),
      _CallTypeLabel(text: 'موبايل'),
      AppGap(AppSpacing.lg),
      Text(
        _elapsedText,
        key: FakeCallScreen.timerKey,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontSize: AppText.title.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.onPrimary,
        ),
      ),
    ];
  }
}

/// The small line at the top of the call screen.
class _ScreenLabel extends StatelessWidget {
  const _ScreenLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: AppText.button.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.onPrimary.withValues(alpha: 0.9),
      ),
    );
  }
}

/// The big circle with the first letter of the caller name.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '؟' : trimmed.substring(0, 1);

    return Center(
      child: Container(
        width: 152.r,
        height: 152.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.callAvatarFill,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.callAvatarEdge, width: 2.r),
        ),
        child: Text(
          letter,
          style: TextStyle(
            fontSize: 58.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.onPrimary,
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
          fontSize: 30.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimary,
        ),
      ),
    );
  }
}

/// The line under the name, «موبايل».
class _CallTypeLabel extends StatelessWidget {
  const _CallTypeLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: AppText.subtitle.sp,
        fontWeight: FontWeight.w400,
        color: AppColors.onPrimary.withValues(alpha: 0.85),
      ),
    );
  }
}

/// A big round call button with its label under it.
class _CallAction extends StatelessWidget {
  const _CallAction({
    super.key,
    required this.color,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final size = 76.r;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: 34.r, color: AppColors.onPrimary),
            ),
          ),
        ),
        AppGap(AppSpacing.sm),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.button.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.onPrimary,
          ),
        ),
      ],
    );
  }
}
