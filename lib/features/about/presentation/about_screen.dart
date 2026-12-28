import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/features/shared/state_views.dart';

/// About (APP-14, NFR-08): version, disclaimer and provider attribution.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(Strings.appName, style: theme.textTheme.headlineSmall),
          Text('${Strings.appVersionLabel} ${AppConstants.appVersion}'),
          const SizedBox(height: 16),
          const DisclaimerText(),
          const Divider(height: 32),
          Text(Strings.dataSources, style: theme.textTheme.titleMedium),
          const ListTile(
            key: Key('about-off'),
            leading: Icon(Icons.restaurant_outlined),
            title: Text(Strings.offAttribution),
            subtitle: Text(Strings.offAttributionDetail),
          ),
          const ListTile(
            key: Key('about-openweather'),
            leading: Icon(Icons.cloud_outlined),
            title: Text(Strings.openWeatherAttribution),
            subtitle: Text(Strings.openWeatherDetail),
          ),
          const ListTile(
            leading: Icon(Icons.local_fire_department_outlined),
            title: Text(Strings.firebaseAttribution),
            subtitle: Text(Strings.firebaseDetail),
          ),
          const ListTile(
            leading: Icon(Icons.rice_bowl_outlined),
            title: Text(Strings.localFoodsAttribution),
            subtitle: Text(Strings.localFoodsDetail),
          ),
        ],
      ),
    );
  }
}
