import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_state.freezed.dart';

/// Trip state. Only `endsAt` is stored, never remaining time.
@freezed
sealed class TripState with _$TripState {
  const factory TripState.idle() = TripIdle;

  const factory TripState.active({
    required DateTime endsAt,
    @Default(false) bool isDemo,
  }) = TripActive;

  const factory TripState.arrivalPending({
    required DateTime endsAt,
    DateTime? graceEndsAt,
    @Default(false) bool isDemo,
  }) = TripArrivalPending;

  const factory TripState.confirmed() = TripConfirmed;

  const factory TripState.escalated({required DateTime endsAt}) = TripEscalated;
}
