import 'package:flutter/material.dart';

class FaqArticle {
  const FaqArticle({
    required this.id,
    required this.screenTitleEn,
    required this.screenTitleAm,
    required this.questionEn,
    required this.questionAm,
    required this.answerEn,
    required this.answerAm,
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

const FaqTopic cropTopic = FaqTopic(
  id: 'crop',
  categories: <FaqCategory>[
    FaqCategory(
      id: 'teff',
      labelEn: 'Teff',
      labelAm: 'ጤፍ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'field-prep',
          screenTitleEn: 'Field preparation',
          screenTitleAm: 'የመሬት ዝግጅት',
          questionEn: 'How should I prepare my field before sowing teff?',
          questionAm: 'ጤፍ ከመዝራቴ በፊት መሬቴን እንዴት ላዘጋጅ?',
          answerEn: "Teff needs a fine, crumbly seedbed with good fertility and moisture. After harvest, plow in autumn to 20–30 cm while the soil still holds moisture. On fine soil plow 2–3 times; on virgin land 3–5 times, about 3–4 weeks apart. Apply crop residue (mulch/compost) to cut erosion and improve fertility. The final seedbed should be fine like 'beso' — firm enough to hold the tiny seed near the surface.",
          answerAm: 'ጤፍ ለስላሳ፣ ፍርፋሪ እና እርጥበት ያለው የዘር አልጋ ይፈልጋል። ከመከር በኋላ አፈሩ እርጥበት እያለ በመኸር ወቅት እስከ 20–30 ሴ.ሜ ያርሱ። ለስላሳ አፈር 2–3 ጊዜ፣ አዲስ መሬት ደግሞ 3–5 ጊዜ በ3–4 ሳምንት ልዩነት ይታረሳል። የሰብል ቅሪት ወይም ኮምፖስት መሸርሸርን ይቀንሳል። የመጨረሻው አልጋ እንደ በሶ ለስላሳ እና ዘሩን ከላይ የሚይዝ ጠንካራ መሆን አለበት።',
          relatedIds: <String>['seeding-rate', 'varieties', 'fertilizer'],
        ),
        FaqArticle(
          id: 'varieties',
          screenTitleEn: 'Varieties',
          screenTitleAm: 'ዝርያዎች',
          questionEn: 'Which teff varieties suit my area?',
          questionAm: 'ለአካባቢዬ የሚሆኑ የጤፍ ዝርያዎች የትኞቹ ናቸው?',
          answerEn: 'Choose a variety released for your altitude. In the highlands, white teff such as Quncho and Kora is widely grown. Brown teff often tolerates poorer soil. Ask the woreda office which seed is available this season.',
          answerAm: 'ለከፍታዎ የተለቀቀ ዝርያ ይምረጡ። በደጋማ አካባቢ ነጭ ጤፍ እንደ ቁንጮ እና ኮራ በስፋት ይበቅላል። ቡናማ ጤፍ ደካማ አፈርን ይሻላል። በዚህ ወቅት ያለውን ዘር የወረዳ ጽሕፈት ቤት ይጠይቁ።',
          relatedIds: <String>['field-prep', 'seeding-rate'],
        ),
        FaqArticle(
          id: 'seeding-rate',
          screenTitleEn: 'Seeding rate',
          screenTitleAm: 'የዘር መጠን',
          questionEn: 'What is the recommended seeding rate for teff?',
          questionAm: 'ለጤፍ የሚመከረው የዘር መጠን ስንት ነው?',
          answerEn: 'Broadcast about 10–15 kg of seed per hectare on a fine, firm seedbed. Use the lower rate when the bed is very fine so seedlings are not crowded. Mix the seed with dry sand so the tiny grains spread evenly.',
          answerAm: 'በለስላሳ አልጋ ላይ በሄክታር 10–15 ኪ.ግ ዘር ይበትኑ። አልጋው በጣም ለስላሳ ከሆነ ዝቅተኛውን መጠን ይጠቀሙ። ዘሩ እኩል እንዲበተን ከደረቅ አሸዋ ጋር ይቀላቅሉ።',
          relatedIds: <String>['field-prep', 'spacing'],
        ),
        FaqArticle(
          id: 'spacing',
          screenTitleEn: 'Row spacing',
          screenTitleAm: 'የረድፍ ክፍተት',
          questionEn: 'What row spacing should I use for teff?',
          questionAm: 'ለጤፍ ምን ያህል የረድፍ ክፍተት ልጠቀም?',
          answerEn: 'Teff is usually broadcast, not planted in wide rows. If you row-plant, keep rows about 20 cm apart and thin enough for each plant to tiller. Thick patches lodge and invite disease.',
          answerAm: 'ጤፍ ብዙውን ጊዜ ይበተናል። በረድፍ ከተከሉ ረድፎችን ወደ 20 ሴ.ሜ ያርቁ። በጣም ጥቅጥቅ ያለ መቆሚያ ይደፋል እና በሽታን ይጋብዛል።',
          relatedIds: <String>['seeding-rate', 'weeds'],
        ),
        FaqArticle(
          id: 'sowing',
          screenTitleEn: 'Sowing time',
          screenTitleAm: 'የመዝራት ጊዜ',
          questionEn: 'When and how should I sow teff?',
          questionAm: 'ጤፍ መቼ እና እንዴት ልዝራ?',
          answerEn: 'Sow after the main rains have moistened the soil, often from July in highland areas. The soil should be moist but not waterlogged. Sow on a calm day so the wind does not pile the seed.',
          answerAm: 'ዋናው ዝናብ አፈሩን ካረጠበ በኋላ ይዝሩ። በደጋማ አካባቢ ይህ ብዙ ጊዜ ከሐምሌ ጀምሮ ነው። አፈሩ እርጥብ ይሁን እንጂ ውሃ አይቁም። ነፋስ ዘሩን እንዳያከማች በረጋ ቀን ይዝሩ።',
          relatedIds: <String>['field-prep', 'seeding-rate'],
        ),
        FaqArticle(
          id: 'soil',
          screenTitleEn: 'Soil',
          screenTitleAm: 'አፈር',
          questionEn: 'How can I improve the soil for teff?',
          questionAm: 'ለጤፍ አፈሩን እንዴት ማሻሻል እችላለሁ?',
          answerEn: 'Spread compost or well-rotted manure before the last plowing. Keep crop residue as mulch instead of burning it. On acidic soil, ask the extension office about lime before you plant.',
          answerAm: 'ከመጨረሻው እርሻ በፊት ኮምፖስት ወይም የበሰበሰ ፍግ ይበትኑ። የሰብል ቅሪትን ከማቃጠል ይልቅ እንደ ሽፋን ይጠቀሙ። አፈሩ አሲድ ከሆነ ስለ ኖራ የግብርና ባለሙያውን ይጠይቁ።',
          relatedIds: <String>['field-prep', 'fertilizer'],
        ),
        FaqArticle(
          id: 'fertilizer',
          screenTitleEn: 'Fertilizer',
          screenTitleAm: 'ማዳበሪያ',
          questionEn: 'How much fertilizer should I apply to teff?',
          questionAm: 'ለጤፍ ምን ያህል ማዳበሪያ ልጨምር?',
          answerEn: 'Many highland fields use NPS or DAP at planting and urea when the crop is tillering. The right rate depends on your soil. Follow the woreda recommendation instead of copying a neighbour’s amount.',
          answerAm: 'ብዙ የደጋ እርሻዎች በመዝራት ጊዜ ኤንፒኤስ ወይም ዲኤፒ፣ ሰብሉ ሲያፈራ ደግሞ ዩሪያ ይጠቀማሉ። መጠኑ በአፈርዎ ይወሰናል። የጎረቤትን መጠን ከመቅዳት ይልቅ የወረዳውን ምክር ይከተሉ።',
          relatedIds: <String>['field-prep', 'soil'],
        ),
        FaqArticle(
          id: 'insects',
          screenTitleEn: 'Insects',
          screenTitleAm: 'ነፍሳት',
          questionEn: 'How do I control insect pests in teff?',
          questionAm: 'በጤፍ ውስጥ የነፍሳት ተባይን እንዴት እቆጣጠራለሁ?',
          answerEn: 'Walk the field each week and look for shoot fly and worms. A firm seedbed and a stand that is not too thick reduce damage. If the attack spreads, ask the extension office before using any pesticide.',
          answerAm: 'በየሳምንቱ እርሻውን ይጎብኙ። ጠንካራ የዘር አልጋ እና በጣም ጥቅጥቅ ያልሆነ መቆሚያ ጉዳትን ይቀንሳል። ጥቃቱ ከተስፋፋ ማንኛውንም መድሃኒት ከመጠቀምዎ በፊት የግብርና ባለሙያውን ይጠይቁ።',
          relatedIds: <String>['weeds', 'field-prep'],
        ),
        FaqArticle(
          id: 'weeds',
          screenTitleEn: 'Weeds',
          screenTitleAm: 'አረም',
          questionEn: 'How do I control weeds in teff?',
          questionAm: 'በጤፍ ውስጥ አረምን እንዴት እቆጣጠራለሁ?',
          answerEn: 'The first weeding matters most, about two to three weeks after seedlings emerge. A second pass may be needed before the canopy closes. Hand weeding is the safer choice on a small mixed field.',
          answerAm: 'ችግኙ ከወጣ ከሁለት እስከ ሦስት ሳምንት የሚደረገው የመጀመሪያው አረም ወሳኝ ነው። ሽፋኑ ከመዝጋቱ በፊት ሁለተኛ ማረም ሊያስፈልግ ይችላል። በትንሽ እርሻ በእጅ ማረም ደህንነቱ የተጠበቀ ነው።',
          relatedIds: <String>['sowing', 'insects'],
        ),
        FaqArticle(
          id: 'harvest',
          screenTitleEn: 'Harvest',
          screenTitleAm: 'መከር',
          questionEn: 'How do I manage teff harvest and threshing?',
          questionAm: 'የጤፍ መከር እና መውቂያ እንዴት እመራለሁ?',
          answerEn: 'Harvest when the head turns straw-coloured and the grain is hard. Cut in the morning, dry the sheaves, and thresh on a clean floor. Winnow and dry the grain before storage so it does not mold.',
          answerAm: 'የዘር ራሱ ገለባ ቀለም ሲይዝ እና እህሉ ሲደነድን ይሰብስቡ። ጠዋት ይቁረጡ፣ ያድርቁ፣ በንጹህ ወለል ላይ ይውቁ። ከማከማቸት በፊት እህሉን ያድርቁ።',
          relatedIds: <String>['sowing', 'weeds'],
        ),
      ],
    ),
    FaqCategory(
      id: 'maize',
      labelEn: 'Maize',
      labelAm: 'በቆሎ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'maize-plant',
          screenTitleEn: 'Planting maize',
          screenTitleAm: 'በቆሎ መትከል',
          questionEn: 'When should I plant maize?',
          questionAm: 'በቆሎ መቼ ልተክል?',
          answerEn: 'Plant when the rains are steady and the soil is moist at planting depth. In many areas that is after the first good rains. Dry seed in dry soil waits too long and may rot when a heavy rain comes.',
          answerAm: 'ዝናቡ ተረጋግቶ አፈሩ እርጥብ ሲሆን ይትከሉ። ደረቅ ዘር በደረቅ አፈር ከቆየ ከከባድ ዝናብ በኋላ ሊበሰብስ ይችላል።',
        ),
        FaqArticle(
          id: 'maize-space',
          screenTitleEn: 'Maize spacing',
          screenTitleAm: 'የበቆሎ ክፍተት',
          questionEn: 'How far apart should maize rows be?',
          questionAm: 'የበቆሎ ረድፎች ምን ያህል ሊራራቁ ይገባል?',
          answerEn: 'A common spacing is 75 cm between rows and 25–30 cm between plants. One plant per hole is enough. Wider spacing helps on dry soil; closer spacing needs more fertility.',
          answerAm: 'የተለመደ ክፍተት በረድፎች መካከል 75 ሴ.ሜ እና በተክሎች መካከል 25–30 ሴ.ሜ ነው። በጉድጓድ አንድ ተክል በቂ ነው።',
        ),
        FaqArticle(
          id: 'maize-store',
          screenTitleEn: 'Storing maize',
          screenTitleAm: 'በቆሎ ማከማቸት',
          questionEn: 'How do I store maize after harvest?',
          questionAm: 'ከመከር በኋላ በቆሎን እንዴት አከማቻለሁ?',
          answerEn: 'Dry the cobs until the grain is hard and snaps cleanly. Shell it and store it in a clean, raised container that insects and rain cannot enter. Check the store every few weeks.',
          answerAm: 'እህሉ እስኪደነድን ድረስ በቆሎውን ያድርቁ። ይውቁት እና ነፍሳትና ዝናብ በማይገቡበት ንጹህ መያዣ ውስጥ ከፍ ብሎ ያከማቹ።',
        ),
      ],
    ),
    FaqCategory(
      id: 'wheat',
      labelEn: 'Wheat',
      labelAm: 'ስንዴ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'wheat-sow',
          screenTitleEn: 'Sowing wheat',
          screenTitleAm: 'ስንዴ መዝራት',
          questionEn: 'When do I sow bread wheat?',
          questionAm: 'የዳቦ ስንዴ መቼ እዘራለሁ?',
          answerEn: 'Sow at the start of the main rains for your altitude so the crop flowers before a late dry spell. Use seed from a known source so rust-tolerant varieties reach your field.',
          answerAm: 'ሰብሉ ዘግይቶ ከመድረቁ በፊት እንዲያበብ በዋናው ዝናብ መጀመሪያ ይዝሩ። ዝርያውን ከሚታወቅ ምንጭ ያግኙ።',
        ),
        FaqArticle(
          id: 'wheat-rust',
          screenTitleEn: 'Wheat rust',
          screenTitleAm: 'የስንዴ ዝገት',
          questionEn: 'How do I reduce rust in wheat?',
          questionAm: 'በስንዴ ላይ ዝገትን እንዴት እቀንሳለሁ?',
          answerEn: 'Plant a variety recommended against the current rust race, and do not sow earlier than the local advice. Remove volunteer wheat before the new crop. If leaves show orange pustules, tell the extension office quickly.',
          answerAm: 'ለአሁኑ ዝገት የተመከረ ዝርያ ይትከሉ። አዲሱ ሰብል ከመዝራቱ በፊት የበቀለውን የድሮ ስንዴ ያስወግዱ። ብርቱካናማ ነጠብጣብ ካዩ በፍጥነት ያሳውቁ።',
        ),
      ],
    ),
    FaqCategory(
      id: 'rice',
      labelEn: 'Rice',
      labelAm: 'ሩዝ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'rice-plot',
          screenTitleEn: 'Rice plot',
          screenTitleAm: 'የሩዝ ማሳ',
          questionEn: 'How do I prepare a rice plot?',
          questionAm: 'የሩዝ ማሳ እንዴት አዘጋጃለሁ?',
          answerEn: 'Level the plot so water stands evenly. Repair bunds before the rains. Puddle the soil and let mud settle so seedlings can root and weeds are weaker.',
          answerAm: 'ውሃ እኩል እንዲቆም ማሳውን ያስተካክሉ። ከዝናቡ በፊት ግድቦቹን ይጠግኑ። ችግኝ ሥር እንዲሰድ አፈሩን ያለሰልሱ።',
        ),
        FaqArticle(
          id: 'rice-water',
          screenTitleEn: 'Paddy water',
          screenTitleAm: 'የሩዝ ውሃ',
          questionEn: 'How deep should I flood the paddy?',
          questionAm: 'የሩዝ ማሳውን ምን ያህል ውሃ ልሞላ?',
          answerEn: 'Keep a shallow flood, about 3–5 cm, after the seedlings are established. Deep water wastes supply and weakens the plants. Drain the field as the grain turns firm, then let it dry for harvest.',
          answerAm:
              'ችግኙ ከተረጋገጠ በኋላ ወደ 3–5 ሴ.ሜ ጥልቀት ያለ ውሃ ይያዙ። እህሉ ሲደነድን ማሳውን ያድርቁ።',
        ),
      ],
    ),
  ],
);

const FaqTopic livestockTopic = FaqTopic(
  id: 'livestock',
  categories: <FaqCategory>[
    FaqCategory(
      id: 'dairy',
      labelEn: 'Dairy',
      labelAm: 'የወተት ላም',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'dairy-start',
          screenTitleEn: 'Starting dairy',
          screenTitleAm: 'የወተት ሥራ መጀመር',
          questionEn: 'What preconditions do I need before starting dairy?',
          questionAm: 'የወተት ሥራ ከመጀመሬ በፊት ምን ልዘጋጅ?',
          answerEn: 'You need daily fodder and clean water, a dry shed, and a way to sell or use the milk. Start with a healthy cow you can feed through the dry season. Vaccination and a nearby animal-health post matter more than a large herd.',
          answerAm: 'የዕለት መኖ፣ ንጹህ ውሃ፣ ደረቅ ጎጆ እና ወተቱን የሚሸጡበት መንገድ ያስፈልጋል። በደረቅ ወቅት መመገብ የሚችሉትን ጤናማ ላም ይጀምሩ።',
        ),
        FaqArticle(
          id: 'dairy-shed',
          screenTitleEn: 'Cow shed',
          screenTitleAm: 'የላም ጎጆ',
          questionEn: 'How should I build the cow shed?',
          questionAm: 'የላሙን ጎጆ እንዴት ልሠራ?',
          answerEn: 'Keep the floor sloped so urine drains, and bed it with dry straw. A roof and a wall on the wind side are enough to start. Leave the shed open enough for air, and face the feed trough so you can clean it every day.',
          answerAm: 'ሽንት እንዲወርድ ወለሉን ያዘንብሉት እና ደረቅ ገለባ ይንፉ። ንፋስ በሚመጣበት በኩል ግድግዳ እና ጣራ በቂ ናቸው። አየር እንዲገባ ክፍት ይተውት።',
        ),
        FaqArticle(
          id: 'dairy-breeds',
          screenTitleEn: 'Dairy breeds',
          screenTitleAm: 'የወተት ዝርያዎች',
          questionEn: 'Which dairy breeds suit my area?',
          questionAm: 'ለአካባቢዬ የሚሆኑ የወተት ዝርያዎች የትኞቹ ናቸው?',
          answerEn: 'Local and crossbred cows usually cope better with feed gaps and disease than a pure exotic cow. A cross that still has local strength is a practical first milking cow. Match the breed to the feed you can grow.',
          answerAm: 'የአገር በቀል እና የተቀላቀሉ ላሞች ከንጹህ የውጭ ዝርያ ይልቅ የመኖ ክፍተትን ይቋቋማሉ። መጀመሪያ ማቆየት የሚችሉትን መኖ ያለው ዝርያ ይምረጡ።',
        ),
        FaqArticle(
          id: 'dairy-heat',
          screenTitleEn: 'Detecting heat',
          screenTitleAm: 'የሙቀት ምልክት',
          questionEn: 'How do I detect heat in a cow?',
          questionAm: 'የላም ሙቀትን እንዴት አውቃለሁ?',
          answerEn: 'A cow in heat is restless, mounts other cows, and may have clear mucus. Watch early in the morning and late in the day. Note the date. If you use artificial insemination, call the technician the same day.',
          answerAm: 'ሙቀት ያለባት ላም ትንጫጫለች፣ ሌሎች ላሞች ላይ ትወጣለች። ጠዋት እና ማታ ይመልከቱ። ቀኑን ይመዝግቡ። ሰው ሠራሽ ማዳበሪያ ከሆነ ባለሙያውን በዚያኑ ቀን ይጥሩ።',
        ),
        FaqArticle(
          id: 'dairy-pregnant',
          screenTitleEn: 'Pregnant cow',
          screenTitleAm: 'ነፍሰ ጡር ላም',
          questionEn: 'How do I care for a pregnant cow?',
          questionAm: 'ነፍሰ ጡር ላምን እንዴት እንክባከባለሁ?',
          answerEn: 'Keep her on a dry floor and give extra feed in the last two months. Do not chase or crowd her. Separate her into a clean calving pen when birth is near, and have clean water ready.',
          answerAm: 'በደረቅ ወለል ላይ ያቆዩአት። ባለፉት ሁለት ወራት ተጨማሪ መኖ ይስጧት። አይጨናነቋት። መውለድ ሲቃረብ በንጹህ ቦታ ይለዩአት።',
        ),
        FaqArticle(
          id: 'dairy-calf',
          screenTitleEn: 'Newborn calf',
          screenTitleAm: 'አዲስ የተወለደ ጥጃ',
          questionEn: 'How do I care for a newborn calf?',
          questionAm: 'አዲስ የተወለደ ጥጃን እንዴት እንክባከባለሁ?',
          answerEn: 'The calf should drink the first milk within the first few hours. Dry the calf, dip the navel in a clean disinfectant if you have it, and keep the pen dry. Feed milk on a regular schedule and offer clean water.',
          answerAm: 'ጥጃው የመጀመሪያውን ወተት በጥቂት ሰዓታት ውስጥ መጠጣት አለበት። ያድርቁት እና እርጥበት በሌለው ቦታ ያቆዩት። ወተትን በቋሚ ሰዓት ይስጡ።',
        ),
        FaqArticle(
          id: 'dairy-feed',
          screenTitleEn: 'Feeding',
          screenTitleAm: 'መመገብ',
          questionEn: 'How should I feed cows and calves?',
          questionAm: 'ላሞችን እና ጥጃዎችን እንዴት መመገብ አለብኝ?',
          answerEn: 'Good hay or green fodder is the base, with clean water all day. A milking cow needs more feed than a dry cow. Calves move from milk to soft green feed gradually. Store fodder in the rains for the dry months.',
          answerAm: 'ጥሩ ድርቆሽ ወይም አረንጓዴ መኖ መሠረት ነው። ውሃ ቀኑን ሙሉ ይኑር። ወተት የምታመርት ላም ከደረቀች ይበልጥ መኖ ትፈልጋለች። ለደረቁ ወራት መኖ ያከማቹ።',
        ),
        FaqArticle(
          id: 'dairy-milk',
          screenTitleEn: 'Clean milk',
          screenTitleAm: 'ንጹህ ወተት',
          questionEn: 'How do I produce clean milk?',
          questionAm: 'ንጹህ ወተት እንዴት አመርታለሁ?',
          answerEn: 'Wash your hands and the udder, and use a clean container. Milk in a quiet place away from dust. Cool the milk quickly and keep the container covered. Sick cows should not be mixed into milk you will sell.',
          answerAm: 'እጅዎን እና ጡትዋን ይታጠቡ። ንጹህ ዕቃ ይጠቀሙ። ከአቧራ ርቀው ይመቱ። ወተቱን በፍጥነት ያቀዘቅዙ እና ይሸፍኑ። የታመመች ላም ወተት ከሚሸጡት ጋር አይቀላቀል።',
        ),
      ],
    ),
    FaqCategory(
      id: 'beekeeping',
      labelEn: 'Beekeeping',
      labelAm: 'ንብ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'hive-place',
          screenTitleEn: 'Hive place',
          screenTitleAm: 'የቀፎ ቦታ',
          questionEn: 'Where should I place beehives?',
          questionAm: 'የንብ ቀፎዎችን የት ላኑር?',
          answerEn: 'Place hives off the ground, in light shade, with the entrance away from the strongest wind. Water and flowers should be nearby, and the path to the hive should not cross the house door.',
          answerAm: 'ቀፎዎችን ከመሬት ከፍ ብለው በቀላል ጥላ ውስጥ ያኑሩ። መግቢያው ከጠንካራ ንፋስ ይራቅ። ውሃ እና አበባ ቅርብ ይሁኑ።',
        ),
        FaqArticle(
          id: 'honey',
          screenTitleEn: 'Honey harvest',
          screenTitleAm: 'ማር መሰብሰብ',
          questionEn: 'When do I harvest honey?',
          questionAm: 'ማር መቼ እሰበስባለሁ?',
          answerEn: 'Harvest when most combs are capped and the nectar flow is ending. Take only the extra honey and leave stores for the colony. Use clean, dry containers and keep smoke light so the honey stays clean.',
          answerAm: 'አብዛኛው ሰም ሲዘጋ እና የአበባ ጊዜ ሲያልቅ ይሰብስቡ። ትርፍ ማርን ብቻ ይውሰዱ። ለቅኝ ግዛቱ ክምችት ይተዉ። ንጹህ ደረቅ ዕቃ ይጠቀሙ።',
        ),
      ],
    ),
    FaqCategory(
      id: 'fish',
      labelEn: 'Fish Farming',
      labelAm: 'የዓሣ እርባታ',
      articles: <FaqArticle>[
        FaqArticle(
          id: 'pond',
          screenTitleEn: 'Fish pond',
          screenTitleAm: 'የዓሣ ኩሬ',
          questionEn: 'How do I prepare a fish pond?',
          questionAm: 'የዓሣ ኩሬ እንዴት አዘጋጃለሁ?',
          answerEn: 'Choose a site that holds water and can drain to the bottom. Clear weeds, pack the banks, and screen the inlet so wild fish do not enter. Fill the pond before you stock fingerlings.',
          answerAm: 'ውሃ የሚይዝ እና እስከ ታች የሚለቀቅ ቦታ ይምረጡ። አረም ያፅዱ እና የዱር ዓሣ እንዳይገባ መግቢያውን ይሸፍኑ። ጫጩት ከመጨመርዎ በፊት ኩሬውን ይሙሉ።',
        ),
        FaqArticle(
          id: 'fish-feed',
          screenTitleEn: 'Feeding fish',
          screenTitleAm: 'ዓሣ መመገብ',
          questionEn: 'What should I feed farmed fish?',
          questionAm: 'የእርሻ ዓሣን ምን ልመግብ?',
          answerEn: 'Feed a little that the fish finish in a short time, once or twice a day. Leftover feed spoils the water. Wheat bran, oilcake, or green leaves can supplement a simple pond if they are fresh.',
          answerAm: 'ዓሦቹ በአጭር ጊዜ የሚጨርሱትን መጠን በቀን አንድ ወይም ሁለት ጊዜ ይመግቡ። የተረፈ መኖ ውሃውን ያበላሻል።',
        ),
      ],
    ),
  ],
);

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

const List<FaqTopic> faqTopics = <FaqTopic>[
  cropTopic,
  livestockTopic,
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
