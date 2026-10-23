import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../application/youtube_library.dart';
import '../data/youtube_catalog.dart';
import 'library_player_page.dart';

class LibraryHomePage extends ConsumerStatefulWidget {
  const LibraryHomePage({super.key});

  @override
  ConsumerState<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends ConsumerState<LibraryHomePage> {
  bool _onScroll(ScrollNotification note) {
    if (note.metrics.axis != Axis.vertical ||
        note.metrics.maxScrollExtent <= 0) {
      return false;
    }
    if (note.metrics.pixels < note.metrics.maxScrollExtent - 280) {
      return false;
    }
    ref.read(youtubeLibraryProvider.notifier).loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final YoutubeLibraryState channel = ref.watch(youtubeLibraryProvider);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.library,
            spoken: <String>[
              l10n.library,
              l10n.libraryHeading,
              l10n.libraryIntro,
              l10n.libraryContent,
            ].join('. '),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: <Widget>[
                  const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.primary,
                    size: 42,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.libraryHeading,
                    textAlign: TextAlign.center,
                    style: AppText.pageTitle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.libraryIntro,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(title: l10n.libraryContent),
                  const SizedBox(height: 8),
                  ChipStrip(
                    padding: EdgeInsets.zero,
                    labels: <String>[l10n.libraryFilterVideos],
                    selectedIndex: 0,
                    onSelected: (_) {},
                  ),
                  const SizedBox(height: 12),
                  ..._channelSection(context, l10n, channel),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _channelSection(
    BuildContext context,
    AppLocalizations l10n,
    YoutubeLibraryState channel,
  ) {
    if (channel.videos.isEmpty && !channel.loading && !channel.failed) {
      return const <Widget>[];
    }
    final String videoLabel = l10n.libraryVideo;
    return <Widget>[
      if (channel.loading && channel.videos.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(l10n.loadingEllipsis, style: AppText.listSubtitle),
        ),
      if (channel.failed && channel.videos.isEmpty) ...<Widget>[
        Text(l10n.libraryVideosError, style: AppText.listSubtitle),
        const SizedBox(height: 12),
        AppButton.secondary(
          label: l10n.retry,
          onPressed: () => ref.read(youtubeLibraryProvider.notifier).retry(),
        ),
      ],
      for (final ChannelVideo video in channel.videos) ...<Widget>[
        MenuRow(
          icon: Icons.menu_book_outlined,
          label: video.title,
          subtitle: _videoSubtitle(videoLabel, video),
          subtitleMaxLines: 1,
          showChevron: false,
          trailing: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: StatusPill(
              label: videoLabel,
              background: AppColors.greenBackground,
              foreground: AppColors.toggleOnEnd,
            ),
          ),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LibraryPlayerPage(video: video),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
      ],
      if (channel.failed && channel.videos.isNotEmpty) ...<Widget>[
        Text(l10n.libraryVideosError, style: AppText.listSubtitle),
        const SizedBox(height: 12),
      ],
      if (channel.loadingMore)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (channel.hasMore || (channel.failed && channel.videos.isNotEmpty))
        AppButton.secondary(
          label: channel.failed ? l10n.retry : l10n.libraryLoadMore,
          onPressed: () => ref.read(youtubeLibraryProvider.notifier).retry(),
        ),
    ];
  }
}

String _videoSubtitle(String videoLabel, ChannelVideo video) {
  final String detail = video.duration.isNotEmpty
      ? video.duration
      : video.published;
  if (detail.isEmpty) {
    return videoLabel;
  }
  return '$videoLabel · $detail';
}
