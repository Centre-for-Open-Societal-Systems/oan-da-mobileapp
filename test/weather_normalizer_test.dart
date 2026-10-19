import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/weather/data/alerts_source.dart';
import 'package:open_agri_net/features/weather/data/weather_cities.dart';
import 'package:open_agri_net/features/weather/data/weather_models.dart';
import 'package:open_agri_net/features/weather/data/weather_normalizer.dart';

void main() {
  test('normalizeForecast rounds values and names the Addis Ababa date', () {
    final WeatherReport report = normalizeForecast(
      cityId: 'addis-ababa',
      cityName: 'Addis Ababa',
      updatedAt: DateTime.utc(2026, 10, 8, 9),
      json: <String, Object?>{
        'current': <String, Object?>{
          'time': '2026-10-08T12:00',
          'temperature_2m': 18.4,
          'relative_humidity_2m': 40.6,
          'weather_code': 2,
        },
        'daily': <String, Object?>{
          'time': <String>['2026-10-08', '2026-10-09'],
          'weather_code': <int>[2, 61],
          'temperature_2m_max': <double>[24.2, 22.5],
          'temperature_2m_min': <double>[12.1, 11.4],
          'precipitation_probability_max': <int>[10, 40],
        },
      },
    );

    expect(report.current.temperatureC, 18);
    expect(report.current.humidityPercent, 41);
    expect(report.current.rainPercent, 10);
    expect(report.current.weatherCode, 2);
    expect(report.daily, hasLength(2));
    expect(report.daily.first.dayName, 'Thursday');
    expect(report.daily.first.maxC, 24);
    expect(report.daily.first.minC, 12);
    expect(report.daily[1].dayName, 'Friday');
    expect(report.daily[1].weatherCode, 61);
    expect(report.hourly, isEmpty);
  });

  test('normalizeForecast keeps upcoming hours and round-trips them', () {
    final WeatherReport report = normalizeForecast(
      cityId: 'addis-ababa',
      cityName: 'Addis Ababa',
      updatedAt: DateTime(2026, 10, 8, 9, 30),
      json: <String, Object?>{
        'current': <String, Object?>{'temperature_2m': 18},
        'daily': <String, Object?>{'time': <String>[]},
        'hourly': <String, Object?>{
          'time': <String>[
            '2026-10-08T08:00',
            '2026-10-08T09:00',
            '2026-10-08T10:00',
          ],
          'temperature_2m': <double>[17.2, 18.4, 19.6],
          'weather_code': <int>[0, 1, 2],
        },
      },
    );

    expect(report.hourly, hasLength(2));
    expect(report.hourly.first.temperatureC, 18);
    expect(report.hourly.first.weatherCode, 1);
    expect(report.hourly.first.time.hour, 9);

    final WeatherReport restored = WeatherReport.fromJson(report.toJson());
    expect(restored.hourly, hasLength(2));
    expect(restored.hourly[1].temperatureC, 20);
    expect(restored.hourly[1].weatherCode, 2);
  });

  test('normalizeForecast keeps missing values null', () {
    final WeatherReport report = normalizeForecast(
      cityId: 'adama',
      cityName: 'Adama',
      updatedAt: DateTime.utc(2026, 10, 8),
      json: <String, Object?>{
        'current': <String, Object?>{'temperature_2m': null},
        'daily': <String, Object?>{
          'time': <String>['2026-10-08'],
          'weather_code': <Object?>[null],
          'temperature_2m_max': <Object?>[],
          'temperature_2m_min': <Object?>[null],
        },
      },
    );

    expect(report.current.temperatureC, isNull);
    expect(report.current.humidityPercent, isNull);
    expect(report.current.rainPercent, isNull);
    expect(report.daily.single.maxC, isNull);
    expect(report.daily.single.minC, isNull);
  });

  test('cities.json has 30 cities and defaults to Addis Ababa', () {
    final List<City> cities = decodeCities(
      File('assets/data/cities.json').readAsStringSync(),
    );
    expect(cities, hasLength(30));
    expect(decodeCities(bundledCitiesJson), hasLength(30));
    expect(cityById(cities, null).id, City.defaultId);
    expect(cityById(cities, 'missing').name, 'Addis Ababa');
  });

  test('expired alerts are removed', () {
    final List<WeatherAlert> alerts = decodeAlerts(
      File('assets/data/weather_alerts.json').readAsStringSync(),
    );
    expect(alerts, hasLength(3));
    final List<WeatherAlert> active = activeAlerts(
      alerts,
      DateTime.utc(2026, 10, 8),
    );
    expect(active.map((WeatherAlert alert) => alert.title), <String>[
      'Heavy Rain Warning',
      'Frost Advisory',
      'Heat Alert',
    ]);
    expect(activeAlerts(alerts, DateTime.utc(2028)), isEmpty);
  });
}
