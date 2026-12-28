import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:health_fitness_tracker/data/auth/auth_repository.dart';

import '../support/fake_auth_repository.dart';

void main() {
  test('authUidProvider follows the repository stream', () async {
    final repo = FakeAuthRepository(uid: 'abc');
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    // Keep the stream provider alive, then seed the initial value.
    container.listen(authUidProvider, (_, _) {});
    repo.seedOnListen();
    await pumpEventQueue();

    expect(container.read(authUidProvider).value, 'abc');

    await repo.signOut();
    await pumpEventQueue();

    expect(container.read(authUidProvider).value, isNull);

    await repo.dispose();
  });
}
