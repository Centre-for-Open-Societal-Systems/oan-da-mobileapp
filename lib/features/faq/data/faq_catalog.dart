import 'dart:convert';

import 'package:flutter/material.dart';

import 'faq_bank.dart';

class FaqArticle {
  const FaqArticle({
    required this.id,
    required this.screenTitleEn,
    required this.screenTitleAm,
    required this.questionEn,
    required this.questionAm,
    this.answerEn = '',
    this.answerAm = '',
    this.relatedIds = const <String>[],
  });

  final String id;
  final String screenTitleEn;
  final String screenTitleAm;
  final String questionEn;
  final String questionAm;
  final String answerEn;
  final String answerAm;
  final List<String> relatedIds;

  String screenTitle(Locale locale) =>
      _text(locale, screenTitleEn, screenTitleAm);

  String question(Locale locale) => _text(locale, questionEn, questionAm);

  String answer(Locale locale) => _text(locale, answerEn, answerAm);
}

class FaqCategory {
  const FaqCategory({
    required this.id,
    required this.labelEn,
    required this.labelAm,
    required this.articles,
  });

  final String id;
  final String labelEn;
  final String labelAm;
  final List<FaqArticle> articles;

  String label(Locale locale) => _text(locale, labelEn, labelAm);
}

class FaqTopic {
  const FaqTopic({required this.id, required this.categories});

  final String id;
  final List<FaqCategory> categories;

  String get firstCategoryId => categories.first.id;
}

String _text(Locale locale, String en, String am) {
  return locale.languageCode == 'am' ? am : en;
}


FaqTopic faqBankTopic(String id) {
  final Map<String, Object?> bank = _faqBank;
  final String typesKey = id == 'livestock' ? 'livestock' : 'crops';
  final String questionsKey = id == 'livestock' ? 'livestockFAQs' : 'cropFAQs';
  final List<Object?> types = <Object?>[
    for (final Object? item in bank[typesKey]! as List<dynamic>) item,
  ];
  final Map<String, Object?> questions = _map(bank[questionsKey]);
  return FaqTopic(
    id: id,
    categories: <FaqCategory>[
      for (final Object? type in types) _faqCategory(_map(type), questions),
    ],
  );
}

FaqCategory _faqCategory(
  Map<String, Object?> type,
  Map<String, Object?> questions,
) {
  final String id = type['id']! as String;
  final List<Object?> items = <Object?>[
    for (final Object? item in questions[id]! as List<dynamic>) item,
  ];
  return FaqCategory(
    id: id,
    labelEn: type['name']! as String,
    labelAm: type['nameAm']! as String,
    articles: <FaqArticle>[
      for (int index = 0; index < items.length; index++)
        _faqQuestion(id, index, _map(items[index])),
    ],
  );
}

FaqArticle _faqQuestion(String categoryId, int index, Map<String, Object?> item) {
  final String en = item['en']! as String;
  final String am = item['am']! as String;
  return FaqArticle(
    id: '$categoryId-$index',
    screenTitleEn: en,
    screenTitleAm: am,
    questionEn: en,
    questionAm: am,
  );
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map) {
    return const <String, Object?>{};
  }
  return <String, Object?>{
    for (final MapEntry<Object?, Object?> entry in value.entries)
      entry.key.toString(): entry.value,
  };
}

final Map<String, Object?> _faqBank = _map(jsonDecode(faqBankJson));

const FaqTopic marketTopic = FaqTopic(
  id: 'market',
  categories: <FaqCategory>[
    FaqCategory(
      id: 'region',
      labelEn: 'Region',
      labelAm: 'ክልል',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'compare-prices',
          screenTitleEn: 'Compare prices',
          screenTitleAm: 'ዋጋ ማወዳደር',
          questionEn: 'How do I compare crop prices across the region?',
          questionAm: 'በክልሉ ያለውን የሰብል ዋጋ እንዴት አወዳድራለሁ?',
          answerEn: 'Check the same grade and the same unit, such as ETB per quintal, on the same day. A town market and a village market can differ by the cost of transport. Write the price, place, and date before you decide where to sell.',
          answerAm: 'በአንድ ቀን ተመሳሳይ ጥራት እና ተመሳሳይ መለኪያ ያወዳድሩ። የከተማ እና የገጠር ገበያ በትራንስፖርት ወጪ ይለያያሉ። ከመሸጥዎ በፊት ዋጋውን፣ ቦታውን እና ቀኑን ይጻፉ።',
        ),
      ],
    ),
    FaqCategory(
      id: 'woreda',
      labelEn: 'Woreda',
      labelAm: 'ወረዳ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'woreda-market',
          screenTitleEn: 'Woreda market',
          screenTitleAm: 'የወረዳ ገበያ',
          questionEn: 'Which woreda office can confirm market information?',
          questionAm: 'የገበያ መረጃን የትኛው የወረዳ ጽሕፈት ቤት ያረጋግጣል?',
          answerEn: 'The woreda agriculture or trade office can confirm the main market day and sometimes the posted price. Take that as a guide, then check the price yourself at the market before you travel with a full load.',
          answerAm: 'የወረዳው ግብርና ወይም ንግድ ጽሕፈት ቤት የገበያ ቀንን ሊነግርዎት ይችላል። ሸክም ከመሄድዎ በፊት ዋጋውን በገበያው ላይ እራስዎ ያረጋግጡ።',
        ),
      ],
    ),
    FaqCategory(
      id: 'market-day',
      labelEn: 'Market',
      labelAm: 'ገበያ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'market-day-question',
          screenTitleEn: 'Market day',
          screenTitleAm: 'የገበያ ቀን',
          questionEn: 'How do I find the right market day?',
          questionAm: 'ትክክለኛውን የገበያ ቀን እንዴት አገኛለሁ?',
          answerEn: 'Most woreda markets follow a weekly day. Arrive early if you are selling grain, and ask two or three buyers before you accept a price. Keep a sample so the buyer and you are judging the same grain.',
          answerAm: 'አብዛኛው የወረዳ ገበያ የሳምንት ቀን አለው። እህል ከሸጡ ጠዋት ይድረሱ። ዋጋ ከመቀበልዎ በፊት ሁለት ወይም ሦስት ገዢዎችን ይጠይቁ።',
        ),
      ],
    ),
  ],
);

final List<FaqTopic> faqTopics = <FaqTopic>[
  faqBankTopic('crop'),
  faqBankTopic('livestock'),
  marketTopic,
];

FaqTopic? faqTopicById(String id) {
  for (final FaqTopic topic in faqTopics) {
    if (topic.id == id) {
      return topic;
    }
  }
  return null;
}

FaqArticle? faqArticleById(String id) {
  for (final FaqTopic topic in faqTopics) {
    for (final FaqCategory category in topic.categories) {
      for (final FaqArticle article in category.articles) {
        if (article.id == id) {
          return article;
        }
      }
    }
  }
  return null;
}

FaqCategory? faqCategoryOf(String articleId) {
  for (final FaqTopic topic in faqTopics) {
    for (final FaqCategory category in topic.categories) {
      for (final FaqArticle article in category.articles) {
        if (article.id == articleId) {
          return category;
        }
      }
    }
  }
  return null;
}
