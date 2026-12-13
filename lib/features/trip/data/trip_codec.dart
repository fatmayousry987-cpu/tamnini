import '../domain/trip_state.dart';

/// Turns a [TripState] into a plain Map and back. No Hive, no clock.
///
/// Only `endsAt`, `startedAt` and `graceEndsAt` are stored as time.
/// Remaining time is never stored.
abstract final class TripCodec {
  static const String typeKey = 'type';
  static const String endsAtKey = 'endsAt';
  static const String startedAtKey = 'startedAt';
  static const String graceEndsAtKey = 'graceEndsAt';
  static const String isDemoKey = 'isDemo';
  static const String isSosKey = 'isSos';

  static const String idleType = 'idle';
  static const String activeType = 'active';
  static const String arrivalPendingType = 'arrivalPending';
  static const String confirmedType = 'confirmed';
  static const String escalatedType = 'escalated';

  /// Map for storage. Times are UTC ISO 8601 strings.
  static Map<String, dynamic> encode(TripState s) {
    return switch (s) {
      TripIdle() => {typeKey: idleType},
      TripActive(:final endsAt, :final startedAt, :final isDemo) => {
        typeKey: activeType,
        endsAtKey: endsAt.toUtc().toIso8601String(),
        if (startedAt != null)
          startedAtKey: startedAt.toUtc().toIso8601String(),
        isDemoKey: isDemo,
      },
      TripArrivalPending(
        :final endsAt,
        :final startedAt,
        :final graceEndsAt,
        :final isDemo,
      ) =>
        {
          typeKey: arrivalPendingType,
          endsAtKey: endsAt.toUtc().toIso8601String(),
          if (startedAt != null)
            startedAtKey: startedAt.toUtc().toIso8601String(),
          if (graceEndsAt != null)
            graceEndsAtKey: graceEndsAt.toUtc().toIso8601String(),
          isDemoKey: isDemo,
        },
      TripConfirmed() => {typeKey: confirmedType},
      TripEscalated(:final endsAt, :final isSos) => {
        typeKey: escalatedType,
        endsAtKey: endsAt.toUtc().toIso8601String(),
        isSosKey: isSos,
      },
    };
  }

  /// Reads a stored value. Bad input returns [TripIdle]. Never throws.
  static TripState decode(Object? raw) {
    if (raw is! Map) {
      return const TripIdle();
    }

    final type = raw[typeKey];
    if (type is! String) {
      return const TripIdle();
    }

    final endsAt = _parseUtc(raw[endsAtKey]);
    final startedAt = _parseUtc(raw[startedAtKey]);
    final isDemo = raw[isDemoKey] == true;

    switch (type) {
      case idleType:
        return const TripIdle();
      case confirmedType:
        return const TripConfirmed();
      case activeType:
        if (endsAt == null) return const TripIdle();
        return TripActive(
          endsAt: endsAt,
          startedAt: startedAt,
          isDemo: isDemo,
        );
      case arrivalPendingType:
        if (endsAt == null) return const TripIdle();
        final graceEndsAt = _parseUtc(raw[graceEndsAtKey]);
        return TripArrivalPending(
          endsAt: endsAt,
          startedAt: startedAt,
          graceEndsAt: graceEndsAt,
          isDemo: isDemo,
        );
      case escalatedType:
        if (endsAt == null) return const TripIdle();
        // An old record has no isSos, so it reads as a normal alert.
        return TripEscalated(endsAt: endsAt, isSos: raw[isSosKey] == true);
      default:
        return const TripIdle();
    }
  }

  static DateTime? _parseUtc(Object? value) {
    if (value is! String) return null;
    try {
      return DateTime.parse(value).toUtc();
    } on FormatException {
      return null;
    }
  }
}
