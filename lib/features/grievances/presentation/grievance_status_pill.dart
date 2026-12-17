import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_pill.dart';
import '../data/grievance_catalog.dart';

class GrievanceStatusPill extends StatelessWidget {
  const GrievanceStatusPill({super.key, required this.statusId});

  final String statusId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool warning = statusId == 'submitted';
    final bool solid = statusId == 'inProgress';
    return StatusPill(
      label: grievanceStatusLabel(l10n, statusId),
      background: warning
          ? AppColors.warningFill
          : solid
          ? AppColors.buttonFill
          : AppColors.greenBackground,
      foreground: warning
          ? AppColors.warningText
          : solid
          ? AppColors.onFilled
          : AppColors.toggleOnEnd,
    );
  }
}
