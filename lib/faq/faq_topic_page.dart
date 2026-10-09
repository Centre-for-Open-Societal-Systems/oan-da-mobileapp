import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../weather/weather_scaffold.dart';
import '../widgets/app_choice_chip.dart';
import '../widgets/faq_question_tile.dart';
import 'faq_article_page.dart';
import 'faq_catalog.dart';

class FaqTopicPage extends StatefulWidget {
  const FaqTopicPage({super.key, required this.topicId});

  final String topicId;

  @override
  State<FaqTopicPage> createState() => _FaqTopicPageState();
}

class _FaqTopicPageState extends State<FaqTopicPage> {
  late String _categoryId;
  String? _expandedId;

  @override
  void initState() {
    super.initState();
    _categoryId = faqTopicById(widget.topicId)?.firstCategoryId ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FaqTopic? topic = faqTopicById(widget.topicId);
    if (topic == null) {
      return WeatherScaffold(title: l10n.navFaq, body: const SizedBox.shrink());
    }
    final FaqCategory category = topic.categories.firstWhere(
      (FaqCategory item) => item.id == _categoryId,
      orElse: () => topic.categories.first,
    );

    return WeatherScaffold(
      title: switch (topic.id) {
        'livestock' => l10n.livestockFaq,
        'market' => l10n.marketplaces,
        _ => l10n.cropFaq,
      },
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final FaqCategory item in topic.categories)
                AppChoiceChip(
                  label: item.label(locale),
                  selected: item.id == category.id,
                  showCheck: false,
                  onTap: () {
                    setState(() {
                      _categoryId = item.id;
                      _expandedId = null;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final FaqArticle article in category.articles) ...<Widget>[
            FaqQuestionTile(
              question: article.question(locale),
              category: category.label(locale),
              answer: article.answer(locale),
              expanded: _expandedId == article.id,
              onToggle: () {
                setState(() {
                  _expandedId = _expandedId == article.id ? null : article.id;
                });
              },
              onOpen: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FaqArticlePage(articleId: article.id),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
