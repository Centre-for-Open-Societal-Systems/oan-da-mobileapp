enum ReportKind { crop, livestock }

/// Farmer returned by an offline ID lookup. The registry sample matches the
/// report screens until a live Farmer Registry response is available.
class ReportFarmer {
  const ReportFarmer({
    required this.id,
    required this.name,
    required this.place,
  });

  final String id;
  final String name;
  final String place;

  String get initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '';
    }
    String letter(String word) {
      final Runes runes = word.runes;
      if (runes.isEmpty) {
        return '';
      }
      return String.fromCharCode(runes.first).toUpperCase();
    }

    if (parts.length == 1) {
      return letter(parts.first);
    }
    return '${letter(parts.first)}${letter(parts.last)}';
  }
}

const ReportFarmer sampleFarmer = ReportFarmer(
  id: 'FR-88466',
  name: 'Lelise Gudeta',
  place: 'Bako Tibe, Bako T',
);

/// Matches the sample registry ID, with or without the FR- prefix.
ReportFarmer? findReportFarmer(String raw) {
  final String query = raw.trim().toUpperCase().replaceAll(
    RegExp(r'[\s-]'),
    '',
  );
  if (query.isEmpty) {
    return null;
  }
  if (query == 'FR88466' || query == '88466') {
    return sampleFarmer;
  }
  return null;
}
