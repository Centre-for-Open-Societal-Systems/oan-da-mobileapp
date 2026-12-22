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
  bool _loading = true;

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
      final ApiResult list = await api.grievances();
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _tickets = list.ok
            ? grievancesFromResponse(list.json)
            : const <DaGrievanceTicket>[];
      });
    } on Object {
      if (mounted) {
        setState(() {
          _loading = false;
          _tickets = const <DaGrievanceTicket>[];
        });
      }
    }
  }

  List<_Row> _rows(AppLocalizations l10n) {
    final List<DaGrievanceTicket> tickets =
        _tickets ?? const <DaGrievanceTicket>[];
    return <_Row>[
      for (final DaGrievanceTicket ticket in tickets)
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
          Expanded(
            child: ListView(
              key: const Key('grievance-queue-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                AppButton(
                  label: '+ ${l10n.grievanceRaise}',
                  onPressed: () async {
                    final Object? raised = await Navigator.of(context)
                        .push<Object>(
                          MaterialPageRoute<Object>(
                            builder: (_) => const DaRaiseGrievancePage(),
                          ),
                        );
                    if (raised == true || raised is String) {
                      _load();
                      if (raised is String && raised.isNotEmpty && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${l10n.grievanceSubmittedOk} $raised',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const ListShimmer(
                    key: Key('grievance-queue-shimmer'),
                    rows: 4,
                    showStats: true,
                  )
                else ...<Widget>[
                  if (cards != null) _LiveStats(cards: cards),
                  if (cards != null) const SizedBox(height: 12),
                  FarmerSearchBar(
                    controller: _search,
                    hint: l10n.farmersSearchHint,
                    onChanged: (_) => setState(() => _open = null),
                  ),
                  const SizedBox(height: 12),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: EmptyState(
                        icon: Icons.report_gmailerrorred_outlined,
                        title: l10n.grievanceQueueEmptyTitle,
                        message: l10n.grievanceQueueEmptyMessage,
                      ),
                    )
                  else if (rows.isNotEmpty)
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
              ],
            ),
          ),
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
    return Column(
      children: <Widget>[
        _StatRow(
          left: _Stat(
            label: l10n.grievanceFilterAll,
            value: l10n.grievanceAllCount,
            color: _statusBlue,
            icon: Icons.circle_outlined,
          ),
          right: _Stat(
            label: l10n.grievanceStatusSubmitted,
            value: l10n.grievanceSubmittedCount,
            color: _statusGray,
            icon: Icons.layers_outlined,
          ),
        ),
        const SizedBox(height: 10),
        _StatRow(
          left: _Stat(
            label: l10n.grievanceStatusAssigned,
            value: l10n.grievanceAssignedCount,
            color: _statusBlue,
            icon: Icons.circle_outlined,
          ),
          right: _Stat(
            label: l10n.grievanceReopened,
            value: l10n.grievanceReopenedCount,
            color: _statusBlue,
            icon: Icons.circle_outlined,
          ),
        ),
        const SizedBox(height: 10),
        _StatRow(
          left: _Stat(
            label: l10n.grievanceStatusInProgress,
            value: l10n.grievanceProgressCount,
            color: _statusBlue,
            icon: Icons.circle_outlined,
          ),
          right: _Stat(
            label: l10n.grievanceDuplicates,
            value: l10n.grievanceDuplicatesCount,
            color: _statusGray,
            icon: Icons.layers_outlined,
          ),
        ),
        const SizedBox(height: 10),
        _StatRow(
          left: _Stat(
            label: l10n.grievanceRejected,
            value: l10n.grievanceRejectedCount,
            color: AppColors.priceDown,
            icon: Icons.cancel_outlined,
          ),
          right: _Stat(
            label: l10n.grievanceResolved,
            value: l10n.grievanceResolvedCount,
            color: AppColors.primary,
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _Stat(
                label: l10n.grievanceStatusClosed,
                value: l10n.grievanceClosedCount,
                color: _statusGray,
                icon: Icons.layers_outlined,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(child: SizedBox.shrink()),
          ],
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
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < cards.length; start += 2) {
      final DaGrievanceCard left = cards[start];
      final DaGrievanceCard? right = start + 1 < cards.length
          ? cards[start + 1]
          : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: start == 0 ? 0 : 10),
          child: Row(
            children: <Widget>[
              Expanded(child: _card(l10n, left)),
              const SizedBox(width: 10),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _card(l10n, right),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _card(AppLocalizations l10n, DaGrievanceCard card) {
    final ({Color color, IconData icon}) style = _cardStyle(card.status);
    return _Stat(
      label: _cardLabel(l10n, card),
      value: '${card.count}',
      color: style.color,
      icon: style.icon,
    );
  }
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

({Color color, IconData icon}) _cardStyle(String status) {
  return switch (status) {
    'Rejected' => (color: AppColors.priceDown, icon: Icons.cancel_outlined),
    'Resolved' => (color: AppColors.primary, icon: Icons.check_circle_outline),
    'Submitted' ||
    'Duplicate' ||
    'Closed' => (color: _statusGray, icon: Icons.layers_outlined),
    _ => (color: _statusBlue, icon: Icons.circle_outlined),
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

class _StatRow extends StatelessWidget {
  const _StatRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return FarmerStatCard(label: label, value: value, color: color, icon: icon);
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
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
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
                    Icon(
                      open ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.body,
                      size: 22,
                    ),
                  ],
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
