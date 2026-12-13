import 'package:go_router/go_router.dart';

import '../../features/arrival_check/presentation/arrival_check_screen.dart';
import '../../features/contacts/data/contacts_store.dart';
import '../../features/escalation/presentation/escalation_screen.dart';
import '../../features/fake_call/presentation/fake_call_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/contacts_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/permissions_screen.dart';
import '../../features/notifications/domain/notification_scheduler.dart';
import '../../features/settings/data/settings_store.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/trip/application/trip_controller.dart';
import '../../features/trip/domain/trip_state.dart';
import '../../features/trip/presentation/trip_screen.dart';
import '../time/clock.dart';

/// The only place that turns a trip state into a route.
String routeForTripState(TripState state) {
  return switch (state) {
    TripIdle() || TripConfirmed() => '/',
    TripActive() => '/trip',
    TripArrivalPending() => '/arrival-check',
    TripEscalated() => '/escalation',
  };
}

/// The first-launch routes.
const List<String> onboardingLocations = [
  '/onboarding',
  '/permissions',
  '/contacts',
];

/// The routes that stay open while no trip is running.
const List<String> extraLocations = ['/settings'];

/// The simulated call. It opens over a running trip and never changes it.
const String fakeCallLocation = '/fake-call';

/// The route the app must show when a trip is idle or confirmed.
///
/// A first launch goes to onboarding. A running trip is never interrupted,
/// so other states keep their own route. Once onboarding is done, the two
/// onboarding routes fall back to the normal route of the state.
String routeForStart(TripState state, bool onboardingDone, String location) {
  final normal = routeForTripState(state);
  final startable = state is TripIdle || state is TripConfirmed;

  if (!onboardingDone && startable) {
    return onboardingLocations.contains(location) ? location : '/onboarding';
  }
  if (startable && extraLocations.contains(location)) return location;
  // The call is opened from the trip, so it stays open while the trip runs.
  // A call that is on screen when the time is over closes to the arrival
  // check, because the state then keeps its own route.
  if (location == fakeCallLocation &&
      (state is TripActive || state is TripArrivalPending)) {
    return location;
  }
  return normal;
}

/// Builds the router. Every state change moves the app to its screen.
GoRouter createRouter({
  required TripController controller,
  required ContactsStore contactsStore,
  required SettingsStore settingsStore,
  required NotificationScheduler notifications,
  required Clock clock,
}) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: controller,
    redirect: (context, state) {
      final target = routeForStart(
        controller.state,
        settingsStore.onboardingDone,
        state.matchedLocation,
      );
      if (state.matchedLocation == target) return null;
      return target;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            OnboardingScreen(settingsStore: settingsStore),
      ),
      GoRoute(
        path: '/permissions',
        builder: (context, state) =>
            PermissionsScreen(notifications: notifications),
      ),
      GoRoute(
        path: '/contacts',
        builder: (context, state) => ContactsScreen(
          contactsStore: contactsStore,
          settingsStore: settingsStore,
        ),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => HomeScreen(
          controller: controller,
          contactsStore: contactsStore,
          settingsStore: settingsStore,
          notifications: notifications,
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => SettingsScreen(
          settingsStore: settingsStore,
          contactsStore: contactsStore,
        ),
      ),
      GoRoute(
        path: '/trip',
        builder: (context, state) =>
            TripScreen(controller: controller, clock: clock),
      ),
      GoRoute(
        path: fakeCallLocation,
        builder: (context, state) => FakeCallScreen(
          callerName: settingsStore.fakeCallName,
          soundAndVibration: settingsStore.fakeCallSound,
          clock: clock,
        ),
      ),
      GoRoute(
        path: '/arrival-check',
        builder: (context, state) =>
            ArrivalCheckScreen(controller: controller, clock: clock),
      ),
      GoRoute(
        path: '/escalation',
        builder: (context, state) => EscalationScreen(
          controller: controller,
          contactsStore: contactsStore,
          settingsStore: settingsStore,
        ),
      ),
    ],
  );
}
