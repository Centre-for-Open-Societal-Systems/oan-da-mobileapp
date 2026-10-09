import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_text.dart';
import '../widgets/alert_item.dart';
import 'weather_models.dart';
import 'weather_providers.dart';
import 'weather_scaffold.dart';

class WeatherAlertsPage extends ConsumerWidget {
  const WeatherAlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<WeatherAlert>> alerts = ref.watch(
      weatherAlertsProvider,
    );
    return WeatherScaffold(
      title: l10n.weatherAlerts,
      body: alerts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.weatherLoadError, style: AppText.listTitle),
        ),
        data: (List<WeatherAlert> items) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              Text(l10n.activeAdvisories, style: AppText.section),
              const SizedBox(height: 12),
              for (final WeatherAlert alert in items) ...<Widget>[
                AlertItem(
                  alert: alert,
                  severityLabel: switch (alert.severity) {
                    AlertSeverity.high => l10n.severityHigh,
                    AlertSeverity.medium => l10n.severityMedium,
                    AlertSeverity.low => l10n.severityLow,
                  },
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              Text(l10n.alertsFooter, style: AppText.listSubtitle),
            ],
          );
        },
      ),
    );
  }
}
