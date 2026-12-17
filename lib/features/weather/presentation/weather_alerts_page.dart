import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_item.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/status_screen.dart';
import '../../../core/widgets/section_header.dart';
import '../application/weather_providers.dart';
import '../data/weather_models.dart';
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
      light: true,
      title: l10n.weatherAlerts,
      body: alerts.when(
        loading: () => LoadingSkeleton(label: l10n.loadingEllipsis),
        error: (_, _) => StatusView(
          icon: Icons.info_outline,
          title: l10n.somethingWentWrong,
          message: l10n.tryAgainMoment,
          primaryLabel: l10n.retry,
          onPrimary: () => ref.invalidate(weatherAlertsProvider),
          tone: StatusTone.error,
        ),
        data: (List<WeatherAlert> items) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: <Widget>[
              SectionHeader(title: l10n.activeAdvisories),
              const SizedBox(height: 16),
              for (final WeatherAlert alert in items) ...<Widget>[
                AlertItem(
                  alert: alert,
                  severityLabel: switch (alert.severity) {
                    AlertSeverity.high => l10n.weatherSeverityHigh,
                    AlertSeverity.medium => l10n.severityMedium,
                    AlertSeverity.low => l10n.severityLow,
                  },
                ),
                const SizedBox(height: 18),
              ],
              const SizedBox(height: 6),
              const _SourceNote(),
            ],
          );
        },
      ),
    );
  }
}

class _SourceNote extends StatelessWidget {
  const _SourceNote();

  @override
  Widget build(BuildContext context) {
    final String text = AppLocalizations.of(context).alertsFooter;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.info_outline,
              color: AppColors.toggleOnEnd,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: AppText.listSubtitle.copyWith(
                  color: AppColors.toggleOnEnd,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
