import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';
import 'package:tamnini/features/trip/domain/trip_transitions.dart';

void main() {
  final now = DateTime.utc(2026, 12, 10, 12);
  final past = DateTime.utc(2026, 12, 10, 11, 59);
  final future = DateTime.utc(2026, 12, 10, 12, 20);

  group('start', () {
    test('start from idle goes active with endsAt from now', () {
      final next = TripTransitions.start(
        const TripIdle(),
        const Duration(minutes: 20),
        now,
      );

      expect(next, TripActive(endsAt: future, startedAt: now));
    });

    test('transitions: start records startedAt', () {
      final next = TripTransitions.start(
        const TripIdle(),
        const Duration(minutes: 20),
        now,
      ) as TripActive;

      expect(next.startedAt, now);
      expect(next.startedAt!.isUtc, isTrue);
    });

    test('start from confirmed goes active', () {
      final next = TripTransitions.start(
        const TripConfirmed(),
        const Duration(minutes: 20),
        now,
      );

      expect(next, isA<TripActive>());
    });

    test('start from escalated goes active', () {
      final next = TripTransitions.start(
        TripEscalated(endsAt: past),
        const Duration(minutes: 20),
        now,
      );

      expect(next, isA<TripActive>());
    });

    test('start from active keeps the current state', () {
      final current = TripActive(endsAt: future);
      final next = TripTransitions.start(
        current,
        const Duration(minutes: 20),
        now,
      );

      expect(next, same(current));
    });

    test('start from arrivalPending keeps the current state', () {
      final current = TripArrivalPending(endsAt: past);
      final next = TripTransitions.start(
        current,
        const Duration(minutes: 20),
        now,
      );

      expect(next, same(current));
    });

    test('start keeps demo mode', () {
      final next = TripTransitions.start(
        const TripIdle(),
        const Duration(seconds: 30),
        now,
        isDemo: true,
      );

      expect(next, isA<TripActive>().having((s) => s.isDemo, 'isDemo', isTrue));
    });

    test('start: zero duration throws ArgumentError', () {
      expect(
        () => TripTransitions.start(const TripIdle(), Duration.zero, now),
        throwsArgumentError,
      );
    });

    test('start rejects a negative duration', () {
      expect(
        () => TripTransitions.start(
          const TripIdle(),
          const Duration(seconds: -1),
          now,
        ),
        throwsArgumentError,
      );
    });
  });

  group('tick', () {
    test('tick: active becomes arrivalPending exactly at endsAt', () {
      final next = TripTransitions.tick(TripActive(endsAt: now), now);

      expect(next, TripArrivalPending(endsAt: now));
      expect((next as TripArrivalPending).graceEndsAt, isNull);
    });

    test('tick before endsAt keeps active', () {
      final current = TripActive(endsAt: future);
      final next = TripTransitions.tick(current, now);

      expect(next, same(current));
    });

    test('tick on arrivalPending keeps the state', () {
      final current = TripArrivalPending(endsAt: past);
      final next = TripTransitions.tick(current, now);

      expect(next, same(current));
    });
  });

  group('restoreFromStorage', () {
    test('restore: arrivalPending with a future endsAt returns active', () {
      final next = TripTransitions.restoreFromStorage(
        TripArrivalPending(endsAt: future),
        nowUtc: now,
      );

      expect(next, TripActive(endsAt: future));
    });

    test('restore: past endsAt with no grace starts a 59 second grace', () {
      final next = TripTransitions.restoreFromStorage(
        TripActive(endsAt: past),
        nowUtc: now,
      );

      expect(next, isA<TripArrivalPending>());
      final pending = next as TripArrivalPending;
      expect(pending.endsAt, past);
      expect(
        pending.graceEndsAt,
        now.add(const Duration(seconds: 59)),
      );
    });

    test('restore inside the grace period keeps arrivalPending', () {
      final grace = now.add(const Duration(seconds: 30));
      final current = TripArrivalPending(endsAt: past, graceEndsAt: grace);
      final next = TripTransitions.restoreFromStorage(current, nowUtc: now);

      expect(next, TripArrivalPending(endsAt: past, graceEndsAt: grace));
    });

    test('restore: grace already passed returns escalated', () {
      final current = TripArrivalPending(
        endsAt: past,
        graceEndsAt: now.subtract(const Duration(seconds: 1)),
      );
      final next = TripTransitions.restoreFromStorage(current, nowUtc: now);

      expect(next, TripEscalated(endsAt: past));
    });

    test('restore does not start grace while endsAt is in the future', () {
      final next = TripTransitions.restoreFromStorage(
        TripActive(endsAt: future),
        nowUtc: now,
      );

      expect(next, TripActive(endsAt: future));
    });

    test('restore keeps idle, confirmed and escalated unchanged', () {
      expect(
        TripTransitions.restoreFromStorage(const TripIdle(), nowUtc: now),
        const TripIdle(),
      );
      expect(
        TripTransitions.restoreFromStorage(const TripConfirmed(), nowUtc: now),
        const TripConfirmed(),
      );
      expect(
        TripTransitions.restoreFromStorage(
          TripEscalated(endsAt: past),
          nowUtc: now,
        ),
        TripEscalated(endsAt: past),
      );
    });
  });

  group('confirmArrival', () {
    test('confirm from active returns confirmed', () {
      expect(
        TripTransitions.confirmArrival(TripActive(endsAt: future)),
        const TripConfirmed(),
      );
    });

    test('confirm from arrivalPending returns confirmed', () {
      expect(
        TripTransitions.confirmArrival(TripArrivalPending(endsAt: past)),
        const TripConfirmed(),
      );
    });

    test('confirm from idle throws StateError', () {
      expect(
        () => TripTransitions.confirmArrival(const TripIdle()),
        throwsStateError,
      );
    });

    test('confirm from escalated throws StateError', () {
      expect(
        () => TripTransitions.confirmArrival(TripEscalated(endsAt: past)),
        throwsStateError,
      );
    });
  });

  group('escalate', () {
    test('escalate from active keeps endsAt', () {
      expect(
        TripTransitions.escalate(TripActive(endsAt: future)),
        TripEscalated(endsAt: future),
      );
    });

    test('escalate from arrivalPending keeps endsAt', () {
      expect(
        TripTransitions.escalate(TripArrivalPending(endsAt: past)),
        TripEscalated(endsAt: past),
      );
    });

    test('escalate from idle throws StateError', () {
      expect(
        () => TripTransitions.escalate(const TripIdle()),
        throwsStateError,
      );
    });

    test('escalate from confirmed throws StateError', () {
      expect(
        () => TripTransitions.escalate(const TripConfirmed()),
        throwsStateError,
      );
    });
  });

  group('extend', () {
    test('extend from active adds to endsAt', () {
      final next = TripTransitions.extend(
        TripActive(endsAt: future),
        const Duration(minutes: 10),
        now,
      );

      expect(
        next,
        TripActive(endsAt: future.add(const Duration(minutes: 10))),
      );
    });

    test('extend from arrivalPending counts from the later of endsAt and now', () {
      final pending = TripArrivalPending(endsAt: past);
      final next = TripTransitions.extend(
        pending,
        const Duration(minutes: 10),
        now,
      );

      expect(next, TripActive(endsAt: now.add(const Duration(minutes: 10))));
    });

    test('extend from arrivalPending keeps a future endsAt as the base', () {
      final pending = TripArrivalPending(
        endsAt: now.add(const Duration(minutes: 5)),
      );
      final next = TripTransitions.extend(
        pending,
        const Duration(minutes: 10),
        now,
      );

      expect(
        next,
        TripActive(endsAt: now.add(const Duration(minutes: 15))),
      );
    });

    test('transitions: extend keeps startedAt', () {
      final startedAt = now.subtract(const Duration(minutes: 5));
      final fromActive = TripTransitions.extend(
        TripActive(endsAt: future, startedAt: startedAt),
        const Duration(minutes: 10),
        now,
      ) as TripActive;
      final fromPending = TripTransitions.extend(
        TripArrivalPending(endsAt: past, startedAt: startedAt),
        const Duration(minutes: 10),
        now,
      ) as TripActive;

      expect(fromActive.startedAt, startedAt);
      expect(fromPending.startedAt, startedAt);
    });

    test('extend from idle throws StateError', () {
      expect(
        () => TripTransitions.extend(
          const TripIdle(),
          const Duration(minutes: 10),
          now,
        ),
        throwsStateError,
      );
    });

    test('extend from confirmed throws StateError', () {
      expect(
        () => TripTransitions.extend(
          const TripConfirmed(),
          const Duration(minutes: 10),
          now,
        ),
        throwsStateError,
      );
    });

    test('extend from escalated throws StateError', () {
      expect(
        () => TripTransitions.extend(
          TripEscalated(endsAt: past),
          const Duration(minutes: 10),
          now,
        ),
        throwsStateError,
      );
    });
  });

  group('reset', () {
    test('reset from active returns idle', () {
      expect(TripTransitions.reset(TripActive(endsAt: future)), const TripIdle());
    });

    test('reset from confirmed returns idle', () {
      expect(TripTransitions.reset(const TripConfirmed()), const TripIdle());
    });
  });
}
