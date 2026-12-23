import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../grievances/data/grievance_files.dart';
import 'visit_widgets.dart';

const int _maxBytes = 10 * 1024 * 1024;
const int _fileLimit = 10;

/// One local file waiting to be posted as grievance evidence.
class _PendingFile {
  const _PendingFile({
    required this.name,
    required this.bytes,
    required this.sizeLabel,
  });

  final String name;
  final Uint8List bytes;
  final String sizeLabel;
}

typedef VisitEvidencePick =
    Future<({String name, List<int> bytes})?> Function();

/// Upload-evidence page opened from Visits.
class VisitUploadEvidencePage extends ConsumerStatefulWidget {
  const VisitUploadEvidencePage({super.key, this.pickDocument});

  /// Test hook. The live screen uses the system file picker.
  final VisitEvidencePick? pickDocument;

  @override
  ConsumerState<VisitUploadEvidencePage> createState() =>
      _VisitUploadEvidencePageState();
}

class _VisitUploadEvidencePageState
    extends ConsumerState<VisitUploadEvidencePage> {
  final TextEditingController _ticket = TextEditingController();
  final List<_PendingFile> _files = <_PendingFile>[];
  String? _foundId;
  List<DaGrievanceAttachment> _attachments = const <DaGrievanceAttachment>[];
  bool _searching = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _ticket.addListener(_onTicketChanged);
  }

  @override
  void dispose() {
    _ticket
      ..removeListener(_onTicketChanged)
      ..dispose();
    super.dispose();
  }

  void _onTicketChanged() {
    final String? foundId = _foundId;
    if (foundId != null && _ticket.text.trim() != foundId) {
      setState(() {
        _foundId = null;
        _attachments = const <DaGrievanceAttachment>[];
      });
    } else {
      setState(() {});
    }
  }

  bool get _canSearch =>
      !_searching && !_submitting && _ticket.text.trim().isNotEmpty;

  bool get _canSubmit =>
      !_searching && !_submitting && _foundId != null && _files.isNotEmpty;

  int get _room {
    final int room = _fileLimit - _files.length;
    return room < 0 ? 0 : room;
  }

  Future<void> _search() async {
    final String ticketId = _ticket.text.trim();
    if (ticketId.isEmpty || _searching) {
      return;
    }
    setState(() {
      _searching = true;
      _foundId = null;
      _attachments = const <DaGrievanceAttachment>[];
    });
    try {
      if (!await _ready()) {
        return;
      }
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final ApiResult ticket = await api.grievance(ticketId);
      if (!mounted) {
        return;
      }
      if (!ticket.ok) {
        await _fail(ticket.message);
        return;
      }
      final String? foundId = _ticketIdFromResponse(ticket.json, ticketId);
      if (foundId == null) {
        await _fail(ticket.message);
        return;
      }
      final ApiResult listed = await api.grievanceAttachments(foundId);
      if (!mounted) {
        return;
      }
      if (!listed.ok) {
        await _fail(listed.message);
        return;
      }
      setState(() {
        _foundId = foundId;
        _attachments = grievanceAttachmentsFromResponse(listed.json);
      });
    } on Object {
      if (mounted) {
        await _fail(null);
      }
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _pick() async {
    if (_foundId == null || _files.length >= _fileLimit || _submitting) {
      return;
    }
    try {
      final ({String name, List<int> bytes})? picked =
          widget.pickDocument != null
          ? await widget.pickDocument!()
          : await _pickFromDevice();
      if (!mounted || picked == null || picked.name.trim().isEmpty) {
        return;
      }
      final Uint8List bytes = Uint8List.fromList(picked.bytes);
      final String? uploadName = grievanceUploadName(picked.name, bytes);
      if (uploadName == null || bytes.isEmpty) {
        await _fail(AppLocalizations.of(context).grievanceFileTypes);
        return;
      }
      if (bytes.length > _maxBytes) {
        await _fail(AppLocalizations.of(context).raiseAttachTooLarge);
        return;
      }
      setState(() {
        _files.add(
          _PendingFile(
            name: uploadName,
            bytes: bytes,
            sizeLabel: _sizeLabel(bytes.length),
          ),
        );
      });
    } on Object {
      return;
    }
  }

  Future<({String name, List<int> bytes})?> _pickFromDevice() async {
    final PlatformFile? file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: grievanceAttachmentExtensions.toList(),
    );
    if (file == null || file.name.trim().isEmpty) {
      return null;
    }
    return (name: file.name.trim(), bytes: await file.readAsBytes());
  }

  Future<void> _submit() async {
    final String? foundId = _foundId;
    if (foundId == null || _files.isEmpty || _submitting) {
      return;
    }
    setState(() => _submitting = true);
    try {
      if (!await _ready()) {
        return;
      }
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      for (final _PendingFile file in _files) {
        final ApiResult result = await api.uploadGrievanceAttachment(
          ticketId: foundId,
          fileName: file.name,
          bytes: file.bytes,
        );
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          await _fail(result.message ?? file.name);
          return;
        }
      }
      if (!mounted) {
        return;
      }
      final AppLocalizations l10n = AppLocalizations.of(context);
      final bool? done = await openAppSuccessPage<bool>(
        context,
        title: l10n.grievanceDocumentsUploaded,
        message: l10n.visitEvidenceDocumentsSaved(foundId),
      );
      if (!mounted || done != true) {
        return;
      }
      Navigator.of(context).pop();
    } on Object {
      if (mounted) {
        await _fail(null);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<bool> _ready() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return false;
    }
    if (account == null || account.token.isEmpty) {
      await _fail(AppLocalizations.of(context).somethingWentWrong);
      return false;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        await _fail(AppLocalizations.of(context).somethingWentWrong);
      }
      return false;
    }
    return mounted;
  }

  Future<void> _fail(String? message) async {
    if (!mounted) {
      return;
    }
    await showAppErrorAlert(
      context,
      message ?? AppLocalizations.of(context).somethingWentWrong,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? foundId = _foundId;
    final String subtitle = foundId == null
        ? l10n.visitEvidenceSearchHint
        : l10n.grievanceUploadHint(foundId);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceUploadTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('visit-upload-evidence-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _Heading(subtitle: subtitle, ticketId: foundId),
                        const SizedBox(height: 12),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.homeCardBorder,
                        ),
                        const SizedBox(height: 14),
                        Text.rich(
                          TextSpan(
                            text: l10n.visitEvidenceId.toUpperCase(),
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
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                key: const Key('visit-evidence-id'),
                                controller: _ticket,
                                enabled: !_searching && !_submitting,
                                style: AppFieldStyle.textStyle(
                                  AppFieldStyle.hasText(_ticket.text),
                                  fontSize: 15,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  filled: true,
                                  fillColor: AppColors.surface,
                                  hintText: l10n.visitEvidenceIdHint,
                                  hintStyle: AppFieldStyle.textStyle(
                                    false,
                                    fontSize: 15,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.homeCardBorder,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.homeCardBorder,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.visitGreen,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                key: const Key('visit-evidence-search'),
                                onPressed: _canSearch ? _search : null,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.buttonFill,
                                  foregroundColor: AppColors.onFilled,
                                  disabledBackgroundColor:
                                      AppColors.disabledFill,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                  ),
                                  textStyle: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontFamilyFallback:
                                        AppTheme.fontFamilyFallback,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                child: Text(l10n.searchAction),
                              ),
                            ),
                          ],
                        ),
                        if (_searching) ...<Widget>[
                          const SizedBox(height: 16),
                          const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ],
                        if (foundId != null) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            key: const Key('visit-evidence-found'),
                            l10n.visitEvidenceFound(foundId),
                            style: AppText.listTitle.copyWith(
                              fontSize: 13,
                              color: AppColors.visitGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.visitEvidenceVerified,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              color: AppTone.muted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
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
                          label: l10n.grievanceUploadFile,
                          onTap: _pick,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.grievanceUploadRoom(_room),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        if (foundId != null) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            l10n.grievanceUploadAttach(foundId),
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppTone.ink,
                            ),
                          ),
                        ],
                        for (final DaGrievanceAttachment item in _attachments)
                          _ExistingAttachmentRow(item: item),
                        for (int index = 0; index < _files.length; index++)
                          _PendingRow(
                            file: _files[index],
                            removeLabel: l10n.grievanceRemove,
                            onRemove: _submitting
                                ? null
                                : () => setState(() => _files.removeAt(index)),
                          ),
                        const SizedBox(height: 16),
                        AppButton(
                          key: const Key('visit-evidence-submit'),
                          label: l10n.grievanceUpload,
                          onPressed: _canSubmit ? _submit : null,
                        ),
                        const SizedBox(height: AppButton.gap),
                        AppButton.secondary(
                          key: const Key('visit-evidence-cancel'),
                          label: l10n.cancel,
                          onPressed: _submitting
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
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.subtitle, this.ticketId});

  final String subtitle;
  final String? ticketId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle subtitleStyle = AppText.listSubtitle.copyWith(
      fontSize: 13,
      height: 1.3,
    );
    final String? ticket = ticketId;
    final int ticketAt = ticket == null ? -1 : subtitle.lastIndexOf(ticket);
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
              if (ticket == null || ticketAt < 0)
                Text(subtitle, style: subtitleStyle)
              else
                Text.rich(
                  TextSpan(
                    style: subtitleStyle,
                    children: <InlineSpan>[
                      TextSpan(text: subtitle.substring(0, ticketAt)),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: Text(ticket, style: subtitleStyle),
                      ),
                      if (ticketAt + ticket.length < subtitle.length)
                        TextSpan(
                          text: subtitle.substring(ticketAt + ticket.length),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenBackground,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        key: const Key('visit-evidence-pick'),
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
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
                label,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(
                  fontSize: 13,
                  color: AppColors.visitGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExistingAttachmentRow extends StatelessWidget {
  const _ExistingAttachmentRow({required this.item});

  final DaGrievanceAttachment item;

  @override
  Widget build(BuildContext context) {
    final String detail = <String>[
      if (item.sizeLabel.isNotEmpty) item.sizeLabel,
      if (item.scanStatus.isNotEmpty) item.scanStatus,
    ].join(' · ');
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
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                if (detail.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow({
    required this.file,
    required this.removeLabel,
    required this.onRemove,
  });

  final _PendingFile file;
  final String removeLabel;
  final VoidCallback? onRemove;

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
                  file.sizeLabel,
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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

String? _ticketIdFromResponse(Map<String, Object?>? json, String fallbackId) {
  final Object? data = json?['data'];
  if (data is! Map) {
    return null;
  }
  final Map<String, Object?> ticket = data.map(
    (Object? key, Object? value) => MapEntry<String, Object?>('$key', value),
  );
  final String ticketId =
      _text(ticket['ticket_number']) ??
      _text(ticket['ticket_id']) ??
      _text(ticket['name']) ??
      fallbackId;
  if (ticketId.isEmpty) {
    return null;
  }
  return ticketId;
}

String? _text(Object? value) {
  if (value == null) {
    return null;
  }
  final String text = '$value'.trim();
  if (text.isEmpty || text == 'null') {
    return null;
  }
  return text;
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
