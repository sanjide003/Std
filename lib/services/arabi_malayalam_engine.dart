import 'dart:math' as math;

class ArabiMalayalamOptions {
  final bool useArabicIndicDigits;
  final bool useArabicFa;

  const ArabiMalayalamOptions({
    this.useArabicIndicDigits = false,
    this.useArabicFa = false,
  });
}

class _VowelParts {
  final String diacritic;
  final String extension;

  const _VowelParts({
    required this.diacritic,
    required this.extension,
  });
}

class _ConsonantDef {
  final String base;
  final bool aspirated;

  const _ConsonantDef({
    required this.base,
    required this.aspirated,
  });
}

class ArabiMalayalamKeyDef {
  final String label;
  final String value;
  final String hint;
  final bool isDiacritic;

  const ArabiMalayalamKeyDef({
    required this.label,
    required this.value,
    this.hint = '',
    this.isDiacritic = false,
  });
}

class ArabiMalayalamEditResult {
  final String text;
  final int cursorOffset;

  const ArabiMalayalamEditResult({
    required this.text,
    required this.cursorOffset,
  });
}

class SuggestionItem {
  final String manglish;
  final String malayalam;
  final String arabi;
  final bool isLiveWord;

  const SuggestionItem({
    required this.manglish,
    required this.malayalam,
    required this.arabi,
    this.isLiveWord = false,
  });
}

// ============================================================================
// 1. MANGLISH -> MALAYALAM ENGINE
// ============================================================================

class ManglishEngine {
  ManglishEngine._();

  static const Map<String, String> _wordOverrides = {
    'ambalam': 'അമ്പലം',
    'sambhavam': 'സംഭവം',
    'nell': 'നെല്ല്',
    'dukkham': 'ദുഃഖം',
    'duHkham': 'ദുഃഖം',
    'duhkham': 'ദുഃഖം',
    'malayalam': 'മലയാളം',
    'arabimalayalam': 'അറബിമലയാളം',
    'keralam': 'കേരളം',
    'ente': 'എന്റെ',
    'ninte': 'നിന്റെ',
    'avante': 'അവന്റെ',
    'njangal': 'ഞങ്ങൾ',
    'ningal': 'നിങ്ങൾ',
    'koottukaar': 'കൂട്ടുകാർ',
    'kuttikal': 'കുട്ടികൾ',
    'veedu': 'വീട്',
    'naadu': 'നാട്',
    'vellam': 'വെള്ളം',
    'palli': 'പള്ളി',
    'assalamu': 'അസ്സലാമു',
    'alaikum': 'അലൈക്കും',
    'warahmathullahi': 'വറഹ്മത്തുല്ലാഹി',
    'wabarakathuhu': 'വബറകാതുഹു',
    'bismillah': 'ബിസ്മില്ലാഹ്',
    'alhamdulillah': 'അൽഹംദുലില്ലാഹ്',
    'allahu': 'അല്ലാഹു',
    'akbar': 'അക്ബർ',
    'inshallah': 'ഇൻഷാഅല്ലാഹ്',
    'mashallah': 'മാഷാഅല്ലാഹ്',
    'subhanallah': 'സുബ്ഹാനല്ലാഹ്',
    'muhammad': 'മുഹമ്മദ്',
    'quran': 'ഖുർആൻ',
    'rasool': 'റസൂൽ',
    'nabi': 'നബി',
    'masjid': 'മസ്ജിദ്',
    'madrasa': 'മദ്രസ',
    'usthad': 'ഉസ്താദ്',
    'kithab': 'കിതാബ്',
    'dua': 'ദുആ',
    'ameen': 'ആമീൻ',
    'shukran': 'ശുക്രൻ',
    'namaskaram': 'നമസ്കാരം',
    'amma': 'അമ്മ',
    'achchan': 'അച്ഛൻ',
    'nanni': 'നന്ദി',
    'ezhutham': 'എഴുതാം',
    'vaayikkam': 'വായിക്കാം',
    'khadim': 'ഖാദിം',
    'bhakthi': 'ഭക്തി',
    'phalam': 'ഫലം',
    'buddhi': 'ബുദ്ധി',
    'peru': 'പേര്',
    'sukhamaano': 'സുഖമാണോ',
    'santhosham': 'സന്തോഷം',
    'jeevitham': 'ജീവിതം',
    'pusthakam': 'പുസ്തകം',
    'vidyalayam': 'വിദ്യാലയം',
    'padikkam': 'പഠിക്കാം',
    'varoo': 'വരൂ',
    'pokam': 'പോകാം',
  };

  static const List<({String token, String ml})> _consonants = [
    (token: 'ksh', ml: 'ക്ഷ'),
    (token: 'chh', ml: 'ഛ'),
    (token: 'nth', ml: 'ന്ത'),
    (token: 'ndh', ml: 'ന്ധ'),
    (token: 'ntr', ml: 'ന്റ'),
    (token: 'kh', ml: 'ഖ'),
    (token: 'gh', ml: 'ഘ'),
    (token: 'ng', ml: 'ങ'),
    (token: 'ch', ml: 'ച'),
    (token: 'jh', ml: 'ഝ'),
    (token: 'nj', ml: 'ഞ'),
    (token: 'Th', ml: 'ഠ'),
    (token: 'Dh', ml: 'ഢ'),
    (token: 'th', ml: 'ത'),
    (token: 'dh', ml: 'ധ'),
    (token: 'ph', ml: 'ഫ'),
    (token: 'bh', ml: 'ഭ'),
    (token: 'sh', ml: 'ശ'),
    (token: 'Sh', ml: 'ഷ'),
    (token: 'zh', ml: 'ഴ'),
    (token: 'nt', ml: 'ന്റ'),
    (token: 'tt', ml: 'റ്റ'),
    (token: 'rr', ml: 'റ്റ'),
    (token: 'k', ml: 'ക'),
    (token: 'g', ml: 'ഗ'),
    (token: 'c', ml: 'ച'),
    (token: 'j', ml: 'ജ'),
    (token: 'T', ml: 'ട'),
    (token: 'D', ml: 'ഡ'),
    (token: 'N', ml: 'ണ'),
    (token: 't', ml: 'ത'),
    (token: 'd', ml: 'ദ'),
    (token: 'n', ml: 'ന'),
    (token: 'p', ml: 'പ'),
    (token: 'f', ml: 'ഫ'),
    (token: 'b', ml: 'ബ'),
    (token: 'm', ml: 'മ'),
    (token: 'y', ml: 'യ'),
    (token: 'r', ml: 'ര'),
    (token: 'l', ml: 'ല'),
    (token: 'v', ml: 'വ'),
    (token: 'w', ml: 'വ'),
    (token: 'S', ml: 'ഷ'),
    (token: 's', ml: 'സ'),
    (token: 'h', ml: 'ഹ'),
    (token: 'L', ml: 'ള'),
    (token: 'R', ml: 'റ'),
    (token: 'z', ml: 'ഴ'),
    (token: 'x', ml: 'ക്ഷ'),
  ];

  static const List<({String token, String indep, String dep})> _vowels = [
    (token: 'aa', indep: 'ആ', dep: 'ാ'),
    (token: 'A', indep: 'ആ', dep: 'ാ'),
    (token: 'ee', indep: 'ഈ', dep: 'ീ'),
    (token: 'ii', indep: 'ഈ', dep: 'ീ'),
    (token: 'I', indep: 'ഈ', dep: 'ീ'),
    (token: 'oo', indep: 'ഊ', dep: 'ൂ'),
    (token: 'uu', indep: 'ഊ', dep: 'ൂ'),
    (token: 'U', indep: 'ഊ', dep: 'ൂ'),
    (token: 'ai', indep: 'ഐ', dep: 'ൈ'),
    (token: 'au', indep: 'ഔ', dep: 'ൗ'),
    (token: 'ou', indep: 'ഔ', dep: 'ൗ'),
    (token: 'ae', indep: 'ഏ', dep: 'േ'),
    (token: 'E', indep: 'ഏ', dep: 'േ'),
    (token: 'O', indep: 'ഓ', dep: 'ോ'),
    (token: 'a', indep: 'അ', dep: ''),
    (token: 'i', indep: 'ഇ', dep: 'ി'),
    (token: 'u', indep: 'ഉ', dep: 'ു'),
    (token: 'e', indep: 'എ', dep: 'െ'),
    (token: 'o', indep: 'ഒ', dep: 'ൊ'),
  ];

  static const Map<String, String> _finalChillus = {
    'ന': 'ൻ',
    'ണ': 'ൺ',
    'ര': 'ർ',
    'ല': 'ൽ',
    'ള': 'ൾ',
    'മ': 'ം',
  };

  static const Set<String> _asciiVowelChars = {
    'a', 'e', 'i', 'o', 'u', 'A', 'E', 'I', 'O', 'U',
  };

  static const Set<String> _labialFollows = {'p', 'b', 'f', 'm'};

  static final RegExp _asciiRunRegex = RegExp(r'[a-zA-Z]+');

  static String toMalayalam(String input) {
    if (input.isEmpty) return '';
    return input.replaceAllMapped(_asciiRunRegex, (m) {
      return _convertWord(m.group(0)!);
    });
  }

  static ({String token, String indep, String dep})? _matchVowel(
    String word,
    int index,
  ) {
    for (final v in _vowels) {
      if (word.startsWith(v.token, index)) return v;
    }
    final lower = word.toLowerCase();
    for (final v in _vowels) {
      if (v.token == v.token.toLowerCase() && lower.startsWith(v.token, index)) {
        return v;
      }
    }
    return null;
  }

  static ({String token, String ml})? _matchConsonant(
    String word,
    int index,
  ) {
    for (final c in _consonants) {
      if (word.startsWith(c.token, index)) return c;
    }
    final lower = word.toLowerCase();
    for (final c in _consonants) {
      if (c.token == c.token.toLowerCase() && lower.startsWith(c.token, index)) {
        return c;
      }
    }
    return null;
  }

  static String _convertWord(String word) {
    final exactOverride = _wordOverrides[word];
    if (exactOverride != null) return exactOverride;
    final lowerOverride = _wordOverrides[word.toLowerCase()];
    if (lowerOverride != null) return lowerOverride;

    final out = StringBuffer();
    int i = 0;

    while (i < word.length) {
      if (word[i] == 'H') {
        out.write('\u0D03'); // ഃ
        i++;
        continue;
      }

      final v = _matchVowel(word, i);
      if (v != null) {
        out.write(v.indep);
        i += v.token.length;
        continue;
      }

      if (i + 1 < word.length &&
          word[i] == word[i + 1] &&
          !_asciiVowelChars.contains(word[i]) &&
          word[i].toLowerCase() != 't' &&
          word[i].toLowerCase() != 'r') {
        final single = _matchConsonant(word, i);
        if (single != null && single.token.length == 1) {
          int nextIdx = i + 2;
          final fv = _matchVowel(word, nextIdx);
          out.write('${single.ml}\u0D4D${single.ml}');
          if (fv != null) {
            out.write(fv.dep);
            nextIdx += fv.token.length;
          } else if (nextIdx >= word.length) {
            out.write('\u0D41\u0D4D'); // ു്
          } else {
            out.write('\u0D4D');
          }
          i = nextIdx;
          continue;
        }
      }

      final c = _matchConsonant(word, i);
      if (c != null) {
        final nextIdx = i + c.token.length;
        final fv = _matchVowel(word, nextIdx);
        if (fv != null) {
          out.write('${c.ml}${fv.dep}');
          i = nextIdx + fv.token.length;
          continue;
        }

        if (nextIdx >= word.length) {
          final chillu = _finalChillus[c.ml];
          out.write(chillu ?? '${c.ml}\u0D4D');
          i = nextIdx;
          continue;
        }

        if (c.ml == 'മ' && _labialFollows.contains(word[nextIdx].toLowerCase())) {
          out.write('ം');
          i = nextIdx;
          continue;
        }

        out.write('${c.ml}\u0D4D');
        i = nextIdx;
        continue;
      }

      out.write(word[i]);
      i++;
    }

    return out.toString();
  }
}

// ============================================================================
// 2. MALAYALAM -> ARABI-MALAYALAM ENGINE
// ============================================================================

class ArabiMalayalamEngine {
  ArabiMalayalamEngine._();

  static const String fatha = '\u064E';
  static const String kasra = '\u0650';
  static const String damma = '\u064F';
  static const String shortE = '\u065A';
  static const String shortO = '\u065B';
  static const String sukun = '\u0652';
  static const String shadda = '\u0651';

  static const String alif = '\u0627';
  static const String alifMadda = '\u0622';
  static const String yeh = '\u064A';
  static const String waw = '\u0648';
  static const String doachashmeeHe = '\u06BE';

  static const Set<String> aspiratedBases = {
    '\u06A9', // ک
    '\u06AF', // گ
    '\u0686', // چ
    '\u062C', // ج
    '\u068A', // ڊ
    '\u0697', // ڗ
    '\u062A', // ت
    '\u062F', // د
    '\u067E', // پ
    '\u0628', // ب
  };

  static const Map<String, String> _islamicWordOverrides = {
    'അസ്സലാമു': 'السَّلَامُ',
    'അലൈക്കും': 'عَلَيْكُمْ',
    'വറഹ്മത്തുല്ലാഹി': 'وَرَحْمَةُ اللّٰهِ',
    'വബറകാതുഹു': 'وَبَرَكَاتُهُ',
    'ബിസ്മില്ലാഹ്': 'بِسْمِ اللّٰهِ',
    'ബിസ്മില്ലാഹി': 'بِسْمِ اللّٰهِ',
    'അൽഹംദുലില്ലാഹ്': 'الْحَمْدُ لِلّٰهِ',
    'അൽഹംദുലില്ലാഹി': 'الْحَمْدُ لِلّٰهِ',
    'അല്ലാഹു': 'اللّٰهُ',
    'അക്ബർ': 'أَكْبَر',
    'ഇൻഷാഅല്ലാഹ്': 'إِنْ شَاءَ اللّٰهُ',
    'മാഷാഅല്ലാഹ്': 'مَا شَاءَ اللّٰهِ',
    'സുബ്ഹാനല്ലാഹ്': 'سُبْحَانَ اللّٰهِ',
    'അസ്തഗ്ഫിറുല്ലാഹ്': 'أَسْتَغْفِرُ اللّٰهَ',
    'ജസാക്കല്ലാഹു': 'جَزَاكَ اللّٰهُ',
    'മുഹമ്മദ്': 'مُحَمَّد',
    'ഖുർആൻ': 'الْقُرْآن',
    'റസൂൽ': 'رَسُول',
    'നബി': 'نَبِيّ',
    'മസ്ജിദ്': 'مَسْجِد',
    'മദ്രസ': 'مَدْرَسَة',
    'ഉസ്താദ്': 'أُسْتَاذ',
    'കിതാബ്': 'كِتَاب',
    'ദുആ': 'دُعَاء',
    'ആമീൻ': 'آمِين',
    'ശുക്രൻ': 'شُكْرًا',
    'ഫാത്തിമ': 'فَاطِمَة',
    'സലാം': 'سَلَام',
    'റഹ്മത്ത്': 'رَحْمَة',
    'ബറക്കത്ത്': 'بَرَكَة',
    'ഈമാൻ': 'إِيمَان',
    'ഇസ്ലാം': 'إِسْلَام',
    'ഹദീസ്': 'حَدِيث',
    'തജ്വീദ്': 'تَجْوِيد',
    'റമദാൻ': 'رَمَضَان',
    'റമളാൻ': 'رَمَضَان',
    'ജുമുഅ': 'جُمُعَة',
    'ഖൈർ': 'خَيْر',
  };

  static const Map<String, String> _independentVowels = {
    '\u0D05': '\u0627\u064E', // അ -> اَ
    '\u0D06': '\u0622', // ആ -> آ
    '\u0D07': '\u0627\u0650', // ഇ -> اِ
    '\u0D08': '\u0627\u0650\u064A', // ഈ -> اِي (no sukun)
    '\u0D09': '\u0627\u064F', // ഉ -> اُ
    '\u0D0A': '\u0627\u064F\u0648', // ഊ -> اُو (no sukun)
    '\u0D0B': '\u0694\u0652', // ഋ -> ڔْ
    '\u0D60': '\u0694\u0652', // ൠ -> ڔْ
    '\u0D0C': '\u0644\u0652', // ഌ -> لْ
    '\u0D61': '\u0644\u0652', // ൡ -> لْ
    '\u0D0E': '\u0627\u065A', // എ -> اٚ
    '\u0D0F': '\u0627\u065A\u064A', // ഏ -> اٚي (no sukun)
    '\u0D10': '\u0627\u064E\u064A\u0652', // ഐ -> اَيْ (diphthong keeps sukun)
    '\u0D12': '\u0627\u065B', // ഒ -> اٛ
    '\u0D13': '\u0627\u065B\u0648', // ഓ -> اٛو (no sukun)
    '\u0D14': '\u0627\u064E\u0648\u0652', // ഔ -> اَوْ (diphthong keeps sukun)
  };

  static const _VowelParts _inherentVowel = _VowelParts(
    diacritic: '\u064E',
    extension: '',
  );

  static const _VowelParts _viramaVowel = _VowelParts(
    diacritic: '\u0652',
    extension: '',
  );

  static const _VowelParts _samvruthokaramVowel = _VowelParts(
    diacritic: '\u064F',
    extension: '',
  );

  static const Map<String, _VowelParts> _dependentVowels = {
    '\u0D3E': _VowelParts(diacritic: '\u064E', extension: '\u0627'), // ാ
    '\u0D3F': _VowelParts(diacritic: '\u0650', extension: ''), // ി
    '\u0D40': _VowelParts(diacritic: '\u0650', extension: '\u064A'), // ീ (no sukun)
    '\u0D41': _VowelParts(diacritic: '\u064F', extension: ''), // ു
    '\u0D42': _VowelParts(diacritic: '\u064F', extension: '\u0648'), // ൂ (no sukun)
    '\u0D43': _VowelParts(diacritic: '\u0652', extension: '\u0694\u0652'), // ൃ
    '\u0D44': _VowelParts(diacritic: '\u0652', extension: '\u0694\u0652'), // ൄ
    '\u0D46': _VowelParts(diacritic: '\u065A', extension: ''), // െ
    '\u0D47': _VowelParts(diacritic: '\u065A', extension: '\u064A'), // േ (no sukun)
    '\u0D48': _VowelParts(diacritic: '\u064E', extension: '\u064A\u0652'), // ൈ
    '\u0D4A': _VowelParts(diacritic: '\u065B', extension: ''), // ൊ
    '\u0D4B': _VowelParts(diacritic: '\u065B', extension: '\u0648'), // ോ (no sukun)
    '\u0D57': _VowelParts(diacritic: '\u064E', extension: '\u0648\u0652'), // ൗ
    '\u0D4C': _VowelParts(diacritic: '\u064E', extension: '\u0648\u0652'), // ൌ
    '\u0D4D': _viramaVowel, // ്
  };

  static const Map<String, _ConsonantDef> _consonants = {
    '\u0D15': _ConsonantDef(base: '\u06A9', aspirated: false), // ക
    '\u0D16': _ConsonantDef(base: '\u06A9', aspirated: true), // ഖ
    '\u0D17': _ConsonantDef(base: '\u06AF', aspirated: false), // ഗ
    '\u0D18': _ConsonantDef(base: '\u06AF', aspirated: true), // ഘ
    '\u0D19': _ConsonantDef(base: '\u063A', aspirated: false), // ങ
    '\u0D1A': _ConsonantDef(base: '\u0686', aspirated: false), // ച
    '\u0D1B': _ConsonantDef(base: '\u0686', aspirated: true), // ഛ
    '\u0D1C': _ConsonantDef(base: '\u062C', aspirated: false), // ജ
    '\u0D1D': _ConsonantDef(base: '\u062C', aspirated: true), // ഝ
    '\u0D1E': _ConsonantDef(base: '\u06BF', aspirated: false), // ഞ
    '\u0D1F': _ConsonantDef(base: '\u068A', aspirated: false), // ട
    '\u0D20': _ConsonantDef(base: '\u068A', aspirated: true), // ഠ
    '\u0D21': _ConsonantDef(base: '\u0697', aspirated: false), // ഡ
    '\u0D22': _ConsonantDef(base: '\u0697', aspirated: true), // ഢ
    '\u0D23': _ConsonantDef(base: '\u06B9', aspirated: false), // ണ
    '\u0D24': _ConsonantDef(base: '\u062A', aspirated: false), // ത
    '\u0D25': _ConsonantDef(base: '\u062A', aspirated: true), // ഥ
    '\u0D26': _ConsonantDef(base: '\u062F', aspirated: false), // ദ
    '\u0D27': _ConsonantDef(base: '\u062F', aspirated: true), // ധ
    '\u0D28': _ConsonantDef(base: '\u0646', aspirated: false), // ന
    '\u0D2A': _ConsonantDef(base: '\u067E', aspirated: false), // പ
    '\u0D2B': _ConsonantDef(base: '\u067E', aspirated: true), // ഫ
    '\u0D2C': _ConsonantDef(base: '\u0628', aspirated: false), // ബ
    '\u0D2D': _ConsonantDef(base: '\u0628', aspirated: true), // ഭ
    '\u0D2E': _ConsonantDef(base: '\u0645', aspirated: false), // മ
    '\u0D2F': _ConsonantDef(base: '\u064A', aspirated: false), // യ
    '\u0D30': _ConsonantDef(base: '\u0694', aspirated: false), // ര
    '\u0D32': _ConsonantDef(base: '\u0644', aspirated: false), // ല
    '\u0D35': _ConsonantDef(base: '\u0648', aspirated: false), // വ
    '\u0D36': _ConsonantDef(base: '\u0634', aspirated: false), // ശ
    '\u0D37': _ConsonantDef(base: '\u06FA', aspirated: false), // ഷ
    '\u0D38': _ConsonantDef(base: '\u0633', aspirated: false), // സ
    '\u0D39': _ConsonantDef(base: '\u0647', aspirated: false), // ഹ
    '\u0D33': _ConsonantDef(base: '\u0636', aspirated: false), // ള
    '\u0D34': _ConsonantDef(base: '\u0698', aspirated: false), // ഴ
    '\u0D31': _ConsonantDef(base: '\u0631', aspirated: false), // റ
  };

  static const Map<String, String> _chillus = {
    '\u0D7A': '\u06B9\u0652', // ൺ -> ڹْ
    '\u0D7B': '\u0646\u0652', // ൻ -> نْ
    '\u0D7C': '\u0694\u0652', // ർ -> ڔْ
    '\u0D7D': '\u0644\u0652', // ൽ -> لْ
    '\u0D7E': '\u0636\u0652', // ൾ -> ضْ
    '\u0D7F': '\u06A9\u0652', // ൿ -> کْ
  };

  static const Map<String, String> _anusvaraVisarga = {
    '\u0D02': '\u0645\u0652', // ം -> مْ
    '\u0D03': '\u0647\u0652', // ഃ -> هْ
  };

  static const List<String> arabicIndicDigits = [
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
  ];

  // ============================================================================
  // 7-ROW (10 KEYS/ROW) + ?123 KEYBOARD LAYOUT WITH MALAYALAM PHONETIC LABELS
  // ============================================================================

  static const List<List<ArabiMalayalamKeyDef>> studioKeyboardRows = [
    [
      ArabiMalayalamKeyDef(label: 'ـَ', value: '\u064E', hint: 'അ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـِ', value: '\u0650', hint: 'ഇ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـُ', value: '\u064F', hint: 'ഉ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٚ', value: '\u065A', hint: 'എ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٛ', value: '\u065B', hint: 'ഒ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـْ', value: '\u0652', hint: '്', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـّ', value: '\u0651', hint: 'ഇരട്ട', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ا', value: 'ا', hint: 'ആ'),
      ArabiMalayalamKeyDef(label: 'آ', value: 'آ', hint: 'ആാ'),
      ArabiMalayalamKeyDef(label: 'ء', value: 'ء', hint: 'അ്'),
    ],
    [
      ArabiMalayalamKeyDef(label: 'ـً', value: '\u064B', hint: 'അൻ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٍ', value: '\u064D', hint: 'ഇൻ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٌ', value: '\u064C', hint: 'ഉൻ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٰ', value: '\u0670', hint: 'ആ', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'ـٓ', value: '\u0653', hint: 'മദ്ദ്', isDiacritic: true),
      ArabiMalayalamKeyDef(label: 'أ', value: 'أ', hint: 'അ'),
      ArabiMalayalamKeyDef(label: 'إ', value: 'إ', hint: 'ഇ'),
      ArabiMalayalamKeyDef(label: 'ؤ', value: 'ؤ', hint: 'ഉ'),
      ArabiMalayalamKeyDef(label: 'ئ', value: 'ئ', hint: 'ഇ'),
      ArabiMalayalamKeyDef(label: 'ى', value: 'ى', hint: 'ആ'),
    ],
    [
      ArabiMalayalamKeyDef(label: 'ک', value: 'ک', hint: 'ക'),
      ArabiMalayalamKeyDef(label: 'کھ', value: 'کھ', hint: 'ഖ'),
      ArabiMalayalamKeyDef(label: 'گ', value: 'گ', hint: 'ഗ'),
      ArabiMalayalamKeyDef(label: 'گھ', value: 'گھ', hint: 'ഘ'),
      ArabiMalayalamKeyDef(label: 'غ', value: 'غ', hint: 'ങ'),
      ArabiMalayalamKeyDef(label: 'چ', value: 'چ', hint: 'ച'),
      ArabiMalayalamKeyDef(label: 'چھ', value: 'چھ', hint: 'ഛ'),
      ArabiMalayalamKeyDef(label: 'ج', value: 'ج', hint: 'ജ'),
      ArabiMalayalamKeyDef(label: 'جھ', value: 'جھ', hint: 'ഝ'),
      ArabiMalayalamKeyDef(label: 'ڿ', value: 'ڿ', hint: 'ഞ'),
    ],
    [
      ArabiMalayalamKeyDef(label: 'ڊ', value: 'ڊ', hint: 'ട'),
      ArabiMalayalamKeyDef(label: 'ڊھ', value: 'ڊھ', hint: 'ഠ'),
      ArabiMalayalamKeyDef(label: 'ڗ', value: 'ڗ', hint: 'ഡ'),
      ArabiMalayalamKeyDef(label: 'ڗھ', value: 'ڗھ', hint: 'ഢ'),
      ArabiMalayalamKeyDef(label: 'ڹ', value: 'ڹ', hint: 'ണ'),
      ArabiMalayalamKeyDef(label: 'ت', value: 'ت', hint: 'ത'),
      ArabiMalayalamKeyDef(label: 'تھ', value: 'تھ', hint: 'ഥ'),
      ArabiMalayalamKeyDef(label: 'د', value: 'د', hint: 'ദ'),
      ArabiMalayalamKeyDef(label: 'دھ', value: 'دھ', hint: 'ധ'),
      ArabiMalayalamKeyDef(label: 'ن', value: 'ن', hint: 'ന'),
    ],
    [
      ArabiMalayalamKeyDef(label: 'پ', value: 'پ', hint: 'പ'),
      ArabiMalayalamKeyDef(label: 'پھ', value: 'پھ', hint: 'ഫ'),
      ArabiMalayalamKeyDef(label: 'ب', value: 'ب', hint: 'ബ'),
      ArabiMalayalamKeyDef(label: 'بھ', value: 'بھ', hint: 'ഭ'),
      ArabiMalayalamKeyDef(label: 'م', value: 'م', hint: 'മ'),
      ArabiMalayalamKeyDef(label: 'ي', value: 'ي', hint: 'യ'),
      ArabiMalayalamKeyDef(label: 'ڔ', value: 'ڔ', hint: 'ര'),
      ArabiMalayalamKeyDef(label: 'ل', value: 'ل', hint: 'ല'),
      ArabiMalayalamKeyDef(label: 'و', value: 'و', hint: 'വ'),
      ArabiMalayalamKeyDef(label: 'ه', value: 'ه', hint: 'ഹ'),
    ],
    [
      ArabiMalayalamKeyDef(label: 'ش', value: 'ش', hint: 'ശ'),
      ArabiMalayalamKeyDef(label: 'ۺ', value: 'ۺ', hint: 'ഷ'),
      ArabiMalayalamKeyDef(label: 'س', value: 'س', hint: 'സ'),
      ArabiMalayalamKeyDef(label: 'ض', value: 'ض', hint: 'ള'),
      ArabiMalayalamKeyDef(label: 'ژ', value: 'ژ', hint: 'ഴ'),
      ArabiMalayalamKeyDef(label: 'ر', value: 'ر', hint: 'റ'),
      ArabiMalayalamKeyDef(label: 'ع', value: 'ع', hint: 'ഐൻ'),
      ArabiMalayalamKeyDef(label: 'ف', value: 'ف', hint: 'ഫ'),
      ArabiMalayalamKeyDef(label: 'ق', value: 'ق', hint: 'ഖ്'),
      ArabiMalayalamKeyDef(label: 'ث', value: 'ث', hint: 'ഥ്'),
    ],
    [
      ArabiMalayalamKeyDef(label: 'ح', value: 'ح', hint: 'ഹ്'),
      ArabiMalayalamKeyDef(label: 'خ', value: 'خ', hint: 'ഖ്'),
      ArabiMalayalamKeyDef(label: 'ذ', value: 'ذ', hint: 'ദ്'),
      ArabiMalayalamKeyDef(label: 'ز', value: 'ز', hint: 'സ്'),
      ArabiMalayalamKeyDef(label: 'ص', value: 'ص', hint: 'സ്വ'),
      ArabiMalayalamKeyDef(label: 'ط', value: 'ط', hint: 'ത്വ'),
      ArabiMalayalamKeyDef(label: 'ظ', value: 'ظ', hint: 'ഴ്വ'),
      ArabiMalayalamKeyDef(label: 'ك', value: 'ك', hint: 'ക'),
      ArabiMalayalamKeyDef(label: 'ة', value: 'ة', hint: 'ത'),
      ArabiMalayalamKeyDef(label: 'لا', value: 'لا', hint: 'ലാ'),
    ],
  ];

  static const List<List<ArabiMalayalamKeyDef>> numericSymbolRows = [
    [
      ArabiMalayalamKeyDef(label: '١', value: '١', hint: '1'),
      ArabiMalayalamKeyDef(label: '٢', value: '٢', hint: '2'),
      ArabiMalayalamKeyDef(label: '٣', value: '٣', hint: '3'),
      ArabiMalayalamKeyDef(label: '٤', value: '٤', hint: '4'),
      ArabiMalayalamKeyDef(label: '٥', value: '٥', hint: '5'),
      ArabiMalayalamKeyDef(label: '٦', value: '٦', hint: '6'),
      ArabiMalayalamKeyDef(label: '٧', value: '٧', hint: '7'),
      ArabiMalayalamKeyDef(label: '٨', value: '٨', hint: '8'),
      ArabiMalayalamKeyDef(label: '٩', value: '٩', hint: '9'),
      ArabiMalayalamKeyDef(label: '٠', value: '٠', hint: '0'),
    ],
    [
      ArabiMalayalamKeyDef(label: '1', value: '1', hint: 'ഒന്ന്'),
      ArabiMalayalamKeyDef(label: '2', value: '2', hint: 'രണ്ട്'),
      ArabiMalayalamKeyDef(label: '3', value: '3', hint: 'മൂന്ന്'),
      ArabiMalayalamKeyDef(label: '4', value: '4', hint: 'നാല്'),
      ArabiMalayalamKeyDef(label: '5', value: '5', hint: 'അഞ്ച്'),
      ArabiMalayalamKeyDef(label: '6', value: '6', hint: 'ആറ്'),
      ArabiMalayalamKeyDef(label: '7', value: '7', hint: 'ഏഴ്'),
      ArabiMalayalamKeyDef(label: '8', value: '8', hint: 'എട്ട്'),
      ArabiMalayalamKeyDef(label: '9', value: '9', hint: 'ഒൻപത്'),
      ArabiMalayalamKeyDef(label: '0', value: '0', hint: 'പൂജ്യം'),
    ],
    [
      ArabiMalayalamKeyDef(label: '،', value: '،', hint: 'കോമ'),
      ArabiMalayalamKeyDef(label: '؟', value: '؟', hint: 'ചോദ്യം'),
      ArabiMalayalamKeyDef(label: '؛', value: '؛', hint: 'സെമി'),
      ArabiMalayalamKeyDef(label: '!', value: '!', hint: 'ആശ്ച.'),
      ArabiMalayalamKeyDef(label: ':', value: ':', hint: 'കോളൻ'),
      ArabiMalayalamKeyDef(label: '(', value: '(', hint: 'തുറ'),
      ArabiMalayalamKeyDef(label: ')', value: ')', hint: 'അട'),
      ArabiMalayalamKeyDef(label: '[', value: '[', hint: 'ബ്രാ.'),
      ArabiMalayalamKeyDef(label: ']', value: ']', hint: 'ബ്രാ.'),
      ArabiMalayalamKeyDef(label: '/', value: '/', hint: 'സ്ലാഷ്'),
    ],
    [
      ArabiMalayalamKeyDef(label: '.', value: '.', hint: 'കുത്ത്'),
      ArabiMalayalamKeyDef(label: ',', value: ',', hint: 'കോമ'),
      ArabiMalayalamKeyDef(label: '-', value: '-', hint: 'വര'),
      ArabiMalayalamKeyDef(label: '+', value: '+', hint: 'പ്ലസ്'),
      ArabiMalayalamKeyDef(label: '=', value: '=', hint: 'സമം'),
      ArabiMalayalamKeyDef(label: '@', value: '@', hint: 'അറ്റ്'),
      ArabiMalayalamKeyDef(label: '#', value: '#', hint: 'ഹാഷ്'),
      ArabiMalayalamKeyDef(label: '%', value: '%', hint: 'ശത.'),
      ArabiMalayalamKeyDef(label: '"', value: '"', hint: 'ഉദ്ധ.'),
      ArabiMalayalamKeyDef(label: "'", value: "'", hint: 'അപോ.'),
    ],
  ];

  // Legacy Whiteboard-compatible constants (preserved for WhiteboardHarakatKeypad)
  static const List<ArabiMalayalamKeyDef> layer1DiacriticBar = [
    ArabiMalayalamKeyDef(label: 'ـَ', value: '\u064E', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـِ', value: '\u0650', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـُ', value: '\u064F', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـٚ', value: '\u065A', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـٛ', value: '\u065B', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـْ', value: '\u0652', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـّ', value: '\u0651', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ا', value: 'ا'),
    ArabiMalayalamKeyDef(label: 'آ', value: 'آ'),
    ArabiMalayalamKeyDef(label: 'ي', value: 'ي'),
    ArabiMalayalamKeyDef(label: 'و', value: 'و'),
    ArabiMalayalamKeyDef(label: 'ء', value: 'ء'),
  ];

  static const List<List<String>> layer1ConsonantRows = [
    ['ک', 'کھ', 'گ', 'گھ', 'غ'],
    ['چ', 'چھ', 'ج', 'جھ', 'ڿ'],
    ['ڊ', 'ڊھ', 'ڗ', 'ڗھ', 'ڹ'],
    ['ت', 'تھ', 'د', 'دھ', 'ن'],
    ['پ', 'پھ', 'ب', 'بھ', 'م'],
    ['ي', 'ڔ', 'ل', 'و', 'ش'],
    ['ۺ', 'س', 'ه', 'ض', 'ژ', 'ر'],
  ];

  static const List<String> layer2ArabicLetters = [
    'ث', 'ح', 'خ', 'ذ', 'ز', 'ص', 'ط', 'ظ', 'ع', 'ف', 'ق', 'ة', 'ى', 'ك',
    'أ', 'إ', 'ؤ', 'ئ', 'لا',
  ];

  static const List<ArabiMalayalamKeyDef> layer2TanweenAndMarks = [
    ArabiMalayalamKeyDef(label: 'ـً', value: '\u064B', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـٍ', value: '\u064D', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـٌ', value: '\u064C', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـٰ', value: '\u0670', isDiacritic: true),
    ArabiMalayalamKeyDef(label: 'ـٓ', value: '\u0653', isDiacritic: true),
  ];

  static String _emitConsonant(
    String base,
    bool aspirated,
    bool shaddaMark,
    _VowelParts vowelObj,
  ) {
    final buf = StringBuffer()..write(base);
    if (shaddaMark) buf.write(shadda);
    buf.write(vowelObj.diacritic);
    if (aspirated) buf.write(doachashmeeHe);
    buf.write(vowelObj.extension);
    return buf.toString();
  }

  static String _normalizeInput(String input) {
    return input
        .replaceAll('\u0D23\u0D4D\u200D', '\u0D7A')
        .replaceAll('\u0D28\u0D4D\u200D', '\u0D7B')
        .replaceAll('\u0D30\u0D4D\u200D', '\u0D7C')
        .replaceAll('\u0D32\u0D4D\u200D', '\u0D7D')
        .replaceAll('\u0D33\u0D4D\u200D', '\u0D7E')
        .replaceAll('\u0D15\u0D4D\u200D', '\u0D7F')
        .replaceAll('\u200D', '')
        .replaceAll('\u200C', '')
        .replaceAll('\u0D46\u0D3E', '\u0D4A')
        .replaceAll('\u0D47\u0D3E', '\u0D4B')
        .replaceAll('\u0D46\u0D57', '\u0D4C');
  }

  static ({_VowelParts vowel, int nextIndex}) _consumeFollowingVowel(
    List<String> chars,
    int idxAfterConsonant,
  ) {
    if (idxAfterConsonant < chars.length) {
      if (chars[idxAfterConsonant] == '\u0D41' &&
          idxAfterConsonant + 1 < chars.length &&
          chars[idxAfterConsonant + 1] == '\u0D4D') {
        return (vowel: _samvruthokaramVowel, nextIndex: idxAfterConsonant + 2);
      }
      final v = _dependentVowels[chars[idxAfterConsonant]];
      if (v != null) {
        return (vowel: v, nextIndex: idxAfterConsonant + 1);
      }
    }
    return (vowel: _inherentVowel, nextIndex: idxAfterConsonant);
  }

  static _ConsonantDef? _getConsonantDef(
    String? ch,
    bool useFa,
  ) {
    if (ch == null) return null;
    if (ch == '\u0D2B' && useFa) {
      return const _ConsonantDef(base: '\u0641', aspirated: false);
    }
    return _consonants[ch];
  }

  static final RegExp _malayalamRunRegex =
      RegExp(r'[\u0D00-\u0D7F\u200C\u200D]+');

  static String malayalamToArabi(
    String rawInput, {
    bool useFa = false,
    bool arabicDigits = true,
  }) {
    if (rawInput.isEmpty) return '';

    final StringBuffer out = StringBuffer();
    int pos = 0;

    for (final match in _malayalamRunRegex.allMatches(rawInput)) {
      if (match.start > pos) {
        out.write(
          _convertNonMalayalamSegment(
            rawInput.substring(pos, match.start),
            arabicDigits: arabicDigits,
          ),
        );
      }
      final run = match.group(0)!;
      final normalizedRun = _normalizeInput(run);
      final directIslamic = _islamicWordOverrides[normalizedRun];
      if (directIslamic != null) {
        out.write(directIslamic);
      } else {
        out.write(
          _convertMalayalamRun(
            normalizedRun,
            useFa: useFa,
            arabicDigits: arabicDigits,
          ),
        );
      }
      pos = match.end;
    }

    if (pos < rawInput.length) {
      out.write(
        _convertNonMalayalamSegment(
          rawInput.substring(pos),
          arabicDigits: arabicDigits,
        ),
      );
    }

    return out.toString();
  }

  static String transliterate(
    String rawInput, {
    ArabiMalayalamOptions options = const ArabiMalayalamOptions(),
  }) {
    return malayalamToArabi(
      rawInput,
      useFa: options.useArabicFa,
      arabicDigits: options.useArabicIndicDigits,
    );
  }

  static String _convertNonMalayalamSegment(
    String seg, {
    required bool arabicDigits,
  }) {
    final out = StringBuffer();
    for (final rune in seg.runes) {
      if (rune == 0x2C) {
        out.write('\u060C');
      } else if (rune == 0x3F) {
        out.write('\u061F');
      } else if (rune == 0x3B) {
        out.write('\u061B');
      } else if (rune >= 0x30 && rune <= 0x39) {
        final d = rune - 0x30;
        out.write(arabicDigits ? arabicIndicDigits[d] : '$d');
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  static String _convertMalayalamRun(
    String normalized, {
    required bool useFa,
    required bool arabicDigits,
  }) {
    final chars = normalized.runes.map(String.fromCharCode).toList();
    final out = StringBuffer();
    int i = 0;

    while (i < chars.length) {
      final ch = chars[i];
      final next1 = i + 1 < chars.length ? chars[i + 1] : null;
      final next2 = i + 2 < chars.length ? chars[i + 2] : null;

      if (ch == '\u0D31' && next1 == '\u0D4D' && next2 == '\u0D31') {
        final res = _consumeFollowingVowel(chars, i + 3);
        out.write(_emitConsonant('\u0694', false, true, res.vowel));
        i = res.nextIndex;
        continue;
      }

      if ((ch == '\u0D28' || ch == '\u0D7B') &&
          next1 == '\u0D4D' &&
          next2 == '\u0D31') {
        final res = _consumeFollowingVowel(chars, i + 3);
        out.write('\u0646\u0652');
        out.write(_emitConsonant('\u0694', false, false, res.vowel));
        i = res.nextIndex;
        continue;
      }

      if (ch == '\u0D15' && next1 == '\u0D4D' && next2 == '\u0D37') {
        final res = _consumeFollowingVowel(chars, i + 3);
        out.write('\u06A9\u0652');
        out.write(_emitConsonant('\u06FA', false, false, res.vowel));
        i = res.nextIndex;
        continue;
      }

      final c1 = _getConsonantDef(ch, useFa);
      if (c1 != null) {
        if (next1 == '\u0D4D' && next2 != null) {
          final c2 = _getConsonantDef(next2, useFa);
          if (c2 != null && !c1.aspirated && c1.base == c2.base) {
            final res = _consumeFollowingVowel(chars, i + 3);
            out.write(_emitConsonant(c2.base, c2.aspirated, true, res.vowel));
            i = res.nextIndex;
            continue;
          }
        }

        final res = _consumeFollowingVowel(chars, i + 1);
        out.write(_emitConsonant(c1.base, c1.aspirated, false, res.vowel));
        i = res.nextIndex;
        continue;
      }

      final ind = _independentVowels[ch];
      if (ind != null) {
        out.write(ind);
        i++;
        continue;
      }
      final av = _anusvaraVisarga[ch];
      if (av != null) {
        out.write(av);
        i++;
        continue;
      }
      final chillu = _chillus[ch];
      if (chillu != null) {
        out.write(chillu);
        i++;
        continue;
      }

      final code = ch.runes.first;
      if (code >= 0x0D66 && code <= 0x0D6F) {
        final d = code - 0x0D66;
        out.write(arabicDigits ? arabicIndicDigits[d] : '$d');
        i++;
        continue;
      }

      out.write(ch);
      i++;
    }

    return out.toString();
  }

  static bool isCombiningMarkCode(int code) {
    return (code >= 0x0610 && code <= 0x061A) ||
        (code >= 0x064B && code <= 0x065F) ||
        code == 0x0670 ||
        (code >= 0x06D6 && code <= 0x06ED) ||
        (code >= 0x08D3 && code <= 0x08FF);
  }

  static bool isCombiningString(String value) {
    if (value.isEmpty) return false;
    return value.runes.every(isCombiningMarkCode);
  }

  static bool _isArabicBase(int code) {
    return (code >= 0x0620 && code <= 0x064A) ||
        (code >= 0x066E && code <= 0x06D5 && code != 0x0670) ||
        (code >= 0x06EE && code <= 0x06FF) ||
        (code >= 0x0750 && code <= 0x077F) ||
        (code >= 0x08A0 && code <= 0x08CF);
  }

  static String _mergeDiacriticIntoMarks(String existingMarks, String mark) {
    final existing = existingMarks.runes.map(String.fromCharCode).toList();
    final hasShadda = existing.contains(shadda);
    final nonShadda = existing.where((m) => m != shadda).toList();

    if (mark == shadda) {
      return '${hasShadda ? '' : shadda}${nonShadda.join()}';
    }
    if (nonShadda.length == 1 && nonShadda.first == mark) {
      return hasShadda ? shadda : '';
    }
    return '${hasShadda ? shadda : ''}$mark';
  }

  static ArabiMalayalamEditResult smartInsert(
    String current,
    int start,
    int end,
    String insert,
  ) {
    final int safeStart = start.clamp(0, current.length);
    final int safeEnd = end.clamp(safeStart, current.length);

    if (safeStart != safeEnd || !isCombiningString(insert)) {
      final before = current.substring(0, safeStart);
      final after = current.substring(safeEnd);
      final next = '$before$insert$after';
      return ArabiMalayalamEditResult(
        text: next,
        cursorOffset: safeStart + insert.length,
      );
    }

    return insertSmartDiacriticAtCursor(current, safeStart, insert);
  }

  static ArabiMalayalamEditResult insertSmartDiacriticAtCursor(
    String text,
    int cursorOffset,
    String mark,
  ) {
    final safeCursor = cursorOffset.clamp(0, text.length);
    final before = text.substring(0, safeCursor);
    final after = text.substring(safeCursor);

    if (before.isEmpty) {
      return ArabiMalayalamEditResult(
        text: '$mark$after',
        cursorOffset: mark.length,
      );
    }

    if (before.endsWith(doachashmeeHe) || before.endsWith('\u0647')) {
      final heChar = before.substring(before.length - 1);
      final beforeHe = before.substring(0, before.length - 1);
      int idx = beforeHe.length;
      while (idx > 0 && isCombiningMarkCode(beforeHe.codeUnitAt(idx - 1))) {
        idx--;
      }
      if (idx > 0) {
        final baseChar = beforeHe.substring(idx - 1, idx);
        if (aspiratedBases.contains(baseChar)) {
          final existingMarks = beforeHe.substring(idx);
          final nextMarks = _mergeDiacriticIntoMarks(existingMarks, mark);
          final updatedBefore =
              '${beforeHe.substring(0, idx)}$nextMarks$heChar';
          return ArabiMalayalamEditResult(
            text: '$updatedBefore$after',
            cursorOffset: updatedBefore.length,
          );
        }
      }
    }

    int idx = before.length;
    while (idx > 0 && isCombiningMarkCode(before.codeUnitAt(idx - 1))) {
      idx--;
    }
    if (idx > 0) {
      final baseChar = before.substring(idx - 1, idx);
      final code = baseChar.runes.first;
      if (_isArabicBase(code) && baseChar != doachashmeeHe) {
        final existingMarks = before.substring(idx);
        final nextMarks = _mergeDiacriticIntoMarks(existingMarks, mark);
        final updatedBefore = '${before.substring(0, idx)}$nextMarks';
        return ArabiMalayalamEditResult(
          text: '$updatedBefore$after',
          cursorOffset: updatedBefore.length,
        );
      }
    }

    return ArabiMalayalamEditResult(
      text: '$before$mark$after',
      cursorOffset: before.length + mark.length,
    );
  }

  static ArabiMalayalamEditResult insertTextAtCursor(
    String text,
    int cursorOffset,
    String insertion,
  ) {
    final safeCursor = cursorOffset.clamp(0, text.length);
    final before = text.substring(0, safeCursor);
    final after = text.substring(safeCursor);
    final updated = '$before$insertion$after';
    return ArabiMalayalamEditResult(
      text: updated,
      cursorOffset: before.length + insertion.length,
    );
  }

  static ArabiMalayalamEditResult backspaceAtCursor(
    String text,
    int cursorOffset,
  ) {
    final safeCursor = cursorOffset.clamp(0, text.length);
    if (safeCursor == 0) {
      return ArabiMalayalamEditResult(text: text, cursorOffset: 0);
    }
    final before = text.substring(0, safeCursor);
    final after = text.substring(safeCursor);
    final runes = before.runes.toList();
    if (runes.isNotEmpty) {
      runes.removeLast();
    }
    final nextBefore = String.fromCharCodes(runes);
    return ArabiMalayalamEditResult(
      text: '$nextBefore$after',
      cursorOffset: math.max(0, nextBefore.length),
    );
  }
}

// ============================================================================
// 3. LIVE WORD & NEXT-WORD SUGGESTION ENGINE
// ============================================================================

class SuggestionEngine {
  SuggestionEngine._();

  static const List<({String manglish, String malayalam, String arabi})>
      _dictionary = [
    (manglish: 'assalamu', malayalam: 'അസ്സലാമു', arabi: 'السَّلَامُ'),
    (manglish: 'alaikum', malayalam: 'അലൈക്കും', arabi: 'عَلَيْكُمْ'),
    (
      manglish: 'warahmathullahi',
      malayalam: 'വറഹ്മത്തുല്ലാഹി',
      arabi: 'وَرَحْمَةُ اللّٰهِ'
    ),
    (manglish: 'wabarakathuhu', malayalam: 'വബറകാതുഹു', arabi: 'وَبَرَكَاتُهُ'),
    (manglish: 'bismillah', malayalam: 'ബിസ്മില്ലാഹ്', arabi: 'بِسْمِ اللّٰهِ'),
    (
      manglish: 'alhamdulillah',
      malayalam: 'അൽഹംദുലില്ലാഹ്',
      arabi: 'الْحَمْدُ لِلّٰهِ'
    ),
    (manglish: 'allahu', malayalam: 'അല്ലാഹു', arabi: 'اللّٰهُ'),
    (manglish: 'akbar', malayalam: 'അക്ബർ', arabi: 'أَكْبَر'),
    (
      manglish: 'inshallah',
      malayalam: 'ഇൻഷാഅല്ലാഹ്',
      arabi: 'إِنْ شَاءَ اللّٰهُ'
    ),
    (manglish: 'mashallah', malayalam: 'മാഷാഅല്ലാഹ്', arabi: 'مَا شَاءَ اللّٰهِ'),
    (
      manglish: 'subhanallah',
      malayalam: 'സുബ്ഹാനല്ലാഹ്',
      arabi: 'سُبْحَانَ اللّٰهِ'
    ),
    (manglish: 'muhammad', malayalam: 'മുഹമ്മദ്', arabi: 'مُحَمَّد'),
    (manglish: 'quran', malayalam: 'ഖുർആൻ', arabi: 'الْقُرْآن'),
    (manglish: 'rasool', malayalam: 'റസൂൽ', arabi: 'رَسُول'),
    (manglish: 'nabi', malayalam: 'നബി', arabi: 'نَبِيّ'),
    (manglish: 'masjid', malayalam: 'മസ്ജിദ്', arabi: 'مَسْجِد'),
    (manglish: 'madrasa', malayalam: 'മദ്രസ', arabi: 'مَدْرَسَة'),
    (manglish: 'usthad', malayalam: 'ഉസ്താദ്', arabi: 'أُسْتَاذ'),
    (manglish: 'kithab', malayalam: 'കിതാബ്', arabi: 'كِتَاب'),
    (manglish: 'dua', malayalam: 'ദുആ', arabi: 'دُعَاء'),
    (manglish: 'ameen', malayalam: 'ആമീൻ', arabi: 'آمِين'),
    (manglish: 'shukran', malayalam: 'ശുക്രൻ', arabi: 'شُكْرًا'),
    (manglish: 'arabimalayalam', malayalam: 'അറബിമലയാളം', arabi: 'اَرَبِمَلَيَاضَمْ'),
    (manglish: 'malayalam', malayalam: 'മലയാളം', arabi: 'مَلَيَاضَمْ'),
    (manglish: 'namaskaram', malayalam: 'നമസ്കാരം', arabi: 'نَمَسْکَاڔَمْ'),
    (manglish: 'ente', malayalam: 'എന്റെ', arabi: 'اٚنْڔٚ'),
    (manglish: 'ninte', malayalam: 'നിന്റെ', arabi: 'نِنْڔٚ'),
    (manglish: 'keralam', malayalam: 'കേരളം', arabi: 'کٚيڔَضَمْ'),
    (manglish: 'naadu', malayalam: 'നാട്', arabi: 'نَاڊْ'),
    (manglish: 'veedu', malayalam: 'വീട്', arabi: 'وِيڊْ'),
    (manglish: 'palli', malayalam: 'പള്ളി', arabi: 'پَضِّ'),
    (manglish: 'amma', malayalam: 'അമ്മ', arabi: 'اَمَّ'),
    (manglish: 'achchan', malayalam: 'അച്ഛൻ', arabi: 'اَچْچھَنْ'),
    (manglish: 'koottukaar', malayalam: 'കൂട്ടുകാർ', arabi: 'کُوڊُّکَاڔْ'),
    (manglish: 'kuttikal', malayalam: 'കുട്ടികൾ', arabi: 'کُڊِّکَضْ'),
    (manglish: 'pusthakam', malayalam: 'പുസ്തകം', arabi: 'پُسْتَکَمْ'),
    (manglish: 'vidyalayam', malayalam: 'വിദ്യാലയം', arabi: 'وِدْيَالَيَمْ'),
    (manglish: 'sukhamaano', malayalam: 'സുഖമാണോ', arabi: 'سُکَھمَاڹٛو'),
    (manglish: 'santhosham', malayalam: 'സന്തോഷം', arabi: 'سَنْتٛوۺَمْ'),
    (manglish: 'nanni', malayalam: 'നന്ദി', arabi: 'نَنْدِ'),
    (manglish: 'padikkam', malayalam: 'പഠിക്കാം', arabi: 'پَڊِھکَّامْ'),
    (manglish: 'ezhutham', malayalam: 'എഴുതാം', arabi: 'اٚژُتَامْ'),
    (manglish: 'vaayikkam', malayalam: 'വായിക്കാം', arabi: 'وَايِکَّامْ'),
    (manglish: 'khadim', malayalam: 'ഖാദിം', arabi: 'کَھادِمْ'),
    (manglish: 'bhakthi', malayalam: 'ഭക്തി', arabi: 'بَھکْتِ'),
    (manglish: 'dukkham', malayalam: 'ദുഃഖം', arabi: 'دُهْکَھمْ'),
    (manglish: 'phalam', malayalam: 'ഫലം', arabi: 'پَھلَمْ'),
    (manglish: 'buddhi', malayalam: 'ബുദ്ധി', arabi: 'بُدِّھ'),
    (manglish: 'vellam', malayalam: 'വെള്ളം', arabi: 'وٚضَّمْ'),
    (manglish: 'njangal', malayalam: 'ഞങ്ങൾ', arabi: 'ڿَغَّضْ'),
    (manglish: 'ningal', malayalam: 'നിങ്ങൾ', arabi: 'نِغَّضْ'),
    (manglish: 'varoo', malayalam: 'വരൂ', arabi: 'وَڔُو'),
    (manglish: 'pokam', malayalam: 'പോകാം', arabi: 'پٛوکَامْ'),
    (manglish: 'jeevitham', malayalam: 'ജീവിതം', arabi: 'جِيوِتَمْ'),
    (manglish: 'peru', malayalam: 'പേര്', arabi: 'پٚيڔْ'),
  ];

  static const List<String> _starterKeys = [
    'assalamu',
    'bismillah',
    'arabimalayalam',
    'namaskaram',
    'ente',
    'keralam',
  ];

  static const Map<String, List<String>> _nextWordMap = {
    'assalamu': ['alaikum', 'warahmathullahi', 'wabarakathuhu'],
    'السلام': ['alaikum', 'warahmathullahi', 'wabarakathuhu'],
    'അസ്സലാമു': ['alaikum', 'warahmathullahi', 'wabarakathuhu'],
    'alaikum': ['warahmathullahi', 'wabarakathuhu', 'sukhamaano'],
    'عليكم': ['warahmathullahi', 'wabarakathuhu', 'sukhamaano'],
    'അലൈക്കും': ['warahmathullahi', 'wabarakathuhu', 'sukhamaano'],
    'warahmathullahi': ['wabarakathuhu'],
    'ورحمة': ['wabarakathuhu'],
    'bismillah': ['alhamdulillah', 'inshallah', 'padikkam'],
    'بسم': ['alhamdulillah', 'inshallah', 'padikkam'],
    'allahu': ['akbar', 'alhamdulillah', 'subhanallah'],
    'الله': ['akbar', 'alhamdulillah', 'subhanallah'],
    'അല്ലാഹു': ['akbar', 'alhamdulillah', 'subhanallah'],
    'ente': ['keralam', 'naadu', 'veedu', 'peru', 'pusthakam'],
    'انر': ['keralam', 'naadu', 'veedu', 'peru', 'pusthakam'],
    'എന്റെ': ['keralam', 'naadu', 'veedu', 'peru', 'pusthakam'],
    'namaskaram': ['sukhamaano', 'santhosham', 'nanni'],
    'njangal': ['padikkam', 'ezhutham', 'vaayikkam', 'pokam'],
    'ഞങ്ങൾ': ['padikkam', 'ezhutham', 'vaayikkam', 'pokam'],
    'madrasa': ['usthad', 'kithab', 'kuttikal'],
    'مدرسة': ['usthad', 'kithab', 'kuttikal'],
    'masjid': ['dua', 'quran', 'ameen'],
    'مسجد': ['dua', 'quran', 'ameen'],
  };

  static final Map<String, ({String manglish, String malayalam, String arabi})>
      _byKey = {
    for (final d in _dictionary) d.manglish: d,
  };

  static String _stripDiacritics(String text) {
    final buf = StringBuffer();
    for (final rune in text.runes) {
      if (!ArabiMalayalamEngine.isCombiningMarkCode(rune)) {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString();
  }

  static SuggestionItem _toItem(
    ({String manglish, String malayalam, String arabi}) entry, {
    required bool useFa,
    required bool arabicDigits,
  }) {
    final String ar =
        (entry.arabi == ArabiMalayalamEngine.malayalamToArabi(entry.malayalam))
            ? ArabiMalayalamEngine.malayalamToArabi(
                entry.malayalam,
                useFa: useFa,
                arabicDigits: arabicDigits,
              )
            : entry.arabi;
    return SuggestionItem(
      manglish: entry.manglish,
      malayalam: entry.malayalam,
      arabi: ar,
    );
  }

  static List<SuggestionItem> suggest({
    required String inputText,
    required int modeIndex,
    bool useFa = false,
    bool arabicDigits = true,
  }) {
    const int maxChips = 7;
    final List<SuggestionItem> results = [];
    final Set<String> seenArabi = {};

    void addUnique(SuggestionItem item) {
      if (results.length >= maxChips) return;
      if (item.arabi.trim().isEmpty) return;
      if (seenArabi.add(item.arabi)) {
        results.add(item);
      }
    }

    if (inputText.trim().isEmpty) {
      for (final key in _starterKeys) {
        final d = _byKey[key];
        if (d != null) {
          addUnique(_toItem(d, useFa: useFa, arabicDigits: arabicDigits));
        }
      }
      return results;
    }

    final bool endsWithSpace = RegExp(r'\s$').hasMatch(inputText);
    final tokens = inputText.trim().split(RegExp(r'\s+'));
    final lastToken = tokens.isNotEmpty ? tokens.last : '';

    if (endsWithSpace) {
      final lowerLast = lastToken.toLowerCase();
      final strippedLast = _stripDiacritics(lastToken);
      final nextKeys = _nextWordMap[lowerLast] ??
          _nextWordMap[lastToken] ??
          _nextWordMap[strippedLast];
      if (nextKeys != null) {
        for (final k in nextKeys) {
          final d = _byKey[k];
          if (d != null) {
            addUnique(_toItem(d, useFa: useFa, arabicDigits: arabicDigits));
          }
        }
      }
      for (final key in _starterKeys) {
        final d = _byKey[key];
        if (d != null) {
          addUnique(_toItem(d, useFa: useFa, arabicDigits: arabicDigits));
        }
      }
      return results;
    }

    if (modeIndex == 0) {
      final mlWord = ManglishEngine.toMalayalam(lastToken);
      final arWord = ArabiMalayalamEngine.malayalamToArabi(
        mlWord,
        useFa: useFa,
        arabicDigits: arabicDigits,
      );
      if (arWord.trim().isNotEmpty) {
        addUnique(
          SuggestionItem(
            manglish: lastToken,
            malayalam: mlWord,
            arabi: arWord,
            isLiveWord: true,
          ),
        );
      }
    } else if (modeIndex == 1) {
      final arWord = ArabiMalayalamEngine.malayalamToArabi(
        lastToken,
        useFa: useFa,
        arabicDigits: arabicDigits,
      );
      if (arWord.trim().isNotEmpty) {
        addUnique(
          SuggestionItem(
            manglish: lastToken,
            malayalam: lastToken,
            arabi: arWord,
            isLiveWord: true,
          ),
        );
      }
    }

    final qLower = lastToken.toLowerCase();
    final qStripped = _stripDiacritics(lastToken);

    for (final d in _dictionary) {
      final dStripped = _stripDiacritics(d.arabi);
      final bool matches = modeIndex == 0
          ? d.manglish.startsWith(qLower)
          : modeIndex == 1
              ? d.malayalam.startsWith(lastToken)
              : (d.arabi.startsWith(lastToken) ||
                  (qStripped.isNotEmpty && dStripped.startsWith(qStripped)));
      if (matches) {
        addUnique(_toItem(d, useFa: useFa, arabicDigits: arabicDigits));
      }
    }

    for (final d in _dictionary) {
      if (results.length >= maxChips) break;
      final dStripped = _stripDiacritics(d.arabi);
      final bool matches = modeIndex == 0
          ? (!d.manglish.startsWith(qLower) && d.manglish.contains(qLower))
          : modeIndex == 1
              ? (!d.malayalam.startsWith(lastToken) &&
                  d.malayalam.contains(lastToken))
              : (!d.arabi.startsWith(lastToken) &&
                  (d.arabi.contains(lastToken) ||
                      (qStripped.isNotEmpty &&
                          dStripped.contains(qStripped))));
      if (matches) {
        addUnique(_toItem(d, useFa: useFa, arabicDigits: arabicDigits));
      }
    }

    return results;
  }
}
