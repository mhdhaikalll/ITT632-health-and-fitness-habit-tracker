import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/app.dart';
import 'package:health_fitness_tracker/app/firebase_bootstrap.dart';
import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/notifications/notification_service.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DateKeyService.ensureInitialized();

  await FirebaseBootstrap.initialise();

  final container = FirebaseBootstrap.isInitialised
      ? _firebaseContainer()
      : ProviderContainer();

  if (FirebaseBootstrap.isInitialised) {
    final uid = container.read(authRepositoryProvider).currentUid;
    if (uid != null) {
      // Profile creation must exist before the router evaluates onboarding.
      // Never let a Firestore error stop the app from starting.
      try {
        await container
            .read(profileRepositoryProvider)
            .ensureProfile(uid)
            .timeout(AppConstants.profileWriteTimeout);
      } on Exception {
        // profileProvider retries once Firestore is reachable.
      }
    }
  } else {
    container
        .read(firebaseConfigErrorProvider.notifier)
        .set(FirebaseBootstrap.configError ?? 'Firebase is not configured.');
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const VitalHabitApp(),
    ),
  );
}

ProviderContainer _firebaseContainer() {
  final firestore = FirebaseFirestore.instance;
  // Offline persistence: logs may be added without network (FB-04/NFR-04).
  firestore.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  return ProviderContainer(
    overrides: [
      firestoreProvider.overrideWithValue(firestore),
      authRepositoryProvider.overrideWithValue(
        FirebaseAuthRepository(FirebaseAuth.instance),
      ),
      notificationServiceProvider.overrideWithValue(
        FcmNotificationService(FirestoreProfileRepository(firestore)),
      ),
    ],
  );
}
