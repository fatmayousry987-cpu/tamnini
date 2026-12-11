import 'package:go_router/go_router.dart';

import '../../features/arrival_check/presentation/arrival_check_screen.dart';
import '../../features/contacts/data/contacts_store.dart';
import '../../features/escalation/presentation/escalation_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/domain/notification_scheduler.dart';
import '../../features/settings/data/settings_store.dart';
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
      final target = routeForTripState(controller.state);
      if (state.matchedLocation == target) return null;
      return target;
    },
    routes: [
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
        path: '/trip',
        builder: (context, state) =>
            TripScreen(controller: controller, clock: clock),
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
        ),
      ),
    ],
  );
}
