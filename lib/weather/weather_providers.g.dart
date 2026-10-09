// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(weatherService)
final weatherServiceProvider = WeatherServiceProvider._();

final class WeatherServiceProvider
    extends $FunctionalProvider<WeatherService, WeatherService, WeatherService>
    with $Provider<WeatherService> {
  WeatherServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherServiceHash();

  @$internal
  @override
  $ProviderElement<WeatherService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WeatherService create(Ref ref) {
    return weatherService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeatherService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeatherService>(value),
    );
  }
}

String _$weatherServiceHash() => r'0cedaae00f370bdb1df8c793a7312beb66febfab';

@ProviderFor(alertsSource)
final alertsSourceProvider = AlertsSourceProvider._();

final class AlertsSourceProvider
    extends $FunctionalProvider<AlertsSource, AlertsSource, AlertsSource>
    with $Provider<AlertsSource> {
  AlertsSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alertsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alertsSourceHash();

  @$internal
  @override
  $ProviderElement<AlertsSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AlertsSource create(Ref ref) {
    return alertsSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlertsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlertsSource>(value),
    );
  }
}

String _$alertsSourceHash() => r'c0e01caf7341fe92a8680829a8bfbabb26cfb2f5';

@ProviderFor(cityCatalog)
final cityCatalogProvider = CityCatalogProvider._();

final class CityCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<City>>,
          List<City>,
          FutureOr<List<City>>
        >
    with $FutureModifier<List<City>>, $FutureProvider<List<City>> {
  CityCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cityCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cityCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<City>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<City>> create(Ref ref) {
    return cityCatalog(ref);
  }
}

String _$cityCatalogHash() => r'09b140f492848805792e8ee127f2b2f19b9355f4';

@ProviderFor(SelectedCity)
final selectedCityProvider = SelectedCityProvider._();

final class SelectedCityProvider
    extends $AsyncNotifierProvider<SelectedCity, City> {
  SelectedCityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedCityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedCityHash();

  @$internal
  @override
  SelectedCity create() => SelectedCity();
}

String _$selectedCityHash() => r'b0dea647923bb23f50c3070fdb966f0a68b26c86';

abstract class _$SelectedCity extends $AsyncNotifier<City> {
  FutureOr<City> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<City>, City>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<City>, City>,
              AsyncValue<City>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(CityForecast)
final cityForecastProvider = CityForecastProvider._();

final class CityForecastProvider
    extends $AsyncNotifierProvider<CityForecast, WeatherReport> {
  CityForecastProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cityForecastProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cityForecastHash();

  @$internal
  @override
  CityForecast create() => CityForecast();
}

String _$cityForecastHash() => r'd3f5526a62781bdfad2251551cbf6e2f13dc69b1';

abstract class _$CityForecast extends $AsyncNotifier<WeatherReport> {
  FutureOr<WeatherReport> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<WeatherReport>, WeatherReport>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WeatherReport>, WeatherReport>,
              AsyncValue<WeatherReport>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(weatherAlerts)
final weatherAlertsProvider = WeatherAlertsProvider._();

final class WeatherAlertsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WeatherAlert>>,
          List<WeatherAlert>,
          FutureOr<List<WeatherAlert>>
        >
    with
        $FutureModifier<List<WeatherAlert>>,
        $FutureProvider<List<WeatherAlert>> {
  WeatherAlertsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherAlertsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherAlertsHash();

  @$internal
  @override
  $FutureProviderElement<List<WeatherAlert>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WeatherAlert>> create(Ref ref) {
    return weatherAlerts(ref);
  }
}

String _$weatherAlertsHash() => r'a899f566ce2b50a017371c12810cafa24ffa4631';
