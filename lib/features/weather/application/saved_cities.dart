import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/weather_cities.dart';
import '../data/weather_models.dart';
import 'weather_providers.dart';

/// Cities pinned under Other cities. Home stays Addis Ababa.
///
/// An empty saved list is stored as `[]` so removing every city does not
/// bring the defaults back.
final savedCitiesProvider =
    AsyncNotifierProvider<SavedCitiesNotifier, List<City>>(
      SavedCitiesNotifier.new,
    );

class SavedCitiesNotifier extends AsyncNotifier<List<City>> {
  static const String storageKey = 'weather_saved_city_ids';
  static const List<String> defaultIds = <String>['debre-markos', 'arba-minch'];

  @override
  Future<List<City>> build() async {
    final List<City> cities = await ref.watch(cityCatalogProvider.future);
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(storageKey);
    final List<String> ids = raw == null ? defaultIds : _decode(raw);
    return _resolve(cities, ids);
  }

  Future<void> add(City city) async {
    if (city.id == City.defaultId) {
      return;
    }
    final List<City> current = state.value ?? await future;
    if (current.any((City item) => item.id == city.id)) {
      return;
    }
    await _write(<City>[...current, city]);
  }

  Future<void> remove(City city) async {
    final List<City> current = state.value ?? await future;
    await _write(<City>[
      for (final City item in current)
        if (item.id != city.id) item,
    ]);
  }

  Future<void> _write(List<City> next) async {
    state = AsyncData<List<City>>(next);
    await ref
        .read(appDatabaseProvider)
        .writeSetting(
          storageKey,
          jsonEncode(<String>[for (final City city in next) city.id]),
        );
  }

  List<String> _decode(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <String>[];
      }
      return <String>[
        for (final Object? item in decoded)
          if (item is String && item != City.defaultId) item,
      ];
    } on Object {
      return const <String>[];
    }
  }

  List<City> _resolve(List<City> cities, List<String> ids) {
    final List<City> saved = <City>[];
    for (final String id in ids) {
      for (final City city in cities) {
        if (city.id == id) {
          saved.add(city);
          break;
        }
      }
    }
    return saved;
  }
}

/// Forecast for one city. The list and the detail page share this cache.
final cityReportProvider = FutureProvider.family<WeatherReport, String>((
  Ref ref,
  String cityId,
) async {
  final List<City> cities = await ref.watch(cityCatalogProvider.future);
  final City city = cityById(cities, cityId);
  return ref.watch(weatherServiceProvider).forecast(city);
});
