import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/trip/domain/trip_progress.dart';

void main() {
  final startedAt = DateTime.utc(2026, 12, 10, 12);
  final endsAt = DateTime.utc(2026, 12, 10, 12, 20);

  test('ring: progress is clamped between zero and one', () {
    // Half of the trip is over.
    expect(
      tripProgress(
        startedAt: startedAt,
        endsAt: endsAt,
        remaining: const Duration(minutes: 10),
      ),
      closeTo(0.5, 0.001),
    );

    // Remaining longer than the whole trip goes to zero.
    expect(
      tripProgress(
        startedAt: startedAt,
        endsAt: endsAt,
        remaining: const Duration(minutes: 40),
      ),
      0,
    );

    // Time over the end goes to one.
    expect(
      tripProgress(
        startedAt: startedAt,
        endsAt: endsAt,
        remaining: Duration.zero,
      ),
      1,
    );

    // No start time, or a start after the end: a full static ring.
    expect(
      tripProgress(startedAt: null, endsAt: endsAt, remaining: Duration.zero),
      1,
    );
    expect(
      tripProgress(
        startedAt: endsAt,
        endsAt: startedAt,
        remaining: const Duration(minutes: 1),
      ),
      1,
    );
  });
}
