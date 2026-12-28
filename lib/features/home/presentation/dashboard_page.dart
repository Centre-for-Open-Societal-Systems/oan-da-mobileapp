import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/profile_photo.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../grievances/presentation/da_grievance_queue_page.dart';
import '../../broadcast/presentation/broadcast_page.dart';
import '../../library/presentation/library_home_page.dart';
import '../../reports/domain/report_farmer.dart';
import '../../reports/presentation/report_page.dart';
import '../../visits/presentation/visit_list_page.dart';
import '../../visits/presentation/visit_planner_page.dart';
import 'sync_queue_page.dart';
import '../../farmers/presentation/beneficiaries_page.dart';
import '../../farmers/presentation/farmer_visits_page.dart';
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
  DateTime? _checkedIn;
  DateTime? _checkedOut;
  String _hoursLogged = '';
  String? _attendanceDay;
  Map<String, int> _unread = const <String, int>{};
  String _profileName = '';
  String _profilePhoto = '';
  String _identityKey = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await _loadProfileName();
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

  /// Same registry profile name My profile shows for the signed-in agent.
  Future<void> _loadProfileName() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final String key = _accountKey(account);
    if (!mounted) {
      return;
    }
    if (account == null || account.token.isEmpty) {
      setState(() {
        _identityKey = key;
        _profileName = '';
        _profilePhoto = '';
      });
      return;
    }
    setState(() {
      if (_identityKey != key) {
        _profilePhoto = '';
      }
      _identityKey = key;
      _profileName = account.fullName.trim();
    });
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .myProfile();
      if (!mounted || _identityKey != key || !result.ok) {
        return;
      }
      final DaOwnProfile? profile = daOwnProfileFromResponse(result.json);
      final String name = profile?.fullName.trim() ?? '';
      setState(() {
        _profilePhoto = profile?.photoUrl.trim() ?? '';
        if (name.isNotEmpty) {
          _profileName = name;
        }
      });
    } on Object {
      return;
    }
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
          .notificationsAll();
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
    _rollAttendanceDay();
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    AttendanceToday? today;
    try {
      final ApiResult result = await api.attendanceToday();
      debugPrint(
        'GET /v1/da-services/attendance-punches/today '
        '${result.statusCode} ${result.body}',
      );
      if (result.ok) {
        today = attendanceTodayFromResponse(result.json);
      }
    } on Object catch (error) {
      debugPrint('GET /v1/da-services/attendance-punches/today failed: $error');
    }
    if (!mounted) {
      return;
    }
    final List<AttendancePunch> punches = await _todayPunches(api, account);
    if (!mounted) {
      return;
    }
    final AttendanceDay recorded = attendanceDayFromRecords(
      day: DateTime.now(),
      today: today,
      punches: punches,
    );
    _applyAttendance(recorded);
    if (recorded.canCheckIn) {
      await _applySavedAttendance(account);
      if (!mounted) {
        return;
      }
    }
    final String todayIso = formatIsoDate(DateTime.now());
    String hours = '';
    for (final AttendancePunch punch in punches) {
      if (!punch.punchedDate.startsWith(todayIso)) {
        continue;
      }
      if (punch.checkOut.trim().isNotEmpty &&
          punch.hoursLogged.trim().isNotEmpty) {
        hours = punch.hoursLogged.trim();
      }
    }
    if (!mounted || hours.isEmpty || hours == _hoursLogged) {
      return;
    }
    setState(() => _hoursLogged = hours);
  }

  Future<List<AttendancePunch>> _todayPunches(
    DaServicesApi api,
    LocalAccount account,
  ) async {
    final String saved = registryUserId(account.serverBody);
    final String user = saved.isNotEmpty ? saved : account.email;
    if (user.isEmpty) {
      return const <AttendancePunch>[];
    }
    final String kebele = await _attendanceKebele(api, account);
    final String today = formatIsoDate(DateTime.now());
    try {
      final ApiResult result = await api.attendancePunches(
        user: user,
        fromDate: today,
        toDate: today,
        kebele: kebele,
      );
      debugPrint(
        'GET /v1/da-services/attendance-punches '
        '${result.statusCode} ${result.body}',
      );
      if (!result.ok) {
        return const <AttendancePunch>[];
      }
      return attendancePunchesFromResponse(result.json);
    } on Object catch (error) {
      debugPrint('GET /v1/da-services/attendance-punches failed: $error');
      return const <AttendancePunch>[];
    }
  }

  void _rollAttendanceDay() {
    final String today = formatIsoDate(DateTime.now());
    if (_attendanceDay == today) {
      return;
    }
    _attendanceDay = today;
    if (_checkedIn == null && _checkedOut == null) {
      return;
    }
    if (!mounted) {
      _checkedIn = null;
      _checkedOut = null;
      _hoursLogged = '';
      return;
    }
    setState(() {
      _checkedIn = null;
      _checkedOut = null;
      _hoursLogged = '';
    });
  }

  void _applyAttendance(AttendanceDay day) {
    if (!mounted) {
      return;
    }
    _rollAttendanceDay();
    final AttendanceDay merged = mergeAttendanceDay(
      AttendanceDay(checkedIn: _checkedIn, checkedOut: _checkedOut),
      day,
    );
    setState(() {
      _checkedIn = merged.checkedIn;
      _checkedOut = merged.checkedOut;
    });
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
    _rollAttendanceDay();
    await _loadAttendance();
    if (!mounted || _checkedIn != null || _checkedOut != null) {
      return;
    }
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
    if (_checkedIn != null || _checkedOut != null) {
      return;
    }
    setState(() {
      _checkedIn = DateTime.now();
      _checkedOut = null;
      _attendanceDay = formatIsoDate(DateTime.now());
    });
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (account != null) {
      await _saveAttendance(account);
    }
  }

  Future<void> _checkOut() async {
    _rollAttendanceDay();
    await _loadAttendance();
    if (!mounted) {
      return;
    }
    final DateTime? started = _checkedIn;
    if (started == null || _checkedOut != null) {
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
    final DateTime ended = _checkedOut ?? DateTime.now();
    final DateTime checkedIn = _checkedIn ?? started;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AttendanceRecordedPage(
          checkedIn: checkedIn,
          checkedOut: ended,
          hoursLogged: _todayHours(checkedIn, ended),
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _checkedIn ??= checkedIn;
      _checkedOut = ended;
      _attendanceDay = formatIsoDate(ended);
    });
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (account != null) {
      await _saveAttendance(account);
    }
  }

  String _todayHours(DateTime? started, DateTime? ended) {
    if (_hoursLogged.trim().isNotEmpty) {
      return _hoursLogged.trim();
    }
    if (started == null || ended == null) {
      return '';
    }
    return workedHoursLabel(started, ended);
  }

  /// Posts the punch when the registry is reachable. Offline keeps the
  /// existing on-phone check-in and check-out.
  Future<bool> _recordPunch({required bool checkingIn}) async {
    _rollAttendanceDay();
    await _loadAttendance();
    if (!mounted) {
      return false;
    }
    if (checkingIn && (_checkedIn != null || _checkedOut != null)) {
      return false;
    }
    if (!checkingIn && (_checkedIn == null || _checkedOut != null)) {
      return false;
    }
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
        if (await _acceptDuplicate(account, checkingIn, message)) {
          return true;
        }
        if (!mounted) {
          return false;
        }
        await showAppErrorAlert(
          context,
          message.isEmpty
              ? AppLocalizations.of(context).somethingWentWrong
              : message,
        );
        return false;
      }
    } on Object catch (error) {
      debugPrint('POST /v1/da-services/attendance-punches failed: $error');
      return false;
    }
    await _loadAttendance();
    if (mounted && (_checkedIn != null || _checkedOut != null)) {
      await _saveAttendance(account);
    }
    return true;
  }

  Future<bool> _acceptDuplicate(
    LocalAccount account,
    bool checkingIn,
    String message,
  ) async {
    final AttendanceDuplicate duplicate = attendanceDuplicate(message);
    if (duplicate == AttendanceDuplicate.none) {
      return false;
    }
    if (!checkingIn && duplicate == AttendanceDuplicate.punchedIn) {
      return false;
    }
    final DateTime now = DateTime.now();
    if (!mounted) {
      return false;
    }
    setState(() {
      _checkedIn ??= now;
      if (duplicate == AttendanceDuplicate.punchedOut) {
        _checkedOut ??= now;
      }
      _attendanceDay = formatIsoDate(now);
    });
    await _saveAttendance(account);
    await _loadAttendance();
    return mounted;
  }

  Future<AttendancePlace> _punchPlace(LocalAccount account) async {
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    AttendancePlace place = const AttendancePlace(
      region: '',
      zone: '',
      woreda: '',
      kebele: '',
    );
    try {
      place = await api.attendancePlace();
    } on Object {
      place = const AttendancePlace(
        region: '',
        zone: '',
        woreda: '',
        kebele: '',
      );
    }
    String region = _codeOr(place.region, account.region);
    String zone = place.zone;
    String woreda = _codeOr(place.woreda, account.woreda);
    String kebele = _codeOr(place.kebele, account.kebele);
    if (zone.isEmpty) {
      zone = _zoneCode(woreda);
    }
    return AttendancePlace(
      region: region,
      zone: zone,
      woreda: woreda,
      kebele: kebele,
    );
  }

  Future<String> _attendanceKebele(
    DaServicesApi api,
    LocalAccount account,
  ) async {
    final String saved = account.kebele.trim();
    if (registryPlaceCode(saved)) {
      return saved;
    }
    try {
      return await api.signedInKebeleCode();
    } on Object {
      return '';
    }
  }

  String _attendanceKey(LocalAccount account) =>
      'attendance_day:${account.email}';

  Future<void> _saveAttendance(LocalAccount account) async {
    final DateTime? checkedIn = _checkedIn;
    if (checkedIn == null && _checkedOut == null) {
      return;
    }
    final DateTime day = checkedIn ?? _checkedOut!;
    await ref
        .read(appDatabaseProvider)
        .writeSetting(
          _attendanceKey(account),
          jsonEncode(<String, String>{
            'date': formatIsoDate(day),
            'checked_in': checkedIn?.toIso8601String() ?? '',
            'checked_out': _checkedOut?.toIso8601String() ?? '',
            'hours': _hoursLogged,
          }),
        );
  }

  Future<void> _applySavedAttendance(LocalAccount account) async {
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(_attendanceKey(account));
    if (!mounted || raw == null || raw.isEmpty) {
      return;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return;
    }
    final String today = formatIsoDate(DateTime.now());
    if ('${decoded['date'] ?? ''}' != today) {
      return;
    }
    final DateTime? checkedIn = DateTime.tryParse(
      '${decoded['checked_in'] ?? ''}',
    );
    final DateTime? checkedOut = DateTime.tryParse(
      '${decoded['checked_out'] ?? ''}',
    );
    if (checkedIn == null && checkedOut == null) {
      return;
    }
    final String hours = '${decoded['hours'] ?? ''}'.trim();
    setState(() {
      _checkedIn = checkedIn ?? checkedOut;
      _checkedOut = checkedOut;
      if (hours.isNotEmpty) {
        _hoursLogged = hours;
      }
      _attendanceDay = today;
    });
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
    final LocalAccount? account = ref.watch(localAccountProvider).value;
    final bool signedIn = account?.token.isNotEmpty ?? false;
    final String accountKey = _accountKey(account);
    if (accountKey != _identityKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _accountKey(ref.read(localAccountProvider).value) != _identityKey) {
          _loadProfileName();
        }
      });
    }
    final String name = _homeIdentityName(
      ref,
      account,
      accountKey == _identityKey ? _profileName : '',
      live?.agentName ?? '',
    );
    final String photo = signedIn && accountKey == _identityKey
        ? _profilePhoto
        : '';
    final String savedPlace = _savedPlace(ref);
    final String woreda = live?.woreda.trim() ?? '';
    final String kebele = live?.kebele.trim() ?? '';
    final String place = woreda.isNotEmpty ? woreda : savedPlace;
    final String kebeleLine = kebele.isNotEmpty
        ? l10n.placeKebele(_withoutKind(kebele, 'kebele'))
        : savedPlace;
    final String liveRole = live?.roleLabel.trim() ?? '';
    final String role = liveRole.isNotEmpty
        ? liveRole
        : (signedIn ? l10n.profileDevelopmentAgent : '');
    final String roleLine = role.isEmpty
        ? (place.isEmpty ? '' : l10n.agentRole(place))
        : (place.isEmpty || role.contains(place) ? role : '$role · $place');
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
          : AppColors.screenBackground,
      body: Column(
        children: <Widget>[
          _HomeTopBar(
            hint: home.searchHint,
            controller: _search,
            focusNode: _searchFocus,
            notificationsLabel: home.notificationsLabel,
            profileLabel: home.profileLabel,
            unread: _unread.values.fold<int>(
              0,
              (int sum, int count) => sum + count,
            ),
            onSearchChanged: (_) => setState(() {}),
            onNotifications: () => _open('notifications'),
            onProfile: () => _open('account'),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (!searching)
                    _HomeLowerCard(
                      initials: _initials(name),
                      photo: photo,
                      name: name,
                      role: roleLine,
                      agenda: agenda,
                      checkedIn: _checkedIn,
                      checkedOut: _checkedOut,
                      hoursSpent: _todayHours(_checkedIn, _checkedOut),
                      onAgent: () => _open('profile'),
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!searching) ...<Widget>[
                          _SummaryRangeButton(
                            title: l10n.summaryTitle,
                            label: summarySpanLabel(l10n, span),
                            semanticsLabel: summarySpanHeading(l10n, span),
                            onTap: () => _pickSummaryRange(span),
                          ),
                          const SizedBox(height: 12),
                          _SummaryCards(
                            stats: home.stats,
                            summary: live?.summary,
                            signedIn: signedIn,
                            onTap: (SummaryStat stat) {
                              if (stat.id == 'grievances') {
                                _open('grievances');
                                return;
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const FarmerVisitsPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 22),
                          _PlanCard(
                            title: home.planTitle,
                            action: home.viewCalendar,
                            emptyTitle: home.planEmptyTitle,
                            emptyBody: home.planEmptyBody,
                            items: plan,
                            onAction: () => _open('visit'),
                            onItem: (_) => _open('visit'),
                          ),
                        ],
                        if (services.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 22),
                          Text(
                            home.servicesTitle,
                            style: AppText.pageTitle.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 12),
                          _ServiceBoard(
                            key: DashboardPage.servicesKey,
                            items: services,
                            columns: columns,
                            onTap: (AgentService service) => _open(service.id),
                          ),
                        ],
                        if (actions.isNotEmpty ||
                            (searching &&
                                actions.isEmpty &&
                                services.isEmpty)) ...<Widget>[
                          if (actions.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 22),
                            Text(
                              home.actionsTitle,
                              style: AppText.pageTitle.copyWith(fontSize: 22),
                            ),
                            const SizedBox(height: 12),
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
                      ],
                    ),
                  ),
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

const double _homeLogoRowHeight = 60;
const double _homeLogoPadding = 6;

double _homeTopBarExtent(BuildContext context) {
  return MediaQuery.paddingOf(context).top +
      8 +
      _homeLogoRowHeight +
      _homeLogoPadding * 2 +
      12 +
      48 +
      12;
}

class _HomeGreenBg extends StatelessWidget {
  const _HomeGreenBg({this.shift = 0});

  final double shift;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: 0,
        maxHeight: 560,
        child: Transform.translate(
          offset: Offset(0, -shift),
          child: SizedBox(
            height: 560,
            width: double.infinity,
            child: SvgPicture.asset(
              AppImages.homeBg,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.notificationsLabel,
    required this.profileLabel,
    required this.unread,
    required this.onSearchChanged,
    required this.onNotifications,
    required this.onProfile,
  });

  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String notificationsLabel;
  final String profileLabel;
  final int unread;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final bool filled = controller.text.trim().isNotEmpty;
    return Stack(
      children: <Widget>[
        const Positioned.fill(child: _HomeGreenBg()),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  height: _homeLogoRowHeight + _homeLogoPadding * 2,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      image: true,
                      label: AppLocalizations.of(context).navHome,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.75),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: _homeLogoPadding,
                          ),
                          child: Image.asset(
                            AppImages.artiLogo,
                            key: const Key('home-arti-logo'),
                            height: _homeLogoRowHeight,
                            fit: BoxFit.contain,
                            // cacheHeight: 216,
                            filterQuality: FilterQuality.medium,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.all(Radius.circular(28)),
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(28),
                          ),
                          child: SizedBox(
                            height: 48,
                            child: TextField(
                              controller: controller,
                              focusNode: focusNode,
                              onChanged: onSearchChanged,
                              onTapOutside: (_) => focusNode.unfocus(),
                              onSubmitted: (_) => focusNode.unfocus(),
                              textInputAction: TextInputAction.search,
                              style: filled
                                  ? AppText.listTitle.copyWith(
                                      fontWeight: FontWeight.w500,
                                    )
                                  : AppText.listSubtitle.copyWith(fontSize: 15),
                              decoration: InputDecoration(
                                hintText: hint,
                                hintStyle: AppText.listSubtitle.copyWith(
                                  fontSize: 15,
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppTone.muted,
                                  size: 22,
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 48,
                                ),
                                suffixIcon: SearchClearButton(
                                  controller: controller,
                                  onCleared: () => onSearchChanged(''),
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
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
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox.square(
                              dimension: 48,
                              child: Center(
                                child: HomeGlyph(
                                  AppImages.homeBell,
                                  size: 22,
                                  color: AppColors.homeIcon,
                                ),
                              ),
                            ),
                          ),
                          if (unread > 0)
                            const Positioned(
                              top: 8,
                              right: 10,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.priceDown,
                                  shape: BoxShape.circle,
                                ),
                                child: SizedBox.square(dimension: 8),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AccessibleTapTarget(
                      semanticLabel: profileLabel,
                      tooltip: profileLabel,
                      onTap: onProfile,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: 48,
                          child: Center(
                            child: HomeGlyph(
                              AppImages.homeProfile,
                              size: 22,
                              color: AppColors.homeIcon,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeLowerCard extends StatelessWidget {
  const _HomeLowerCard({
    required this.initials,
    required this.photo,
    required this.name,
    required this.role,
    required this.agenda,
    required this.checkedIn,
    required this.checkedOut,
    required this.hoursSpent,
    required this.onAgent,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.onTimeSheet,
  });

  final String initials;
  final String photo;
  final String name;
  final String role;
  final String agenda;
  final DateTime? checkedIn;
  final DateTime? checkedOut;
  final String hoursSpent;
  final VoidCallback onAgent;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final VoidCallback onTimeSheet;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: _HomeGreenBg(shift: _homeTopBarExtent(context)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _AgentCard(
                        initials: initials,
                        photo: photo,
                        name: name,
                        role: role,
                        agenda: agenda,
                        onTap: onAgent,
                      ),
                    ),
                    if (checkedIn != null) ...<Widget>[
                      const SizedBox(width: 8),
                      _WorkRing(
                        started: checkedIn!,
                        checkedOut: checkedOut,
                        hoursSpent: hoursSpent,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                HomeAttendanceCard(
                  checkedIn: checkedIn,
                  checkedOut: checkedOut,
                  onCheckIn: onCheckIn,
                  onCheckOut: onCheckOut,
                  onTimeSheet: onTimeSheet,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkRing extends StatelessWidget {
  const _WorkRing({
    required this.started,
    required this.hoursSpent,
    this.checkedOut,
  });

  final DateTime started;
  final DateTime? checkedOut;
  final String hoursSpent;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? ended = checkedOut;
    final bool finished = ended != null;
    final String hours = hoursSpent.trim().isNotEmpty
        ? hoursSpent.trim()
        : ended == null
        ? ''
        : workedHoursLabel(started, ended);
    return SizedBox.square(
      key: const Key('home-work-ring'),
      dimension: 92,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFF5C518), width: 5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  finished ? l10n.homeWorked : l10n.homeWorkStarted,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listSubtitle.copyWith(
                    color: AppColors.onFilled,
                    fontSize: 9,
                  ),
                ),
                Text(
                  finished ? hours : homeClock(started, tight: true),
                  style: AppText.listTitle.copyWith(
                    color: AppColors.onFilled,
                    fontSize: 16,
                  ),
                ),
                Text(
                  finished ? l10n.homeCheckedOut : l10n.homeCheckedIn,
                  style: AppText.listSubtitle.copyWith(
                    color: AppColors.onFilled,
                    fontSize: 10,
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

class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.initials,
    required this.photo,
    required this.name,
    required this.role,
    required this.agenda,
    required this.onTap,
  });

  final String initials;
  final String photo;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: ProfilePhoto(
                    url: photo,
                    size: 42,
                    imageKey: const Key('home-agent-photo'),
                    fallback: Text(
                      initials,
                      style: AppText.listTitle.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.pageTitle.copyWith(
                      color: AppColors.onFilled,
                      fontSize: 22,
                    ),
                  ),
                ),
              ],
            ),
            if (role.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                role,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.listSubtitle.copyWith(
                  color: AppColors.onFilled,
                  fontSize: 13,
                ),
              ),
            ],
            if (agenda.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0x33000000),
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Text(
                    agenda,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.onFilled,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ],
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
    required this.onTap,
  });

  final List<SummaryStat> stats;
  final DaSummary? summary;
  final bool signedIn;
  final ValueChanged<SummaryStat> onTap;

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
                      onTap: () => onTap(stats[index]),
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
    required this.onTap,
  });

  final SummaryStat stat;
  final DaSummary? summary;
  final bool signedIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final TextStyle labelStyle = AppText.listTitle.copyWith(
      fontSize: 13,
      height: 1.25,
      fontWeight: FontWeight.w500,
      color: AppTone.muted,
    );
    // Two-line slot keeps counts and icons on one line when a label wraps.
    final double labelHeight =
        MediaQuery.textScalerOf(context).scale(13) * 1.25 * 2;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTone.card,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.greenBackground,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: SizedBox.square(
                  dimension: 40,
                  child: Center(
                    child: Icon(
                      _summaryIcon(stat.id),
                      size: 22,
                      color: AppColors.homeIcon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _summaryValue(stat, summary, signedIn),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.pageTitle.copyWith(
                  fontSize: 28,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: labelHeight,
                width: double.infinity,
                child: ClipRect(
                  child: Text(
                    stat.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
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

IconData _summaryIcon(String id) {
  return switch (id) {
    'visits' => Icons.location_on,
    'followups' => Icons.forum,
    'advisories' => Icons.lightbulb,
    'grievances' => Icons.campaign,
    _ => Icons.circle,
  };
}

IconData _serviceIcon(String id) {
  return switch (id) {
    'grievances' => Icons.campaign,
    'teams' => Icons.handshake,
    'knowledge' => Icons.menu_book,
    'broadcast' => Icons.cell_tower,
    'survey' => Icons.assignment,
    _ => Icons.circle,
  };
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
    required this.onItem,
  });

  final String title;
  final String action;
  final String emptyTitle;
  final String emptyBody;
  final List<DaPlanItem> items;
  final VoidCallback onAction;
  final ValueChanged<DaPlanItem> onItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: AppText.pageTitle.copyWith(fontSize: 22),
              ),
            ),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  button: true,
                  label: action,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAction,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.calendar_month,
                                size: 18,
                                color: AppColors.onFilled,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  action,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.listTitle.copyWith(
                                    color: AppColors.onFilled,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: AppColors.onFilled,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: action,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAction,
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(18)),
              child: Image.asset(
                AppImages.homePlanMap,
                height: 148,
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        if (items.isEmpty) ...<Widget>[
          const SizedBox(height: 12),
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
        ] else ...<Widget>[
          const SizedBox(height: 4),
          for (int index = 0; index < items.length; index++)
            _PlanRow(
              item: items[index],
              first: index == 0,
              last: index == items.length - 1,
              onTap: () => onItem(items[index]),
            ),
        ],
      ],
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.item,
    required this.first,
    required this.last,
    required this.onTap,
  });

  final DaPlanItem item;
  final bool first;
  final bool last;
  final VoidCallback onTap;

  static const Color _rail = Color(0xFF388047);
  static const double _dot = 14;
  static const double _dotTop = 16;

  @override
  Widget build(BuildContext context) {
    final bool done = item.status.toLowerCase() == 'completed';
    final String kind = item.subtitle.trim();
    final bool visit = !'${item.id} ${item.title} ${item.subtitle}'
        .toLowerCase()
        .contains('gather');
    return GestureDetector(
      onTap: visit ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: 46,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  item.time,
                  style: AppText.listTitle.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTone.ink,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 18,
              child: SizedBox.expand(
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    if (!first)
                      const Positioned(
                        top: 0,
                        child: ColoredBox(
                          color: _rail,
                          child: SizedBox(width: 2, height: _dotTop + 2),
                        ),
                      ),
                    if (!last)
                      const Positioned(
                        top: _dotTop + _dot - 2,
                        bottom: 0,
                        child: ColoredBox(
                          color: _rail,
                          child: SizedBox(width: 2),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: _dotTop),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: first ? _rail : AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: _rail, width: 2),
                        ),
                        child: const SizedBox.square(dimension: _dot),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 12, bottom: last ? 0 : 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(18)),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.title,
                          style: AppText.listTitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            if (kind.isNotEmpty)
                              _PlanChip(
                                label: kind,
                                fill: AppColors.surface,
                                ink: _rail,
                                outlined: true,
                              ),
                            if (item.status.isNotEmpty)
                              done
                                  ? _PlanChip(
                                      label: item.status,
                                      fill: AppColors.greenBackground,
                                      ink: _rail,
                                    )
                                  : Text(
                                      item.status,
                                      style: AppText.listTitle.copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanChip extends StatelessWidget {
  const _PlanChip({
    required this.label,
    required this.fill,
    required this.ink,
    this.outlined = false,
  });

  final String label;
  final Color fill;
  final Color ink;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: outlined ? Border.all(color: ink) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            color: ink,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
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
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            child: IntrinsicHeight(
              child: Row(
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTone.isDark ? const Color(0xFF163024) : null,
                      gradient: AppTone.isDark
                          ? null
                          : const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Color(0xFFFBFEFC),
                                Color(0xFFE7F5EC),
                              ],
                            ),
                    ),
                    child: SizedBox(
                      width: 76,
                      child: Center(
                        child: HomeGlyph(
                          action.asset,
                          size: 30,
                          color: AppTone.isDark
                              ? AppColors.darkPositive
                              : AppColors.homeIcon,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            action.title,
                            style: AppText.listTitle.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            action.subtitle,
                            style: AppText.listSubtitle.copyWith(
                              color: AppTone.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(Icons.chevron_right, color: AppColors.primary),
                  ),
                ],
              ),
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
    final List<AgentService> featured = <AgentService>[
      for (final AgentService item in items)
        if (item.id == 'farmers' || item.id == 'beneficiaries') item,
    ];
    final List<AgentService> rest = <AgentService>[
      for (final AgentService item in items)
        if (item.id != 'farmers' && item.id != 'beneficiaries') item,
    ];
    final int width = columns < 3 ? 3 : columns;
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < rest.length; start += width) {
      final int end = start + width > rest.length ? rest.length : start + width;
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
                    item: rest[index],
                    onTap: () => onTap(rest[index]),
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
    return Column(
      children: <Widget>[
        if (featured.isNotEmpty)
          Row(
            children: <Widget>[
              for (int index = 0; index < featured.length; index++) ...<Widget>[
                if (index > 0) const SizedBox(width: 10),
                Expanded(
                  child: _FeaturedServiceCard(
                    item: featured[index],
                    photo: featured[index].id == 'farmers'
                        ? AppImages.homeMyFarmersPhoto
                        : AppImages.homeModelFarmerPhoto,
                    onTap: () => onTap(featured[index]),
                  ),
                ),
              ],
            ],
          ),
        if (featured.isNotEmpty && rest.isNotEmpty) const SizedBox(height: 10),
        ...rows,
      ],
    );
  }
}

class _FeaturedServiceCard extends StatelessWidget {
  const _FeaturedServiceCard({
    required this.item,
    required this.photo,
    required this.onTap,
  });

  final AgentService item;
  final String photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          child: SizedBox(
            height: 196,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.asset(photo, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0x002A6235),
                        Color(0x002A6235),
                        Color(0x592A6235),
                        Color(0xD12A6235),
                        Color(0xFF2A6235),
                      ],
                      stops: <double>[0.0, 0.54, 0.72, 0.88, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 10,
                  bottom: 14,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle.copyWith(
                            color: AppColors.onFilled,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.onFilled,
                        size: 22,
                      ),
                    ],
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
            borderRadius: BorderRadius.all(Radius.circular(16)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFFFFFFFF), Color(0xFFE3F4EA)],
            ),
            border: Border.fromBorderSide(BorderSide(color: Color(0xFFE3F4EA))),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Color(0x1A00632E),
                offset: Offset(0, 2),
                blurRadius: 6,
              ),
            ],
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
                      Center(
                        child: Icon(
                          _serviceIcon(item.id),
                          size: 32,
                          color: AppColors.homeIcon,
                        ),
                      ),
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
  const _SummaryRangeButton({
    required this.title,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
  });

  final String title;
  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(title, style: AppText.pageTitle.copyWith(fontSize: 22)),
        ),
        Semantics(
          button: true,
          label: semanticsLabel,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.greenBackground,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      label,
                      style: AppText.listSubtitle.copyWith(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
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

String _codeOr(String preferred, String fallback) {
  if (registryPlaceCode(preferred)) {
    return preferred.trim();
  }
  if (registryPlaceCode(fallback)) {
    return fallback.trim();
  }
  return preferred.trim().isNotEmpty ? preferred.trim() : fallback.trim();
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

String _accountKey(LocalAccount? account) {
  if (account == null) {
    return '';
  }
  return '${account.email}|${account.token}|${account.daId}';
}

/// Homepage name from the same current account My profile uses.
///
/// A kept-alive DA home snapshot is used only when that account has no name.
String _homeIdentityName(
  WidgetRef ref,
  LocalAccount? account,
  String profileName,
  String homeName,
) {
  final String liveProfile = profileName.trim();
  if (liveProfile.isNotEmpty) {
    return liveProfile;
  }
  final String accountName = account?.fullName.trim() ?? '';
  if (accountName.isNotEmpty) {
    return accountName;
  }
  final FarmerProfile? profile = ref.watch(farmerProfileProvider).value;
  if (profile != null && profile.saved) {
    final String saved = profile.name.trim();
    if (saved.isNotEmpty) {
      return saved;
    }
  }
  if (account == null || account.token.isEmpty) {
    return homeName.trim();
  }
  return '';
}
