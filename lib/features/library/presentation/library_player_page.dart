import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/client_header.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../application/youtube_library.dart';
import '../data/youtube_catalog.dart';

/// Builds the in-app player for a channel video. Tests can replace it.
final libraryPlayerBuilderProvider = Provider<Widget Function(ChannelVideo)>(
  (Ref ref) =>
      (ChannelVideo video) => LibraryYoutubeView(video: video),
);

class LibraryPlayerPage extends ConsumerStatefulWidget {
  const LibraryPlayerPage({super.key, required this.video});

  final ChannelVideo video;

  @override
  ConsumerState<LibraryPlayerPage> createState() => _LibraryPlayerPageState();
}

class _LibraryPlayerPageState extends ConsumerState<LibraryPlayerPage> {
  final ScrollController _scroll = ScrollController();
  late ChannelVideo _video = widget.video;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _select(ChannelVideo video) {
    if (video.id == _video.id) {
      return;
    }
    setState(() => _video = video);
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final YoutubeLibraryState channel = ref.watch(youtubeLibraryProvider);
    final List<ChannelVideo> others = <ChannelVideo>[
      for (final ChannelVideo item in channel.videos)
        if (item.id != _video.id) item,
    ];
    final Widget player = ref.watch(libraryPlayerBuilderProvider)(_video);
    final String meta = _videoMeta(l10n, _video);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LightAppBar(
            title: _video.title,
            spoken: <String>[
              _video.title,
              meta,
              if (others.isNotEmpty) l10n.libraryMoreVideos,
              for (final ChannelVideo item in others) item.title,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Text(_video.title, style: AppText.welcome),
                const SizedBox(height: 4),
                Text(meta, style: AppText.listSubtitle.copyWith(fontSize: 13)),
                const SizedBox(height: 16),
                KeyedSubtree(key: ValueKey<String>(_video.id), child: player),
                if (others.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  SectionHeader(title: l10n.libraryMoreVideos),
                  const SizedBox(height: 8),
                  _MoreVideoGrid(videos: others, onTap: _select),
                ],
                if (channel.loadingMore)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (channel.hasMore ||
                    (channel.failed && channel.videos.isNotEmpty))
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: AppButton.secondary(
                      label: channel.failed ? l10n.retry : l10n.libraryLoadMore,
                      onPressed: () {
                        ref.read(youtubeLibraryProvider.notifier).retry();
                      },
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

String _videoMeta(AppLocalizations l10n, ChannelVideo video) {
  return <String>[
    l10n.libraryVideo,
    if (video.duration.isNotEmpty) video.duration,
    if (video.published.isNotEmpty) video.published,
  ].join(' · ');
}

class _MoreVideoGrid extends StatelessWidget {
  const _MoreVideoGrid({required this.videos, required this.onTap});

  final List<ChannelVideo> videos;
  final ValueChanged<ChannelVideo> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int index = 0; index < videos.length; index += 2)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _MoreVideoCard(
                      video: videos[index],
                      onTap: () => onTap(videos[index]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: index + 1 < videos.length
                        ? _MoreVideoCard(
                            video: videos[index + 1],
                            onTap: () => onTap(videos[index + 1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MoreVideoCard extends StatelessWidget {
  const _MoreVideoCard({required this.video, required this.onTap});

  final ChannelVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String detail = <String>[
      if (video.duration.isNotEmpty) video.duration,
      if (video.published.isNotEmpty) video.published,
    ].join(' · ');
    final bool dark = AppTone.isDark;
    return Semantics(
      button: true,
      label: video.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(
              color: dark ? AppColors.textSecondary : AppColors.buttonBorder,
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      const ColoredBox(color: AppColors.serviceBackground),
                      if (video.thumbnailUrl.isNotEmpty)
                        Image.network(
                          video.thumbnailUrl,
                          headers: ClientHeader.forUrl(video.thumbnailUrl),
                          fit: BoxFit.cover,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) {
                                return const SizedBox.shrink();
                              },
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle,
                      ),
                      if (detail.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppText.listSubtitle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryYoutubeView extends StatefulWidget {
  const LibraryYoutubeView({super.key, required this.video});

  final ChannelVideo video;

  @override
  State<LibraryYoutubeView> createState() => _LibraryYoutubeViewState();
}

class _LibraryYoutubeViewState extends State<LibraryYoutubeView> {
  WebViewController? _controller;
  bool _starting = false;

  Future<void> _start() async {
    if (_starting || _controller != null) {
      return;
    }
    setState(() => _starting = true);
    final WebViewController controller = _playerController();
    if (!mounted) {
      return;
    }
    setState(() => _controller = controller);
    await _allowInlinePlayback(controller);
    if (!mounted) {
      return;
    }
    try {
      await controller.loadRequest(
        _embedUri(widget.video.id),
        headers: const <String, String>{
          'Referer': 'https://www.youtube-nocookie.com/',
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _controller = null;
          _starting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WebViewController? controller = _controller;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: controller == null
            ? _Thumbnail(
                video: widget.video,
                label: l10n.libraryPlay,
                onTap: _start,
              )
            : _PlayerSurface(controller: controller),
      ),
    );
  }
}

class _PlayerSurface extends StatelessWidget {
  const _PlayerSurface({required this.controller});

  final WebViewController controller;

  @override
  Widget build(BuildContext context) {
    final PlatformWebViewWidgetCreationParams base =
        PlatformWebViewWidgetCreationParams(controller: controller.platform);
    final PlatformWebViewWidgetCreationParams params =
        WebViewPlatform.instance is AndroidWebViewPlatform
        ? AndroidWebViewWidgetCreationParams.fromPlatformWebViewWidgetCreationParams(
            base,
            displayWithHybridComposition: true,
          )
        : base;
    return WebViewWidget.fromPlatformCreationParams(params: params);
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.video,
    required this.label,
    required this.onTap,
  });

  final ChannelVideo video;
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
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const ColoredBox(color: AppColors.statusFill),
            if (video.thumbnailUrl.isNotEmpty)
              Image.network(
                video.thumbnailUrl,
                headers: ClientHeader.forUrl(video.thumbnailUrl),
                fit: BoxFit.cover,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return const SizedBox.shrink();
                    },
              ),
            const Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.statusFill,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Icon(
                    Icons.play_arrow,
                    color: AppColors.primary,
                    size: 40,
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

WebViewController _playerController() {
  final PlatformWebViewControllerCreationParams params =
      WebViewPlatform.instance is WebKitWebViewPlatform
      ? WebKitWebViewControllerCreationParams(
          allowsInlineMediaPlayback: true,
          mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
        )
      : const PlatformWebViewControllerCreationParams();
  return WebViewController.fromPlatformCreationParams(params)
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0xFF000000));
}

/// Android rejects this call until the WebView exists. Retry, then play anyway.
Future<void> _allowInlinePlayback(WebViewController controller) async {
  final Object platform = controller.platform;
  if (platform is! AndroidWebViewController) {
    return;
  }
  for (int attempt = 0; attempt < 5; attempt++) {
    try {
      await platform.setMediaPlaybackRequiresUserGesture(false);
      return;
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }
  }
}

Uri _embedUri(String videoId) {
  return Uri.parse(
    'https://www.youtube-nocookie.com/embed/$videoId'
    '?autoplay=1&playsinline=1&rel=0&modestbranding=1&controls=1&fs=1',
  );
}
