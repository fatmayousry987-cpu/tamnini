// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/time/clock.dart';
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
      appBar: AppBar(title: const Text('تأكيد الوصول')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'وصلتي؟',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (graceEndsAt != null)
              Text(
                _format(_tripClock.remaining(graceEndsAt)),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium,
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: widget.controller.confirmArrival,
              child: const Text('أنا بخير'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: widget.controller.extend,
              child: const Text('محتاجة وقت إضافي'),
            ),
            const SizedBox(height: 24),
            Text(
              'لو ما ردّيتيش هتفتحلك شاشة الطوارئ',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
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
