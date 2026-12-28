import 'dart:async';

import 'package:health_fitness_tracker/data/auth/auth_repository.dart';

/// In-memory [AuthRepository] so routing and widget tests never touch Firebase.
class FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<String?>.broadcast();
  String? _uid;

  FakeAuthRepository({String? uid}) : _uid = uid;

  @override
  Stream<String?> get uidChanges => _controller.stream;

  @override
  String? get currentUid => _uid;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    _setUid('test-uid');
  }

  @override
  Future<void> signInWithGoogle() async => _setUid('google-uid');

  @override
  Future<void> signOut() async => _setUid(null);

  @override
  Future<void> signUpWithEmail(String email, String password) async {
    _setUid('new-uid');
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<String?> freshIdToken({bool forceRefresh = false}) async =>
      'fake-token';

  /// Schedules the current value for any listener that attaches next.
  void seedOnListen() {
    scheduleMicrotask(() => _controller.add(_uid));
  }

  void _setUid(String? uid) {
    _uid = uid;
    _controller.add(uid);
  }

  Future<void> dispose() => _controller.close();
}
