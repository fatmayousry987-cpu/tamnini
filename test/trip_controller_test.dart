import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/core/config/app_config.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';
import 'package:tamnini/features/trip/application/trip_controller.dart';
import 'package:tamnini/features/trip/data/trip_store.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';

import 'fakes/fake_clock.dart';
import 'fakes/fake_notification_scheduler.dart';

void main() {
  late Directory tempDir;
  late TripStore store;
  late SettingsStore settings;
  late FakeNotificationScheduler scheduler;
  late FakeClock clock;
  late TripController controller;

  final startTime = DateTime.utc(2026, 12, 10, 12);
  final defaultEndsAt = DateTime.utc(2026, 12, 10, 12, 20);

  TripController buildController() {
    return TripController(
      store: store,
      scheduler: scheduler,
      clock: clock,
      settings: settings,
    );
  }

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('trip_controller_test');
    await HiveBoxes.initForTest(tempDir.path);
    store = TripStore(HiveBoxes.tripBox);
    settings = SettingsStore(HiveBoxes.settingsBox);
    scheduler = FakeNotificationScheduler();
    clock = FakeClock(startTime);
    controller = buildController();
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  test('controller: a second confirm or escalate does not throw', () async {
    await controller.startTrip();

    await controller.confirmArrival();
    await controller.confirmArrival();

    expect(controller.state, isA<TripConfirmed>());

    await controller.startTrip();
    await controller.escalate();
    await controller.escalate();

    expect(controller.state, isA<TripEscalated>());
    expect((controller.state as TripEscalated).isSos, isFalse);
  });

  test('controller: escalate from the SOS button keeps the flag', () async {
    await controller.startTrip();

    await controller.escalate(isSos: true);

    expect(controller.state, isA<TripEscalated>());
    expect((controller.state as TripEscalated).isSos, isTrue);
    expect((store.load() as TripEscalated).isSos, isTrue);
  });

  test('controller: start saves an active trip and schedules the arrival check', () async {
    await controller.startTrip();

    final state = controller.state;
    expect(state, isA<TripActive>());
    expect((state as TripActive).endsAt, defaultEndsAt);
    expect(store.load(), isA<TripActive>());
    expect((store.load() as TripActive).endsAt, defaultEndsAt);
    expect(scheduler.scheduledEndsAt, defaultEndsAt);
  });

  test('controller: start with a chosen duration sets endsAt from it', () async {
    await controller.startTrip(duration: const Duration(minutes: 35));

    final state = controller.state;
    expect(state, isA<TripActive>());
    expect((state as TripActive).endsAt, startTime.add(const Duration(minutes: 35)));
    expect(state.startedAt, startTime);
    expect(scheduler.scheduledEndsAt, state.endsAt);

    final demoStart = buildController();
    await settings.setDemoMode(true);
    await demoStart.startTrip(duration: const Duration(minutes: 35));
    final demoState = demoStart.state as TripActive;
    expect(
      demoState.endsAt,
      startTime.add(Duration(seconds: AppConfig.demoTripSeconds)),
    );
  });

  test('controller: restore with a past endsAt starts the grace once', () async {
    await store.save(TripActive(endsAt: startTime.subtract(const Duration(minutes: 5))));

    await controller.restore();

    final first = controller.state;
    expect(first, isA<TripArrivalPending>());
    final grace = (first as TripArrivalPending).graceEndsAt;
    expect(grace, startTime.add(const Duration(seconds: AppConfig.arrivalCheckGraceSeconds)));

    // A second restore must keep the same grace end.
    final second = buildController();
    await second.restore();

    final restored = second.state;
    expect(restored, isA<TripArrivalPending>());
    expect((restored as TripArrivalPending).graceEndsAt, grace);
    expect(scheduler.scheduledEndsAt, isNull);
  });

  test('controller: confirm cancels the scheduled check', () async {
    await controller.startTrip();
    expect(scheduler.scheduledEndsAt, isNotNull);

    await controller.confirmArrival();

    expect(controller.state, isA<TripConfirmed>());
    expect(store.load(), isA<TripConfirmed>());
    expect(scheduler.scheduledEndsAt, isNull);
  });

  test('controller: extend reschedules with the new endsAt', () async {
    await controller.startTrip();

    await controller.extend();

    final expected = defaultEndsAt.add(const Duration(minutes: AppConfig.defaultExtendMinutes));
    final state = controller.state;
    expect(state, isA<TripActive>());
    expect((state as TripActive).endsAt, expected);
    expect(scheduler.scheduledEndsAt, expected);
  });

  test('controller: a second extend at the same time adds nothing', () async {
    await controller.startTrip();

    await controller.extend();
    final endsAt = (controller.state as TripActive).endsAt;
    await controller.extend();

    expect((controller.state as TripActive).endsAt, endsAt);
    expect(endsAt, defaultEndsAt.add(const Duration(minutes: 10)));
    expect(scheduler.scheduledEndsAt, endsAt);
  });

  test('controller: extend outside a trip does nothing', () async {
    await controller.extend();

    expect(controller.state, isA<TripIdle>());
    expect(store.load(), isA<TripIdle>());

    await controller.startTrip();
    await controller.confirmArrival();
    await controller.extend();

    expect(controller.state, isA<TripConfirmed>());
  });

  test('controller: the demo switch gives an 8 second grace', () async {
    await settings.setDemoMode(true);
    await controller.startTrip();

    clock.advance(Duration(seconds: AppConfig.demoTripSeconds));
    await controller.onDue();

    final state = controller.state as TripArrivalPending;
    expect(
      state.graceEndsAt,
      startTime
          .add(const Duration(seconds: AppConfig.demoTripSeconds))
          .add(const Duration(seconds: AppConfig.demoArrivalCheckGraceSeconds)),
    );
  });

  test('controller: escalate cancels the scheduled check', () async {
    await controller.startTrip();

    await controller.escalate();

    expect(controller.state, isA<TripEscalated>());
    expect(store.load(), isA<TripEscalated>());
    expect(scheduler.scheduledEndsAt, isNull);
  });

  test('controller: a new controller on the same box restores the active trip', () async {
    await controller.startTrip();
    await controller.startTrip();

    final second = TripController(
      store: TripStore(HiveBoxes.tripBox),
      scheduler: scheduler,
      clock: clock,
      settings: settings,
    );
    await second.restore();

    final state = second.state;
    expect(state, isA<TripActive>());
    expect((state as TripActive).endsAt, defaultEndsAt);
    expect(scheduler.scheduledEndsAt, defaultEndsAt);
  });

  test('controller: ensure grace sets it once', () async {
    await store.save(
      TripArrivalPending(endsAt: startTime.subtract(const Duration(minutes: 5))),
    );
    await controller.restore();

    final first = controller.state as TripArrivalPending;
    final grace = first.graceEndsAt;
    expect(
      grace,
      startTime.add(
        const Duration(seconds: AppConfig.arrivalCheckGraceSeconds),
      ),
    );

    // A second call must not move the grace end.
    clock.advance(const Duration(seconds: 5));
    await controller.ensureGrace();

    final after = controller.state as TripArrivalPending;
    expect(after.graceEndsAt, grace);
  });

  test('controller: grace due escalates', () async {
    await store.save(
      TripArrivalPending(
        endsAt: startTime.subtract(const Duration(minutes: 5)),
        graceEndsAt: startTime.add(
          const Duration(seconds: AppConfig.arrivalCheckGraceSeconds),
        ),
      ),
    );
    await controller.restore();
    expect(controller.state, isA<TripArrivalPending>());

    clock.advance(
      const Duration(seconds: AppConfig.arrivalCheckGraceSeconds),
    );
    await controller.onGraceDue();

    expect(controller.state, isA<TripEscalated>());
    expect(store.load(), isA<TripEscalated>());
  });

  test('controller: grace not due keeps arrival pending', () async {
    final grace = startTime.add(
      const Duration(seconds: AppConfig.arrivalCheckGraceSeconds),
    );
    await store.save(
      TripArrivalPending(
        endsAt: startTime.subtract(const Duration(minutes: 5)),
        graceEndsAt: grace,
      ),
    );
    await controller.restore();

    clock.advance(const Duration(seconds: 10));
    await controller.onGraceDue();

    final state = controller.state;
    expect(state, isA<TripArrivalPending>());
    expect((state as TripArrivalPending).graceEndsAt, grace);
  });
}
