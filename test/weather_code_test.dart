import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/weather/data/weather_code.dart';

void main() {
  test('mapWeatherCode covers the WMO groups', () {
    expect(mapWeatherCode(0).label, 'Clear');
    expect(mapWeatherCode(0).icon, Icons.wb_sunny_outlined);
    expect(mapWeatherCode(1).label, 'Mostly sunny');
    expect(mapWeatherCode(2).label, 'Partly cloudy');
    expect(mapWeatherCode(2).icon, Icons.wb_cloudy_outlined);
    expect(mapWeatherCode(3).label, 'Overcast');
    expect(mapWeatherCode(45).label, 'Fog');
    expect(mapWeatherCode(48).label, 'Fog');
    expect(mapWeatherCode(51).label, 'Drizzle');
    expect(mapWeatherCode(57).label, 'Drizzle');
    expect(mapWeatherCode(61).label, 'Light rain');
    expect(mapWeatherCode(63).label, 'Rain');
    expect(mapWeatherCode(65).label, 'Rain');
    expect(mapWeatherCode(80).label, 'Showers');
    expect(mapWeatherCode(82).label, 'Showers');
    expect(mapWeatherCode(95).label, 'Thunderstorms');
    expect(mapWeatherCode(96).icon, Icons.thunderstorm_outlined);
    expect(mapWeatherCode(99).label, 'Thunderstorms');
    expect(mapWeatherCode(50).label, 'Unknown');
    expect(mapWeatherCode(null).label, 'Unknown');
    expect(mapWeatherCode(null).icon, Icons.cloud_outlined);
  });
}
