import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import 'visit_export_sheet.dart';
import 'visit_widgets.dart';

/// Logged outcome for the sample visit with Lelise Gudeta.
class VisitOutcomePage extends StatefulWidget {
  const VisitOutcomePage({super.key});

  @override
  State<VisitOutcomePage> createState() => _VisitOutcomePageState();
}

class _VisitOutcomePageState extends State<VisitOutcomePage> {
  final TextEditingController _purpose = TextEditingController();
  final TextEditingController _response = TextEditingController();
  final TextEditingController _observed = TextEditingController();
  final TextEditingController _advice = TextEditingController();
  final TextEditingController _inputs = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final List<String?> _replacements = <String?>[null, null, null];
  String _evidence = '';
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    _purpose.text = l10n.visitPurposeValue;
    _response.text = l10n.farmerResponseValue;
    _observed.text = l10n.visitObservedValue;
    _advice.text = l10n.visitAdviceValue;
    _inputs.text = l10n.visitInputsValue;
    _next.text = l10n.visitNextValue;
    _filled = true;
  }

  @override
  void dispose() {
    _purpose.dispose();
    _response.dispose();
    _observed.dispose();
    _advice.dispose();
    _inputs.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<String?> _pickFile() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (!mounted || file == null) {
        return null;
      }
      final String name = file.name.trim();
      if (name.isEmpty) {
        return null;
      }
      return name;
    } on Object {
      return null;
    }
  }

  Future<void> _pickEvidence() async {
    final String? name = await _pickFile();
    if (name != null && mounted) {
      setState(() => _evidence = name);
    }
  }

  Future<void> _replace(int index) async {
    final String? name = await _pickFile();
    if (name != null && mounted) {
      setState(() => _replacements[index] = name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<({String title, String meta, bool warning})> documents =
        <({String title, String meta, bool warning})>[
          (
            title: l10n.visitDiploma,
            meta: _replacements[0] ?? l10n.visitDiplomaMeta,
            warning: false,
          ),
          (
            title: l10n.visitClimate,
            meta: _replacements[1] ?? l10n.visitClimateMeta,
            warning: false,
          ),
          (
            title: l10n.visitIpm,
            meta: _replacements[2] ?? l10n.visitIpmMeta,
            warning: _replacements[2] == null,
          ),
        ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.startFarmVisit,
            spoken: <String>[
              l10n.logVisitOutcome,
              l10n.visitOutcomeSubtitle,
              l10n.visitPurpose,
              l10n.farmerResponse,
              l10n.visitObserved,
              l10n.visitAdvice,
              l10n.visitInputs,
              l10n.visitNext,
              l10n.visitPhotos,
              l10n.visitSubmit,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              key: const Key('visit-outcome-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.greenBackground,
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: SizedBox.square(
                            dimension: 42,
                            child: Icon(
                              Icons.article_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.logVisitOutcome,
                                style: AppText.listTitle.copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.visitOutcomeSubtitle,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l10n.visitPurpose,
                  controller: _purpose,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.farmerResponse,
                  controller: _response,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.visitObserved,
                  controller: _observed,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.visitAdvice,
                  controller: _advice,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.visitInputs,
                  controller: _inputs,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.visitNext,
                  controller: _next,
                ),
                const SizedBox(height: 14),
                Text(l10n.visitPhotos, style: AppText.meta),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: _evidence.isEmpty ? l10n.visitUpload : _evidence,
                  child: GestureDetector(
                    onTap: _pickEvidence,
                    behavior: HitTestBehavior.opaque,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.greenBackground,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 112,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.file_upload_outlined,
                              color: AppColors.outlinedLabel,
                              size: 26,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _evidence.isEmpty ? l10n.visitUpload : _evidence,
                              textAlign: TextAlign.center,
                              style: AppText.listSubtitle.copyWith(
                                color: AppColors.outlinedLabel,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Column(
                    children: <Widget>[
                      for (
                        int index = 0;
                        index < documents.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.homeCardBorder,
                          ),
                        _DocumentRow(
                          title: documents[index].title,
                          meta: documents[index].meta,
                          warning: documents[index].warning,
                          viewLabel: l10n.visitView,
                          replaceLabel: l10n.visitReplace,
                          onReplace: () => _replace(index),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: VisitActionButton(
                        label: l10n.visitSaveDraft,
                        filled: false,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: VisitActionButton(
                        label: l10n.visitSubmit,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _ActivityReport(l10n: l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityReport extends StatelessWidget {
  const _ActivityReport({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.greenBackground,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Icon(
                      Icons.article_outlined,
                      color: AppColors.outlinedLabel,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.activityReport,
                        style: AppText.listTitle.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.planAutoCompiled,
                        style: AppText.listSubtitle.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            VisitActionButton(
              label: l10n.activityLog,
              filled: false,
              icon: Icons.description_outlined,
              onPressed: () {},
            ),
            const SizedBox(height: 10),
            VisitActionButton(
              label: l10n.exportReport,
              filled: false,
              icon: Icons.download_outlined,
              onPressed: () => showVisitExportSheet(context),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatTile(
                    value: '0',
                    label: l10n.visitsCompletedStat,
                    icon: Icons.check_circle_outline,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    value: '0',
                    label: l10n.farmersReached,
                    icon: Icons.people_outline,
                    color: const Color(0xFF1D4ED8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatTile(
                    value: '0',
                    label: l10n.advisoriesIssued,
                    icon: Icons.campaign_outlined,
                    color: const Color(0xFF7C3AED),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    value: '0',
                    label: l10n.issuesRaised,
                    icon: Icons.error_outline,
                    color: AppColors.priceDown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatTile(
                    value: '0',
                    label: l10n.followUps,
                    icon: Icons.access_time,
                    color: AppColors.warningAction,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: <Widget>[
              ColoredBox(color: color, child: const SizedBox(width: 4)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              label,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              value,
                              style: AppText.pageTitle.copyWith(
                                fontSize: 22,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(icon, color: color, size: 22),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.title,
    required this.meta,
    required this.warning,
    required this.viewLabel,
    required this.replaceLabel,
    required this.onReplace,
  });

  final String title;
  final String meta;
  final bool warning;
  final String viewLabel;
  final String replaceLabel;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.description_outlined,
            color: AppColors.outlinedLabel,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            warning ? Icons.access_time : Icons.check_circle,
            color: warning ? AppColors.warningAction : AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              VisitLink(label: viewLabel, onTap: () {}),
              VisitLink(label: replaceLabel, onTap: onReplace),
            ],
          ),
        ],
      ),
    );
  }
}
