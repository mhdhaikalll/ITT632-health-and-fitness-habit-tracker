// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Macros {

 int get proteinG; int get carbsG; int get fatG;
/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MacrosCopyWith<Macros> get copyWith => _$MacrosCopyWithImpl<Macros>(this as Macros, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Macros&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG));
}


@override
int get hashCode => Object.hash(runtimeType,proteinG,carbsG,fatG);

@override
String toString() {
  return 'Macros(proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG)';
}


}

/// @nodoc
abstract mixin class $MacrosCopyWith<$Res>  {
  factory $MacrosCopyWith(Macros value, $Res Function(Macros) _then) = _$MacrosCopyWithImpl;
@useResult
$Res call({
 int proteinG, int carbsG, int fatG
});




}
/// @nodoc
class _$MacrosCopyWithImpl<$Res>
    implements $MacrosCopyWith<$Res> {
  _$MacrosCopyWithImpl(this._self, this._then);

  final Macros _self;
  final $Res Function(Macros) _then;

/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(_self.copyWith(
proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as int,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as int,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Macros].
extension MacrosPatterns on Macros {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Macros value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Macros() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Macros value)  $default,){
final _that = this;
switch (_that) {
case _Macros():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Macros value)?  $default,){
final _that = this;
switch (_that) {
case _Macros() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int proteinG,  int carbsG,  int fatG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Macros() when $default != null:
return $default(_that.proteinG,_that.carbsG,_that.fatG);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int proteinG,  int carbsG,  int fatG)  $default,) {final _that = this;
switch (_that) {
case _Macros():
return $default(_that.proteinG,_that.carbsG,_that.fatG);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int proteinG,  int carbsG,  int fatG)?  $default,) {final _that = this;
switch (_that) {
case _Macros() when $default != null:
return $default(_that.proteinG,_that.carbsG,_that.fatG);case _:
  return null;

}
}

}

/// @nodoc


class _Macros implements Macros {
  const _Macros({this.proteinG = 0, this.carbsG = 0, this.fatG = 0});
  

@override@JsonKey() final  int proteinG;
@override@JsonKey() final  int carbsG;
@override@JsonKey() final  int fatG;

/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MacrosCopyWith<_Macros> get copyWith => __$MacrosCopyWithImpl<_Macros>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Macros&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG));
}


@override
int get hashCode => Object.hash(runtimeType,proteinG,carbsG,fatG);

@override
String toString() {
  return 'Macros(proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG)';
}


}

/// @nodoc
abstract mixin class _$MacrosCopyWith<$Res> implements $MacrosCopyWith<$Res> {
  factory _$MacrosCopyWith(_Macros value, $Res Function(_Macros) _then) = __$MacrosCopyWithImpl;
@override @useResult
$Res call({
 int proteinG, int carbsG, int fatG
});




}
/// @nodoc
class __$MacrosCopyWithImpl<$Res>
    implements _$MacrosCopyWith<$Res> {
  __$MacrosCopyWithImpl(this._self, this._then);

  final _Macros _self;
  final $Res Function(_Macros) _then;

/// Create a copy of Macros
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(_Macros(
proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as int,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as int,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$Targets {

 int get bmr; int get tdee; int get calorieTarget; bool get floorApplied; Macros get macros; int get waterTargetMl; double? get bmi; String? get goal; String? get floorNote; String? get lowBmiNote; String? get disclaimer;
/// Create a copy of Targets
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TargetsCopyWith<Targets> get copyWith => _$TargetsCopyWithImpl<Targets>(this as Targets, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Targets&&(identical(other.bmr, bmr) || other.bmr == bmr)&&(identical(other.tdee, tdee) || other.tdee == tdee)&&(identical(other.calorieTarget, calorieTarget) || other.calorieTarget == calorieTarget)&&(identical(other.floorApplied, floorApplied) || other.floorApplied == floorApplied)&&(identical(other.macros, macros) || other.macros == macros)&&(identical(other.waterTargetMl, waterTargetMl) || other.waterTargetMl == waterTargetMl)&&(identical(other.bmi, bmi) || other.bmi == bmi)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.floorNote, floorNote) || other.floorNote == floorNote)&&(identical(other.lowBmiNote, lowBmiNote) || other.lowBmiNote == lowBmiNote)&&(identical(other.disclaimer, disclaimer) || other.disclaimer == disclaimer));
}


@override
int get hashCode => Object.hash(runtimeType,bmr,tdee,calorieTarget,floorApplied,macros,waterTargetMl,bmi,goal,floorNote,lowBmiNote,disclaimer);

@override
String toString() {
  return 'Targets(bmr: $bmr, tdee: $tdee, calorieTarget: $calorieTarget, floorApplied: $floorApplied, macros: $macros, waterTargetMl: $waterTargetMl, bmi: $bmi, goal: $goal, floorNote: $floorNote, lowBmiNote: $lowBmiNote, disclaimer: $disclaimer)';
}


}

/// @nodoc
abstract mixin class $TargetsCopyWith<$Res>  {
  factory $TargetsCopyWith(Targets value, $Res Function(Targets) _then) = _$TargetsCopyWithImpl;
@useResult
$Res call({
 int bmr, int tdee, int calorieTarget, bool floorApplied, Macros macros, int waterTargetMl, double? bmi, String? goal, String? floorNote, String? lowBmiNote, String? disclaimer
});


$MacrosCopyWith<$Res> get macros;

}
/// @nodoc
class _$TargetsCopyWithImpl<$Res>
    implements $TargetsCopyWith<$Res> {
  _$TargetsCopyWithImpl(this._self, this._then);

  final Targets _self;
  final $Res Function(Targets) _then;

/// Create a copy of Targets
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bmr = null,Object? tdee = null,Object? calorieTarget = null,Object? floorApplied = null,Object? macros = null,Object? waterTargetMl = null,Object? bmi = freezed,Object? goal = freezed,Object? floorNote = freezed,Object? lowBmiNote = freezed,Object? disclaimer = freezed,}) {
  return _then(_self.copyWith(
bmr: null == bmr ? _self.bmr : bmr // ignore: cast_nullable_to_non_nullable
as int,tdee: null == tdee ? _self.tdee : tdee // ignore: cast_nullable_to_non_nullable
as int,calorieTarget: null == calorieTarget ? _self.calorieTarget : calorieTarget // ignore: cast_nullable_to_non_nullable
as int,floorApplied: null == floorApplied ? _self.floorApplied : floorApplied // ignore: cast_nullable_to_non_nullable
as bool,macros: null == macros ? _self.macros : macros // ignore: cast_nullable_to_non_nullable
as Macros,waterTargetMl: null == waterTargetMl ? _self.waterTargetMl : waterTargetMl // ignore: cast_nullable_to_non_nullable
as int,bmi: freezed == bmi ? _self.bmi : bmi // ignore: cast_nullable_to_non_nullable
as double?,goal: freezed == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String?,floorNote: freezed == floorNote ? _self.floorNote : floorNote // ignore: cast_nullable_to_non_nullable
as String?,lowBmiNote: freezed == lowBmiNote ? _self.lowBmiNote : lowBmiNote // ignore: cast_nullable_to_non_nullable
as String?,disclaimer: freezed == disclaimer ? _self.disclaimer : disclaimer // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Targets
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MacrosCopyWith<$Res> get macros {
  
  return $MacrosCopyWith<$Res>(_self.macros, (value) {
    return _then(_self.copyWith(macros: value));
  });
}
}


/// Adds pattern-matching-related methods to [Targets].
extension TargetsPatterns on Targets {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Targets value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Targets() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Targets value)  $default,){
final _that = this;
switch (_that) {
case _Targets():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Targets value)?  $default,){
final _that = this;
switch (_that) {
case _Targets() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bmr,  int tdee,  int calorieTarget,  bool floorApplied,  Macros macros,  int waterTargetMl,  double? bmi,  String? goal,  String? floorNote,  String? lowBmiNote,  String? disclaimer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Targets() when $default != null:
return $default(_that.bmr,_that.tdee,_that.calorieTarget,_that.floorApplied,_that.macros,_that.waterTargetMl,_that.bmi,_that.goal,_that.floorNote,_that.lowBmiNote,_that.disclaimer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bmr,  int tdee,  int calorieTarget,  bool floorApplied,  Macros macros,  int waterTargetMl,  double? bmi,  String? goal,  String? floorNote,  String? lowBmiNote,  String? disclaimer)  $default,) {final _that = this;
switch (_that) {
case _Targets():
return $default(_that.bmr,_that.tdee,_that.calorieTarget,_that.floorApplied,_that.macros,_that.waterTargetMl,_that.bmi,_that.goal,_that.floorNote,_that.lowBmiNote,_that.disclaimer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bmr,  int tdee,  int calorieTarget,  bool floorApplied,  Macros macros,  int waterTargetMl,  double? bmi,  String? goal,  String? floorNote,  String? lowBmiNote,  String? disclaimer)?  $default,) {final _that = this;
switch (_that) {
case _Targets() when $default != null:
return $default(_that.bmr,_that.tdee,_that.calorieTarget,_that.floorApplied,_that.macros,_that.waterTargetMl,_that.bmi,_that.goal,_that.floorNote,_that.lowBmiNote,_that.disclaimer);case _:
  return null;

}
}

}

/// @nodoc


class _Targets implements Targets {
  const _Targets({required this.bmr, required this.tdee, required this.calorieTarget, this.floorApplied = false, required this.macros, required this.waterTargetMl, this.bmi, this.goal, this.floorNote, this.lowBmiNote, this.disclaimer});
  

@override final  int bmr;
@override final  int tdee;
@override final  int calorieTarget;
@override@JsonKey() final  bool floorApplied;
@override final  Macros macros;
@override final  int waterTargetMl;
@override final  double? bmi;
@override final  String? goal;
@override final  String? floorNote;
@override final  String? lowBmiNote;
@override final  String? disclaimer;

/// Create a copy of Targets
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TargetsCopyWith<_Targets> get copyWith => __$TargetsCopyWithImpl<_Targets>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Targets&&(identical(other.bmr, bmr) || other.bmr == bmr)&&(identical(other.tdee, tdee) || other.tdee == tdee)&&(identical(other.calorieTarget, calorieTarget) || other.calorieTarget == calorieTarget)&&(identical(other.floorApplied, floorApplied) || other.floorApplied == floorApplied)&&(identical(other.macros, macros) || other.macros == macros)&&(identical(other.waterTargetMl, waterTargetMl) || other.waterTargetMl == waterTargetMl)&&(identical(other.bmi, bmi) || other.bmi == bmi)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.floorNote, floorNote) || other.floorNote == floorNote)&&(identical(other.lowBmiNote, lowBmiNote) || other.lowBmiNote == lowBmiNote)&&(identical(other.disclaimer, disclaimer) || other.disclaimer == disclaimer));
}


@override
int get hashCode => Object.hash(runtimeType,bmr,tdee,calorieTarget,floorApplied,macros,waterTargetMl,bmi,goal,floorNote,lowBmiNote,disclaimer);

@override
String toString() {
  return 'Targets(bmr: $bmr, tdee: $tdee, calorieTarget: $calorieTarget, floorApplied: $floorApplied, macros: $macros, waterTargetMl: $waterTargetMl, bmi: $bmi, goal: $goal, floorNote: $floorNote, lowBmiNote: $lowBmiNote, disclaimer: $disclaimer)';
}


}

/// @nodoc
abstract mixin class _$TargetsCopyWith<$Res> implements $TargetsCopyWith<$Res> {
  factory _$TargetsCopyWith(_Targets value, $Res Function(_Targets) _then) = __$TargetsCopyWithImpl;
@override @useResult
$Res call({
 int bmr, int tdee, int calorieTarget, bool floorApplied, Macros macros, int waterTargetMl, double? bmi, String? goal, String? floorNote, String? lowBmiNote, String? disclaimer
});


@override $MacrosCopyWith<$Res> get macros;

}
/// @nodoc
class __$TargetsCopyWithImpl<$Res>
    implements _$TargetsCopyWith<$Res> {
  __$TargetsCopyWithImpl(this._self, this._then);

  final _Targets _self;
  final $Res Function(_Targets) _then;

/// Create a copy of Targets
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bmr = null,Object? tdee = null,Object? calorieTarget = null,Object? floorApplied = null,Object? macros = null,Object? waterTargetMl = null,Object? bmi = freezed,Object? goal = freezed,Object? floorNote = freezed,Object? lowBmiNote = freezed,Object? disclaimer = freezed,}) {
  return _then(_Targets(
bmr: null == bmr ? _self.bmr : bmr // ignore: cast_nullable_to_non_nullable
as int,tdee: null == tdee ? _self.tdee : tdee // ignore: cast_nullable_to_non_nullable
as int,calorieTarget: null == calorieTarget ? _self.calorieTarget : calorieTarget // ignore: cast_nullable_to_non_nullable
as int,floorApplied: null == floorApplied ? _self.floorApplied : floorApplied // ignore: cast_nullable_to_non_nullable
as bool,macros: null == macros ? _self.macros : macros // ignore: cast_nullable_to_non_nullable
as Macros,waterTargetMl: null == waterTargetMl ? _self.waterTargetMl : waterTargetMl // ignore: cast_nullable_to_non_nullable
as int,bmi: freezed == bmi ? _self.bmi : bmi // ignore: cast_nullable_to_non_nullable
as double?,goal: freezed == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String?,floorNote: freezed == floorNote ? _self.floorNote : floorNote // ignore: cast_nullable_to_non_nullable
as String?,lowBmiNote: freezed == lowBmiNote ? _self.lowBmiNote : lowBmiNote // ignore: cast_nullable_to_non_nullable
as String?,disclaimer: freezed == disclaimer ? _self.disclaimer : disclaimer // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Targets
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MacrosCopyWith<$Res> get macros {
  
  return $MacrosCopyWith<$Res>(_self.macros, (value) {
    return _then(_self.copyWith(macros: value));
  });
}
}

/// @nodoc
mixin _$ScoreComponents {

 double get calories; double get water; double get exercise; double get sleep; double get streak;
/// Create a copy of ScoreComponents
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScoreComponentsCopyWith<ScoreComponents> get copyWith => _$ScoreComponentsCopyWithImpl<ScoreComponents>(this as ScoreComponents, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScoreComponents&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.water, water) || other.water == water)&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.sleep, sleep) || other.sleep == sleep)&&(identical(other.streak, streak) || other.streak == streak));
}


@override
int get hashCode => Object.hash(runtimeType,calories,water,exercise,sleep,streak);

@override
String toString() {
  return 'ScoreComponents(calories: $calories, water: $water, exercise: $exercise, sleep: $sleep, streak: $streak)';
}


}

/// @nodoc
abstract mixin class $ScoreComponentsCopyWith<$Res>  {
  factory $ScoreComponentsCopyWith(ScoreComponents value, $Res Function(ScoreComponents) _then) = _$ScoreComponentsCopyWithImpl;
@useResult
$Res call({
 double calories, double water, double exercise, double sleep, double streak
});




}
/// @nodoc
class _$ScoreComponentsCopyWithImpl<$Res>
    implements $ScoreComponentsCopyWith<$Res> {
  _$ScoreComponentsCopyWithImpl(this._self, this._then);

  final ScoreComponents _self;
  final $Res Function(ScoreComponents) _then;

/// Create a copy of ScoreComponents
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? calories = null,Object? water = null,Object? exercise = null,Object? sleep = null,Object? streak = null,}) {
  return _then(_self.copyWith(
calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double,water: null == water ? _self.water : water // ignore: cast_nullable_to_non_nullable
as double,exercise: null == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as double,sleep: null == sleep ? _self.sleep : sleep // ignore: cast_nullable_to_non_nullable
as double,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ScoreComponents].
extension ScoreComponentsPatterns on ScoreComponents {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScoreComponents value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScoreComponents() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScoreComponents value)  $default,){
final _that = this;
switch (_that) {
case _ScoreComponents():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScoreComponents value)?  $default,){
final _that = this;
switch (_that) {
case _ScoreComponents() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double calories,  double water,  double exercise,  double sleep,  double streak)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScoreComponents() when $default != null:
return $default(_that.calories,_that.water,_that.exercise,_that.sleep,_that.streak);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double calories,  double water,  double exercise,  double sleep,  double streak)  $default,) {final _that = this;
switch (_that) {
case _ScoreComponents():
return $default(_that.calories,_that.water,_that.exercise,_that.sleep,_that.streak);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double calories,  double water,  double exercise,  double sleep,  double streak)?  $default,) {final _that = this;
switch (_that) {
case _ScoreComponents() when $default != null:
return $default(_that.calories,_that.water,_that.exercise,_that.sleep,_that.streak);case _:
  return null;

}
}

}

/// @nodoc


class _ScoreComponents implements ScoreComponents {
  const _ScoreComponents({this.calories = 0, this.water = 0, this.exercise = 0, this.sleep = 0, this.streak = 0});
  

@override@JsonKey() final  double calories;
@override@JsonKey() final  double water;
@override@JsonKey() final  double exercise;
@override@JsonKey() final  double sleep;
@override@JsonKey() final  double streak;

/// Create a copy of ScoreComponents
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScoreComponentsCopyWith<_ScoreComponents> get copyWith => __$ScoreComponentsCopyWithImpl<_ScoreComponents>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScoreComponents&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.water, water) || other.water == water)&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.sleep, sleep) || other.sleep == sleep)&&(identical(other.streak, streak) || other.streak == streak));
}


@override
int get hashCode => Object.hash(runtimeType,calories,water,exercise,sleep,streak);

@override
String toString() {
  return 'ScoreComponents(calories: $calories, water: $water, exercise: $exercise, sleep: $sleep, streak: $streak)';
}


}

/// @nodoc
abstract mixin class _$ScoreComponentsCopyWith<$Res> implements $ScoreComponentsCopyWith<$Res> {
  factory _$ScoreComponentsCopyWith(_ScoreComponents value, $Res Function(_ScoreComponents) _then) = __$ScoreComponentsCopyWithImpl;
@override @useResult
$Res call({
 double calories, double water, double exercise, double sleep, double streak
});




}
/// @nodoc
class __$ScoreComponentsCopyWithImpl<$Res>
    implements _$ScoreComponentsCopyWith<$Res> {
  __$ScoreComponentsCopyWithImpl(this._self, this._then);

  final _ScoreComponents _self;
  final $Res Function(_ScoreComponents) _then;

/// Create a copy of ScoreComponents
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? calories = null,Object? water = null,Object? exercise = null,Object? sleep = null,Object? streak = null,}) {
  return _then(_ScoreComponents(
calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double,water: null == water ? _self.water : water // ignore: cast_nullable_to_non_nullable
as double,exercise: null == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as double,sleep: null == sleep ? _self.sleep : sleep // ignore: cast_nullable_to_non_nullable
as double,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$DailyScore {

 String get date; int get kcal; int get waterMl; int get activeMin; double get sleepHours; int get waterGoalMl; ScoreComponents get components; int get score; String get label; int get streak; DateTime? get updatedAt; double? get weatherTempC;
/// Create a copy of DailyScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyScoreCopyWith<DailyScore> get copyWith => _$DailyScoreCopyWithImpl<DailyScore>(this as DailyScore, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyScore&&(identical(other.date, date) || other.date == date)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.waterMl, waterMl) || other.waterMl == waterMl)&&(identical(other.activeMin, activeMin) || other.activeMin == activeMin)&&(identical(other.sleepHours, sleepHours) || other.sleepHours == sleepHours)&&(identical(other.waterGoalMl, waterGoalMl) || other.waterGoalMl == waterGoalMl)&&(identical(other.components, components) || other.components == components)&&(identical(other.score, score) || other.score == score)&&(identical(other.label, label) || other.label == label)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.weatherTempC, weatherTempC) || other.weatherTempC == weatherTempC));
}


@override
int get hashCode => Object.hash(runtimeType,date,kcal,waterMl,activeMin,sleepHours,waterGoalMl,components,score,label,streak,updatedAt,weatherTempC);

@override
String toString() {
  return 'DailyScore(date: $date, kcal: $kcal, waterMl: $waterMl, activeMin: $activeMin, sleepHours: $sleepHours, waterGoalMl: $waterGoalMl, components: $components, score: $score, label: $label, streak: $streak, updatedAt: $updatedAt, weatherTempC: $weatherTempC)';
}


}

/// @nodoc
abstract mixin class $DailyScoreCopyWith<$Res>  {
  factory $DailyScoreCopyWith(DailyScore value, $Res Function(DailyScore) _then) = _$DailyScoreCopyWithImpl;
@useResult
$Res call({
 String date, int kcal, int waterMl, int activeMin, double sleepHours, int waterGoalMl, ScoreComponents components, int score, String label, int streak, DateTime? updatedAt, double? weatherTempC
});


$ScoreComponentsCopyWith<$Res> get components;

}
/// @nodoc
class _$DailyScoreCopyWithImpl<$Res>
    implements $DailyScoreCopyWith<$Res> {
  _$DailyScoreCopyWithImpl(this._self, this._then);

  final DailyScore _self;
  final $Res Function(DailyScore) _then;

/// Create a copy of DailyScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? kcal = null,Object? waterMl = null,Object? activeMin = null,Object? sleepHours = null,Object? waterGoalMl = null,Object? components = null,Object? score = null,Object? label = null,Object? streak = null,Object? updatedAt = freezed,Object? weatherTempC = freezed,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,waterMl: null == waterMl ? _self.waterMl : waterMl // ignore: cast_nullable_to_non_nullable
as int,activeMin: null == activeMin ? _self.activeMin : activeMin // ignore: cast_nullable_to_non_nullable
as int,sleepHours: null == sleepHours ? _self.sleepHours : sleepHours // ignore: cast_nullable_to_non_nullable
as double,waterGoalMl: null == waterGoalMl ? _self.waterGoalMl : waterGoalMl // ignore: cast_nullable_to_non_nullable
as int,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as ScoreComponents,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,weatherTempC: freezed == weatherTempC ? _self.weatherTempC : weatherTempC // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of DailyScore
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScoreComponentsCopyWith<$Res> get components {
  
  return $ScoreComponentsCopyWith<$Res>(_self.components, (value) {
    return _then(_self.copyWith(components: value));
  });
}
}


/// Adds pattern-matching-related methods to [DailyScore].
extension DailyScorePatterns on DailyScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyScore value)  $default,){
final _that = this;
switch (_that) {
case _DailyScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyScore value)?  $default,){
final _that = this;
switch (_that) {
case _DailyScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int kcal,  int waterMl,  int activeMin,  double sleepHours,  int waterGoalMl,  ScoreComponents components,  int score,  String label,  int streak,  DateTime? updatedAt,  double? weatherTempC)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyScore() when $default != null:
return $default(_that.date,_that.kcal,_that.waterMl,_that.activeMin,_that.sleepHours,_that.waterGoalMl,_that.components,_that.score,_that.label,_that.streak,_that.updatedAt,_that.weatherTempC);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int kcal,  int waterMl,  int activeMin,  double sleepHours,  int waterGoalMl,  ScoreComponents components,  int score,  String label,  int streak,  DateTime? updatedAt,  double? weatherTempC)  $default,) {final _that = this;
switch (_that) {
case _DailyScore():
return $default(_that.date,_that.kcal,_that.waterMl,_that.activeMin,_that.sleepHours,_that.waterGoalMl,_that.components,_that.score,_that.label,_that.streak,_that.updatedAt,_that.weatherTempC);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int kcal,  int waterMl,  int activeMin,  double sleepHours,  int waterGoalMl,  ScoreComponents components,  int score,  String label,  int streak,  DateTime? updatedAt,  double? weatherTempC)?  $default,) {final _that = this;
switch (_that) {
case _DailyScore() when $default != null:
return $default(_that.date,_that.kcal,_that.waterMl,_that.activeMin,_that.sleepHours,_that.waterGoalMl,_that.components,_that.score,_that.label,_that.streak,_that.updatedAt,_that.weatherTempC);case _:
  return null;

}
}

}

/// @nodoc


class _DailyScore implements DailyScore {
  const _DailyScore({required this.date, this.kcal = 0, this.waterMl = 0, this.activeMin = 0, this.sleepHours = 0, required this.waterGoalMl, required this.components, required this.score, required this.label, this.streak = 0, this.updatedAt, this.weatherTempC});
  

@override final  String date;
@override@JsonKey() final  int kcal;
@override@JsonKey() final  int waterMl;
@override@JsonKey() final  int activeMin;
@override@JsonKey() final  double sleepHours;
@override final  int waterGoalMl;
@override final  ScoreComponents components;
@override final  int score;
@override final  String label;
@override@JsonKey() final  int streak;
@override final  DateTime? updatedAt;
@override final  double? weatherTempC;

/// Create a copy of DailyScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyScoreCopyWith<_DailyScore> get copyWith => __$DailyScoreCopyWithImpl<_DailyScore>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyScore&&(identical(other.date, date) || other.date == date)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.waterMl, waterMl) || other.waterMl == waterMl)&&(identical(other.activeMin, activeMin) || other.activeMin == activeMin)&&(identical(other.sleepHours, sleepHours) || other.sleepHours == sleepHours)&&(identical(other.waterGoalMl, waterGoalMl) || other.waterGoalMl == waterGoalMl)&&(identical(other.components, components) || other.components == components)&&(identical(other.score, score) || other.score == score)&&(identical(other.label, label) || other.label == label)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.weatherTempC, weatherTempC) || other.weatherTempC == weatherTempC));
}


@override
int get hashCode => Object.hash(runtimeType,date,kcal,waterMl,activeMin,sleepHours,waterGoalMl,components,score,label,streak,updatedAt,weatherTempC);

@override
String toString() {
  return 'DailyScore(date: $date, kcal: $kcal, waterMl: $waterMl, activeMin: $activeMin, sleepHours: $sleepHours, waterGoalMl: $waterGoalMl, components: $components, score: $score, label: $label, streak: $streak, updatedAt: $updatedAt, weatherTempC: $weatherTempC)';
}


}

/// @nodoc
abstract mixin class _$DailyScoreCopyWith<$Res> implements $DailyScoreCopyWith<$Res> {
  factory _$DailyScoreCopyWith(_DailyScore value, $Res Function(_DailyScore) _then) = __$DailyScoreCopyWithImpl;
@override @useResult
$Res call({
 String date, int kcal, int waterMl, int activeMin, double sleepHours, int waterGoalMl, ScoreComponents components, int score, String label, int streak, DateTime? updatedAt, double? weatherTempC
});


@override $ScoreComponentsCopyWith<$Res> get components;

}
/// @nodoc
class __$DailyScoreCopyWithImpl<$Res>
    implements _$DailyScoreCopyWith<$Res> {
  __$DailyScoreCopyWithImpl(this._self, this._then);

  final _DailyScore _self;
  final $Res Function(_DailyScore) _then;

/// Create a copy of DailyScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? kcal = null,Object? waterMl = null,Object? activeMin = null,Object? sleepHours = null,Object? waterGoalMl = null,Object? components = null,Object? score = null,Object? label = null,Object? streak = null,Object? updatedAt = freezed,Object? weatherTempC = freezed,}) {
  return _then(_DailyScore(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,waterMl: null == waterMl ? _self.waterMl : waterMl // ignore: cast_nullable_to_non_nullable
as int,activeMin: null == activeMin ? _self.activeMin : activeMin // ignore: cast_nullable_to_non_nullable
as int,sleepHours: null == sleepHours ? _self.sleepHours : sleepHours // ignore: cast_nullable_to_non_nullable
as double,waterGoalMl: null == waterGoalMl ? _self.waterGoalMl : waterGoalMl // ignore: cast_nullable_to_non_nullable
as int,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as ScoreComponents,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,weatherTempC: freezed == weatherTempC ? _self.weatherTempC : weatherTempC // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of DailyScore
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScoreComponentsCopyWith<$Res> get components {
  
  return $ScoreComponentsCopyWith<$Res>(_self.components, (value) {
    return _then(_self.copyWith(components: value));
  });
}
}

/// @nodoc
mixin _$WeatherInfo {

 bool get available; bool get stale; String get city; double? get tempC; String? get condition; String? get tip; int get hydrationBonusMl; String get attribution;
/// Create a copy of WeatherInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherInfoCopyWith<WeatherInfo> get copyWith => _$WeatherInfoCopyWithImpl<WeatherInfo>(this as WeatherInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherInfo&&(identical(other.available, available) || other.available == available)&&(identical(other.stale, stale) || other.stale == stale)&&(identical(other.city, city) || other.city == city)&&(identical(other.tempC, tempC) || other.tempC == tempC)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.tip, tip) || other.tip == tip)&&(identical(other.hydrationBonusMl, hydrationBonusMl) || other.hydrationBonusMl == hydrationBonusMl)&&(identical(other.attribution, attribution) || other.attribution == attribution));
}


@override
int get hashCode => Object.hash(runtimeType,available,stale,city,tempC,condition,tip,hydrationBonusMl,attribution);

@override
String toString() {
  return 'WeatherInfo(available: $available, stale: $stale, city: $city, tempC: $tempC, condition: $condition, tip: $tip, hydrationBonusMl: $hydrationBonusMl, attribution: $attribution)';
}


}

/// @nodoc
abstract mixin class $WeatherInfoCopyWith<$Res>  {
  factory $WeatherInfoCopyWith(WeatherInfo value, $Res Function(WeatherInfo) _then) = _$WeatherInfoCopyWithImpl;
@useResult
$Res call({
 bool available, bool stale, String city, double? tempC, String? condition, String? tip, int hydrationBonusMl, String attribution
});




}
/// @nodoc
class _$WeatherInfoCopyWithImpl<$Res>
    implements $WeatherInfoCopyWith<$Res> {
  _$WeatherInfoCopyWithImpl(this._self, this._then);

  final WeatherInfo _self;
  final $Res Function(WeatherInfo) _then;

/// Create a copy of WeatherInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? stale = null,Object? city = null,Object? tempC = freezed,Object? condition = freezed,Object? tip = freezed,Object? hydrationBonusMl = null,Object? attribution = null,}) {
  return _then(_self.copyWith(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,tempC: freezed == tempC ? _self.tempC : tempC // ignore: cast_nullable_to_non_nullable
as double?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String?,tip: freezed == tip ? _self.tip : tip // ignore: cast_nullable_to_non_nullable
as String?,hydrationBonusMl: null == hydrationBonusMl ? _self.hydrationBonusMl : hydrationBonusMl // ignore: cast_nullable_to_non_nullable
as int,attribution: null == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WeatherInfo].
extension WeatherInfoPatterns on WeatherInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeatherInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeatherInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeatherInfo value)  $default,){
final _that = this;
switch (_that) {
case _WeatherInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeatherInfo value)?  $default,){
final _that = this;
switch (_that) {
case _WeatherInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  bool stale,  String city,  double? tempC,  String? condition,  String? tip,  int hydrationBonusMl,  String attribution)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeatherInfo() when $default != null:
return $default(_that.available,_that.stale,_that.city,_that.tempC,_that.condition,_that.tip,_that.hydrationBonusMl,_that.attribution);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  bool stale,  String city,  double? tempC,  String? condition,  String? tip,  int hydrationBonusMl,  String attribution)  $default,) {final _that = this;
switch (_that) {
case _WeatherInfo():
return $default(_that.available,_that.stale,_that.city,_that.tempC,_that.condition,_that.tip,_that.hydrationBonusMl,_that.attribution);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  bool stale,  String city,  double? tempC,  String? condition,  String? tip,  int hydrationBonusMl,  String attribution)?  $default,) {final _that = this;
switch (_that) {
case _WeatherInfo() when $default != null:
return $default(_that.available,_that.stale,_that.city,_that.tempC,_that.condition,_that.tip,_that.hydrationBonusMl,_that.attribution);case _:
  return null;

}
}

}

/// @nodoc


class _WeatherInfo implements WeatherInfo {
  const _WeatherInfo({required this.available, this.stale = false, this.city = '', this.tempC, this.condition, this.tip, this.hydrationBonusMl = 0, this.attribution = ''});
  

@override final  bool available;
@override@JsonKey() final  bool stale;
@override@JsonKey() final  String city;
@override final  double? tempC;
@override final  String? condition;
@override final  String? tip;
@override@JsonKey() final  int hydrationBonusMl;
@override@JsonKey() final  String attribution;

/// Create a copy of WeatherInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherInfoCopyWith<_WeatherInfo> get copyWith => __$WeatherInfoCopyWithImpl<_WeatherInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherInfo&&(identical(other.available, available) || other.available == available)&&(identical(other.stale, stale) || other.stale == stale)&&(identical(other.city, city) || other.city == city)&&(identical(other.tempC, tempC) || other.tempC == tempC)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.tip, tip) || other.tip == tip)&&(identical(other.hydrationBonusMl, hydrationBonusMl) || other.hydrationBonusMl == hydrationBonusMl)&&(identical(other.attribution, attribution) || other.attribution == attribution));
}


@override
int get hashCode => Object.hash(runtimeType,available,stale,city,tempC,condition,tip,hydrationBonusMl,attribution);

@override
String toString() {
  return 'WeatherInfo(available: $available, stale: $stale, city: $city, tempC: $tempC, condition: $condition, tip: $tip, hydrationBonusMl: $hydrationBonusMl, attribution: $attribution)';
}


}

/// @nodoc
abstract mixin class _$WeatherInfoCopyWith<$Res> implements $WeatherInfoCopyWith<$Res> {
  factory _$WeatherInfoCopyWith(_WeatherInfo value, $Res Function(_WeatherInfo) _then) = __$WeatherInfoCopyWithImpl;
@override @useResult
$Res call({
 bool available, bool stale, String city, double? tempC, String? condition, String? tip, int hydrationBonusMl, String attribution
});




}
/// @nodoc
class __$WeatherInfoCopyWithImpl<$Res>
    implements _$WeatherInfoCopyWith<$Res> {
  __$WeatherInfoCopyWithImpl(this._self, this._then);

  final _WeatherInfo _self;
  final $Res Function(_WeatherInfo) _then;

/// Create a copy of WeatherInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? stale = null,Object? city = null,Object? tempC = freezed,Object? condition = freezed,Object? tip = freezed,Object? hydrationBonusMl = null,Object? attribution = null,}) {
  return _then(_WeatherInfo(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,tempC: freezed == tempC ? _self.tempC : tempC // ignore: cast_nullable_to_non_nullable
as double?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String?,tip: freezed == tip ? _self.tip : tip // ignore: cast_nullable_to_non_nullable
as String?,hydrationBonusMl: null == hydrationBonusMl ? _self.hydrationBonusMl : hydrationBonusMl // ignore: cast_nullable_to_non_nullable
as int,attribution: null == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$DayScore {

 String get date; int? get score;
/// Create a copy of DayScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayScoreCopyWith<DayScore> get copyWith => _$DayScoreCopyWithImpl<DayScore>(this as DayScore, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayScore&&(identical(other.date, date) || other.date == date)&&(identical(other.score, score) || other.score == score));
}


@override
int get hashCode => Object.hash(runtimeType,date,score);

@override
String toString() {
  return 'DayScore(date: $date, score: $score)';
}


}

/// @nodoc
abstract mixin class $DayScoreCopyWith<$Res>  {
  factory $DayScoreCopyWith(DayScore value, $Res Function(DayScore) _then) = _$DayScoreCopyWithImpl;
@useResult
$Res call({
 String date, int? score
});




}
/// @nodoc
class _$DayScoreCopyWithImpl<$Res>
    implements $DayScoreCopyWith<$Res> {
  _$DayScoreCopyWithImpl(this._self, this._then);

  final DayScore _self;
  final $Res Function(DayScore) _then;

/// Create a copy of DayScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? score = freezed,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DayScore].
extension DayScorePatterns on DayScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayScore value)  $default,){
final _that = this;
switch (_that) {
case _DayScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayScore value)?  $default,){
final _that = this;
switch (_that) {
case _DayScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int? score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayScore() when $default != null:
return $default(_that.date,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int? score)  $default,) {final _that = this;
switch (_that) {
case _DayScore():
return $default(_that.date,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int? score)?  $default,) {final _that = this;
switch (_that) {
case _DayScore() when $default != null:
return $default(_that.date,_that.score);case _:
  return null;

}
}

}

/// @nodoc


class _DayScore implements DayScore {
  const _DayScore({required this.date, this.score});
  

@override final  String date;
@override final  int? score;

/// Create a copy of DayScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayScoreCopyWith<_DayScore> get copyWith => __$DayScoreCopyWithImpl<_DayScore>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayScore&&(identical(other.date, date) || other.date == date)&&(identical(other.score, score) || other.score == score));
}


@override
int get hashCode => Object.hash(runtimeType,date,score);

@override
String toString() {
  return 'DayScore(date: $date, score: $score)';
}


}

/// @nodoc
abstract mixin class _$DayScoreCopyWith<$Res> implements $DayScoreCopyWith<$Res> {
  factory _$DayScoreCopyWith(_DayScore value, $Res Function(_DayScore) _then) = __$DayScoreCopyWithImpl;
@override @useResult
$Res call({
 String date, int? score
});




}
/// @nodoc
class __$DayScoreCopyWithImpl<$Res>
    implements _$DayScoreCopyWith<$Res> {
  __$DayScoreCopyWithImpl(this._self, this._then);

  final _DayScore _self;
  final $Res Function(_DayScore) _then;

/// Create a copy of DayScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? score = freezed,}) {
  return _then(_DayScore(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$Insight {

 String get id; String get severity; String get message;
/// Create a copy of Insight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InsightCopyWith<Insight> get copyWith => _$InsightCopyWithImpl<Insight>(this as Insight, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Insight&&(identical(other.id, id) || other.id == id)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,id,severity,message);

@override
String toString() {
  return 'Insight(id: $id, severity: $severity, message: $message)';
}


}

/// @nodoc
abstract mixin class $InsightCopyWith<$Res>  {
  factory $InsightCopyWith(Insight value, $Res Function(Insight) _then) = _$InsightCopyWithImpl;
@useResult
$Res call({
 String id, String severity, String message
});




}
/// @nodoc
class _$InsightCopyWithImpl<$Res>
    implements $InsightCopyWith<$Res> {
  _$InsightCopyWithImpl(this._self, this._then);

  final Insight _self;
  final $Res Function(Insight) _then;

/// Create a copy of Insight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? severity = null,Object? message = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Insight].
extension InsightPatterns on Insight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Insight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Insight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Insight value)  $default,){
final _that = this;
switch (_that) {
case _Insight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Insight value)?  $default,){
final _that = this;
switch (_that) {
case _Insight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String severity,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Insight() when $default != null:
return $default(_that.id,_that.severity,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String severity,  String message)  $default,) {final _that = this;
switch (_that) {
case _Insight():
return $default(_that.id,_that.severity,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String severity,  String message)?  $default,) {final _that = this;
switch (_that) {
case _Insight() when $default != null:
return $default(_that.id,_that.severity,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Insight implements Insight {
  const _Insight({required this.id, required this.severity, required this.message});
  

@override final  String id;
@override final  String severity;
@override final  String message;

/// Create a copy of Insight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InsightCopyWith<_Insight> get copyWith => __$InsightCopyWithImpl<_Insight>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Insight&&(identical(other.id, id) || other.id == id)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,id,severity,message);

@override
String toString() {
  return 'Insight(id: $id, severity: $severity, message: $message)';
}


}

/// @nodoc
abstract mixin class _$InsightCopyWith<$Res> implements $InsightCopyWith<$Res> {
  factory _$InsightCopyWith(_Insight value, $Res Function(_Insight) _then) = __$InsightCopyWithImpl;
@override @useResult
$Res call({
 String id, String severity, String message
});




}
/// @nodoc
class __$InsightCopyWithImpl<$Res>
    implements _$InsightCopyWith<$Res> {
  __$InsightCopyWithImpl(this._self, this._then);

  final _Insight _self;
  final $Res Function(_Insight) _then;

/// Create a copy of Insight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? severity = null,Object? message = null,}) {
  return _then(_Insight(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GoalSuggestion {

 String get goal; int get calorieTarget; int get waterTargetMl; double? get adherence; double? get weightSlopeKgPerWeek; List<String> get flags; List<String> get rationale;
/// Create a copy of GoalSuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalSuggestionCopyWith<GoalSuggestion> get copyWith => _$GoalSuggestionCopyWithImpl<GoalSuggestion>(this as GoalSuggestion, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GoalSuggestion&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.calorieTarget, calorieTarget) || other.calorieTarget == calorieTarget)&&(identical(other.waterTargetMl, waterTargetMl) || other.waterTargetMl == waterTargetMl)&&(identical(other.adherence, adherence) || other.adherence == adherence)&&(identical(other.weightSlopeKgPerWeek, weightSlopeKgPerWeek) || other.weightSlopeKgPerWeek == weightSlopeKgPerWeek)&&const DeepCollectionEquality().equals(other.flags, flags)&&const DeepCollectionEquality().equals(other.rationale, rationale));
}


@override
int get hashCode => Object.hash(runtimeType,goal,calorieTarget,waterTargetMl,adherence,weightSlopeKgPerWeek,const DeepCollectionEquality().hash(flags),const DeepCollectionEquality().hash(rationale));

@override
String toString() {
  return 'GoalSuggestion(goal: $goal, calorieTarget: $calorieTarget, waterTargetMl: $waterTargetMl, adherence: $adherence, weightSlopeKgPerWeek: $weightSlopeKgPerWeek, flags: $flags, rationale: $rationale)';
}


}

/// @nodoc
abstract mixin class $GoalSuggestionCopyWith<$Res>  {
  factory $GoalSuggestionCopyWith(GoalSuggestion value, $Res Function(GoalSuggestion) _then) = _$GoalSuggestionCopyWithImpl;
@useResult
$Res call({
 String goal, int calorieTarget, int waterTargetMl, double? adherence, double? weightSlopeKgPerWeek, List<String> flags, List<String> rationale
});




}
/// @nodoc
class _$GoalSuggestionCopyWithImpl<$Res>
    implements $GoalSuggestionCopyWith<$Res> {
  _$GoalSuggestionCopyWithImpl(this._self, this._then);

  final GoalSuggestion _self;
  final $Res Function(GoalSuggestion) _then;

/// Create a copy of GoalSuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? goal = null,Object? calorieTarget = null,Object? waterTargetMl = null,Object? adherence = freezed,Object? weightSlopeKgPerWeek = freezed,Object? flags = null,Object? rationale = null,}) {
  return _then(_self.copyWith(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String,calorieTarget: null == calorieTarget ? _self.calorieTarget : calorieTarget // ignore: cast_nullable_to_non_nullable
as int,waterTargetMl: null == waterTargetMl ? _self.waterTargetMl : waterTargetMl // ignore: cast_nullable_to_non_nullable
as int,adherence: freezed == adherence ? _self.adherence : adherence // ignore: cast_nullable_to_non_nullable
as double?,weightSlopeKgPerWeek: freezed == weightSlopeKgPerWeek ? _self.weightSlopeKgPerWeek : weightSlopeKgPerWeek // ignore: cast_nullable_to_non_nullable
as double?,flags: null == flags ? _self.flags : flags // ignore: cast_nullable_to_non_nullable
as List<String>,rationale: null == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [GoalSuggestion].
extension GoalSuggestionPatterns on GoalSuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GoalSuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GoalSuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GoalSuggestion value)  $default,){
final _that = this;
switch (_that) {
case _GoalSuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GoalSuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _GoalSuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String goal,  int calorieTarget,  int waterTargetMl,  double? adherence,  double? weightSlopeKgPerWeek,  List<String> flags,  List<String> rationale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GoalSuggestion() when $default != null:
return $default(_that.goal,_that.calorieTarget,_that.waterTargetMl,_that.adherence,_that.weightSlopeKgPerWeek,_that.flags,_that.rationale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String goal,  int calorieTarget,  int waterTargetMl,  double? adherence,  double? weightSlopeKgPerWeek,  List<String> flags,  List<String> rationale)  $default,) {final _that = this;
switch (_that) {
case _GoalSuggestion():
return $default(_that.goal,_that.calorieTarget,_that.waterTargetMl,_that.adherence,_that.weightSlopeKgPerWeek,_that.flags,_that.rationale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String goal,  int calorieTarget,  int waterTargetMl,  double? adherence,  double? weightSlopeKgPerWeek,  List<String> flags,  List<String> rationale)?  $default,) {final _that = this;
switch (_that) {
case _GoalSuggestion() when $default != null:
return $default(_that.goal,_that.calorieTarget,_that.waterTargetMl,_that.adherence,_that.weightSlopeKgPerWeek,_that.flags,_that.rationale);case _:
  return null;

}
}

}

/// @nodoc


class _GoalSuggestion implements GoalSuggestion {
  const _GoalSuggestion({required this.goal, required this.calorieTarget, required this.waterTargetMl, this.adherence, this.weightSlopeKgPerWeek, final  List<String> flags = const <String>[], final  List<String> rationale = const <String>[]}): _flags = flags,_rationale = rationale;
  

@override final  String goal;
@override final  int calorieTarget;
@override final  int waterTargetMl;
@override final  double? adherence;
@override final  double? weightSlopeKgPerWeek;
 final  List<String> _flags;
@override@JsonKey() List<String> get flags {
  if (_flags is EqualUnmodifiableListView) return _flags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_flags);
}

 final  List<String> _rationale;
@override@JsonKey() List<String> get rationale {
  if (_rationale is EqualUnmodifiableListView) return _rationale;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rationale);
}


/// Create a copy of GoalSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GoalSuggestionCopyWith<_GoalSuggestion> get copyWith => __$GoalSuggestionCopyWithImpl<_GoalSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GoalSuggestion&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.calorieTarget, calorieTarget) || other.calorieTarget == calorieTarget)&&(identical(other.waterTargetMl, waterTargetMl) || other.waterTargetMl == waterTargetMl)&&(identical(other.adherence, adherence) || other.adherence == adherence)&&(identical(other.weightSlopeKgPerWeek, weightSlopeKgPerWeek) || other.weightSlopeKgPerWeek == weightSlopeKgPerWeek)&&const DeepCollectionEquality().equals(other._flags, _flags)&&const DeepCollectionEquality().equals(other._rationale, _rationale));
}


@override
int get hashCode => Object.hash(runtimeType,goal,calorieTarget,waterTargetMl,adherence,weightSlopeKgPerWeek,const DeepCollectionEquality().hash(_flags),const DeepCollectionEquality().hash(_rationale));

@override
String toString() {
  return 'GoalSuggestion(goal: $goal, calorieTarget: $calorieTarget, waterTargetMl: $waterTargetMl, adherence: $adherence, weightSlopeKgPerWeek: $weightSlopeKgPerWeek, flags: $flags, rationale: $rationale)';
}


}

/// @nodoc
abstract mixin class _$GoalSuggestionCopyWith<$Res> implements $GoalSuggestionCopyWith<$Res> {
  factory _$GoalSuggestionCopyWith(_GoalSuggestion value, $Res Function(_GoalSuggestion) _then) = __$GoalSuggestionCopyWithImpl;
@override @useResult
$Res call({
 String goal, int calorieTarget, int waterTargetMl, double? adherence, double? weightSlopeKgPerWeek, List<String> flags, List<String> rationale
});




}
/// @nodoc
class __$GoalSuggestionCopyWithImpl<$Res>
    implements _$GoalSuggestionCopyWith<$Res> {
  __$GoalSuggestionCopyWithImpl(this._self, this._then);

  final _GoalSuggestion _self;
  final $Res Function(_GoalSuggestion) _then;

/// Create a copy of GoalSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? goal = null,Object? calorieTarget = null,Object? waterTargetMl = null,Object? adherence = freezed,Object? weightSlopeKgPerWeek = freezed,Object? flags = null,Object? rationale = null,}) {
  return _then(_GoalSuggestion(
goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String,calorieTarget: null == calorieTarget ? _self.calorieTarget : calorieTarget // ignore: cast_nullable_to_non_nullable
as int,waterTargetMl: null == waterTargetMl ? _self.waterTargetMl : waterTargetMl // ignore: cast_nullable_to_non_nullable
as int,adherence: freezed == adherence ? _self.adherence : adherence // ignore: cast_nullable_to_non_nullable
as double?,weightSlopeKgPerWeek: freezed == weightSlopeKgPerWeek ? _self.weightSlopeKgPerWeek : weightSlopeKgPerWeek // ignore: cast_nullable_to_non_nullable
as double?,flags: null == flags ? _self._flags : flags // ignore: cast_nullable_to_non_nullable
as List<String>,rationale: null == rationale ? _self._rationale : rationale // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$WeeklyReport {

 String get week; int? get avgScore; int get daysLogged; DayScore? get bestDay; DayScore? get worstDay; List<DayScore> get trend; List<Insight> get insights; GoalSuggestion? get suggestion;
/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklyReportCopyWith<WeeklyReport> get copyWith => _$WeeklyReportCopyWithImpl<WeeklyReport>(this as WeeklyReport, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklyReport&&(identical(other.week, week) || other.week == week)&&(identical(other.avgScore, avgScore) || other.avgScore == avgScore)&&(identical(other.daysLogged, daysLogged) || other.daysLogged == daysLogged)&&(identical(other.bestDay, bestDay) || other.bestDay == bestDay)&&(identical(other.worstDay, worstDay) || other.worstDay == worstDay)&&const DeepCollectionEquality().equals(other.trend, trend)&&const DeepCollectionEquality().equals(other.insights, insights)&&(identical(other.suggestion, suggestion) || other.suggestion == suggestion));
}


@override
int get hashCode => Object.hash(runtimeType,week,avgScore,daysLogged,bestDay,worstDay,const DeepCollectionEquality().hash(trend),const DeepCollectionEquality().hash(insights),suggestion);

@override
String toString() {
  return 'WeeklyReport(week: $week, avgScore: $avgScore, daysLogged: $daysLogged, bestDay: $bestDay, worstDay: $worstDay, trend: $trend, insights: $insights, suggestion: $suggestion)';
}


}

/// @nodoc
abstract mixin class $WeeklyReportCopyWith<$Res>  {
  factory $WeeklyReportCopyWith(WeeklyReport value, $Res Function(WeeklyReport) _then) = _$WeeklyReportCopyWithImpl;
@useResult
$Res call({
 String week, int? avgScore, int daysLogged, DayScore? bestDay, DayScore? worstDay, List<DayScore> trend, List<Insight> insights, GoalSuggestion? suggestion
});


$DayScoreCopyWith<$Res>? get bestDay;$DayScoreCopyWith<$Res>? get worstDay;$GoalSuggestionCopyWith<$Res>? get suggestion;

}
/// @nodoc
class _$WeeklyReportCopyWithImpl<$Res>
    implements $WeeklyReportCopyWith<$Res> {
  _$WeeklyReportCopyWithImpl(this._self, this._then);

  final WeeklyReport _self;
  final $Res Function(WeeklyReport) _then;

/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? week = null,Object? avgScore = freezed,Object? daysLogged = null,Object? bestDay = freezed,Object? worstDay = freezed,Object? trend = null,Object? insights = null,Object? suggestion = freezed,}) {
  return _then(_self.copyWith(
week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as String,avgScore: freezed == avgScore ? _self.avgScore : avgScore // ignore: cast_nullable_to_non_nullable
as int?,daysLogged: null == daysLogged ? _self.daysLogged : daysLogged // ignore: cast_nullable_to_non_nullable
as int,bestDay: freezed == bestDay ? _self.bestDay : bestDay // ignore: cast_nullable_to_non_nullable
as DayScore?,worstDay: freezed == worstDay ? _self.worstDay : worstDay // ignore: cast_nullable_to_non_nullable
as DayScore?,trend: null == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as List<DayScore>,insights: null == insights ? _self.insights : insights // ignore: cast_nullable_to_non_nullable
as List<Insight>,suggestion: freezed == suggestion ? _self.suggestion : suggestion // ignore: cast_nullable_to_non_nullable
as GoalSuggestion?,
  ));
}
/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayScoreCopyWith<$Res>? get bestDay {
    if (_self.bestDay == null) {
    return null;
  }

  return $DayScoreCopyWith<$Res>(_self.bestDay!, (value) {
    return _then(_self.copyWith(bestDay: value));
  });
}/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayScoreCopyWith<$Res>? get worstDay {
    if (_self.worstDay == null) {
    return null;
  }

  return $DayScoreCopyWith<$Res>(_self.worstDay!, (value) {
    return _then(_self.copyWith(worstDay: value));
  });
}/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GoalSuggestionCopyWith<$Res>? get suggestion {
    if (_self.suggestion == null) {
    return null;
  }

  return $GoalSuggestionCopyWith<$Res>(_self.suggestion!, (value) {
    return _then(_self.copyWith(suggestion: value));
  });
}
}


/// Adds pattern-matching-related methods to [WeeklyReport].
extension WeeklyReportPatterns on WeeklyReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklyReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklyReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklyReport value)  $default,){
final _that = this;
switch (_that) {
case _WeeklyReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklyReport value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklyReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String week,  int? avgScore,  int daysLogged,  DayScore? bestDay,  DayScore? worstDay,  List<DayScore> trend,  List<Insight> insights,  GoalSuggestion? suggestion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklyReport() when $default != null:
return $default(_that.week,_that.avgScore,_that.daysLogged,_that.bestDay,_that.worstDay,_that.trend,_that.insights,_that.suggestion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String week,  int? avgScore,  int daysLogged,  DayScore? bestDay,  DayScore? worstDay,  List<DayScore> trend,  List<Insight> insights,  GoalSuggestion? suggestion)  $default,) {final _that = this;
switch (_that) {
case _WeeklyReport():
return $default(_that.week,_that.avgScore,_that.daysLogged,_that.bestDay,_that.worstDay,_that.trend,_that.insights,_that.suggestion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String week,  int? avgScore,  int daysLogged,  DayScore? bestDay,  DayScore? worstDay,  List<DayScore> trend,  List<Insight> insights,  GoalSuggestion? suggestion)?  $default,) {final _that = this;
switch (_that) {
case _WeeklyReport() when $default != null:
return $default(_that.week,_that.avgScore,_that.daysLogged,_that.bestDay,_that.worstDay,_that.trend,_that.insights,_that.suggestion);case _:
  return null;

}
}

}

/// @nodoc


class _WeeklyReport implements WeeklyReport {
  const _WeeklyReport({required this.week, this.avgScore, this.daysLogged = 0, this.bestDay, this.worstDay, final  List<DayScore> trend = const <DayScore>[], final  List<Insight> insights = const <Insight>[], this.suggestion}): _trend = trend,_insights = insights;
  

@override final  String week;
@override final  int? avgScore;
@override@JsonKey() final  int daysLogged;
@override final  DayScore? bestDay;
@override final  DayScore? worstDay;
 final  List<DayScore> _trend;
@override@JsonKey() List<DayScore> get trend {
  if (_trend is EqualUnmodifiableListView) return _trend;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trend);
}

 final  List<Insight> _insights;
@override@JsonKey() List<Insight> get insights {
  if (_insights is EqualUnmodifiableListView) return _insights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_insights);
}

@override final  GoalSuggestion? suggestion;

/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklyReportCopyWith<_WeeklyReport> get copyWith => __$WeeklyReportCopyWithImpl<_WeeklyReport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklyReport&&(identical(other.week, week) || other.week == week)&&(identical(other.avgScore, avgScore) || other.avgScore == avgScore)&&(identical(other.daysLogged, daysLogged) || other.daysLogged == daysLogged)&&(identical(other.bestDay, bestDay) || other.bestDay == bestDay)&&(identical(other.worstDay, worstDay) || other.worstDay == worstDay)&&const DeepCollectionEquality().equals(other._trend, _trend)&&const DeepCollectionEquality().equals(other._insights, _insights)&&(identical(other.suggestion, suggestion) || other.suggestion == suggestion));
}


@override
int get hashCode => Object.hash(runtimeType,week,avgScore,daysLogged,bestDay,worstDay,const DeepCollectionEquality().hash(_trend),const DeepCollectionEquality().hash(_insights),suggestion);

@override
String toString() {
  return 'WeeklyReport(week: $week, avgScore: $avgScore, daysLogged: $daysLogged, bestDay: $bestDay, worstDay: $worstDay, trend: $trend, insights: $insights, suggestion: $suggestion)';
}


}

/// @nodoc
abstract mixin class _$WeeklyReportCopyWith<$Res> implements $WeeklyReportCopyWith<$Res> {
  factory _$WeeklyReportCopyWith(_WeeklyReport value, $Res Function(_WeeklyReport) _then) = __$WeeklyReportCopyWithImpl;
@override @useResult
$Res call({
 String week, int? avgScore, int daysLogged, DayScore? bestDay, DayScore? worstDay, List<DayScore> trend, List<Insight> insights, GoalSuggestion? suggestion
});


@override $DayScoreCopyWith<$Res>? get bestDay;@override $DayScoreCopyWith<$Res>? get worstDay;@override $GoalSuggestionCopyWith<$Res>? get suggestion;

}
/// @nodoc
class __$WeeklyReportCopyWithImpl<$Res>
    implements _$WeeklyReportCopyWith<$Res> {
  __$WeeklyReportCopyWithImpl(this._self, this._then);

  final _WeeklyReport _self;
  final $Res Function(_WeeklyReport) _then;

/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? week = null,Object? avgScore = freezed,Object? daysLogged = null,Object? bestDay = freezed,Object? worstDay = freezed,Object? trend = null,Object? insights = null,Object? suggestion = freezed,}) {
  return _then(_WeeklyReport(
week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as String,avgScore: freezed == avgScore ? _self.avgScore : avgScore // ignore: cast_nullable_to_non_nullable
as int?,daysLogged: null == daysLogged ? _self.daysLogged : daysLogged // ignore: cast_nullable_to_non_nullable
as int,bestDay: freezed == bestDay ? _self.bestDay : bestDay // ignore: cast_nullable_to_non_nullable
as DayScore?,worstDay: freezed == worstDay ? _self.worstDay : worstDay // ignore: cast_nullable_to_non_nullable
as DayScore?,trend: null == trend ? _self._trend : trend // ignore: cast_nullable_to_non_nullable
as List<DayScore>,insights: null == insights ? _self._insights : insights // ignore: cast_nullable_to_non_nullable
as List<Insight>,suggestion: freezed == suggestion ? _self.suggestion : suggestion // ignore: cast_nullable_to_non_nullable
as GoalSuggestion?,
  ));
}

/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayScoreCopyWith<$Res>? get bestDay {
    if (_self.bestDay == null) {
    return null;
  }

  return $DayScoreCopyWith<$Res>(_self.bestDay!, (value) {
    return _then(_self.copyWith(bestDay: value));
  });
}/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayScoreCopyWith<$Res>? get worstDay {
    if (_self.worstDay == null) {
    return null;
  }

  return $DayScoreCopyWith<$Res>(_self.worstDay!, (value) {
    return _then(_self.copyWith(worstDay: value));
  });
}/// Create a copy of WeeklyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GoalSuggestionCopyWith<$Res>? get suggestion {
    if (_self.suggestion == null) {
    return null;
  }

  return $GoalSuggestionCopyWith<$Res>(_self.suggestion!, (value) {
    return _then(_self.copyWith(suggestion: value));
  });
}
}

/// @nodoc
mixin _$BurnEstimate {

 String get activity; double get met; int get durationMin; int get kcalBurned;
/// Create a copy of BurnEstimate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BurnEstimateCopyWith<BurnEstimate> get copyWith => _$BurnEstimateCopyWithImpl<BurnEstimate>(this as BurnEstimate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BurnEstimate&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.met, met) || other.met == met)&&(identical(other.durationMin, durationMin) || other.durationMin == durationMin)&&(identical(other.kcalBurned, kcalBurned) || other.kcalBurned == kcalBurned));
}


@override
int get hashCode => Object.hash(runtimeType,activity,met,durationMin,kcalBurned);

@override
String toString() {
  return 'BurnEstimate(activity: $activity, met: $met, durationMin: $durationMin, kcalBurned: $kcalBurned)';
}


}

/// @nodoc
abstract mixin class $BurnEstimateCopyWith<$Res>  {
  factory $BurnEstimateCopyWith(BurnEstimate value, $Res Function(BurnEstimate) _then) = _$BurnEstimateCopyWithImpl;
@useResult
$Res call({
 String activity, double met, int durationMin, int kcalBurned
});




}
/// @nodoc
class _$BurnEstimateCopyWithImpl<$Res>
    implements $BurnEstimateCopyWith<$Res> {
  _$BurnEstimateCopyWithImpl(this._self, this._then);

  final BurnEstimate _self;
  final $Res Function(BurnEstimate) _then;

/// Create a copy of BurnEstimate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activity = null,Object? met = null,Object? durationMin = null,Object? kcalBurned = null,}) {
  return _then(_self.copyWith(
activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String,met: null == met ? _self.met : met // ignore: cast_nullable_to_non_nullable
as double,durationMin: null == durationMin ? _self.durationMin : durationMin // ignore: cast_nullable_to_non_nullable
as int,kcalBurned: null == kcalBurned ? _self.kcalBurned : kcalBurned // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BurnEstimate].
extension BurnEstimatePatterns on BurnEstimate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BurnEstimate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BurnEstimate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BurnEstimate value)  $default,){
final _that = this;
switch (_that) {
case _BurnEstimate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BurnEstimate value)?  $default,){
final _that = this;
switch (_that) {
case _BurnEstimate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String activity,  double met,  int durationMin,  int kcalBurned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BurnEstimate() when $default != null:
return $default(_that.activity,_that.met,_that.durationMin,_that.kcalBurned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String activity,  double met,  int durationMin,  int kcalBurned)  $default,) {final _that = this;
switch (_that) {
case _BurnEstimate():
return $default(_that.activity,_that.met,_that.durationMin,_that.kcalBurned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String activity,  double met,  int durationMin,  int kcalBurned)?  $default,) {final _that = this;
switch (_that) {
case _BurnEstimate() when $default != null:
return $default(_that.activity,_that.met,_that.durationMin,_that.kcalBurned);case _:
  return null;

}
}

}

/// @nodoc


class _BurnEstimate implements BurnEstimate {
  const _BurnEstimate({required this.activity, required this.met, required this.durationMin, required this.kcalBurned});
  

@override final  String activity;
@override final  double met;
@override final  int durationMin;
@override final  int kcalBurned;

/// Create a copy of BurnEstimate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BurnEstimateCopyWith<_BurnEstimate> get copyWith => __$BurnEstimateCopyWithImpl<_BurnEstimate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BurnEstimate&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.met, met) || other.met == met)&&(identical(other.durationMin, durationMin) || other.durationMin == durationMin)&&(identical(other.kcalBurned, kcalBurned) || other.kcalBurned == kcalBurned));
}


@override
int get hashCode => Object.hash(runtimeType,activity,met,durationMin,kcalBurned);

@override
String toString() {
  return 'BurnEstimate(activity: $activity, met: $met, durationMin: $durationMin, kcalBurned: $kcalBurned)';
}


}

/// @nodoc
abstract mixin class _$BurnEstimateCopyWith<$Res> implements $BurnEstimateCopyWith<$Res> {
  factory _$BurnEstimateCopyWith(_BurnEstimate value, $Res Function(_BurnEstimate) _then) = __$BurnEstimateCopyWithImpl;
@override @useResult
$Res call({
 String activity, double met, int durationMin, int kcalBurned
});




}
/// @nodoc
class __$BurnEstimateCopyWithImpl<$Res>
    implements _$BurnEstimateCopyWith<$Res> {
  __$BurnEstimateCopyWithImpl(this._self, this._then);

  final _BurnEstimate _self;
  final $Res Function(_BurnEstimate) _then;

/// Create a copy of BurnEstimate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activity = null,Object? met = null,Object? durationMin = null,Object? kcalBurned = null,}) {
  return _then(_BurnEstimate(
activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String,met: null == met ? _self.met : met // ignore: cast_nullable_to_non_nullable
as double,durationMin: null == durationMin ? _self.durationMin : durationMin // ignore: cast_nullable_to_non_nullable
as int,kcalBurned: null == kcalBurned ? _self.kcalBurned : kcalBurned // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$GeoLocation {

 String get city; String get country; double get lat; double get lon;
/// Create a copy of GeoLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeoLocationCopyWith<GeoLocation> get copyWith => _$GeoLocationCopyWithImpl<GeoLocation>(this as GeoLocation, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeoLocation&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon));
}


@override
int get hashCode => Object.hash(runtimeType,city,country,lat,lon);

@override
String toString() {
  return 'GeoLocation(city: $city, country: $country, lat: $lat, lon: $lon)';
}


}

/// @nodoc
abstract mixin class $GeoLocationCopyWith<$Res>  {
  factory $GeoLocationCopyWith(GeoLocation value, $Res Function(GeoLocation) _then) = _$GeoLocationCopyWithImpl;
@useResult
$Res call({
 String city, String country, double lat, double lon
});




}
/// @nodoc
class _$GeoLocationCopyWithImpl<$Res>
    implements $GeoLocationCopyWith<$Res> {
  _$GeoLocationCopyWithImpl(this._self, this._then);

  final GeoLocation _self;
  final $Res Function(GeoLocation) _then;

/// Create a copy of GeoLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? country = null,Object? lat = null,Object? lon = null,}) {
  return _then(_self.copyWith(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [GeoLocation].
extension GeoLocationPatterns on GeoLocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeoLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeoLocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeoLocation value)  $default,){
final _that = this;
switch (_that) {
case _GeoLocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeoLocation value)?  $default,){
final _that = this;
switch (_that) {
case _GeoLocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String city,  String country,  double lat,  double lon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeoLocation() when $default != null:
return $default(_that.city,_that.country,_that.lat,_that.lon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String city,  String country,  double lat,  double lon)  $default,) {final _that = this;
switch (_that) {
case _GeoLocation():
return $default(_that.city,_that.country,_that.lat,_that.lon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String city,  String country,  double lat,  double lon)?  $default,) {final _that = this;
switch (_that) {
case _GeoLocation() when $default != null:
return $default(_that.city,_that.country,_that.lat,_that.lon);case _:
  return null;

}
}

}

/// @nodoc


class _GeoLocation implements GeoLocation {
  const _GeoLocation({required this.city, this.country = '', required this.lat, required this.lon});
  

@override final  String city;
@override@JsonKey() final  String country;
@override final  double lat;
@override final  double lon;

/// Create a copy of GeoLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeoLocationCopyWith<_GeoLocation> get copyWith => __$GeoLocationCopyWithImpl<_GeoLocation>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeoLocation&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon));
}


@override
int get hashCode => Object.hash(runtimeType,city,country,lat,lon);

@override
String toString() {
  return 'GeoLocation(city: $city, country: $country, lat: $lat, lon: $lon)';
}


}

/// @nodoc
abstract mixin class _$GeoLocationCopyWith<$Res> implements $GeoLocationCopyWith<$Res> {
  factory _$GeoLocationCopyWith(_GeoLocation value, $Res Function(_GeoLocation) _then) = __$GeoLocationCopyWithImpl;
@override @useResult
$Res call({
 String city, String country, double lat, double lon
});




}
/// @nodoc
class __$GeoLocationCopyWithImpl<$Res>
    implements _$GeoLocationCopyWith<$Res> {
  __$GeoLocationCopyWithImpl(this._self, this._then);

  final _GeoLocation _self;
  final $Res Function(_GeoLocation) _then;

/// Create a copy of GeoLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? country = null,Object? lat = null,Object? lon = null,}) {
  return _then(_GeoLocation(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
