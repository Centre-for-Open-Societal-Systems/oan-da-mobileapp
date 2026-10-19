import 'dart:convert';

import 'package:flutter/services.dart';

import 'weather_models.dart';

const String alertsAsset = 'assets/data/weather_alerts.json';

/// Advisory list. Swap this for an admin feed or NMA bulletins later.
///
/// TODO: Replace the bundled JSON with advisories from an admin panel or
/// National Meteorology Agency bulletins. Do not mark weather-code guesses
/// as NMA-sourced.
abstract class AlertsSource {
  Future<List<WeatherAlert>> getAlerts({DateTime? now});
}

class AssetAlertsSource implements AlertsSource {
  const AssetAlertsSource();

  @override
  Future<List<WeatherAlert>> getAlerts({DateTime? now}) async {
    return activeAlerts(decodeAlerts(await _loadRaw()), now ?? DateTime.now());
  }

  Future<String> _loadRaw() async {
    try {
      final String raw = await rootBundle.loadString(alertsAsset);
      if (raw.trim().isNotEmpty) {
        return raw;
      }
    } on Object {
      // An install built before this asset was added cannot see the file.
    }
    return bundledAlertsJson;
  }
}

const String bundledAlertsJson = '''
[
  {
    "id": "heavy-rain",
    "title": "Heavy Rain Warning",
    "region": "Addis Ababa",
    "timeframe": "Next 24h",
    "severity": "high",
    "icon": "bell",
    "createdAt": "2026-10-01T06:00:00Z",
    "expiresAt": "2027-10-01T06:00:00Z"
  },
  {
    "id": "frost",
    "title": "Frost Advisory",
    "region": "Bale highlands",
    "timeframe": "Tonight",
    "severity": "medium",
    "icon": "frost",
    "createdAt": "2026-10-01T06:00:00Z",
    "expiresAt": "2027-10-01T06:00:00Z"
  },
  {
    "id": "heat",
    "title": "Heat Alert",
    "region": "Afar lowlands",
    "timeframe": "3 days",
    "severity": "low",
    "icon": "heat",
    "createdAt": "2026-10-01T06:00:00Z",
    "expiresAt": "2027-10-01T06:00:00Z"
  }
]
''';

List<WeatherAlert> decodeAlerts(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! List) {
    return const <WeatherAlert>[];
  }
  final List<WeatherAlert> alerts = <WeatherAlert>[];
  for (final Object? row in decoded) {
    if (row is! Map) {
      continue;
    }
    final WeatherAlert? alert = _alert(
      row.map(
        (Object? key, Object? value) =>
            MapEntry<String, Object?>(key.toString(), value),
      ),
    );
    if (alert != null) {
      alerts.add(alert);
    }
  }
  return alerts;
}

WeatherAlert? _alert(Map<String, Object?> row) {
  final String? id = row['id'] as String?;
  final String? title = row['title'] as String?;
  if (id == null || title == null) {
    return null;
  }
  return WeatherAlert(
    id: id,
    title: title,
    region: row['region'] as String? ?? '',
    timeframe: row['timeframe'] as String? ?? '',
    severity: _severity(row['severity'] as String?),
    icon: row['icon'] as String? ?? 'cloud',
    createdAt:
        DateTime.tryParse(row['createdAt'] as String? ?? '') ??
        DateTime.utc(1970),
    expiresAt:
        DateTime.tryParse(row['expiresAt'] as String? ?? '') ??
        DateTime.utc(1970),
  );
}

AlertSeverity _severity(String? value) {
  switch (value) {
    case 'high':
      return AlertSeverity.high;
    case 'medium':
      return AlertSeverity.medium;
    default:
      return AlertSeverity.low;
  }
}

/// Drops advisories whose [WeatherAlert.expiresAt] is not still in the future.
List<WeatherAlert> activeAlerts(List<WeatherAlert> alerts, DateTime now) {
  return <WeatherAlert>[
    for (final WeatherAlert alert in alerts)
      if (alert.expiresAt.isAfter(now)) alert,
  ];
}
