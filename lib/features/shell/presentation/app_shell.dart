import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:health_fitness_tracker/app/router.dart';
import 'package:health_fitness_tracker/core/strings.dart';

/// Bottom navigation for the authenticated area (PRD-01 §2).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _tabs =
      <({String path, String label, IconData icon, IconData selected})>[
        (
          path: Routes.dashboard,
          label: Strings.navDashboard,
          icon: Icons.route_outlined,
          selected: Icons.route,
        ),
        (
          path: Routes.log,
          label: Strings.navLog,
          icon: Icons.format_list_bulleted,
          selected: Icons.format_list_bulleted,
        ),
        (
          path: Routes.weekly,
          label: Strings.navWeekly,
          icon: Icons.insights_outlined,
          selected: Icons.insights,
        ),
        (
          path: Routes.profile,
          label: Strings.navProfile,
          icon: Icons.person_outline,
          selected: Icons.person,
        ),
      ];

  int get _index {
    final found = _tabs.indexWhere((t) => location.startsWith(t.path));
    return found < 0 ? 0 : found;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 1.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => context.go(_tabs[i].path),
          destinations: [
            for (final tab in _tabs)
              NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selected),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
