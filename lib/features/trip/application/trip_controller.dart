import 'package:flutter/foundation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/time/clock.dart';
import '../../notifications/domain/notification_scheduler.dart';
import '../../settings/data/settings_store.dart';
import '../data/trip_store.dart';
import '../domain/trip_clock.dart';
import '../domain/trip_state.dart';
import '../domain/trip_transitions.dart';

/// Holds the trip state and moves it through [TripTransitions].
///
/// No Timer and no system clock: time comes only from the injected [Clock].
class TripController extends ChangeNotifier {
  TripController({
    required TripStore store,
    required NotificationScheduler scheduler,
    required Clock clock,
    required SettingsStore settings,
  }) {
    _store = store;
    _scheduler = scheduler;
    _clock = clock;
    _settings = settings;
    _tripClock = TripClock(clock);
  }

  late final TripStore _store;
  late final NotificationScheduler _scheduler;
  late final Clock _clock;
  late final SettingsStore _settings;
  late final TripClock _tripClock;

  TripState _state = const TripIdle();

  TripState get state => _state;

  /// Time math for the screens. Reads from the same [Clock].
  TripClock get tripClock => _tripClock;

  /// True when the demo trip length is used.
  bool get demoMode => _settings.demoMode;

  /// The grace to answer the arrival check: 8 s in demo mode, else 59 s.
  int get graceSeconds => AppConfig.graceSeconds(demo: _settings.demoMode);

  /// The clock time of the last extend, so a double tap adds time once.
  DateTime? _lastExtendAt;

  /// Loads the saved state, recomputes it, then sets the notification.
  Future<void> restore() async {
    final restored = TripTransitions.restoreFromStorage(
      _store.load(),
      nowUtc: _clock.nowUtc(),
      graceSeconds: graceSeconds,
    );
    await _apply(restored);
    await _syncNotification();
  }

  /// Starts a trip with [duration], or the remembered trip length.
  /// Demo mode ignores the picked length and uses the short demo trip.
  Future<void> startTrip({Duration? duration}) async {
    final isDemo = demoMode;
    final chosen = isDemo
        ? const Duration(seconds: AppConfig.demoTripSeconds)
        : duration ?? Duration(minutes: _settings.tripMinutes);
    await _apply(
      TripTransitions.start(
        _state,
        chosen,
        _clock.nowUtc(),
        isDemo: isDemo,
      ),
    );
    await _syncNotification();
  }

  /// Called by the UI when the trip time is over.
  Future<void> onDue() async {
    var next = TripTransitions.tick(_state, _clock.nowUtc());
    if (next is TripArrivalPending && next.graceEndsAt == null) {
      next = next.copyWith(
        graceEndsAt: _clock.nowUtc().add(Duration(seconds: graceSeconds)),
      );
    }
    await _apply(next);
  }

  /// Sets the grace end for an arrival check that has none. Idempotent.
  Future<void> ensureGrace() async {
    final current = _state;
    if (current is! TripArrivalPending || current.graceEndsAt != null) return;
    await _apply(
      current.copyWith(
        graceEndsAt: _clock.nowUtc().add(Duration(seconds: graceSeconds)),
      ),
    );
  }

  /// Opens the alert when the grace time is over. Does nothing before that.
  Future<void> onGraceDue() async {
    final current = _state;
    if (current is! TripArrivalPending) return;
    final graceEndsAt = current.graceEndsAt;
    if (graceEndsAt == null) return;
    if (!_tripClock.isDue(graceEndsAt)) return;
    await escalate();
  }

  /// The user says she arrived. A second call after the first does nothing.
  Future<void> confirmArrival() async {
    final current = _state;
    if (current is! TripActive && current is! TripArrivalPending) return;
    await _apply(TripTransitions.confirmArrival(current));
    await _scheduler.cancelArrivalCheck();
  }

  /// Adds time to the trip and schedules the new end.
  ///
  /// It works from an active trip and from the arrival check. Any other state
  /// does nothing, and a second call at the same clock time adds nothing.
  Future<void> extend() async {
    final current = _state;
    if (current is! TripActive && current is! TripArrivalPending) return;
    final now = _clock.nowUtc();
    if (_lastExtendAt == now) return;
    _lastExtendAt = now;

    final isDemo = _settings.demoMode;
    final duration = isDemo
        ? const Duration(seconds: AppConfig.demoExtendSeconds)
        : const Duration(minutes: AppConfig.defaultExtendMinutes);
    await _apply(TripTransitions.extend(current, duration, now));
    await _scheduler.cancelArrivalCheck();
    final next = _state;
    if (next is TripActive) {
      await _scheduler.scheduleArrivalCheck(next.endsAt);
    }
  }

  /// Opens the alert. [isSos] picks the SOS wording. A second call when the
  /// alert is already open does nothing.
  Future<void> escalate({bool isSos = false}) async {
    final current = _state;
    if (current is! TripActive && current is! TripArrivalPending) return;
    await _apply(TripTransitions.escalate(current, isSos: isSos));
    await _scheduler.cancelArrivalCheck();
  }

  /// Stops the trip.
  Future<void> reset() async {
    await _apply(TripTransitions.reset(_state));
    await _scheduler.cancelArrivalCheck();
  }

  /// One place for every state change: save, then tell the listeners.
  Future<void> _apply(TripState next) async {
    _state = next;
    await _store.save(next);
    notifyListeners();
  }

  /// Keeps the notification in line with the state.
  Future<void> _syncNotification() async {
    final current = _state;
    if (current is TripActive) {
      await _scheduler.scheduleArrivalCheck(current.endsAt);
    } else {
      await _scheduler.cancelArrivalCheck();
    }
  }
}
