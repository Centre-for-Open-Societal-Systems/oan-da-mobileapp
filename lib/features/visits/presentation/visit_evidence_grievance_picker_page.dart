import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import 'visit_widgets.dart';

/// Searchable grievance list opened from the visit evidence dropdown.
class VisitEvidenceGrievancePickerPage extends ConsumerStatefulWidget {
  const VisitEvidenceGrievancePickerPage({super.key});

  @override
  ConsumerState<VisitEvidenceGrievancePickerPage> createState() =>
      _VisitEvidenceGrievancePickerPageState();
}

class _VisitEvidenceGrievancePickerPageState
    extends ConsumerState<VisitEvidenceGrievancePickerPage> {
  final TextEditingController _search = TextEditingController();
  List<DaGrievanceTicket> _tickets = const <DaGrievanceTicket>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final LocalAccount? account = await ref.read(accountStoreProvider).read();
      if (!mounted) {
        return;
      }
      if (account == null ||
          account.token.isEmpty ||
          !await ref.read(connectivityPortProvider).isOnline) {
        if (!mounted) {
          return;
        }
        setState(() {
          _loading = false;
          _tickets = const <DaGrievanceTicket>[];
          _error = AppLocalizations.of(context).somethingWentWrong;
        });
        return;
      }
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .grievancesAll();
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        if (result.ok) {
          // Duplicates take no evidence.
          _tickets = <DaGrievanceTicket>[
            for (final DaGrievanceTicket ticket in grievancesFromResponse(
              result.json,
            ))
              if (!ticket.isDuplicate) ticket,
          ];
        } else {
          _tickets = const <DaGrievanceTicket>[];
          _error = result.message;
        }
      });
      if (!result.ok && mounted) {
        await showAppErrorAlert(
          context,
          result.message ?? AppLocalizations.of(context).somethingWentWrong,
        );
      }
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _tickets = const <DaGrievanceTicket>[];
        _error = AppLocalizations.of(context).somethingWentWrong;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<DaGrievanceTicket> shown = <DaGrievanceTicket>[
      for (final DaGrievanceTicket ticket in _tickets)
        if (_matches(ticket, query)) ticket,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.visitEvidencePickerTitle,
            showReadScreen: false,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ListenableBuilder(
              listenable: _search,
              builder: (BuildContext context, Widget? _) {
                final bool filled = AppFieldStyle.hasText(_search.text);
                return TextField(
                  key: const Key('visit-evidence-grievance-search'),
                  controller: _search,
                  style: AppFieldStyle.textStyle(filled, fontSize: 15),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: AppFieldStyle.fill(filled),
                    hintText: l10n.visitEvidenceSearchId,
                    hintStyle: AppFieldStyle.textStyle(false, fontSize: 15),
                    prefixIcon: const Icon(Icons.search, color: AppColors.body),
                    suffixIcon: SearchClearButton(controller: _search),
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
                      borderSide: const BorderSide(color: AppColors.visitGreen),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: ListShimmer(
                      key: Key('visit-evidence-grievance-shimmer'),
                      rows: 5,
                    ),
                  )
                : shown.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Text(
                      _error ?? l10n.visitEvidenceNoGrievances,
                      style: AppText.listSubtitle,
                    ),
                  )
                : ListView.separated(
                    key: const Key('visit-evidence-grievance-list'),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: shown.length,
                    separatorBuilder: (BuildContext context, int index) {
                      return const SizedBox(height: 10);
                    },
                    itemBuilder: (BuildContext context, int index) {
                      final DaGrievanceTicket ticket = shown[index];
                      return _GrievanceChoice(
                        ticket: ticket,
                        onTap: () => Navigator.of(context).pop(ticket.ticketId),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _GrievanceChoice extends StatelessWidget {
  const _GrievanceChoice({required this.ticket, required this.onTap});

  final DaGrievanceTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String detail = <String>[
      if (ticket.category.isNotEmpty) ticket.category,
      if (ticket.subject.isNotEmpty && ticket.subject != ticket.category)
        ticket.subject,
      if (ticket.status.isNotEmpty) ticket.status,
    ].join(' · ');
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('visit-evidence-grievance-${ticket.ticketId}'),
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: DecoratedBox(
          decoration: visitCardDecoration(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  ticket.ticketId,
                  style: AppText.listTitle.copyWith(fontSize: 15),
                ),
                if (detail.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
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

bool _matches(DaGrievanceTicket ticket, String query) {
  if (query.isEmpty) {
    return true;
  }
  return <String>[
    ticket.ticketId,
    ticket.subject,
    ticket.category,
    ticket.complainant,
  ].any((String field) => field.toLowerCase().contains(query));
}
