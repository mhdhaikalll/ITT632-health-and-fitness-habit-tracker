import 'package:flutter_test/flutter_test.dart';

import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';

void main() {
  group('authErrorCodeToMessage', () {
    test('maps known Firebase auth codes to plain copy', () {
      expect(
        authErrorCodeToMessage('wrong-password'),
        Strings.errWrongPassword,
      );
      expect(
        authErrorCodeToMessage('invalid-credential'),
        Strings.errWrongPassword,
      );
      expect(authErrorCodeToMessage('user-not-found'), Strings.errUserNotFound);
      expect(
        authErrorCodeToMessage('email-already-in-use'),
        Strings.errEmailInUse,
      );
      expect(
        authErrorCodeToMessage('network-request-failed'),
        Strings.errNoNetwork,
      );
    });

    test('never leaks the raw code for unknown or null codes', () {
      expect(authErrorCodeToMessage('some-new-code'), Strings.errUnknown);
      expect(authErrorCodeToMessage(null), Strings.errUnknown);
      expect(authErrorCodeToMessage('some-new-code'), isNot(contains('some')));
    });
  });

  test('AppFailure renders only the mapped message', () {
    const failure = AuthFailure(Strings.errWrongPassword);
    expect(failure.message, Strings.errWrongPassword);
    expect('$failure', isNot(contains('FirebaseAuthException')));
  });
}
