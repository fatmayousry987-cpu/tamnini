/// Progress of a trip from zero to one. Pure Dart, no Flutter import.
///
/// [total] is `endsAt - startedAt`, so it grows after "extend" and the
/// progress moves back a little. Without a start time there is no total,
/// so the ring is full and static.
double tripProgress({
  required DateTime? startedAt,
  required DateTime endsAt,
  required Duration remaining,
}) {
  if (startedAt == null) return 1;

  final total = endsAt.toUtc().difference(startedAt.toUtc());
  if (total <= Duration.zero) return 1;

  final elapsed = total - remaining;
  final value = elapsed.inMicroseconds / total.inMicroseconds;
  if (value < 0) return 0;
  if (value > 1) return 1;
  return value;
}
