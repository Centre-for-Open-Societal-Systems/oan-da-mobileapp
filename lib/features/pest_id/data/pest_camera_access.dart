import '../../../core/database/app_database.dart';

/// Camera consent for Pest ID, stored on this phone.
///
/// "Not now" writes nothing, so the next visit asks again. "Allow" stores
/// [grantedValue] and can be read with no network.
abstract final class PestCameraAccess {
  static const String storageKey = 'pest_camera_access';
  static const String grantedValue = 'granted';

  static Future<bool> isGranted(AppDatabase database) async {
    final String? value = await database.readSetting(storageKey);
    return value == grantedValue;
  }

  static Future<void> grant(AppDatabase database) {
    return database.writeSetting(storageKey, grantedValue);
  }
}
