import '../../../core/export/table_export.dart';
import '../../da/data/da_services.dart';

export '../../../core/export/table_export.dart'
    show saveExportDownload, stampedDownloadName;

enum TeamExportKind { csv, excel, pdf }

const List<String> teamExportHeaders = <String>[
  'Name',
  'ID',
  'Expertise',
  'MoA unit',
  'Region',
  'Zone',
  'Woreda',
  'Kebele',
  'Phone',
  'Email',
  'Status',
  'Updated',
];

String teamExportFilename(String base, TeamExportKind kind) {
  return exportFilename(base, _kind(kind));
}

Future<List<int>> teamExportBytes(List<DaExpert> people, TeamExportKind kind) {
  return tableExportBytes(
    headers: teamExportHeaders,
    rows: <List<String>>[
      for (final DaExpert person in people) _columns(person),
    ],
    kind: _kind(kind),
    title: 'Directory',
  );
}

String teamCsv(List<DaExpert> people) {
  return tableCsv(teamExportHeaders, <List<String>>[
    for (final DaExpert person in people) _columns(person),
  ]);
}

/// Saves [bytes] into the public Downloads folder on Android.
Future<String> saveTeamDownload({
  required String filename,
  required List<int> bytes,
}) {
  return saveExportDownload(filename: filename, bytes: bytes);
}

ExportKind _kind(TeamExportKind kind) {
  return switch (kind) {
    TeamExportKind.csv => ExportKind.csv,
    TeamExportKind.excel => ExportKind.excel,
    TeamExportKind.pdf => ExportKind.pdf,
  };
}

List<String> _columns(DaExpert person) {
  return <String>[
    person.fullName,
    person.daId,
    person.specialisation,
    person.unit,
    person.region,
    person.zone,
    person.woreda,
    person.kebele,
    person.phone,
    person.email,
    person.activeStatus,
    person.updatedAt,
  ];
}
