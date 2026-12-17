import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/youtube_catalog.dart';

class YoutubeLibraryState {
  const YoutubeLibraryState({
    this.videos = const <ChannelVideo>[],
    this.continuation,
    this.loading = false,
    this.loadingMore = false,
    this.failed = false,
  });

  final List<ChannelVideo> videos;
  final String? continuation;
  final bool loading;
  final bool loadingMore;
  final bool failed;

  bool get hasMore => continuation != null;

  YoutubeLibraryState copyWith({
    List<ChannelVideo>? videos,
    String? continuation,
    bool clearContinuation = false,
    bool? loading,
    bool? loadingMore,
    bool? failed,
  }) {
    return YoutubeLibraryState(
      videos: videos ?? this.videos,
      continuation: clearContinuation
          ? null
          : continuation ?? this.continuation,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      failed: failed ?? this.failed,
    );
  }
}

class YoutubeLibrary extends Notifier<YoutubeLibraryState> {
  int _generation = 0;
  String _languageCode = 'en';

  @override
  YoutubeLibraryState build() {
    _languageCode = ref.watch(appLocaleProvider).languageCode;
    final int generation = ++_generation;
    Future<void>(() {
      _fetch(generation: generation, reset: true, continuation: null);
    });
    return const YoutubeLibraryState(loading: true);
  }

  Future<void> loadMore() async {
    final String? token = state.continuation;
    if (state.loading || state.loadingMore || token == null) {
      return;
    }
    final int generation = _generation;
    state = state.copyWith(loadingMore: true, failed: false);
    await _fetch(generation: generation, reset: false, continuation: token);
  }

  Future<void> retry() async {
    if (state.videos.isNotEmpty) {
      await loadMore();
      return;
    }
    final int generation = ++_generation;
    state = const YoutubeLibraryState(loading: true);
    await _fetch(generation: generation, reset: true, continuation: null);
  }

  Future<void> _fetch({
    required int generation,
    required bool reset,
    required String? continuation,
  }) async {
    try {
      final YoutubePage page = await ref
          .read(youtubeCatalogProvider)
          .page(continuation: continuation, languageCode: _languageCode);
      if (!ref.mounted || generation != _generation) {
        return;
      }
      state = state.copyWith(
        videos: reset
            ? page.videos
            : <ChannelVideo>[...state.videos, ...page.videos],
        continuation: page.continuation,
        clearContinuation: page.continuation == null,
        loading: false,
        loadingMore: false,
        failed: false,
      );
    } catch (_) {
      if (!ref.mounted || generation != _generation) {
        return;
      }
      state = state.copyWith(loading: false, loadingMore: false, failed: true);
    }
  }
}

final youtubeCatalogProvider = Provider<YoutubeCatalog>((Ref ref) {
  final YoutubeChannelClient client = YoutubeChannelClient();
  ref.onDispose(client.close);
  return client;
});

final youtubeLibraryProvider =
    NotifierProvider<YoutubeLibrary, YoutubeLibraryState>(YoutubeLibrary.new);
