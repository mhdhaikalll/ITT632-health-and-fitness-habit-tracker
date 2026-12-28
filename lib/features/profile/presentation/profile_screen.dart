import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/app/theme.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/data/profile/profile_repository.dart';
import 'package:health_fitness_tracker/domain/profile.dart';
import 'package:health_fitness_tracker/features/profile/application/settings_controller.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// Profile and settings (PRD-01 §3.11, APP-12).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.navProfile)),
      body: profileAsync.when(
        loading: () => const LoadingView(),
        error: (_, _) =>
            ErrorView(onRetry: () => ref.invalidate(profileProvider)),
        data: (p) => p == null ? const LoadingView() : _Settings(profile: p),
      ),
    );
  }
}

class _Settings extends ConsumerWidget {
  const _Settings({required this.profile});

  final Profile profile;

  Future<void> _report(BuildContext context, Future<String?> action) async {
    final message = await action;
    if (message != null && context.mounted) showMessage(context, message);
  }

  Future<void> _editCity(BuildContext context, WidgetRef ref) async {
    final city = await showDialog<String>(
      context: context,
      builder: (_) => _CityDialog(initial: profile.cityInput),
    );
    if (city == null || !context.mounted) return;
    final error = await ref.read(settingsActionsProvider).setCity(city);
    if (context.mounted) showMessage(context, error ?? Strings.cityUpdated);
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: parseReminder(profile.reminderTime),
      helpText: Strings.reminderWindowNote,
    );
    if (picked == null || !context.mounted) return;
    final clamped = clampReminder(picked);
    await _report(
      context,
      ref.read(settingsActionsProvider).setReminder(time: clamped),
    );
    if (context.mounted && clamped != picked) {
      showMessage(context, Strings.reminderClamped(formatReminder(clamped)));
    }
  }

  Future<void> _pickTimezone(BuildContext context, WidgetRef ref) async {
    final options = {...AppConstants.timezones, profile.timezone}.toList();
    final tz = await showDialog<String>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: const Text(Strings.timezoneLabel),
        children: [
          for (final z in options)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, z),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(z),
              ),
            ),
        ],
      ),
    );
    if (tz != null && context.mounted) {
      await _report(context, ref.read(settingsActionsProvider).setTimezone(tz));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final targets = profile.targetsView;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = VitalLines.of(context);
    final name = profile.displayName.isEmpty
        ? Strings.yourProfile
        : profile.displayName;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primaryContainer,
                border: Border.all(color: scheme.primary, width: 3),
              ),
              child: Text(
                name.characters.first.toUpperCase(),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (profile.displayName.isNotEmpty)
                    Text(name, style: theme.textTheme.titleLarge),
                  Text(
                    Strings.profileSummary(profile),
                    style: profile.displayName.isEmpty
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _Fact(
                  icon: Icons.local_fire_department_outlined,
                  color: lines.move,
                  label: Strings.streakLabel,
                  value: Strings.streakSummary(
                    profile.streakDays,
                    profile.longestStreak,
                  ),
                ),
                if (targets != null) ...[
                  const SizedBox(height: 12),
                  _Fact(
                    icon: Icons.flag_outlined,
                    color: lines.food,
                    label: Strings.targetsTitle,
                    value: Strings.targetsLine(
                      targets.calorieTarget,
                      targets.waterTargetMl,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const SizedBox(height: 4),
              ListTile(
                key: const Key('profile-edit'),
                leading: const Icon(Icons.edit_outlined),
                title: const Text(Strings.editProfile),
                subtitle: const Text(Strings.editProfileHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.editProfile),
              ),
              ListTile(
                key: const Key('profile-city'),
                leading: const Icon(Icons.location_city_outlined),
                title: const Text(Strings.cityLabel),
                subtitle: Text(
                  profile.hasLocation ? profile.cityInput : Strings.cityNotSet,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _editCity(context, ref),
              ),
              SwitchListTile(
                key: const Key('profile-reminder'),
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text(Strings.reminderLabel),
                value: profile.reminderEnabled,
                onChanged: (v) => _report(
                  context,
                  ref.read(settingsActionsProvider).setReminder(enabled: v),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.schedule),
                enabled: profile.reminderEnabled,
                title: const Text(Strings.reminderTimeLabel),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.reminderTime,
                      style: theme.textTheme.titleSmall,
                    ),
                    const Text(Strings.reminderWindowNote),
                  ],
                ),
                onTap: () => _pickTime(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.public),
                title: const Text(Strings.timezoneLabel),
                subtitle: Text(profile.timezone),
                onTap: () => _pickTimezone(context, ref),
              ),
              ListTile(
                key: const Key('profile-about'),
                leading: const Icon(Icons.info_outline),
                title: const Text(Strings.aboutTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.about),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          key: const Key('profile-sign-out'),
          onPressed: () =>
              _report(context, ref.read(settingsActionsProvider).signOut()),
          icon: const Icon(Icons.logout),
          label: const Text(Strings.signOutAction),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.16),
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              Text(value, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _CityDialog extends StatefulWidget {
  const _CityDialog({required this.initial});

  final String initial;

  @override
  State<_CityDialog> createState() => _CityDialogState();
}

class _CityDialogState extends State<_CityDialog> {
  late final _city = TextEditingController(text: widget.initial);
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(Strings.cityLabel),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _city,
          autofocus: true,
          decoration: const InputDecoration(helperText: Strings.cityHelper),
          validator: Validators.city,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(Strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState?.validate() ?? false) {
              Navigator.pop(context, _city.text.trim());
            }
          },
          child: const Text(Strings.save),
        ),
      ],
    );
  }
}
