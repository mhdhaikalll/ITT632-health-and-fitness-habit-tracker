// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'food_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FoodItem {

 String get name; String? get brand; double get kcalPer100g; double? get proteinPer100g; double? get carbsPer100g; double? get fatPer100g; double? get servingG;/// Local Malaysian dish (approximate values), not from Open Food Facts.
 bool get local;
/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodItemCopyWith<FoodItem> get copyWith => _$FoodItemCopyWithImpl<FoodItem>(this as FoodItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FoodItem&&(identical(other.name, name) || other.name == name)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.kcalPer100g, kcalPer100g) || other.kcalPer100g == kcalPer100g)&&(identical(other.proteinPer100g, proteinPer100g) || other.proteinPer100g == proteinPer100g)&&(identical(other.carbsPer100g, carbsPer100g) || other.carbsPer100g == carbsPer100g)&&(identical(other.fatPer100g, fatPer100g) || other.fatPer100g == fatPer100g)&&(identical(other.servingG, servingG) || other.servingG == servingG)&&(identical(other.local, local) || other.local == local));
}


@override
int get hashCode => Object.hash(runtimeType,name,brand,kcalPer100g,proteinPer100g,carbsPer100g,fatPer100g,servingG,local);

@override
String toString() {
  return 'FoodItem(name: $name, brand: $brand, kcalPer100g: $kcalPer100g, proteinPer100g: $proteinPer100g, carbsPer100g: $carbsPer100g, fatPer100g: $fatPer100g, servingG: $servingG, local: $local)';
}


}

/// @nodoc
abstract mixin class $FoodItemCopyWith<$Res>  {
  factory $FoodItemCopyWith(FoodItem value, $Res Function(FoodItem) _then) = _$FoodItemCopyWithImpl;
@useResult
$Res call({
 String name, String? brand, double kcalPer100g, double? proteinPer100g, double? carbsPer100g, double? fatPer100g, double? servingG, bool local
});




}
/// @nodoc
class _$FoodItemCopyWithImpl<$Res>
    implements $FoodItemCopyWith<$Res> {
  _$FoodItemCopyWithImpl(this._self, this._then);

  final FoodItem _self;
  final $Res Function(FoodItem) _then;

/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? brand = freezed,Object? kcalPer100g = null,Object? proteinPer100g = freezed,Object? carbsPer100g = freezed,Object? fatPer100g = freezed,Object? servingG = freezed,Object? local = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,kcalPer100g: null == kcalPer100g ? _self.kcalPer100g : kcalPer100g // ignore: cast_nullable_to_non_nullable
as double,proteinPer100g: freezed == proteinPer100g ? _self.proteinPer100g : proteinPer100g // ignore: cast_nullable_to_non_nullable
as double?,carbsPer100g: freezed == carbsPer100g ? _self.carbsPer100g : carbsPer100g // ignore: cast_nullable_to_non_nullable
as double?,fatPer100g: freezed == fatPer100g ? _self.fatPer100g : fatPer100g // ignore: cast_nullable_to_non_nullable
as double?,servingG: freezed == servingG ? _self.servingG : servingG // ignore: cast_nullable_to_non_nullable
as double?,local: null == local ? _self.local : local // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FoodItem].
extension FoodItemPatterns on FoodItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FoodItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FoodItem value)  $default,){
final _that = this;
switch (_that) {
case _FoodItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FoodItem value)?  $default,){
final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? brand,  double kcalPer100g,  double? proteinPer100g,  double? carbsPer100g,  double? fatPer100g,  double? servingG,  bool local)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
return $default(_that.name,_that.brand,_that.kcalPer100g,_that.proteinPer100g,_that.carbsPer100g,_that.fatPer100g,_that.servingG,_that.local);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? brand,  double kcalPer100g,  double? proteinPer100g,  double? carbsPer100g,  double? fatPer100g,  double? servingG,  bool local)  $default,) {final _that = this;
switch (_that) {
case _FoodItem():
return $default(_that.name,_that.brand,_that.kcalPer100g,_that.proteinPer100g,_that.carbsPer100g,_that.fatPer100g,_that.servingG,_that.local);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? brand,  double kcalPer100g,  double? proteinPer100g,  double? carbsPer100g,  double? fatPer100g,  double? servingG,  bool local)?  $default,) {final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
return $default(_that.name,_that.brand,_that.kcalPer100g,_that.proteinPer100g,_that.carbsPer100g,_that.fatPer100g,_that.servingG,_that.local);case _:
  return null;

}
}

}

/// @nodoc


class _FoodItem extends FoodItem {
  const _FoodItem({required this.name, this.brand, required this.kcalPer100g, this.proteinPer100g, this.carbsPer100g, this.fatPer100g, this.servingG, this.local = false}): super._();
  

@override final  String name;
@override final  String? brand;
@override final  double kcalPer100g;
@override final  double? proteinPer100g;
@override final  double? carbsPer100g;
@override final  double? fatPer100g;
@override final  double? servingG;
/// Local Malaysian dish (approximate values), not from Open Food Facts.
@override@JsonKey() final  bool local;

/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodItemCopyWith<_FoodItem> get copyWith => __$FoodItemCopyWithImpl<_FoodItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FoodItem&&(identical(other.name, name) || other.name == name)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.kcalPer100g, kcalPer100g) || other.kcalPer100g == kcalPer100g)&&(identical(other.proteinPer100g, proteinPer100g) || other.proteinPer100g == proteinPer100g)&&(identical(other.carbsPer100g, carbsPer100g) || other.carbsPer100g == carbsPer100g)&&(identical(other.fatPer100g, fatPer100g) || other.fatPer100g == fatPer100g)&&(identical(other.servingG, servingG) || other.servingG == servingG)&&(identical(other.local, local) || other.local == local));
}


@override
int get hashCode => Object.hash(runtimeType,name,brand,kcalPer100g,proteinPer100g,carbsPer100g,fatPer100g,servingG,local);

@override
String toString() {
  return 'FoodItem(name: $name, brand: $brand, kcalPer100g: $kcalPer100g, proteinPer100g: $proteinPer100g, carbsPer100g: $carbsPer100g, fatPer100g: $fatPer100g, servingG: $servingG, local: $local)';
}


}

/// @nodoc
abstract mixin class _$FoodItemCopyWith<$Res> implements $FoodItemCopyWith<$Res> {
  factory _$FoodItemCopyWith(_FoodItem value, $Res Function(_FoodItem) _then) = __$FoodItemCopyWithImpl;
@override @useResult
$Res call({
 String name, String? brand, double kcalPer100g, double? proteinPer100g, double? carbsPer100g, double? fatPer100g, double? servingG, bool local
});




}
/// @nodoc
class __$FoodItemCopyWithImpl<$Res>
    implements _$FoodItemCopyWith<$Res> {
  __$FoodItemCopyWithImpl(this._self, this._then);

  final _FoodItem _self;
  final $Res Function(_FoodItem) _then;

/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? brand = freezed,Object? kcalPer100g = null,Object? proteinPer100g = freezed,Object? carbsPer100g = freezed,Object? fatPer100g = freezed,Object? servingG = freezed,Object? local = null,}) {
  return _then(_FoodItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,kcalPer100g: null == kcalPer100g ? _self.kcalPer100g : kcalPer100g // ignore: cast_nullable_to_non_nullable
as double,proteinPer100g: freezed == proteinPer100g ? _self.proteinPer100g : proteinPer100g // ignore: cast_nullable_to_non_nullable
as double?,carbsPer100g: freezed == carbsPer100g ? _self.carbsPer100g : carbsPer100g // ignore: cast_nullable_to_non_nullable
as double?,fatPer100g: freezed == fatPer100g ? _self.fatPer100g : fatPer100g // ignore: cast_nullable_to_non_nullable
as double?,servingG: freezed == servingG ? _self.servingG : servingG // ignore: cast_nullable_to_non_nullable
as double?,local: null == local ? _self.local : local // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
