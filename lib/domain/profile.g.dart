// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  uid: json['uid'] as String,
  displayName: json['displayName'] as String? ?? '',
  sex: json['sex'] as String?,
  age: (json['age'] as num?)?.toInt(),
  heightCm: (json['heightCm'] as num?)?.toDouble(),
  weightKg: (json['weightKg'] as num?)?.toDouble(),
  activityLevel: json['activityLevel'] as String?,
  goal: json['goal'] as String?,
  weeklyRateKg: (json['weeklyRateKg'] as num?)?.toDouble(),
  timezone: json['timezone'] as String? ?? 'Asia/Kuala_Lumpur',
  cityInput: json['cityInput'] as String? ?? 'Kuala Lumpur',
  reminderEnabled: json['reminderEnabled'] as bool? ?? true,
  reminderTime: json['reminderTime'] as String? ?? '21:00',
  fcmTokens:
      (json['fcmTokens'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  location: json['location'] as Map<String, dynamic>?,
  targets: json['targets'] as Map<String, dynamic>?,
  streak: json['streak'] as Map<String, dynamic>?,
  lastReminderDate: json['lastReminderDate'] as String?,
  targetsBaselineWeightKg: (json['targetsBaselineWeightKg'] as num?)
      ?.toDouble(),
  suggestionDecisionWeek: json['suggestionDecisionWeek'] as String?,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'uid': instance.uid,
  'displayName': instance.displayName,
  'sex': instance.sex,
  'age': instance.age,
  'heightCm': instance.heightCm,
  'weightKg': instance.weightKg,
  'activityLevel': instance.activityLevel,
  'goal': instance.goal,
  'weeklyRateKg': instance.weeklyRateKg,
  'timezone': instance.timezone,
  'cityInput': instance.cityInput,
  'reminderEnabled': instance.reminderEnabled,
  'reminderTime': instance.reminderTime,
  'fcmTokens': instance.fcmTokens,
  'location': instance.location,
  'targets': instance.targets,
  'streak': instance.streak,
  'lastReminderDate': instance.lastReminderDate,
  'targetsBaselineWeightKg': instance.targetsBaselineWeightKg,
  'suggestionDecisionWeek': instance.suggestionDecisionWeek,
};
