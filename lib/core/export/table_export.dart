import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// File kinds offered by the export sheet.
enum ExportKind { csv, excel, pdf }

String exportFilename(String base, ExportKind kind) {
  return switch (kind) {
    ExportKind.csv => '$base.csv',
    ExportKind.excel => '$base.xlsx',
    ExportKind.pdf => '$base.pdf',
  };
}

ExportKind exportKindForLabel(
  String? format, {
  required String pdfLabel,
  required String excelLabel,
}) {
  if (format == pdfLabel) {
    return ExportKind.pdf;
  }
  if (format == excelLabel) {
    return ExportKind.excel;
  }
  return ExportKind.csv;
}

/// CSV, a real `.xlsx` workbook, or a readable PDF of [headers] and [rows].
Future<List<int>> tableExportBytes({
  required List<String> headers,
  required List<List<String>> rows,
  required ExportKind kind,
  String title = 'Export',
}) async {
  return switch (kind) {
    ExportKind.csv => utf8.encode(tableCsv(headers, rows)),
    ExportKind.excel => tableXlsx(headers, rows, sheetName: title),
    ExportKind.pdf => tablePdf(headers, rows, title: title),
  };
}

String tableCsv(List<String> headers, List<List<String>> rows) {
  final StringBuffer buffer = StringBuffer('\uFEFF')
    ..writeln(headers.map(csvField).join(','));
  for (final List<String> row in rows) {
    buffer.writeln(row.map(csvField).join(','));
  }
  return buffer.toString();
}

/// Uncompressed Office Open XML workbook that Excel opens as `.xlsx`.
List<int> tableXlsx(
  List<String> headers,
  List<List<String>> rows, {
  String sheetName = 'Sheet1',
}) {
  final String sheet = _sheetXml(headers, rows);
  final String safeName = _xml(
    sheetName.replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ').trim().isEmpty
        ? 'Sheet1'
        : sheetName.replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ').trim(),
  );
  return zipStore(<String, List<int>>{
    '[Content_Types].xml': utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
      '</Types>',
    ),
    '_rels/.rels': utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>',
    ),
    'xl/workbook.xml': utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<sheets><sheet name="$safeName" sheetId="1" r:id="rId1"/></sheets>'
      '</workbook>',
    ),
    'xl/_rels/workbook.xml.rels': utf8.encode(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
      '</Relationships>',
    ),
    'xl/worksheets/sheet1.xml': utf8.encode(sheet),
  });
}

String _sheetXml(List<String> headers, List<List<String>> rows) {
  final StringBuffer xml = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    '<sheetData>',
  );
  void writeRow(int rowIndex, List<String> cells) {
    xml.write('<row r="$rowIndex">');
    for (var column = 0; column < cells.length; column++) {
      final String ref = '${_columnName(column)}$rowIndex';
      xml.write(
        '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_xml(cells[column])}</t></is></c>',
      );
    }
    xml.write('</row>');
  }

  writeRow(1, headers);
  for (var index = 0; index < rows.length; index++) {
    writeRow(index + 2, rows[index]);
  }
  xml.write('</sheetData></worksheet>');
  return xml.toString();
}

String _columnName(int index) {
  var value = index;
  final StringBuffer name = StringBuffer();
  do {
    name.write(String.fromCharCode(65 + (value % 26)));
    value = (value ~/ 26) - 1;
  } while (value >= 0);
  return name.toString().split('').reversed.join();
}

/// Landscape PDF with wrapped rows. Latin text uses Helvetica so names stay
/// readable as plain text; other scripts use the app Noto fonts when present.
Future<List<int>> tablePdf(
  List<String> headers,
  List<List<String>> rows, {
  String title = 'Export',
}) async {
  final List<String> lines = <String>[
    title,
    headers.join(' | '),
    for (final List<String> row in rows) row.join(' | '),
  ];
  final bool latinOnly = lines.every(_isLatin1);
  if (latinOnly) {
    return _helveticaPdf(lines);
  }
  try {
    final ByteData latin = await rootBundle.load(
      'assets/fonts/NotoSans-Regular.ttf',
    );
    final ByteData ethiopic = await rootBundle.load(
      'assets/fonts/NotoSansEthiopic-Regular.ttf',
    );
    return _unicodePdf(
      lines,
      latin: _TtfFont(latin.buffer.asUint8List()),
      ethiopic: _TtfFont(ethiopic.buffer.asUint8List()),
    );
  } on Object {
    return _helveticaPdf(lines);
  }
}

List<int> _helveticaPdf(List<String> lines) {
  const double pageWidth = 792;
  const double pageHeight = 612;
  const double left = 28;
  const double top = 580;
  const double fontSize = 8;
  const double leading = 11;
  const int maxChars = 140;
  final List<String> wrapped = <String>[
    for (final String line in lines) ..._wrap(line, maxChars),
  ];
  final int linesPerPage = ((top - 28) / leading).floor();
  final List<List<String>> pages = <List<String>>[];
  for (var index = 0; index < wrapped.length; index += linesPerPage) {
    pages.add(
      wrapped.sublist(
        index,
        index + linesPerPage > wrapped.length
            ? wrapped.length
            : index + linesPerPage,
      ),
    );
  }
  if (pages.isEmpty) {
    pages.add(const <String>['']);
  }

  final List<String> objects = <String>[];
  final int pageCount = pages.length;
  final int fontId = 3 + (pageCount * 2);
  objects.add('1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n');
  final String kids = <String>[
    for (var index = 0; index < pageCount; index++) '${3 + (index * 2)} 0 R',
  ].join(' ');
  objects.add('2 0 obj<</Type/Pages/Count $pageCount/Kids[$kids]>>endobj\n');
  for (var index = 0; index < pageCount; index++) {
    final int pageId = 3 + (index * 2);
    final int contentId = pageId + 1;
    final StringBuffer ops = StringBuffer(
      'BT /F1 $fontSize Tf $left $top Td $leading TL\n',
    );
    for (final String line in pages[index]) {
      ops.write('(${_pdfText(_latin1(line))}) Tj T*\n');
    }
    ops.write('ET');
    final String stream = ops.toString();
    objects.add(
      '$pageId 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 $pageWidth $pageHeight]/Contents $contentId 0 R/Resources<</Font<</F1 $fontId 0 R>>>>>>endobj\n',
    );
    objects.add(
      '$contentId 0 obj<</Length ${stream.length}>>stream\n$stream\nendstream\nendobj\n',
    );
  }
  objects.add(
    '$fontId 0 obj<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>endobj\n',
  );
  return _assemblePdf(objects);
}

List<int> _unicodePdf(
  List<String> lines, {
  required _TtfFont latin,
  required _TtfFont ethiopic,
}) {
  const double pageWidth = 792;
  const double pageHeight = 612;
  const double left = 28;
  const double top = 580;
  const double fontSize = 8;
  const double leading = 11;
  const int maxChars = 120;
  final List<String> wrapped = <String>[
    for (final String line in lines) ..._wrap(line, maxChars),
  ];
  final int linesPerPage = ((top - 28) / leading).floor();
  final List<List<String>> pages = <List<String>>[];
  for (var index = 0; index < wrapped.length; index += linesPerPage) {
    pages.add(
      wrapped.sublist(
        index,
        index + linesPerPage > wrapped.length
            ? wrapped.length
            : index + linesPerPage,
      ),
    );
  }
  if (pages.isEmpty) {
    pages.add(const <String>['']);
  }

  // 1 catalog, 2 pages, then 2 objects per page, then 8 font objects.
  final int pageCount = pages.length;
  final int latinType0 = 3 + (pageCount * 2);
  final int latinCid = latinType0 + 1;
  final int latinDesc = latinType0 + 2;
  final int latinFile = latinType0 + 3;
  final int ethiopicType0 = latinType0 + 4;
  final int ethiopicCid = latinType0 + 5;
  final int ethiopicDesc = latinType0 + 6;
  final int ethiopicFile = latinType0 + 7;

  final List<_PdfObject> objects = <_PdfObject>[
    _PdfObject.text('1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n'),
  ];
  final String kids = <String>[
    for (var index = 0; index < pageCount; index++) '${3 + (index * 2)} 0 R',
  ].join(' ');
  objects.add(
    _PdfObject.text(
      '2 0 obj<</Type/Pages/Count $pageCount/Kids[$kids]>>endobj\n',
    ),
  );

  for (var index = 0; index < pageCount; index++) {
    final int pageId = 3 + (index * 2);
    final int contentId = pageId + 1;
    final BytesBuilder stream = BytesBuilder();
    stream.add(utf8.encode('BT /F1 $fontSize Tf $left $top Td $leading TL\n'));
    for (final String line in pages[index]) {
      _writeUnicodeLine(stream, line, latin: latin, ethiopic: ethiopic);
      stream.add(utf8.encode('T*\n'));
    }
    stream.add(utf8.encode('ET'));
    final Uint8List content = stream.takeBytes();
    objects.add(
      _PdfObject.text(
        '$pageId 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 $pageWidth $pageHeight]/Contents $contentId 0 R/Resources<</Font<</F1 $latinType0 0 R/F2 $ethiopicType0 0 R>>>>>>endobj\n',
      ),
    );
    objects.add(
      _PdfObject.stream(
        header: '$contentId 0 obj<</Length ${content.length}>>stream\n',
        bytes: content,
        footer: '\nendstream\nendobj\n',
      ),
    );
  }

  objects.addAll(
    _cidFontObjects(
      type0: latinType0,
      cid: latinCid,
      descriptor: latinDesc,
      file: latinFile,
      baseFont: 'NotoSans',
      font: latin,
    ),
  );
  objects.addAll(
    _cidFontObjects(
      type0: ethiopicType0,
      cid: ethiopicCid,
      descriptor: ethiopicDesc,
      file: ethiopicFile,
      baseFont: 'NotoSansEthiopic',
      font: ethiopic,
    ),
  );
  return _assemblePdfObjects(objects);
}

void _writeUnicodeLine(
  BytesBuilder stream,
  String line, {
  required _TtfFont latin,
  required _TtfFont ethiopic,
}) {
  var current = '';
  String run = '';
  void flush() {
    if (run.isEmpty || current.isEmpty) {
      return;
    }
    final _TtfFont font = current == 'F2' ? ethiopic : latin;
    stream.add(utf8.encode('/$current 8 Tf <'));
    for (final int code in run.runes) {
      final int gid = font.glyphFor(code);
      stream.add(utf8.encode(gid.toRadixString(16).padLeft(4, '0')));
    }
    stream.add(utf8.encode('> Tj '));
    run = '';
  }

  for (final int code in line.runes) {
    final String font = _isEthiopic(code) ? 'F2' : 'F1';
    if (current.isEmpty) {
      current = font;
    } else if (current != font) {
      flush();
      current = font;
    }
    run += String.fromCharCode(code);
  }
  flush();
}

List<_PdfObject> _cidFontObjects({
  required int type0,
  required int cid,
  required int descriptor,
  required int file,
  required String baseFont,
  required _TtfFont font,
}) {
  final int units = font.unitsPerEm;
  int scale(int value) => units == 0 ? value : ((value * 1000) / units).round();
  return <_PdfObject>[
    _PdfObject.text(
      '$type0 0 obj<</Type/Font/Subtype/Type0/BaseFont/$baseFont/Encoding/Identity-H/DescendantFonts[$cid 0 R]>>endobj\n',
    ),
    _PdfObject.text(
      '$cid 0 obj<</Type/Font/Subtype/CIDFontType2/BaseFont/$baseFont/CIDSystemInfo<</Registry(Adobe)/Ordering(Identity)/Supplement 0>>/FontDescriptor $descriptor 0 R/DW 500/CIDToGIDMap/Identity>>endobj\n',
    ),
    _PdfObject.text(
      '$descriptor 0 obj<</Type/FontDescriptor/FontName/$baseFont/Flags 32/FontBBox[${scale(font.xMin)} ${scale(font.yMin)} ${scale(font.xMax)} ${scale(font.yMax)}]/ItalicAngle 0/Ascent ${scale(font.ascent)}/Descent ${scale(font.descent)}/CapHeight ${scale(font.ascent)}/StemV 80/FontFile2 $file 0 R>>endobj\n',
    ),
    _PdfObject.stream(
      header:
          '$file 0 obj<</Length ${font.bytes.length}/Length1 ${font.bytes.length}>>stream\n',
      bytes: font.bytes,
      footer: '\nendstream\nendobj\n',
    ),
  ];
}

List<int> _assemblePdf(List<String> objects) {
  return _assemblePdfObjects(
    objects.map(_PdfObject.text).toList(growable: false),
  );
}

List<int> _assemblePdfObjects(List<_PdfObject> objects) {
  final BytesBuilder pdf = BytesBuilder();
  pdf.add(utf8.encode('%PDF-1.4\n'));
  final List<int> offsets = <int>[0];
  for (final _PdfObject object in objects) {
    offsets.add(pdf.length);
    pdf.add(object.bytes);
  }
  final int xref = pdf.length;
  final StringBuffer table = StringBuffer()
    ..write('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (var index = 1; index < offsets.length; index++) {
    table.write('${offsets[index].toString().padLeft(10, '0')} 00000 n \n');
  }
  table.write(
    'trailer<</Size ${objects.length + 1}/Root 1 0 R>>\nstartxref\n$xref\n%%EOF',
  );
  pdf.add(utf8.encode(table.toString()));
  return pdf.takeBytes();
}

class _PdfObject {
  _PdfObject.text(String text) : bytes = Uint8List.fromList(utf8.encode(text));

  _PdfObject.stream({
    required String header,
    required Uint8List bytes,
    required String footer,
  }) : bytes = Uint8List.fromList(<int>[
         ...utf8.encode(header),
         ...bytes,
         ...utf8.encode(footer),
       ]);

  final Uint8List bytes;
}

List<String> _wrap(String line, int maxChars) {
  if (line.length <= maxChars) {
    return <String>[line];
  }
  final List<String> parts = <String>[];
  var start = 0;
  while (start < line.length) {
    final int end = start + maxChars > line.length
        ? line.length
        : start + maxChars;
    parts.add(line.substring(start, end));
    start = end;
  }
  return parts;
}

bool _isLatin1(String value) {
  for (final int code in value.runes) {
    if (code > 255 && _latinReplacement(code) == null) {
      return false;
    }
  }
  return true;
}

bool _isEthiopic(int code) {
  return (code >= 0x1200 && code <= 0x137F) ||
      (code >= 0x1380 && code <= 0x139F) ||
      (code >= 0x2D80 && code <= 0x2DDF) ||
      (code >= 0xAB00 && code <= 0xAB2F);
}

String _latin1(String value) {
  final StringBuffer buffer = StringBuffer();
  for (final int code in value.runes) {
    if (code <= 255) {
      buffer.write(String.fromCharCode(code));
    } else {
      buffer.write(_latinReplacement(code) ?? '?');
    }
  }
  return buffer.toString();
}

String? _latinReplacement(int code) {
  return switch (code) {
    0x2013 || 0x2014 || 0x2212 => '-',
    0x2018 || 0x2019 => "'",
    0x201C || 0x201D => '"',
    0x2022 => '*',
    0x00A0 => ' ',
    _ => null,
  };
}

String _pdfText(String value) {
  return value
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
}

String csvField(String value) {
  if (value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String _xml(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

/// `farmers-20261120-173045.csv` so each export is a new file in Downloads.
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
Future<String> saveExportDownload({
  required String filename,
  required List<int> bytes,
}) async {
  final String name = stampedDownloadName(filename, DateTime.now());
  if (Platform.isAndroid) {
    await const MethodChannel('oan/downloads')
        .invokeMethod<String>('save', <String, Object?>{
          'name': name,
          'bytes': Uint8List.fromList(bytes),
          'mime': exportMime(name),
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

String exportMime(String filename) {
  final String lower = filename.toLowerCase();
  if (lower.endsWith('.pdf')) {
    return 'application/pdf';
  }
  if (lower.endsWith('.xlsx')) {
    return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  }
  if (lower.endsWith('.xls')) {
    return 'application/vnd.ms-excel';
  }
  if (lower.endsWith('.csv')) {
    return 'text/csv';
  }
  return 'application/octet-stream';
}

/// ZIP archive using stored (uncompressed) entries.
List<int> zipStore(Map<String, List<int>> files) {
  final BytesBuilder local = BytesBuilder();
  final BytesBuilder central = BytesBuilder();
  var offset = 0;
  files.forEach((String name, List<int> data) {
    final List<int> nameBytes = utf8.encode(name);
    final int crc = crc32(data);
    final BytesBuilder header = BytesBuilder()
      ..add(_u32(0x04034b50))
      ..add(_u16(20))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u32(crc))
      ..add(_u32(data.length))
      ..add(_u32(data.length))
      ..add(_u16(nameBytes.length))
      ..add(_u16(0))
      ..add(nameBytes)
      ..add(data);
    final Uint8List localBytes = header.takeBytes();
    local.add(localBytes);

    central
      ..add(_u32(0x02014b50))
      ..add(_u16(20))
      ..add(_u16(20))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u32(crc))
      ..add(_u32(data.length))
      ..add(_u32(data.length))
      ..add(_u16(nameBytes.length))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u32(0))
      ..add(_u32(offset))
      ..add(nameBytes);
    offset += localBytes.length;
  });
  final Uint8List localBytes = local.takeBytes();
  final Uint8List centralBytes = central.takeBytes();
  final BytesBuilder zip = BytesBuilder()
    ..add(localBytes)
    ..add(centralBytes)
    ..add(_u32(0x06054b50))
    ..add(_u16(0))
    ..add(_u16(0))
    ..add(_u16(files.length))
    ..add(_u16(files.length))
    ..add(_u32(centralBytes.length))
    ..add(_u32(localBytes.length))
    ..add(_u16(0));
  return zip.takeBytes();
}

int crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final int byte in data) {
    crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >> 8);
  }
  return crc ^ 0xFFFFFFFF;
}

final List<int> _crcTable = List<int>.generate(256, (int index) {
  var crc = index;
  for (var bit = 0; bit < 8; bit++) {
    crc = (crc & 1) != 0 ? (0xEDB88320 ^ (crc >> 1)) : (crc >> 1);
  }
  return crc;
});

List<int> _u16(int value) => <int>[value & 0xFF, (value >> 8) & 0xFF];

List<int> _u32(int value) => <int>[
  value & 0xFF,
  (value >> 8) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 24) & 0xFF,
];

class _TtfFont {
  _TtfFont(this.bytes) : _data = ByteData.sublistView(bytes) {
    _read();
  }

  final Uint8List bytes;
  final ByteData _data;
  int unitsPerEm = 1000;
  int ascent = 800;
  int descent = -200;
  int xMin = 0;
  int yMin = 0;
  int xMax = 1000;
  int yMax = 1000;
  int _cmapOffset = 0;

  void _read() {
    final int tables = _data.getUint16(4);
    final Map<String, int> offsets = <String, int>{};
    for (var index = 0; index < tables; index++) {
      final int entry = 12 + (index * 16);
      final String tag = String.fromCharCodes(bytes.sublist(entry, entry + 4));
      offsets[tag] = _data.getUint32(entry + 8);
    }
    final int? head = offsets['head'];
    final int? hhea = offsets['hhea'];
    final int? cmap = offsets['cmap'];
    if (head != null) {
      unitsPerEm = _data.getUint16(head + 18);
      xMin = _data.getInt16(head + 36);
      yMin = _data.getInt16(head + 38);
      xMax = _data.getInt16(head + 40);
      yMax = _data.getInt16(head + 42);
    }
    if (hhea != null) {
      ascent = _data.getInt16(hhea + 4);
      descent = _data.getInt16(hhea + 6);
    }
    if (cmap != null) {
      _cmapOffset = _bestCmap(cmap);
    }
  }

  int _bestCmap(int cmap) {
    final int count = _data.getUint16(cmap + 2);
    var chosen = 0;
    var score = -1;
    for (var index = 0; index < count; index++) {
      final int record = cmap + 4 + (index * 8);
      final int platform = _data.getUint16(record);
      final int encoding = _data.getUint16(record + 2);
      final int offset = cmap + _data.getUint32(record + 4);
      var next = 0;
      if (platform == 3 && encoding == 10) {
        next = 3;
      } else if (platform == 3 && encoding == 1) {
        next = 2;
      } else if (platform == 0) {
        next = 1;
      }
      if (next > score) {
        score = next;
        chosen = offset;
      }
    }
    return chosen;
  }

  int glyphFor(int code) {
    if (_cmapOffset == 0) {
      return 0;
    }
    final int format = _data.getUint16(_cmapOffset);
    if (format == 12) {
      return _glyphFormat12(code);
    }
    if (format == 4) {
      return _glyphFormat4(code);
    }
    return 0;
  }

  int _glyphFormat4(int code) {
    if (code > 0xFFFF) {
      return 0;
    }
    final int segCount = _data.getUint16(_cmapOffset + 6) ~/ 2;
    final int endCodes = _cmapOffset + 14;
    final int startCodes = endCodes + (segCount * 2) + 2;
    final int idDeltas = startCodes + (segCount * 2);
    final int idRangeOffsets = idDeltas + (segCount * 2);
    for (var index = 0; index < segCount; index++) {
      final int end = _data.getUint16(endCodes + (index * 2));
      if (code > end) {
        continue;
      }
      final int start = _data.getUint16(startCodes + (index * 2));
      if (code < start) {
        return 0;
      }
      final int delta = _data.getInt16(idDeltas + (index * 2));
      final int range = _data.getUint16(idRangeOffsets + (index * 2));
      if (range == 0) {
        return (code + delta) & 0xFFFF;
      }
      final int glyphOffset =
          idRangeOffsets + (index * 2) + range + ((code - start) * 2);
      final int glyph = _data.getUint16(glyphOffset);
      if (glyph == 0) {
        return 0;
      }
      return (glyph + delta) & 0xFFFF;
    }
    return 0;
  }

  int _glyphFormat12(int code) {
    final int groups = _data.getUint32(_cmapOffset + 12);
    for (var index = 0; index < groups; index++) {
      final int group = _cmapOffset + 16 + (index * 12);
      final int start = _data.getUint32(group);
      final int end = _data.getUint32(group + 4);
      final int glyph = _data.getUint32(group + 8);
      if (code < start) {
        return 0;
      }
      if (code <= end) {
        return glyph + (code - start);
      }
    }
    return 0;
  }
}
