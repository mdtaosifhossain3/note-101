// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeFilter {

 NoticeReadFilter get readFilter; NoticeCategory? get category;
/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeFilterCopyWith<NoticeFilter> get copyWith => _$NoticeFilterCopyWithImpl<NoticeFilter>(this as NoticeFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilter&&(identical(other.readFilter, _this.readFilter) || other.readFilter == _this.readFilter)&&(identical(other.category, _this.category) || other.category == _this.category));
}


@override
int get hashCode {
  final _this = this as NoticeFilter;
  return Object.hash(runtimeType,_this.readFilter,_this.category);
}

@override
String toString() {
  final _this = this as NoticeFilter;
  return 'NoticeFilter(readFilter: ${_this.readFilter}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $NoticeFilterCopyWith<$Res>  {
  factory $NoticeFilterCopyWith(NoticeFilter value, $Res Function(NoticeFilter) _then) = _$NoticeFilterCopyWithImpl;
@useResult
$Res call({
 NoticeReadFilter readFilter, NoticeCategory? category
});




}
/// @nodoc
class _$NoticeFilterCopyWithImpl<$Res>
    implements $NoticeFilterCopyWith<$Res> {
  _$NoticeFilterCopyWithImpl(this._self, this._then);

  final NoticeFilter _self;
  final $Res Function(NoticeFilter) _then;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? readFilter = null,Object? category = freezed,}) {
  return _then(NoticeFilter(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as NoticeReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeFilter].
extension NoticeFilterPatterns on NoticeFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeFilter value)  $default,){
final _that = this;
switch (_that) {
case _NoticeFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeFilter value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeReadFilter readFilter,  NoticeCategory? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
return $default(_that.readFilter,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeReadFilter readFilter,  NoticeCategory? category)  $default,) {final _that = this;
switch (_that) {
case _NoticeFilter():
return $default(_that.readFilter,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeReadFilter readFilter,  NoticeCategory? category)?  $default,) {final _that = this;
switch (_that) {
case _NoticeFilter() when $default != null:
return $default(_that.readFilter,_that.category);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeFilter implements NoticeFilter {
  const _NoticeFilter({this.readFilter = NoticeReadFilter.all, this.category});
  

@override@JsonKey() final  NoticeReadFilter readFilter;
@override final  NoticeCategory? category;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeFilterCopyWith<_NoticeFilter> get copyWith => __$NoticeFilterCopyWithImpl<_NoticeFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeFilter&&(identical(other.readFilter, readFilter) || other.readFilter == readFilter)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readFilter,category);
}

@override
String toString() {
    return 'NoticeFilter(readFilter: $readFilter, category: $category)';
}


}

/// @nodoc
abstract mixin class _$NoticeFilterCopyWith<$Res> implements $NoticeFilterCopyWith<$Res> {
  factory _$NoticeFilterCopyWith(_NoticeFilter value, $Res Function(_NoticeFilter) _then) = __$NoticeFilterCopyWithImpl;
@override @useResult
$Res call({
 NoticeReadFilter readFilter, NoticeCategory? category
});




}
/// @nodoc
class __$NoticeFilterCopyWithImpl<$Res>
    implements _$NoticeFilterCopyWith<$Res> {
  __$NoticeFilterCopyWithImpl(this._self, this._then);

  final _NoticeFilter _self;
  final $Res Function(_NoticeFilter) _then;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? readFilter = null,Object? category = freezed,}) {
  return _then(_NoticeFilter(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as NoticeReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,
  ));
}


}

// dart format on
