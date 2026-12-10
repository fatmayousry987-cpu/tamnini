import 'package:hive/hive.dart';

import '../domain/trip_state.dart';
import 'trip_codec.dart';

/// Reads and writes the trip state. No clock, no transitions.
class TripStore {
  TripStore(this._box);

  static const String currentKey = 'current';

  final Box<dynamic> _box;

  /// The stored state, or [TripIdle] when nothing is saved.
  TripState load() {
    return TripCodec.decode(_box.get(currentKey));
  }

  /// Saves [s] under `current`.
  Future<void> save(TripState s) async {
    await _box.put(currentKey, TripCodec.encode(s));
  }

  /// Removes the stored state.
  Future<void> clear() async {
    await _box.delete(currentKey);
  }
}
