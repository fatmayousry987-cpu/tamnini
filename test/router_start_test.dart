import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/core/router/app_router.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';

void main() {
  final endsAt = DateTime.utc(2026, 12, 11, 12);

  test('start route: first launch with idle goes to onboarding', () {
    expect(routeForStart(const TripIdle(), false, '/'), '/onboarding');
    expect(
      routeForStart(const TripIdle(), false, '/onboarding'),
      '/onboarding',
    );
    expect(
      routeForStart(const TripIdle(), false, '/permissions'),
      '/permissions',
    );

    // The finish of a trip is also a start point.
    expect(routeForStart(const TripConfirmed(), false, '/'), '/onboarding');
  });

  test('start route: finished onboarding with idle goes to home', () {
    expect(routeForStart(const TripIdle(), true, '/'), '/');
    expect(routeForStart(const TripConfirmed(), true, '/'), '/');
  });

  test('start route: an active trip is never sent to onboarding', () {
    expect(routeForStart(TripActive(endsAt: endsAt), false, '/'), '/trip');
    expect(
      routeForStart(TripActive(endsAt: endsAt), false, '/onboarding'),
      '/trip',
    );
    expect(
      routeForStart(TripArrivalPending(endsAt: endsAt), false, '/'),
      '/arrival-check',
    );
    expect(
      routeForStart(TripEscalated(endsAt: endsAt), false, '/'),
      '/escalation',
    );
  });

  test('start route: onboarding pages redirect home once finished', () {
    expect(routeForStart(const TripIdle(), true, '/onboarding'), '/');
    expect(routeForStart(const TripIdle(), true, '/permissions'), '/');
    expect(routeForStart(const TripConfirmed(), true, '/permissions'), '/');
  });

  test('start route: the fake call stays open while a trip runs', () {
    expect(
      routeForStart(TripActive(endsAt: endsAt), true, fakeCallLocation),
      fakeCallLocation,
    );
    // When the time is over the app leaves the call for the arrival check, so
    // the ringtone stops and the alert is not hidden behind the call.
    expect(
      routeForStart(
        TripArrivalPending(endsAt: endsAt),
        true,
        fakeCallLocation,
      ),
      '/arrival-check',
    );
    expect(routeForStart(TripEscalated(endsAt: endsAt), true, '/fake-call'), '/escalation');

    // Without a trip the call is not reachable.
    expect(routeForStart(const TripIdle(), true, fakeCallLocation), '/');
  });

  test('start route: the contacts page stays open on an idle trip', () {
    // The start screen sends her here when no contact is saved.
    expect(routeForStart(const TripIdle(), true, '/contacts'), '/contacts');
    expect(
      routeForStart(const TripConfirmed(), true, '/contacts'),
      '/contacts',
    );
  });

  test('start route: settings stays open on an idle trip', () {
    expect(routeForStart(const TripIdle(), true, '/settings'), '/settings');
    expect(
      routeForStart(const TripConfirmed(), true, '/settings'),
      '/settings',
    );

    // The gear is on the home screen only, so onboarding comes first.
    expect(routeForStart(const TripIdle(), false, '/settings'), '/onboarding');

    // A running trip is never interrupted.
    expect(
      routeForStart(TripActive(endsAt: endsAt), true, '/settings'),
      '/trip',
    );
  });
}
