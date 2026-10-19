import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/section_header.dart';
import '../application/grievance_list.dart';
import '../data/grievance_catalog.dart';
import 'grievance_status_pill.dart';

class GrievanceDetailPage extends ConsumerStatefulWidget {
  const GrievanceDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<GrievanceDetailPage> createState() =>
      _GrievanceDetailPageState();
}

class _GrievanceDetailPageState extends ConsumerState<GrievanceDetailPage> {
  final TextEditingController _comment = TextEditingController();
  bool _writing = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GrievanceRecord item = ref
        .watch(grievanceListProvider)
        .firstWhere((GrievanceRecord record) => record.id == widget.id);
    final List<({String title, String subtitle, bool done})> events = _events(
      l10n,
      item,
    );
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: item.reference, showReadScreen: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        grievanceTitle(l10n, item),
                        style: AppText.section,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GrievanceStatusPill(statusId: item.statusId),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${grievanceCategoryName(l10n, item.categoryId)} · ${grievanceTypeName(l10n, item.typeId)}',
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.grievanceFiledLine(
                    grievanceRegionName(l10n, item.regionId),
                    grievanceWoredaName(l10n, item.woredaId),
                    grievanceDate(l10n, item.filed),
                  ),
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.grievanceDescriptionHeading),
                const SizedBox(height: 8),
                Text(
                  grievanceDescription(l10n, item),
                  style: AppText.listSubtitle.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.grievanceTimeline),
                const SizedBox(height: 8),
                for (final ({String title, String subtitle, bool done}) event
                    in events) ...<Widget>[
                  MenuRow(
                    icon: event.done ? Icons.check : Icons.chat_bubble_outline,
                    label: event.title,
                    subtitle: event.subtitle,
                    showChevron: false,
                  ),
                  const SizedBox(height: 10),
                ],
                NoticeBanner(
                  data: NoticeBannerData(
                    icon: Icons.verified_user_outlined,
                    label: l10n.grievanceSynced,
                    background: AppColors.greenBackground,
                    foreground: AppColors.toggleOnEnd,
                  ),
                ),
                const SizedBox(height: 12),
                if (_writing) ...<Widget>[
                  AppTextField(
                    label: l10n.grievanceCommentLabel,
                    controller: _comment,
                    hint: l10n.grievanceCommentHint,
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton.secondary(
                  label: l10n.grievanceAddComment,
                  trailing: Icons.chat_bubble_outline,
                  onPressed: () => _onComment(item),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onComment(GrievanceRecord item) {
    if (!_writing) {
      setState(() => _writing = true);
      return;
    }
    final String text = _comment.text.trim();
    if (text.isEmpty) {
      return;
    }
    ref
        .read(grievanceListProvider.notifier)
        .addNote(item.id, GrievanceNote(text: text, date: '14 Oct 2026'));
    _comment.clear();
    setState(() => _writing = false);
  }

  List<({String title, String subtitle, bool done})> _events(
    AppLocalizations l10n,
    GrievanceRecord item,
  ) {
    final String filed = grievanceDate(l10n, item.filed);
    final String updated = grievanceDate(l10n, item.updated);
    final List<({String title, String subtitle, bool done})> events =
        <({String title, String subtitle, bool done})>[
          (title: l10n.grievanceEventSubmitted, subtitle: filed, done: true),
        ];
    if (item.statusId != 'submitted') {
      events.add((
        title: l10n.grievanceEventAssigned,
        subtitle: updated,
        done: true,
      ));
    }
    if (item.statusId == 'inProgress' || item.statusId == 'awaitingYou') {
      events.add((
        title: l10n.grievanceEventInProgress,
        subtitle: l10n.grievanceEventUnderReview,
        done: false,
      ));
    }
    for (final GrievanceNote note in item.notes) {
      events.add((title: note.text, subtitle: note.date, done: false));
    }
    return events;
  }
}
