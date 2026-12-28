import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/data/profile/profile_repository.dart';

/// Push reminders (FB-06, APP-13, PRD-02 §1.5).
///
/// - permission is asked after onboarding (Android 13+ POST_NOTIFICATIONS)
/// - the token is saved with `arrayUnion` and removed on sign-out
/// - a tap opens `/log`; a foreground message shows a snackbar
abstract interface class NotificationService {
  /// Asks permission and registers the token for [uid]. Never throws.
  Future<void> register(String uid);

  /// Removes this device's token from [uid] (call before signing out).
  Future<void> unregister(String uid);

  /// Wires tap and foreground handlers. Call once after the router exists.
  Future<void> listen({
    required void Function(String route) onOpenRoute,
    required void Function(String title) onForeground,
  });
}

class FcmNotificationService implements NotificationService {
  FcmNotificationService(this._profiles, {FirebaseMessaging? messaging})
    : _messagingOverride = messaging;

  final ProfileRepository _profiles;
  final FirebaseMessaging? _messagingOverride;
  StreamSubscription<String>? _refreshSub;
  bool _listening = false;

  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;

  @override
  Future<void> register(String uid) async {
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      // Registration tokens are what the Admin SDK multicast sends to (D20).
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _profiles.addFcmToken(uid, token);
      await _refreshSub?.cancel();
      // ignore: deprecated_member_use
      _refreshSub = _messaging.onTokenRefresh.listen(
        (t) => unawaited(_profiles.addFcmToken(uid, t).catchError((_) {})),
      );
    } on Exception {
      // Reminders are P1 and optional for the user: never block the app.
    }
  }

  @override
  Future<void> unregister(String uid) async {
    try {
      await _refreshSub?.cancel();
      _refreshSub = null;
      // Registration tokens are what the Admin SDK multicast sends to (D20).
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _profiles.removeFcmToken(uid, token);
    } on Exception {
      // Sign-out must still proceed.
    }
  }

  @override
  Future<void> listen({
    required void Function(String route) onOpenRoute,
    required void Function(String title) onForeground,
  }) async {
    if (_listening) return;
    _listening = true;
    String routeOf(RemoteMessage m) => (m.data['route'] as String?) ?? '/log';
    try {
      final initial = await _messaging.getInitialMessage();
      if (initial != null) onOpenRoute(routeOf(initial));
      FirebaseMessaging.onMessageOpenedApp.listen(
        (m) => onOpenRoute(routeOf(m)),
      );
      FirebaseMessaging.onMessage.listen((m) {
        final title = m.notification?.title;
        if (title != null) onForeground(title);
      });
    } on Exception {
      // Messaging unavailable (e.g. emulator without Play services).
    }
  }
}

/// No-op used when Firebase is not configured and in tests.
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> register(String uid) async {}

  @override
  Future<void> unregister(String uid) async {}

  @override
  Future<void> listen({
    required void Function(String route) onOpenRoute,
    required void Function(String title) onForeground,
  }) async {}
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => const NoopNotificationService(),
);
