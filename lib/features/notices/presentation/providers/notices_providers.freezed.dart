// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesData {

 List<Notice> get notices; DateTime get serverTime; Duration get serverUtcOffset; Set<String> get pendingIds; bool get markAllPending;
/// Create a copy of NoticesData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesDataCopyWith<NoticesData> get copyWith => _$NoticesDataCopyWithImpl<NoticesData>(this as NoticesData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesData&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&(identical(other.serverUtcOffset, _this.serverUtcOffset) || other.serverUtcOffset == _this.serverUtcOffset)&&const DeepCollectionEquality().equals(other.pendingIds, _this.pendingIds)&&(identical(other.markAllPending, _this.markAllPending) || other.markAllPending == _this.markAllPending));
}


@override
int get hashCode {
  final _this = this as NoticesData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notices),_this.serverTime,_this.serverUtcOffset,const DeepCollectionEquality().hash(_this.pendingIds),_this.markAllPending);
}

@override
String toString() {
  final _this = this as NoticesData;
  return 'NoticesData(notices: ${_this.notices}, serverTime: ${_this.serverTime}, serverUtcOffset: ${_this.serverUtcOffset}, pendingIds: ${_this.pendingIds}, markAllPending: ${_this.markAllPending})';
}


}

/// @nodoc
abstract mixin class $NoticesDataCopyWith<$Res>  {
  factory $NoticesDataCopyWith(NoticesData value, $Res Function(NoticesData) _then) = _$NoticesDataCopyWithImpl;
@useResult
$Res call({
 List<Notice> notices, DateTime serverTime, Duration serverUtcOffset, Set<String> pendingIds, bool markAllPending
});




}
/// @nodoc
class _$NoticesDataCopyWithImpl<$Res>
    implements $NoticesDataCopyWith<$Res> {
  _$NoticesDataCopyWithImpl(this._self, this._then);

  final NoticesData _self;
  final $Res Function(NoticesData) _then;

/// Create a copy of NoticesData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? serverTime = null,Object? serverUtcOffset = null,Object? pendingIds = null,Object? markAllPending = null,}) {
  return _then(NoticesData(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,serverUtcOffset: null == serverUtcOffset ? _self.serverUtcOffset : serverUtcOffset // ignore: cast_nullable_to_non_nullable
as Duration,pendingIds: null == pendingIds ? _self.pendingIds : pendingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,markAllPending: null == markAllPending ? _self.markAllPending : markAllPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesData].
extension NoticesDataPatterns on NoticesData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesData value)  $default,){
final _that = this;
switch (_that) {
case _NoticesData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesData value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> notices,  DateTime serverTime,  Duration serverUtcOffset,  Set<String> pendingIds,  bool markAllPending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesData() when $default != null:
return $default(_that.notices,_that.serverTime,_that.serverUtcOffset,_that.pendingIds,_that.markAllPending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> notices,  DateTime serverTime,  Duration serverUtcOffset,  Set<String> pendingIds,  bool markAllPending)  $default,) {final _that = this;
switch (_that) {
case _NoticesData():
return $default(_that.notices,_that.serverTime,_that.serverUtcOffset,_that.pendingIds,_that.markAllPending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> notices,  DateTime serverTime,  Duration serverUtcOffset,  Set<String> pendingIds,  bool markAllPending)?  $default,) {final _that = this;
switch (_that) {
case _NoticesData() when $default != null:
return $default(_that.notices,_that.serverTime,_that.serverUtcOffset,_that.pendingIds,_that.markAllPending);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesData implements NoticesData {
  const _NoticesData({required  List<Notice> notices, required this.serverTime, required this.serverUtcOffset,  Set<String> pendingIds = const <String>{}, this.markAllPending = false}): _notices = notices,_pendingIds = pendingIds;


 final  List<Notice> _notices;
@override List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override final  DateTime serverTime;
@override final  Duration serverUtcOffset;
 final  Set<String> _pendingIds;
@override@JsonKey() Set<String> get pendingIds {
  if (_pendingIds is EqualUnmodifiableSetView) return _pendingIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingIds);
}

@override@JsonKey() final  bool markAllPending;

/// Create a copy of NoticesData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesDataCopyWith<_NoticesData> get copyWith => __$NoticesDataCopyWithImpl<_NoticesData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesData&&const DeepCollectionEquality().equals(other.notices, _notices)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.serverUtcOffset, serverUtcOffset) || other.serverUtcOffset == serverUtcOffset)&&const DeepCollectionEquality().equals(other.pendingIds, _pendingIds)&&(identical(other.markAllPending, markAllPending) || other.markAllPending == markAllPending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notices),serverTime,serverUtcOffset,const DeepCollectionEquality().hash(_pendingIds),markAllPending);
}

@override
String toString() {
    return 'NoticesData(notices: $notices, serverTime: $serverTime, serverUtcOffset: $serverUtcOffset, pendingIds: $pendingIds, markAllPending: $markAllPending)';
}


}

/// @nodoc
abstract mixin class _$NoticesDataCopyWith<$Res> implements $NoticesDataCopyWith<$Res> {
  factory _$NoticesDataCopyWith(_NoticesData value, $Res Function(_NoticesData) _then) = __$NoticesDataCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> notices, DateTime serverTime, Duration serverUtcOffset, Set<String> pendingIds, bool markAllPending
});




}
/// @nodoc
class __$NoticesDataCopyWithImpl<$Res>
    implements _$NoticesDataCopyWith<$Res> {
  __$NoticesDataCopyWithImpl(this._self, this._then);

  final _NoticesData _self;
  final $Res Function(_NoticesData) _then;

/// Create a copy of NoticesData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? serverTime = null,Object? serverUtcOffset = null,Object? pendingIds = null,Object? markAllPending = null,}) {
  return _then(_NoticesData(
notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,serverUtcOffset: null == serverUtcOffset ? _self.serverUtcOffset : serverUtcOffset // ignore: cast_nullable_to_non_nullable
as Duration,pendingIds: null == pendingIds ? _self._pendingIds : pendingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,markAllPending: null == markAllPending ? _self.markAllPending : markAllPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
