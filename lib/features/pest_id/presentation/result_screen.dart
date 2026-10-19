import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sync/offline_sync.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/notice_banner.dart';
import '../data/pest_classifier_service.dart';
import 'widgets/pest_widgets.dart';

class PestResultPage extends ConsumerStatefulWidget {
  const PestResultPage({super.key, required this.result, required this.photo});

  final PestIdResult result;
  final Uint8List photo;

  @override
  ConsumerState<PestResultPage> createState() => _PestResultPageState();
}

class _PestResultPageState extends ConsumerState<PestResultPage> {
  bool _saving = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String match = l10n.matchPercent(widget.result.confidencePercent);
    final String spoken = <String>[
      l10n.pestResults,
      l10n.podBorerName,
      match,
      l10n.podBorerScientific,
      l10n.pestSeverityBadge,
      l10n.podBorerSummary,
      l10n.recommendedAction,
      l10n.actionMonitorTitle,
      l10n.actionMonitorDetail,
      l10n.actionHandPick,
      l10n.actionNaturalTitle,
      l10n.actionNaturalDetail,
      l10n.actionConsult,
      l10n.highSeverityBanner,
    ].join('. ');

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            pestLightBar(title: l10n.pestResults, spoken: spoken),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(4),
                        ),
                        child: Image.memory(
                          widget.photo,
                          width: 128,
                          height: 127,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.podBorerName,
                              style: AppText.section,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.podBorerScientific,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _MatchBadge(label: match),
                            const SizedBox(height: 6),
                            _SeverityPill(label: l10n.pestSeverityBadge),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.podBorerSummary,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(l10n.recommendedAction, style: AppText.section),
                  const SizedBox(height: 16),
                  _ActionRow(
                    title: l10n.actionMonitorTitle,
                    detail: l10n.actionMonitorDetail,
                  ),
                  const SizedBox(height: 18),
                  _ActionRow(title: l10n.actionHandPick),
                  const SizedBox(height: 18),
                  _ActionRow(
                    title: l10n.actionNaturalTitle,
                    detail: l10n.actionNaturalDetail,
                  ),
                  const SizedBox(height: 18),
                  _ActionRow(title: l10n.actionConsult),
                  const SizedBox(height: 20),
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.info_outline,
                      label: l10n.highSeverityBanner,
                      background: AppColors.warningFill,
                      foreground: AppColors.warningText,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: <Widget>[
                  AppButton(
                    label: _saved ? l10n.savedToHistory : l10n.saveToHistory,
                    onPressed: _saved || _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final String note =
        '${l10n.pestId}: ${l10n.podBorerName} · ${l10n.matchPercent(widget.result.confidencePercent)}';
    final SaveResult outcome = await ref
        .read(offlineSyncProvider)
        .saveFarmNote(note);
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _saved = outcome == SaveResult.saved;
    });
  }
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.buttonFill,
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            color: AppColors.onFilled,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _SeverityPill extends StatelessWidget {
  const _SeverityPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.priceDown,
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            color: AppColors.onFilled,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.title, this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.creditFill,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox.square(
            dimension: 40,
            child: Icon(Icons.check, color: AppColors.primary, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: AppText.listTitle),
              if (detail != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(detail!, style: AppText.listSubtitle),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
