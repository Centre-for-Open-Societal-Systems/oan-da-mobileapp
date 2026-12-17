import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../../../core/widgets/app_choice_chip.dart';
import '../data/faq_catalog.dart';
import '../data/faq_chat.dart';

class FaqArticlePage extends ConsumerStatefulWidget {
  const FaqArticlePage({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<FaqArticlePage> createState() => _FaqArticlePageState();
}

class _FaqArticlePageState extends ConsumerState<FaqArticlePage> {
  String? _answer;
  bool _loading = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final Locale locale = Localizations.localeOf(context);
    final FaqArticle? article = faqArticleById(widget.articleId);
    final String saved = article?.answer(locale) ?? '';
    if (saved.isNotEmpty) {
      _answer = saved;
      _loading = false;
      return;
    }
    _load(locale, article);
  }

  Future<void> _load(Locale locale, FaqArticle? article) async {
    if (article == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = await ref.read(faqChatProvider).load(
      articleId: article.id,
      question: article.question(locale),
      languageCode: locale.languageCode,
      offlineText: l10n.faqAnswerOffline,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _answer = text;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FaqArticle? article = faqArticleById(widget.articleId);
    final FaqCategory? category = faqCategoryOf(widget.articleId);
    if (article == null || category == null) {
      return WeatherScaffold(title: l10n.navFaq, body: const SizedBox.shrink());
    }
    final List<FaqArticle> related = <FaqArticle>[
      for (final String id in article.relatedIds)
        if (faqArticleById(id) != null) faqArticleById(id)!,
    ];
    final String answer = _answer ?? '';

    return WeatherScaffold(
      title: category.label(locale),
      light: true,
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: <Widget>[
                Text(article.question(locale), style: AppText.welcome),
                const SizedBox(height: 12),
                Text(
                  _loading ? l10n.loadingEllipsis : answer,
                  style: AppText.listSubtitle.copyWith(
                    color: AppTone.ink,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                if (related.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  Text(l10n.relatedQuestions, style: AppText.section),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final FaqArticle item in related)
                        AppChoiceChip(
                          label: item.screenTitle(locale),
                          selected: false,
                          onTap: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    FaqArticlePage(articleId: item.id),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
