import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/api/api_client.dart';
import 'package:health_fitness_tracker/data/api/recompute_scheduler.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/notifications/notification_service.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';

/// Settings actions (APP-12). Each returns a user message, or null on success.
class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  String? get _uid => _ref.read(authUidProvider).value;

  /// Re-geocodes the city through the API (P3) and stores what was typed.
  Future<String?> setCity(String city) async {
    final uid = _uid;
    if (uid == null) return Strings.errUnknown;
    try {
      await _ref.read(vitalApiProvider).setLocation(city);
      await _ref.read(profileRepositoryProvider).updateInputs(uid, {
        'cityInput': city,
      });
      _ref.invalidate(weatherProvider);
      // The water goal may change with the new city's weather.
      _ref
          .read(recomputeSchedulerProvider)
          .schedule(_ref.read(todayKeyProvider));
      return null;
    } on AppFailure catch (f) {
      return f.message;
    }
  }

  Future<String?> setReminder({bool? enabled, TimeOfDay? time}) async {
    final uid = _uid;
    if (uid == null) return Strings.errUnknown;
    final update = <String, Object?>{
      'reminderEnabled': ?enabled,
      if (time != null) 'reminderTime': formatReminder(clampReminder(time)),
    };
    try {
      await _ref.read(profileRepositoryProvider).updateInputs(uid, update);
      if (enabled == true) {
        await _ref.read(notificationServiceProvider).register(uid);
      }
      return null;
    } on Exception {
      return Strings.errUnknown;
    }
  }

  Future<String?> setTimezone(String tz) async {
    final uid = _uid;
    if (uid == null) return Strings.errUnknown;
    try {
      await _ref.read(profileRepositoryProvider).updateInputs(uid, {
        'timezone': tz,
      });
      return null;
    } on Exception {
      return Strings.errUnknown;
    }
  }

  /// Removes this device's FCM token first (rules need auth), then signs out.
  Future<String?> signOut() async {
    final uid = _uid;
    if (uid != null) {
      await _ref.read(notificationServiceProvider).unregister(uid);
    }
    try {
      await _ref.read(authRepositoryProvider).signOut();
      return null;
    } on AppFailure catch (f) {
      return f.message;
    }
  }
}

/// Reminders are never between 22:30 and 07:00 (PRD-02 §1.5).
TimeOfDay clampReminder(TimeOfDay t) {
  int m(TimeOfDay x) => x.hour * 60 + x.minute;
  const lo = AppConstants.reminderEarliest;
  const hi = AppConstants.reminderLatest;
  final min = lo.hour * 60 + lo.minute;
  final max = hi.hour * 60 + hi.minute;
  final v = m(t).clamp(min, max);
  return TimeOfDay(hour: v ~/ 60, minute: v % 60);
}

String formatReminder(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseReminder(String hhmm) {
  final parts = hhmm.split(':');
  return TimeOfDay(
    hour: int.tryParse(parts.first) ?? 21,
    minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
  );
}

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);
