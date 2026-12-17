# open_agri_net

A new Flutter project.

## Weather

There is no backend in this app. `WeatherService` calls the free Open-Meteo forecast API and is the only place that knows that URL, so a server can replace it later.

Results are kept in memory and in the local settings table for 60 minutes. A request inside that window is served from the cache. If the network fails after the window, the last saved forecast is shown with "Updated X min ago". The chosen city is stored in the same table and defaults to Addis Ababa.

Advisories come from `assets/data/weather_alerts.json` through `AlertsSource.getAlerts()`, which drops rows past `expiresAt`. To add an alert, append an object with `id`, `title`, `region`, `timeframe`, `severity` (`high`, `medium`, or `low`), `icon` (`rain`, `frost`, or `heat`), `createdAt`, and `expiresAt`. That file is a stand-in until an admin panel or National Meteorology Agency feed exists. Do not label weather-code guesses as agency advisories.

City coordinates live in `assets/data/cities.json`. They were checked once against Open-Meteo's geocoding API and are not looked up again at runtime.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
