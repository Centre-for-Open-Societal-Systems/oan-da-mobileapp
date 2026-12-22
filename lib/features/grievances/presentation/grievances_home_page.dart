import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../application/grievance_list.dart';
import '../data/grievance_catalog.dart';
import 'grievance_detail_page.dart';
import 'grievance_status_pill.dart';
import 'submit_grievance_page.dart';
import 'track_grievance_page.dart';

class GrievancesHomePage extends ConsumerStatefulWidget {
  const GrievancesHomePage({super.key});

  @override
  ConsumerState<GrievancesHomePage> createState() => _GrievancesHomePageState();
}

class _GrievancesHomePageState extends ConsumerState<GrievancesHomePage> {
  int _filter = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    if (!mounted) {
      return;
    }
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!online || !mounted) {
      return;
    }
    setState(() => _loading = true);
    await ref.read(grievanceListProvider.notifier).reload();
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  void _submit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SubmitGrievancePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String filter = grievanceFilters[_filter];
    final List<GrievanceRecord> all = ref.watch(grievanceListProvider);
    final List<GrievanceRecord> items = <GrievanceRecord>[
      for (final GrievanceRecord item in all)
        if (grievanceMatches(item.statusId, filter)) item,
    ];
    if (all.isEmpty) {
      return BusyOverlay(
        busy: false,
        child: Scaffold(
          backgroundColor: pageBackground(context),
          body: Column(
            children: <Widget>[
              ScreenAppBar(
                title: l10n.grievances,
                spoken: l10n.noGrievancesYet,
              ),
              Expanded(
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
                        child: ListShimmer(
                          key: Key('grievances-home-shimmer'),
                          rows: 4,
                        ),
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: EmptyState(
                            icon: Icons.chat_bubble_outline,
                            title: l10n.noGrievancesYet,
                            message: l10n.noGrievancesMessage,
                          ),
                        ),
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: AppButton(
                    label: l10n.submitGrievance,
                    trailing: Icons.add,
                    onPressed: () => _submit(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return BusyOverlay(
      busy: _loading,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            ScreenAppBar(
              title: l10n.grievances,
              spoken: <String>[
                l10n.grievances,
                l10n.grievanceHelpTitle,
                l10n.grievanceHelpBody,
                l10n.submitGrievance,
                l10n.trackGrievance,
              ].join('. '),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: <Widget>[
                  const Icon(
                    Icons.feedback_outlined,
                    color: AppColors.primary,
                    size: 42,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.grievanceHelpTitle,
                    textAlign: TextAlign.center,
                    style: AppText.pageTitle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.grievanceHelpBody,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ChipStrip(
                    padding: EdgeInsets.zero,
                    labels: <String>[
                      for (final String id in grievanceFilters)
                        grievanceFilterLabel(l10n, id),
                    ],
                    selectedIndex: _filter,
                    onSelected: (int index) => setState(() => _filter = index),
                  ),
                  const SizedBox(height: 12),
                  for (final GrievanceRecord item in items) ...<Widget>[
                    MenuRow(
                      icon: grievanceIcon(item.categoryId),
                      label: grievanceTitle(l10n, item),
                      subtitle:
                          '${grievanceCategoryName(l10n, item.categoryId)} · ${grievanceTypeName(l10n, item.typeId)}',
                      subtitleMaxLines: 1,
                      trailing: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: GrievanceStatusPill(statusId: item.statusId),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GrievanceDetailPage(id: item.id),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 6),
                  AppButton(
                    label: l10n.submitGrievance,
                    trailing: Icons.add,
                    onPressed: () => _submit(context),
                  ),
                  const SizedBox(height: 12),
                  AppButton.secondary(
                    label: l10n.trackGrievance,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TrackGrievancePage(),
                        ),
                      );
                    },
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
