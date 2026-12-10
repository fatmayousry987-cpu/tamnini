import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/core/time/clock.dart';
import 'package:tamnini/features/trip/domain/trip_clock.dart';

class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  void set(DateTime now) => _now = now;

  @override
  DateTime nowUtc() => _now.toUtc();
}

void main() {
  final start = DateTime.utc(2026, 12, 10, 12);

  test('computeEndsAt adds the duration to now in UTC', () {
    final clock = TripClock(FakeClock(start));
    final endsAt = clock.computeEndsAt(const Duration(minutes: 20));

    expect(endsAt, DateTime.utc(2026, 12, 10, 12, 20));
    expect(endsAt.isUtc, isTrue);
  });

  test('computeEndsAt converts a local now to UTC', () {
    final clock = TripClock(FakeClock(start.toLocal()));
    final endsAt = clock.computeEndsAt(const Duration(minutes: 5));

    expect(endsAt.isUtc, isTrue);
    expect(endsAt, DateTime.utc(2026, 12, 10, 12, 5));
  });

  test('remaining counts down from endsAt', () {
    final fake = FakeClock(start);
    final clock = TripClock(fake);
    final endsAt = DateTime.utc(2026, 12, 10, 12, 20);

    expect(clock.remaining(endsAt), const Duration(minutes: 20));

    fake.set(DateTime.utc(2026, 12, 10, 12, 15));
    expect(clock.remaining(endsAt), const Duration(minutes: 5));
  });

  test('remaining clamps to zero after endsAt', () {
    final fake = FakeClock(DateTime.utc(2026, 12, 10, 13));
    final clock = TripClock(fake);

    expect(
      clock.remaining(DateTime.utc(2026, 12, 10, 12)),
      Duration.zero,
    );
  });

  test('isDue is true before the end is reached and false in the future', () {
    final fake = FakeClock(DateTime.utc(2026, 12, 10, 11, 59));
    final clock = TripClock(fake);
    final endsAt = DateTime.utc(2026, 12, 10, 12);

    expect(clock.isDue(endsAt), isFalse);

    fake.set(endsAt);
    expect(clock.isDue(endsAt), isTrue);

    fake.set(DateTime.utc(2026, 12, 10, 12, 1));
    expect(clock.isDue(endsAt), isTrue);
  });
}
