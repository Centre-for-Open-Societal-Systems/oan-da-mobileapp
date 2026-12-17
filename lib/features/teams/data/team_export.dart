import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../da/data/da_services.dart';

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
  return switch (kind) {
    TeamExportKind.csv => '$base.csv',
    TeamExportKind.excel => '$base.xls',
    TeamExportKind.pdf => '$base.pdf',
  };
}

List<int> teamExportBytes(List<DaExpert> people, TeamExportKind kind) {
  return switch (kind) {
    TeamExportKind.csv => utf8.encode(teamCsv(people)),
    TeamExportKind.excel => utf8.encode(teamSpreadsheet(people)),
    TeamExportKind.pdf => teamPdf(people),
  };
}

String teamCsv(List<DaExpert> people) {
  final StringBuffer buffer = StringBuffer()
    ..writeln(teamExportHeaders.map(_csvField).join(','));
  for (final DaExpert person in people) {
    buffer.writeln(_columns(person).map(_csvField).join(','));
  }
  return buffer.toString();
}

String teamSpreadsheet(List<DaExpert> people) {
  final StringBuffer rows = StringBuffer();
  void writeRow(List<String> cells) {
    rows.write('<Row>');
    for (final String cell in cells) {
      rows.write('<Cell><Data ss:Type="String">${_xml(cell)}</Data></Cell>');
    }
    rows.write('</Row>');
  }

  writeRow(teamExportHeaders);
  for (final DaExpert person in people) {
    writeRow(_columns(person));
  }
  return '<?xml version="1.0"?>'
      '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" '
      'xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">'
      '<Worksheet ss:Name="Directory"><Table>$rows</Table></Worksheet>'
      '</Workbook>';
}

List<int> teamPdf(List<DaExpert> people) {
  final List<String> lines = <String>[
    teamExportHeaders.join(' | '),
    for (final DaExpert person in people) _columns(person).join(' | '),
  ];
  final StringBuffer ops = StringBuffer('BT /F1 9 Tf 36 760 Td 12 TL\n');
  for (final String line in lines.take(48)) {
    ops.write('(${_pdfText(line)}) Tj T*\n');
  }
  ops.write('ET');
  final String stream = ops.toString();
  final List<String> objects = <String>[
    '1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n',
    '2 0 obj<</Type/Pages/Count 1/Kids[3 0 R]>>endobj\n',
    '3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 612 792]/Contents 4 0 R/Resources<</Font<</F1 5 0 R>>>>>>endobj\n',
    '4 0 obj<</Length ${stream.length}>>stream\n$stream\nendstream\nendobj\n',
    '5 0 obj<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>endobj\n',
  ];
  final StringBuffer pdf = StringBuffer('%PDF-1.4\n');
  final List<int> offsets = <int>[0];
  for (final String object in objects) {
    offsets.add(pdf.length);
    pdf.write(object);
  }
  final int xref = pdf.length;
  pdf
    ..write('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (var index = 1; index < offsets.length; index++) {
    pdf.write('${offsets[index].toString().padLeft(10, '0')} 00000 n \n');
  }
  pdf.write(
    'trailer<</Size ${objects.length + 1}/Root 1 0 R>>\nstartxref\n$xref\n%%EOF',
  );
  return latin1.encode(pdf.toString());
}

/// `advisors-20261120-173045.csv` so each export is a new file in Downloads.
String stampedDownloadName(String filename, DateTime now) {
  final String stamp =
      '${now.year}'
      '${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}-'
      '${now.hour.toString().padLeft(2, '0')}'
      '${now.minute.toString().padLeft(2, '0')}'
      '${now.second.toString().padLeft(2, '0')}';
  final int dot = filename.lastIndexOf('.');
  if (dot <= 0) {
    return '$filename-$stamp';
  }
  return '${filename.substring(0, dot)}-$stamp${filename.substring(dot)}';
}

/// Saves [bytes] into the public Downloads folder on Android.
///
/// Returns the file name that was written. Other platforms use the downloads
/// directory when the OS provides one.
Future<String> saveTeamDownload({
  required String filename,
  required List<int> bytes,
}) async {
  final String name = stampedDownloadName(filename, DateTime.now());
  if (Platform.isAndroid) {
    await const MethodChannel('oan/downloads')
        .invokeMethod<String>('save', <String, Object?>{
          'name': name,
          'bytes': Uint8List.fromList(bytes),
          'mime': _mime(name),
        });
    return name;
  }
  Directory? downloads;
  try {
    downloads = await getDownloadsDirectory();
  } on Object {
    downloads = null;
  }
  final Directory dir = downloads ?? await getApplicationDocumentsDirectory();
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  final File file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  return name;
}

String _mime(String filename) {
  if (filename.endsWith('.pdf')) {
    return 'application/pdf';
  }
  if (filename.endsWith('.xls')) {
    return 'application/vnd.ms-excel';
  }
  return 'text/csv';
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

String _csvField(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String _xml(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}

String _pdfText(String value) {
  return value
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
}
