import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../weather/weather_scaffold.dart';
import '../widgets/app_button.dart';
import '../widgets/app_choice_chip.dart';
import 'faq_catalog.dart';

class FaqArticlePage extends StatelessWidget {
  const FaqArticlePage({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final FaqArticle? article = faqArticleById(articleId);
    final FaqCategory? category = faqCategoryOf(articleId);
    if (article == null || category == null) {
      return WeatherScaffold(title: l10n.navFaq, body: const SizedBox.shrink());
    }
    final List<FaqArticle> related = <FaqArticle>[
      for (final String id in article.relatedIds)
        if (faqArticleById(id) != null) faqArticleById(id)!,
    ];

    return WeatherScaffold(
      title: article.screenTitle(locale),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(article.question(locale), style: AppText.welcome),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: AppChoiceChip(
              label: category.label(locale),
              selected: true,
              showCheck: false,
              onTap: () {},
            ),
          ),
          const SizedBox(height: 12),
          Text(
            article.answer(locale),
            style: AppText.listSubtitle.copyWith(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          if (related.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Text(l10n.relatedQuestions, style: AppText.listTitle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final FaqArticle item in related)
                  AppChoiceChip(
                    label: item.screenTitle(locale),
                    selected: false,
                    showCheck: false,
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => FaqArticlePage(articleId: item.id),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          AppButton.secondary(
            label: l10n.askAssistant,
            trailing: Icons.chat_bubble_outline,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
