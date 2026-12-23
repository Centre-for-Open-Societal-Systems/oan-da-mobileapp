import 'package:flutter/material.dart';

import '../../features/visits/presentation/visit_export_sheet.dart';
import '../l10n/app_localizations.dart';
import '../widgets/app_error_alert.dart';
import '../widgets/app_success_page.dart';
import 'table_export.dart';

/// Picks a format, builds the file, then saves or hands it to [shareExport].
Future<void> deliverTableExport(
  BuildContext context, {
  required String baseName,
  required List<String> headers,
  required List<List<String>> rows,
  String title = 'Export',
  Future<void> Function(String filename, List<int> bytes)? shareExport,
}) async {
  final String? format = await showVisitExportSheet(context);
  if (format == null || !context.mounted) {
    return;
  }
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ExportKind kind = exportKindForLabel(
    format,
    pdfLabel: l10n.exportPdf,
    excelLabel: l10n.exportExcel,
  );
  final String filename = exportFilename(baseName, kind);
  final List<int> bytes = await tableExportBytes(
    headers: headers,
    rows: rows,
    kind: kind,
    title: title,
  );
  if (shareExport != null) {
    await shareExport(filename, bytes);
    return;
  }
  try {
    final String saved = await saveExportDownload(
      filename: filename,
      bytes: bytes,
    );
    if (!context.mounted) {
      return;
    }
    final bool amharic = Localizations.localeOf(context).languageCode == 'am';
    await openAppSuccessPage(
      context,
      title: amharic ? 'ወደ ማውረጃዎች ተቀምጧል: $saved' : 'Saved to Downloads: $saved',
    );
  } on Object {
    if (!context.mounted) {
      return;
    }
    final bool amharic = Localizations.localeOf(context).languageCode == 'am';
    await showAppErrorAlert(
      context,
      amharic ? 'ፋይሉን ማስቀመጥ አልተቻለም።' : 'Could not save the file.',
    );
  }
}
