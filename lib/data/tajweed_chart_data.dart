class TajweedRuleChartRow {
  final int index;
  final String ruleAr;
  final String ruleMl;
  final String ruleEn;
  final String letters;
  final String? lettersNoteMl;
  final String? lettersNoteEn;
  final List<String> examples;

  const TajweedRuleChartRow({
    required this.index,
    required this.ruleAr,
    required this.ruleMl,
    required this.ruleEn,
    required this.letters,
    this.lettersNoteMl,
    this.lettersNoteEn,
    required this.examples,
  });
}

class TajweedRuleChartTable {
  final String id;
  final String titleAr;
  final String titleMl;
  final String titleEn;
  final List<TajweedRuleChartRow> rows;

  const TajweedRuleChartTable({
    required this.id,
    required this.titleAr,
    required this.titleMl,
    required this.titleEn,
    required this.rows,
  });
}

class WaqfChartRow {
  final String sign;
  final String nameAr;
  final String meaningMl;
  final String meaningEn;

  const WaqfChartRow({
    required this.sign,
    required this.nameAr,
    required this.meaningMl,
    required this.meaningEn,
  });
}

class TajweedChartData {
  const TajweedChartData._();

  static const String ruleColMl = 'നിയമം';
  static const String ruleColEn = 'Rule';
  static const String lettersColMl = 'അക്ഷരങ്ങൾ';
  static const String lettersColEn = 'Letters';
  static const String examplesColMl = 'ഉദാഹരണങ്ങൾ';
  static const String examplesColEn = 'Examples';

  static const String waqfTitleAr = 'عَلَامَاتُ الْوَقْفِ';
  static const String waqfTitleMl = 'വഖ്ഫിന്റെ അടയാളങ്ങളും വ്യാഖ്യാനങ്ങളും';
  static const String waqfTitleEn = 'Waqf (Pause) Signs & Meanings';
  static const String waqfSignColMl = 'അടയാളം';
  static const String waqfSignColEn = 'Sign';
  static const String waqfMeaningColMl = 'വ്യാഖ്യാനം';
  static const String waqfMeaningColEn = 'Meaning';

  static const List<TajweedRuleChartTable> ruleTables = [
    TajweedRuleChartTable(
      id: 'noon_sakinah',
      titleAr: 'أَحْكَامُ النُّونِ السَّاكِنَةِ وَالتَّنْوِينِ',
      titleMl: 'സാക്കിനായ നൂനിന്റേയും തൻവീനിന്റേയും നിയമങ്ങൾ',
      titleEn: 'Rules of Noon Sakinah & Tanween',
      rows: [
        TajweedRuleChartRow(
          index: 1,
          ruleAr: 'إِظْهَارٌ',
          ruleMl: 'വ്യക്തമാക്കി ഉച്ചരിക്കൽ',
          ruleEn: 'Clear pronunciation without nasalization',
          letters: 'ء  ه  ع  ح  غ  خ',
          examples: ['مَنْ آمَنَ', 'سَمِيعٌ عَلِيمٌ'],
        ),
        TajweedRuleChartRow(
          index: 2,
          ruleAr: 'إِدْغَامٌ بِغُنَّةٍ',
          ruleMl: 'ശദ്ദോടുകൂടി മണിക്കൽ',
          ruleEn: 'Merging with nasalization (Ghunnah)',
          letters: 'ن  و  م  ي',
          examples: ['عَنْ مَّنْ', 'خَيْرًا يَرَهُ'],
        ),
        TajweedRuleChartRow(
          index: 3,
          ruleAr: 'إِدْغَامٌ بِلَا غُنَّةٍ',
          ruleMl: 'മണിക്കൽ കൂടാതെ ശദ്ദ് ചെയ്യൽ',
          ruleEn: 'Merging without nasalization',
          letters: 'ل  ر',
          examples: ['مِنْ رَّبِّهِمْ', 'مَالًا لُّبَدًا'],
        ),
        TajweedRuleChartRow(
          index: 4,
          ruleAr: 'إِقْلَابٌ',
          ruleMl: 'മീമാക്കി മറച്ചു മണിക്കൽ',
          ruleEn: 'Converting to Meem with nasalization',
          letters: 'ب',
          examples: ['أَنْ ۢ بُورِكَ', 'سَمِيعٌ ۢ بَصِيرٌ'],
        ),
        TajweedRuleChartRow(
          index: 5,
          ruleAr: 'إِخْفَاءٌ',
          ruleMl: 'തരിമൂക്കിലേക്ക് മറച്ചു മണിക്കൽ',
          ruleEn: 'Hiding the sound with soft nasalization',
          letters: 'ت  ث  ج  د  ذ  ز  س  ش  ص  ض  ط  ظ  ف  ق  ك',
          examples: ['مَنْ ذَا الَّذِي', 'عَدْنٍ تَجْرِي'],
        ),
      ],
    ),
    TajweedRuleChartTable(
      id: 'meem_sakinah',
      titleAr: 'أَحْكَامُ الْمِيمِ السَّاكِنَةِ',
      titleMl: 'സാക്കിനായ മീമിന്റെ നിയമങ്ങൾ',
      titleEn: 'Rules of Meem Sakinah',
      rows: [
        TajweedRuleChartRow(
          index: 1,
          ruleAr: 'إِدْغَامٌ',
          ruleMl: 'ലയിപ്പിക്കൽ',
          ruleEn: 'Merging Meem into Meem with Ghunnah',
          letters: 'م',
          examples: ['قَبْلَهُمْ مِّنْ قَرْيَةٍ'],
        ),
        TajweedRuleChartRow(
          index: 2,
          ruleAr: 'إِخْفَاءٌ',
          ruleMl: 'മറക്കൽ',
          ruleEn: 'Labial concealment before Baa',
          letters: 'ب',
          examples: ['تَأْتِيهِمْ بَغْتَةً'],
        ),
        TajweedRuleChartRow(
          index: 3,
          ruleAr: 'إِظْهَارٌ',
          ruleMl: 'വ്യക്തമാക്കൽ',
          ruleEn: 'Clear pronunciation before remaining 26 letters',
          letters:
              'ا ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل ن و ه ي',
          lettersNoteMl: 'മീം, ബാഅ് അല്ലാത്ത 26 അക്ഷരങ്ങൾ',
          lettersNoteEn: '26 letters other than Meem and Baa',
          examples: [
            'أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          ],
        ),
      ],
    ),
  ];

  static const List<WaqfChartRow> waqfRows = [
    WaqfChartRow(
      sign: '۝',
      nameAr: 'رَأْسُ آيَةٍ',
      meaningMl: 'ആയത്ത് അവസാനിക്കുന്നു',
      meaningEn: 'End of Ayah',
    ),
    WaqfChartRow(
      sign: 'قلى',
      nameAr: 'اَلْوَقْفُ أَوْلَى',
      meaningMl: 'വഖ്ഫ് ചെയ്യലാണ് ഏറ്റവും നല്ലത്',
      meaningEn: 'Stopping is preferable',
    ),
    WaqfChartRow(
      sign: 'ط',
      nameAr: 'وَقْفٌ مُطْلَقٌ',
      meaningMl: 'വഖ്ഫ് ചെയ്യലാണ് നല്ലത്',
      meaningEn: 'Absolute pause — good to stop',
    ),
    WaqfChartRow(
      sign: 'م',
      nameAr: 'وَقْفٌ لَازِمٌ',
      meaningMl: 'വഖ്ഫ് നിർബന്ധം',
      meaningEn: 'Compulsory stop',
    ),
    WaqfChartRow(
      sign: 'ج',
      nameAr: 'وَقْفٌ جَائِزٌ',
      meaningMl: 'വഖ്ഫ് ചെയ്യലും ചെയ്യാതിരിക്കലും സമം',
      meaningEn: 'Permissible — equal to stop or continue',
    ),
    WaqfChartRow(
      sign: 'صلى',
      nameAr: 'اَلْوَصْلُ أَوْلَى',
      meaningMl: 'ചേർത്ത് ഓതലാണ് ഏറ്റവും നല്ലത്',
      meaningEn: 'Continuing without stopping is preferable',
    ),
    WaqfChartRow(
      sign: 'ز',
      nameAr: 'وَقْفٌ مُجَوَّزٌ',
      meaningMl: 'ചേർത്ത് ഓതലാണ് നല്ലത്',
      meaningEn: 'Continuing is better',
    ),
    WaqfChartRow(
      sign: 'ق',
      nameAr: 'قِيلَ عَلَيْهِ الْوَقْفُ',
      meaningMl: 'നിർത്താമെന്ന് അഭിപ്രായമുണ്ട്',
      meaningEn: 'Some scholars permit stopping here',
    ),
    WaqfChartRow(
      sign: '∴ ∴',
      nameAr: 'وَقْفُ مُعَانَقَةٌ / وَقْفُ مُرَاقَبَةٌ',
      meaningMl: 'നിർത്തുന്ന പക്ഷം രണ്ടിൽ ഒരിടത്ത് നിർത്താവൂ',
      meaningEn: 'Stop at either one of the two marks, not both',
    ),
    WaqfChartRow(
      sign: 'لا',
      nameAr: 'لَا تَقِفْ',
      meaningMl: 'നിർത്തരുത്',
      meaningEn: 'Do not stop',
    ),
  ];
}
