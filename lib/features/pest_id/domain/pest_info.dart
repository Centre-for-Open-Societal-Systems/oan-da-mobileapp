/// Knowledge for one pest class in one locale.
class PestInfo {
  const PestInfo({
    required this.pestId,
    required this.locale,
    required this.commonName,
    required this.scientificName,
    required this.summary,
    required this.severity,
    required this.actionsJson,
  });

  final String pestId;
  final String locale;
  final String commonName;
  final String scientificName;
  final String summary;
  final String severity;
  final String actionsJson;
}
