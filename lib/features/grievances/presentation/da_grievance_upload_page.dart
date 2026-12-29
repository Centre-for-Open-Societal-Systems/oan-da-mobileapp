import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'grievance_evidence_file.dart';
import 'grievance_evidence_form.dart';

/// Evidence picker opened from Upload on a grievance ticket.
class DaGrievanceUploadPage extends StatelessWidget {
  const DaGrievanceUploadPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceUploadTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('grievance-upload-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        GrievanceEvidenceHeading(
                          title: l10n.grievanceUploadTitle,
                          subtitle: l10n.grievanceUploadHint(ticketId),
                        ),
                        GrievanceEvidenceForm(ticketId: ticketId),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a downloaded grievance file: images and PDFs in the app, others in
/// another app. False when nothing could show it.
Future<bool> openGrievanceFile(
  BuildContext context, {
  required String name,
  required String? contentType,
  required Uint8List bytes,
}) async {
  final Widget? page = _isImage(name, contentType, bytes)
      ? DaGrievanceAttachmentViewPage(name: name, bytes: bytes)
      : grievanceFileIsPdf(name, contentType, bytes)
      ? DaGrievancePdfPage(name: name, bytes: bytes)
      : null;
  if (page != null) {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => page));
    return true;
  }
  try {
    final Directory dir = await getTemporaryDirectory();
    final String safe = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final File saved = File('${dir.path}/$safe');
    await saved.writeAsBytes(bytes, flush: true);
    return await launchUrl(
      Uri.file(saved.path),
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    return false;
  }
}

class DaGrievancePdfPage extends StatefulWidget {
  const DaGrievancePdfPage({
    super.key,
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;

  @override
  State<DaGrievancePdfPage> createState() => _DaGrievancePdfPageState();
}

class _DaGrievancePdfPageState extends State<DaGrievancePdfPage> {
  late final PdfControllerPinch _pdf = PdfControllerPinch(
    document: PdfDocument.openData(widget.bytes),
  );
  bool _failed = false;

  @override
  void dispose() {
    _pdf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: widget.name, showReadScreen: false),
          Expanded(
            child: _failed
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.grievanceOpenFailed,
                        textAlign: TextAlign.center,
                        style: AppText.listSubtitle.copyWith(fontSize: 15),
                      ),
                    ),
                  )
                : PdfViewPinch(
                    controller: _pdf,
                    onDocumentError: (_) {
                      if (mounted) {
                        setState(() => _failed = true);
                      }
                    },
                    backgroundDecoration: BoxDecoration(
                      color: pageBackground(context),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class DaGrievanceAttachmentViewPage extends StatelessWidget {
  const DaGrievanceAttachmentViewPage({
    super.key,
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: name, showReadScreen: false),
          Expanded(
            child: InteractiveViewer(
              child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isImage(String name, String? contentType, Uint8List bytes) {
  final String type = contentType?.toLowerCase() ?? '';
  if (type.startsWith('image/')) {
    return true;
  }
  final String lower = name.toLowerCase();
  if (lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg')) {
    return true;
  }
  if (bytes.length >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8) {
    return true;
  }
  return bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47;
}
