import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/trip/data/trip_codec.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';

void main() {
  final endsAt = DateTime.utc(2026, 12, 10, 12, 20);
  final graceEndsAt = DateTime.utc(2026, 12, 10, 12, 21);

  test('codec: active roundtrip keeps endsAt in UTC', () {
    final raw = TripCodec.encode(TripActive(endsAt: endsAt));
    final back = TripCodec.decode(raw) as TripActive;

    expect(back.endsAt, endsAt);
    expect(back.endsAt.isUtc, isTrue);
    expect(raw[TripCodec.endsAtKey], endsAt.toIso8601String());
  });

  test('codec: arrivalPending roundtrip keeps graceEndsAt', () {
    final raw = TripCodec.encode(
      TripArrivalPending(endsAt: endsAt, graceEndsAt: graceEndsAt),
    );
    final back = TripCodec.decode(raw) as TripArrivalPending;

    expect(back.endsAt, endsAt);
    expect(back.graceEndsAt, graceEndsAt);
    expect(raw.containsKey(TripCodec.graceEndsAtKey), isTrue);
  });

  test('codec: arrivalPending without grace leaves the key out', () {
    final raw = TripCodec.encode(TripArrivalPending(endsAt: endsAt));

    expect(raw.containsKey(TripCodec.graceEndsAtKey), isFalse);
    expect(
      (TripCodec.decode(raw) as TripArrivalPending).graceEndsAt,
      isNull,
    );
  });

  test('codec: startedAt roundtrip stays UTC', () {
    final startedAt = DateTime.utc(2026, 12, 10, 12);
    final raw = TripCodec.encode(
      TripActive(endsAt: endsAt, startedAt: startedAt),
    );
    final back = TripCodec.decode(raw) as TripActive;

    expect(raw[TripCodec.startedAtKey], startedAt.toIso8601String());
    expect(back.startedAt, startedAt);
    expect(back.startedAt!.isUtc, isTrue);

    final pending = TripCodec.decode(
      TripCodec.encode(
        TripArrivalPending(endsAt: endsAt, startedAt: startedAt),
      ),
    ) as TripArrivalPending;
    expect(pending.startedAt, startedAt);
  });

  test('codec: old data without startedAt still loads', () {
    final active = TripCodec.decode({
      TripCodec.typeKey: TripCodec.activeType,
      TripCodec.endsAtKey: endsAt.toIso8601String(),
      TripCodec.isDemoKey: false,
    });
    final pending = TripCodec.decode({
      TripCodec.typeKey: TripCodec.arrivalPendingType,
      TripCodec.endsAtKey: endsAt.toIso8601String(),
      TripCodec.graceEndsAtKey: graceEndsAt.toIso8601String(),
    });

    expect(active, isA<TripActive>());
    expect((active as TripActive).startedAt, isNull);
    expect(active.endsAt, endsAt);
    expect(pending, isA<TripArrivalPending>());
    expect((pending as TripArrivalPending).startedAt, isNull);
    expect(pending.graceEndsAt, graceEndsAt);
  });

  test('codec: demo flag survives roundtrip', () {
    final active = TripCodec.decode(
      TripCodec.encode(TripActive(endsAt: endsAt, isDemo: true)),
    ) as TripActive;
    final pending = TripCodec.decode(
      TripCodec.encode(
        TripArrivalPending(
          endsAt: endsAt,
          graceEndsAt: graceEndsAt,
          isDemo: true,
        ),
      ),
    ) as TripArrivalPending;

    expect(active.isDemo, isTrue);
    expect(pending.isDemo, isTrue);
  });

  test('codec: idle and confirmed roundtrip', () {
    expect(TripCodec.decode(TripCodec.encode(const TripIdle())), const TripIdle());
    expect(
      TripCodec.decode(TripCodec.encode(const TripConfirmed())),
      const TripConfirmed(),
    );
  });

  test('codec: the sos flag survives a roundtrip', () {
    final endsAt = DateTime.utc(2026, 12, 11, 12);

    final back = TripCodec.decode(
      TripCodec.encode(TripEscalated(endsAt: endsAt, isSos: true)),
    );

    expect(back, TripEscalated(endsAt: endsAt, isSos: true));
    expect((back as TripEscalated).isSos, isTrue);
  });

  test('codec: an old escalated record reads as a normal alert', () {
    final endsAt = DateTime.utc(2026, 12, 11, 12);
    final back = TripCodec.decode({
      'type': 'escalated',
      'endsAt': endsAt.toIso8601String(),
    });

    expect(back, TripEscalated(endsAt: endsAt));
    expect((back as TripEscalated).isSos, isFalse);
  });

  test('codec: escalated roundtrip keeps endsAt', () {
    final back = TripCodec.decode(
      TripCodec.encode(TripEscalated(endsAt: endsAt)),
    );

    expect(back, TripEscalated(endsAt: endsAt));
  });

  test('codec: garbage input returns idle', () {
    expect(TripCodec.decode(null), const TripIdle());
    expect(TripCodec.decode('nonsense'), const TripIdle());
    expect(TripCodec.decode(42), const TripIdle());
    expect(TripCodec.decode(<Object?>[]), const TripIdle());
    expect(TripCodec.decode({'type': 'unknown'}), const TripIdle());
    expect(TripCodec.decode({'noType': true}), const TripIdle());
  });

  test('codec: missing endsAt returns idle', () {
    expect(TripCodec.decode({'type': 'active'}), const TripIdle());
    expect(
      TripCodec.decode({'type': 'arrivalPending', 'graceEndsAt': graceEndsAt}),
      const TripIdle(),
    );
    expect(TripCodec.decode({'type': 'escalated'}), const TripIdle());
  });

  test('codec: unparsable date returns idle', () {
    expect(
      TripCodec.decode({'type': 'active', 'endsAt': 'not a date'}),
      const TripIdle(),
    );
    expect(
      TripCodec.decode({'type': 'active', 'endsAt': 123}),
      const TripIdle(),
    );
  });
}
