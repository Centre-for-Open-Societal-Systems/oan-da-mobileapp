import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';

const List<String> _signals = <String>[
  'Knowledge',
  'Emergency',
  'Weather',
  'Informational',
];

const String _agents = 'agents';
const String _farmers = 'farmers';

/// Broadcast landing: compose a message, or open received broadcasts.
class BroadcastPage extends ConsumerWidget {
  const BroadcastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? AppColors.darkPage : AppColors.screenBackground,
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: ScreenAppBar(
              title: l10n.broadcast,
              backgroundColor: AppTone.card,
              foregroundColor: AppTone.ink,
              showReadScreen: false,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                MenuRow(
                  icon: Icons.campaign_outlined,
                  label: l10n.broadcastCompose,
                  onTap: () => _openCompose(context),
                ),
                const SizedBox(height: 12),
                MenuRow(
                  icon: Icons.tv_outlined,
                  label: l10n.broadcastReceived,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BroadcastReceivedPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCompose(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final bool leaveOnSuccess = navigator.canPop();
    final String? notice = await navigator.push<String>(
      MaterialPageRoute<String>(
        builder: (_) => BroadcastComposePage(leaveOnSuccess: leaveOnSuccess),
      ),
    );
    if (notice == null || notice.isEmpty || !context.mounted) {
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    if (!context.mounted) {
      return;
    }
    await openAppSuccessPage(context, title: notice);
  }
}

/// Compose a broadcast and post it to the registry.
class BroadcastComposePage extends ConsumerStatefulWidget {
  const BroadcastComposePage({super.key, this.leaveOnSuccess = false});

  /// When the landing page itself can pop, a successful send leaves compose.
  final bool leaveOnSuccess;

  @override
  ConsumerState<BroadcastComposePage> createState() =>
      _BroadcastComposePageState();
}

class _BroadcastComposePageState extends ConsumerState<BroadcastComposePage> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _message = TextEditingController();
  String _signal = 'Informational';
  String _recipients = _agents;
  String _kebeleCode = '';
  String _kebeleName = '';
  List<MasterValue> _regions = const <MasterValue>[];
  String _clientOpId = newClientOpId();
  String? _open;
  bool _inApp = true;
  bool _sms = false;
  bool _telegram = false;
  ({String name, List<int> bytes})? _evidence;
  bool _sending = false;
  String? _error;
  String? _notice;
  int _farmerCount = 0;
  int _agentCount = 0;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _message.addListener(() => setState(() {}));
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    _rememberKebele(code: account.kebele, name: account.kebele);
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.masterData(dataType: 'geo', fieldName: 'region', parent: 'ET'),
        api.assignmentMe(),
        api.profileMe(),
        api.farmersAll(),
        api.myTeamAll(),
      ]);
      if (!mounted) {
        return;
      }
      final DaAssignment? assignment = results[1].ok
          ? assignmentFromResponse(results[1].json)
          : null;
      final DaOwnProfile? profile = results[2].ok
          ? daOwnProfileFromResponse(results[2].json)
          : null;
      final AssignedKebele place = await api.assignedKebele(
        assignment: assignment,
        profile: profile,
        savedKebele: account.kebele,
        savedRegion: account.region,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _regions = results[0].ok
            ? masterDataFromResponse(results[0].json)
            : const <MasterValue>[];
        if (place.code.isNotEmpty) {
          _kebeleCode = place.code;
        }
        if (place.name.isNotEmpty) {
          _kebeleName = place.name;
        }
        _farmerCount = results[3].ok
            ? farmersTotalFromResponse(results[3].json)
            : 0;
        _agentCount = results[4].ok
            ? teamDirectoryFromResponse(results[4].json).agents.length
            : 0;
      });
    } on Object {
      return;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  void _clear() {
    _title.clear();
    _message.clear();
    setState(() {
      _signal = 'Informational';
      _recipients = _agents;
      _clientOpId = newClientOpId();
      _open = null;
      _inApp = true;
      _sms = false;
      _telegram = false;
      _evidence = null;
      _error = null;
      _notice = null;
    });
  }

  Future<void> _pickEvidence() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const <String>['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (!mounted || file == null || file.name.trim().isEmpty) {
        return;
      }
      final List<int> bytes = await file.readAsBytes();
      if (!mounted || bytes.isEmpty) {
        return;
      }
      setState(() => _evidence = (name: file.name.trim(), bytes: bytes));
    } on Object {
      return;
    }
  }

  Future<void> _send(AppLocalizations l10n) async {
    final String title = _title.text.trim();
    final String message = _message.text.trim();
    if (!_canSend) {
      setState(() => _error = l10n.broadcastInvalid);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
      _notice = null;
      _open = null;
    });
    try {
      final List<String> channels = <String>[
        if (_inApp) 'in_app',
        if (_sms) 'sms',
        if (_telegram) 'telegram',
      ];
      if (channels.isEmpty) {
        setState(() {
          _sending = false;
          _error = l10n.broadcastInvalid;
        });
        return;
      }
      final ({String name, List<int> bytes})? evidence = _evidence;
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .broadcastForm(
            fields: <String, String>{
              'title': title,
              'body': message,
              'href': '/notifications',
              'source': _signal,
              'recipient_group': _recipients == _farmers
                  ? 'Farmers'
                  : 'Development Agents',
              'channels': jsonEncode(channels),
              'kebele': _kebeleCode,
              'client_op_id': _clientOpId,
            },
            files: evidence == null
                ? const <({String name, List<int> bytes})>[]
                : <({String name, List<int> bytes})>[evidence],
          );
      if (!mounted) {
        return;
      }
      final String status = '${result.json?['status'] ?? ''}'.toLowerCase();
      final bool accepted = result.ok && status != 'error';
      if (accepted) {
        final String notice = _sentMessage(l10n, result.json);
        final NavigatorState navigator = Navigator.of(context);
        if (widget.leaveOnSuccess && navigator.canPop()) {
          navigator.pop(notice);
          return;
        }
        setState(() {
          _sending = false;
          _error = null;
          _notice = null;
        });
        await openAppSuccessPage(context, title: notice);
        return;
      }
      setState(() {
        _sending = false;
        _notice = null;
        _error =
            result.message ??
            _text(result.json?['message']) ??
            l10n.broadcastInvalid;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _sending = false;
        _error = l10n.broadcastInvalid;
      });
    }
  }

  bool get _canSend {
    final String title = _title.text.trim();
    final String message = _message.text.trim();
    return title.length >= 3 &&
        title.length <= 140 &&
        message.length >= 5 &&
        _kebeleCode.isNotEmpty &&
        (_inApp || _sms || _telegram);
  }

  void _rememberKebele({required String code, required String name}) {
    final String nextCode = _firstCode(<String>[code]);
    final String nextName = _firstName(<String>[name]);
    if (nextCode.isEmpty && nextName.isEmpty) {
      return;
    }
    setState(() {
      if (nextCode.isNotEmpty) {
        _kebeleCode = nextCode;
      }
      if (nextName.isNotEmpty) {
        _kebeleName = nextName;
      }
    });
  }

  String _place() {
    if (_kebeleName.isNotEmpty) {
      return _kebeleName;
    }
    if (_kebeleCode.isNotEmpty) {
      return _kebeleCode;
    }
    return _regions.isEmpty ? '—' : '—';
  }

  Widget _lockedKebele(AppLocalizations l10n, String place) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FieldLabel(l10n.broadcastKebele),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.statusFill,
            borderRadius: BorderRadius.all(Radius.circular(12)),
            border: Border.fromBorderSide(
              BorderSide(color: AppColors.buttonBorder),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(place, style: _body),
            ),
          ),
        ),
      ],
    );
  }

  Widget _recipientsField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Choice(
          label: l10n.broadcastRecipients,
          value: _recipientLabel(l10n),
          open: _open == 'recipients',
          options: <_ChoiceOption>[
            _ChoiceOption(_farmers, l10n.broadcastAllFarmers),
            _ChoiceOption(_agents, l10n.broadcastAllAgents),
          ],
          selected: _recipients,
          onOpen: () => setState(
            () => _open = _open == 'recipients' ? null : 'recipients',
          ),
          onSelect: (String value) => setState(() {
            _recipients = value;
            _open = null;
          }),
        ),
      ],
    );
  }

  String _recipientLabel(AppLocalizations l10n) {
    return _recipients == _farmers
        ? l10n.broadcastAllFarmers
        : l10n.broadcastAllAgents;
  }

  int get _sendCount => _recipients == _farmers ? _farmerCount : _agentCount;

  String _sendLabel(AppLocalizations l10n) {
    final int count = _sendCount;
    if (count > 0) {
      return l10n.broadcastSendTo(count);
    }
    return l10n.knowledgeSend;
  }

  String _sentMessage(AppLocalizations l10n, Map<String, Object?>? json) {
    final String? message = _text(json?['message']);
    final Object? data = json?['data'];
    final Object? recipients = data is Map ? data['recipients'] : null;
    final int count = recipients is num
        ? recipients.toInt()
        : int.tryParse('$recipients') ?? 0;
    if (message != null && message.toLowerCase() != 'success') {
      return message;
    }
    return l10n.broadcastSent(count);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String message = _message.text;
    final int segments = knowledgeSegments(message);
    final String segmentLabel = segments <= 1
        ? l10n.knowledgeSegment(1)
        : l10n.knowledgeSegments(segments);
    final String smsLabel = segments <= 1
        ? l10n.knowledgeSmsSegment(1)
        : l10n.knowledgeSmsSegments(segments);
    final String place = _place();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? AppColors.darkPage : AppColors.screenBackground,
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: ScreenAppBar(
              title: l10n.broadcast,
              backgroundColor: AppTone.card,
              foregroundColor: AppTone.ink,
              showReadScreen: false,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    border: Border.all(color: AppColors.homeCardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.creditFill,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.podcasts_outlined,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(l10n.broadcastCompose, style: AppText.section),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _Preview(
                          place: l10n.broadcastPreviewPlace(
                            place.toUpperCase(),
                          ),
                          message: message.trim().isEmpty
                              ? l10n.broadcastPreviewPlaceholder
                              : message,
                          muted: message.trim().isEmpty,
                          caption: l10n.broadcastPreviewNow(segmentLabel),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            l10n.knowledgeLivePreview,
                            style: AppText.listSubtitle,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Choice(
                          label: l10n.broadcastSignal,
                          value: _signalLabel(l10n, _signal),
                          open: _open == 'signal',
                          options: <_ChoiceOption>[
                            for (final String value in _signals)
                              _ChoiceOption(value, _signalLabel(l10n, value)),
                          ],
                          selected: _signal,
                          onOpen: () => setState(
                            () => _open = _open == 'signal' ? null : 'signal',
                          ),
                          onSelect: (String value) => setState(() {
                            _signal = value;
                            _open = null;
                          }),
                        ),
                        const SizedBox(height: 14),
                        _lockedKebele(l10n, place),
                        const SizedBox(height: 14),
                        _recipientsField(l10n),
                        const SizedBox(height: 14),
                        _FieldLabel(l10n.broadcastTitle),
                        ListenableBuilder(
                          listenable: _title,
                          builder: (BuildContext context, Widget? _) {
                            final bool filled = AppFieldStyle.hasText(
                              _title.text,
                            );
                            return TextField(
                              controller: _title,
                              style: AppFieldStyle.textStyle(filled),
                              decoration: _fieldDecoration(filled: filled),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _FieldLabel(l10n.broadcastMessage),
                        ListenableBuilder(
                          listenable: _message,
                          builder: (BuildContext context, Widget? _) {
                            final bool filled = AppFieldStyle.hasText(
                              _message.text,
                            );
                            return TextField(
                              controller: _message,
                              minLines: 2,
                              maxLines: 4,
                              style: AppFieldStyle.textStyle(filled),
                              decoration: _fieldDecoration(filled: filled),
                            );
                          },
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${l10n.broadcastAtLeast} · ${l10n.knowledgeCharacters(message.length)} · $smsLabel · ${l10n.broadcastLanguagesNote}',
                          style: AppText.listSubtitle,
                        ),
                        const SizedBox(height: 14),
                        _FieldLabel(l10n.broadcastChannel),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _Check(
                              label: l10n.broadcastInApp,
                              value: _inApp,
                              onChanged: (bool value) =>
                                  setState(() => _inApp = value),
                            ),
                            _Check(
                              label: l10n.knowledgeSms,
                              value: _sms,
                              onChanged: (bool value) =>
                                  setState(() => _sms = value),
                            ),
                            _Check(
                              label: l10n.knowledgeTelegram,
                              value: _telegram,
                              onChanged: (bool value) =>
                                  setState(() => _telegram = value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _FieldLabel(l10n.broadcastEvidence, required: false),
                        _EvidenceBox(
                          title: _evidence == null
                              ? l10n.broadcastEvidenceHint
                              : _evidence!.name,
                          subtitle: '',
                          onTap: _pickEvidence,
                        ),
                        if (_error != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: AppText.listSubtitle.copyWith(
                              color: AppColors.priceDown,
                            ),
                          ),
                        ],
                        if (_notice != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Text(
                            _notice!,
                            style: AppText.listSubtitle.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        _ActionButton(
                          key: const Key('broadcast-send'),
                          label: _sendLabel(l10n),
                          filled: true,
                          enabled: _canSend && !_sending,
                          onPressed: () => _send(l10n),
                        ),
                        const SizedBox(height: 10),
                        _ActionButton(
                          label: l10n.broadcastClear,
                          filled: false,
                          enabled: !_sending,
                          onPressed: _clear,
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

/// Received broadcasts from `GET /v1/da-services/broadcasts`.
class BroadcastReceivedPage extends ConsumerStatefulWidget {
  const BroadcastReceivedPage({super.key});

  @override
  ConsumerState<BroadcastReceivedPage> createState() =>
      _BroadcastReceivedPageState();
}

class _BroadcastReceivedPageState extends ConsumerState<BroadcastReceivedPage> {
  final TextEditingController _search = TextEditingController();
  List<RegistryNotice> _received = const <RegistryNotice>[];
  final Set<String> _opened = <String>{};
  final Map<String, String> _notificationIds = <String, String>{};
  String? _expanded;
  String? _downloading;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _ready = true);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _ready = true);
      }
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final ApiResult result = await api.broadcastsAll();
      final ApiResult notices = await api.notificationsAll();
      if (!mounted) {
        return;
      }
      final List<RegistryNotice> broadcasts = result.ok
          ? broadcastsFromResponse(result.json)
          : const <RegistryNotice>[];
      _notificationIds.clear();
      final Map<String, RegistryNotice> byReference =
          <String, RegistryNotice>{};
      if (notices.ok) {
        for (final RegistryNotice notice in registryNoticesFromResponse(
          notices.json,
        )) {
          if (notice.referenceName.isEmpty) {
            continue;
          }
          _notificationIds[notice.referenceName] = notice.id;
          byReference[notice.referenceName] = notice;
        }
      }
      setState(() {
        _received = <RegistryNotice>[
          for (final RegistryNotice notice in broadcasts)
            _withNotification(notice, byReference[notice.referenceName]),
        ];
        _ready = true;
      });
    } on Object {
      if (mounted) {
        setState(() => _ready = true);
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _isRead(RegistryNotice notice) {
    return notice.read || _opened.contains(notice.id);
  }

  Future<void> _open(RegistryNotice notice) async {
    final bool opening = _expanded != notice.id;
    setState(() => _expanded = opening ? notice.id : null);
    if (!opening || _isRead(notice)) {
      return;
    }
    await _markRead(notice);
  }

  Future<void> _markRead(RegistryNotice notice) async {
    final String notificationId = notice.notificationId.isNotEmpty
        ? notice.notificationId
        : (_notificationIds[notice.referenceName] ??
              _notificationIds[notice.id] ??
              notice.id);
    if (notificationId.isEmpty) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .markNotificationRead(notificationId);
      if (!mounted || !result.ok) {
        return;
      }
      final Object? data = result.json?['data'];
      final Map<String, Object?>? row = data is Map
          ? <String, Object?>{
              for (final MapEntry<dynamic, dynamic> entry in data.entries)
                '${entry.key}': entry.value,
            }
          : null;
      setState(() {
        _opened.add(notice.id);
        _received = <RegistryNotice>[
          for (final RegistryNotice item in _received)
            if (item.id == notice.id)
              item.copyWith(
                read: true,
                body: _text(row?['body']) ?? item.body,
                source: _text(row?['source']) ?? item.source,
                notificationId: notificationId,
              )
            else
              item,
        ];
      });
    } on Object {
      return;
    }
  }

  Future<void> _download(BroadcastEvidence file) async {
    if (file.documentId.isEmpty || _downloading != null) {
      return;
    }
    setState(() => _downloading = file.documentId);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final List<int>? bytes = await DaServicesApi(ref.read(apiClientProvider))
          .broadcastDocumentBytes(file.documentId);
      if (bytes == null || bytes.isEmpty) {
        if (mounted) {
          await showAppErrorAlert(context, l10n.broadcastSaveFailed);
        }
        return;
      }
      final String name = await _saveBroadcastFile(
        file.fileName,
        Uint8List.fromList(bytes),
      );
      if (mounted) {
        await openAppSuccessPage(context, title: l10n.broadcastSavedFile(name));
      }
    } on Object {
      if (mounted) {
        await showAppErrorAlert(context, l10n.broadcastSaveFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _downloading = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String query = _search.text.trim().toLowerCase();
    final List<RegistryNotice> shown = <RegistryNotice>[
      for (final RegistryNotice notice in _received)
        if (query.isEmpty || notice.title.toLowerCase().contains(query)) notice,
    ];
    return Scaffold(
      backgroundColor: dark ? AppColors.darkPage : AppColors.screenBackground,
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: ScreenAppBar(
              title: l10n.broadcast,
              backgroundColor: AppTone.card,
              foregroundColor: AppTone.ink,
              showReadScreen: false,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    border: Border.all(color: AppColors.homeCardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.greenBackground,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.tv_outlined,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.broadcastReceived,
                                    style: AppText.section.copyWith(
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.broadcastReceivedHint,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.buttonBorder),
                        const SizedBox(height: 14),
                        ListenableBuilder(
                          listenable: _search,
                          builder: (BuildContext context, Widget? _) {
                            final bool filled = AppFieldStyle.hasText(
                              _search.text,
                            );
                            return TextField(
                              controller: _search,
                              style: AppFieldStyle.textStyle(filled),
                              decoration:
                                  _fieldDecoration(
                                    filled: filled,
                                    hint: l10n.broadcastSearch,
                                  ).copyWith(
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      color: AppColors.body,
                                    ),
                                    suffixIcon: SearchClearButton(
                                      controller: _search,
                                    ),
                                  ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        if (!_ready)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: ListShimmer(
                              key: Key('broadcast-shimmer'),
                              rows: 3,
                            ),
                          )
                        else if (shown.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              l10n.broadcastEmpty,
                              style: AppText.listSubtitle,
                            ),
                          )
                        else
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppTone.card,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(16),
                              ),
                              border: Border.all(
                                color: AppColors.homeCardBorder,
                              ),
                            ),
                            child: Column(
                              children: <Widget>[
                                for (
                                  var index = 0;
                                  index < shown.length;
                                  index++
                                ) ...<Widget>[
                                  if (index > 0)
                                    const Divider(
                                      height: 1,
                                      color: AppColors.buttonBorder,
                                    ),
                                  _ReceivedRow(
                                    notice: shown[index],
                                    read: _isRead(shown[index]),
                                    expanded: _expanded == shown[index].id,
                                    status: _isRead(shown[index])
                                        ? l10n.broadcastRead
                                        : l10n.broadcastNew,
                                    downloading: _downloading,
                                    onTap: () => _open(shown[index]),
                                    onDownload: _download,
                                  ),
                                ],
                              ],
                            ),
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

class _Preview extends StatelessWidget {
  const _Preview({
    required this.place,
    required this.message,
    required this.muted,
    required this.caption,
  });

  final String place;
  final String message;
  final bool muted;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              children: <Widget>[
                Text(
                  place,
                  style: AppText.listSubtitle.copyWith(
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.statusFill,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        message,
                        style: _body.copyWith(
                          color: muted ? AppTone.muted : AppTone.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(caption, style: AppText.listSubtitle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceOption {
  const _ChoiceOption(this.value, this.label);

  final String value;
  final String label;
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.open,
    required this.options,
    required this.selected,
    required this.onOpen,
    required this.onSelect,
  });

  final String label;
  final String value;
  final bool open;
  final List<_ChoiceOption> options;
  final String selected;
  final VoidCallback onOpen;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FieldLabel(label),
        AppSelectMenu(
          label: '',
          hint: label,
          value: value,
          open: open,
          panelHint: label,
          options: <AppSelectOption>[
            for (final _ChoiceOption option in options)
              AppSelectOption(id: option.value, label: option.label),
          ],
          selectedId: selected,
          onOpen: onOpen,
          onSelect: onSelect,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = true});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: label.toUpperCase(),
          style: AppText.listSubtitle.copyWith(
            fontSize: 11,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: AppColors.body,
          ),
          children: <InlineSpan>[
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.priceDown),
              ),
          ],
        ),
      ),
    );
  }
}

class _EvidenceBox extends StatelessWidget {
  const _EvidenceBox({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.statusFill,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Column(
            children: <Widget>[
              const Icon(
                Icons.file_upload_outlined,
                color: AppColors.body,
                size: 22,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
              if (subtitle.isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.label,
    required this.filled,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color background = filled
        ? (enabled ? AppColors.primary : AppColors.disabledFill)
        : AppColors.surface;
    final Color foreground = filled
        ? (enabled ? AppColors.onFilled : AppColors.textPrimary)
        : AppColors.primary;
    return Material(
      color: background,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            border: filled ? null : Border.all(color: AppColors.homeCardBorder),
          ),
          child: Text(
            label,
            style: AppText.listTitle.copyWith(fontSize: 15, color: foreground),
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Checkbox(
          value: value,
          activeColor: AppColors.primary,
          onChanged: (bool? next) => onChanged(next ?? false),
        ),
        Text(label, style: _body),
        const SizedBox(width: 8),
      ],
    );
  }
}

InputDecoration _fieldDecoration({bool filled = false, String hint = ''}) {
  return AppFieldStyle.decoration(
    filled: filled,
    hintText: hint.isEmpty ? null : hint,
  );
}

TextStyle get _body => TextStyle(
  fontFamily: AppTheme.fontFamily,
  fontFamilyFallback: AppTheme.fontFamilyFallback,
  color: AppTone.ink,
  fontSize: 15,
  fontWeight: FontWeight.w500,
  height: 1.35,
);

String _signalLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'Knowledge' => l10n.broadcastKnowledge,
    'Emergency' => l10n.broadcastEmergency,
    'Weather' => l10n.broadcastWeather,
    _ => l10n.broadcastInformational,
  };
}

bool _isAreaCode(String value) {
  return RegExp(r'^ET\d{6,}$').hasMatch(value.trim());
}

String _firstCode(List<String> values) {
  for (final String value in values) {
    if (_isAreaCode(value)) {
      return value.trim();
    }
  }
  return '';
}

String _firstName(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty && !_isAreaCode(trimmed)) {
      return trimmed;
    }
  }
  return '';
}

class _ReceivedRow extends StatelessWidget {
  const _ReceivedRow({
    required this.notice,
    required this.read,
    required this.expanded,
    required this.status,
    required this.downloading,
    required this.onTap,
    required this.onDownload,
  });

  final RegistryNotice notice;
  final bool read;
  final bool expanded;
  final String status;
  final String? downloading;
  final VoidCallback onTap;
  final ValueChanged<BroadcastEvidence> onDownload;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          notice.title,
                          style: AppText.listTitle.copyWith(fontSize: 15),
                        ),
                        if (notice.body.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            notice.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: read
                              ? AppColors.screenBackground
                              : AppColors.creditFill,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(100),
                          ),
                          border: Border.all(
                            color: read
                                ? AppColors.buttonBorder
                                : AppColors.creditFill,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontFamilyFallback: AppTheme.fontFamilyFallback,
                              color: read ? AppColors.body : AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppTone.muted,
                        size: 22,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.statusFill,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (notice.at.isNotEmpty)
                        _BroadcastDetail(
                          label: notice.sentByMe
                              ? l10n.broadcastSentOn
                              : l10n.broadcastReceivedOn,
                          value: _broadcastWhen(notice.at),
                        ),
                      if (notice.kebele.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastKebele,
                          value: notice.kebele,
                        ),
                      if (notice.woreda.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastWoreda,
                          value: notice.woreda,
                        ),
                      if (notice.zone.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastZone,
                          value: notice.zone,
                        ),
                      if (notice.region.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastRegion,
                          value: notice.region,
                        ),
                      if (notice.recipients > 0 ||
                          notice.recipientGroup.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastRecipients,
                          value: _recipientDetail(notice),
                        ),
                      if (notice.channels.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastChannel,
                          value: _channelLabels(l10n, notice.channels),
                        ),
                      if (notice.source.isNotEmpty)
                        _BroadcastDetail(
                          label: l10n.broadcastSource,
                          value: _signalLabel(l10n, notice.source),
                        ),
                      if (notice.body.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          notice.body,
                          style: AppText.listSubtitle.copyWith(fontSize: 13),
                        ),
                      ],
                      if (notice.evidence.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          l10n.broadcastEvidenceLabel,
                          style: AppText.listTitle.copyWith(fontSize: 13),
                        ),
                        for (final BroadcastEvidence file in notice.evidence)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    file.fileName,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  key: Key(
                                    'broadcast-download-${file.documentId}',
                                  ),
                                  onPressed: downloading == file.documentId
                                      ? null
                                      : () => onDownload(file),
                                  child: Text(l10n.broadcastDownload),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BroadcastDetail extends StatelessWidget {
  const _BroadcastDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

RegistryNotice _withNotification(
  RegistryNotice broadcast,
  RegistryNotice? notice,
) {
  if (notice == null) {
    return broadcast;
  }
  return broadcast.copyWith(
    read: broadcast.read || notice.read,
    body: broadcast.body.isNotEmpty ? broadcast.body : notice.body,
    source: broadcast.source.isNotEmpty ? broadcast.source : notice.source,
    evidence: broadcast.evidence.isNotEmpty
        ? broadcast.evidence
        : notice.evidence,
    notificationId: notice.id,
  );
}

String _channelLabels(AppLocalizations l10n, List<String> channels) {
  return <String>[
    for (final String channel in channels)
      switch (channel.trim().toLowerCase()) {
        'in_app' || 'in-app' => l10n.broadcastInApp,
        'sms' => l10n.knowledgeSms,
        'telegram' => l10n.knowledgeTelegram,
        _ => channel,
      },
  ].join(', ');
}

String _broadcastWhen(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }
  final DateTime local = parsed.toLocal();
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
  final int hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final String minute = local.minute.toString().padLeft(2, '0');
  final String suffix = local.hour >= 12 ? 'PM' : 'AM';
  return '${local.day} ${months[local.month - 1]} ${local.year}, $hour:$minute $suffix';
}

String _recipientDetail(RegistryNotice notice) {
  if (notice.recipients > 0 && notice.recipientGroup.isNotEmpty) {
    return '${notice.recipients} · ${notice.recipientGroup}';
  }
  if (notice.recipientGroup.isNotEmpty) {
    return notice.recipientGroup;
  }
  return '${notice.recipients}';
}

Future<String> _saveBroadcastFile(String filename, Uint8List bytes) async {
  final String safe = filename.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  final String name = safe.isEmpty ? 'evidence' : safe;
  if (Platform.isAndroid) {
    try {
      final String? saved = await const MethodChannel('oan/downloads')
          .invokeMethod<String>('save', <String, Object?>{
            'name': name,
            'bytes': bytes,
            'mime': _broadcastMime(name),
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

String _broadcastMime(String name) {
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
  return 'application/octet-stream';
}

String? _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    return null;
  }
  return value.trim();
}
