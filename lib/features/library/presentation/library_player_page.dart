import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../data/youtube_catalog.dart';

/// Builds the in-app player for a channel video. Tests can replace it.
final libraryPlayerBuilderProvider = Provider<Widget Function(ChannelVideo)>(
  (Ref ref) => (ChannelVideo video) => LibraryYoutubeView(video: video),
);

class LibraryPlayerPage extends ConsumerWidget {
  const LibraryPlayerPage({super.key, required this.video});

  final ChannelVideo video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget player = ref.watch(libraryPlayerBuilderProvider)(video);
    final String meta = <String>[
      l10n.libraryVideo,
      if (video.duration.isNotEmpty) video.duration,
      if (video.published.isNotEmpty) video.published,
    ].join(' · ');
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LightAppBar(
            title: video.title,
            spoken: <String>[video.title, meta].join('. '),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(video.title, style: AppText.welcome),
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  player,
                ],
              ),
            ),
          ),
        ],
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
  bool _playing = false;
  bool _starting = false;

  Future<void> _toggle() async {
    final WebViewController? controller = _controller;
    if (controller == null) {
      await _start();
      return;
    }
    try {
      await controller.runJavaScript(_playing ? _pauseScript : _playScript);
    } catch (_) {
      return;
    }
    if (mounted) {
      setState(() => _playing = !_playing);
    }
  }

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
      if (mounted) {
        setState(() => _playing = true);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _controller = null;
          _playing = false;
          _starting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WebViewController? controller = _controller;
    final String label = _playing ? l10n.libraryPause : l10n.libraryPlay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: controller == null
                ? _Thumbnail(video: widget.video, label: label, onTap: _toggle)
                : _PlayerSurface(controller: controller),
          ),
        ),
        if (controller != null) ...<Widget>[
          const SizedBox(height: 12),
          _PlayButton(label: label, playing: _playing, onTap: _toggle),
        ],
      ],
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
                fit: BoxFit.cover,
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stackTrace) {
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

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.label,
    required this.playing,
    required this.onTap,
  });

  final String label;
  final bool playing;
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
            height: 64,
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

const String _playScript = '''
(function() {
  var tries = 0;
  function tick() {
    var video = document.querySelector('video');
    if (video) { video.play(); return; }
    if (tries++ < 20) setTimeout(tick, 250);
  }
  tick();
})();
''';

const String _pauseScript = '''
(function() {
  var tries = 0;
  function tick() {
    var video = document.querySelector('video');
    if (video) { video.pause(); return; }
    if (tries++ < 20) setTimeout(tick, 250);
  }
  tick();
})();
''';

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
