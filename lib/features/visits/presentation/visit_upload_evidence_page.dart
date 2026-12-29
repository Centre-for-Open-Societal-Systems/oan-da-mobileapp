import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/grievance_evidence_form.dart';
import '../../grievances/presentation/grievance_failure.dart';
import 'visit_evidence_grievance_picker_page.dart';
import 'visit_widgets.dart';

/// Upload-evidence page opened from Visits.
class VisitUploadEvidencePage extends ConsumerStatefulWidget {
  const VisitUploadEvidencePage({super.key});

  @override
  ConsumerState<VisitUploadEvidencePage> createState() =>
      _VisitUploadEvidencePageState();
}

class _VisitUploadEvidencePageState
    extends ConsumerState<VisitUploadEvidencePage> {
  DaGrievanceDetail? _found;
  String? _foundId;
  String _error = '';
  bool _searching = false;
  bool _submitting = false;

  Future<void> _pickGrievance() async {
    final String? ticketId = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const VisitEvidenceGrievancePickerPage(),
      ),
    );
    if (mounted && ticketId != null && ticketId.trim().isNotEmpty) {
      await _select(ticketId.trim());
    }
  }

  Future<void> _select(String ticketId) async {
    setState(() {
      _searching = true;
      _error = '';
      _found = null;
      _foundId = null;
    });
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    String error = '';
    ApiResult? result;
    if (account == null || account.token.isEmpty) {
      error = l10n.grievanceSessionEnded;
    } else if (!online) {
      error = l10n.grievanceNetworkError;
    } else {
      result = await DaServicesApi(ref.read(apiClientProvider))
          .grievance(ticketId);
      if (!result.ok) {
        error = result.status == ApiStatus.notFound
            ? l10n.visitEvidenceNotFound(ticketId)
            : grievanceFailure(l10n, result, l10n.visitEvidenceSearchFailed);
      }
    }
    if (!mounted) {
      return;
    }
    final DaGrievanceDetail? found = error.isEmpty
        ? grievanceDetailFromResponse(result?.json)
        : null;
    setState(() {
      _searching = false;
      _found = found;
      _foundId = found == null
          ? null
          : _ticketIdFromResponse(result?.json, ticketId);
      _error = found == null && error.isEmpty
          ? l10n.visitEvidenceSearchFailed
          : error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? foundId = _foundId;
    final DaGrievanceDetail? found = _found;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceUploadTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('visit-upload-evidence-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        GrievanceEvidenceHeading(
                          title: l10n.grievanceUploadTitle,
                          subtitle: foundId == null
                              ? l10n.visitEvidenceSearchHint
                              : l10n.grievanceUploadHint(foundId),
                        ),
                        Text.rich(
                          TextSpan(
                            text: l10n.visitEvidenceId.toUpperCase(),
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 12,
                              letterSpacing: 0.3,
                            ),
                            children: const <InlineSpan>[
                              TextSpan(
                                text: ' *',
                                style: TextStyle(color: AppColors.priceDown),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        _GrievanceDropdown(
                          value: foundId ?? l10n.visitEvidenceIdHint,
                          filled: foundId != null,
                          enabled: !_searching && !_submitting,
                          onTap: _pickGrievance,
                        ),
                        if (_error.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error,
                              key: const Key('visit-evidence-error'),
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 13,
                                height: 1.35,
                                color: AppColors.priceDown,
                              ),
                            ),
                          ),
                        ],
                        if (_searching) ...<Widget>[
                          const SizedBox(height: 16),
                          const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ],
                        if (foundId != null && found != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            l10n.visitEvidenceVerified,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          _FoundCard(ticketId: foundId, ticket: found),
                        ],
                        const SizedBox(height: 16),
                        GrievanceEvidenceForm(
                          ticketId: foundId,
                          onMissingTicket: () => setState(
                            () => _error = l10n.visitEvidencePickFirst,
                          ),
                          onBusy: (bool busy) =>
                              setState(() => _submitting = busy),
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

/// The chosen grievance, to check before uploading to it.
class _FoundCard extends StatelessWidget {
  const _FoundCard({required this.ticketId, required this.ticket});

  final String ticketId;
  final DaGrievanceDetail ticket;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.homeCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.visitEvidenceFound(ticketId),
              key: const Key('visit-evidence-found'),
              style: AppText.listTitle.copyWith(
                fontSize: 14,
                color: AppColors.visitGreen,
              ),
            ),
            for (final (String label, String value) in <(String, String)>[
              (l10n.grievanceStatusLabel, ticket.status),
              (l10n.grievanceDetails, ticket.subject),
              (l10n.visitEvidenceCategory, ticket.category),
              (l10n.visitEvidenceSubmittedOn, ticket.submittedLabel),
            ]) ...<Widget>[
              const SizedBox(height: 8),
              Text(label, style: AppText.listSubtitle.copyWith(fontSize: 12)),
              Text(
                value.isEmpty ? '—' : value,
                style: AppText.listTitle.copyWith(fontSize: 13.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GrievanceDropdown extends StatelessWidget {
  const _GrievanceDropdown({
    required this.value,
    required this.filled,
    required this.enabled,
    required this.onTap,
  });

  final String value;
  final bool filled;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: value,
      child: GestureDetector(
        key: const Key('visit-evidence-id'),
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: AppColors.homeCardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    value,
                    style: AppFieldStyle.textStyle(filled, fontSize: 15),
                  ),
                ),
                const Icon(Icons.expand_more, color: AppColors.body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String? _ticketIdFromResponse(Map<String, Object?>? json, String fallbackId) {
  final Object? data = json?['data'];
  if (data is! Map) {
    return null;
  }
  final Map<String, Object?> ticket = data.map(
    (Object? key, Object? value) => MapEntry<String, Object?>('$key', value),
  );
  final String ticketId =
      _text(ticket['ticket_number']) ??
      _text(ticket['ticket_id']) ??
      _text(ticket['name']) ??
      fallbackId;
  if (ticketId.isEmpty) {
    return null;
  }
  return ticketId;
}

String? _text(Object? value) {
  if (value == null) {
    return null;
  }
  final String text = '$value'.trim();
  if (text.isEmpty || text == 'null') {
    return null;
  }
  return text;
}
