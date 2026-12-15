// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesSnapshot {

 List<Notice> get notices; DateTime get serverTime; Duration get serverUtcOffset;
/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesSnapshotCopyWith<NoticesSnapshot> get copyWith => _$NoticesSnapshotCopyWithImpl<NoticesSnapshot>(this as NoticesSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesSnapshot&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&(identical(other.serverUtcOffset, _this.serverUtcOffset) || other.serverUtcOffset == _this.serverUtcOffset));
}


@override
int get hashCode {
  final _this = this as NoticesSnapshot;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notices),_this.serverTime,_this.serverUtcOffset);
}

@override
String toString() {
  final _this = this as NoticesSnapshot;
  return 'NoticesSnapshot(notices: ${_this.notices}, serverTime: ${_this.serverTime}, serverUtcOffset: ${_this.serverUtcOffset})';
}


}

/// @nodoc
abstract mixin class $NoticesSnapshotCopyWith<$Res>  {
  factory $NoticesSnapshotCopyWith(NoticesSnapshot value, $Res Function(NoticesSnapshot) _then) = _$NoticesSnapshotCopyWithImpl;
@useResult
$Res call({
 List<Notice> notices, DateTime serverTime, Duration serverUtcOffset
});




}
/// @nodoc
class _$NoticesSnapshotCopyWithImpl<$Res>
    implements $NoticesSnapshotCopyWith<$Res> {
  _$NoticesSnapshotCopyWithImpl(this._self, this._then);

  final NoticesSnapshot _self;
  final $Res Function(NoticesSnapshot) _then;

/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? serverTime = null,Object? serverUtcOffset = null,}) {
  return _then(NoticesSnapshot(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,serverUtcOffset: null == serverUtcOffset ? _self.serverUtcOffset : serverUtcOffset // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesSnapshot].
extension NoticesSnapshotPatterns on NoticesSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _NoticesSnapshot():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> notices,  DateTime serverTime,  Duration serverUtcOffset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
return $default(_that.notices,_that.serverTime,_that.serverUtcOffset);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> notices,  DateTime serverTime,  Duration serverUtcOffset)  $default,) {final _that = this;
switch (_that) {
case _NoticesSnapshot():
return $default(_that.notices,_that.serverTime,_that.serverUtcOffset);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> notices,  DateTime serverTime,  Duration serverUtcOffset)?  $default,) {final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
return $default(_that.notices,_that.serverTime,_that.serverUtcOffset);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesSnapshot implements NoticesSnapshot {
  const _NoticesSnapshot({required  List<Notice> notices, required this.serverTime, required this.serverUtcOffset}): _notices = notices;
  

 final  List<Notice> _notices;
@override List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override final  DateTime serverTime;
@override final  Duration serverUtcOffset;

/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesSnapshotCopyWith<_NoticesSnapshot> get copyWith => __$NoticesSnapshotCopyWithImpl<_NoticesSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesSnapshot&&const DeepCollectionEquality().equals(other.notices, _notices)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.serverUtcOffset, serverUtcOffset) || other.serverUtcOffset == serverUtcOffset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notices),serverTime,serverUtcOffset);
}

@override
String toString() {
    return 'NoticesSnapshot(notices: $notices, serverTime: $serverTime, serverUtcOffset: $serverUtcOffset)';
}


}

/// @nodoc
abstract mixin class _$NoticesSnapshotCopyWith<$Res> implements $NoticesSnapshotCopyWith<$Res> {
  factory _$NoticesSnapshotCopyWith(_NoticesSnapshot value, $Res Function(_NoticesSnapshot) _then) = __$NoticesSnapshotCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> notices, DateTime serverTime, Duration serverUtcOffset
});




}
/// @nodoc
class __$NoticesSnapshotCopyWithImpl<$Res>
    implements _$NoticesSnapshotCopyWith<$Res> {
  __$NoticesSnapshotCopyWithImpl(this._self, this._then);

  final _NoticesSnapshot _self;
  final $Res Function(_NoticesSnapshot) _then;

/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? serverTime = null,Object? serverUtcOffset = null,}) {
  return _then(_NoticesSnapshot(
notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,serverUtcOffset: null == serverUtcOffset ? _self.serverUtcOffset : serverUtcOffset // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
