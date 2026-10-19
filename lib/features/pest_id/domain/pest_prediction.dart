/// On-device match. No Flutter, Drift, or model runtime types.
class PestPrediction {
  const PestPrediction({
    required this.classId,
    required this.confidencePercent,
  });

  final String classId;
  final int confidencePercent;
}

/// Name used by the current Pest ID screens.
typedef PestIdResult = PestPrediction;

/// One saved identification. [imagePath] is a file path, never image bytes.
class PestHistoryEntry {
  const PestHistoryEntry({
    required this.id,
    required this.imagePath,
    required this.prediction,
    required this.createdAtMs,
  });

  final String id;
  final String imagePath;
  final PestPrediction prediction;
  final int createdAtMs;
}
