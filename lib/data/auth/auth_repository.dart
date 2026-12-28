import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';

/// Auth operations the UI can perform. Implemented by [FirebaseAuthRepository]
/// and faked in tests/widgets that do not touch Firebase (AGENT.md §6: provider
/// calls are mocked).
abstract interface class AuthRepository {
  /// Emits the signed-in user's uid, or `null` when signed out.
  Stream<String?> get uidChanges;

  String? get currentUid;

  Future<void> signInWithEmail(String email, String password);

  Future<void> signUpWithEmail(String email, String password);

  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  Future<String?> freshIdToken({bool forceRefresh = false});
}

/// Firebase-backed [AuthRepository] (P1, FB-01).
///
/// Every SDK exception is mapped to a typed [AuthFailure] carrying plain copy
/// from [Strings] — the UI never sees raw exception text (PRD-01 §3.1).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, {GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  @override
  Stream<String?> get uidChanges => _auth.authStateChanges().map((u) => u?.uid);

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<void> signInWithEmail(String email, String password) {
    return _guard(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  @override
  Future<void> signUpWithEmail(String email, String password) {
    return _guard(
      () => _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      // google_sign_in v7: singleton + initialize() then authenticate()
      // (v6's signIn() that returned an authentication object is gone).
      await _googleSignIn.initialize();
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure(Strings.errUnknown);
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(Strings.errGoogleCancelled);
      }
      throw const AuthFailure(Strings.errUnknown);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(authErrorCodeToMessage(error.code));
    } on AppFailure {
      rethrow;
    } on Exception {
      throw const AuthFailure(Strings.errUnknown);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _guard(() => _auth.sendPasswordResetEmail(email: email));
  }

  @override
  Future<void> signOut() async {
    await _guard(_auth.signOut);
    try {
      await _googleSignIn.signOut();
    } on Exception {
      // Google sign-out only clears a cached session; never block on it.
    }
  }

  @override
  Future<String?> freshIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(authErrorCodeToMessage(error.code));
    }
  }

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(authErrorCodeToMessage(error.code));
    } on Exception {
      throw const UnknownFailure();
    }
  }
}

/// Overridden in `main.dart` once Firebase is initialised.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('authRepositoryProvider not overridden'),
);

/// The signed-in uid, or `null`. This is the router's source of truth.
final authUidProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).uidChanges;
});
