/// Compile-time sync settings. Pass a URL with `--dart-define=SYNC_ENDPOINT=...`.
abstract final class AppConfig {
  static const String version = '1.0.0';
  static const String syncEndpoint = String.fromEnvironment('SYNC_ENDPOINT');
  static const int syncBatchSize = 8;
  static const int maxBatchesPerWake = 4;
  static const int maxNoteLength = 500;
  static const int recordReadLimit = 50;
  static const Duration syncGap = Duration(milliseconds: 50);
  static const Duration syncTimeout = Duration(seconds: 12);
  static const Duration followUpDelay = Duration(milliseconds: 400);
}
