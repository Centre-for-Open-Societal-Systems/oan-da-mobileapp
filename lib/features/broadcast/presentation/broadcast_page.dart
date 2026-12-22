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
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/screen_app_bar.dart';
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

/// Compose a broadcast and post it to the registry.
class BroadcastPage extends ConsumerStatefulWidget {
  const BroadcastPage({super.key});

  @override
  ConsumerState<BroadcastPage> createState() => _BroadcastPageState();
}

class _BroadcastPageState extends ConsumerState<BroadcastPage> {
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
  String _evidence = '';
  bool _sending = false;
  String? _error;
  String? _notice;
  List<RegistryNotice> _received = const <RegistryNotice>[];
  bool _receivedReady = false;
  final TextEditingController _search = TextEditingController();
  int _page = 0;
  int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _message.addListener(() => setState(() {}));
    _search.addListener(() => setState(() => _page = 0));
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _receivedReady = true);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _receivedReady = true);
      }
      return;
    }
    _rememberKebele(code: account.kebele, name: account.kebele);
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.masterData(dataType: 'geo', fieldName: 'region', parent: 'ET'),
        api.assignmentMe(),
        api.profileMe(),
        api.notifications(),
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
        _received = results[3].ok
            ? broadcastNoticesFromResponse(results[3].json)
            : const <RegistryNotice>[];
        _receivedReady = true;
      });
    } on Object {
      if (mounted) {
        setState(() => _receivedReady = true);
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    _search.dispose();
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
      _evidence = '';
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
      setState(() => _evidence = file.name.trim());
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
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .broadcast(<String, Object?>{
            'title': title,
            'body': message,
            'href': '/notifications',
            'source': _signal,
            'scope': 'kebele',
            'scope_value': _kebeleCode,
            'client_op_id': _clientOpId,
          });
      if (!mounted) {
        return;
      }
      final String status = '${result.json?['status'] ?? ''}'.toLowerCase();
      final bool accepted = result.ok && status != 'error';
      if (accepted) {
        final String notice = _sentMessage(l10n, result.json);
        final NavigatorState navigator = Navigator.of(context);
        if (navigator.canPop()) {
          final ScaffoldMessengerState messenger = ScaffoldMessenger.of(
            context,
          );
          navigator.pop();
          messenger.showSnackBar(
            SnackBar(
              backgroundColor: AppColors.primary,
              content: Text(
                notice,
                style: const TextStyle(color: AppColors.onFilled),
              ),
            ),
          );
          return;
        }
        setState(() {
          _sending = false;
          _error = null;
          _notice = notice;
        });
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
      backgroundColor: dark ? AppColors.darkPage : AppColors.surface,
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.broadcast,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
                const Divider(height: 1, color: AppColors.buttonBorder),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.creditFill,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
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
                    Text(l10n.broadcast, style: AppText.section),
                  ],
                ),
                const SizedBox(height: 14),
                _Preview(
                  place: l10n.broadcastPreviewPlace(place.toUpperCase()),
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
                    final bool filled = AppFieldStyle.hasText(_title.text);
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
                    final bool filled = AppFieldStyle.hasText(_message.text);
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
                      onChanged: (bool value) => setState(() => _inApp = value),
                    ),
                    _Check(
                      label: l10n.knowledgeSms,
                      value: _sms,
                      onChanged: (bool value) => setState(() => _sms = value),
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
                  title: _evidence.isEmpty
                      ? l10n.broadcastEvidenceHint
                      : _evidence,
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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ActionButton(
                        label: l10n.broadcastClear,
                        filled: false,
                        enabled: !_sending,
                        onPressed: _clear,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _ActionButton(
                        label: l10n.knowledgeSend,
                        filled: true,
                        enabled: _canSend && !_sending,
                        onPressed: () => _send(l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _receivedSection(l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _receivedSection(AppLocalizations l10n) {
    final String query = _search.text.trim().toLowerCase();
    final List<RegistryNotice> shown = <RegistryNotice>[
      for (final RegistryNotice notice in _received)
        if (query.isEmpty || _matches(notice, query, l10n)) notice,
    ];
    final int pages = shown.isEmpty
        ? 1
        : ((shown.length + _pageSize - 1) ~/ _pageSize);
    final int page = _page < 0 ? 0 : (_page >= pages ? pages - 1 : _page);
    final int start = page * _pageSize;
    final List<RegistryNotice> slice = shown.isEmpty
        ? const <RegistryNotice>[]
        : shown.sublist(
            start,
            start + _pageSize > shown.length ? shown.length : start + _pageSize,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.broadcastReceived, style: AppText.section),
        const SizedBox(height: 6),
        Text(l10n.broadcastReceivedHint, style: AppText.listSubtitle),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: _search,
          builder: (BuildContext context, Widget? _) {
            final bool filled = AppFieldStyle.hasText(_search.text);
            return TextField(
              controller: _search,
              style: AppFieldStyle.textStyle(filled),
              decoration: _fieldDecoration(
                filled: filled,
                hint: l10n.broadcastSearch,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        if (!_receivedReady)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: ListShimmer(key: Key('broadcast-shimmer'), rows: 3),
          )
        else if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l10n.broadcastEmpty, style: AppText.listSubtitle),
          )
        else ...<Widget>[
          for (var index = 0; index < slice.length; index++) ...<Widget>[
            if (index > 0)
              const Divider(height: 1, color: AppColors.buttonBorder),
            _ReceivedRow(
              notice: slice[index],
              status: slice[index].read
                  ? l10n.broadcastRead
                  : l10n.broadcastNew,
              when: _receivedWhen(slice[index].at),
              onTap: () => _openNotice(slice[index]),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Text(l10n.broadcastShowing, style: AppText.listSubtitle),
              _PageSizeBox(
                value: _pageSize,
                onChanged: (int value) => setState(() {
                  _pageSize = value;
                  _page = 0;
                }),
              ),
              Text(
                l10n.broadcastOfCount(shown.length),
                style: AppText.listSubtitle,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Spacer(),
              TextButton(
                onPressed: page == 0
                    ? null
                    : () => setState(() => _page = page - 1),
                child: Text(l10n.broadcastPrevious),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    '${page + 1}',
                    style: const TextStyle(
                      color: AppColors.onFilled,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: page >= pages - 1
                    ? null
                    : () => setState(() => _page = page + 1),
                child: Text(l10n.broadcastNext),
              ),
            ],
          ),
        ],
      ],
    );
  }

  bool _matches(RegistryNotice notice, String query, AppLocalizations l10n) {
    final String status = notice.read ? l10n.broadcastRead : l10n.broadcastNew;
    final String haystack = '${notice.title} ${notice.body} $status'
        .toLowerCase();
    return haystack.contains(query);
  }

  Future<void> _openNotice(RegistryNotice notice) async {
    if (!notice.read) {
      setState(() {
        _received = <RegistryNotice>[
          for (final RegistryNotice item in _received)
            if (item.id == notice.id)
              RegistryNotice(
                id: item.id,
                title: item.title,
                body: item.body,
                kind: item.kind,
                read: true,
                at: item.at,
              )
            else
              item,
        ];
      });
    }
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(notice.title),
          content: Text(
            notice.body.isEmpty ? l10n.broadcastEmpty : notice.body,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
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
    final bool filled = AppFieldStyle.hasText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FieldLabel(label),
        Material(
          color: AppFieldStyle.fill(filled),
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(AppFieldStyle.radius),
            ),
            side: BorderSide(
              color: open ? AppFieldStyle.caret : AppFieldStyle.edge,
              width: open ? 1.6 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: const BorderRadius.all(
              Radius.circular(AppFieldStyle.radius),
            ),
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(value, style: AppFieldStyle.textStyle(filled)),
                  ),
                  Icon(
                    open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppFieldStyle.caret,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: AppColors.buttonBorder),
            ),
            child: Column(
              children: <Widget>[
                for (final _ChoiceOption option in options)
                  Material(
                    color: option.value == selected
                        ? AppColors.creditFill
                        : AppColors.surface,
                    child: InkWell(
                      onTap: () => onSelect(option.value),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            option.label,
                            style: _body.copyWith(
                              color: option.value == selected
                                  ? AppColors.primary
                                  : AppTone.ink,
                              fontWeight: option.value == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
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
    required this.label,
    required this.filled,
    required this.enabled,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool filled;
  final bool enabled;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color background = filled
        ? (enabled ? AppColors.primary : AppColors.disabledFill)
        : AppColors.surface;
    final Color foreground = filled
        ? (enabled ? AppColors.onFilled : AppColors.textPrimary)
        : AppColors.textPrimary;
    return Material(
      color: background,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: filled ? null : Border.all(color: AppColors.buttonBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppText.listTitle.copyWith(
                  fontSize: 14,
                  color: foreground,
                ),
              ),
            ],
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
    required this.status,
    required this.when,
    required this.onTap,
  });

  final RegistryNotice notice;
  final String status;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool unread = !notice.read;
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 8),
                child: unread
                    ? const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(dimension: 8),
                      )
                    : const SizedBox.square(dimension: 8),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      notice.title,
                      style: _body.copyWith(
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (notice.body.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(notice.body, style: AppText.listSubtitle),
                    ],
                    if (when.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(when, style: AppText.listSubtitle),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: unread ? AppColors.creditFill : AppColors.surface,
                  borderRadius: const BorderRadius.all(Radius.circular(100)),
                  border: unread
                      ? null
                      : Border.all(color: AppColors.buttonBorder),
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
                      color: unread
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageSizeBox extends StatelessWidget {
  const _PageSizeBox({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      onSelected: onChanged,
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<int>>[
          for (final int size in const <int>[10, 20])
            PopupMenuItem<int>(value: size, child: Text('$size')),
        ];
      },
      child: DecoratedBox(
        decoration: AppFieldStyle.box(true),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '$value',
                style: AppFieldStyle.textStyle(true, fontSize: 13),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: AppFieldStyle.caret,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _receivedWhen(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }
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
  final int hour24 = parsed.hour;
  final int hour = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final String minute = parsed.minute.toString().padLeft(2, '0');
  final String suffix = hour24 >= 12 ? 'PM' : 'AM';
  return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year}, $hour:$minute $suffix';
}

String? _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    return null;
  }
  return value.trim();
}
