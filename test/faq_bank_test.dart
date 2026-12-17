import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/faq/data/faq_catalog.dart';

void main() {
  test('crop and livestock questions match the shared FAQ list', () {
    final FaqTopic crop = faqTopicById('crop')!;
    expect(
      crop.categories.map((FaqCategory item) => item.id),
      <String>['teff', 'maize', 'wheat', 'rice'],
    );
    expect(crop.categories[0].articles, hasLength(25));
    expect(crop.categories[1].articles, hasLength(37));
    expect(crop.categories[2].articles, hasLength(8));
    expect(crop.categories[3].articles, hasLength(8));
    expect(
      crop.categories.first.articles.first.question(const Locale('en')),
      'Why is adequate soil moisture important before sowing teff?',
    );
    expect(
      crop.categories.first.articles.first.question(const Locale('am')),
      'ጤፍ ከመዝራቱ በፊት በቂ የአፈር እርጥበት ለምን አስፈላጊ ነው?',
    );

    final FaqTopic livestock = faqTopicById('livestock')!;
    expect(
      livestock.categories.map((FaqCategory item) => item.id),
      <String>['dairy', 'beekeeping', 'fish-farming'],
    );
    expect(livestock.categories[0].articles, hasLength(34));
    expect(livestock.categories[1].articles, hasLength(8));
    expect(livestock.categories[2].articles, hasLength(8));
    expect(livestock.categories[0].label(const Locale('am')), 'የወተት እርባታ');
    expect(livestock.categories[1].label(const Locale('am')), 'የንብ ማነብ');
    expect(livestock.categories[2].label(const Locale('en')), 'Fish Farming');
  });
}
