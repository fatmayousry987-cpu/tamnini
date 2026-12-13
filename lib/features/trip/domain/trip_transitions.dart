import '../../../core/config/app_config.dart';
import 'trip_state.dart';

/// All trip state changes. Pure Dart. Time comes in as a UTC [DateTime].
abstract final class TripTransitions {
  /// Starts a trip. Idle, Confirmed and Escalated go to Active.
  static TripState start(
    TripState current,
    Duration duration,
    DateTime nowUtc, {
    bool isDemo = false,
  }) {
    if (duration <= Duration.zero) {
      throw ArgumentError.value(duration, 'duration', 'Must be longer than zero');
    }
    if (current is TripActive || current is TripArrivalPending) {
      return current;
    }
    final now = nowUtc.toUtc();
    return TripActive(
      endsAt: now.add(duration),
      startedAt: now,
      isDemo: isDemo,
    );
  }

  /// Moves Active to ArrivalPending when `endsAt` is reached.
  static TripState tick(TripState current, DateTime nowUtc) {
    if (current is TripActive && !nowUtc.isBefore(current.endsAt.toUtc())) {
      return TripArrivalPending(
        endsAt: current.endsAt.toUtc(),
        startedAt: current.startedAt,
        isDemo: current.isDemo,
      );
    }
    return current;
  }

  /// Restores a state loaded from storage. `endsAt` is checked first.
  /// [graceSeconds] is the answer time of the arrival check.
  static TripState restoreFromStorage(
    TripState restored, {
    required DateTime nowUtc,
    int graceSeconds = AppConfig.arrivalCheckGraceSeconds,
  }) {
    return switch (restored) {
      TripActive(:final endsAt, :final startedAt, :final isDemo) => _restore(
        endsAt: endsAt,
        startedAt: startedAt,
        isDemo: isDemo,
        graceEndsAt: null,
        nowUtc: nowUtc,
        graceSeconds: graceSeconds,
      ),
      TripArrivalPending(
        :final endsAt,
        :final startedAt,
        :final isDemo,
        :final graceEndsAt,
      ) =>
        _restore(
          endsAt: endsAt,
          startedAt: startedAt,
          isDemo: isDemo,
          graceEndsAt: graceEndsAt,
          nowUtc: nowUtc,
          graceSeconds: graceSeconds,
        ),
      _ => restored,
    };
  }

  /// The user says she arrived.
  static TripState confirmArrival(TripState current) {
    return switch (current) {
      TripActive() || TripArrivalPending() => const TripConfirmed(),
      _ => throw StateError('Cannot confirm arrival from $current'),
    };
  }

  /// Opens the alert screen. [isSos] keeps the reason for the alert.
  static TripState escalate(TripState current, {bool isSos = false}) {
    return switch (current) {
      TripActive(:final endsAt) || TripArrivalPending(:final endsAt) =>
        TripEscalated(endsAt: endsAt.toUtc(), isSos: isSos),
      _ => throw StateError('Cannot escalate from $current'),
    };
  }

  /// Adds [duration] to the trip and goes back to Active.
  static TripState extend(
    TripState current,
    Duration duration,
    DateTime nowUtc,
  ) {
    return switch (current) {
      TripActive(:final endsAt, :final startedAt, :final isDemo) => TripActive(
        endsAt: endsAt.toUtc().add(duration),
        startedAt: startedAt,
        isDemo: isDemo,
      ),
      TripArrivalPending(:final endsAt, :final startedAt, :final isDemo) =>
        TripActive(
          endsAt: _later(endsAt.toUtc(), nowUtc).add(duration),
          startedAt: startedAt,
          isDemo: isDemo,
        ),
      _ => throw StateError('Cannot extend from $current'),
    };
  }

  /// Stops the trip from any state.
  static TripState reset(TripState current) => const TripIdle();

  // (a) Early: endsAt is still in the future, so the trip is Active again.
  // (b) endsAt passed and no grace yet: start the grace period now.
  // (c) Inside the grace period: keep the state as it is.
  // (d) Grace passed, or anything else with a past endsAt: Escalated.
  static TripState _restore({
    required DateTime endsAt,
    required DateTime? startedAt,
    required bool isDemo,
    required DateTime? graceEndsAt,
    required DateTime nowUtc,
    required int graceSeconds,
  }) {
    final ends = endsAt.toUtc();
    final now = nowUtc.toUtc();

    if (now.isBefore(ends)) {
      return TripActive(endsAt: ends, startedAt: startedAt, isDemo: isDemo);
    }

    if (graceEndsAt == null) {
      return TripArrivalPending(
        endsAt: ends,
        startedAt: startedAt,
        graceEndsAt: now.add(Duration(seconds: graceSeconds)),
        isDemo: isDemo,
      );
    }

    final grace = graceEndsAt.toUtc();
    if (now.isBefore(grace)) {
      return TripArrivalPending(
        endsAt: ends,
        startedAt: startedAt,
        graceEndsAt: grace,
        isDemo: isDemo,
      );
    }

    return TripEscalated(endsAt: ends);
  }

  static DateTime _later(DateTime a, DateTime b) => b.isAfter(a) ? b : a;
}
