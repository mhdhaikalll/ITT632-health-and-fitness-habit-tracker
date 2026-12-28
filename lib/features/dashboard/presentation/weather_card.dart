import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';

/// Weather card (WX-02/06, APP-10). Hides itself quietly when weather is
/// unavailable; the rest of the dashboard is unaffected (PRD-01 §3.4).
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider).value;
    return WeatherCardView(weather: weather);
  }
}

class WeatherCardView extends StatelessWidget {
  const WeatherCardView({super.key, required this.weather});

  final WeatherInfo? weather;

  static IconData _icon(String? condition) => switch (condition) {
    'Clear' => Icons.wb_sunny_outlined,
    'Clouds' => Icons.cloud_outlined,
    'Rain' || 'Drizzle' => Icons.umbrella_outlined,
    'Thunderstorm' => Icons.thunderstorm_outlined,
    _ => Icons.thermostat_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final w = weather;
    if (w == null || !w.available || w.tempC == null) {
      return const SizedBox.shrink(key: Key('weather-hidden'));
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        key: const Key('weather-card'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon(w.condition), size: 30, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Strings.weatherHeadline(w.tempC!, w.condition ?? ''),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        w.city,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (w.hydrationBonusMl > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: VitalLines.of(context).water,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.water_drop,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          Strings.bonusMl(w.hydrationBonusMl),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (w.tip != null) ...[
              const SizedBox(height: 10),
              Text(w.tip!, style: theme.textTheme.bodyMedium),
            ],
            if (w.stale)
              Text(Strings.weatherStale, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            // Attribution is required by OpenWeather (WX-06, NFR-08).
            Text(
              Strings.openWeatherAttribution,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
