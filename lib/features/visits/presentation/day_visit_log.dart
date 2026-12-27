import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import 'visit_widgets.dart';

enum DayLogKind { visit, gathering }

enum DayLogStatus { scheduled, overdue, completed }

/// One visit or gathering on the selected day.
class DayLogEntry {
  const DayLogEntry({
    required this.time,
    required this.title,
    required this.place,
    required this.kind,
    required this.status,
    required this.id,
    this.canLogOutcome = false,
  });

  final String time;
  final String title;
  final String place;
  final DayLogKind kind;
  final DayLogStatus status;
  final String id;
  final bool canLogOutcome;
}

/// Day list in the earlier time-and-card layout. A tap opens the visit log.
class DayVisitLog extends StatelessWidget {
  const DayVisitLog({
    super.key,
    required this.entries,
    required this.onOpenLog,
    required this.onSort,
  });

  final List<DayLogEntry> entries;
  final ValueChanged<DayLogEntry> onOpenLog;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SizedBox(
              width: VisitTimeRail.timeWidth + VisitTimeRail.gap,
              child: Text(
                l10n.visitTime,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
            ),
            Expanded(
              child: Text(
                l10n.visitVisits,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
            ),
            GestureDetector(
              onTap: onSort,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: SvgPicture.asset(
                  AppImages.sortIcon,
                  width: 24,
                  height: 24,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        VisitTimeRail(
          child: Column(
            children: <Widget>[
              for (final DayLogEntry entry in entries) ...<Widget>[
                _LogCard(
                  entry: entry,
                  l10n: l10n,
                  onTap: () => onOpenLog(entry),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({
    required this.entry,
    required this.l10n,
    required this.onTap,
  });

  final DayLogEntry entry;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool scheduled = entry.status == DayLogStatus.scheduled;
    final bool completed = entry.status == DayLogStatus.completed;
    final Color fill = scheduled
        ? AppColors.visitGreen
        : completed
        ? AppColors.greenBackground
        : AppColors.surface;
    final Color name = switch (entry.status) {
      DayLogStatus.scheduled => AppColors.onFilled,
      DayLogStatus.overdue => AppColors.textPrimary,
      DayLogStatus.completed => AppColors.visitGreen,
    };
    final Color place = scheduled ? AppColors.onFilled : AppColors.body;
    final String badge = switch (entry.status) {
      DayLogStatus.scheduled => l10n.visitScheduled,
      DayLogStatus.overdue => l10n.visitDueToday,
      DayLogStatus.completed => l10n.visitCompleted,
    };
    final Color badgeInk = scheduled || completed
        ? AppColors.visitGreen
        : AppColors.visitDue;
    final Color badgeFill = scheduled || completed
        ? AppColors.greenBackground
        : AppColors.surface;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: VisitTimeRail.timeWidth,
            child: Text(
              entry.time,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: VisitTimeRail.gap),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                border: scheduled
                    ? null
                    : Border.all(color: AppColors.homeCardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listTitle.copyWith(
                              color: name,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              SvgPicture.asset(
                                AppImages.locationBlack,
                                width: 12,
                                height: 12,
                                colorFilter: ColorFilter.mode(
                                  place,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  entry.place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.listSubtitle.copyWith(
                                    color: place,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: badgeFill,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(
                          color: scheduled
                              ? AppColors.greenBackground
                              : badgeInk,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          badge,
                          style: AppText.listTitle.copyWith(
                            color: badgeInk,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
