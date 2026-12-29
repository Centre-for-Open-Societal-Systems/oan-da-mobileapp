import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../visits/presentation/visit_widgets.dart';
import '../data/grievance_files.dart';
import 'grievance_evidence_file.dart';
import 'grievance_evidence_form.dart';

const Color _failedFill = Color(0xFFFEF2F2);

/// Outcome of every document sent from an evidence form. A retry resends only
/// the failed ones and updates the page.
class DaGrievanceUploadResultPage extends ConsumerStatefulWidget {
  const DaGrievanceUploadResultPage({
    super.key,
    required this.ticketId,
    required this.files,
    required this.reasons,
  });

  final String ticketId;
  final List<GrievanceEvidenceFile> files;

  /// Why each file failed, null for one that was attached.
  final Map<GrievanceEvidenceFile, String?> reasons;

  @override
  ConsumerState<DaGrievanceUploadResultPage> createState() =>
      _DaGrievanceUploadResultPageState();
}

class _DaGrievanceUploadResultPageState
    extends ConsumerState<DaGrievanceUploadResultPage> {
  late final Map<GrievanceEvidenceFile, String?> _reasons =
      <GrievanceEvidenceFile, String?>{...widget.reasons};
  bool _busy = false;

  List<GrievanceEvidenceFile> get _failed => <GrievanceEvidenceFile>[
    for (final GrievanceEvidenceFile file in widget.files)
      if (_reasons[file] != null) file,
  ];

  Future<void> _retry() async {
    setState(() => _busy = true);
    final Map<GrievanceEvidenceFile, String?> reasons =
        await sendGrievanceEvidence(
          ref,
          AppLocalizations.of(context),
          ticketId: widget.ticketId,
          files: _failed,
        );
    if (mounted) {
      setState(() {
        _busy = false;
        _reasons.addAll(reasons);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int total = widget.files.length;
    final int failed = _failed.length;
    final int uploaded = total - failed;
    final TextStyle note = AppText.listSubtitle.copyWith(
      fontSize: 13,
      height: 1.35,
      color: AppTone.ink,
    );
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(
              title: l10n.grievanceUploadTitle,
              showReadScreen: false,
            ),
            Expanded(
              child: ListView(
                key: const Key('grievance-upload-result-list'),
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
                            title: l10n.visitEvidenceResultTitle,
                            subtitle: l10n.visitEvidenceResultReview(
                              total,
                              widget.ticketId,
                            ),
                          ),
                          Semantics(
                            liveRegion: true,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppTone.card,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(12),
                                ),
                                border: Border.all(
                                  color: AppColors.homeCardBorder,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 4,
                                  children: <Widget>[
                                    if (uploaded > 0)
                                      Text(
                                        l10n.visitEvidenceUploadedCount(
                                          uploaded,
                                        ),
                                        style: AppText.listTitle.copyWith(
                                          fontSize: 14.5,
                                          color: AppColors.visitGreen,
                                        ),
                                      ),
                                    if (failed > 0)
                                      Text(
                                        l10n.grievanceFailedCount(failed),
                                        style: note.copyWith(
                                          color: AppColors.priceDown,
                                        ),
                                      ),
                                    if (uploaded > 0)
                                      Text(
                                        failed == 0
                                            ? l10n.visitEvidenceAllAttached
                                            : l10n.grievanceEachScanned,
                                        style: note,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.visitEvidenceSubmissionResults(total),
                            style: AppText.listTitle.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 10),
                          for (final GrievanceEvidenceFile file
                              in widget.files) ...<Widget>[
                            _ResultRow(file: file, reason: _reasons[file]),
                            const SizedBox(height: 8),
                          ],
                          if (failed > 0 && uploaded > 0) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              '${l10n.grievanceRetrySaved(uploaded)} '
                              '${l10n.grievanceRetryOnly(failed)}',
                              style: note,
                            ),
                          ],
                          const SizedBox(height: 14),
                          if (failed > 0) ...<Widget>[
                            AppButton(
                              key: const Key('grievance-evidence-retry'),
                              label: l10n.grievanceRetryFailed(failed),
                              onPressed: _busy ? null : _retry,
                            ),
                            const SizedBox(height: AppButton.gap),
                          ],
                          AppButton.secondary(
                            key: const Key('grievance-evidence-close'),
                            label: l10n.close,
                            onPressed: _busy
                                ? null
                                : () => Navigator.of(context).pop(),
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
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.file, required this.reason});

  final GrievanceEvidenceFile file;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? reason = this.reason;
    final bool ok = reason == null;
    final Color ink = ok ? AppColors.visitGreen : AppColors.priceDown;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ok ? AppColors.greenBackground : _failedFill,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: ok ? null : Border.all(color: AppColors.priceDown),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Icon(
              grievanceIsAudioFile(file.name)
                  ? Icons.audiotrack_outlined
                  : Icons.description_outlined,
              color: ink,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${grievanceEvidenceSize(file.size)} · '
                    '${reason ?? l10n.visitEvidenceScanning}',
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 12,
                      height: 1.35,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              ok ? l10n.visitEvidenceUploaded : l10n.grievanceStatusFailed,
              style: AppText.listTitle.copyWith(fontSize: 13, color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
