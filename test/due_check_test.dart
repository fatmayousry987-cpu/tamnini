import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/core/router/app_router.dart';
import 'package:tamnini/features/trip/domain/trip_clock.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';

void main() {
  final endsAt = DateTime.utc(2026, 12, 13, 12);

  test('due check: a running trip is due at its end time, not before', () {
    final active = TripActive(endsAt: endsAt);

    expect(isActiveTripDue(active, endsAt.subtract(const Duration(seconds: 1))), isFalse);
    expect(isActiveTripDue(active, endsAt), isTrue);
    expect(isActiveTripDue(active, endsAt.add(const Duration(minutes: 3))), isTrue);
  });

  test('due check: only a running trip can be due', () {
    final now = endsAt.add(const Duration(minutes: 3));

    expect(isActiveTripDue(const TripIdle(), now), isFalse);
    expect(isActiveTripDue(const TripConfirmed(), now), isFalse);
    expect(isActiveTripDue(TripArrivalPending(endsAt: endsAt), now), isFalse);
    expect(isActiveTripDue(TripEscalated(endsAt: endsAt), now), isFalse);
  });

  test('due check: the fake call closes to the arrival check', () {
    // The app level check moves the state to the arrival check, and the router
    // then leaves the call, which stops the ringtone.
    expect(
      routeForStart(TripActive(endsAt: endsAt), true, fakeCallLocation),
      fakeCallLocation,
    );
    expect(
      routeForStart(
        TripArrivalPending(endsAt: endsAt),
        true,
        fakeCallLocation,
      ),
      '/arrival-check',
    );
  });
}
