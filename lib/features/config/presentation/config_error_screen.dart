import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/core/strings.dart';

/// Shown when Firebase config files are missing. Never a crash, and no provider
/// call is attempted in this state.
class ConfigErrorScreen extends StatelessWidget {
  const ConfigErrorScreen({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.appName)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.settings_suggest_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                Strings.configErrorTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(Strings.configErrorBody, style: theme.textTheme.bodyMedium),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(message!, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
