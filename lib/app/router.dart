import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/features/about/presentation/about_screen.dart';
import 'package:health_fitness_tracker/features/auth/presentation/login_screen.dart';
import 'package:health_fitness_tracker/features/auth/presentation/sign_up_screen.dart';
import 'package:health_fitness_tracker/features/config/presentation/config_error_screen.dart';
import 'package:health_fitness_tracker/features/dashboard/presentation/dashboard_screen.dart';
import 'package:health_fitness_tracker/features/log/presentation/add_log_screen.dart';
import 'package:health_fitness_tracker/features/log/presentation/log_screen.dart';
import 'package:health_fitness_tracker/features/onboarding/presentation/onboarding_screen.dart';
import 'package:health_fitness_tracker/features/onboarding/presentation/targets_summary_screen.dart';
import 'package:health_fitness_tracker/features/profile/presentation/edit_profile_screen.dart';
import 'package:health_fitness_tracker/features/profile/presentation/profile_screen.dart';
import 'package:health_fitness_tracker/features/shell/presentation/app_shell.dart';
import 'package:health_fitness_tracker/features/splash/presentation/splash_screen.dart';
import 'package:health_fitness_tracker/features/weekly/presentation/weekly_screen.dart';

/// Route paths as constants so redirects and notification payloads agree.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const signUp = '/signup';
  static const onboarding = '/onboarding';
  static const targetsSummary = '/targets-summary';
  static const dashboard = '/dashboard';
  static const log = '/log';
  static const weekly = '/weekly';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const about = '/about';
  static const configError = '/config-error';

  /// `/add/water`, `/add/meal`, … with optional `?date=YYYY-MM-DD`.
  static String add(LogType type, {String? date}) =>
      '/add/${type.name}${date == null ? '' : '?date=$date'}';
}

/// Re-runs the redirect when sign-in or onboarding state changes. Without
/// this go_router only evaluates `redirect` on navigation.
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Ref ref) {
    ref.listen(authUidProvider, (_, _) => _check(ref), fireImmediately: true);
    ref.listen(profileProvider, (_, _) => _check(ref));
    ref.listen(firebaseConfigErrorProvider, (_, _) => notifyListeners());
  }

  Object? _last;

  void _check(Ref ref) {
    final profile = ref.read(profileProvider);
    final key = (
      ref.read(authUidProvider).hasValue,
      ref.read(authUidProvider).value,
      profile.hasValue,
      profile.value?.isOnboarded,
    );
    if (key != _last) {
      _last = key;
      notifyListeners();
    }
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.configError,
        builder: (_, _) =>
            ConfigErrorScreen(message: ref.read(firebaseConfigErrorProvider)),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.signUp, builder: (_, _) => const SignUpScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.targetsSummary,
        builder: (_, state) =>
            TargetsSummaryScreen(targets: state.extra as Targets?),
      ),
      GoRoute(path: Routes.about, builder: (_, _) => const AboutScreen()),
      GoRoute(
        path: Routes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/add/:type',
        builder: (_, state) => AddLogScreen(
          type: LogType.tryParse(state.pathParameters['type']) ?? LogType.water,
          dateKey: state.uri.queryParameters['date'],
          editing: state.extra as LogEntry?,
        ),
      ),
      // Authenticated shell with bottom navigation (PRD-01 §2).
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.dashboard,
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(path: Routes.log, builder: (_, _) => const LogScreen()),
          GoRoute(path: Routes.weekly, builder: (_, _) => const WeeklyScreen()),
          GoRoute(
            path: Routes.profile,
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    redirect: (context, state) => redirectFor(
      location: state.matchedLocation,
      configError: ref.read(firebaseConfigErrorProvider),
      authLoaded: ref.read(authUidProvider).hasValue,
      uid: ref.read(authUidProvider).value,
      profileLoaded: ref.read(profileProvider).hasValue,
      onboarded: ref.read(profileProvider).value?.isOnboarded ?? false,
    ),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Pure redirect rules (PRD-01 §2), unit-tested without a widget tree.
String? redirectFor({
  required String location,
  required String? configError,
  required bool authLoaded,
  required String? uid,
  required bool profileLoaded,
  required bool onboarded,
}) {
  // Boot failure: the app cannot reach Firebase at all.
  if (configError != null) {
    return location == Routes.configError ? null : Routes.configError;
  }

  // Auth state not known yet (first frame): no flash of the login screen.
  if (!authLoaded) return location == Routes.splash ? null : Routes.splash;

  const authScreens = {Routes.login, Routes.signUp};
  if (uid == null) {
    return authScreens.contains(location) ? null : Routes.login;
  }

  // Signed in but the profile has not loaded yet — wait on splash.
  if (!profileLoaded) {
    return location == Routes.splash ? null : Routes.splash;
  }

  // The summary is shown right after targets are computed, possibly before
  // the profile snapshot carrying them arrives.
  if (location == Routes.targetsSummary) return null;

  if (!onboarded) {
    return location == Routes.onboarding ? null : Routes.onboarding;
  }

  const notForOnboarded = {
    Routes.splash,
    Routes.login,
    Routes.signUp,
    Routes.onboarding,
    Routes.configError,
  };
  return notForOnboarded.contains(location) ? Routes.dashboard : null;
}

/// Set from `main.dart` after attempting Firebase init, before [routerProvider]
/// is first read. `null` when Firebase is ready.
class FirebaseConfigError extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? message) => state = message;
}

final firebaseConfigErrorProvider =
    NotifierProvider<FirebaseConfigError, String?>(FirebaseConfigError.new);

extension GoRouterRef on BuildContext {
  /// Whether the API base URL was supplied at build time.
  bool get hasApiBaseUrl => AppConstants.apiBaseUrl.isNotEmpty;
}
