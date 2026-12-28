import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/features/shared/day_line.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// The date the timeline shows; null means "today".
class SelectedLogDate extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? date) => state = date;
}

final selectedLogDateProvider = NotifierProvider<SelectedLogDate, String?>(
  SelectedLogDate.new,
);

/// Log timeline (PRD-01 §3.9, APP-09): entries by time, tap to edit, swipe to
/// delete with Undo, reaching back 30 days.
class LogScreen extends ConsumerWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayKeyProvider);
    final date = ref.watch(selectedLogDateProvider) ?? today;
    final logsAsync = ref.watch(dayLogsProvider(date));
    final days = DateKeyService.lastDays(today, AppConstants.timelineDays);

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.navLog)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('log-add'),
        onPressed: () => _chooseType(context, date == today ? null : date),
        icon: const Icon(Icons.add),
        label: const Text(Strings.addLog),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 68,
            child: ListView.separated(
              key: const Key('log-date-selector'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = days[i];
                return ChoiceChip(
                  label: Text(Strings.dayChip(d, today)),
                  selected: d == date,
                  onSelected: (_) => ref
                      .read(selectedLogDateProvider.notifier)
                      .select(d == today ? null : d),
                );
              },
            ),
          ),
          Expanded(
            child: logsAsync.when(
              loading: () => const LoadingView(),
              error: (_, _) => ErrorView(
                onRetry: () => ref.invalidate(dayLogsProvider(date)),
              ),
              data: (logs) {
                if (logs.isEmpty) {
                  return const EmptyView(
                    message: Strings.emptyLogDay,
                    icon: Icons.event_note_outlined,
                  );
                }
                final sorted = [...logs]
                  ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: sorted.length,
                  itemBuilder: (_, i) => _LogTile(
                    entry: sorted[i],
                    isLast: i == sorted.length - 1,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static void _chooseType(BuildContext context, String? date) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final type in LogType.values)
              ListTile(
                leading: LogTypeBadge(type: type),
                title: Text(Strings.logType(type.name)),
                onTap: () {
                  Navigator.of(sheet).pop();
                  context.push(Routes.add(type, date: date));
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _LogTile extends ConsumerWidget {
  const _LogTile({required this.entry, required this.isLast});

  final LogEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tz = ref.watch(timezoneProvider);
    final time = DateKeyService.localTimeLabel(entry.loggedAt, tz);
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: Theme.of(context).colorScheme.errorContainer,
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) {
        final actions = ref.read(logActionsProvider);
        actions.delete(entry);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              persist: false,
              content: const Text(Strings.logDeleted),
              action: SnackBarAction(
                label: Strings.undo,
                onPressed: () => actions.restore(entry),
              ),
            ),
          );
      },
      child: InkWell(
        onTap: () => context.push(
          Routes.add(entry.type, date: entry.dateKey),
          extra: entry,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 78,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topLeft,
                  children: [
                    if (!isLast)
                      Positioned(
                        left: 38,
                        top: 48,
                        bottom: -4,
                        child: Container(
                          width: 8,
                          decoration: BoxDecoration(
                            color: logTypeColor(
                              context,
                              entry.type,
                            ).withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8, left: 20),
                      child: LogTypeBadge(type: entry.type),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 4, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Strings.logTitle(entry),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        '${Strings.logType(entry.type.name)} · '
                        '$time'
                        '${entry.pending ? ' · ${Strings.pendingSync}' : ''}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 12, right: 16),
                child: Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
