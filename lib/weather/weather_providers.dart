import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/local/app_database.dart';
import '../providers/app_providers.dart';
import 'alerts_source.dart';
import 'weather_cities.dart';
import 'weather_models.dart';
import 'weather_service.dart';

part 'weather_providers.g.dart';

@Riverpod(keepAlive: true)
WeatherService weatherService(Ref ref) {
  final http.Client client = http.Client();
  ref.onDispose(client.close);
  return WeatherService(
    client: client,
    database: ref.watch(appDatabaseProvider),
  );
}

@Riverpod(keepAlive: true)
AlertsSource alertsSource(Ref ref) {
  return const AssetAlertsSource();
}

@Riverpod(keepAlive: true)
Future<List<City>> cityCatalog(Ref ref) {
  return loadCities();
}

@Riverpod(keepAlive: true)
class SelectedCity extends _$SelectedCity {
  @override
  Future<City> build() async {
    final List<City> cities = await ref.watch(cityCatalogProvider.future);
    final AppDatabase database = ref.watch(appDatabaseProvider);
    final String? saved = await database.readSetting(
      WeatherService.citySettingKey,
    );
    return cityById(cities, saved);
  }

  Future<void> select(City city) async {
    await ref
        .read(appDatabaseProvider)
        .writeSetting(WeatherService.citySettingKey, city.id);
    state = AsyncData<City>(city);
  }
}

@Riverpod(keepAlive: true)
class CityForecast extends _$CityForecast {
  @override
  Future<WeatherReport> build() async {
    final City city = await ref.watch(selectedCityProvider.future);
    return ref.watch(weatherServiceProvider).forecast(city);
  }

  Future<void> retry() async {
    final City city = await ref.read(selectedCityProvider.future);
    state = const AsyncLoading<WeatherReport>();
    state = await AsyncValue.guard(
      () => ref.read(weatherServiceProvider).forecast(city, force: true),
    );
  }
}

@Riverpod(keepAlive: true)
Future<List<WeatherAlert>> weatherAlerts(Ref ref) {
  return ref.watch(alertsSourceProvider).getAlerts();
}
