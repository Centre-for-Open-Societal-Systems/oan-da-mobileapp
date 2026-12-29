import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Reason the device location could not be read, ready to show to the user.
class DeviceLocationException implements Exception {
  const DeviceLocationException(this.message);

  final String message;
}

typedef DeviceLocationReader =
    Future<({double latitude, double longitude})> Function();

/// Reads the current device location. Tests replace it.
final Provider<DeviceLocationReader> deviceLocationProvider =
    Provider<DeviceLocationReader>((Ref ref) => readDeviceLocation);

Future<({double latitude, double longitude})> readDeviceLocation() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const DeviceLocationException('This device cannot give a location.');
  }
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const DeviceLocationException('The location could not be read.');
  }
  const Duration timeLimit = Duration(seconds: 15);
  // Android's own location service, not Google's: the latter asks to turn on
  // "Location Accuracy" and fails when the user declines, even with GPS on.
  final Position position = await Geolocator.getCurrentPosition(
    locationSettings: defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: timeLimit,
            forceLocationManager: true,
          )
        : const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: timeLimit,
          ),
  );
  return (latitude: position.latitude, longitude: position.longitude);
}
