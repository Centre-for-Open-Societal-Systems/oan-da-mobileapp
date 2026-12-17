import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../surveys/presentation/survey_page.dart';
import '../../profile/application/farmer_profile.dart';
import '../../profile/application/remote_profile.dart';
import '../../profile/presentation/profile_page.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import 'home_attendance.dart';
import '../../notifications/presentation/notifications_page.dart';
import '../../settings/application/app_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../grievances/presentation/da_grievance_queue_page.dart';
import '../../broadcast/presentation/broadcast_page.dart';
import '../../library/presentation/library_home_page.dart';
import '../../reports/domain/report_farmer.dart';
import '../../reports/presentation/report_page.dart';
import '../../visits/presentation/visit_list_page.dart';
import '../../visits/presentation/visit_planner_page.dart';
import 'sync_queue_page.dart';
import '../../farmers/presentation/beneficiaries_page.dart';
import '../../farmers/presentation/my_farmers_page.dart';
import '../../teams/presentation/my_team_page.dart';
import '../../da/application/da_home.dart';
import '../../da/data/da_services.dart';
import 'summary_range_dialog.dart';
import '../domain/home_dashboard.dart';
import '../application/home_providers.dart';

/// Development-agent home. Copy comes from [homeDashboardProvider].
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  static const Key servicesKey = Key('home-services');

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _editingSearch = false;
  DateTime? _checkedIn;
  DateTime? _checkedOut;
  Map<String, int> _unread = const <String, int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await ref.read(daHomeProvider.future);
      if (!mounted) {
        return;
      }
      await _loadAttendance();
      await _loadUnread();
    });
  }

  Future<void> _loadUnread() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .notifications(limit: 500);
      if (!mounted || !result.ok) {
        return;
      }
      setState(() {
        _unread = unreadServiceCounts(registryNoticesFromResponse(result.json));
      });
    } on Object {
      return;
    }
  }

  Future<void> _loadAttendance() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .attendanceToday();
      debugPrint(
        'GET /v1/da-services/attendance-punches/today '
        '${result.statusCode} ${result.body}',
      );
      if (!mounted || !result.ok) {
        return;
      }
      _applyAttendance(attendanceTodayFromResponse(result.json));
    } on Object catch (error) {
      debugPrint('GET /v1/da-services/attendance-punches/today failed: $error');
      return;
    }
  }

  void _applyAttendance(AttendanceToday? today) {
    if (!mounted || today == null) {
      return;
    }
    if (today.punchOut) {
      setState(() {
        _checkedIn = today.punchedAt ?? DateTime.now();
        _checkedOut = null;
      });
      return;
    }
    if (today.punchIn) {
      setState(() {
        _checkedIn = null;
        _checkedOut = null;
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _pickSummaryRange(SummarySpan span) async {
    final SummarySpan? next = await showSummaryRangeDialog(context, span);
    if (next == null || !mounted) {
      return;
    }
    await ref.read(daHomeProvider.notifier).applySpan(next);
  }

  Future<void> _checkIn() async {
    final bool? confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AttendancePromptPage(checkingIn: true),
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    if (!await _recordPunch(checkingIn: true) || !mounted) {
      return;
    }
    if (_checkedIn != null) {
      return;
    }
    setState(() {
      _checkedIn = DateTime.now();
      _checkedOut = null;
    });
  }

  Future<void> _checkOut() async {
    final DateTime? started = _checkedIn;
    if (started == null) {
      return;
    }
    final bool? confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AttendancePromptPage(checkingIn: false),
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    if (!await _recordPunch(checkingIn: false) || !mounted) {
      return;
    }
    final DateTime ended = DateTime.now();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            AttendanceRecordedPage(checkedIn: started, checkedOut: ended),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _checkedOut = ended);
  }

  /// Posts the punch when the registry is reachable. Offline keeps the
  /// existing on-phone check-in and check-out.
  Future<bool> _recordPunch({required bool checkingIn}) async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return true;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return true;
    }
    final DateTime now = DateTime.now();
    final AttendancePlace place = await _punchPlace(account);
    final Map<String, Object?> body = <String, Object?>{
      'action': checkingIn ? 'Punch In' : 'Punch Out',
      'punched_date': formatIsoDate(now),
      'punched_time': _punchClock(now),
      'region': place.region,
      'zone': place.zone,
      'woreda': place.woreda,
      'lat': 0.0,
      'lng': 0.0,
    };
    if (checkingIn) {
      body['kebele'] = place.kebele;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .punchAttendance(body);
      debugPrint(
        'POST /v1/da-services/attendance-punches '
        '${result.statusCode} ${result.body}',
      );
      if (!mounted) {
        return false;
      }
      if (!result.ok) {
        final String message = result.message ?? '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isEmpty
                  ? AppLocalizations.of(context).somethingWentWrong
                  : message,
            ),
          ),
        );
        return false;
      }
    } on Object catch (error) {
      debugPrint('POST /v1/da-services/attendance-punches failed: $error');
      return false;
    }
    await _loadAttendance();
    return true;
  }

  Future<AttendancePlace> _punchPlace(LocalAccount account) async {
    final DaHomeSnapshot? live = ref.read(daHomeProvider).value;
    String region = account.region;
    String woreda = account.woreda;
    String kebele = account.kebele;
    if (region.isEmpty) {
      region = live?.region ?? '';
    }
    if (woreda.isEmpty) {
      woreda = live?.woreda ?? '';
    }
    if (kebele.isEmpty) {
      kebele = live?.kebele ?? '';
    }
    String zone = _zoneCode(woreda);
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .profileMe();
      if (result.ok) {
        final AttendancePlace profile = attendancePlaceFromProfile(result.json);
        if (profile.region.isNotEmpty) {
          region = profile.region;
        }
        if (profile.zone.isNotEmpty) {
          zone = profile.zone;
        }
        if (profile.woreda.isNotEmpty) {
          woreda = profile.woreda;
        }
        if (profile.kebele.isNotEmpty) {
          kebele = profile.kebele;
        }
      }
    } on Object {
      zone = _zoneCode(woreda);
    }
    return AttendancePlace(
      region: region,
      zone: zone,
      woreda: woreda,
      kebele: kebele,
    );
  }

  void _open(String id) {
    final Widget? page = switch (id) {
      'crop' => const ReportPage(kind: ReportKind.crop),
      'livestock' => const ReportPage(kind: ReportKind.livestock),
      'visit' => const VisitPlannerPage(),
      'visits' => const VisitListPage(),
      'sync' => const SyncQueuePage(),
      'farmers' => const MyFarmersPage(),
      'beneficiaries' => const BeneficiariesPage(),
      'grievances' => const DaGrievanceQueuePage(),
      'teams' => const MyTeamPage(),
      'knowledge' => const LibraryHomePage(),
      'broadcast' => const BroadcastPage(),
      'survey' => const SurveyPage(),
      'profile' => const FarmerProfilePage(),
      'notifications' => const NotificationsPage(),
      'account' => const FarmerProfilePage(),
      _ => null,
    };
    if (page == null || !mounted) {
      return;
    }
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page))
        .then((_) {
          if (mounted) {
            _loadUnread();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final HomeDashboard home = ref.watch(homeDashboardProvider);
    final DaHomeSnapshot? live = ref.watch(daHomeProvider).value;
    final int columns = ref.watch(appPreferencesProvider).homeColumns;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final bool signedIn =
        ref.watch(localAccountProvider).value?.token.isNotEmpty ?? false;
    final String liveName = live?.agentName.trim() ?? '';
    final String savedName = _signedInName(ref);
    final bool usingSample = liveName.isEmpty && savedName.isEmpty;
    final String name = liveName.isNotEmpty
        ? liveName
        : (savedName.isNotEmpty ? savedName : home.agentName);
    final String savedPlace = _savedPlace(ref);
    final String woreda = live?.woreda.trim() ?? '';
    final String kebele = live?.kebele.trim() ?? '';
    final String place = woreda.isNotEmpty
        ? woreda
        : (savedPlace.isNotEmpty
              ? savedPlace
              : (usingSample ? home.agentPlace : ''));
    final String kebeleLine = kebele.isNotEmpty
        ? l10n.placeKebele(_withoutKind(kebele, 'kebele'))
        : (savedPlace.isNotEmpty
              ? savedPlace
              : (usingSample ? home.agentKebele : ''));
    final String role = live?.roleLabel.trim() ?? '';
    final String roleLine = role.isEmpty
        ? (place.isEmpty ? '' : l10n.agentRole(place))
        : (place.isEmpty ? role : '$role · $place');
    final String agenda = <String>[
      _shortDay(DateTime.now(), Localizations.localeOf(context)),
      if (kebeleLine.isNotEmpty) kebeleLine,
      home.season,
    ].join(' · ');
    final List<DaPlanItem> plan = live?.plan ?? const <DaPlanItem>[];
    final SummarySpan span = live?.span ?? SummarySpan.last30;
    final List<AgentAction> actions = <AgentAction>[
      for (final AgentAction action in home.actions)
        if (_hits(query, <String>[action.title, action.subtitle])) action,
    ];
    final List<AgentService> services = <AgentService>[
      for (final AgentService service in home.services)
        if (_hits(query, <String>[service.label]))
          AgentService(
            id: service.id,
            asset: service.asset,
            label: service.label,
            badge: (_unread[service.id] ?? 0) > 0 ? _unread[service.id] : null,
          ),
    ];
    final bool searching = query.isNotEmpty;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkPage
          : AppColors.homeBackground,
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCard
                : AppColors.homeBackground,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        image: true,
                        label: l10n.navHome,
                        child: Image.asset(
                          AppImages.logo,
                          height: 30,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.toggleOff
                        : AppColors.homeCardBorder,
                  ),
                ],
              ),
            ),
          ),
          _HomeToolbar(
            hint: home.searchHint,
            controller: _search,
            focusNode: _searchFocus,
            editing: _editingSearch,
            notificationsLabel: home.notificationsLabel,
            profileLabel: home.profileLabel,
            onActivate: () => setState(() => _editingSearch = true),
            onChanged: (_) => setState(() {}),
            onFinish: () => setState(() => _editingSearch = false),
            onNotifications: () => _open('notifications'),
            onProfile: () => _open('account'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _AgentCard(
                          initials: _initials(name),
                          name: name,
                          role: roleLine,
                          agenda: agenda,
                          onTap: () => _open('profile'),
                        ),
                        if (!searching) ...<Widget>[
                          const SizedBox(height: 12),
                          HomeAttendanceCard(
                            checkedIn: _checkedIn,
                            checkedOut: _checkedOut,
                            onCheckIn: _checkIn,
                            onCheckOut: _checkOut,
                            onTimeSheet: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AttendanceHistoryPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          _SummaryRangeButton(
                            label: summarySpanHeading(l10n, span),
                            onTap: () => _pickSummaryRange(span),
                          ),
                          const SizedBox(height: 8),
                          _SummaryCards(
                            stats: home.stats,
                            summary: live?.summary,
                            signedIn: signedIn,
                          ),
                          const SizedBox(height: 18),
                          _PlanCard(
                            title: home.planTitle,
                            action: home.viewCalendar,
                            emptyTitle: home.planEmptyTitle,
                            emptyBody: home.planEmptyBody,
                            items: plan,
                            onAction: () => _open('visit'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (services.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _Kicker(home.servicesTitle),
                          const SizedBox(height: 8),
                          _ServiceBoard(
                            key: DashboardPage.servicesKey,
                            items: services,
                            columns: columns,
                            onTap: (AgentService service) => _open(service.id),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (actions.isNotEmpty ||
                      (searching &&
                          actions.isEmpty &&
                          services.isEmpty)) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (actions.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 18),
                            _Kicker(home.actionsTitle),
                            const SizedBox(height: 8),
                            for (
                              int index = 0;
                              index < actions.length;
                              index++
                            ) ...<Widget>[
                              _ActionTile(
                                action: actions[index],
                                onTap: () => _open(actions[index].id),
                              ),
                              if (index != actions.length - 1)
                                const SizedBox(height: 10),
                            ],
                          ],
                          if (searching &&
                              actions.isEmpty &&
                              services.isEmpty) ...<Widget>[
                            const SizedBox(height: 28),
                            Text(
                              home.searchEmpty,
                              textAlign: TextAlign.center,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _hits(String query, List<String> fields) {
  if (query.isEmpty) {
    return true;
  }
  for (final String field in fields) {
    if (field.toLowerCase().contains(query)) {
      return true;
    }
  }
  return false;
}

class _HomeToolbar extends StatelessWidget {
  const _HomeToolbar({
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.editing,
    required this.notificationsLabel,
    required this.profileLabel,
    required this.onActivate,
    required this.onChanged,
    required this.onFinish,
    required this.onNotifications,
    required this.onProfile,
  });

  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool editing;
  final String notificationsLabel;
  final String profileLabel;
  final VoidCallback onActivate;
  final ValueChanged<String> onChanged;
  final VoidCallback onFinish;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final BorderSide outline = BorderSide(
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.toggleOff
          : AppColors.homeCardBorder,
    );
    final bool searching = AppFieldStyle.hasText(controller.text);
    final BoxDecoration search = AppFieldStyle.box(searching);
    final BoxDecoration profile = BoxDecoration(
      color: AppTone.card,
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      border: Border.fromBorderSide(outline),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: DecoratedBox(
              decoration: search,
              child: editing
                  ? TextField(
                      controller: controller,
                      focusNode: focusNode,
                      autofocus: true,
                      onChanged: onChanged,
                      onTapOutside: (_) {
                        focusNode.unfocus();
                        onFinish();
                      },
                      onSubmitted: (_) => onFinish(),
                      textInputAction: TextInputAction.search,
                      style: AppFieldStyle.textStyle(searching),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: AppFieldStyle.textStyle(false),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppFieldStyle.ink(searching),
                          size: 22,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 48,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    )
                  : GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onActivate,
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          children: <Widget>[
                            const SizedBox(width: 14),
                            Icon(Icons.search, color: AppTone.muted, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                controller.text.trim().isEmpty
                                    ? hint
                                    : controller.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: controller.text.trim().isEmpty
                                    ? AppText.listSubtitle.copyWith(
                                        fontSize: 15,
                                      )
                                    : AppText.listTitle.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          AccessibleTapTarget(
            semanticLabel: notificationsLabel,
            tooltip: notificationsLabel,
            onTap: onNotifications,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTone.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.toggleOff),
              ),
              child: const SizedBox.square(
                dimension: 48,
                child: Center(child: HomeGlyph(AppImages.daMessages, size: 28)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AccessibleTapTarget(
            semanticLabel: profileLabel,
            tooltip: profileLabel,
            onTap: onProfile,
            child: DecoratedBox(
              decoration: profile,
              child: const SizedBox(
                height: 48,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      HomeGlyph(AppImages.daSelfService, size: 28),
                      SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.body,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.initials,
    required this.name,
    required this.role,
    required this.agenda,
    required this.onTap,
  });

  final String initials;
  final String name;
  final String role;
  final String agenda;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: role.isEmpty ? name : '$name, $role',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: _cardDecoration(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.greenBackground,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: Text(
                            initials,
                            style: AppText.listTitle.copyWith(
                              color: AppColors.primary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listTitle.copyWith(fontSize: 16),
                          ),
                          if (role.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              role,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.listSubtitle.copyWith(
                                color: homeSubtitle(context),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.homeCardBorder,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    agenda,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(
                      color: homeSubtitle(context),
                      fontSize: 13,
                    ),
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

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({
    required this.stats,
    required this.summary,
    required this.signedIn,
  });

  final List<SummaryStat> stats;
  final DaSummary? summary;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    const int columns = 2;
    return Column(
      children: <Widget>[
        for (int start = 0; start < stats.length; start += columns) ...<Widget>[
          if (start != 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (
                  int index = start;
                  index < start + columns && index < stats.length;
                  index++
                ) ...<Widget>[
                  if (index != start) const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      stat: stats[index],
                      summary: summary,
                      signedIn: signedIn,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.stat,
    required this.summary,
    required this.signedIn,
  });

  final SummaryStat stat;
  final DaSummary? summary;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = AppText.listTitle.copyWith(
      fontSize: 13,
      height: 1.25,
      fontWeight: FontWeight.w500,
      color: homeSubtitle(context),
    );
    // Two-line slot keeps counts and icons on one line when a label wraps.
    final double labelHeight =
        MediaQuery.textScalerOf(context).scale(13) * 1.25 * 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.homeCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 40,
              height: 40,
              child: Center(child: HomeGlyph(stat.asset, size: 40)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      _summaryValue(stat, summary, signedIn),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.pageTitle.copyWith(
                        fontSize: 28,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: labelHeight,
                    width: double.infinity,
                    child: ClipRect(
                      child: Text(
                        stat.label,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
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

String _summaryValue(SummaryStat stat, DaSummary? summary, bool signedIn) {
  if (summary == null) {
    if (stat.id == 'visits' ||
        stat.id == 'followups' ||
        stat.id == 'advisories' ||
        stat.id == 'grievances') {
      return '0';
    }
    return signedIn ? '—' : stat.value;
  }
  switch (stat.id) {
    case 'visits':
      return '${summary.visitsCompleted}';
    case 'followups':
      return '${summary.followUpsCompleted}';
    case 'advisories':
      return '${summary.advisoriesCompleted}';
    case 'grievances':
      return '${summary.grievancesRaised}';
    default:
      return stat.value;
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.action,
    required this.emptyTitle,
    required this.emptyBody,
    required this.items,
    required this.onAction,
  });

  final String title;
  final String action;
  final String emptyTitle;
  final String emptyBody;
  final List<DaPlanItem> items;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(title, style: AppText.listTitle)),
                Semantics(
                  button: true,
                  label: action,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAction,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            action,
                            style: AppText.listSubtitle.copyWith(
                              color: AppTone.link,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppTone.link,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (items.isEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                emptyTitle,
                style: AppText.listTitle.copyWith(color: AppTone.link),
              ),
              const SizedBox(height: 4),
              Text(
                emptyBody,
                style: AppText.listSubtitle.copyWith(
                  color: homeSubtitle(context),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ] else
              for (final DaPlanItem item in items) _PlanRow(item: item),
          ],
        ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.item});

  final DaPlanItem item;

  @override
  Widget build(BuildContext context) {
    final bool overdue = item.status.toLowerCase() == 'overdue';
    return Padding(
      padding: const EdgeInsets.only(top: 10, right: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 48,
            child: Text(
              item.time,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                if (item.subtitle.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: AppText.listSubtitle.copyWith(
                      color: homeSubtitle(context),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.status.isNotEmpty) ...<Widget>[
            const SizedBox(width: 8),
            Text(
              item.status,
              style: AppText.listTitle.copyWith(
                color: overdue ? AppColors.priceDown : AppColors.primary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action, required this.onTap});

  final AgentAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: action.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: _cardDecoration(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: <Widget>[
                HomeGlyph(action.asset, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(action.title, style: AppText.listTitle),
                      const SizedBox(height: 2),
                      Text(
                        action.subtitle,
                        style: AppText.listSubtitle.copyWith(
                          color: homeSubtitle(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppTone.link),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceBoard extends StatelessWidget {
  const _ServiceBoard({
    super.key,
    required this.items,
    required this.columns,
    required this.onTap,
  });

  final List<AgentService> items;
  final int columns;
  final ValueChanged<AgentService> onTap;

  @override
  Widget build(BuildContext context) {
    final int width = columns < 3 ? 3 : columns;
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < items.length; start += width) {
      final int end = start + width > items.length
          ? items.length
          : start + width;
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: start == 0 ? 0 : 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int index = start; index < end; index++) ...<Widget>[
                if (index != start) const SizedBox(width: 8),
                Expanded(
                  child: _ServiceCard(
                    item: items[index],
                    onTap: () => onTap(items[index]),
                  ),
                ),
              ],
              for (int pad = end - start; pad < width; pad++) ...<Widget>[
                const SizedBox(width: 8),
                const Expanded(child: SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.item, required this.onTap});

  final AgentService item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final int? badge = item.badge != null && item.badge! > 0
        ? item.badge
        : null;
    return Semantics(
      button: true,
      container: true,
      excludeSemantics: true,
      label: badge == null ? item.label : '${item.label}, $badge',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.all(Radius.circular(16)),
            border: Border.fromBorderSide(
              BorderSide(color: AppColors.homeCardBorder),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: 4),
                      Center(child: HomeGlyph(item.asset, size: 40)),
                      const SizedBox(height: 10),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.serviceLabel.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.priceDown,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Center(
                          child: Text(
                            '$badge',
                            style: AppText.serviceLabel.copyWith(
                              color: AppColors.onFilled,
                              fontSize: 11,
                              height: 1.2,
                            ),
                          ),
                        ),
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

class _SummaryRangeButton extends StatelessWidget {
  const _SummaryRangeButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: <Widget>[
            Flexible(
              child: Text(
                label,
                style: AppText.meta.copyWith(
                  color: homeSubtitle(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: homeSubtitle(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Kicker extends StatelessWidget {
  const _Kicker(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppText.meta.copyWith(
        color: homeSubtitle(context),
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppTone.card,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    border: Border.all(color: AppColors.homeCardBorder),
  );
}

String _initials(String name) {
  final List<String> parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return '';
  }
  String letter(String word) {
    final Runes runes = word.runes;
    if (runes.isEmpty) {
      return '';
    }
    return String.fromCharCode(runes.first).toUpperCase();
  }

  if (parts.length == 1) {
    return letter(parts.first);
  }
  return '${letter(parts.first)}${letter(parts.last)}';
}

String _shortDay(DateTime day, Locale locale) {
  const List<String> englishDays = <String>[
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
  const List<String> englishMonths = <String>[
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
  const List<String> amharicDays = <String>[
    'እሑድ',
    'ሰኞ',
    'ማክሰ',
    'ረቡዕ',
    'ሐሙስ',
    'ዓርብ',
    'ቅዳሜ',
  ];
  const List<String> amharicMonths = <String>[
    'ጃንዩ',
    'ፌብሩ',
    'ማርች',
    'ኤፕሪ',
    'ሜይ',
    'ጁን',
    'ጁላይ',
    'ኦገስ',
    'ሴፕቴ',
    'ኦክቶ',
    'ኖቬም',
    'ዲሴም',
  ];
  final bool amharic = locale.languageCode == 'am';
  final List<String> days = amharic ? amharicDays : englishDays;
  final List<String> months = amharic ? amharicMonths : englishMonths;
  return '${days[day.weekday % 7]} ${day.day} ${months[day.month - 1]}';
}

String _punchClock(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
}

String _zoneCode(String woreda) {
  if (RegExp(r'^ET\d{6,}$').hasMatch(woreda)) {
    return woreda.substring(0, woreda.length - 2);
  }
  return '';
}

String _withoutKind(String value, String kind) {
  final String trimmed = value.trim();
  final String lower = trimmed.toLowerCase();
  final String suffix = ' $kind';
  if (lower.endsWith(suffix)) {
    return trimmed.substring(0, trimmed.length - suffix.length).trim();
  }
  return trimmed;
}

String _savedPlace(WidgetRef ref) {
  final ProfileSnapshot? remote = ref.watch(remoteProfileProvider).value;
  final String remotePlace = remote?.dashboard?.place.trim() ?? '';
  if (remotePlace.isNotEmpty) {
    return remotePlace;
  }
  final FarmerProfile? profile = ref.watch(farmerProfileProvider).value;
  if (profile != null && profile.saved) {
    return profile.location.trim();
  }
  return '';
}

/// Signed-in farmer name, or empty when this phone still has the sample greeting.
String _signedInName(WidgetRef ref) {
  final ProfileSnapshot? remote = ref.watch(remoteProfileProvider).value;
  final String dashName = remote?.dashboard?.name.trim() ?? '';
  if (dashName.isNotEmpty) {
    return dashName;
  }
  final String remoteName = remote?.profile?.fullName.trim() ?? '';
  if (remoteName.isNotEmpty) {
    return remoteName;
  }
  final FarmerProfile? profile = ref.watch(farmerProfileProvider).value;
  if (profile != null && profile.saved) {
    final String saved = profile.name.trim();
    if (saved.isNotEmpty) {
      return saved;
    }
  }
  return ref.watch(localAccountProvider).value?.fullName.trim() ?? '';
}
