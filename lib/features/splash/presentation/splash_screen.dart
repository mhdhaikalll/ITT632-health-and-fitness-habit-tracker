import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/features/shared/brand.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Semantics(
          label: Strings.loading,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 24),
              const SizedBox(height: 18),
              Text(Strings.appName, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 22),
              const SizedBox(width: 120, child: LinearProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}
