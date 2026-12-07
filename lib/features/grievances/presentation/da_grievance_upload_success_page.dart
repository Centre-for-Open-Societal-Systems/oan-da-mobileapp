import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';

/// Confirmation after grievance evidence is saved.
class DaGrievanceUploadSuccessPage extends StatelessWidget {
  const DaGrievanceUploadSuccessPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: <Widget>[
              const Spacer(),
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTone.card,
                  border: Border.all(color: AppColors.homeCardBorder),
                ),
                child: const SizedBox(
                  width: 84,
                  height: 84,
                  child: Icon(
                    Icons.check,
                    color: AppColors.visitGreen,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.grievanceDocumentsUploaded,
                textAlign: TextAlign.center,
                style: AppText.listTitle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.grievanceDocumentsUploadedBody(ticketId),
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(
                  fontSize: 14,
                  height: 1.4,
                  color: AppTone.ink,
                ),
              ),
              const Spacer(),
              AppButton(
                label: l10n.cropSubmitDone,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
