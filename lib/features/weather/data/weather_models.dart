/// One Ethiopian city. Coordinates are fixed; geocoding is not called at runtime.
class City {
  const City({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
  });

  final String id;
  final String name;
  final double lat;
  final double lon;

  static const String defaultId = 'addis-ababa';
}

class CurrentWeather {
  const CurrentWeather({
    required this.temperatureC,
    required this.humidityPercent,
    required this.rainPercent,
    required this.weatherCode,
  });

  final int? temperatureC;
  final int? humidityPercent;
  final int? rainPercent;
  final int? weatherCode;
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.dayName,
    required this.weatherCode,
    required this.maxC,
    required this.minC,
  });

  final DateTime date;
  final String dayName;
  final int? weatherCode;
  final int? maxC;
  final int? minC;
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
  });

  final DateTime time;
  final int? temperatureC;
  final int? weatherCode;
}

class WeatherReport {
  const WeatherReport({
    required this.cityId,
    required this.cityName,
    required this.current,
    required this.daily,
    required this.updatedAt,
    this.hourly = const <HourlyForecast>[],
    this.fromCache = false,
  });

  final String cityId;
  final String cityName;
  final CurrentWeather current;
  final List<DailyForecast> daily;
  final List<HourlyForecast> hourly;
  final DateTime updatedAt;
  final bool fromCache;

  WeatherReport copyWith({bool? fromCache}) {
    return WeatherReport(
      cityId: cityId,
      cityName: cityName,
      current: current,
      daily: daily,
      hourly: hourly,
      updatedAt: updatedAt,
      fromCache: fromCache ?? this.fromCache,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'cityId': cityId,
      'cityName': cityName,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'current': <String, Object?>{
        'temperatureC': current.temperatureC,
        'humidityPercent': current.humidityPercent,
        'rainPercent': current.rainPercent,
        'weatherCode': current.weatherCode,
      },
      'daily': <Map<String, Object?>>[
        for (final DailyForecast day in daily)
          <String, Object?>{
            'date': _dateKey(day.date),
            'weatherCode': day.weatherCode,
            'maxC': day.maxC,
            'minC': day.minC,
          },
      ],
      'hourly': <Map<String, Object?>>[
        for (final HourlyForecast hour in hourly)
          <String, Object?>{
            'time': hour.time.toIso8601String(),
            'temperatureC': hour.temperatureC,
            'weatherCode': hour.weatherCode,
          },
      ],
    };
  }

  static WeatherReport fromJson(Map<String, Object?> json) {
    final Map<String, Object?> current = _stringMap(json['current']);
    final List<Object?> days = json['daily'] is List
        ? (json['daily']! as List).cast<Object?>()
        : const <Object?>[];
    final List<Object?> hours = json['hourly'] is List
        ? (json['hourly']! as List).cast<Object?>()
        : const <Object?>[];
    return WeatherReport(
      cityId: json['cityId'] as String? ?? '',
      cityName: json['cityName'] as String? ?? '',
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      current: CurrentWeather(
        temperatureC: _asInt(current['temperatureC']),
        humidityPercent: _asInt(current['humidityPercent']),
        rainPercent: _asInt(current['rainPercent']),
        weatherCode: _asInt(current['weatherCode']),
      ),
      daily: <DailyForecast>[
        for (final Object? row in days)
          if (row is Map)
            () {
              final Map<String, Object?> day = _stringMap(row);
              final DateTime date = _parseDate(day['date'] as String? ?? '');
              return DailyForecast(
                date: date,
                dayName: weekdayName(date),
                weatherCode: _asInt(day['weatherCode']),
                maxC: _asInt(day['maxC']),
                minC: _asInt(day['minC']),
              );
            }(),
      ],
      hourly: <HourlyForecast>[
        for (final Object? row in hours)
          if (row is Map)
            () {
              final Map<String, Object?> hour = _stringMap(row);
              return HourlyForecast(
                time:
                    DateTime.tryParse(hour['time'] as String? ?? '') ??
                    DateTime.fromMillisecondsSinceEpoch(0),
                temperatureC: _asInt(hour['temperatureC']),
                weatherCode: _asInt(hour['weatherCode']),
              );
            }(),
      ],
    );
  }
}

Map<String, Object?> _stringMap(Object? value) {
  if (value is Map) {
    return value.map(
      (Object? key, Object? item) =>
          MapEntry<String, Object?>(key.toString(), item),
    );
  }
  return <String, Object?>{};
}

String _dateKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime _parseDate(String value) {
  final List<String> parts = value.split('-');
  if (parts.length != 3) {
    return DateTime(1970);
  }
  return DateTime(
    int.tryParse(parts[0]) ?? 1970,
    int.tryParse(parts[1]) ?? 1,
    int.tryParse(parts[2]) ?? 1,
  );
}

int? _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return null;
}

/// English weekday. Kept next to the model so cached rows rebuild the name.
String weekdayName(DateTime date) {
  const List<String> names = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return names[date.weekday - 1];
}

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
