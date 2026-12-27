import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'da_grievance_upload_result_page.dart';
import 'da_grievance_upload_success_page.dart';
import '../data/grievance_files.dart';
import 'grievance_evidence_file.dart';

const int _maxBytes = 10 * 1024 * 1024;

String _attachmentDetail(DaGrievanceAttachment item) {
  final String size = item.sizeLabel;
  final String scan = item.scanStatus;
  if (item.isReady || scan.isEmpty) {
    return size.isEmpty ? item.label : size;
  }
  if (size.isEmpty) {
    return scan;
  }
  return '$size · $scan';
}

/// Evidence picker opened from Upload on a grievance ticket.
class DaGrievanceUploadPage extends ConsumerStatefulWidget {
  const DaGrievanceUploadPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<DaGrievanceUploadPage> createState() =>
      _DaGrievanceUploadPageState();
}

class _DaGrievanceUploadPageState extends ConsumerState<DaGrievanceUploadPage> {
  final List<GrievanceEvidenceFile> _files = <GrievanceEvidenceFile>[];
  bool _live = false;
  bool _loading = true;
  bool _busy = false;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool get _canSubmit {
    if (_busy) {
      return false;
    }
    if (_live) {
      return _files.any(
        (GrievanceEvidenceFile file) =>
            file.attachmentId == null && file.bytes != null,
      );
    }
    return _files.isNotEmpty;
  }

  int get _room {
    final int pending = _files
        .where((GrievanceEvidenceFile file) => file.attachmentId == null)
        .length;
    final int room = grievanceEvidenceLimit - pending;
    return room < 0 ? 0 : room;
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .grievanceAttachments(widget.ticketId);
      if (!mounted) {
        return;
      }
      final List<GrievanceEvidenceFile> local = _files
          .where((GrievanceEvidenceFile file) => file.bytes != null)
          .toList();
      if (!result.ok) {
        setState(() {
          _live = true;
          _loading = false;
          _notice = result.message;
          _files
            ..clear()
            ..addAll(local);
        });
        return;
      }
      final List<DaGrievanceAttachment> remote =
          grievanceAttachmentsFromResponse(result.json);
      setState(() {
        _live = true;
        _loading = false;
        _notice = null;
        _files
          ..clear()
          ..addAll(
            remote.map(
              (DaGrievanceAttachment item) => GrievanceEvidenceFile(
                name: item.name,
                detail: _attachmentDetail(item),
                sizeLabel: item.sizeLabel,
                ready: true,
                attachmentId: item.id,
                label: item.label.isEmpty ? null : item.label,
              ),
            ),
          )
          ..addAll(local);
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _pick() async {
    if (_room == 0) {
      return;
    }
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: grievanceAttachmentExtensions.toList(),
      );
      if (!mounted || file == null || file.name.trim().isEmpty) {
        return;
      }
      final Uint8List data = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      final String? uploadName = grievanceUploadName(file.name, data);
      if (uploadName == null) {
        debugPrint('Grievance attachment skipped (type): ${file.name}');
        setState(
          () => _notice = AppLocalizations.of(context).grievanceFileTypes,
        );
        return;
      }
      if (_files.any(
        (GrievanceEvidenceFile existing) =>
            existing.name == uploadName && listEquals(existing.bytes, data),
      )) {
        return;
      }
      debugPrint(
        'Grievance attachment added: $uploadName (${data.length} bytes)',
      );
      final bool ready = data.isNotEmpty && data.length <= _maxBytes;
      setState(() {
        _files.add(
          GrievanceEvidenceFile(
            name: uploadName,
            detail: _sizeLabel(data.length),
            sizeLabel: _sizeLabel(data.length),
            ready: ready,
            bytes: data,
            label: uploadName,
          ),
        );
      });
    } on Object catch (error) {
      debugPrint('Grievance attachment pick failed: $error');
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) {
      return;
    }
    if (_live) {
      await _uploadLive();
      return;
    }
    final bool failed = _files.any((GrievanceEvidenceFile file) => !file.ready);
    final bool? done = failed
        ? await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => DaGrievanceUploadResultPage(
                ticketId: widget.ticketId,
                files: List<GrievanceEvidenceFile>.of(_files),
              ),
            ),
          )
        : await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) =>
                  DaGrievanceUploadSuccessPage(ticketId: widget.ticketId),
            ),
          );
    if (!mounted || done != true) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _uploadLive() async {
    setState(() => _busy = true);
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final List<GrievanceEvidenceFile> next = <GrievanceEvidenceFile>[];
    String? failure;
    for (final GrievanceEvidenceFile file in _files) {
      final Uint8List? bytes = file.bytes;
      if (file.attachmentId != null || bytes == null || !file.ready) {
        next.add(file);
        continue;
      }
      final ApiResult result = await api.uploadGrievanceAttachment(
        ticketId: widget.ticketId,
        fileName: file.name,
        bytes: bytes,
      );
      if (!mounted) {
        return;
      }
      if (result.ok) {
        final List<DaGrievanceAttachment> created =
            grievanceAttachmentsFromResponse(result.json);
        final DaGrievanceAttachment? saved = created.isEmpty
            ? null
            : created.first;
        next.add(
          GrievanceEvidenceFile(
            name: saved == null || saved.name.isEmpty ? file.name : saved.name,
            detail: saved == null ? file.detail : _attachmentDetail(saved),
            sizeLabel: saved == null || saved.sizeLabel.isEmpty
                ? file.sizeLabel
                : saved.sizeLabel,
            ready: true,
            attachmentId: saved?.id,
            label: file.label,
          ),
        );
      } else {
        failure ??= result.message;
        next.add(
          GrievanceEvidenceFile(
            name: file.name,
            detail: file.detail,
            sizeLabel: file.sizeLabel,
            ready: false,
            bytes: bytes,
            label: file.label,
          ),
        );
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _notice = failure;
      _files
        ..clear()
        ..addAll(next);
    });
    final bool failed = next.any((GrievanceEvidenceFile file) => !file.ready);
    final bool? done = failed
        ? await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => DaGrievanceUploadResultPage(
                ticketId: widget.ticketId,
                files: List<GrievanceEvidenceFile>.of(next),
                message: failure,
              ),
            ),
          )
        : await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) =>
                  DaGrievanceUploadSuccessPage(ticketId: widget.ticketId),
            ),
          );
    if (!mounted || done != true) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _view(GrievanceEvidenceFile file) async {
    final String? id = file.attachmentId;
    if (id == null || _busy) {
      return;
    }
    setState(() => _busy = true);
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .viewGrievanceAttachment(ticketId: widget.ticketId, attachmentId: id);
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    final Uint8List? bytes = result.bytes;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!result.ok || bytes == null || bytes.isEmpty) {
      final String message = result.message ?? '';
      setState(
        () => _notice = message.isEmpty ? l10n.grievanceOpenFailed : message,
      );
      return;
    }
    if (_isImage(file.name, result.contentType, bytes)) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              DaGrievanceAttachmentViewPage(name: file.name, bytes: bytes),
        ),
      );
      return;
    }
    if (grievanceFileIsPdf(file.name, result.contentType, bytes)) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => DaGrievancePdfPage(name: file.name, bytes: bytes),
        ),
      );
      return;
    }
    try {
      final Directory dir = await getTemporaryDirectory();
      final String safe = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final File saved = File('${dir.path}/$safe');
      await saved.writeAsBytes(bytes, flush: true);
      final bool opened = await launchUrl(
        Uri.file(saved.path),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        setState(() => _notice = l10n.grievanceOpenFailed);
      }
    } on Object {
      if (mounted) {
        setState(() => _notice = l10n.grievanceOpenFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int room = _room;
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
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _Heading(ticketId: widget.ticketId),
                        if (_notice != null && _notice!.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            _notice!,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppColors.priceDown,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.homeCardBorder,
                        ),
                        const SizedBox(height: 14),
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
                        Material(
                          color: AppColors.greenBackground,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          child: InkWell(
                            onTap: _pick,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              height: 118,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.file_upload_outlined,
                                    color: AppColors.visitGreen,
                                    size: 22,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.grievanceUploadFile,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                      color: AppColors.visitGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.grievanceUploadRoom(room < 0 ? 0 : room),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.grievanceUploadAttach(widget.ticketId),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_loading)
                          const ListShimmer(
                            key: Key('grievance-upload-shimmer'),
                            rows: 3,
                          )
                        else
                          for (int index = 0; index < _files.length; index++)
                            _FileRow(
                              file: _files[index],
                              removeLabel: l10n.grievanceRemove,
                              viewLabel: l10n.visitView,
                              onRemove: () =>
                                  setState(() => _files.removeAt(index)),
                              onView: _files[index].attachmentId == null
                                  ? null
                                  : () => _view(_files[index]),
                            ),
                        const SizedBox(height: 12),
                        AppButton(
                          label: l10n.grievanceUpload,
                          onPressed: _canSubmit ? _submit : null,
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

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.removeLabel,
    required this.viewLabel,
    required this.onRemove,
    this.onView,
  });

  final GrievanceEvidenceFile file;
  final String removeLabel;
  final String viewLabel;
  final VoidCallback onRemove;
  final VoidCallback? onView;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.description_outlined,
              color: AppColors.visitGreen,
              size: 22,
            ),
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
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  file.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              file.ready ? Icons.check_circle : Icons.access_time,
              color: file.ready
                  ? AppColors.visitGreen
                  : AppColors.warningAction,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          if (onView != null)
            GestureDetector(
              onTap: onView,
              behavior: HitTestBehavior.opaque,
              child: Text(
                viewLabel,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  color: AppColors.visitGreen,
                ),
              ),
            )
          else
            GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: Text(
                removeLabel,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  color: AppColors.priceDown,
                ),
              ),
            ),
        ],
      ),
    );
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

String _sizeLabel(int bytes) {
  if (bytes <= 0) {
    return '';
  }
  final double mb = bytes / (1024 * 1024);
  if (mb >= 0.1) {
    return '${mb.toStringAsFixed(1)} MB';
  }
  final double kb = bytes / 1024;
  if (kb >= 0.1) {
    return '${kb.toStringAsFixed(0)} KB';
  }
  return '$bytes B';
}
