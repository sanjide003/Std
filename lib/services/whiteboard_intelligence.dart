import 'arabi_malayalam_engine.dart';
import 'arabic_harakat_helper.dart';
import 'digital_ink_types.dart';

class WhiteboardQuickPhrase {
  final String label;
  final String text;

  const WhiteboardQuickPhrase({required this.label, required this.text});
}

/// Complete Arabic alphabet + Harakat + Hamza + ?123 layout matching
/// the 10-column studio grid used across Whiteboard keyboards.
class ArabicStudioKeyboardLayout {
  ArabicStudioKeyboardLayout._();

  static const List<List<ArabiMalayalamKeyDef>> rows = [
    // Row 1: Core Harakat + Shadda + Sukun + Tanween
    [
      ArabiMalayalamKeyDef(label: 'ـَ', value: '\u064E', hint: 'Fatha', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـِ', value: '\u0650', hint: 'Kasra', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـُ', value: '\u064F', hint: 'Damma', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـْ', value: '\u0652', hint: 'Sukun', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـّ', value: '\u0651', hint: 'Shadda', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـً', value: '\u064B', hint: 'An', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٍ', value: '\u064D', hint: 'In', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٌ', value: '\u064C', hint: 'Un', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٰ', value: '\u0670', hint: 'Alif', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٓ', value: '\u0653', hint: 'Madd', isDiacritic: true),
    ],
    // Row 2: Top Arabic letters + Alif variants
    [
      ArabiMalayalamKeyDef(label: 'ض', value: 'ض', hint: 'd'),
      ArabiMalayalamKeyDef(label: 'ص', value: 'ص', hint: 's'),
      ArabiMalayalamKeyDef(label: 'ث', value: 'ث', hint: 'th'),
      ArabiMalayalamKeyDef(label: 'ق', value: 'ق', hint: 'q'),
      ArabiMalayalamKeyDef(label: 'ف', value: 'ف', hint: 'f'),
      ArabiMalayalamKeyDef(label: 'غ', value: 'غ', hint: 'gh'),
      ArabiMalayalamKeyDef(label: 'ع', value: 'ع', hint: 'a'),
      ArabiMalayalamKeyDef(label: 'ه', value: 'ه', hint: 'h'),
      ArabiMalayalamKeyDef(label: 'خ', value: 'خ', hint: 'kh'),
      ArabiMalayalamKeyDef(label: 'ح', value: 'ح', hint: 'H'),
    ],
    // Row 3: Middle Arabic letters + Alif/Hamza
    [
      ArabiMalayalamKeyDef(label: 'ج', value: 'ج', hint: 'j'),
      ArabiMalayalamKeyDef(label: 'د', value: 'د', hint: 'd'),
      ArabiMalayalamKeyDef(label: 'ش', value: 'ش', hint: 'sh'),
      ArabiMalayalamKeyDef(label: 'س', value: 'س', hint: 's'),
      ArabiMalayalamKeyDef(label: 'ي', value: 'ي', hint: 'y'),
      ArabiMalayalamKeyDef(label: 'ب', value: 'ب', hint: 'b'),
      ArabiMalayalamKeyDef(label: 'ل', value: 'ل', hint: 'l'),
      ArabiMalayalamKeyDef(label: 'ا', value: 'ا', hint: 'a'),
      ArabiMalayalamKeyDef(label: 'ت', value: 'ت', hint: 't'),
      ArabiMalayalamKeyDef(label: 'ن', value: 'ن', hint: 'n'),
    ],
    // Row 4: Lower Arabic letters
    [
      ArabiMalayalamKeyDef(label: 'م', value: 'م', hint: 'm'),
      ArabiMalayalamKeyDef(label: 'ك', value: 'ك', hint: 'k'),
      ArabiMalayalamKeyDef(label: 'ط', value: 'ط', hint: 't'),
      ArabiMalayalamKeyDef(label: 'ظ', value: 'ظ', hint: 'z'),
      ArabiMalayalamKeyDef(label: 'ز', value: 'ز', hint: 'z'),
      ArabiMalayalamKeyDef(label: 'و', value: 'و', hint: 'w'),
      ArabiMalayalamKeyDef(label: 'ة', value: 'ة', hint: 'ah'),
      ArabiMalayalamKeyDef(label: 'ى', value: 'ى', hint: 'aa'),
      ArabiMalayalamKeyDef(label: 'ر', value: 'ر', hint: 'r'),
      ArabiMalayalamKeyDef(label: 'ذ', value: 'ذ', hint: 'dh'),
    ],
    // Row 5: Hamza & Ligature forms
    [
      ArabiMalayalamKeyDef(label: 'أ', value: 'أ', hint: 'a'),
      ArabiMalayalamKeyDef(label: 'إ', value: 'إ', hint: 'i'),
      ArabiMalayalamKeyDef(label: 'آ', value: 'آ', hint: 'aa'),
      ArabiMalayalamKeyDef(label: 'ؤ', value: 'ؤ', hint: 'u'),
      ArabiMalayalamKeyDef(label: 'ئ', value: 'ئ', hint: 'i'),
      ArabiMalayalamKeyDef(label: 'ء', value: 'ء', hint: "'"),
      ArabiMalayalamKeyDef(label: 'لا', value: 'لا', hint: 'la'),
      ArabiMalayalamKeyDef(label: 'لأ', value: 'لأ', hint: 'la'),
      ArabiMalayalamKeyDef(label: 'لإ', value: 'لإ', hint: 'li'),
      ArabiMalayalamKeyDef(label: 'ـ', value: 'ـ', hint: 'ksh'),
    ],
  ];
}

/// Deterministic offline+online Auto-Harakat (Tashkeel) engine for Arabic
/// and Arabi-Malayalam text. Combines multi-word Islamic phrase normalization,
/// curated Arabic/Arabi-Malayalam dictionary, Sun/Moon Al-assimilation, and
/// morphological/phonetic vowel restoration.
class AutoHarakatEngine {
  AutoHarakatEngine._();

  static const Set<String> _sunLetters = {
    'ت', 'ث', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ل', 'ن',
  };

  static const Map<String, String> _phraseLexicon = {
    'بسم الله الرحمن الرحيم': 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
    'السلام عليكم ورحمة الله وبركاته':
        'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ',
    'السلام عليكم': 'السَّلَامُ عَلَيْكُمْ',
    'وعليكم السلام ورحمة الله وبركاته':
        'وَعَلَيْكُمُ السَّلَامُ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ',
    'الحمد لله رب العالمين': 'الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ',
    'الحمد لله': 'الْحَمْدُ لِلّٰهِ',
    'لا اله الا الله محمد رسول الله':
        'لَا إِلٰهَ إِلَّا اللّٰهُ مُحَمَّدٌ رَسُولُ اللّٰهِ',
    'لا اله الا الله': 'لَا إِلٰهَ إِلَّا اللّٰهُ',
    'صلى الله عليه وسلم': 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ',
    'رضي الله عنه': 'رَضِيَ اللّٰهُ عَنْهُ',
    'رضي الله عنها': 'رَضِيَ اللّٰهُ عَنْهَا',
    'ان شاء الله': 'إِنْ شَاءَ اللّٰهُ',
    'ما شاء الله': 'مَا شَاءَ اللّٰهُ',
    'سبحان الله وبحمده': 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ',
    'سبحان الله العظيم': 'سُبْحَانَ اللّٰهِ الْعَظِيمِ',
    'سبحان الله': 'سُبْحَانَ اللّٰهِ',
    'استغفر الله العظيم': 'أَسْتَغْفِرُ اللّٰهَ الْعَظِيمَ',
    'استغفر الله': 'أَسْتَغْفِرُ اللّٰهَ',
    'الله اكبر': 'اللّٰهُ أَكْبَرُ',
    'جزاك الله خيرا': 'جَزَاكَ اللّٰهُ خَيْرًا',
    'جزاكم الله خيرا': 'جَزَاكُمُ اللّٰهُ خَيْرًا',
    'بارك الله فيك': 'بَارَكَ اللّٰهُ فِيكَ',
    'لا حول ولا قوة الا بالله': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ',
    'ربنا اتنا في الدنيا حسنة': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً',
    'امين يا رب العالمين': 'آمِينَ يَا رَبَّ الْعَالَمِينَ',
    'توكلت على الله': 'تَوَكَّلْتُ عَلَى اللّٰهِ',
    'اعوذ بالله من الشيطان الرجيم':
        'أَعُوذُ بِاللّٰهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
    'اللهم صل على محمد': 'اللّٰهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
  };

  static const Map<String, String> _wordLexicon = {
    // Islamic & Quranic core
    'بسم': 'بِسْمِ',
    'الله': 'اللّٰهُ',
    'لله': 'لِلّٰهِ',
    'بالله': 'بِاللّٰهِ',
    'اللهم': 'اللّٰهُمَّ',
    'الرحمن': 'الرَّحْمٰنِ',
    'الرحيم': 'الرَّحِيمِ',
    'السلام': 'السَّلَامُ',
    'سلام': 'سَلَامٌ',
    'عليكم': 'عَلَيْكُمْ',
    'ورحمة': 'وَرَحْمَةُ',
    'رحمة': 'رَحْمَةٌ',
    'وبركاته': 'وَبَرَكَاتُهُ',
    'بركة': 'بَرَكَةٌ',
    'الحمد': 'الْحَمْدُ',
    'حمد': 'حَمْدٌ',
    'رب': 'رَبِّ',
    'العالمين': 'الْعَالَمِينَ',
    'سبحان': 'سُبْحَانَ',
    'اكبر': 'أَكْبَرُ',
    'استغفر': 'أَسْتَغْفِرُ',
    'العظيم': 'الْعَظِيمِ',
    'الكريم': 'الْكَرِيمِ',
    'المجيد': 'الْمَجِيدِ',
    'محمد': 'مُحَمَّدٌ',
    'رسول': 'رَسُولُ',
    'نبي': 'نَبِيٌّ',
    'النبي': 'النَّبِيُّ',
    'القران': 'الْقُرْآنُ',
    'قران': 'قُرْآنٌ',
    'سورة': 'سُورَةُ',
    'اية': 'آيَةٌ',
    'ايات': 'آيَاتٌ',
    'حديث': 'حَدِيثٌ',
    'الحديث': 'الْحَدِيثُ',
    'تجويد': 'تَجْوِيدٌ',
    'تفسير': 'تَفْسِيرٌ',
    'فقه': 'فِقْهٌ',
    'عقيدة': 'عَقِيدَةٌ',
    'اسلام': 'إِسْلَامٌ',
    'الاسلام': 'الْإِسْلَامُ',
    'ايمان': 'إِيمَانٌ',
    'الايمان': 'الْإِيمَانُ',
    'احسان': 'إِحْسَانٌ',
    'تقوى': 'تَقْوَى',
    'صلاة': 'صَلَاةٌ',
    'الصلاة': 'الصَّلَاةُ',
    'زكاة': 'زَكَاةٌ',
    'صوم': 'صَوْمٌ',
    'حج': 'حَجٌّ',
    'وضوء': 'وُضُوءٌ',
    'دعاء': 'دُعَاءٌ',
    'الدعاء': 'الدُّعَاءُ',
    'امين': 'آمِين',
    'ذكر': 'ذِكْرٌ',
    'تسبيح': 'تَسْبِيحٌ',
    'شكر': 'شُكْرٌ',
    'شكرا': 'شُكْرًا',
    'صبر': 'صَبْرٌ',
    'توبة': 'تَوْبَةٌ',
    'هداية': 'هِدَايَةٌ',
    'نور': 'نُورٌ',
    'خير': 'خَيْرٌ',
    'خيرا': 'خَيْرًا',
    'مسجد': 'مَسْجِدٌ',
    'المسجد': 'الْمَسْجِدُ',
    'مدرسة': 'مَدْرَسَةٌ',
    'المدرسة': 'الْمَدْرَسَةُ',
    'جمعة': 'جُمُعَةٌ',
    'الجمعة': 'الْجُمُعَةُ',
    'رمضان': 'رَمَضَانُ',
    'عيد': 'عِيدٌ',
    'جنة': 'جَنَّةٌ',
    'الجنة': 'الْجَنَّةُ',
    'علم': 'عِلْمٌ',
    'العلم': 'الْعِلْمُ',
    'كتاب': 'كِتَابٌ',
    'الكتاب': 'الْكِتَابُ',
    'قلم': 'قَلَمٌ',
    'درس': 'دَرْسٌ',
    'معلم': 'مُعَلِّمٌ',
    'استاذ': 'أُسْتَاذٌ',
    'طالب': 'طَالِبٌ',
    'طلاب': 'طُلَّابٌ',
    'سنة': 'سُنَّةٌ',
    'السنة': 'السُّنَّةُ',
    'دين': 'دِينٌ',
    'الدين': 'الدِّينُ',
    'دنيا': 'دُنْيَا',
    'الدنيا': 'الدُّنْيَا',
    'اخرة': 'آخِرَةٌ',
    'مغفرة': 'مَغْفِرَةٌ',
    'شفاء': 'شِفَاءٌ',
    'توفيق': 'تَوْفِيقٌ',
    'صدق': 'صِدْقٌ',
    'حق': 'حَقٌّ',
    'الحق': 'الْحَقُّ',
    'قلب': 'قَلْبٌ',
    'روح': 'رُوحٌ',
    'عمل': 'عَمَلٌ',
    'صالح': 'صَالِحٌ',
    'صلى': 'صَلَّى',
    'سلم': 'سَلَّمَ',
    'رضي': 'رَضِيَ',
    'تعالى': 'تَعَالَى',
    'جزاك': 'جَزَاكَ',
    'جزاكم': 'جَزَاكُمُ',
    'بارك': 'بَارَكَ',
    'عليه': 'عَلَيْهِ',
    'عليها': 'عَلَيْهَا',
    'عنه': 'عَنْهُ',
    'عنها': 'عَنْهَا',
    // Prepositions, pronouns & everyday Arabic
    'في': 'فِي',
    'من': 'مِنْ',
    'الى': 'إِلَى',
    'على': 'عَلَى',
    'عن': 'عَنْ',
    'مع': 'مَعَ',
    'بين': 'بَيْنَ',
    'عند': 'عِنْدَ',
    'بعد': 'بَعْدَ',
    'قبل': 'قَبْلَ',
    'تحت': 'تَحْتَ',
    'فوق': 'فَوْقَ',
    'امام': 'أَمَامَ',
    'خلف': 'خَلْفَ',
    'هذا': 'هٰذَا',
    'هذه': 'هٰذِهِ',
    'ذلك': 'ذٰلِكَ',
    'تلك': 'تِلْكَ',
    'هو': 'هُوَ',
    'هي': 'هِيَ',
    'هم': 'هُمْ',
    'انا': 'أَنَا',
    'نحن': 'نَحْنُ',
    'انت': 'أَنْتَ',
    'انتم': 'أَنْتُمْ',
    'كل': 'كُلُّ',
    'بعض': 'بَعْضُ',
    'غير': 'غَيْرُ',
    'مثل': 'مِثْلُ',
    'كان': 'كَانَ',
    'يكون': 'يَكُونُ',
    'قال': 'قَالَ',
    'يقول': 'يَقُولُ',
    'كتب': 'كَتَبَ',
    'يكتب': 'يَكْتُبُ',
    'قرا': 'قَرَأَ',
    'يقرا': 'يَقْرَأُ',
    'تعلم': 'تَعَلَّمَ',
    'فهم': 'فَهِمَ',
    'يوم': 'يَوْمٌ',
    'اليوم': 'الْيَوْمَ',
    'ليلة': 'لَيْلَةٌ',
    'شهر': 'شَهْرٌ',
    'بيت': 'بَيْتٌ',
    'باب': 'بَابٌ',
    'ماء': 'مَاءٌ',
    'اسم': 'اِسْمٌ',
    'كلمة': 'كَلِمَةٌ',
    'جملة': 'جُمْلَةٌ',
    'صفحة': 'صَفْحَةٌ',
    'ان': 'إِنْ',
    'ما': 'مَا',
    'لا': 'لَا',
    'الا': 'إِلَّا',
    'شاء': 'شَاءَ',
    'وبحمده': 'وَبِحَمْدِهِ',
    'فيك': 'فِيكَ',
    'حول': 'حَوْلَ',
    'قوة': 'قُوَّةَ',
    // Arabi-Malayalam frequent unvocalized forms
    'مليالم': 'مَلَيَاضَمْ',
    'عربي': 'اَرَبِي',
    'كيرض': 'کٚيڔَضَمْ',
    'پضي': 'پَضِّ',
    'ويڊ': 'وِيڊْ',
    'ناڊ': 'نَاڊْ',
    'استاد': 'اُسْتَاذْ',
    'کتاب': 'کِتَابْ',
    'منسل': 'مَنْسِلْ',
    'پستکم': 'پُسْتَکَمْ',
    'ودياليم': 'وِدْيَالَيَمْ',
    'سنتوۺم': 'سَنْتٛوۺَمْ',
    'نندي': 'نَنْدِ',
    'انر': 'اٚنْڔٚ',
    'ننر': 'نِنْڔٚ',
  };

  static String _normalizeLookupKey(String word) {
    final stripped = _stripDiacritics(word);
    return stripped
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .trim();
  }

  static String _stripDiacritics(String input) {
    final buf = StringBuffer();
    for (final rune in input.runes) {
      if (!ArabicHarakatHelper.isCombiningArabicMark(rune)) {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString();
  }

  static bool _hasAnyHarakat(String word) {
    return word.runes.any(ArabicHarakatHelper.isCombiningArabicMark);
  }

  /// Automatically adds Harakat (Tashkeel) to [input].
  /// Works cleanly on both single words and multi-word phrases.
  static String vocalize(String input, {bool isArabiMalayalam = false}) {
    if (input.trim().isEmpty) return input;

    // 1. Check multi-word exact phrase match (ignoring punctuation / extra spaces)
    final normalizedWhole = _normalizeLookupKey(
      input.replaceAll(RegExp(r'\s+'), ' '),
    );
    for (final entry in _phraseLexicon.entries) {
      if (_normalizeLookupKey(entry.key) == normalizedWhole) {
        return entry.value;
      }
    }

    // 2. Also replace embedded known phrases cleanly before word-level pass
    String working = input;
    for (final entry in _phraseLexicon.entries) {
      final keyNorm = _normalizeLookupKey(entry.key);
      if (normalizedWhole.contains(keyNorm) && !_hasAnyHarakat(working)) {
        final tokens = working.split(RegExp(r'(\s+)'));
        final rebuilt = _replacePhraseInTokens(tokens, entry.key, entry.value);
        if (rebuilt != null) {
          working = rebuilt;
        }
      }
    }

    // 3. Word-by-word vocalization preserving whitespace & punctuation
    final tokenRegex = RegExp(r'(\S+|\s+)');
    final buf = StringBuffer();
    for (final match in tokenRegex.allMatches(working)) {
      final token = match.group(0)!;
      if (token.trim().isEmpty) {
        buf.write(token);
        continue;
      }
      buf.write(
        _vocalizeToken(token, isArabiMalayalam: isArabiMalayalam),
      );
    }
    return buf.toString();
  }

  static String? _replacePhraseInTokens(
    List<String> rawParts,
    String phraseKey,
    String phraseValue,
  ) {
    final keyWords = phraseKey.split(' ');
    final wordIndices = <int>[];
    for (int i = 0; i < rawParts.length; i++) {
      if (rawParts[i].trim().isNotEmpty) wordIndices.add(i);
    }
    if (wordIndices.length < keyWords.length) return null;

    for (int start = 0; start <= wordIndices.length - keyWords.length; start++) {
      bool matched = true;
      for (int k = 0; k < keyWords.length; k++) {
        if (_normalizeLookupKey(rawParts[wordIndices[start + k]]) !=
            _normalizeLookupKey(keyWords[k])) {
          matched = false;
          break;
        }
      }
      if (matched) {
        final result = List<String>.from(rawParts);
        final firstSlot = wordIndices[start];
        final lastSlot = wordIndices[start + keyWords.length - 1];
        result.replaceRange(firstSlot, lastSlot + 1, [phraseValue]);
        return result.join();
      }
    }
    return null;
  }

  static String _vocalizeToken(
    String token, {
    required bool isArabiMalayalam,
  }) {
    // Separate leading/trailing punctuation
    final m = RegExp(r'^([^\u0600-\u08FF]*)(.+?)([^\u0600-\u08FF]*)$')
        .firstMatch(token);
    if (m == null) return token;
    final lead = m.group(1) ?? '';
    final core = m.group(2) ?? '';
    final trail = m.group(3) ?? '';

    if (core.isEmpty) return token;
    // Preserve words that already carry substantial Harakat
    final clusters = ArabicHarakatHelper.splitIntoClusters(core);
    final arabicCount = clusters.where((c) => c.isArabicBase).length;
    if (arabicCount == 0) return token;
    final markedCount = clusters.where((c) => c.marks.isNotEmpty).length;
    if (markedCount >= (arabicCount / 2).ceil() && markedCount > 0) {
      return token;
    }

    // Try exact & normalized lexicon lookup
    final bare = _stripDiacritics(core);
    final direct = _wordLexicon[bare] ?? _wordLexicon[_normalizeLookupKey(core)];
    if (direct != null) {
      return '$lead$direct$trail';
    }

    // Morphological / phonetic heuristic fallback
    final vocalizedCore = _applyMorphologicalRules(
      bare,
      isArabiMalayalam: isArabiMalayalam,
    );
    return '$lead$vocalizedCore$trail';
  }

  static String _applyMorphologicalRules(
    String bareWord, {
    required bool isArabiMalayalam,
  }) {
    final chars = bareWord.runes.map(String.fromCharCode).toList();
    if (chars.isEmpty) return bareWord;

    final out = StringBuffer();
    int i = 0;

    // Handle leading proclitics (و / ف / ب / ك / ل) followed by ال or root
    if (chars.length >= 4 &&
        (chars[0] == 'و' || chars[0] == 'ف') &&
        chars[1] == 'ا' &&
        chars[2] == 'ل') {
      out.write('${chars[0]}\u064E');
      i = 1;
    } else if (chars.length >= 4 &&
        chars[0] == 'ب' &&
        chars[1] == 'ا' &&
        chars[2] == 'ل') {
      out.write('بِ');
      i = 1;
    } else if (chars.length >= 3 && chars[0] == 'ل' && chars[1] == 'ل') {
      // للـ -> لِلْ / لِلّـ
      out.write('لِ');
      i = 1;
    }

    // Handle definite article ال
    if (i + 2 < chars.length && chars[i] == 'ا' && chars[i + 1] == 'ل') {
      final after = chars[i + 2];
      out.write('ا');
      if (_sunLetters.contains(after)) {
        out.write('ل');
        out.write('$after\u0651\u064E');
        i += 3;
      } else {
        out.write('ل\u0652');
        i += 2;
      }
    }

    while (i < chars.length) {
      final ch = chars[i];
      final next = i + 1 < chars.length ? chars[i + 1] : null;
      final isFirst = i == 0;
      final isLast = i == chars.length - 1;

      // Aspirated doachashmee he stays attached to base consonant
      if (ch == '\u06BE') {
        out.write(ch);
        i++;
        continue;
      }

      if (ch == 'ة') {
        out.write('ة');
        i++;
        continue;
      }

      if (ch == 'ا' || ch == 'أ' || ch == 'إ' || ch == 'آ' || ch == 'ى') {
        if (isFirst) {
          if (ch == 'أ') {
            out.write('أ\u064E');
          } else if (ch == 'إ') {
            out.write('إ\u0650');
          } else if (ch == 'ا' && i == 0 && chars.length >= 4 && chars[1] == 'س' && chars[2] == 'ت') {
            out.write('ا\u0650');
          } else {
            out.write(ch);
          }
        } else {
          out.write(ch);
        }
        i++;
        continue;
      }

      // Skip vowel extension after assigning vowel to previous consonant
      if (ch == 'و' && !isFirst && !isLast) {
        out.write('و');
        i++;
        continue;
      }
      if (ch == 'ي' && !isFirst && !isLast) {
        out.write('ي');
        i++;
        continue;
      }

      out.write(ch);

      // Next is aspirated mark ھ -> inspect letter after ھ
      final effectiveNext = (next == '\u06BE' && i + 2 < chars.length)
          ? chars[i + 2]
          : next;

      if (effectiveNext == 'ا' || effectiveNext == 'ى' || effectiveNext == 'ة') {
        out.write('\u064E');
      } else if (effectiveNext == 'ي' && i + 1 < chars.length - 1) {
        out.write('\u0650');
      } else if (effectiveNext == 'و' && i + 1 < chars.length - 1) {
        out.write('\u064F');
      } else if (isLast) {
        if (isArabiMalayalam) {
          out.write('\u0652');
        } else if (ch == 'ي' || ch == 'و') {
          // leave trailing long vowel clean
        } else {
          out.write('\u0652');
        }
      } else {
        out.write('\u064E');
      }

      i++;
    }

    return out.toString();
  }
}

/// Unified non-voice intelligence across all 4 Whiteboard languages:
/// - Manglish / Malayalam -> Arabi-Malayalam phonetic converter
/// - Smart word completions & next-word predictions (AM, AR, ML, EN)
/// - Curated quick-insert phrases (AM, AR, ML, EN)
class WhiteboardIntelligence {
  WhiteboardIntelligence._();

  static const Map<WhiteboardLanguage, List<WhiteboardQuickPhrase>>
      _quickPhrases = {
    WhiteboardLanguage.arabiMalayalam: [
      WhiteboardQuickPhrase(label: 'ബിസ്മില്ലാഹ്', text: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ'),
      WhiteboardQuickPhrase(label: 'സലാം', text: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ'),
      WhiteboardQuickPhrase(label: 'അൽഹംദുലില്ലാഹ്', text: 'الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ'),
      WhiteboardQuickPhrase(label: 'അറബിമലയാളം', text: 'اَرَبِمَلَيَاضَمْ'),
      WhiteboardQuickPhrase(label: 'ഇൻഷാഅല്ലാഹ്', text: 'إِنْ شَاءَ اللّٰهُ'),
      WhiteboardQuickPhrase(label: 'മാഷാഅല്ലാഹ്', text: 'مَا شَاءَ اللّٰهُ'),
      WhiteboardQuickPhrase(label: 'സുഖമാണോ?', text: 'سُکَھمَاڹٛو؟'),
      WhiteboardQuickPhrase(label: 'പഠിക്കാം', text: 'نَمُکْ پَڊِھکَّامْ'),
    ],
    WhiteboardLanguage.arabic: [
      WhiteboardQuickPhrase(label: 'بِسْمِ اللّٰهِ', text: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ'),
      WhiteboardQuickPhrase(label: 'السَّلَامُ عَلَيْكُمْ', text: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ'),
      WhiteboardQuickPhrase(label: 'الْحَمْدُ لِلّٰهِ', text: 'الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ'),
      WhiteboardQuickPhrase(label: 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ', text: 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ'),
      WhiteboardQuickPhrase(label: 'سُبْحَانَ اللّٰهِ', text: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ'),
      WhiteboardQuickPhrase(label: 'إِنْ شَاءَ اللّٰهُ', text: 'إِنْ شَاءَ اللّٰهُ'),
      WhiteboardQuickPhrase(label: 'جَزَاكَ اللّٰهُ خَيْرًا', text: 'جَزَاكَ اللّٰهُ خَيْرًا'),
      WhiteboardQuickPhrase(label: 'آمِين', text: 'آمِينَ يَا رَبَّ الْعَالَمِينَ'),
    ],
    WhiteboardLanguage.malayalam: [
      WhiteboardQuickPhrase(label: 'ബിസ്മില്ലാഹ്', text: 'ബിസ്മില്ലാഹി റഹ്മാനി റഹീം'),
      WhiteboardQuickPhrase(label: 'അസ്സലാമു അലൈക്കും', text: 'അസ്സലാമു അലൈക്കും വറഹ്മത്തുല്ലാഹി വബറകാതുഹു'),
      WhiteboardQuickPhrase(label: 'അൽഹംദുലില്ലാഹ്', text: 'അൽഹംദുലില്ലാഹ്'),
      WhiteboardQuickPhrase(label: 'ഇൻഷാഅല്ലാഹ്', text: 'ഇൻഷാഅല്ലാഹ്'),
      WhiteboardQuickPhrase(label: 'മാഷാഅല്ലാഹ്', text: 'മാഷാഅല്ലാഹ്'),
      WhiteboardQuickPhrase(label: 'സുഖമാണോ?', text: 'സുഖമാണോ?'),
      WhiteboardQuickPhrase(label: 'വായിക്കാം', text: 'നമുക്ക് ഒരുമിച്ച് പഠിക്കാം'),
      WhiteboardQuickPhrase(label: 'നന്ദി', text: 'വളരെ നന്ദി'),
    ],
    WhiteboardLanguage.english: [
      WhiteboardQuickPhrase(label: 'Bismillah', text: 'Bismillahir Rahmanir Rahim'),
      WhiteboardQuickPhrase(label: 'Salam', text: 'Assalamu Alaikum Warahmatullahi Wabarakatuh'),
      WhiteboardQuickPhrase(label: 'Alhamdulillah', text: 'Alhamdulillah Rabbil Alamin'),
      WhiteboardQuickPhrase(label: 'InshaAllah', text: 'InshaAllah'),
      WhiteboardQuickPhrase(label: 'JazakAllahu Khayran', text: 'JazakAllahu Khayran'),
      WhiteboardQuickPhrase(label: 'Lesson Notes', text: 'Lesson Notes:'),
      WhiteboardQuickPhrase(label: 'Summary', text: 'Key Summary:'),
      WhiteboardQuickPhrase(label: 'Ameen', text: 'Ameen Ya Rabbal Alamin'),
    ],
  };

  static const List<String> _arabicWords = [
    'بِسْمِ', 'اللّٰهِ', 'الرَّحْمٰنِ', 'الرَّحِيمِ', 'السَّلَامُ', 'عَلَيْكُمْ',
    'وَرَحْمَةُ', 'وَبَرَكَاتُهُ', 'الْحَمْدُ', 'لِلّٰهِ', 'رَبِّ', 'الْعَالَمِينَ',
    'سُبْحَانَ', 'أَكْبَرُ', 'أَسْتَغْفِرُ', 'الْقُرْآنُ', 'سُورَةُ', 'آيَةٌ',
    'حَدِيثٌ', 'تَجْوِيدٌ', 'صَلَّى', 'عَلَيْهِ', 'وَسَلَّمَ', 'مُحَمَّدٌ',
    'مَسْجِدٌ', 'مَدْرَسَةٌ', 'كِتَابٌ', 'عِلْمٌ', 'قَلَمٌ', 'دَرْسٌ',
    'دُعَاءٌ', 'آمِين', 'خَيْرًا', 'شُكْرًا', 'إِنْ', 'شَاءَ', 'مَا',
    'جُمُعَةٌ', 'رَمَضَانُ', 'إِسْلَامٌ', 'إِيمَانٌ', 'صَلَاةٌ',
  ];

  static const List<String> _malayalamWords = [
    'അസ്സലാമു', 'അലൈക്കും', 'ബിസ്മില്ലാഹ്', 'അൽഹംദുലില്ലാഹ്', 'ഇൻഷാഅല്ലാഹ്',
    'മാഷാഅല്ലാഹ്', 'സുബ്ഹാനല്ലാഹ്', 'ഖുർആൻ', 'സൂറത്ത്', 'ആയത്ത്', 'ഹദീസ്',
    'തജ്‌വീദ്', 'ദുആ', 'നമസ്കാരം', 'മസ്ജിദ്', 'മദ്രസ', 'ഉസ്താദ്', 'കിതാബ്',
    'മലയാളം', 'അറബിമലയാളം', 'കേരളം', 'പഠിക്കാം', 'എഴുതാം', 'വായിക്കാം',
    'സന്തോഷം', 'നന്ദി', 'സുഖമാണോ', 'കുട്ടികൾ', 'പുസ്തകം', 'വിദ്യാലയം',
  ];

  static const List<String> _englishWords = [
    'Bismillah', 'Assalamu', 'Alaikum', 'Alhamdulillah', 'SubhanAllah',
    'Allahu', 'Akbar', 'InshaAllah', 'MashaAllah', 'JazakAllahu', 'Khayran',
    'Quran', 'Surah', 'Ayah', 'Tajweed', 'Hadith', 'Salah', 'Dua', 'Ameen',
    'Masjid', 'Madrasa', 'Knowledge', 'Lesson', 'Summary', 'Important',
    'Definition', 'Example', 'Question', 'Answer', 'Homework',
  ];

  static const Map<String, List<String>> _nextPredictions = {
    'السَّلَامُ': ['عَلَيْكُمْ', 'وَرَحْمَةُ', 'اللّٰهِ'],
    'بِسْمِ': ['اللّٰهِ', 'الرَّحْمٰنِ', 'الرَّحِيمِ'],
    'الْحَمْدُ': ['لِلّٰهِ', 'رَبِّ', 'الْعَالَمِينَ'],
    'صَلَّى': ['اللّٰهُ', 'عَلَيْهِ', 'وَسَلَّمَ'],
    'അസ്സലാമു': ['അലൈക്കും', 'വറഹ്മത്തുല്ലാഹി', 'വബറകാതുഹു'],
    'അൽഹംദുലില്ലാഹ്': ['റബ്ബിൽ', 'ആലമീൻ', 'ഇൻഷാഅല്ലാഹ്'],
    'നമുക്ക്': ['പഠിക്കാം', 'എഴുതാം', 'വായിക്കാം'],
    'Assalamu': ['Alaikum', 'Warahmatullahi', 'Wabarakatuh'],
    'Alhamdulillah': ['Rabbil', 'Alamin', 'InshaAllah'],
    'JazakAllahu': ['Khayran', 'Kaseeran'],
    'Lesson': ['Summary', 'Notes', 'Example'],
  };

  static List<WhiteboardQuickPhrase> quickPhrases(WhiteboardLanguage lang) =>
      _quickPhrases[lang] ?? const [];

  static ({String malayalam, String arabiMalayalam}) convertPhonetic(
    String input,
  ) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return (malayalam: '', arabiMalayalam: '');
    }
    final hasMalayalam = RegExp(r'[\u0D00-\u0D7F]').hasMatch(trimmed);
    final ml = hasMalayalam ? trimmed : ManglishEngine.toMalayalam(trimmed);
    final am = ArabiMalayalamEngine.malayalamToArabi(ml);
    return (malayalam: ml, arabiMalayalam: am);
  }

  static String _stripMarks(String s) {
    final buf = StringBuffer();
    for (final r in s.runes) {
      if (!ArabicHarakatHelper.isCombiningArabicMark(r)) {
        buf.writeCharCode(r);
      }
    }
    return buf.toString();
  }

  static List<String> suggestWords(
    WhiteboardLanguage lang,
    String contextText, {
    String prefixQuery = '',
  }) {
    final activeQuery = prefixQuery.trim().isNotEmpty
        ? prefixQuery.trim()
        : _lastWord(contextText);

    if (lang == WhiteboardLanguage.arabiMalayalam) {
      final hasLatin = RegExp(r'[A-Za-z]').hasMatch(activeQuery);
      final hasMal = RegExp(r'[\u0D00-\u0D7F]').hasMatch(activeQuery);
      final modeIdx = hasMal ? 1 : (hasLatin ? 0 : 2);
      final items = SuggestionEngine.suggest(
        inputText: contextText.isEmpty && prefixQuery.isEmpty
            ? ''
            : (prefixQuery.isNotEmpty ? prefixQuery : activeQuery),
        modeIndex: modeIdx,
      );
      return items.map((e) => e.arabi).toList();
    }

    final endsWithSpace =
        prefixQuery.isEmpty && RegExp(r'\s$').hasMatch(contextText);
    final lastTok = _lastWord(contextText);
    final nextList =
        endsWithSpace && lastTok.isNotEmpty ? _nextPredictions[lastTok] : null;
    if (nextList != null && nextList.isNotEmpty) {
      return nextList;
    }

    final pool = switch (lang) {
      WhiteboardLanguage.arabic => _arabicWords,
      WhiteboardLanguage.malayalam => _malayalamWords,
      WhiteboardLanguage.english => _englishWords,
      WhiteboardLanguage.arabiMalayalam => const <String>[],
    };

    if (activeQuery.isEmpty) {
      return pool.take(8).toList();
    }

    final qLower = activeQuery.toLowerCase();
    final qBare = _stripMarks(activeQuery);
    final starts = <String>[];
    final contains = <String>[];

    for (final w in pool) {
      final wBare = _stripMarks(w);
      if (lang == WhiteboardLanguage.english) {
        if (w.toLowerCase().startsWith(qLower)) {
          starts.add(w);
        } else if (w.toLowerCase().contains(qLower)) {
          contains.add(w);
        }
      } else {
        if (w.startsWith(activeQuery) ||
            (qBare.isNotEmpty && wBare.startsWith(qBare))) {
          starts.add(w);
        } else if (w.contains(activeQuery) ||
            (qBare.isNotEmpty && wBare.contains(qBare))) {
          contains.add(w);
        }
      }
    }
    final merged = [...starts, ...contains];
    if (merged.isEmpty) {
      return pool.take(6).toList();
    }
    return merged.take(8).toList();
  }

  static String _lastWord(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.last;
  }
}
