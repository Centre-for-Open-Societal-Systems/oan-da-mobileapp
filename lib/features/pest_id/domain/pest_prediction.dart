/// One recommended step shown on the result screen.
class PestAdvice {
  const PestAdvice({required this.title, this.detail});

  final String title;
  final String? detail;
}

/// On-device match. No Flutter, Drift, or model runtime types.
class PestPrediction {
  const PestPrediction({
    required this.classId,
    required this.confidencePercent,
    this.commonName = '',
    this.scientificName = '',
    this.summary = '',
    this.severity = 'high',
    this.actions = const <PestAdvice>[],
  });

  final String classId;
  final int confidencePercent;
  final String commonName;
  final String scientificName;
  final String summary;

  /// `low`, `medium`, or `high`.
  final String severity;
  final List<PestAdvice> actions;

  PestPrediction copyWith({
    String? commonName,
    String? scientificName,
    String? summary,
    String? severity,
    List<PestAdvice>? actions,
  }) {
    return PestPrediction(
      classId: classId,
      confidencePercent: confidencePercent,
      commonName: commonName ?? this.commonName,
      scientificName: scientificName ?? this.scientificName,
      summary: summary ?? this.summary,
      severity: severity ?? this.severity,
      actions: actions ?? this.actions,
    );
  }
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
