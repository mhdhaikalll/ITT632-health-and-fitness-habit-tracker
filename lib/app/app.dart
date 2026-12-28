import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/data/api/recompute_scheduler.dart';
import 'package:health_fitness_tracker/data/notifications/notification_service.dart';

/// Root messenger so snackbars survive page pops (Undo after saving a log)
/// and foreground pushes can be shown from anywhere (PRD-02 §1.5.6).
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

class VitalHabitApp extends ConsumerStatefulWidget {
  const VitalHabitApp({super.key});

  @override
  ConsumerState<VitalHabitApp> createState() => _VitalHabitAppState();
}

class _VitalHabitAppState extends ConsumerState<VitalHabitApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final router = ref.read(routerProvider);
    // Tap → /log; foreground → snackbar (APP-13).
    ref
        .read(notificationServiceProvider)
        .listen(
          onOpenRoute: router.go,
          onForeground: (title) => rootMessengerKey.currentState?.showSnackBar(
            SnackBar(content: Text(title)),
          ),
        );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back in the app: likely back online too, so retry pending recomputes.
    if (state != AppLifecycleState.resumed) return;
    if (ref.read(firebaseConfigErrorProvider) != null) return;
    ref.read(recomputeSchedulerProvider).retryNow();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: AppTheme.title,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootMessengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
