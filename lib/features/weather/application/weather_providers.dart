import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/alerts_source.dart';
import '../data/weather_models.dart';

final Provider<AlertsSource> alertsSourceProvider = Provider<AlertsSource>((
  Ref ref,
) {
  return const AssetAlertsSource();
});

final FutureProvider<List<WeatherAlert>> weatherAlertsProvider =
    FutureProvider<List<WeatherAlert>>((Ref ref) {
      return ref.watch(alertsSourceProvider).getAlerts();
    });
