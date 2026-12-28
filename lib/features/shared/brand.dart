import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/strings.dart';

/// Four stations on one line: the app's own mark and the Day Line in small.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    final lines = VitalLines.of(context);
    final colors = [lines.water, lines.food, lines.move, lines.rest];
    final stroke = size * 0.34;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < colors.length; i++) ...[
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors[i], width: size * 0.26),
                color: i == 0 ? colors[i] : null,
              ),
            ),
            if (i < colors.length - 1)
              Container(
                width: size * 1.2,
                height: stroke,
                decoration: BoxDecoration(
                  color: colors[i].withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(stroke / 2),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Top of the signed-out screens: mark and name, then the screen's headline.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandMark(size: 26),
        const SizedBox(height: 14),
        Text(Strings.appName, style: theme.textTheme.titleMedium),
        const SizedBox(height: 28),
        Text(title, style: theme.textTheme.headlineLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Onboarding progress as three stops on a line; the current one is ringed.
class StepRoute extends StatelessWidget {
  const StepRoute({super.key, required this.step, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final lines = VitalLines.of(context);
    final palette = [lines.water, lines.food, lines.move];
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: Strings.onboardingProgress(step),
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < step ? palette[i % 3] : scheme.surface,
                  border: Border.all(
                    color: palette[i % 3],
                    width: i == step ? 7 : 5,
                  ),
                ),
              ),
              if (i < total - 1)
                Expanded(
                  child: Container(
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i < step
                          ? palette[i % 3]
                          : palette[i % 3].withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
