import 'package:flutter/material.dart';

/// Label and icon for a WMO weather code.
class WeatherVisual {
  const WeatherVisual({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

const WeatherVisual _unknown = WeatherVisual(
  label: 'Unknown',
  icon: Icons.cloud_outlined,
);

/// Maps a WMO code to the icon set already used by the app.
WeatherVisual mapWeatherCode(int? code) {
  switch (code) {
    case 0:
      return const WeatherVisual(label: 'Clear', icon: Icons.wb_sunny_outlined);
    case 1:
      return const WeatherVisual(
        label: 'Mostly sunny',
        icon: Icons.wb_sunny_outlined,
      );
    case 2:
      return const WeatherVisual(
        label: 'Partly cloudy',
        icon: Icons.wb_cloudy_outlined,
      );
    case 3:
      return const WeatherVisual(label: 'Overcast', icon: Icons.cloud_outlined);
    case 45:
    case 48:
      return const WeatherVisual(label: 'Fog', icon: Icons.foggy);
    case 61:
      return const WeatherVisual(
        label: 'Light rain',
        icon: Icons.water_drop_outlined,
      );
    case 63:
    case 65:
      return const WeatherVisual(
        label: 'Rain',
        icon: Icons.water_drop_outlined,
      );
    case 95:
    case 96:
    case 99:
      return const WeatherVisual(
        label: 'Thunderstorms',
        icon: Icons.thunderstorm_outlined,
      );
  }
  if (code != null && code >= 51 && code <= 57) {
    return const WeatherVisual(
      label: 'Drizzle',
      icon: Icons.water_drop_outlined,
    );
  }
  if (code != null && code >= 80 && code <= 82) {
    return const WeatherVisual(
      label: 'Showers',
      icon: Icons.water_drop_outlined,
    );
  }
  return _unknown;
}
