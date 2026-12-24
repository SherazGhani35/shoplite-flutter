// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_products_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeProductsState {

 List<Product> get products; int get total; bool get isLoadingMore; Failure? get loadMoreFailure;
/// Create a copy of HomeProductsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeProductsStateCopyWith<HomeProductsState> get copyWith => _$HomeProductsStateCopyWithImpl<HomeProductsState>(this as HomeProductsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeProductsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeProductsState&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure));
}


@override
int get hashCode {
  final _this = this as HomeProductsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.products),_this.total,_this.isLoadingMore,_this.loadMoreFailure);
}

@override
String toString() {
  final _this = this as HomeProductsState;
  return 'HomeProductsState(products: ${_this.products}, total: ${_this.total}, isLoadingMore: ${_this.isLoadingMore}, loadMoreFailure: ${_this.loadMoreFailure})';
}


}

/// @nodoc
abstract mixin class $HomeProductsStateCopyWith<$Res>  {
  factory $HomeProductsStateCopyWith(HomeProductsState value, $Res Function(HomeProductsState) _then) = _$HomeProductsStateCopyWithImpl;
@useResult
$Res call({
 List<Product> products, int total, bool isLoadingMore, Failure? loadMoreFailure
});




}
/// @nodoc
class _$HomeProductsStateCopyWithImpl<$Res>
    implements $HomeProductsStateCopyWith<$Res> {
  _$HomeProductsStateCopyWithImpl(this._self, this._then);

  final HomeProductsState _self;
  final $Res Function(HomeProductsState) _then;

/// Create a copy of HomeProductsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? total = null,Object? isLoadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(HomeProductsState(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeProductsState].
extension HomeProductsStatePatterns on HomeProductsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeProductsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeProductsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeProductsState value)  $default,){
final _that = this;
switch (_that) {
case _HomeProductsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeProductsState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeProductsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Product> products,  int total,  bool isLoadingMore,  Failure? loadMoreFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeProductsState() when $default != null:
return $default(_that.products,_that.total,_that.isLoadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Product> products,  int total,  bool isLoadingMore,  Failure? loadMoreFailure)  $default,) {final _that = this;
switch (_that) {
case _HomeProductsState():
return $default(_that.products,_that.total,_that.isLoadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Product> products,  int total,  bool isLoadingMore,  Failure? loadMoreFailure)?  $default,) {final _that = this;
switch (_that) {
case _HomeProductsState() when $default != null:
return $default(_that.products,_that.total,_that.isLoadingMore,_that.loadMoreFailure);case _:
  return null;

}
}

}

/// @nodoc


class _HomeProductsState extends HomeProductsState {
  const _HomeProductsState({required  List<Product> products, required this.total, this.isLoadingMore = false, this.loadMoreFailure}): _products = products,super._();
  

 final  List<Product> _products;
@override List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  int total;
@override@JsonKey() final  bool isLoadingMore;
@override final  Failure? loadMoreFailure;

/// Create a copy of HomeProductsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeProductsStateCopyWith<_HomeProductsState> get copyWith => __$HomeProductsStateCopyWithImpl<_HomeProductsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeProductsState&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.total, total) || other.total == total)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),total,isLoadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'HomeProductsState(products: $products, total: $total, isLoadingMore: $isLoadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class _$HomeProductsStateCopyWith<$Res> implements $HomeProductsStateCopyWith<$Res> {
  factory _$HomeProductsStateCopyWith(_HomeProductsState value, $Res Function(_HomeProductsState) _then) = __$HomeProductsStateCopyWithImpl;
@override @useResult
$Res call({
 List<Product> products, int total, bool isLoadingMore, Failure? loadMoreFailure
});




}
/// @nodoc
class __$HomeProductsStateCopyWithImpl<$Res>
    implements _$HomeProductsStateCopyWith<$Res> {
  __$HomeProductsStateCopyWithImpl(this._self, this._then);

  final _HomeProductsState _self;
  final $Res Function(_HomeProductsState) _then;

/// Create a copy of HomeProductsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? total = null,Object? isLoadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(_HomeProductsState(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
