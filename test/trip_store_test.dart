import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/features/trip/data/trip_store.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('trip_store_test');
    await HiveBoxes.initForTest(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  final endsAt = DateTime.utc(2026, 12, 10, 12, 20);

  test('store: save then load returns the same state', () async {
    final store = TripStore(HiveBoxes.tripBox);
    final state = TripActive(endsAt: endsAt, isDemo: true);

    await store.save(state);

    expect(store.load(), state);
  });

  test('store: a new store instance on the same box restores the state',
      () async {
    final state = TripArrivalPending(
      endsAt: endsAt,
      graceEndsAt: DateTime.utc(2026, 12, 10, 12, 21),
    );

    await TripStore(HiveBoxes.tripBox).save(state);

    expect(TripStore(HiveBoxes.tripBox).load(), state);
  });

  test('store: clear returns idle', () async {
    final store = TripStore(HiveBoxes.tripBox);
    await store.save(TripEscalated(endsAt: endsAt));

    await store.clear();

    expect(store.load(), const TripIdle());
  });

  test('store: load on an empty box returns idle', () {
    expect(TripStore(HiveBoxes.tripBox).load(), const TripIdle());
  });

  test('store: stored map has no remaining time key', () async {
    final store = TripStore(HiveBoxes.tripBox);
    await store.save(TripActive(endsAt: endsAt));

    final stored = HiveBoxes.tripBox.get(TripStore.currentKey) as Map;
    final keys = stored.keys.toList();

    expect(keys.contains('endsAt'), isTrue);
    expect(keys.where((k) => '$k'.toLowerCase().contains('remain')), isEmpty);
    expect(keys.where((k) => '$k'.toLowerCase().contains('time')), isEmpty);
  });
}
