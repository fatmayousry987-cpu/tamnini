import 'package:tamnini/core/time/clock.dart';

/// A clock that the test moves by hand.
class FakeClock implements Clock {
  FakeClock(this._nowUtc);

  DateTime _nowUtc;

  /// Moves the clock forward by [by].
  void advance(Duration by) {
    _nowUtc = _nowUtc.add(by);
  }

  @override
  DateTime nowUtc() => _nowUtc;
}
