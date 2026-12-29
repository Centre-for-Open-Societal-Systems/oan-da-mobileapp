import 'dart:typed_data';

import '../../../core/l10n/app_localizations.dart';

const int grievanceEvidenceLimit = 10;
const int grievanceEvidenceMaxBytes = 10 * 1024 * 1024;

/// Documents the evidence forms take. Voice notes are filed as WAV or MP3 on
/// the raise form, not here.
const Set<String> grievanceEvidenceExtensions = <String>{
  'pdf',
  'png',
  'jpg',
  'jpeg',
  'mp3',
};

/// One chosen document, waiting to be sent.
class GrievanceEvidenceFile {
  const GrievanceEvidenceFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  int get size => bytes.length;
}

/// Why a document can't join the [selected] ones, or null when it can. The
/// first broken rule is the one shown.
String? grievanceEvidenceRefusal(
  AppLocalizations l10n, {
  required String name,
  required int size,
  required String extension,
  required List<GrievanceEvidenceFile> selected,
  required int limit,
}) {
  if (!grievanceEvidenceExtensions.contains(extension)) {
    return l10n.grievanceSkipType(name);
  }
  if (size == 0) {
    return l10n.grievanceSkipEmpty(name);
  }
  if (size > grievanceEvidenceMaxBytes) {
    return l10n.grievanceSkipLarge(name);
  }
  if (selected.any(
    (GrievanceEvidenceFile file) => file.name == name && file.size == size,
  )) {
    return l10n.grievanceSkipSelected(name);
  }
  if (selected.length >= limit) {
    return l10n.grievanceSkipLimit(name);
  }
  return null;
}

/// `240 KB` below one megabyte, else `1.2 MB`.
String grievanceEvidenceSize(int bytes) {
  const int megabyte = 1024 * 1024;
  if (bytes >= megabyte) {
    return '${(bytes / megabyte).toStringAsFixed(1)} MB';
  }
  final int kilobytes = (bytes / 1024).round();
  return '${kilobytes < 1 ? 1 : kilobytes} KB';
}

/// A PDF the evidence screen can show itself. Name, type, or file header.
bool grievanceFileIsPdf(String name, String? contentType, Uint8List bytes) {
  final String type = contentType?.toLowerCase() ?? '';
  if (type.contains('pdf')) {
    return true;
  }
  if (name.toLowerCase().endsWith('.pdf')) {
    return true;
  }
  return bytes.length >= 4 &&
      bytes[0] == 0x25 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x44 &&
      bytes[3] == 0x46;
}
