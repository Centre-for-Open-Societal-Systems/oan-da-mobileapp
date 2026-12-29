import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../data/grievance_files.dart';
import 'da_grievance_upload_page.dart';
import 'da_grievance_upload_result_page.dart';
import 'grievance_evidence_file.dart';
import 'grievance_failure.dart';

/// Sends each document on its own and returns why it failed, or null for one
/// that the registry attached.
Future<Map<GrievanceEvidenceFile, String?>> sendGrievanceEvidence(
  WidgetRef ref,
  AppLocalizations l10n, {
  required String ticketId,
  required List<GrievanceEvidenceFile> files,
}) async {
  final LocalAccount? account = await ref.read(accountStoreProvider).read();
  final bool signedIn = account != null && account.token.isNotEmpty;
  final bool online = await ref.read(connectivityPortProvider).isOnline;
  final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
  final Map<GrievanceEvidenceFile, String?> reasons =
      <GrievanceEvidenceFile, String?>{};
  for (final GrievanceEvidenceFile file in files) {
    if (!signedIn || !online) {
      reasons[file] = signedIn
          ? l10n.grievanceNetworkError
          : l10n.grievanceSessionEnded;
      continue;
    }
    final ApiResult result = await api.uploadGrievanceAttachment(
      ticketId: ticketId,
      fileName: file.name,
      bytes: file.bytes,
    );
    reasons[file] = !result.ok
        ? grievanceFailure(l10n, result, l10n.grievanceSubmitFailed)
        : grievanceAttachmentsFromResponse(result.json).isEmpty
        ? l10n.grievanceNotAttached
        : null;
  }
  return reasons;
}

/// Document picker, chosen files, and Submit, shared by the grievance and the
/// Visits evidence pages. Without a [ticketId] nothing can be chosen yet.
class GrievanceEvidenceForm extends ConsumerStatefulWidget {
  const GrievanceEvidenceForm({
    super.key,
    required this.ticketId,
    this.onMissingTicket,
    this.onBusy,
  });

  final String? ticketId;

  /// Submit was tapped before a grievance was chosen.
  final VoidCallback? onMissingTicket;
  final ValueChanged<bool>? onBusy;

  @override
  ConsumerState<GrievanceEvidenceForm> createState() =>
      _GrievanceEvidenceFormState();
}

class _GrievanceEvidenceFormState extends ConsumerState<GrievanceEvidenceForm> {
  List<GrievanceEvidenceFile> _files = const <GrievanceEvidenceFile>[];
  List<DaGrievanceAttachment> _saved = const <DaGrievanceAttachment>[];
  List<String> _skipped = const <String>[];
  String _openError = '';
  bool _needsFile = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void didUpdateWidget(GrievanceEvidenceForm old) {
    super.didUpdateWidget(old);
    if (old.ticketId != widget.ticketId) {
      _saved = const <DaGrievanceAttachment>[];
      _loadSaved();
    }
  }

  int get _limit {
    final int limit = grievanceEvidenceLimit - _saved.length;
    return limit < 0 ? 0 : limit;
  }

  int get _room {
    final int room = _limit - _files.length;
    return room < 0 ? 0 : room;
  }

  /// Files already on the ticket count towards its limit. Without an answer
  /// the full limit applies, and the registry has the last word.
  Future<void> _loadSaved() async {
    final String? ticketId = widget.ticketId;
    if (ticketId == null || ticketId.isEmpty) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted ||
        account == null ||
        account.token.isEmpty ||
        !await ref.read(connectivityPortProvider).isOnline ||
        !mounted) {
      return;
    }
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .grievanceAttachments(ticketId);
    if (mounted && result.ok && ticketId == widget.ticketId) {
      setState(() => _saved = grievanceAttachmentsFromResponse(result.json));
    }
  }

  Future<void> _pick() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PlatformFile> picked;
    try {
      picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: grievanceEvidenceExtensions.toList(),
      );
    } on Object catch (error) {
      debugPrint('Grievance attachment pick failed: $error');
      return;
    }
    if (!mounted || picked.isEmpty) {
      return;
    }
    final List<GrievanceEvidenceFile> files = List<GrievanceEvidenceFile>.of(
      _files,
    );
    final List<String> skipped = <String>[];
    for (final PlatformFile file in picked) {
      try {
        String name = file.name.trim();
        Uint8List? bytes;
        if (grievanceFileExtension(name).isEmpty) {
          bytes = await file.readAsBytes();
          name = grievanceUploadName(name, bytes) ?? name;
        }
        final int size =
            bytes?.length ??
            await file.length() ??
            (bytes = await file.readAsBytes()).length;
        final String? refusal = grievanceEvidenceRefusal(
          l10n,
          name: name,
          size: size,
          extension: grievanceFileExtension(name),
          selected: files,
          limit: _limit,
        );
        if (refusal != null) {
          skipped.add(refusal);
          continue;
        }
        files.add(
          GrievanceEvidenceFile(
            name: name,
            bytes: bytes ?? await file.readAsBytes(),
          ),
        );
      } on Object catch (error) {
        debugPrint('Grievance attachment read failed: $error');
        skipped.add('${file.name}: ${l10n.grievanceOpenFailed}');
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _needsFile = _needsFile && files.length == _files.length;
      _files = files;
      _skipped = skipped;
    });
  }

  void _setBusy(bool busy) {
    setState(() => _busy = busy);
    widget.onBusy?.call(busy);
  }

  Future<void> _submit() async {
    final String? ticketId = widget.ticketId;
    if (ticketId == null || ticketId.isEmpty) {
      widget.onMissingTicket?.call();
      return;
    }
    if (_files.isEmpty) {
      setState(() => _needsFile = true);
      return;
    }
    _setBusy(true);
    final List<GrievanceEvidenceFile> files = _files;
    final Map<GrievanceEvidenceFile, String?> reasons =
        await sendGrievanceEvidence(
          ref,
          AppLocalizations.of(context),
          ticketId: ticketId,
          files: files,
        );
    if (!mounted) {
      return;
    }
    _setBusy(false);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DaGrievanceUploadResultPage(
          ticketId: ticketId,
          files: files,
          reasons: reasons,
        ),
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _view(DaGrievanceAttachment file) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    _setBusy(true);
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .viewGrievanceAttachment(
          ticketId: widget.ticketId ?? '',
          attachmentId: file.id,
        );
    if (!mounted) {
      return;
    }
    _setBusy(false);
    final Uint8List? bytes = result.bytes;
    final String error;
    if (!result.ok || bytes == null || bytes.isEmpty) {
      error = grievanceFailure(l10n, result, l10n.grievanceOpenFailed);
    } else {
      error =
          await openGrievanceFile(
            context,
            name: file.name,
            contentType: result.contentType,
            bytes: bytes,
          )
          ? ''
          : l10n.grievanceOpenFailed;
    }
    if (mounted) {
      setState(() => _openError = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String ticketId = widget.ticketId ?? '';
    final bool full = _room == 0;
    final TextStyle section = AppText.listTitle.copyWith(fontSize: 14);
    final TextStyle problem = AppText.listSubtitle.copyWith(
      fontSize: 13,
      height: 1.35,
      color: AppColors.priceDown,
    );
    return PopScope(
      canPop: !_busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text.rich(
            TextSpan(
              text: l10n.grievanceEvidenceDocuments.toUpperCase(),
              style: AppText.listSubtitle.copyWith(
                fontSize: 12,
                letterSpacing: 0.3,
              ),
              children: const <InlineSpan>[
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.priceDown),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _DropZone(
            label: full
                ? l10n.grievanceUploadLimitReached
                : ticketId.isEmpty
                ? l10n.grievanceUploadPickFirst
                : l10n.grievanceUploadPick,
            hint: l10n.grievanceUploadRule,
            onTap: full || ticketId.isEmpty || _busy ? null : _pick,
          ),
          if (_needsFile) ...<Widget>[
            const SizedBox(height: 8),
            Text(l10n.grievanceSelectOne, style: problem),
          ],
          for (final String reason in _skipped) ...<Widget>[
            const SizedBox(height: 6),
            Text(reason, style: problem),
          ],
          if (_files.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              l10n.grievanceSelectedDocuments(_files.length, _limit),
              style: section,
            ),
            for (final GrievanceEvidenceFile file in _files)
              _FileRow(
                name: file.name,
                detail: l10n.grievanceReadyToSubmit(
                  grievanceEvidenceSize(file.size),
                ),
                action: l10n.grievanceRemove,
                actionColor: AppColors.priceDown,
                onAction: _busy
                    ? null
                    : () => setState(() {
                        _files = <GrievanceEvidenceFile>[
                          for (final GrievanceEvidenceFile other in _files)
                            if (other != file) other,
                        ];
                        _skipped = const <String>[];
                      }),
              ),
          ],
          const SizedBox(height: 14),
          Text(
            <String>[
              if (_saved.isNotEmpty) l10n.grievanceUploadHas(_saved.length),
              full
                  ? l10n.grievanceUploadAtLimit
                  : l10n.grievanceUploadCanAdd(_room),
              l10n.grievanceUploadMaxSize,
            ].join(' '),
            key: const Key('grievance-evidence-room'),
            style: AppText.listSubtitle.copyWith(
              fontSize: 13,
              height: 1.35,
              color: AppTone.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ticketId.isEmpty
                ? l10n.grievanceUploadAttachLater
                : l10n.grievanceUploadAttach(ticketId),
            style: AppText.listSubtitle.copyWith(
              fontSize: 13,
              height: 1.35,
              color: AppTone.ink,
            ),
          ),
          if (_saved.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(l10n.grievanceSavedDocuments, style: section),
            for (final DaGrievanceAttachment file in _saved)
              _FileRow(
                name: file.name,
                detail: <String>[
                  if (file.sizeLabel.isNotEmpty) file.sizeLabel,
                  file.isReady
                      ? l10n.grievanceReady
                      : file.isInfected
                      ? l10n.grievanceScanBlocked
                      : l10n.grievanceScanning,
                ].join(' · '),
                action: file.isReady ? l10n.visitView : null,
                actionColor: AppColors.visitGreen,
                onAction: _busy ? null : () => _view(file),
              ),
            if (_openError.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(_openError, style: problem),
            ],
          ],
          const SizedBox(height: 18),
          AppButton(
            key: const Key('grievance-evidence-submit'),
            label: _files.isEmpty
                ? l10n.submit
                : '${l10n.submit} (${_files.length})',
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: AppButton.gap),
          AppButton.secondary(
            key: const Key('grievance-evidence-cancel'),
            label: l10n.cancel,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Icon, title, and one line under it, closed by a divider.
class GrievanceEvidenceHeading extends StatelessWidget {
  const GrievanceEvidenceHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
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
                  Text(title, style: AppText.listTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, thickness: 1, color: AppColors.homeCardBorder),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = onTap == null ? AppTone.muted : AppColors.visitGreen;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: onTap == null
            ? AppColors.disabledFill
            : AppColors.greenBackground,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: InkWell(
          key: const Key('grievance-evidence-pick'),
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
            child: Column(
              children: <Widget>[
                Icon(Icons.file_upload_outlined, color: ink, size: 22),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.listTitle.copyWith(fontSize: 14, color: ink),
                ),
                const SizedBox(height: 4),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.name,
    required this.detail,
    required this.action,
    required this.actionColor,
    required this.onAction,
  });

  final String name;
  final String detail;

  /// Null for a file that can't be opened yet.
  final String? action;
  final Color actionColor;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final String? action = this.action;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: <Widget>[
          Icon(
            grievanceIsAudioFile(name)
                ? Icons.audiotrack_outlined
                : Icons.description_outlined,
            color: AppColors.visitGreen,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                side: BorderSide.none,
                foregroundColor: actionColor,
                minimumSize: const Size(48, 44),
              ),
              child: Text(action, semanticsLabel: '$action $name'),
            ),
        ],
      ),
    );
  }
}
