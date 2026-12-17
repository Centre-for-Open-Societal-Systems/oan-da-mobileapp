import 'dart:convert';

import 'package:flutter/services.dart';

import 'weather_models.dart';

const String citiesAsset = 'assets/data/cities.json';

List<City> decodeCities(String source) {
  final Object? decoded = jsonDecode(source);
  if (decoded is! List) {
    return const <City>[];
  }
  final List<City> cities = <City>[];
  for (final Object? row in decoded) {
    if (row is! Map) {
      continue;
    }
    final City? city = _city(_stringMap(row));
    if (city != null) {
      cities.add(city);
    }
  }
  return cities;
}

Map<String, Object?> _stringMap(Map<dynamic, dynamic> row) {
  return row.map(
    (dynamic key, dynamic value) =>
        MapEntry<String, Object?>(key.toString(), value),
  );
}

City? _city(Map<String, Object?> row) {
  final String? id = row['id'] as String?;
  final String? name = row['name'] as String?;
  final double? lat = _coord(row['lat']);
  final double? lon = _coord(row['lon']);
  if (id == null || name == null || lat == null || lon == null) {
    return null;
  }
  return City(id: id, name: name, lat: lat, lon: lon);
}

double? _coord(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return null;
}

City cityById(List<City> cities, String? id) {
  for (final City city in cities) {
    if (city.id == id) {
      return city;
    }
  }
  for (final City city in cities) {
    if (city.id == City.defaultId) {
      return city;
    }
  }
  if (cities.isEmpty) {
    return const City(
      id: City.defaultId,
      name: 'Addis Ababa',
      lat: 9.02497,
      lon: 38.74689,
    );
  }
  return cities.first;
}

/// Used when the installed build does not yet contain [citiesAsset].
const String bundledCitiesJson = '''
[
  {"id": "addis-ababa", "name": "Addis Ababa", "lat": 9.02497, "lon": 38.74689},
  {"id": "dire-dawa", "name": "Dire Dawa", "lat": 9.59306, "lon": 41.86611},
  {"id": "mekelle", "name": "Mekelle", "lat": 13.49667, "lon": 39.47528},
  {"id": "gondar", "name": "Gondar", "lat": 12.6, "lon": 37.46667},
  {"id": "bahir-dar", "name": "Bahir Dar", "lat": 11.59364, "lon": 37.39077},
  {"id": "hawassa", "name": "Hawassa", "lat": 7.06205, "lon": 38.47635},
  {"id": "adama", "name": "Adama", "lat": 8.55, "lon": 39.26667},
  {"id": "jimma", "name": "Jimma", "lat": 7.67344, "lon": 36.83441},
  {"id": "dessie", "name": "Dessie", "lat": 11.13333, "lon": 39.63333},
  {"id": "jijiga", "name": "Jijiga", "lat": 9.35, "lon": 42.8},
  {"id": "shashemene", "name": "Shashemene", "lat": 7.2, "lon": 38.6},
  {"id": "bishoftu", "name": "Bishoftu", "lat": 8.75225, "lon": 38.97846},
  {"id": "wolaita-sodo", "name": "Wolaita Sodo", "lat": 6.86, "lon": 37.76159},
  {"id": "arba-minch", "name": "Arba Minch", "lat": 6.03333, "lon": 37.55},
  {"id": "hosaena", "name": "Hosaena", "lat": 7.54978, "lon": 37.85374},
  {"id": "harar", "name": "Harar", "lat": 9.31387, "lon": 42.11815},
  {"id": "dilla", "name": "Dilla", "lat": 6.41667, "lon": 38.31667},
  {"id": "nekemte", "name": "Nekemte", "lat": 9.08333, "lon": 36.55},
  {"id": "debre-birhan", "name": "Debre Birhan", "lat": 9.67954, "lon": 39.53262},
  {"id": "asella", "name": "Asella", "lat": 7.95, "lon": 39.13333},
  {"id": "debre-markos", "name": "Debre Markos", "lat": 10.35, "lon": 37.73333},
  {"id": "kombolcha", "name": "Kombolcha", "lat": 11.08155, "lon": 39.74339},
  {"id": "adigrat", "name": "Adigrat", "lat": 14.277, "lon": 39.462},
  {"id": "debre-tabor", "name": "Debre Tabor", "lat": 11.85, "lon": 38.01667},
  {"id": "woldia", "name": "Woldia", "lat": 11.8277, "lon": 39.59164},
  {"id": "gambela", "name": "Gambela", "lat": 8.25, "lon": 34.58333},
  {"id": "semera", "name": "Semera", "lat": 11.79342, "lon": 41.00578},
  {"id": "axum", "name": "Axum", "lat": 14.12109, "lon": 38.72337},
  {"id": "assosa", "name": "Assosa", "lat": 10.06667, "lon": 34.53333},
  {"id": "lalibela", "name": "Lalibela", "lat": 12.03219, "lon": 39.04756}
]
''';

Future<List<City>> loadCities() async {
  try {
    final String raw = await rootBundle.loadString(citiesAsset);
    if (raw.trim().isNotEmpty) {
      return decodeCities(raw);
    }
  } on Object {
    // An install built before this asset was added cannot see the file.
  }
  return decodeCities(bundledCitiesJson);
}
