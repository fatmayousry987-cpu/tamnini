/// Source of the current time.
abstract interface class Clock {
  /// Current time, always in UTC.
  DateTime nowUtc();
}

/// Real clock. Uses the system time.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}
