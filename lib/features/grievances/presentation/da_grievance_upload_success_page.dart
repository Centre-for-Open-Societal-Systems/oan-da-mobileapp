import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_success_page.dart';

/// Confirmation after grievance evidence is saved.
class DaGrievanceUploadSuccessPage extends StatelessWidget {
  const DaGrievanceUploadSuccessPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSuccessPage(
      title: l10n.grievanceDocumentsUploaded,
      message: l10n.grievanceDocumentsUploadedBody(ticketId),
    );
  }
}
