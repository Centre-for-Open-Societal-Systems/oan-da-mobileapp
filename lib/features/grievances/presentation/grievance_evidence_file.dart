import 'dart:typed_data';

/// One file on the grievance evidence upload screen and its result.
class GrievanceEvidenceFile {
  const GrievanceEvidenceFile({
    required this.name,
    required this.detail,
    required this.sizeLabel,
    required this.ready,
    this.attachmentId,
    this.bytes,
    this.label,
  });

  final String name;
  final String detail;
  final String sizeLabel;
  final bool ready;

  /// Registry id once the file is listed or uploaded.
  final String? attachmentId;

  /// Local bytes still waiting to be posted. Absent for sample and remote rows.
  final Uint8List? bytes;

  /// Optional `document_label` sent with the upload.
  final String? label;
}

const int grievanceEvidenceLimit = 10;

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

const List<GrievanceEvidenceFile> grievanceSampleEvidence =
    <GrievanceEvidenceFile>[
      GrievanceEvidenceFile(
        name: 'Diploma in Plant Science',
        detail: 'Jimma University · issued 12 Jul 2018',
        sizeLabel: '2.4 MB',
        ready: true,
      ),
      GrievanceEvidenceFile(
        name: 'Climate-Smart Agriculture',
        detail: 'Agrilearn · completed 03 Jun 2026',
        sizeLabel: '3.6 MB',
        ready: true,
      ),
      GrievanceEvidenceFile(
        name: 'Integrated Pest Management',
        detail: 'Ethiopian Agricultural Transformation Institute',
        sizeLabel: '1.8 MB',
        ready: false,
      ),
    ];
