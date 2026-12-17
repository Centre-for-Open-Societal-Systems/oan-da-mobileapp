import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/menu_row.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../data/faq_catalog.dart';
import 'faq_article_page.dart';

class FaqTopicPage extends StatefulWidget {
  const FaqTopicPage({super.key, required this.topicId});

  final String topicId;

  @override
  State<FaqTopicPage> createState() => _FaqTopicPageState();
}

class _FaqTopicPageState extends State<FaqTopicPage> {
  late String _categoryId;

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
      return WeatherScaffold(
        title: l10n.navFaq,
        light: true,
        body: const SizedBox.shrink(),
      );
    }
    final int selected = topic.categories.indexWhere(
      (FaqCategory item) => item.id == _categoryId,
    );
    final FaqCategory category = topic.categories[selected < 0 ? 0 : selected];

    return WeatherScaffold(
      light: true,
      title: switch (topic.id) {
        'livestock' => l10n.livestockFaq,
        'market' => l10n.marketplaces,
        _ => l10n.cropFaq,
      },
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          ChipStrip(
            padding: EdgeInsets.zero,
            labels: <String>[
              for (final FaqCategory item in topic.categories)
                item.label(locale),
            ],
            selectedIndex: selected < 0 ? 0 : selected,
            onSelected: (int index) {
              setState(() => _categoryId = topic.categories[index].id);
            },
          ),
          const SizedBox(height: 12),
          for (final FaqArticle article in category.articles) ...<Widget>[
            MenuRow(
              icon: Icons.help_outline,
              label: article.question(locale),
              labelMaxLines: 3,
              showChevron: false,
              onTap: () {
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
