import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/section_header.dart';
import '../application/library_marks.dart';
import '../data/library_catalog.dart';

class LibraryResourcePage extends ConsumerStatefulWidget {
  const LibraryResourcePage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<LibraryResourcePage> createState() =>
      _LibraryResourcePageState();
}

class _LibraryResourcePageState extends ConsumerState<LibraryResourcePage> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LibraryResource item = libraryResources.firstWhere(
      (LibraryResource resource) => resource.id == widget.id,
    );
    final LibraryMarkState marks = ref.watch(libraryMarksProvider);
    final bool saved = marks.isSaved(item.id);
    final bool downloaded = marks.isDownloaded(item.id);
    final List<LibraryStep> steps = librarySteps(l10n, item.id);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: libraryTitle(l10n, item.id)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Text(libraryHeadline(l10n, item), style: AppText.welcome),
                const SizedBox(height: 4),
                Text(
                  libraryDetailMeta(l10n, item),
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 16),
                if (item.kind == 'video') ...<Widget>[
                  _VideoPoster(
                    playing: _playing,
                    label: _playing ? l10n.libraryPause : l10n.libraryPlay,
                    onTap: () => setState(() => _playing = !_playing),
                  ),
                  const SizedBox(height: 12),
                  _QualityRow(
                    label: '${item.sizeLabel} · ${l10n.libraryLowQuality}',
                    hd: l10n.libraryHd,
                  ),
                  const SizedBox(height: 16),
                ] else ...<Widget>[
                  Text(
                    libraryBody(l10n, item.id),
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (item.kind == 'tip') ...<Widget>[
                  SectionHeader(title: l10n.libraryPracticalSteps),
                  const SizedBox(height: 8),
                ],
                for (int index = 0; index < steps.length; index++) ...<Widget>[
                  _StepCard(number: index + 1, step: steps[index]),
                  const SizedBox(height: 10),
                ],
                if (item.kind != 'tip') ...<Widget>[
                  AppButton(
                    label: item.kind == 'video'
                        ? l10n.libraryDownloadVideo
                        : l10n.libraryDownloadOffline,
                    trailing: downloaded
                        ? Icons.download_done
                        : Icons.file_download_outlined,
                    onPressed: () {
                      ref.read(libraryMarksProvider.notifier).download(item.id);
                    },
                  ),
                  const SizedBox(height: AppButton.gap),
                  AppButton.secondary(
                    label: l10n.librarySave,
                    trailing: saved ? Icons.bookmark : Icons.bookmark_border,
                    onPressed: () {
                      ref
                          .read(libraryMarksProvider.notifier)
                          .toggleSaved(item.id);
                    },
                  ),
                ],
                if (item.kind == 'video') ...<Widget>[
                  const SizedBox(height: 20),
                  SectionHeader(title: l10n.libraryTranscript),
                  const SizedBox(height: 8),
                  Text(
                    libraryBody(l10n, item.id),
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.info_outline,
                      label: l10n.libraryStreamNotice,
                      background: AppColors.greenBackground,
                      foreground: AppColors.toggleOnEnd,
                    ),
                  ),
                ],
                if (item.kind == 'tip')
                  AppButton(
                    label: l10n.librarySaveTip,
                    trailing: saved ? Icons.bookmark : Icons.bookmark_border,
                    onPressed: () {
                      ref
                          .read(libraryMarksProvider.notifier)
                          .toggleSaved(item.id);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.step});

  final int number;
  final LibraryStep step;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '$number',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(step.title, style: AppText.listTitle),
                  const SizedBox(height: 2),
                  Text(
                    step.body,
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
    );
  }
}

class _VideoPoster extends StatelessWidget {
  const _VideoPoster({
    required this.playing,
    required this.label,
    required this.onTap,
  });

  final bool playing;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.statusFill,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              color: AppColors.primary,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}

class _QualityRow extends StatelessWidget {
  const _QualityRow({required this.label, required this.hd});

  final String label;
  final String hd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.toggleOnEnd,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(6)),
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.primary),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  hd,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
