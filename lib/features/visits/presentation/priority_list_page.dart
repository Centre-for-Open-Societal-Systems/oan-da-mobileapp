import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import 'plan_visit_page.dart';
import 'visit_widgets.dart';

/// Farmers flagged for attention, opened from Priority List.
class PriorityListPage extends StatelessWidget {
  const PriorityListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<_PriorityItem> items = <_PriorityItem>[
      _PriorityItem(
        name: l10n.farmerChaltu,
        issue: l10n.issueArmyworm,
        flag: AppColors.priceDown,
        badge: AppColors.priceDown,
      ),
      _PriorityItem(
        name: l10n.farmerAbebe,
        issue: l10n.issueSalinity,
        flag: AppColors.warningAction,
        badge: const Color(0xFF1D4ED8),
      ),
      _PriorityItem(
        name: l10n.farmerTadesse,
        issue: l10n.issueIrrigation,
        flag: AppColors.body,
        badge: const Color(0xFF1D4ED8),
        outlined: true,
      ),
      _PriorityItem(
        name: l10n.planFarmerName,
        issue: l10n.issueFertilizer,
        flag: AppColors.warningAction,
        badge: const Color(0xFF1D4ED8),
      ),
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.priorityListScreen,
            centerTitle: true,
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('priority-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.assignment_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.priorityListScreen,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.priorityListDetail,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (var index = 0; index < items.length; index++)
                        _PriorityRow(
                          index: index + 1,
                          item: items[index],
                          schedule: l10n.prioritySchedule,
                          onSchedule: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const PlanVisitPage(loadFarmers: true),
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
        ],
      ),
    );
  }
}

class _PriorityItem {
  const _PriorityItem({
    required this.name,
    required this.issue,
    required this.flag,
    required this.badge,
    this.outlined = false,
  });

  final String name;
  final String issue;
  final Color flag;
  final Color badge;
  final bool outlined;
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.index,
    required this.item,
    required this.schedule,
    required this.onSchedule,
  });

  final int index;
  final _PriorityItem item;
  final String schedule;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.buttonBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 18,
              child: Text(
                '$index',
                style: AppText.listSubtitle.copyWith(fontSize: 14),
              ),
            ),
            Icon(
              item.outlined ? Icons.flag_outlined : Icons.flag,
              color: item.flag,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.name,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(6)),
                      border: Border.all(color: item.badge),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        item.issue,
                        style: AppText.listTitle.copyWith(
                          fontSize: 12,
                          color: item.badge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            VisitPill(
              label: schedule,
              icon: Icons.calendar_today_outlined,
              onTap: onSchedule,
            ),
          ],
        ),
      ),
    );
  }
}
