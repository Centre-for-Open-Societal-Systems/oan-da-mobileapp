import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/database/app_database.dart';
import 'weather_models.dart';
import 'weather_normalizer.dart';

class WeatherLoadException implements Exception {
  const WeatherLoadException();
}

/// Open-Meteo client with a 60-minute cache.
///
/// A backend can replace this class later. Callers only depend on [forecast].
class WeatherService {
  WeatherService({
    required this.client,
    required this.database,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const Duration cacheFor = Duration(minutes: 60);
  static const String citySettingKey = 'weather_city_id';

  final http.Client client;
  final AppDatabase database;
  final DateTime Function() _clock;
  final Map<String, WeatherReport> _memory = <String, WeatherReport>{};

  Future<WeatherReport> forecast(City city, {bool force = false}) async {
    final DateTime clock = _clock();
    if (!force) {
      final WeatherReport? fresh = await _fresh(city.id, clock);
      if (fresh != null) {
        return fresh;
      }
    }
    try {
      final WeatherReport report = await _fetch(city, clock);
      _memory[city.id] = report;
      await database.writeSetting(
        _cacheKey(city.id),
        jsonEncode(report.toJson()),
      );
      return report;
    } on Object {
      final WeatherReport? saved = await _stored(city.id);
      if (saved != null) {
        return saved.copyWith(fromCache: true);
      }
      throw const WeatherLoadException();
    }
  }

  Future<WeatherReport?> _fresh(String cityId, DateTime clock) async {
    final WeatherReport? saved = await _stored(cityId);
    if (saved == null) {
      return null;
    }
    if (clock.difference(saved.updatedAt) >= cacheFor) {
      return null;
    }
    return saved.copyWith(fromCache: false);
  }

  Future<WeatherReport?> _stored(String cityId) async {
    final WeatherReport? memory = _memory[cityId];
    if (memory != null) {
      return memory;
    }
    final String? raw = await database.readSetting(_cacheKey(cityId));
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final WeatherReport report = WeatherReport.fromJson(
        decoded.map(
          (Object? key, Object? value) =>
              MapEntry<String, Object?>(key.toString(), value),
        ),
      );
      _memory[cityId] = report;
      return report;
    } on Object {
      return null;
    }
  }

  Future<WeatherReport> _fetch(City city, DateTime updatedAt) async {
    final Uri uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      <String, String>{
        'latitude': city.lat.toString(),
        'longitude': city.lon.toString(),
        'current': 'temperature_2m,relative_humidity_2m,weather_code',
        'hourly': 'temperature_2m,weather_code',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'Africa/Addis_Ababa',
        'forecast_days': '7',
      },
    );
    final http.Response response = await client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const WeatherLoadException();
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const WeatherLoadException();
    }
    return normalizeForecast(
      cityId: city.id,
      cityName: city.name,
      json: decoded.map(
        (Object? key, Object? value) =>
            MapEntry<String, Object?>(key.toString(), value),
      ),
      updatedAt: updatedAt,
    );
  }

  static String _cacheKey(String cityId) => 'weather_cache_v2_$cityId';
}
