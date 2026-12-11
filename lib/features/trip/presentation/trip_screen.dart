// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/time/clock.dart';
import '../application/trip_controller.dart';
import '../domain/trip_clock.dart';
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
      const Duration(seconds: 1),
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
      appBar: AppBar(title: const Text('الرحلة')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (endsAt != null)
              Text(
                _format(_tripClock.remaining(endsAt)),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: widget.controller.confirmArrival,
              child: const Text('وصلت'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: widget.controller.extend,
              child: const Text('محتاجة وقت إضافي'),
            ),
            const SizedBox(height: 40),
            Center(child: _SosButton(hold: _hold, state: this)),
          ],
        ),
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

/// Hold for a few seconds, with a progress ring.
class _SosButton extends StatelessWidget {
  const _SosButton({required this.hold, required this.state});

  final AnimationController hold;
  final _TripScreenState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        GestureDetector(
          onTapDown: (_) => state._startHold(),
          onTapUp: (_) => state._cancelHold(),
          onTapCancel: state._cancelHold,
          child: SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: hold,
                  builder: (context, _) {
                    return SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        value: hold.value,
                        strokeWidth: 8,
                      ),
                    );
                  },
                ),
                CircleAvatar(
                  radius: 54,
                  backgroundColor: colors.error,
                  child: Text(
                    'طوارئ',
                    style: TextStyle(color: colors.onError, fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'اضغطي مطولًا للطوارئ',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
