import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/widgets/app_choice_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../broadcast/presentation/broadcast_page.dart';
import '../../consents/presentation/consents_home_page.dart';
import '../../credit/presentation/credit_home_page.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/beneficiaries_page.dart';
import '../../farmers/presentation/farmer_assignments_page.dart';
import '../../farmers/presentation/my_farmers_page.dart';
import '../../grievances/presentation/da_grievance_queue_page.dart';
import '../../library/presentation/library_home_page.dart';
import '../../market/presentation/market_home_page.dart';
import '../../profile/presentation/da_demographics_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../surveys/presentation/survey_page.dart';
import '../../teams/presentation/my_team_page.dart';
import '../../visits/presentation/visit_list_page.dart';
import '../../weather/presentation/weather_alerts_page.dart';
import '../application/notification_inbox.dart';
import '../data/notification_catalog.dart';

/// Green action label used for "Mark all read" and "Load more".
TextStyle get _greenAction => AppText.listTitle.copyWith(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  height: 1.2,
  color: AppColors.confirmFill,
);

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final Set<String> _read = <String>{};
  List<FarmerNotice> _notices = const <FarmerNotice>[];
  final Map<String, String> _kindLabels = <String, String>{};
  bool _started = false;
  bool _ready = false;
  bool _unreadOnly = false;
  bool _fromRegistry = false;
  int _limit = _previewSize;

  static const int _previewSize = 6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    if (await _loadRegistry()) {
      return;
    }
    try {
      final List<FarmerNotice> notices = await ref
          .read(notificationInboxProvider)
          .load();
      if (!mounted) {
        return;
      }
      setState(() {
        _fromRegistry = false;
        _notices = notices;
        _ready = true;
        for (final FarmerNotice notice in notices) {
          if (notice.read) {
            _read.add(notice.id);
          }
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _ready = true);
    }
  }

  /// Registry notifications for the signed-in agent. Every kind is kept.
  Future<bool> _loadRegistry() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return false;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return false;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .notificationsAll();
      if (!mounted || !result.ok) {
        return false;
      }
      final List<RegistryNotice> notices = registryNoticesFromResponse(
        result.json,
      );
      setState(() {
        _kindLabels
          ..clear()
          ..addEntries(
            notices.map(
              (RegistryNotice notice) =>
                  MapEntry<String, String>(notice.id, notice.kind),
            ),
          );
        _fromRegistry = true;
        _notices = <FarmerNotice>[
          for (final RegistryNotice notice in notices)
            FarmerNotice(
              id: notice.id,
              kind: NoticeKind.system,
              title: notice.title,
              message: notice.body,
              read: notice.read,
              createdAt: notice.at,
            ),
        ];
        _ready = true;
        _read.addAll(
          notices
              .where((RegistryNotice notice) => notice.read)
              .map((RegistryNotice notice) => notice.id),
        );
      });
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> _markAllRead() async {
    final List<String> ids = <String>[
      for (final FarmerNotice notice in _notices)
        if (!_read.contains(notice.id)) notice.id,
    ];
    if (ids.isEmpty) {
      return;
    }
    setState(() {
      _read.addAll(ids);
      _notices = <FarmerNotice>[
        for (final FarmerNotice notice in _notices)
          if (ids.contains(notice.id)) notice.copyWith(read: true) else notice,
      ];
    });
    if (_fromRegistry) {
      await DaServicesApi(ref.read(apiClientProvider))
          .markAllNotificationsRead();
      return;
    }
    await ref.read(notificationInboxProvider).markAll(ids);
  }

  Future<void> _viewAll() async {
    final Set<String>? read = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute<Set<String>>(
        builder: (_) => NotificationBrowsePage(
          notices: _notices,
          readIds: Set<String>.of(_read),
          kindLabels: Map<String, String>.of(_kindLabels),
          fromRegistry: _fromRegistry,
        ),
      ),
    );
    if (!mounted || read == null) {
      return;
    }
    setState(() => _read.addAll(read));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationInboxProvider);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    final List<FarmerNotice> visible = <FarmerNotice>[
      for (final FarmerNotice notice in _notices)
        if (!_unreadOnly || !_read.contains(notice.id)) notice,
    ];
    final _NoticeGroups groups = _groupNotices(visible, now, _limit);

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.notifications, showReadScreen: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppChoiceChip(
                      label: l10n.notifFilterAll,
                      selected: !_unreadOnly,
                      onTap: () => setState(() => _unreadOnly = false),
                    ),
                    const SizedBox(width: 8),
                    AppChoiceChip(
                      label: l10n.notifUnread,
                      selected: _unreadOnly,
                      onTap: () => setState(() => _unreadOnly = true),
                    ),
                    const Spacer(),
                    Flexible(
                      child: GestureDetector(
                        onTap: _markAllRead,
                        behavior: HitTestBehavior.opaque,
                        child: Text(
                          l10n.notifMarkAllRead,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: _greenAction,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (!_ready)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ListShimmer(
                      key: Key('notifications-shimmer'),
                      rows: 5,
                    ),
                  )
                else if (groups.window.isEmpty)
                  EmptyState(
                    icon: Icons.notifications_none,
                    title: l10n.notifEmptyTitle,
                    message: l10n.notifEmptyMessage,
                  )
                else ...<Widget>[
                  ..._section(
                    l10n.notifSectionToday,
                    groups.today,
                    l10n,
                    now,
                    showKind: false,
                  ),
                  ..._section(
                    l10n.notifSectionEarlier,
                    groups.earlier,
                    l10n,
                    now,
                    showKind: false,
                  ),
                  if (groups.more)

                    Center(
                      child: GestureDetector(
                        onTap: () => setState(() => _limit += _previewSize),
                        behavior: HitTestBehavior.opaque,
                        child: Text(
                          l10n.notifLoadMore,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: _greenAction,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: FilledButton(
                key: const Key('notifications-view-all'),
                onPressed: _viewAll,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onFilled,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                child: Text(l10n.notifViewAll),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _section(
    String title,
    List<FarmerNotice> notices,
    AppLocalizations l10n,
    DateTime now, {
    required bool showKind,
  }) {
    if (notices.isEmpty) {
      return const <Widget>[];
    }
    return <Widget>[
      _SectionLabel(title),
      const SizedBox(height: 8),
      for (final FarmerNotice notice in notices) ...<Widget>[
        _NoticeCard(
          notice: notice,
          kindLabel: _label(l10n, notice),
          when: _when(l10n, notice.createdAt, now),
          unread: !_read.contains(notice.id),
          showKind: showKind,
          onTap: () => _open(notice),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }

  String _label(AppLocalizations l10n, FarmerNotice notice) {
    final String kind = _kindLabels[notice.id] ?? '';
    if (kind.isNotEmpty) {
      return kind;
    }
    return noticeKindLabel(l10n, notice.kind);
  }

  void _open(FarmerNotice notice) {
    setState(() => _read.add(notice.id));
    _pushNotice(
      context,
      ref,
      notice,
      registryKind: _kindLabels[notice.id] ?? '',
    );
  }
}

class _NoticeGroups {
  const _NoticeGroups({
    required this.today,
    required this.earlier,
    required this.window,
    required this.more,
  });

  final List<FarmerNotice> today;
  final List<FarmerNotice> earlier;
  final List<FarmerNotice> window;
  final bool more;
}

_NoticeGroups _groupNotices(
  List<FarmerNotice> notices,
  DateTime now,
  int limit,
) {
  final List<FarmerNotice> today = <FarmerNotice>[
    for (final FarmerNotice notice in notices)
      if (_isToday(notice.createdAt, now)) notice,
  ];
  final List<FarmerNotice> earlier = <FarmerNotice>[
    for (final FarmerNotice notice in notices)
      if (!_isToday(notice.createdAt, now)) notice,
  ];
  final List<FarmerNotice> ordered = <FarmerNotice>[...today, ...earlier];
  final int shown = limit < ordered.length ? limit : ordered.length;
  final List<FarmerNotice> window = ordered.take(shown).toList();
  return _NoticeGroups(
    today: <FarmerNotice>[
      for (final FarmerNotice notice in window)
        if (_isToday(notice.createdAt, now)) notice,
    ],
    earlier: <FarmerNotice>[
      for (final FarmerNotice notice in window)
        if (!_isToday(notice.createdAt, now)) notice,
    ],
    window: window,
    more: ordered.length > window.length,
  );
}

/// Full notification list opened from View all Notifications.
class NotificationBrowsePage extends ConsumerStatefulWidget {
  const NotificationBrowsePage({
    super.key,
    required this.notices,
    required this.readIds,
    required this.kindLabels,
    required this.fromRegistry,
  });

  final List<FarmerNotice> notices;
  final Set<String> readIds;
  final Map<String, String> kindLabels;
  final bool fromRegistry;

  @override
  ConsumerState<NotificationBrowsePage> createState() =>
      _NotificationBrowsePageState();
}

class _NotificationBrowsePageState
    extends ConsumerState<NotificationBrowsePage> {
  final TextEditingController _search = TextEditingController();
  late List<FarmerNotice> _notices = widget.notices;
  late final Set<String> _read = Set<String>.of(widget.readIds);
  bool _closed = false;
  bool _unreadOnly = false;
  String? _type;
  _NoticeWindow _window = _NoticeWindow.any;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _close() {
    if (_closed || !mounted) {
      return;
    }
    _closed = true;
    Navigator.of(context).pop(Set<String>.of(_read));
  }

  Future<void> _markAllRead() async {
    final List<String> ids = <String>[
      for (final FarmerNotice notice in _notices)
        if (!_read.contains(notice.id)) notice.id,
    ];
    if (ids.isEmpty) {
      return;
    }
    setState(() {
      _read.addAll(ids);
      _notices = <FarmerNotice>[
        for (final FarmerNotice notice in _notices)
          if (ids.contains(notice.id)) notice.copyWith(read: true) else notice,
      ];
    });
    if (widget.fromRegistry) {
      await DaServicesApi(ref.read(apiClientProvider))
          .markAllNotificationsRead();
      return;
    }
    await ref.read(notificationInboxProvider).markAll(ids);
  }

  String _label(AppLocalizations l10n, FarmerNotice notice) {
    final String kind = widget.kindLabels[notice.id] ?? '';
    if (kind.isNotEmpty) {
      return kind;
    }
    return noticeKindLabel(l10n, notice.kind);
  }

  bool _matches(FarmerNotice notice, String query, DateTime now) {
    final String kind = _label(AppLocalizations.of(context), notice);
    if (_type != null && kind.toLowerCase() != _type!.toLowerCase()) {
      return false;
    }
    if (!_inWindow(notice.createdAt, now)) {
      return false;
    }
    if (query.isEmpty) {
      return true;
    }
    return <String>[
      notice.title,
      notice.message,
      kind,
    ].join(' ').toLowerCase().contains(query);
  }

  bool _inWindow(String raw, DateTime now) {
    if (_window == _NoticeWindow.any) {
      return true;
    }
    final DateTime? at = DateTime.tryParse(raw)?.toLocal();
    if (at == null) {
      return false;
    }
    final DateTime day = DateTime(at.year, at.month, at.day);
    final DateTime today = DateTime(now.year, now.month, now.day);
    return switch (_window) {
      _NoticeWindow.today => day == today,
      _NoticeWindow.last7 => !day.isBefore(
        today.subtract(const Duration(days: 6)),
      ),
      _NoticeWindow.last30 => !day.isBefore(
        today.subtract(const Duration(days: 29)),
      ),
      _NoticeWindow.any => true,
    };
  }

  String _windowLabel(AppLocalizations l10n) {
    return switch (_window) {
      _NoticeWindow.today => l10n.visitsToday,
      _NoticeWindow.last7 => l10n.notifLast7,
      _NoticeWindow.last30 => l10n.notifLast30,
      _NoticeWindow.any => l10n.notifAnyTime,
    };
  }

  _NoticeWindow _windowFor(AppLocalizations l10n, String label) {
    if (label == l10n.visitsToday) {
      return _NoticeWindow.today;
    }
    if (label == l10n.notifLast7) {
      return _NoticeWindow.last7;
    }
    if (label == l10n.notifLast30) {
      return _NoticeWindow.last30;
    }
    return _NoticeWindow.any;
  }

  void _open(FarmerNotice notice) {
    setState(() => _read.add(notice.id));
    _pushNotice(
      context,
      ref,
      notice,
      registryKind: widget.kindLabels[notice.id] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final DateTime now = DateTime.now();
    final List<FarmerNotice> matched = <FarmerNotice>[
      for (final FarmerNotice notice in _notices)
        if (_matches(notice, query, now)) notice,
    ];
    final int unreadCount = matched
        .where((FarmerNotice notice) => !_read.contains(notice.id))
        .length;
    final List<FarmerNotice> visible = <FarmerNotice>[
      for (final FarmerNotice notice in matched)
        if (!_unreadOnly || !_read.contains(notice.id)) notice,
    ];
    final _NoticeGroups groups = _groupNotices(visible, now, visible.length);
    final List<String> types = <String>[];
    for (final FarmerNotice notice in _notices) {
      final String kind = _label(l10n, notice);
      if (kind.isNotEmpty && !types.contains(kind)) {
        types.add(kind);
      }
    }

    return PopScope<Set<String>>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Set<String>? result) {
        if (didPop) {
          return;
        }
        _close();
      },
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(
              title: l10n.notifications,
              showReadScreen: false,
              onBack: _close,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: <Widget>[
                  _Intro(
                    title: l10n.notifications,
                    subtitle: l10n.notifIntro,
                    markAll: l10n.notifMarkAllRead,
                    onMarkAll: _markAllRead,
                  ),
                  const SizedBox(height: 12),
                  ListenableBuilder(
                    listenable: _search,
                    builder: (BuildContext context, Widget? _) {
                      final bool filled = AppFieldStyle.hasText(_search.text);
                      return TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        style: AppFieldStyle.textStyle(filled, fontSize: 14),
                        decoration: AppFieldStyle.decoration(
                          filled: filled,
                          hintText: l10n.notifSearchHint,
                          prefixIcon: Icon(
                            Icons.search,
                            size: 20,
                            color: AppFieldStyle.ink(filled),
                          ),
                          suffixIcon: SearchClearButton(
                            controller: _search,
                            onCleared: () => setState(() {}),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _DropField(
                          label: _type ?? l10n.notifAllTypes,
                          filled: _type != null,
                          options: <String>[l10n.notifAllTypes, ...types],
                          onSelected: (String value) => setState(() {
                            _type = value == l10n.notifAllTypes ? null : value;
                          }),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DropField(
                          label: _windowLabel(l10n),
                          filled: _window != _NoticeWindow.any,
                          options: <String>[
                            l10n.notifAnyTime,
                            l10n.visitsToday,
                            l10n.notifLast7,
                            l10n.notifLast30,
                          ],
                          onSelected: (String value) => setState(() {
                            _window = _windowFor(l10n, value);
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      AppChoiceChip(
                        label: l10n.notifFilterAll,
                        selected: !_unreadOnly,
                        onTap: () => setState(() => _unreadOnly = false),
                      ),
                      const SizedBox(width: 8),
                      AppChoiceChip(
                        label: l10n.notifUnread,
                        selected: _unreadOnly,
                        onTap: () => setState(() => _unreadOnly = true),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          l10n.notifSummary(matched.length, unreadCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.visitGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (groups.window.isEmpty)
                    EmptyState(
                      icon: Icons.notifications_none,
                      title: l10n.notifEmptyTitle,
                      message: l10n.notifEmptyMessage,
                    )
                  else ...<Widget>[
                    if (groups.today.isNotEmpty) ...<Widget>[
                      _SectionLabel(l10n.notifSectionToday),
                      const SizedBox(height: 8),
                      for (final FarmerNotice notice
                          in groups.today) ...<Widget>[
                        _NoticeCard(
                          notice: notice,
                          kindLabel: _label(l10n, notice),
                          when: _when(l10n, notice.createdAt, now),
                          unread: !_read.contains(notice.id),
                          showKind: true,
                          onTap: () => _open(notice),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                    if (groups.earlier.isNotEmpty) ...<Widget>[
                      _SectionLabel(l10n.notifSectionEarlier),
                      const SizedBox(height: 8),
                      for (final FarmerNotice notice
                          in groups.earlier) ...<Widget>[
                        _NoticeCard(
                          notice: notice,
                          kindLabel: _label(l10n, notice),
                          when: _when(l10n, notice.createdAt, now),
                          unread: !_read.contains(notice.id),
                          showKind: true,
                          onTap: () => _open(notice),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _NoticeWindow { any, today, last7, last30 }

bool _isToday(String raw, DateTime now) {
  final DateTime? at = DateTime.tryParse(raw)?.toLocal();
  if (at == null) {
    return false;
  }
  return at.year == now.year && at.month == now.month && at.day == now.day;
}

String _when(AppLocalizations l10n, String raw, DateTime now) {
  final DateTime? parsed = DateTime.tryParse(raw)?.toLocal();
  if (parsed == null) {
    return raw;
  }
  final Duration age = now.difference(parsed);
  if (!age.isNegative && age.inMinutes < 1) {
    return l10n.notifJustNow;
  }
  if (!age.isNegative && _isToday(raw, now)) {
    if (age.inHours < 1) {
      return age.inMinutes == 1
          ? l10n.notifMinuteAgo
          : l10n.notifMinutesAgo(age.inMinutes);
    }
    return age.inHours == 1
        ? l10n.notifHourAgo
        : l10n.notifHoursAgo(age.inHours);
  }
  const List<String> weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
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
  final int hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
  final String minute = parsed.minute.toString().padLeft(2, '0');
  final String suffix = parsed.hour >= 12 ? 'PM' : 'AM';
  return '${weekdays[parsed.weekday - 1]}, ${parsed.day} ${months[parsed.month - 1]}, $hour:$minute $suffix';
}

void _pushNotice(
  BuildContext context,
  WidgetRef ref,
  FarmerNotice notice, {
  required String registryKind,
}) {
  final Widget page;
  if (registryKind.isNotEmpty) {
    final Widget? service = pageForRegistryNotice(
      kind: registryKind,
      title: notice.title,
      message: notice.message,
    );
    if (service == null) {
      return;
    }
    page = service;
  } else {
    unawaited(ref.read(notificationInboxProvider).markRead(notice.id));
    page = switch (notice.kind) {
      NoticeKind.weather => const WeatherAlertsPage(),
      NoticeKind.credit => const CreditHomePage(),
      NoticeKind.market => const MarketHomePage(),
      NoticeKind.consents => const ConsentsHomePage(),
      NoticeKind.system => const SettingsPage(),
    };
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: notice.kind == NoticeKind.credit
          ? const RouteSettings(name: CreditHomePage.routeName)
          : null,
      builder: (_) => page,
    ),
  );
}

/// Screen for a registry notification. The kind wins, then the title.
Widget? pageForRegistryNotice({
  required String kind,
  required String title,
  required String message,
}) {
  final String text = '$kind $title $message'.toLowerCase();
  final String normalized = kind.trim().toLowerCase().replaceAll('_', ' ');
  if (text.contains('survey')) {
    return const SurveyPage();
  }
  if (text.contains('broadcast')) {
    return const BroadcastPage();
  }
  if (text.contains('grievance')) {
    return const DaGrievanceQueuePage();
  }
  if (text.contains('knowledge') || text.contains('library')) {
    return const LibraryHomePage();
  }
  if (text.contains('visit')) {
    return const VisitListPage();
  }
  if (text.contains('assign')) {
    return const FarmerAssignmentsPage();
  }
  if (text.contains('family') ||
      text.contains('qualification') ||
      text.contains('certificate') ||
      text.contains('demographic') ||
      text.contains('profile') ||
      normalized == 'approval') {
    return const DaChangeRequestsPage();
  }
  if (text.contains('team')) {
    return const MyTeamPage();
  }
  if (text.contains('model farmer') || text.contains('beneficiar')) {
    return const BeneficiariesPage();
  }
  if (text.contains('farmer')) {
    return const MyFarmersPage();
  }
  if (text.contains('weather')) {
    return const WeatherAlertsPage();
  }
  if (text.contains('market') || text.contains('price')) {
    return const MarketHomePage();
  }
  if (text.contains('credit') || text.contains('loan')) {
    return const CreditHomePage();
  }
  if (text.contains('consent')) {
    return const ConsentsHomePage();
  }
  if (normalized == 'task') {
    return const SurveyPage();
  }
  return switch (serviceIdForNoticeKind(kind)) {
    'broadcast' => const BroadcastPage(),
    'survey' => const SurveyPage(),
    'grievances' => const DaGrievanceQueuePage(),
    'knowledge' => const LibraryHomePage(),
    'teams' => const MyTeamPage(),
    'farmers' => const MyFarmersPage(),
    'beneficiaries' => const BeneficiariesPage(),
    _ => null,
  };
}

bool _peopleNotice(String kind, String title) {
  final String haystack = '$kind $title'.toLowerCase();
  return haystack.contains('farmer') || haystack.contains('assign');
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppText.listSubtitle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.title,
    required this.subtitle,
    required this.markAll,
    required this.onMarkAll,
  });

  final String title;
  final String subtitle;
  final String markAll;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.homeCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.greenBackground,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox.square(
                    dimension: 42,
                    child: Icon(
                      Icons.notifications_none,
                      color: AppColors.visitGreen,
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
                        title,
                        style: AppText.listTitle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppText.listSubtitle.copyWith(
                          fontSize: 13,
                          color: AppColors.visitGreen,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.buttonBorder),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                _OutlineButton(
                  onTap: onMarkAll,
                  child: Text(
                    markAll,
                    style: AppText.listTitle.copyWith(
                      fontSize: 13,
                      color: AppColors.visitGreen,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: AppColors.homeCardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: child,
        ),
      ),
    );
  }
}

class _DropField extends StatelessWidget {
  const _DropField({
    required this.label,
    required this.options,
    required this.onSelected,
    this.filled = false,
  });

  final String label;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<String>>[
          for (final String option in options)
            PopupMenuItem<String>(value: option, child: Text(option)),
        ];
      },
      child: DecoratedBox(
        decoration: AppFieldStyle.box(filled),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFieldStyle.textStyle(filled, fontSize: 14),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: AppColors.body),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.kindLabel,
    required this.when,
    required this.unread,
    required this.onTap,
    required this.showKind,
  });

  final FarmerNotice notice;
  final String kindLabel;
  final String when;
  final bool unread;
  final bool showKind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool people = _peopleNotice(kindLabel, notice.title);
    final Color pillInk = people
        ? AppColors.visitGreen
        : const Color(0xFF3558C8);
    final Color pillFill = people
        ? AppColors.greenBackground
        : const Color(0xFFE7EEFB);
    return Semantics(
      button: true,
      label: notice.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.homeCardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.greenBackground,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox.square(
                    dimension: 42,
                    child: Icon(
                      people
                          ? Icons.people_alt_outlined
                          : Icons.warning_amber_rounded,
                      color: people
                          ? const Color(0xFF3B6FD8)
                          : const Color(0xFFD4A017),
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
                        notice.title,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      if (notice.message.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          notice.message,
                          style: AppText.listSubtitle.copyWith(height: 1.35),
                        ),
                      ],
                      if (when.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          when,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                      if (showKind && kindLabel.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: pillFill,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(8),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              kindLabel,
                              style: AppText.listTitle.copyWith(
                                fontSize: 12,
                                color: pillInk,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (unread) ...<Widget>[
                  const SizedBox(width: 8),
                  const DecoratedBox(
                    key: Key('notice-unread'),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: 8),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
