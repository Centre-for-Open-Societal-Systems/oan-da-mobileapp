import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'da_grievance_upload_page.dart';
import 'grievance_evidence_file.dart';

const Color _noteBlue = Color(0xFF1D4ED8);
const Color _noteFill = Color(0xFFDBEAFE);

/// Ticket timeline opened from View on a queue row.
///
/// A signed-in online session loads the ticket and its timeline. The sample
/// row keeps the design timeline because that ticket has no id to request.
class DaGrievanceDetailPage extends ConsumerStatefulWidget {
  const DaGrievanceDetailPage({super.key, this.ticket});

  final DaGrievanceTicket? ticket;

  @override
  ConsumerState<DaGrievanceDetailPage> createState() =>
      _DaGrievanceDetailPageState();
}

class _DaGrievanceDetailPageState extends ConsumerState<DaGrievanceDetailPage> {
  DaGrievanceDetail? _detail;
  List<DaGrievanceEvent>? _timeline;
  List<DaGrievanceAttachment> _attachments = const <DaGrievanceAttachment>[];
  final Map<String, Uint8List> _fileBytes = <String, Uint8List>{};
  final Map<String, String> _fileTypes = <String, String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final DaGrievanceTicket? ticket = widget.ticket;
    if (ticket == null || ticket.ticketId.isEmpty) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    try {
      final ApiResult result = await api.grievance(ticket.ticketId);
      if (!mounted) {
        return;
      }
      if (result.ok) {
        final DaGrievanceDetail? detail = grievanceDetailFromResponse(
          result.json,
        );
        if (detail != null) {
          setState(() {
            _detail = detail;
            if (detail.timeline.isNotEmpty) {
              _timeline = detail.timeline;
            }
            if (_attachments.isEmpty && detail.attachments.isNotEmpty) {
              _attachments = detail.attachments;
            }
          });
        }
      }
    } on Object {
      // List fields stay until a detail body arrives.
    }
    try {
      final ApiResult result = await api.grievanceAttachments(ticket.ticketId);
      if (!mounted || !result.ok) {
        // The files on the ticket body stay when the list is unavailable.
      } else {
        final List<DaGrievanceAttachment> files =
            grievanceAttachmentsFromResponse(result.json);
        if (files.isNotEmpty && mounted) {
          setState(() => _attachments = files);
        }
      }
    } on Object {
      // The files on the ticket body stay when the list is unavailable.
    }
    try {
      final ApiResult result = await api.grievanceTimeline(ticket.ticketId);
      if (!mounted || !result.ok) {
        return;
      }
      final List<DaGrievanceEvent> events = grievanceTimelineFromResponse(
        result.json,
      );
      if (events.isEmpty) {
        return;
      }
      setState(() => _timeline = events);
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final DaGrievanceTicket? ticket = widget.ticket;
    if (ticket == null && _detail == null) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      return Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(
              title: l10n.grievanceViewDetails,
              showReadScreen: false,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: EmptyState(
                    icon: Icons.report_gmailerrorred_outlined,
                    title: l10n.grievanceQueueEmptyTitle,
                    message: l10n.grievanceQueueEmptyMessage,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _live(context, ticket);
  }

  Widget _live(BuildContext context, DaGrievanceTicket? ticket) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DaGrievanceDetail? detail = _detail;
    final List<DaGrievanceEvent> events =
        _timeline ?? detail?.timeline ?? const <DaGrievanceEvent>[];
    final String title = _first(<String>[
      detail?.subject ?? '',
      ticket?.subject ?? '',
      detail?.ticketId ?? '',
      ticket?.ticketId ?? '',
    ]);
    final String submitted = _submitted(detail, ticket, events);
    final String by = _submittedBy(detail, ticket);
    final List<({String label, String value})> fields =
        <({String label, String value})>[
          (
            label: l10n.grievanceTicketId,
            value: detail?.ticketId ?? ticket?.ticketId ?? '',
          ),
          (label: l10n.grievanceSubmittedOn, value: submitted),
          (
            label: l10n.grievanceCategory,
            value: _first(<String>[
              detail?.category ?? '',
              ticket?.category ?? '',
            ]),
          ),
          (
            label: l10n.grievanceLocation,
            value: _first(<String>[
              detail?.location ?? '',
              ticket?.location ?? '',
            ]),
          ),
          (label: l10n.grievanceSubmittedBy, value: by),
          (label: l10n.grievanceSlaDue, value: detail?.slaDueLabel ?? ''),
          (
            label: l10n.grievanceStatusLabel,
            value: _first(<String>[detail?.status ?? '', ticket?.status ?? '']),
          ),
          (label: l10n.grievanceDuplicateOf, value: detail?.duplicateOf ?? ''),
        ].where((({String label, String value}) field) {
          return field.value.isNotEmpty;
        }).toList();
    final List<DaGrievanceAttachment> documents = _attachments
        .where((DaGrievanceAttachment file) => !file.isAudio)
        .toList();
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceViewDetails, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('grievance-detail-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _DetailCard(
                  title: title,
                  fields: fields,
                  notes: <Widget>[
                    for (int index = 0; index < events.length; index++)
                      _Note(
                        index: '${index + 1}',
                        actor: _actor(events[index], detail?.role ?? ''),
                        badge: _badge(l10n, events[index].action),
                        filled: index == 0,
                        body: events[index].detail,
                        time: _dateTimeLabel(events[index].timestamp),
                        last: index == events.length - 1,
                        extra: index == 0 ? _voicePlayers(l10n) : null,
                      ),
                    if (events.isEmpty) ?_voicePlayers(l10n),
                  ],
                ),
                if (documents.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  _EvidenceSection(
                    title: l10n.grievanceEvidenceCount(documents.length),
                    refreshLabel: l10n.grievanceRefresh,
                    onRefresh: _load,
                    files: documents,
                    openLabel: l10n.grievanceOpen,
                    downloadLabel: l10n.grievanceDownload,
                    readyLabel: l10n.grievanceReady,
                    onOpen: _view,
                    onDownload: _download,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget? _voicePlayers(AppLocalizations l10n) {
    final List<DaGrievanceAttachment> clips = _attachments
        .where((DaGrievanceAttachment file) => file.isAudio)
        .toList();
    if (clips.isEmpty) {
      return null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final DaGrievanceAttachment file in clips) ...<Widget>[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.mic_none,
                  size: 22,
                  color: AppColors.visitGreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.grievanceVoiceTitle,
                      style: AppText.listTitle.copyWith(fontSize: 16),
                    ),
                    Text(
                      l10n.grievanceVoiceHint,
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
          const SizedBox(height: 10),
          _VoicePlayer(fileName: file.name, load: () => _bytes(file)),
        ],
      ],
    );
  }

  String _ticketId() {
    return _detail?.ticketId ?? widget.ticket?.ticketId ?? '';
  }

  Future<Uint8List?> _bytes(DaGrievanceAttachment file) async {
    final Uint8List? cached = _fileBytes[file.id];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }
    final String ticketId = _ticketId();
    if (ticketId.isEmpty || file.id.isEmpty) {
      return null;
    }
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .viewGrievanceAttachment(ticketId: ticketId, attachmentId: file.id);
    final Uint8List? bytes = result.bytes;
    if (!result.ok || bytes == null || bytes.isEmpty) {
      return null;
    }
    _fileBytes[file.id] = bytes;
    final String type = result.contentType ?? '';
    if (type.isNotEmpty) {
      _fileTypes[file.id] = type;
    }
    return bytes;
  }

  Future<void> _download(DaGrievanceAttachment file) async {
    final Uint8List? bytes = await _bytes(file);
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (bytes == null) {
      await showAppErrorAlert(context, l10n.grievanceSaveFailed);
      return;
    }
    try {
      final String name = await _saveDownload(file.name, bytes);
      if (mounted) {
        await openAppSuccessPage(context, title: l10n.grievanceSavedFile(name));
      }
    } on Object {
      if (mounted) {
        await showAppErrorAlert(context, l10n.grievanceSaveFailed);
      }
    }
  }

  Future<void> _notice(String message) {
    return showAppErrorAlert(context, message);
  }

  Future<void> _view(DaGrievanceAttachment file) async {
    final String ticketId = _ticketId();
    if (ticketId.isEmpty || file.id.isEmpty) {
      return;
    }
    final Uint8List? bytes = await _bytes(file);
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (bytes == null) {
      await _notice(l10n.grievanceOpenFailed);
      return;
    }
    final String type = _fileTypes[file.id] ?? file.mimeType;
    if (_detailFileIsImage(file.name, type, bytes)) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              DaGrievanceAttachmentViewPage(name: file.name, bytes: bytes),
        ),
      );
      return;
    }
    if (grievanceFileIsPdf(file.name, type, bytes)) {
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
        await _notice(l10n.grievanceOpenFailed);
      }
    } on Object {
      if (mounted) {
        await _notice(l10n.grievanceOpenFailed);
      }
    }
  }
}

Widget _sample(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return Scaffold(
    backgroundColor: pageBackground(context),
    body: Column(
      children: <Widget>[
        LightAppBar(title: l10n.grievanceViewDetails, showReadScreen: false),
        Expanded(
          child: ListView(
            key: const Key('grievance-detail-list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              _DetailCard(
                title: l10n.grievanceLoanTitle,
                fields: <({String label, String value})>[
                  (label: l10n.grievanceTicketId, value: l10n.grievanceMark),
                  (label: l10n.grievanceSubmittedOn, value: l10n.grievanceMark),
                  (label: l10n.grievanceCategory, value: l10n.grievanceMark),
                  (label: l10n.grievanceLocation, value: l10n.grievanceMark),
                  (label: l10n.grievanceSubmittedBy, value: l10n.grievanceMark),
                  (label: l10n.grievanceSlaDue, value: l10n.grievanceMark),
                  (label: l10n.grievanceStatusLabel, value: l10n.grievanceMark),
                ],
                notes: <Widget>[
                  _Note(
                    index: '1',
                    actor: l10n.grievanceActorFarmer,
                    badge: l10n.grievanceBadgeSubmitted,
                    filled: true,
                    body: l10n.grievanceNoteHigh,
                  ),
                  _Note(
                    index: '2',
                    actor: l10n.grievanceActorAdmin,
                    badge: l10n.grievanceBadgeEscalation,
                    body: l10n.grievanceNoteEscalated,
                  ),
                  _Note(
                    index: '3',
                    actor: l10n.grievanceActorAlmaz,
                    badge: l10n.grievanceBadgePartial,
                    body: l10n.grievanceNoteAction,
                  ),
                  _Note(
                    index: '4',
                    actor: l10n.grievanceActorAlmaz,
                    badge: l10n.grievanceBadgeNote,
                    body: l10n.grievanceNoteLower,
                    last: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

String _first(List<String> values) {
  for (final String value in values) {
    if (value.isNotEmpty) {
      return value;
    }
  }
  return '';
}

String _submitted(
  DaGrievanceDetail? detail,
  DaGrievanceTicket? ticket,
  List<DaGrievanceEvent> events,
) {
  if (detail != null && detail.submittedAt.isNotEmpty) {
    return detail.submittedLabel;
  }
  for (final DaGrievanceEvent event in events) {
    if (event.timestamp.isNotEmpty) {
      return grievanceDateLabel(event.timestamp);
    }
  }
  return ticket?.submittedLabel ?? '';
}

String _submittedBy(DaGrievanceDetail? detail, DaGrievanceTicket? ticket) {
  final String name = _first(<String>[
    detail?.complainant ?? '',
    ticket?.complainant ?? '',
  ]);
  final String role = detail?.role ?? '';
  if (name.isEmpty) {
    return '';
  }
  if (role.isEmpty) {
    return name;
  }
  return '$name ($role)';
}

String _actor(DaGrievanceEvent event, String role) {
  if (role.isEmpty || event.action.toLowerCase() != 'submission') {
    return event.actor;
  }
  if (event.actor.isEmpty || event.actor.contains(role)) {
    return event.actor;
  }
  return '${event.actor} ($role)';
}

String _badge(AppLocalizations l10n, String action) {
  return switch (action.toLowerCase()) {
    'submission' || 'submitted' => l10n.grievanceBadgeSubmitted,
    'escalation' => l10n.grievanceBadgeEscalation,
    _ => action,
  };
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.fields,
    required this.notes,
  });

  final String title;
  final List<({String label, String value})> fields;
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Text(title, style: AppText.listTitle.copyWith(fontSize: 16)),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.homeCardBorder,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.isDark
                        ? const Color(0xFF1C2433)
                        : AppColors.screenBackground,
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (int index = 0; index < fields.length; index++)
                        _Field(
                          label: fields[index].label,
                          value: fields[index].value,
                          last: index == fields.length - 1,
                        ),
                    ],
                  ),
                ),
                if (notes.isNotEmpty) const SizedBox(height: 12),
                ...notes,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EvidenceSection extends StatelessWidget {
  const _EvidenceSection({
    required this.title,
    required this.refreshLabel,
    required this.onRefresh,
    required this.files,
    required this.openLabel,
    required this.downloadLabel,
    required this.readyLabel,
    required this.onOpen,
    required this.onDownload,
  });

  final String title;
  final String refreshLabel;
  final VoidCallback onRefresh;
  final List<DaGrievanceAttachment> files;
  final String openLabel;
  final String downloadLabel;
  final String readyLabel;
  final void Function(DaGrievanceAttachment file) onOpen;
  final void Function(DaGrievanceAttachment file) onDownload;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: AppText.listTitle.copyWith(fontSize: 18),
              ),
            ),
            OutlinedButton(
              key: const Key('grievance-evidence-refresh'),
              onPressed: onRefresh,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.visitGreen,
                foregroundColor: AppColors.onFilled,
                side: const BorderSide(color: AppColors.visitGreen),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              child: Text(refreshLabel),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final DaGrievanceAttachment file in files) ...<Widget>[
          _EvidenceRow(
            file: file,
            openLabel: openLabel,
            downloadLabel: downloadLabel,
            readyLabel: readyLabel,
            onOpen: () => onOpen(file),
            onDownload: () => onDownload(file),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    required this.file,
    required this.openLabel,
    required this.downloadLabel,
    required this.readyLabel,
    required this.onOpen,
    required this.onDownload,
  });

  final DaGrievanceAttachment file;
  final String openLabel;
  final String downloadLabel;
  final String readyLabel;
  final VoidCallback onOpen;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final String when = _dateTimeLabel(file.createdAt);
    final String meta = <String>[
      file.sizeLabel,
      when,
    ].where((String part) => part.isNotEmpty).join(' · ');
    final String status = file.isReady ? readyLabel : file.scanStatus;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.homeCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Row(
          children: <Widget>[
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
                  if (meta.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            if (status.isNotEmpty) ...<Widget>[
              const SizedBox(width: 8),
              _Pill(
                label: status,
                fill: AppColors.greenBackground,
                ink: AppColors.visitGreen,
                border: AppColors.visitGreen,
              ),
            ],
            const SizedBox(width: 8),
            _Pill(
              label: openLabel,
              fill: AppColors.visitGreen,
              ink: AppColors.onFilled,
              border: AppColors.visitGreen,
              onTap: onOpen,
            ),
            const SizedBox(width: 8),
            _Pill(
              label: downloadLabel,
              fill: AppColors.surface,
              ink: AppTone.ink,
              border: AppColors.homeCardBorder,
              onTap: onDownload,
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.fill,
    required this.ink,
    required this.border,
    this.onTap,
  });

  final String label;
  final Color fill;
  final Color ink;
  final Color border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          border: Border.all(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: AppText.listTitle.copyWith(fontSize: 13, color: ink),
          ),
        ),
      ),
    );
  }
}

class _PlayerButton extends StatelessWidget {
  const _PlayerButton({
    required this.onTap,
    required this.icon,
    this.size = 26,
  });

  final VoidCallback onTap;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, color: AppColors.visitGreen, size: size),
      ),
    );
  }
}

class _VoicePlayer extends StatefulWidget {
  const _VoicePlayer({required this.fileName, required this.load});

  final String fileName;
  final Future<Uint8List?> Function() load;

  @override
  State<_VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<_VoicePlayer> {
  static AudioContext _playbackContext() {
    return AudioContext(
      iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
      android: const AudioContextAndroid(
        isSpeakerphoneOn: true,
        stayAwake: true,
        contentType: AndroidContentType.speech,
        usageType: AndroidUsageType.media,
        audioFocus: AndroidAudioFocus.gain,
      ),
    );
  }

  AudioPlayer? _player;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _playing = false;
  bool _muted = false;
  bool _seeking = false;
  bool _watching = false;

  @override
  void dispose() {
    final AudioPlayer? player = _player;
    _player = null;
    if (player != null) {
      unawaited(player.dispose().then((_) {}, onError: (_, _) {}));
    }
    super.dispose();
  }

  void _watch(AudioPlayer player) {
    if (_watching) {
      return;
    }
    _watching = true;
    player.onDurationChanged.listen((Duration duration) {
      if (!mounted || duration == Duration.zero) {
        return;
      }
      setState(() => _duration = duration);
    });
    player.onPositionChanged.listen((Duration position) {
      if (!mounted || _seeking) {
        return;
      }
      setState(() => _position = position);
    });
    player.onPlayerComplete.listen((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _playing = false;
        _position = Duration.zero;
      });
    });
  }

  Future<void> _toggle() async {
    if (_player == null) {
      try {
        await AudioPlayer.global.setAudioContext(_playbackContext());
      } on Object {
        // The player still starts if the shared session was already set.
      }
    }
    final AudioPlayer player = _player ??= AudioPlayer();
    _watch(player);
    if (_playing) {
      try {
        await player.pause();
      } on Object {
        // The button returns to play even if pause fails.
      }
      if (mounted) {
        setState(() => _playing = false);
      }
      return;
    }
    if (player.state == PlayerState.paused) {
      try {
        await player.resume();
        if (mounted) {
          setState(() => _playing = true);
        }
      } on Object {
        if (mounted) {
          setState(() => _playing = false);
        }
      }
      return;
    }
    final Uint8List? bytes = await widget.load();
    if (!mounted || bytes == null) {
      return;
    }
    try {
      final Directory dir = await getTemporaryDirectory();
      final String safe = widget.fileName.replaceAll(
        RegExp(r'[^A-Za-z0-9._-]'),
        '_',
      );
      final File saved = File('${dir.path}/$safe');
      await saved.writeAsBytes(bytes, flush: true);
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      try {
        await player.setAudioContext(_playbackContext());
      } on Object {
        // Playback still starts if the session was already set.
      }
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(_muted ? 0 : 1);
      await player.play(
        DeviceFileSource(saved.path, mimeType: 'audio/mpeg'),
        volume: _muted ? 0 : 1,
        mode: PlayerMode.mediaPlayer,
      );
      if (mounted) {
        setState(() => _playing = true);
      }
    } on Object {
      if (mounted) {
        setState(() => _playing = false);
      }
    }
  }

  Future<void> _seek(double seconds) async {
    final AudioPlayer? player = _player;
    final Duration position = Duration(milliseconds: (seconds * 1000).round());
    setState(() => _position = position);
    if (player == null) {
      return;
    }
    try {
      await player.seek(position);
    } on Object {
      return;
    }
  }

  Future<void> _mute() async {
    final bool muted = !_muted;
    setState(() => _muted = muted);
    try {
      await _player?.setVolume(muted ? 0 : 1);
    } on Object {
      return;
    }
  }

  Future<void> _skip(int seconds) async {
    final int limit = _duration.inMilliseconds;
    final int next = (_position.inMilliseconds + seconds * 1000).clamp(
      0,
      limit,
    );
    await _seek(next / 1000);
  }

  @override
  Widget build(BuildContext context) {
    final double max = _duration.inMilliseconds == 0
        ? 1
        : _duration.inMilliseconds / 1000;
    final double value = (_position.inMilliseconds / 1000).clamp(0, max);
    final double factor = max == 0 ? 0 : (value / max).clamp(0, 1);
    final Duration remaining = _duration - _position;
    final Duration left = remaining.isNegative ? Duration.zero : remaining;
    final TextStyle time = AppText.listTitle.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.visitGreen,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 8),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(_clock(_position), style: time),
                const SizedBox(width: 10),
                Expanded(child: _track(factor.toDouble(), max)),
                const SizedBox(width: 10),
                Text('-${_clock(left)}', style: time),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: _mute,
                  behavior: HitTestBehavior.opaque,
                  child: const Icon(
                    Icons.volume_off,
                    color: AppColors.visitGreen,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _PlayerButton(onTap: () => _skip(-10), icon: Icons.fast_rewind),
                const SizedBox(width: 36),
                _PlayerButton(
                  onTap: _toggle,
                  icon: _playing ? Icons.pause : Icons.play_arrow,
                  size: 30,
                ),
                const SizedBox(width: 36),
                _PlayerButton(onTap: () => _skip(10), icon: Icons.fast_forward),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _track(double factor, double max) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) {
            _seek(
              _seconds(details.localPosition.dx, constraints.maxWidth, max),
            );
          },
          onHorizontalDragStart: (_) => _seeking = true,
          onHorizontalDragUpdate: (DragUpdateDetails details) {
            final double seconds = _seconds(
              details.localPosition.dx,
              constraints.maxWidth,
              max,
            );
            setState(
              () =>
                  _position = Duration(milliseconds: (seconds * 1000).round()),
            );
          },
          onHorizontalDragEnd: (_) {
            _seeking = false;
            _seek(_position.inMilliseconds / 1000);
          },
          child: SizedBox(
            height: 22,
            child: Center(
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(6)),
                child: SizedBox(
                  height: 6,
                  width: constraints.maxWidth,
                  child: Stack(
                    children: <Widget>[
                      const ColoredBox(
                        color: Color(0xFFC9CFC4),
                        child: SizedBox.expand(),
                      ),
                      FractionallySizedBox(
                        widthFactor: factor == 0 ? 0.001 : factor,
                        alignment: Alignment.centerLeft,
                        child: const ColoredBox(
                          color: AppColors.visitGreen,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _seconds(double dx, double width, double max) {
    if (width <= 0 || max <= 0) {
      return 0;
    }
    return (dx / width * max).clamp(0, max);
  }
}

String _dateTimeLabel(String raw) {
  if (raw.isEmpty) {
    return '';
  }
  final DateTime? parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return '';
  }
  final DateTime time = parsed.toLocal();
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final int hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final String minute = time.minute.toString().padLeft(2, '0');
  final String period = time.hour >= 12 ? 'PM' : 'AM';
  return '${months[time.month - 1]} ${time.day}, ${time.year}, $hour12:$minute $period';
}

String _clock(Duration value) {
  final int seconds = value.inSeconds.remainder(60);
  return '${value.inMinutes}:${seconds.toString().padLeft(2, '0')}';
}

Future<String> _saveDownload(String filename, Uint8List bytes) async {
  final String safe = filename.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  final String name = safe.isEmpty ? 'attachment' : safe;
  if (Platform.isAndroid) {
    try {
      final String? saved = await const MethodChannel('oan/downloads')
          .invokeMethod<String>('save', <String, Object?>{
            'name': name,
            'bytes': bytes,
            'mime': _downloadMime(name),
          });
      if (saved != null && saved.isNotEmpty) {
        return saved;
      }
    } on Object {
      // A local file is used when the downloads channel is absent.
    }
  }
  Directory? downloads;
  try {
    downloads = await getDownloadsDirectory();
  } on Object {
    downloads = null;
  }
  final Directory dir = downloads ?? await getApplicationDocumentsDirectory();
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  await File('${dir.path}/$name').writeAsBytes(bytes, flush: true);
  return name;
}

String _downloadMime(String name) {
  final String lower = name.toLowerCase();
  if (lower.endsWith('.png')) {
    return 'image/png';
  }
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
    return 'image/jpeg';
  }
  if (lower.endsWith('.pdf')) {
    return 'application/pdf';
  }
  if (lower.endsWith('.mp3')) {
    return 'audio/mpeg';
  }
  if (lower.endsWith('.m4a')) {
    return 'audio/mp4';
  }
  if (lower.endsWith('.wav')) {
    return 'audio/wav';
  }
  return 'application/octet-stream';
}

bool _detailFileIsImage(String name, String? contentType, Uint8List bytes) {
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
  return bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47;
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: last ? const Color(0x00000000) : AppColors.homeCardBorder,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label.toUpperCase(),
              style: AppText.listSubtitle.copyWith(
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.index,
    required this.actor,
    required this.badge,
    required this.body,
    this.time = '',
    this.extra,
    this.filled = false,
    this.last = false,
  });

  final String index;
  final String actor;
  final String badge;
  final String body;
  final String time;
  final Widget? extra;
  final bool filled;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: DecoratedBox(
        decoration: visitCardDecoration(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: Text(
                          index,
                          style: AppText.listTitle.copyWith(fontSize: 13),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                actor,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.listTitle.copyWith(fontSize: 15),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: filled ? _noteFill : AppColors.surface,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(20),
                                ),
                                border: Border.all(color: _noteBlue),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                child: Text(
                                  badge,
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _noteBlue,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (time.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            time,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                        if (extra == null && body.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            body,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.3,
                              color: AppTone.ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (extra != null) ...<Widget>[
                const SizedBox(height: 10),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.homeCardBorder,
                ),
                extra!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
