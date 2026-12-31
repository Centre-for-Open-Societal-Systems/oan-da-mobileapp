import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/farmers_widgets.dart';
import '../../visits/presentation/visit_widgets.dart';
import '../data/grievance_lookups.dart';
import '../data/grievance_web_rules.dart';
import 'da_grievance_detail_page.dart';
import 'da_grievance_upload_page.dart';
import 'da_raise_grievance_page.dart';
import 'grievance_failure.dart';
import 'grievance_filters.dart';

const Color _statusBlue = Color(0xFF1D4ED8);
const Color _statusGray = Color(0xFF667085);

/// Grievance queue opened from the Grievances service.
///
/// The registry filters and searches the list, and sends it in pages that are
/// added as the end comes into view. The page asks for the newest first, and the registry still puts escalated tickets on top. The
/// summary cards always count every grievance, and tapping one filters the
/// list.
class DaGrievanceQueuePage extends ConsumerStatefulWidget {
  const DaGrievanceQueuePage({super.key});

  @override
  ConsumerState<DaGrievanceQueuePage> createState() =>
      _DaGrievanceQueuePageState();
}

const int _pageSize = 10;

/// How close to the end of the list the next page is requested.
const double _moreExtent = 160;
final RegExp _farmerNumber = RegExp(r'^FR-[0-9A-Za-z]+$', caseSensitive: false);

class _DaGrievanceQueuePageState extends ConsumerState<DaGrievanceQueuePage> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  StreamSubscription<bool>? _connection;
  Timer? _typing;
  int? _open;
  bool _readOnly = false;
  List<DaGrievanceCard> _cards = const <DaGrievanceCard>[];
  List<String> _categories = const <String>[];
  List<String> _locations = const <String>[];

  /// Names of area codes and farmers, looked up once each. A farmer that was
  /// looked up without a result keeps an empty name. A failed lookup is asked
  /// again with the next page or refresh.
  final Map<String, String> _areaNames = <String, String>{};
  final Map<String, String> _farmerNames = <String, String>{};
  final Set<String> _farmersAsked = <String>{};

  List<DaGrievanceTicket>? _tickets;
  GrievanceFilters _filters = const GrievanceFilters();
  String _query = '';
  int _page = 1;
  int _total = 0;
  bool _hasMore = false;
  bool _loading = true;

  /// A pull keeps the rows on screen while the first page reloads.
  bool _pulled = false;
  bool _loadingMore = false;
  String _moreError = '';
  String _error = '';
  DateTime? _syncedAt;
  int _listLoad = 0;
  int _sideLoad = 0;

  @override
  void initState() {
    super.initState();
    _connection = ref.read(connectivityPortProvider).onStatusChanged.listen((
      bool online,
    ) {
      if (!online || !mounted) {
        return;
      }
      if (_error.isNotEmpty) {
        _refresh();
      } else if (_moreError.isNotEmpty) {
        _loadMore();
      }
    });
    _refresh();
  }

  @override
  void dispose() {
    _connection?.cancel();
    _typing?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Reloads the list from its first page, the counts, and the filter choices.
  Future<void> _refresh() async {
    await Future.wait(<Future<void>>[_loadTickets(), _loadSide()]);
  }

  /// The indicator closes with the list; the counts can arrive later.
  Future<void> _pull() {
    unawaited(_loadSide());
    return _loadTickets(pulled: true);
  }

  /// The signed-in account while online, or null after telling [onMissing] why.
  Future<LocalAccount?> _session({ValueChanged<String>? onMissing}) async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return null;
    }
    final bool signedIn = account != null && account.token.isNotEmpty;
    if (signedIn) {
      final bool readOnly =
          grievanceRole(account.role) == GrievanceRole.executive;
      if (readOnly != _readOnly) {
        setState(() => _readOnly = readOnly);
      }
      if (await ref.read(connectivityPortProvider).isOnline) {
        return mounted ? account : null;
      }
    }
    if (mounted && onMissing != null) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      onMissing(
        signedIn ? l10n.grievanceNetworkError : l10n.grievanceSessionEnded,
      );
    }
    return null;
  }

  Future<void> _loadSide() async {
    final int load = ++_sideLoad;
    final LocalAccount? account = await _session();
    if (account == null) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    bool current() => mounted && load == _sideLoad;
    await Future.wait(<Future<void>>[
      () async {
        final ApiResult summary = await api.grievanceSummary();
        if (current()) {
          setState(
            () => _cards = summary.ok
                ? grievanceCardsFromResponse(summary.json)
                : const <DaGrievanceCard>[],
          );
        }
      }(),
      () async {
        final ApiResult options = await api.grievanceOptions();
        final DaGrievanceOptions? parsed = options.ok
            ? grievanceOptionsFromResponse(options.json)
            : null;
        if (current()) {
          setState(() {
            _categories = <String>[
              for (final DaGrievanceCategoryOption category
                  in parsed?.categories ?? const <DaGrievanceCategoryOption>[])
                if (category.label.trim().isNotEmpty) category.label.trim(),
            ];
          });
        }
      }(),
      () async {
        if (await _oneKebele(api, account)) {
          return;
        }
        final ApiResult every = await api.grievancesAll();
        final List<String> locations = <String>{
          if (every.ok)
            for (final DaGrievanceTicket ticket in grievancesFromResponse(
              every.json,
            ))
              if (ticket.location.isNotEmpty) ticket.location,
        }.toList();
        await _nameAreas(api, locations);
        if (current()) {
          setState(() => _locations = locations);
        }
      }(),
    ]);
  }

  /// An agent of one kebele has only its grievances, so there is no location
  /// to filter by.
  Future<bool> _oneKebele(DaServicesApi api, LocalAccount account) async {
    if (grievanceAccountArea(
      account: account,
      me: jsonObject(account.serverBody),
    ).containsKey('kebele')) {
      return true;
    }
    final (ApiResult me, ApiResult assignment) = await (
      api.me(),
      api.assignmentMe(),
    ).wait;
    return grievanceAccountArea(
      account: account,
      me: me.ok ? me.json : null,
      assignment: assignment.ok
          ? assignmentFromResponse(assignment.json)
          : null,
    ).containsKey('kebele');
  }

  /// Starts the list again from its first page. An answer to an earlier
  /// request, including a further page, is dropped.
  Future<void> _loadTickets({bool pulled = false}) async {
    final int load = ++_listLoad;
    setState(() {
      _loading = true;
      _pulled = pulled;
      _loadingMore = false;
      _moreError = '';
      _open = null;
    });
    if (!pulled && _scroll.hasClients) {
      _scroll.jumpTo(0);
    }
    void failed(String reason) {
      if (mounted && load == _listLoad) {
        setState(() {
          _loading = false;
          _tickets = const <DaGrievanceTicket>[];
          _total = 0;
          _hasMore = false;
          _error = reason;
        });
      }
    }

    if (await _session(onMissing: failed) == null || load != _listLoad) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final ApiResult result = await _fetch(api, 1);
    if (!mounted || load != _listLoad) {
      return;
    }
    if (!result.ok) {
      failed(_reason(result));
      return;
    }
    setState(() {
      _loading = false;
      _tickets = const <DaGrievanceTicket>[];
      _error = '';
      _syncedAt = DateTime.now();
      _add(result, 1);
    });
    _afterPage(api);
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) {
      return;
    }
    final int load = _listLoad;
    final int page = _page + 1;
    setState(() {
      _loadingMore = true;
      _moreError = '';
    });
    void failed(String reason) {
      if (mounted && load == _listLoad) {
        setState(() {
          _loadingMore = false;
          _moreError = reason;
        });
      }
    }

    if (await _session(onMissing: failed) == null || load != _listLoad) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final ApiResult result = await _fetch(api, page);
    if (!mounted || load != _listLoad) {
      return;
    }
    if (!result.ok) {
      failed(_reason(result));
      return;
    }
    setState(() {
      _loadingMore = false;
      _add(result, page);
    });
    _afterPage(api);
  }

  Future<ApiResult> _fetch(DaServicesApi api, int page) {
    final bool farmer = _farmerNumber.hasMatch(_query);
    return api.grievances(
      page: page,
      pageSize: _pageSize,
      status: _filters.status,
      category: _filters.category,
      location: _filters.location,
      fromDate: _filterDay(_filters.from),
      toDate: _filterDay(_filters.to),
      search: farmer ? null : _query,
      farmerId: farmer ? _query : null,
      sortBy: 'creation',
      sortOrder: 'desc',
    );
  }

  String _reason(ApiResult result) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String reason = grievanceFailure(l10n, result, '');
    final bool raw = (result.message ?? '').trimLeft().startsWith(
      RegExp(r'[{\[]'),
    );
    return reason.isEmpty || raw ? l10n.grievanceServiceSilent : reason;
  }

  /// Appends a page. A grievance filed meanwhile moves rows to the next page,
  /// so a row that is already listed is skipped.
  void _add(ApiResult result, int page) {
    final List<DaGrievanceTicket> rows = grievancesFromResponse(result.json);
    final List<DaGrievanceTicket> listed =
        _tickets ?? const <DaGrievanceTicket>[];
    final Set<String> known = <String>{
      for (final DaGrievanceTicket ticket in listed) ticket.ticketId.trim(),
    };
    _page = page;
    _total = grievanceTotalFromResponse(result.json);
    _hasMore = rows.isNotEmpty && page * _pageSize < _total;
    _tickets = <DaGrievanceTicket>[
      ...listed,
      for (final DaGrievanceTicket ticket in rows)
        if (!known.contains(ticket.ticketId.trim())) ticket,
    ];
  }

  void _afterPage(DaServicesApi api) {
    unawaited(_nameFarmers(api));
    unawaited(
      _nameAreas(api, <String>[
        for (final DaGrievanceTicket ticket in _tickets!) ticket.location,
      ]),
    );
    // Rows that don't fill the screen can't be scrolled to ask for more.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _nearEnd(_scroll.position);
      }
    });
  }

  /// Asks for the next page near the end. After a failure only Retry does.
  bool _nearEnd(ScrollMetrics metrics) {
    if (_moreError.isEmpty && metrics.extentAfter < _moreExtent) {
      _loadMore();
    }
    return false;
  }

  /// Looks up the farmers not asked for yet, four at a time.
  Future<void> _nameFarmers(DaServicesApi api) async {
    final List<String> ids = <String>{
      for (final DaGrievanceTicket ticket
          in _tickets ?? const <DaGrievanceTicket>[])
        if (ticket.farmerId.isNotEmpty &&
            !ticket.anonymous &&
            _farmersAsked.add(ticket.farmerId))
          ticket.farmerId,
    }.toList();
    int next = 0;
    Future<void> worker() async {
      while (next < ids.length) {
        final String id = ids[next++];
        ({String name, bool failed}) found = (name: '', failed: true);
        try {
          found = await grievanceFarmerName(api, id);
        } on Object {
          // The row keeps the id and the next load asks again.
        }
        if (!mounted) {
          return;
        }
        if (found.failed) {
          _farmersAsked.remove(id);
        }
        setState(() => _farmerNames[id] = found.name);
      }
    }

    await Future.wait(<Future<void>>[for (int i = 0; i < 4; i++) worker()]);
  }

  Future<void> _nameAreas(DaServicesApi api, List<String> values) async {
    final Map<String, String> names = await grievanceAreaNames(
      api,
      values.where((String value) => !_areaNames.containsKey(value)),
    );
    if (mounted && names.isNotEmpty) {
      setState(() => _areaNames.addAll(names));
    }
  }

  void _onSearch(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () {
      final String query = _search.text.trim();
      if (mounted && query != _query) {
        _query = query;
        _loadTickets();
      }
    });
  }

  void _setFilters(GrievanceFilters filters) {
    _filters = filters;
    _loadTickets();
  }

  Future<void> _openFilters() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GrievanceFilters? chosen = await showGrievanceFiltersDialog(
      context,
      initial: _filters,
      categories: _categories,
      statuses: <AppSelectOption>[
        for (final DaGrievanceCard card in _cards)
          if (card.status.trim() != 'All')
            AppSelectOption(id: card.status, label: _cardLabel(l10n, card)),
      ],
      locations:
          <AppSelectOption>[
            for (final String location in _locations)
              AppSelectOption(
                id: location,
                label: _areaNames[location] ?? location,
              ),
          ]..sort(
            (AppSelectOption a, AppSelectOption b) =>
                a.label.compareTo(b.label),
          ),
    );
    if (mounted && chosen != null) {
      _setFilters(chosen);
    }
  }

  void _view(DaGrievanceTicket ticket) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DaGrievanceDetailPage(ticket: ticket),
      ),
    );
  }

  /// Opens the main ticket of a duplicate, which may not be listed yet.
  void _openMain(String ticketId) {
    for (final DaGrievanceTicket ticket
        in _tickets ?? const <DaGrievanceTicket>[]) {
      if (ticket.ticketId.trim() == ticketId) {
        _view(ticket);
        return;
      }
    }
    _view(DaGrievanceTicket.numbered(ticketId));
  }

  Future<void> _raise() async {
    final Object? raised = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(builder: (_) => const DaRaiseGrievancePage()),
    );
    if (mounted && (raised == true || raised is String)) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<DaGrievanceTicket>? tickets = _tickets;
    // The search field and its results need the space while typing.
    final bool typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievances, showReadScreen: false),
          if (!_readOnly)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AppButton(
                label: '+ ${l10n.grievanceRaise}',
                onPressed: _raise,
              ),
            ),
          const SizedBox(height: 10),
          if (tickets == null)
            const Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: ListShimmer(
                  key: Key('grievance-queue-shimmer'),
                  rows: 4,
                  showStats: true,
                ),
              ),
            )
          else ...<Widget>[
            if (!typing) ...<Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _ServiceStatus(
                  loading: _loading,
                  down: _error.isNotEmpty,
                  syncedAt: _syncedAt,
                  onRefresh: _refresh,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _LiveStats(
                cards: _cards.isNotEmpty
                    ? _cards
                    : <DaGrievanceCard>[
                        DaGrievanceCard(
                          status: 'All',
                          label: l10n.grievanceFilterAll,
                          count: _total,
                          order: 0,
                        ),
                      ],
                active: _filters.status.isEmpty ? 'All' : _filters.status,
                onSelect: (String status) => _setFilters(
                  _filters.withStatus(status == 'All' ? '' : status),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FarmerSearchBar(
                controller: _search,
                hint: l10n.grievanceSearchHint,
                onChanged: _onSearch,
                onFilter: _openFilters,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading && !_pulled
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: ListShimmer(rows: 3),
                    )
                  : _list(l10n, tickets),
            ),
          ],
        ],
      ),
    );
  }

  Widget _list(AppLocalizations l10n, List<DaGrievanceTicket> tickets) {
    return RefreshIndicator(
      onRefresh: _pull,
      color: AppColors.visitGreen,
      backgroundColor: AppColors.surface,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (ScrollMetricsNotification change) =>
            _nearEnd(change.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (ScrollUpdateNotification scroll) =>
              _nearEnd(scroll.metrics),
          child: CustomScrollView(
            key: const Key('grievance-queue-list'),
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: tickets.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: _empty(l10n),
                        ),
                      )
                    : DecoratedSliver(
                        decoration: visitCardDecoration(),
                        sliver: SliverList.separated(
                          itemCount: tickets.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.homeCardBorder,
                          ),
                          itemBuilder: (_, int index) =>
                              _row(tickets[index], index),
                        ),
                      ),
              ),
              if (_loadingMore || _moreError.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverToBoxAdapter(child: _more(l10n)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(DaGrievanceTicket ticket, int index) {
    return _Ticket(
      ticket: ticket,
      farmer: ticket.anonymous ? '' : _farmerNames[ticket.farmerId],
      location: _areaNames[ticket.location] ?? ticket.location,
      open: _open == index,
      onToggle: () => setState(() {
        _open = _open == index ? null : index;
      }),
      onUpload: _readOnly || ticket.isDuplicate
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    DaGrievanceUploadPage(ticketId: ticket.ticketId),
              ),
            ),
      onView: () => _view(ticket),
      onMain: _openMain,
    );
  }

  /// The end of the list while the next page loads or after it failed.
  Widget _more(AppLocalizations l10n) {
    if (_loadingMore) {
      return Center(
        child: SizedBox.square(
          key: const Key('grievance-more-loading'),
          dimension: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.visitGreen,
            semanticsLabel: l10n.loadingEllipsis,
          ),
        ),
      );
    }
    return Column(
      key: const Key('grievance-more-failed'),
      children: <Widget>[
        Text(
          _moreError,
          textAlign: TextAlign.center,
          style: AppText.listSubtitle.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 10),
        AppButton.secondary(label: l10n.retry, onPressed: _loadMore),
      ],
    );
  }

  Widget _empty(AppLocalizations l10n) {
    if (_error.isNotEmpty) {
      return Column(
        children: <Widget>[
          EmptyState(
            icon: Icons.cloud_off_outlined,
            title: l10n.grievanceListFailed,
            message: _error,
          ),
          const SizedBox(height: 16),
          AppButton.secondary(label: l10n.retry, onPressed: _refresh),
        ],
      );
    }
    final bool narrowed = !_filters.isEmpty || _query.isNotEmpty;
    return EmptyState(
      icon: Icons.report_gmailerrorred_outlined,
      title: narrowed
          ? l10n.grievanceNoMatchTitle
          : l10n.grievanceQueueEmptyTitle,
      message: narrowed
          ? l10n.grievanceNoMatchMessage
          : l10n.grievanceQueueEmptyMessage,
    );
  }
}

/// Whether the Grievance Service answers, and a button to ask it again.
class _ServiceStatus extends StatelessWidget {
  const _ServiceStatus({
    required this.loading,
    required this.down,
    required this.syncedAt,
    required this.onRefresh,
  });

  final bool loading;
  final bool down;
  final DateTime? syncedAt;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color accent = down ? AppColors.warningText : AppColors.visitGreen;
    final DateTime? synced = down ? null : syncedAt;
    return DecoratedBox(
      key: const Key('grievance-service-status'),
      decoration: BoxDecoration(
        color: down ? AppColors.warningFill : AppColors.greenBackground,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
        child: Row(
          children: <Widget>[
            Icon(Icons.circle, size: 10, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    down ? l10n.grievanceServiceDown : l10n.grievanceServiceUp,
                    style: AppText.listTitle.copyWith(
                      fontSize: 12.5,
                      color: accent,
                    ),
                  ),
                  if (synced != null)
                    Text(
                      l10n.grievanceApiSynced(
                        MaterialLocalizations.of(context)
                            .formatTimeOfDay(TimeOfDay.fromDateTime(synced)),
                      ),
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 11,
                        color: accent,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: loading ? null : onRefresh,
              style: TextButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                side: BorderSide.none,
                foregroundColor: accent,
                disabledForegroundColor: accent.withValues(alpha: 0.6),
                minimumSize: const Size(48, 40),
              ),
              child: Text(
                loading
                    ? l10n.grievanceSyncing
                    : down
                    ? l10n.retry
                    : l10n.refresh,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleStats extends StatelessWidget {
  const _SampleStats();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _StatStrip(
      cards: <Widget>[
        _Stat(
          label: l10n.grievanceFilterAll,
          value: l10n.grievanceAllCount,
          color: _statusBlue,
        ),
        _Stat(
          label: l10n.grievanceStatusSubmitted,
          value: l10n.grievanceSubmittedCount,
          color: _statusGray,
        ),
        _Stat(
          label: l10n.grievanceStatusAssigned,
          value: l10n.grievanceAssignedCount,
          color: _statusBlue,
        ),
        _Stat(
          label: l10n.grievanceReopened,
          value: l10n.grievanceReopenedCount,
          color: _statusBlue,
        ),
        _Stat(
          label: l10n.grievanceStatusInProgress,
          value: l10n.grievanceProgressCount,
          color: _statusBlue,
        ),
        _Stat(
          label: l10n.grievanceDuplicates,
          value: l10n.grievanceDuplicatesCount,
          color: _statusGray,
        ),
        _Stat(
          label: l10n.grievanceRejected,
          value: l10n.grievanceRejectedCount,
          color: AppColors.priceDown,
        ),
        _Stat(
          label: l10n.grievanceResolved,
          value: l10n.grievanceResolvedCount,
          color: AppColors.primary,
        ),
        _Stat(
          label: l10n.grievanceStatusClosed,
          value: l10n.grievanceClosedCount,
          color: _statusGray,
        ),
      ],
    );
  }
}

class _LiveStats extends StatelessWidget {
  const _LiveStats({
    required this.cards,
    required this.active,
    required this.onSelect,
  });

  final List<DaGrievanceCard> cards;

  /// Status the list is filtered by, or `All`.
  final String active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _StatStrip(
      cards: <Widget>[
        for (final DaGrievanceCard card in cards)
          _Stat(
            key: Key('grievance-card-${card.status}'),
            label: _cardLabel(l10n, card),
            value: '${card.count}',
            color: _cardStyle(card.status),
            selected: card.status == active,
            onTap: () => onSelect(card.status),
          ),
      ],
    );
  }
}

/// Compact 3-column summary of the nine grievance status counts.
class _StatStrip extends StatelessWidget {
  const _StatStrip({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < cards.length; start += 3) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: start == 0 ? 0 : 6),
          child: Row(
            children: <Widget>[
              for (int column = 0; column < 3; column++) ...<Widget>[
                if (column > 0) const SizedBox(width: 6),
                Expanded(
                  child: start + column < cards.length
                      ? cards[start + column]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(key: const Key('grievance-summary-cards'), children: rows);
  }
}

String _orDash(String value) {
  final String text = value.trim();
  return text.isEmpty ? '—' : text;
}

String _cardLabel(AppLocalizations l10n, DaGrievanceCard card) {
  return switch (card.status) {
    'All' => l10n.grievanceFilterAll,
    'Submitted' => l10n.grievanceStatusSubmitted,
    'Assigned' => l10n.grievanceStatusAssigned,
    'Reopened' => l10n.grievanceReopened,
    'In Progress' => l10n.grievanceStatusInProgress,
    'Duplicate' => l10n.grievanceDuplicates,
    'Rejected' => l10n.grievanceRejected,
    'Resolved' => l10n.grievanceResolved,
    'Closed' => l10n.grievanceStatusClosed,
    'More Info Needed' => l10n.grievanceStatusMoreInfo,
    _ => card.label,
  };
}

Color _cardStyle(String status) {
  return switch (status) {
    'Rejected' => AppColors.priceDown,
    'Resolved' => AppColors.primary,
    'Submitted' || 'Duplicate' || 'Closed' => _statusGray,
    _ => _statusBlue,
  };
}

({Color color, IconData icon}) _badgeStyle(String status) {
  return switch (status) {
    'Rejected' => (color: AppColors.priceDown, icon: Icons.cancel_outlined),
    'Resolved' => (color: AppColors.primary, icon: Icons.check_circle_outline),
    'Closed' ||
    'Duplicate' => (color: _statusGray, icon: Icons.layers_outlined),
    _ => (color: _statusBlue, icon: Icons.circle_outlined),
  };
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: _card(),
      ),
    );
  }

  Widget _card() {
    final Color? ink = selected ? AppColors.visitGreen : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? AppColors.greenBackground : AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: selected ? AppColors.visitGreen : AppColors.buttonBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
        child: Stack(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    value,
                    textAlign: TextAlign.center,
                    style: AppText.listTitle.copyWith(
                      fontSize: 18,
                      color: ink,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 11,
                      color: ink,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox(width: 6, height: 6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.ticket,
    required this.farmer,
    required this.location,
    required this.open,
    required this.onToggle,
    required this.onView,
    required this.onMain,
    required this.onUpload,
  });

  final DaGrievanceTicket ticket;

  /// Farmer's name, empty when the registry has none and null while loading.
  final String? farmer;
  final String location;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onView;
  final void Function(String ticketId) onMain;

  /// Null for someone who may only read, and on a duplicate ticket.
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color badge = _badgeStyle(ticket.status).color;
    final String main = ticket.duplicateOf;
    return Column(
      children: <Widget>[
        GestureDetector(
          onTap: onToggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 12, main.isEmpty ? 12 : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.grievanceTicketId,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ticket.ticketId,
                        style: AppText.listTitle.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _Person(
                        label: l10n.grievanceFarmer,
                        name: ticket.farmerId.isEmpty
                            ? '—'
                            : farmer == null
                            ? l10n.loadingEllipsis
                            : farmer!.isEmpty
                            ? ticket.farmerId
                            : farmer!,
                        id: ticket.farmerId,
                      ),
                      const SizedBox(height: 4),
                      _Person(
                        label: l10n.grievanceSubmittedBy,
                        name: _orDash(ticket.complainant),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _orDash(ticket.submittedLabel),
                        style: AppText.listSubtitle.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    border: Border.all(color: badge),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      ticket.status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: badge,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  open ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.body,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        if (main.isNotEmpty)
          _MainTicketLink(ticketId: main, onTap: () => onMain(main)),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTone.isDark
                    ? const Color(0xFF1C2433)
                    : AppColors.screenBackground,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Column(
                  children: <Widget>[
                    _Line(
                      label: l10n.grievanceDetails,
                      value: _orDash(ticket.subject),
                    ),
                    _Line(
                      label: l10n.grievanceCategory,
                      value: _orDash(ticket.category),
                    ),
                    _Line(
                      label: l10n.grievanceLocation,
                      value: _orDash(location),
                    ),
                    _Line(
                      label: l10n.visitEvidenceSubmittedOn,
                      value: _orDash(ticket.submittedLabel),
                    ),
                    _Line(
                      label: l10n.grievanceAction,
                      value: l10n.visitView,
                      onTap: onView,
                    ),
                    if (onUpload != null)
                      _Line(
                        label: l10n.visitEvidence,
                        value: l10n.grievanceUpload,
                        onTap: onUpload,
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// `Farmer` or `Submitted by` with the person's name, and the farmer's id.
class _Person extends StatelessWidget {
  const _Person({required this.label, required this.name, this.id = ''});

  final String label;
  final String name;
  final String id;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppText.listSubtitle.copyWith(fontSize: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: '$label: ',
            style: style,
            children: <InlineSpan>[
              TextSpan(
                text: name,
                style: style.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTone.ink,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (id.isNotEmpty)
          Text(id, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
      ],
    );
  }
}

/// `Duplicate of 3-C01-0001-0` under a duplicate ticket, open or closed.
class _MainTicketLink extends StatelessWidget {
  const _MainTicketLink({required this.ticketId, required this.onTap});

  final String ticketId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppText.listSubtitle.copyWith(fontSize: 13);
    return Semantics(
      link: true,
      child: GestureDetector(
        key: Key('grievance-main-$ticketId'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text.rich(
            TextSpan(
              text: '${AppLocalizations.of(context).grievanceDuplicateOf} ',
              style: style,
              children: <InlineSpan>[
                TextSpan(
                  text: ticketId,
                  style: style.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTone.link,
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

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool link = onTap != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: link
                    ? AppText.listTitle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTone.link,
                      )
                    : AppText.listTitle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `yyyy-MM-dd` for the grievance list `from_date` and `to_date` filters.
String? _filterDay(DateTime? day) {
  if (day == null) {
    return null;
  }
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}
