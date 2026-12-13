// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TripState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TripState()';
}


}

/// @nodoc
class $TripStateCopyWith<$Res>  {
$TripStateCopyWith(TripState _, $Res Function(TripState) __);
}


/// Adds pattern-matching-related methods to [TripState].
extension TripStatePatterns on TripState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TripIdle value)?  idle,TResult Function( TripActive value)?  active,TResult Function( TripArrivalPending value)?  arrivalPending,TResult Function( TripConfirmed value)?  confirmed,TResult Function( TripEscalated value)?  escalated,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TripIdle() when idle != null:
return idle(_that);case TripActive() when active != null:
return active(_that);case TripArrivalPending() when arrivalPending != null:
return arrivalPending(_that);case TripConfirmed() when confirmed != null:
return confirmed(_that);case TripEscalated() when escalated != null:
return escalated(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TripIdle value)  idle,required TResult Function( TripActive value)  active,required TResult Function( TripArrivalPending value)  arrivalPending,required TResult Function( TripConfirmed value)  confirmed,required TResult Function( TripEscalated value)  escalated,}){
final _that = this;
switch (_that) {
case TripIdle():
return idle(_that);case TripActive():
return active(_that);case TripArrivalPending():
return arrivalPending(_that);case TripConfirmed():
return confirmed(_that);case TripEscalated():
return escalated(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TripIdle value)?  idle,TResult? Function( TripActive value)?  active,TResult? Function( TripArrivalPending value)?  arrivalPending,TResult? Function( TripConfirmed value)?  confirmed,TResult? Function( TripEscalated value)?  escalated,}){
final _that = this;
switch (_that) {
case TripIdle() when idle != null:
return idle(_that);case TripActive() when active != null:
return active(_that);case TripArrivalPending() when arrivalPending != null:
return arrivalPending(_that);case TripConfirmed() when confirmed != null:
return confirmed(_that);case TripEscalated() when escalated != null:
return escalated(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( DateTime endsAt,  DateTime? startedAt,  bool isDemo)?  active,TResult Function( DateTime endsAt,  DateTime? startedAt,  DateTime? graceEndsAt,  bool isDemo)?  arrivalPending,TResult Function()?  confirmed,TResult Function( DateTime endsAt,  bool isSos)?  escalated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TripIdle() when idle != null:
return idle();case TripActive() when active != null:
return active(_that.endsAt,_that.startedAt,_that.isDemo);case TripArrivalPending() when arrivalPending != null:
return arrivalPending(_that.endsAt,_that.startedAt,_that.graceEndsAt,_that.isDemo);case TripConfirmed() when confirmed != null:
return confirmed();case TripEscalated() when escalated != null:
return escalated(_that.endsAt,_that.isSos);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( DateTime endsAt,  DateTime? startedAt,  bool isDemo)  active,required TResult Function( DateTime endsAt,  DateTime? startedAt,  DateTime? graceEndsAt,  bool isDemo)  arrivalPending,required TResult Function()  confirmed,required TResult Function( DateTime endsAt,  bool isSos)  escalated,}) {final _that = this;
switch (_that) {
case TripIdle():
return idle();case TripActive():
return active(_that.endsAt,_that.startedAt,_that.isDemo);case TripArrivalPending():
return arrivalPending(_that.endsAt,_that.startedAt,_that.graceEndsAt,_that.isDemo);case TripConfirmed():
return confirmed();case TripEscalated():
return escalated(_that.endsAt,_that.isSos);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( DateTime endsAt,  DateTime? startedAt,  bool isDemo)?  active,TResult? Function( DateTime endsAt,  DateTime? startedAt,  DateTime? graceEndsAt,  bool isDemo)?  arrivalPending,TResult? Function()?  confirmed,TResult? Function( DateTime endsAt,  bool isSos)?  escalated,}) {final _that = this;
switch (_that) {
case TripIdle() when idle != null:
return idle();case TripActive() when active != null:
return active(_that.endsAt,_that.startedAt,_that.isDemo);case TripArrivalPending() when arrivalPending != null:
return arrivalPending(_that.endsAt,_that.startedAt,_that.graceEndsAt,_that.isDemo);case TripConfirmed() when confirmed != null:
return confirmed();case TripEscalated() when escalated != null:
return escalated(_that.endsAt,_that.isSos);case _:
  return null;

}
}

}

/// @nodoc


class TripIdle implements TripState {
  const TripIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TripState.idle()';
}


}




/// @nodoc


class TripActive implements TripState {
  const TripActive({required this.endsAt, this.startedAt, this.isDemo = false});
  

 final  DateTime endsAt;
 final  DateTime? startedAt;
@JsonKey() final  bool isDemo;

/// Create a copy of TripState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripActiveCopyWith<TripActive> get copyWith => _$TripActiveCopyWithImpl<TripActive>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripActive&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.isDemo, isDemo) || other.isDemo == isDemo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,endsAt,startedAt,isDemo);
}

@override
String toString() {
    return 'TripState.active(endsAt: $endsAt, startedAt: $startedAt, isDemo: $isDemo)';
}


}

/// @nodoc
abstract mixin class $TripActiveCopyWith<$Res> implements $TripStateCopyWith<$Res> {
  factory $TripActiveCopyWith(TripActive value, $Res Function(TripActive) _then) = _$TripActiveCopyWithImpl;
@useResult
$Res call({
 DateTime endsAt, DateTime? startedAt, bool isDemo
});




}
/// @nodoc
class _$TripActiveCopyWithImpl<$Res>
    implements $TripActiveCopyWith<$Res> {
  _$TripActiveCopyWithImpl(this._self, this._then);

  final TripActive _self;
  final $Res Function(TripActive) _then;

/// Create a copy of TripState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? endsAt = null,Object? startedAt = freezed,Object? isDemo = null,}) {
  return _then(TripActive(
endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDemo: null == isDemo ? _self.isDemo : isDemo // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class TripArrivalPending implements TripState {
  const TripArrivalPending({required this.endsAt, this.startedAt, this.graceEndsAt, this.isDemo = false});
  

 final  DateTime endsAt;
 final  DateTime? startedAt;
 final  DateTime? graceEndsAt;
@JsonKey() final  bool isDemo;

/// Create a copy of TripState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripArrivalPendingCopyWith<TripArrivalPending> get copyWith => _$TripArrivalPendingCopyWithImpl<TripArrivalPending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripArrivalPending&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.graceEndsAt, graceEndsAt) || other.graceEndsAt == graceEndsAt)&&(identical(other.isDemo, isDemo) || other.isDemo == isDemo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,endsAt,startedAt,graceEndsAt,isDemo);
}

@override
String toString() {
    return 'TripState.arrivalPending(endsAt: $endsAt, startedAt: $startedAt, graceEndsAt: $graceEndsAt, isDemo: $isDemo)';
}


}

/// @nodoc
abstract mixin class $TripArrivalPendingCopyWith<$Res> implements $TripStateCopyWith<$Res> {
  factory $TripArrivalPendingCopyWith(TripArrivalPending value, $Res Function(TripArrivalPending) _then) = _$TripArrivalPendingCopyWithImpl;
@useResult
$Res call({
 DateTime endsAt, DateTime? startedAt, DateTime? graceEndsAt, bool isDemo
});




}
/// @nodoc
class _$TripArrivalPendingCopyWithImpl<$Res>
    implements $TripArrivalPendingCopyWith<$Res> {
  _$TripArrivalPendingCopyWithImpl(this._self, this._then);

  final TripArrivalPending _self;
  final $Res Function(TripArrivalPending) _then;

/// Create a copy of TripState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? endsAt = null,Object? startedAt = freezed,Object? graceEndsAt = freezed,Object? isDemo = null,}) {
  return _then(TripArrivalPending(
endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,graceEndsAt: freezed == graceEndsAt ? _self.graceEndsAt : graceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDemo: null == isDemo ? _self.isDemo : isDemo // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class TripConfirmed implements TripState {
  const TripConfirmed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripConfirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TripState.confirmed()';
}


}




/// @nodoc


class TripEscalated implements TripState {
  const TripEscalated({required this.endsAt, this.isSos = false});
  

 final  DateTime endsAt;
@JsonKey() final  bool isSos;

/// Create a copy of TripState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripEscalatedCopyWith<TripEscalated> get copyWith => _$TripEscalatedCopyWithImpl<TripEscalated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripEscalated&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isSos, isSos) || other.isSos == isSos));
}


@override
int get hashCode {
    return Object.hash(runtimeType,endsAt,isSos);
}

@override
String toString() {
    return 'TripState.escalated(endsAt: $endsAt, isSos: $isSos)';
}


}

/// @nodoc
abstract mixin class $TripEscalatedCopyWith<$Res> implements $TripStateCopyWith<$Res> {
  factory $TripEscalatedCopyWith(TripEscalated value, $Res Function(TripEscalated) _then) = _$TripEscalatedCopyWithImpl;
@useResult
$Res call({
 DateTime endsAt, bool isSos
});




}
/// @nodoc
class _$TripEscalatedCopyWithImpl<$Res>
    implements $TripEscalatedCopyWith<$Res> {
  _$TripEscalatedCopyWithImpl(this._self, this._then);

  final TripEscalated _self;
  final $Res Function(TripEscalated) _then;

/// Create a copy of TripState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? endsAt = null,Object? isSos = null,}) {
  return _then(TripEscalated(
endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isSos: null == isSos ? _self.isSos : isSos // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
