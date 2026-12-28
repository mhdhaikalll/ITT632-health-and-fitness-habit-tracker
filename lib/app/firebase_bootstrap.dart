import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

/// Firebase initialisation guard.
///
/// The Firebase config files (`google-services.json`, `GoogleService-Info.plist`)
/// are gitignored and supplied by the team (plan decision D8). This keeps
/// `flutter run` working for anyone who has not added them yet: instead of a
/// crash at `Firebase.initializeApp`, the app shows a clear configuration
/// message. No provider call is attempted until [isConfigured] is true.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialised = false;
  static String? _configError;

  static bool get isInitialised => _initialised;

  /// Non-null only when initialisation was attempted and failed for a
  /// configuration reason (as opposed to being skipped).
  static String? get configError => _configError;

  static Future<void> initialise() async {
    if (_initialised) return;
    try {
      await Firebase.initializeApp();
      _initialised = true;
      _configError = null;
    } on FirebaseException catch (error) {
      _fail(error.message);
    } on PlatformException catch (error) {
      // Android reports a missing google-services.json this way.
      _fail(error.message);
    }
  }

  static void _fail(String? message) {
    _configError = message ?? 'Firebase is not configured.';
    debugPrint('Firebase initialisation skipped: $_configError');
  }
}
