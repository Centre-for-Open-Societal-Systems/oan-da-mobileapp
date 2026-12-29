import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/client_header.dart';
import '../../../core/network/list_paging.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../data/youtube_catalog.dart';
import 'knowledge_article_page.dart';
import 'library_player_page.dart';

class LibraryHomePage extends ConsumerStatefulWidget {
  const LibraryHomePage({super.key});

  @override
  ConsumerState<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends ConsumerState<LibraryHomePage> {
  final TextEditingController _search = TextEditingController();
  List<KnowledgeCategory> _categories = const <KnowledgeCategory>[];
  List<KnowledgeArticle> _articles = const <KnowledgeArticle>[];
  List<KnowledgeVideo> _videos = const <KnowledgeVideo>[];
  int _videoTotal = 0;
  bool _videosLoading = false;
  bool _videosFailed = false;
  bool _videosReady = false;
  bool _youtube = false;
  bool _articlesLoading = true;
  int _filter = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearch);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _onSearch() {
    if (!mounted) {
      return;
    }
    final String next = _search.text.trim().toLowerCase();
    if (next == _query) {
      return;
    }
    setState(() => _query = next);
  }

  @override
  void dispose() {
    _search.removeListener(_onSearch);
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final String code = Localizations.localeOf(context).languageCode
        .toUpperCase();
    final String language = code == 'AM' ? 'AM' : 'EN';
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _articlesLoading = false);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _articlesLoading = false);
      }
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.knowledgeCategories(),
        api.knowledgeArticlesAll(language: language),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        if (results[0].ok) {
          _categories = knowledgeCategoriesFromResponse(results[0].json);
        }
        if (results[1].ok) {
          _articles = knowledgeArticlesFromResponse(results[1].json);
        }
        _articlesLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _articlesLoading = false);
      }
    }
  }

  String? get _selectedCategory {
    if (_filter == 0 || _filter - 1 >= _categories.length) {
      return null;
    }
    return _categories[_filter - 1].name;
  }

  Future<void> _loadVideos({int start = 0}) async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    if (account == null || account.token.isEmpty) {
      setState(() => _videosReady = true);
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (!mounted) {
        return;
      }
      setState(() => _videosReady = true);
      return;
    }
    setState(() {
      _videosLoading = true;
      _videosFailed = false;
    });
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<KnowledgeVideo> loaded = start == 0
          ? <KnowledgeVideo>[]
          : <KnowledgeVideo>[..._videos];
      var cursor = start;
      var total = _videoTotal;
      var failed = false;
      const int limit = 100;
      for (var pageIndex = 0; pageIndex < 50; pageIndex++) {
        final ApiResult result = await api.knowledgeVideos(
          category: _selectedCategory,
          start: cursor,
        );
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          failed = loaded.isEmpty;
          break;
        }
        final KnowledgeVideoPage page = knowledgeVideosFromResponse(
          result.json,
        );
        loaded.addAll(page.videos);
        total = page.total;
        cursor += page.videos.length;
        if (!shouldFetchNextPage(
          pageLength: page.videos.length,
          pageSize: limit,
          loaded: loaded.length,
          total: listTotalFromMeta(result.json),
        )) {
          break;
        }
      }
      setState(() {
        _videosReady = true;
        _videosLoading = false;
        _videosFailed = failed;
        _videoTotal = total < loaded.length ? loaded.length : total;
        _videos = loaded;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _videosReady = true;
        _videosLoading = false;
        _videosFailed = true;
      });
    }
  }

  Future<void> _open(KnowledgeArticle article) async {
    KnowledgeArticle current = article;
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online =
        account != null &&
        account.token.isNotEmpty &&
        await ref.read(connectivityPortProvider).isOnline;
    if (online) {
      try {
        final ApiResult result = await DaServicesApi(
          ref.read(apiClientProvider),
        ).knowledgeArticle(article.name);
        final KnowledgeArticle? detail = result.ok
            ? knowledgeArticleFromResponse(result.json)
            : null;
        if (detail != null) {
          current = detail;
        }
      } catch (_) {}
    }
    if (!mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KnowledgeArticlePage(article: current),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final List<String> chips = <String>[
      l10n.knowledgeAll,
      for (final KnowledgeCategory category in _categories)
        category.labelFor(language),
    ];
    final String? selected = _filter == 0
        ? null
        : (_filter - 1 < _categories.length
              ? _categories[_filter - 1].name
              : null);
    final List<KnowledgeArticle> visible = <KnowledgeArticle>[
      for (final KnowledgeArticle article in _articles)
        if ((selected == null || article.category == selected) &&
            (_query.isEmpty ||
                article.title.toLowerCase().contains(_query) ||
                article.summary.toLowerCase().contains(_query)))
          article,
    ];
    final List<KnowledgeVideo> visibleVideos = <KnowledgeVideo>[
      for (final KnowledgeVideo video in _videos)
        if (_query.isEmpty || video.title.toLowerCase().contains(_query)) video,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.knowledgeBase,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _SearchField(controller: _search),
                const SizedBox(height: 12),
                _LibraryTabs(
                  articlesLabel: l10n.knowledgeArticles,
                  videosLabel: l10n.knowledgeYoutubeVideos,
                  youtube: _youtube,
                  onArticles: () {
                    if (_youtube) {
                      setState(() => _youtube = false);
                    }
                  },
                  onVideos: () {
                    if (!_youtube) {
                      setState(() => _youtube = true);
                      _loadVideos();
                    }
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (
                        var index = 0;
                        index < chips.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0) const SizedBox(width: 8),
                        _CategoryChip(
                          label: chips[index],
                          selected: index == _filter,
                          onTap: () {
                            setState(() => _filter = index);
                            if (_youtube) {
                              _loadVideos();
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_youtube) ...<Widget>[
                  if (_videosLoading && visibleVideos.isEmpty)
                    const ListShimmer(
                      key: Key('library-videos-shimmer'),
                      rows: 3,
                    )
                  else if (_videosFailed && visibleVideos.isEmpty) ...<Widget>[
                    Text(l10n.libraryVideosError, style: AppText.listSubtitle),
                    const SizedBox(height: 12),
                    AppButton.secondary(
                      label: l10n.retry,
                      onPressed: () => _loadVideos(),
                    ),
                  ] else if (_videosReady && visibleVideos.isEmpty)
                    Text(l10n.knowledgeNoVideos, style: AppText.listSubtitle),
                  for (final KnowledgeVideo video in visibleVideos) ...<Widget>[
                    _LibraryVideoTile(
                      video: ChannelVideo(
                        id: video.youtubeId.isNotEmpty
                            ? video.youtubeId
                            : video.name,
                        title: video.title,
                        published: video.publishedOn.isEmpty
                            ? ''
                            : knowledgeDateLabel(video.publishedOn),
                        duration: video.duration,
                        thumbnailUrl: video.thumbnailUrl,
                      ),
                      subtitle: _registrySubtitle(l10n.libraryVideo, video),
                      onTap: video.youtubeId.isEmpty
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => LibraryPlayerPage(
                                    video: ChannelVideo(
                                      id: video.youtubeId,
                                      title: video.title,
                                      published: video.publishedOn,
                                      duration: video.duration,
                                      thumbnailUrl: video.thumbnailUrl,
                                    ),
                                  ),
                                ),
                              );
                            },
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_videos.length < _videoTotal)
                    AppButton.secondary(
                      label: l10n.libraryLoadMore,
                      onPressed: _videosLoading
                          ? null
                          : () => _loadVideos(start: _videos.length),
                    ),
                ] else if (_articlesLoading)
                  const ListShimmer(
                    key: Key('library-articles-shimmer'),
                    rows: 4,
                  )
                else if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: l10n.libraryEmptyTitle,
                      message: l10n.libraryEmptyMessage,
                    ),
                  )
                else
                  for (
                    var index = 0;
                    index < visible.length;
                    index += 2
                  ) ...<Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: _ArticleCard(
                            article: visible[index],
                            sends: l10n.knowledgeSends(
                              visible[index].sendCount,
                            ),
                            onTap: () => _open(visible[index]),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: index + 1 < visible.length
                              ? _ArticleCard(
                                  article: visible[index + 1],
                                  sends: l10n.knowledgeSends(
                                    visible[index + 1].sendCount,
                                  ),
                                  onTap: () => _open(visible[index + 1]),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _registrySubtitle(String videoLabel, KnowledgeVideo video) {
  final String published = video.publishedOn.isEmpty
      ? ''
      : knowledgeDateLabel(video.publishedOn);
  final String detail = video.duration.isNotEmpty ? video.duration : published;
  if (detail.isEmpty) {
    return videoLabel;
  }
  if (video.duration.isEmpty || published.isEmpty) {
    return '$videoLabel · $detail';
  }
  return '$videoLabel · ${video.duration} · $published';
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final bool filled = AppFieldStyle.hasText(controller.text);
        return TextField(
          controller: controller,
          style: AppFieldStyle.textStyle(filled, fontSize: 14),
          decoration: AppFieldStyle.decoration(
            filled: filled,
            hintText: l10n.knowledgeSearch,
            prefixIcon: Icon(Icons.search, color: AppFieldStyle.ink(filled)),
            suffixIcon: SearchClearButton(controller: controller),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        );
      },
    );
  }
}

class _LibraryTabs extends StatelessWidget {
  const _LibraryTabs({
    required this.articlesLabel,
    required this.videosLabel,
    required this.youtube,
    required this.onArticles,
    required this.onVideos,
  });

  final String articlesLabel;
  final String videosLabel;
  final bool youtube;
  final VoidCallback onArticles;
  final VoidCallback onVideos;

  @override
  Widget build(BuildContext context) {
    final Color track = AppTone.isDark ? AppColors.darkCard : AppColors.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: track,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _LibraryTab(
                label: articlesLabel,
                icon: Icons.article_outlined,
                selected: !youtube,
                onTap: onArticles,
              ),
            ),
            Expanded(
              child: _LibraryTab(
                label: videosLabel,
                icon: Icons.smart_display,
                selected: youtube,
                youtubeMark: true,
                onTap: onVideos,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryTab extends StatelessWidget {
  const _LibraryTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.youtubeMark = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool youtubeMark;

  @override
  Widget build(BuildContext context) {
    final Color fill = selected
        ? AppColors.primary
        : (AppTone.isDark ? AppColors.darkCard : AppColors.surface);
    final Color ink = selected ? AppColors.onFilled : AppTone.ink;
    final Color iconColor = selected
        ? AppColors.onFilled
        : (youtubeMark ? AppColors.priceDown : AppTone.ink);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: fill,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(fontSize: 14, color: ink),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.buttonBorder,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: AppText.listTitle.copyWith(
              fontSize: 13,
              color: selected ? AppColors.onFilled : AppTone.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.article,
    required this.sends,
    required this.onTap,
  });

  final KnowledgeArticle article;
  final String sends;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String published = article.publishedOn.isEmpty
        ? ''
        : knowledgeDateLabel(article.publishedOn);
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double chipHeight = scaler.scale(12) * 1.3 + 10;
    final double titleHeight = scaler.scale(15) * 1.3 * 3 + 2;
    final double footerHeight = scaler.scale(12) * 1.3 * 2 + 2;
    final double cardHeight =
        24 + chipHeight + 10 + titleHeight + 12 + 1 + 10 + footerHeight;
    return SizedBox(
      height: cardHeight,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: const BorderSide(color: AppColors.buttonBorder),
        ),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  height: chipHeight,
                  child: article.category.isEmpty
                      ? null
                      : Align(
                          alignment: Alignment.centerLeft,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppTone.isDark
                                  ? AppColors.darkCard
                                  : AppColors.surface,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(20),
                              ),
                              border: Border.all(color: AppColors.primary),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              child: Text(
                                article.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.listSubtitle.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: titleHeight,
                  child: Text(
                    article.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(height: 1.3),
                  ),
                ),
                const Spacer(),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.buttonBorder,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: footerHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              article.source,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.listSubtitle,
                            ),
                            Text(
                              published,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.listSubtitle,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        sends,
                        style: AppText.listSubtitle.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _LibraryVideoTile extends StatelessWidget {
  const _LibraryVideoTile({
    required this.video,
    required this.subtitle,
    required this.onTap,
  });

  final ChannelVideo video;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = AppTone.isDark;
    return Semantics(
      button: true,
      label: '${video.title}. $subtitle',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            border: Border.all(
              color: dark ? AppColors.textSecondary : AppColors.buttonBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 112,
                  height: 68,
                  child: _VideoThumbnail(video: video),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle.copyWith(height: 1.25),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listSubtitle,
                      ),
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

class _VideoThumbnail extends StatelessWidget {
  const _VideoThumbnail({required this.video});

  final ChannelVideo video;

  @override
  Widget build(BuildContext context) {
    final String url = video.thumbnailUrl;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const ColoredBox(color: AppColors.serviceBackground),
          if (url.isNotEmpty)
            Image.network(
              url,
              headers: ClientHeader.forUrl(url),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stack) {
                    return const SizedBox.shrink();
                  },
            ),
          const Center(child: _PlayMark()),
          if (video.duration.isNotEmpty)
            Positioned(
              right: 4,
              bottom: 4,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.appBar,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    video.duration,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontFamilyFallback: AppTheme.fontFamilyFallback,
                      color: AppColors.onFilled,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlayMark extends StatelessWidget {
  const _PlayMark();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: 26,
        height: 26,
        child: Icon(
          Icons.play_arrow_rounded,
          color: AppColors.primary,
          size: 18,
        ),
      ),
    );
  }
}
