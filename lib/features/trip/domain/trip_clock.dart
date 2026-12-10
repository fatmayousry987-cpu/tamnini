import '../../../core/time/clock.dart';

/// Time math for a trip. Pure Dart, the time comes from the injected [Clock].
class TripClock {
  const TripClock(this._clock);

  final Clock _clock;

  /// End time for a trip that lasts [duration].
  DateTime computeEndsAt(Duration duration) {
    return _clock.nowUtc().toUtc().add(duration);
  }

  /// Time left until [endsAt]. Never negative.
  Duration remaining(DateTime endsAt) {
    final left = endsAt.toUtc().difference(_clock.nowUtc());
    return left.isNegative ? Duration.zero : left;
  }

  /// True when [endsAt] is reached or passed.
  bool isDue(DateTime endsAt) {
    return !_clock.nowUtc().isBefore(endsAt.toUtc());
  }
}
