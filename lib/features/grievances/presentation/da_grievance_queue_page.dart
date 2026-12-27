import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/farmers_widgets.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'da_grievance_detail_page.dart';
import 'da_grievance_upload_page.dart';
import 'da_raise_grievance_page.dart';
import 'grievance_filters.dart';

const Color _statusBlue = Color(0xFF1D4ED8);
const Color _statusGray = Color(0xFF667085);

/// Grievance queue opened from the Grievances service.
///
/// A signed-in online session loads the summary cards and the ticket page.
/// Offline, or with no token, the sample queue stays on screen.
class DaGrievanceQueuePage extends ConsumerStatefulWidget {
  const DaGrievanceQueuePage({super.key});

  @override
  ConsumerState<DaGrievanceQueuePage> createState() =>
      _DaGrievanceQueuePageState();
}

class _DaGrievanceQueuePageState extends ConsumerState<DaGrievanceQueuePage> {
  final TextEditingController _search = TextEditingController();
  int? _open;
  List<DaGrievanceCard>? _cards;
  List<DaGrievanceTicket>? _tickets;
  List<String> _optionCategories = const <String>[];
  final Map<String, List<String>> _categoryVariants = <String, List<String>>{};

  void _rememberCategory(String category) {
    final String value = category.trim();
    if (value.isEmpty) {
      return;
    }
    final List<String> variants = _categoryVariants.putIfAbsent(
      grievanceOptionKey(value),
      () => <String>[],
    );
    if (!variants.contains(value)) {
      variants.add(value);
    }
  }

  GrievanceFilters _filters = const GrievanceFilters();
  bool _loading = true;

  /// Summary-card status sent on the list request. The registry can return a
  /// ticket whose own status differs, so the list is not matched again locally.
  bool _statusFromServer = false;
  int _listLoad = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() {
          _loading = false;
          _tickets = const <DaGrievanceTicket>[];
        });
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() {
          _loading = false;
          _tickets = const <DaGrievanceTicket>[];
        });
      }
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    try {
      final ApiResult summary = await api.grievanceSummary();
      if (!mounted) {
        return;
      }
      if (summary.ok) {
        final List<DaGrievanceCard> cards = grievanceCardsFromResponse(
          summary.json,
        );
        setState(() => _cards = cards);
      }
    } on Object {
      // Summary counts stay empty when the service does not answer.
    }
    try {
      final ApiResult options = await api.grievanceOptions();
      if (mounted && options.ok) {
        final DaGrievanceOptions? parsed = grievanceOptionsFromResponse(
          options.json,
        );
        for (final DaGrievanceCategoryOption category
            in parsed?.categories ?? const <DaGrievanceCategoryOption>[]) {
          _rememberCategory(category.label);
          category.aliases.forEach(_rememberCategory);
        }
        setState(() {
          _optionCategories = <String>[
            for (final DaGrievanceCategoryOption category
                in parsed?.categories ?? const <DaGrievanceCategoryOption>[])
              if (category.label.trim().isNotEmpty) category.label.trim(),
          ];
        });
      }
    } on Object {
      // Category choices stay empty until a later load returns them.
    }
    await _loadTickets(api);
  }

  /// Reloads the ticket list for the filters now on screen.
  ///
  /// A status that the summary cards publish is sent as `status`, matching the
  /// web queue. Other statuses, such as `Escalated`, stay a local match because
  /// the list endpoint does not treat them as summary filters.
  Future<void> _loadTickets(DaServicesApi api) async {
    final int load = ++_listLoad;
    final String status = _filters.status.trim();
    final bool serverStatus =
        status.isNotEmpty && _summaryStatuses().contains(status);
    try {
      final String category = _filters.category;
      final List<String> variants = <String>[
        category,
        if (category.isNotEmpty)
          for (final String variant
              in _categoryVariants[grievanceOptionKey(category)] ??
                  const <String>[])
            if (variant != category) variant,
      ];
      final String? fromDate = _filterDay(_filters.from);
      final String? toDate = _filterDay(_filters.to);
      final List<ApiResult> lists = await Future.wait(<Future<ApiResult>>[
        for (final String variant in variants)
          api.grievancesAll(
            status: serverStatus ? status : null,
            category: variant,
            fromDate: fromDate,
            toDate: toDate,
          ),
      ]);
      if (!mounted || load != _listLoad) {
        return;
      }
      final Set<String> seen = <String>{};
      final List<DaGrievanceTicket> tickets = <DaGrievanceTicket>[
        for (final ApiResult list in lists)
          if (list.ok)
            for (final DaGrievanceTicket ticket in grievancesFromResponse(
              list.json,
            ))
              if (seen.add(ticket.ticketId.trim())) ticket,
      ];
      for (final DaGrievanceTicket ticket in tickets) {
        _rememberCategory(ticket.category);
      }
      setState(() {
        _loading = false;
        _statusFromServer = serverStatus;
        _tickets = tickets;
      });
    } on Object {
      if (mounted && load == _listLoad) {
        setState(() {
          _loading = false;
          _statusFromServer = false;
          _tickets = const <DaGrievanceTicket>[];
        });
      }
    }
  }

  Set<String> _summaryStatuses() {
    return <String>{
      for (final DaGrievanceCard card in _cards ?? const <DaGrievanceCard>[])
        if (card.status.trim().isNotEmpty && card.status.trim() != 'All')
          card.status.trim(),
    };
  }

  List<_Row> _rows(AppLocalizations l10n) {
    final List<DaGrievanceTicket> tickets =
        _tickets ?? const <DaGrievanceTicket>[];
    return <_Row>[
      for (final DaGrievanceTicket ticket in tickets)
        if (_statusFromServer || grievancePassesFilters(ticket, _filters))
          _Row(
            id: ticket.ticketId,
            status: ticket.status,
            details: ticket.subject,
            category: ticket.category,
            location: ticket.location,
            submitted: ticket.submittedLabel,
            complainant: ticket.complainant,
            ticket: ticket,
          ),
    ];
  }

  List<String> _choices(String Function(DaGrievanceTicket ticket) read) {
    final List<String> values = <String>[];
    for (final DaGrievanceTicket ticket
        in _tickets ?? const <DaGrievanceTicket>[]) {
      final String text = read(ticket).trim();
      if (text.isNotEmpty && !values.contains(text)) {
        values.add(text);
      }
    }
    return values;
  }

  List<String> _categoryChoices() {
    return uniqueGrievanceOptions(<String>[
      for (final String category in _optionCategories)
        if (category.isNotEmpty) category,
      ..._choices((DaGrievanceTicket ticket) => ticket.category),
    ]);
  }

  List<String> _statusChoices() {
    final List<String> values = <String>[];
    for (final DaGrievanceCard card in _cards ?? const <DaGrievanceCard>[]) {
      final String status = card.status.trim();
      if (status.isEmpty || status == 'All' || values.contains(status)) {
        continue;
      }
      values.add(status);
    }
    for (final String status in _choices(
      (DaGrievanceTicket ticket) => ticket.status,
    )) {
      if (!values.contains(status)) {
        values.add(status);
      }
    }
    return uniqueGrievanceOptions(values);
  }

  Future<void> _openFilters() async {
    final GrievanceFilters? chosen = await showGrievanceFiltersDialog(
      context,
      initial: _filters,
      categories: _categoryChoices(),
      statuses: _statusChoices(),
    );
    if (!mounted || chosen == null) {
      return;
    }
    setState(() {
      _filters = chosen;
      _open = null;
    });
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    await _loadTickets(DaServicesApi(ref.read(apiClientProvider)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<_Row> rows = <_Row>[
      for (final _Row row in _rows(l10n))
        if (query.isEmpty || row.matches(query)) row,
    ];
    final List<DaGrievanceCard>? cards = _cards;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievances, showReadScreen: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: AppButton(
              label: '+ ${l10n.grievanceRaise}',
              onPressed: () async {
                final Object? raised = await Navigator.of(context).push<Object>(
                  MaterialPageRoute<Object>(
                    builder: (_) => const DaRaiseGrievancePage(),
                  ),
                );
                if (raised == true || raised is String) {
                  _load();
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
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
            if (cards != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _LiveStats(cards: cards),
              ),
            if (cards != null) const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FarmerSearchBar(
                controller: _search,
                hint: l10n.farmersSearchHint,
                onChanged: (_) => setState(() => _open = null),
                onFilter: _openFilters,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                key: const Key('grievance-queue-list'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: <Widget>[
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: EmptyState(
                        icon: Icons.report_gmailerrorred_outlined,
                        title: l10n.grievanceQueueEmptyTitle,
                        message: l10n.grievanceQueueEmptyMessage,
                      ),
                    )
                  else
                    DecoratedBox(
                      decoration: visitCardDecoration(),
                      child: Column(
                        children: <Widget>[
                          for (
                            int index = 0;
                            index < rows.length;
                            index++
                          ) ...<Widget>[
                            if (index > 0)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.homeCardBorder,
                              ),
                            _Ticket(
                              row: rows[index],
                              open: _open == index,
                              onToggle: () => setState(() {
                                _open = _open == index ? null : index;
                              }),
                              onUpload: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => DaGrievanceUploadPage(
                                      ticketId: rows[index].id,
                                    ),
                                  ),
                                );
                              },
                              onView: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => DaGrievanceDetailPage(
                                      ticket: rows[index].ticket,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row {
  const _Row({
    required this.id,
    required this.status,
    required this.details,
    required this.category,
    required this.location,
    required this.submitted,
    required this.complainant,
    this.ticket,
  });

  final String id;
  final String status;
  final String details;
  final String category;
  final String location;
  final String submitted;
  final String complainant;
  final DaGrievanceTicket? ticket;

  bool matches(String query) {
    return <String>[
      id,
      status,
      details,
      category,
      location,
      submitted,
      complainant,
    ].any((String value) => value.toLowerCase().contains(query));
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
  const _LiveStats({required this.cards});

  final List<DaGrievanceCard> cards;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (cards.isEmpty) {
      return const SizedBox.shrink();
    }
    return _StatStrip(
      cards: <Widget>[
        for (final DaGrievanceCard card in cards) _card(l10n, card),
      ],
    );
  }

  Widget _card(AppLocalizations l10n, DaGrievanceCard card) {
    return _Stat(
      label: _cardLabel(l10n, card),
      value: '${card.count}',
      color: _cardStyle(card.status),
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

String _orNa(String value) {
  final String text = value.trim();
  return text.isEmpty ? 'NA' : text;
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
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.buttonBorder),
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
    required this.row,
    required this.open,
    required this.onToggle,
    required this.onView,
    required this.onUpload,
  });

  final _Row row;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onView;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color badge = _badgeStyle(row.status).color;
    return Column(
      children: <Widget>[
        GestureDetector(
          onTap: onToggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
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
                        row.id,
                        style: AppText.listTitle.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              _orNa(row.complainant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _orNa(row.submitted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle.copyWith(fontSize: 12),
                          ),
                        ],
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
                      row.status,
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
                    _Line(label: l10n.grievanceDetails, value: row.details),
                    _Line(label: l10n.grievanceCategory, value: row.category),
                    _Line(label: l10n.grievanceLocation, value: row.location),
                    _Line(
                      label: l10n.grievanceSubmittedOn,
                      value: row.submitted,
                    ),
                    _Line(
                      label: l10n.grievanceAction,
                      value: l10n.visitView,
                      onTap: onView,
                    ),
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
