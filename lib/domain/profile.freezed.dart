// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Profile {

 String get uid; String get displayName; String? get sex; int? get age; double? get heightCm; double? get weightKg; String? get activityLevel; String? get goal; double? get weeklyRateKg; String get timezone; String get cityInput; bool get reminderEnabled; String get reminderTime; List<String> get fcmTokens; Map<String, dynamic>? get location; Map<String, dynamic>? get targets; Map<String, dynamic>? get streak; String? get lastReminderDate;/// Client-written: the weight the current targets were computed from
/// (PRD-01 §3.8 "differs from the targets' baseline by more than 5%").
 double? get targetsBaselineWeightKg;/// Client-written: the week whose goal suggestion was accepted or kept.
 String? get suggestionDecisionWeek;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.age, age) || other.age == age)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.activityLevel, activityLevel) || other.activityLevel == activityLevel)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.weeklyRateKg, weeklyRateKg) || other.weeklyRateKg == weeklyRateKg)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.cityInput, cityInput) || other.cityInput == cityInput)&&(identical(other.reminderEnabled, reminderEnabled) || other.reminderEnabled == reminderEnabled)&&(identical(other.reminderTime, reminderTime) || other.reminderTime == reminderTime)&&const DeepCollectionEquality().equals(other.fcmTokens, fcmTokens)&&const DeepCollectionEquality().equals(other.location, location)&&const DeepCollectionEquality().equals(other.targets, targets)&&const DeepCollectionEquality().equals(other.streak, streak)&&(identical(other.lastReminderDate, lastReminderDate) || other.lastReminderDate == lastReminderDate)&&(identical(other.targetsBaselineWeightKg, targetsBaselineWeightKg) || other.targetsBaselineWeightKg == targetsBaselineWeightKg)&&(identical(other.suggestionDecisionWeek, suggestionDecisionWeek) || other.suggestionDecisionWeek == suggestionDecisionWeek));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,uid,displayName,sex,age,heightCm,weightKg,activityLevel,goal,weeklyRateKg,timezone,cityInput,reminderEnabled,reminderTime,const DeepCollectionEquality().hash(fcmTokens),const DeepCollectionEquality().hash(location),const DeepCollectionEquality().hash(targets),const DeepCollectionEquality().hash(streak),lastReminderDate,targetsBaselineWeightKg,suggestionDecisionWeek]);

@override
String toString() {
  return 'Profile(uid: $uid, displayName: $displayName, sex: $sex, age: $age, heightCm: $heightCm, weightKg: $weightKg, activityLevel: $activityLevel, goal: $goal, weeklyRateKg: $weeklyRateKg, timezone: $timezone, cityInput: $cityInput, reminderEnabled: $reminderEnabled, reminderTime: $reminderTime, fcmTokens: $fcmTokens, location: $location, targets: $targets, streak: $streak, lastReminderDate: $lastReminderDate, targetsBaselineWeightKg: $targetsBaselineWeightKg, suggestionDecisionWeek: $suggestionDecisionWeek)';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String displayName, String? sex, int? age, double? heightCm, double? weightKg, String? activityLevel, String? goal, double? weeklyRateKg, String timezone, String cityInput, bool reminderEnabled, String reminderTime, List<String> fcmTokens, Map<String, dynamic>? location, Map<String, dynamic>? targets, Map<String, dynamic>? streak, String? lastReminderDate, double? targetsBaselineWeightKg, String? suggestionDecisionWeek
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? displayName = null,Object? sex = freezed,Object? age = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? activityLevel = freezed,Object? goal = freezed,Object? weeklyRateKg = freezed,Object? timezone = null,Object? cityInput = null,Object? reminderEnabled = null,Object? reminderTime = null,Object? fcmTokens = null,Object? location = freezed,Object? targets = freezed,Object? streak = freezed,Object? lastReminderDate = freezed,Object? targetsBaselineWeightKg = freezed,Object? suggestionDecisionWeek = freezed,}) {
  return _then(_self.copyWith(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,activityLevel: freezed == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as String?,goal: freezed == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String?,weeklyRateKg: freezed == weeklyRateKg ? _self.weeklyRateKg : weeklyRateKg // ignore: cast_nullable_to_non_nullable
as double?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,cityInput: null == cityInput ? _self.cityInput : cityInput // ignore: cast_nullable_to_non_nullable
as String,reminderEnabled: null == reminderEnabled ? _self.reminderEnabled : reminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as String,fcmTokens: null == fcmTokens ? _self.fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,targets: freezed == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,streak: freezed == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,lastReminderDate: freezed == lastReminderDate ? _self.lastReminderDate : lastReminderDate // ignore: cast_nullable_to_non_nullable
as String?,targetsBaselineWeightKg: freezed == targetsBaselineWeightKg ? _self.targetsBaselineWeightKg : targetsBaselineWeightKg // ignore: cast_nullable_to_non_nullable
as double?,suggestionDecisionWeek: freezed == suggestionDecisionWeek ? _self.suggestionDecisionWeek : suggestionDecisionWeek // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String displayName,  String? sex,  int? age,  double? heightCm,  double? weightKg,  String? activityLevel,  String? goal,  double? weeklyRateKg,  String timezone,  String cityInput,  bool reminderEnabled,  String reminderTime,  List<String> fcmTokens,  Map<String, dynamic>? location,  Map<String, dynamic>? targets,  Map<String, dynamic>? streak,  String? lastReminderDate,  double? targetsBaselineWeightKg,  String? suggestionDecisionWeek)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.uid,_that.displayName,_that.sex,_that.age,_that.heightCm,_that.weightKg,_that.activityLevel,_that.goal,_that.weeklyRateKg,_that.timezone,_that.cityInput,_that.reminderEnabled,_that.reminderTime,_that.fcmTokens,_that.location,_that.targets,_that.streak,_that.lastReminderDate,_that.targetsBaselineWeightKg,_that.suggestionDecisionWeek);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String displayName,  String? sex,  int? age,  double? heightCm,  double? weightKg,  String? activityLevel,  String? goal,  double? weeklyRateKg,  String timezone,  String cityInput,  bool reminderEnabled,  String reminderTime,  List<String> fcmTokens,  Map<String, dynamic>? location,  Map<String, dynamic>? targets,  Map<String, dynamic>? streak,  String? lastReminderDate,  double? targetsBaselineWeightKg,  String? suggestionDecisionWeek)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.uid,_that.displayName,_that.sex,_that.age,_that.heightCm,_that.weightKg,_that.activityLevel,_that.goal,_that.weeklyRateKg,_that.timezone,_that.cityInput,_that.reminderEnabled,_that.reminderTime,_that.fcmTokens,_that.location,_that.targets,_that.streak,_that.lastReminderDate,_that.targetsBaselineWeightKg,_that.suggestionDecisionWeek);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String displayName,  String? sex,  int? age,  double? heightCm,  double? weightKg,  String? activityLevel,  String? goal,  double? weeklyRateKg,  String timezone,  String cityInput,  bool reminderEnabled,  String reminderTime,  List<String> fcmTokens,  Map<String, dynamic>? location,  Map<String, dynamic>? targets,  Map<String, dynamic>? streak,  String? lastReminderDate,  double? targetsBaselineWeightKg,  String? suggestionDecisionWeek)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.uid,_that.displayName,_that.sex,_that.age,_that.heightCm,_that.weightKg,_that.activityLevel,_that.goal,_that.weeklyRateKg,_that.timezone,_that.cityInput,_that.reminderEnabled,_that.reminderTime,_that.fcmTokens,_that.location,_that.targets,_that.streak,_that.lastReminderDate,_that.targetsBaselineWeightKg,_that.suggestionDecisionWeek);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Profile extends Profile {
  const _Profile({required this.uid, this.displayName = '', this.sex, this.age, this.heightCm, this.weightKg, this.activityLevel, this.goal, this.weeklyRateKg, this.timezone = 'Asia/Kuala_Lumpur', this.cityInput = 'Kuala Lumpur', this.reminderEnabled = true, this.reminderTime = '21:00', final  List<String> fcmTokens = const <String>[], final  Map<String, dynamic>? location, final  Map<String, dynamic>? targets, final  Map<String, dynamic>? streak, this.lastReminderDate, this.targetsBaselineWeightKg, this.suggestionDecisionWeek}): _fcmTokens = fcmTokens,_location = location,_targets = targets,_streak = streak,super._();
  factory _Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

@override final  String uid;
@override@JsonKey() final  String displayName;
@override final  String? sex;
@override final  int? age;
@override final  double? heightCm;
@override final  double? weightKg;
@override final  String? activityLevel;
@override final  String? goal;
@override final  double? weeklyRateKg;
@override@JsonKey() final  String timezone;
@override@JsonKey() final  String cityInput;
@override@JsonKey() final  bool reminderEnabled;
@override@JsonKey() final  String reminderTime;
 final  List<String> _fcmTokens;
@override@JsonKey() List<String> get fcmTokens {
  if (_fcmTokens is EqualUnmodifiableListView) return _fcmTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fcmTokens);
}

 final  Map<String, dynamic>? _location;
@override Map<String, dynamic>? get location {
  final value = _location;
  if (value == null) return null;
  if (_location is EqualUnmodifiableMapView) return _location;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _targets;
@override Map<String, dynamic>? get targets {
  final value = _targets;
  if (value == null) return null;
  if (_targets is EqualUnmodifiableMapView) return _targets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _streak;
@override Map<String, dynamic>? get streak {
  final value = _streak;
  if (value == null) return null;
  if (_streak is EqualUnmodifiableMapView) return _streak;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? lastReminderDate;
/// Client-written: the weight the current targets were computed from
/// (PRD-01 §3.8 "differs from the targets' baseline by more than 5%").
@override final  double? targetsBaselineWeightKg;
/// Client-written: the week whose goal suggestion was accepted or kept.
@override final  String? suggestionDecisionWeek;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.age, age) || other.age == age)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.activityLevel, activityLevel) || other.activityLevel == activityLevel)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.weeklyRateKg, weeklyRateKg) || other.weeklyRateKg == weeklyRateKg)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.cityInput, cityInput) || other.cityInput == cityInput)&&(identical(other.reminderEnabled, reminderEnabled) || other.reminderEnabled == reminderEnabled)&&(identical(other.reminderTime, reminderTime) || other.reminderTime == reminderTime)&&const DeepCollectionEquality().equals(other._fcmTokens, _fcmTokens)&&const DeepCollectionEquality().equals(other._location, _location)&&const DeepCollectionEquality().equals(other._targets, _targets)&&const DeepCollectionEquality().equals(other._streak, _streak)&&(identical(other.lastReminderDate, lastReminderDate) || other.lastReminderDate == lastReminderDate)&&(identical(other.targetsBaselineWeightKg, targetsBaselineWeightKg) || other.targetsBaselineWeightKg == targetsBaselineWeightKg)&&(identical(other.suggestionDecisionWeek, suggestionDecisionWeek) || other.suggestionDecisionWeek == suggestionDecisionWeek));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,uid,displayName,sex,age,heightCm,weightKg,activityLevel,goal,weeklyRateKg,timezone,cityInput,reminderEnabled,reminderTime,const DeepCollectionEquality().hash(_fcmTokens),const DeepCollectionEquality().hash(_location),const DeepCollectionEquality().hash(_targets),const DeepCollectionEquality().hash(_streak),lastReminderDate,targetsBaselineWeightKg,suggestionDecisionWeek]);

@override
String toString() {
  return 'Profile(uid: $uid, displayName: $displayName, sex: $sex, age: $age, heightCm: $heightCm, weightKg: $weightKg, activityLevel: $activityLevel, goal: $goal, weeklyRateKg: $weeklyRateKg, timezone: $timezone, cityInput: $cityInput, reminderEnabled: $reminderEnabled, reminderTime: $reminderTime, fcmTokens: $fcmTokens, location: $location, targets: $targets, streak: $streak, lastReminderDate: $lastReminderDate, targetsBaselineWeightKg: $targetsBaselineWeightKg, suggestionDecisionWeek: $suggestionDecisionWeek)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String displayName, String? sex, int? age, double? heightCm, double? weightKg, String? activityLevel, String? goal, double? weeklyRateKg, String timezone, String cityInput, bool reminderEnabled, String reminderTime, List<String> fcmTokens, Map<String, dynamic>? location, Map<String, dynamic>? targets, Map<String, dynamic>? streak, String? lastReminderDate, double? targetsBaselineWeightKg, String? suggestionDecisionWeek
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? displayName = null,Object? sex = freezed,Object? age = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? activityLevel = freezed,Object? goal = freezed,Object? weeklyRateKg = freezed,Object? timezone = null,Object? cityInput = null,Object? reminderEnabled = null,Object? reminderTime = null,Object? fcmTokens = null,Object? location = freezed,Object? targets = freezed,Object? streak = freezed,Object? lastReminderDate = freezed,Object? targetsBaselineWeightKg = freezed,Object? suggestionDecisionWeek = freezed,}) {
  return _then(_Profile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,activityLevel: freezed == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as String?,goal: freezed == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String?,weeklyRateKg: freezed == weeklyRateKg ? _self.weeklyRateKg : weeklyRateKg // ignore: cast_nullable_to_non_nullable
as double?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,cityInput: null == cityInput ? _self.cityInput : cityInput // ignore: cast_nullable_to_non_nullable
as String,reminderEnabled: null == reminderEnabled ? _self.reminderEnabled : reminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as String,fcmTokens: null == fcmTokens ? _self._fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,location: freezed == location ? _self._location : location // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,targets: freezed == targets ? _self._targets : targets // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,streak: freezed == streak ? _self._streak : streak // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,lastReminderDate: freezed == lastReminderDate ? _self.lastReminderDate : lastReminderDate // ignore: cast_nullable_to_non_nullable
as String?,targetsBaselineWeightKg: freezed == targetsBaselineWeightKg ? _self.targetsBaselineWeightKg : targetsBaselineWeightKg // ignore: cast_nullable_to_non_nullable
as double?,suggestionDecisionWeek: freezed == suggestionDecisionWeek ? _self.suggestionDecisionWeek : suggestionDecisionWeek // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
