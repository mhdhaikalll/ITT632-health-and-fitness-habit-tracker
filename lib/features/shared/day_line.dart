import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';

/// Line colour for a log type: water, food, movement and rest keep the same
/// colour everywhere (dashboard stop, timeline dot, add sheet), weight is
/// neutral.
Color logTypeColor(BuildContext context, LogType type) {
  final lines = VitalLines.of(context);
  return switch (type) {
    LogType.water => lines.water,
    LogType.meal => lines.food,
    LogType.workout => lines.move,
    LogType.sleep => lines.rest,
    LogType.weight => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

IconData logIcon(LogType type) => switch (type) {
  LogType.water => Icons.water_drop_outlined,
  LogType.meal => Icons.restaurant_outlined,
  LogType.workout => Icons.directions_run,
  LogType.sleep => Icons.bedtime_outlined,
  LogType.weight => Icons.monitor_weight_outlined,
};

/// Round badge in the log type's line colour, shared by the add sheet and
/// the timeline.
class LogTypeBadge extends StatelessWidget {
  const LogTypeBadge({super.key, required this.type, this.size = 44});

  final LogType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = logTypeColor(context, type);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color, width: 2),
      ),
      child: Icon(logIcon(type), color: color, size: size * 0.5),
    );
  }
}

/// One stop on the Day Line.
class RouteStop {
  const RouteStop({
    required this.name,
    required this.color,
    required this.value,
    required this.progress,
    required this.reached,
    this.valueKey,
    this.note,
    this.extra,
    this.actions = const [],
    this.stopKey,
  });

  final String name;
  final Color color;

  /// The honest value line, for example "1,250 / 2,300 ml".
  final Widget value;
  final Key? valueKey;
  final Key? stopKey;

  /// 0..1 fill of the route segment that leaves this stop.
  final double progress;

  /// Solid marker once the stop is reached (hollow until then).
  final bool reached;

  /// One gentle plain line under the value.
  final String? note;
  final Widget? extra;
  final List<Widget> actions;
}

/// Today as one journey: stops hold fixed positions, only their fill moves.
/// Logging ripples down the line stop by stop; motion collapses to an instant
/// change under the system "remove animations" setting.
class DayLine extends StatelessWidget {
  const DayLine({super.key, required this.stops});

  final List<RouteStop> stops;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: Strings.dayLineSemantics,
      child: Column(
        children: [
          for (var i = 0; i < stops.length; i++)
            _StopRow(
              key: stops[i].stopKey,
              stop: stops[i],
              index: i,
              isLast: i == stops.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    super.key,
    required this.stop,
    required this.index,
    required this.isLast,
  });

  final RouteStop stop;
  final int index;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Rail(stop: stop, index: index, isLast: isLast),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                stop.name,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            DefaultTextStyle.merge(
                              style: theme.textTheme.headlineSmall!,
                              child: stop.value,
                            ),
                            if (stop.note != null)
                              Text(
                                stop.note!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (stop.actions.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: stop.actions,
                        ),
                      ],
                    ],
                  ),
                  if (stop.extra != null) ...[
                    const SizedBox(height: 10),
                    stop.extra!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.stop, required this.index, required this.isLast});

  final RouteStop stop;
  final int index;
  final bool isLast;

  static const _marker = 30.0;
  static const _stroke = 10.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduce = MediaQuery.of(context).disableAnimations;
    // Stagger: each stop's fill starts a beat after the one above it.
    const base = 420;
    final delay = reduce ? 0 : index * 130;
    final total = Duration(milliseconds: reduce ? 0 : base + delay);
    final curve = reduce
        ? Curves.linear
        : Interval(delay / (base + delay), 1, curve: Curves.easeOutExpo);

    return SizedBox(
      width: 44,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (!isLast)
            Positioned(
              top: _marker - 2,
              bottom: -2,
              child: SizedBox(
                width: _stroke,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: stop.color.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(_stroke / 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_stroke / 2),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: stop.progress.clamp(0, 1).toDouble()),
                      duration: total,
                      curve: curve,
                      builder: (_, v, _) => Align(
                        alignment: Alignment.topCenter,
                        heightFactor: 1,
                        child: FractionallySizedBox(
                          heightFactor: v,
                          alignment: Alignment.topCenter,
                          widthFactor: 1,
                          child: ColoredBox(color: stop.color),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Semantics(
            label: stop.reached ? Strings.stopReached : Strings.stopNotYet,
            child: AnimatedContainer(
              duration: reduce
                  ? Duration.zero
                  : const Duration(milliseconds: 360),
              curve: Curves.easeOutExpo,
              width: _marker,
              height: _marker,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: stop.reached ? stop.color : scheme.surface,
                border: Border.all(color: stop.color, width: 6),
              ),
              child: stop.reached
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
