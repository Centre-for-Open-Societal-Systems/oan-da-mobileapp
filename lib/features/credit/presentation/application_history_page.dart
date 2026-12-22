import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/status_pill.dart';
import '../application/application_history.dart';
import '../data/credit_catalog.dart';
import 'application_status_page.dart';

class ApplicationHistoryPage extends ConsumerWidget {
  const ApplicationHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<CreditApplication> applications = ref.watch(
      applicationHistoryProvider,
    );
    final bool loading = ref.watch(applicationHistoryProvider.notifier).loading;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.applicationHistory),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                if (loading && applications.isEmpty)
                  const ListShimmer(
                    key: Key('application-history-shimmer'),
                    rows: 3,
                  )
                else if (applications.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: EmptyState(
                      icon: Icons.description_outlined,
                      title: l10n.applicationsEmptyTitle,
                      message: l10n.applicationsEmptyMessage,
                    ),
                  )
                else
                  for (final CreditApplication item
                      in applications) ...<Widget>[
                    MenuRow(
                      icon: Icons.description_outlined,
                      label: item.id,
                      subtitle: item.title,
                      showChevron: false,
                      trailing: _HistoryBadge(
                        status: item.status,
                        statusLabel: item.statusLabel,
                        l10n: l10n,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ApplicationStatusPage(application: item),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryBadge extends StatelessWidget {
  const _HistoryBadge({
    required this.status,
    required this.statusLabel,
    required this.l10n,
  });

  final String status;
  final String statusLabel;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String label = switch (status) {
      'approved' => l10n.statusApproved,
      'repaid' => l10n.statusRepaid,
      'underReview' => l10n.underReview,
      _ => statusLabel.isEmpty ? l10n.underReview : statusLabel,
    };
    final bool solid = status == 'underReview' || status == 'open';
    return StatusPill(
      label: label,
      background: solid ? AppColors.buttonFill : AppColors.greenBackground,
      foreground: solid ? AppColors.onFilled : AppColors.toggleOnEnd,
    );
  }
}
