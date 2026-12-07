import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'da_grievance_upload_success_page.dart';
import 'grievance_evidence_file.dart';

const Color _failedFill = Color(0xFFFEF2F2);

/// Submission outcome for the files chosen on [DaGrievanceUploadPage].
class DaGrievanceUploadResultPage extends ConsumerWidget {
  const DaGrievanceUploadResultPage({
    super.key,
    required this.ticketId,
    required this.files,
    this.message,
  });

  final String ticketId;
  final List<GrievanceEvidenceFile> files;
  final String? message;

  Future<void> _retry(BuildContext context, WidgetRef ref) async {
    final List<GrievanceEvidenceFile> pending = files
        .where(
          (GrievanceEvidenceFile file) =>
              !file.ready && file.bytes != null && file.bytes!.isNotEmpty,
        )
        .toList();
    if (pending.isNotEmpty) {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      for (final GrievanceEvidenceFile file in pending) {
        final ApiResult result = await api.uploadGrievanceAttachment(
          ticketId: ticketId,
          fileName: file.name,
          bytes: file.bytes!,
        );
        if (!context.mounted) {
          return;
        }
        if (!result.ok) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(result.message ?? file.name)));
          return;
        }
      }
    }
    if (!context.mounted) {
      return;
    }
    final bool? done = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DaGrievanceUploadSuccessPage(ticketId: ticketId),
      ),
    );
    if (!context.mounted || done != true) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int saved = files
        .where((GrievanceEvidenceFile file) => file.ready)
        .length;
    final int failed = files.length - saved;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceUploadResult, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('grievance-upload-result-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _Heading(ticketId: ticketId),
                        const SizedBox(height: 12),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.homeCardBorder,
                        ),
                        const SizedBox(height: 14),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppTone.card,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                            border: Border.all(color: AppColors.homeCardBorder),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (message != null &&
                                    message!.isNotEmpty) ...<Widget>[
                                  Text(
                                    message!,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                      height: 1.35,
                                      color: AppColors.priceDown,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                ],
                                Text(
                                  l10n.grievanceUploadSaved(saved),
                                  style: AppText.listTitle.copyWith(
                                    fontSize: 14,
                                    color: AppColors.visitGreen,
                                  ),
                                ),
                                if (failed > 0) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.grievanceUploadFailedLine(failed),
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                      height: 1.35,
                                      color: AppColors.priceDown,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.grievanceSubmissionResults(files.length),
                          style: AppText.listTitle.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        for (final GrievanceEvidenceFile file
                            in files) ...<Widget>[
                          _ResultRow(file: file),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          l10n.grievanceRetryNote(saved),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppButton(
                          label: l10n.grievanceRetryFailed(failed),
                          onPressed: failed == 0
                              ? null
                              : () => _retry(context, ref),
                        ),
                        const SizedBox(height: 12),
                        AppButton.secondary(
                          label: l10n.cancel,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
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

class _Heading extends StatelessWidget {
  const _Heading({required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Icons.file_upload_outlined,
            color: AppColors.visitGreen,
            size: 22,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.grievanceUploadTitle,
                style: AppText.listTitle.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.grievanceUploadHint(ticketId),
                style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.file});

  final GrievanceEvidenceFile file;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ok = file.ready;
    final Color ink = ok ? AppColors.visitGreen : AppColors.priceDown;
    final String status = ok
        ? l10n.grievanceSubmittedOk
        : l10n.grievanceSubmitFailed;
    final String mark = ok
        ? l10n.grievanceStatusSubmitted
        : l10n.grievanceStatusFailed;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ok ? AppColors.greenBackground : _failedFill,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: ok ? null : Border.all(color: AppColors.priceDown),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppTone.card,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(Icons.description_outlined, color: ink, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    file.sizeLabel.isEmpty
                        ? status
                        : '${file.sizeLabel} · $status',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 12,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              mark,
              style: AppText.listTitle.copyWith(fontSize: 13, color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
