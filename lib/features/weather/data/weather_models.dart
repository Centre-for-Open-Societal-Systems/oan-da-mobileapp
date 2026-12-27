enum AlertSeverity { high, medium, low }

class WeatherAlert {
  const WeatherAlert({
    required this.id,
    required this.title,
    required this.region,
    required this.timeframe,
    required this.severity,
    required this.icon,
    required this.createdAt,
    required this.expiresAt,
  });

  final String id;
  final String title;
  final String region;
  final String timeframe;
  final AlertSeverity severity;
  final String icon;
  final DateTime createdAt;
  final DateTime expiresAt;

  String get subtitle => '$region · $timeframe';
}
