import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/domain/profile.dart';

/// Reads and writes `users/{uid}` (PRD-02 §1.2).
///
/// Only client-writable fields are ever written here; `targets`, `streak`,
/// `location` and `lastReminderDate` are server-owned (AGENT.md §6.2) and are
/// set by the API, never by this repository.
abstract interface class ProfileRepository {
  Stream<Profile> watch(String uid);

  /// Creates `users/{uid}` on first sign-in if it does not exist (FB-04/§1.4).
  Future<void> ensureProfile(String uid, {String? displayName});

  /// Updates profile inputs. Callers pass only client-writable keys.
  Future<void> updateInputs(String uid, Map<String, Object?> inputs);

  /// Adds an FCM token with `arrayUnion` (PRD-02 §1.5).
  Future<void> addFcmToken(String uid, String token);

  /// Removes an FCM token with `arrayRemove` on sign-out.
  Future<void> removeFcmToken(String uid, String token);
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<Profile> watch(String uid) {
    return _doc(uid).snapshots().map((snap) {
      final data = snap.data() ?? <String, dynamic>{};
      return Profile.fromJson({...data, 'uid': uid});
    });
  }

  @override
  Future<void> ensureProfile(String uid, {String? displayName}) async {
    final doc = _doc(uid);
    final snap = await doc.get();
    if (snap.exists) return;
    await doc.set({
      'displayName': displayName ?? '',
      'timezone': AppConstants.defaultTimezone,
      'cityInput': AppConstants.defaultCity,
      'reminderEnabled': true,
      'reminderTime': AppConstants.defaultReminderTime,
      'fcmTokens': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateInputs(String uid, Map<String, Object?> inputs) {
    // Merge so a profile missing for any reason is created, not an error.
    // Firestore completes `set` only on server acknowledgement. The write is
    // already queued in the offline cache, so stop waiting after a while and
    // let it sync later instead of spinning forever.
    return _doc(uid)
        .set(inputs, SetOptions(merge: true))
        .timeout(AppConstants.profileWriteTimeout, onTimeout: () {});
  }

  @override
  Future<void> addFcmToken(String uid, String token) {
    return _doc(uid).update({
      'fcmTokens': FieldValue.arrayUnion([token]),
    });
  }

  @override
  Future<void> removeFcmToken(String uid, String token) {
    return _doc(uid).update({
      'fcmTokens': FieldValue.arrayRemove([token]),
    });
  }
}

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => throw UnimplementedError('firestoreProvider not overridden'),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileRepository(ref.watch(firestoreProvider)),
);

/// Live profile for the signed-in user. Emits `null` when signed out so the
/// router can settle on Login. Creates `users/{uid}` on first sign-in by any
/// method (email, Google, a new device) before listening (PRD-02 §1.4).
final profileProvider = StreamProvider<Profile?>((ref) async* {
  final uid = ref.watch(authUidProvider).value;
  if (uid == null) {
    yield null;
    return;
  }
  final repo = ref.watch(profileRepositoryProvider);
  try {
    await repo.ensureProfile(uid);
  } on Exception {
    // Offline on first launch: the listener still serves cached data.
  }
  yield* repo.watch(uid);
});
