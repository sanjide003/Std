import 'package:flutter_test/flutter_test.dart';
import 'package:ibadia/services/arabi_malayalam_engine.dart';
import 'package:ibadia/services/arabic_harakat_helper.dart';

void main() {
  group('ArabiMalayalamEngine mandatory transliteration tests', () {
    test('all 14 mandatory test cases match exact Unicode code points', () {
      const cases = <(String, String)>[
        ('മലയാളം', '\u0645\u064E\u0644\u064E\u064A\u064E\u0627\u0636\u064E\u0645\u0652'),
        ('അറബിമലയാളം', '\u0627\u064E\u0631\u064E\u0628\u0650\u0645\u064E\u0644\u064E\u064A\u064E\u0627\u0636\u064E\u0645\u0652'),
        ('അമ്മ', '\u0627\u064E\u0645\u0651\u064E'),
        ('പള്ളി', '\u067E\u064E\u0636\u0651\u0650'),
        // Long vowel േ drops sukun on ي
        ('കേരളം', '\u06A9\u065A\u064A\u0694\u064E\u0636\u064E\u0645\u0652'),
        ('എന്റെ', '\u0627\u065A\u0646\u0652\u0694\u065A'),
        ('അക്ഷരം', '\u0627\u064E\u06A9\u0652\u06FA\u064E\u0694\u064E\u0645\u0652'),
        // Long vowel ീ drops sukun on ي
        ('വീട്', '\u0648\u0650\u064A\u068A\u0652'),
        ('ദുഃഖം', '\u062F\u064F\u0647\u0652\u06A9\u064E\u06BE\u0645\u0652'),
        ('ഭക്തി', '\u0628\u064E\u06BE\u06A9\u0652\u062A\u0650'),
        ('ഫലം', '\u067E\u064E\u06BE\u0644\u064E\u0645\u0652'),
        ('ഖാദിം', '\u06A9\u064E\u06BE\u0627\u062F\u0650\u0645\u0652'),
        ('ബുദ്ധി', '\u0628\u064F\u062F\u0651\u0650\u06BE'),
        // Long vowel ൂ drops sukun on و
        ('കൂട്ടുകാർ', '\u06A9\u064F\u0648\u068A\u0651\u064F\u06A9\u064E\u0627\u0694\u0652'),
      ];

      for (final (ml, expected) in cases) {
        expect(
          ArabiMalayalamEngine.transliterate(ml),
          expected,
          reason: 'Mismatch for $ml',
        );
      }
    });

    test('long vowels vs diphthongs sukun rules', () {
      expect(ArabiMalayalamEngine.malayalamToArabi('ഈ'), '\u0627\u0650\u064A');
      expect(ArabiMalayalamEngine.malayalamToArabi('ഊ'), '\u0627\u064F\u0648');
      expect(ArabiMalayalamEngine.malayalamToArabi('ഏ'), '\u0627\u065A\u064A');
      expect(ArabiMalayalamEngine.malayalamToArabi('ഒ'), '\u0627\u065B');
      expect(ArabiMalayalamEngine.malayalamToArabi('ഓ'), '\u0627\u065B\u0648');
      expect(ArabiMalayalamEngine.malayalamToArabi('കൊ'), '\u06A9\u065B');
      expect(ArabiMalayalamEngine.malayalamToArabi('കോ'), '\u06A9\u065B\u0648');
      expect(ArabiMalayalamEngine.malayalamToArabi('ക്കെ'), '\u06A9\u0651\u065A');
      expect(ArabiMalayalamEngine.malayalamToArabi('ക്കൊ'), '\u06A9\u0651\u065B');
      // Diphthongs keep sukun
      expect(ArabiMalayalamEngine.malayalamToArabi('ഐ'), '\u0627\u064E\u064A\u0652');
      expect(ArabiMalayalamEngine.malayalamToArabi('ഔ'), '\u0627\u064E\u0648\u0652');
      expect(ArabiMalayalamEngine.malayalamToArabi('കൈ'), '\u06A9\u064E\u064A\u0652');
      expect(ArabiMalayalamEngine.malayalamToArabi('കൗ'), '\u06A9\u064E\u0648\u0652');
    });

    test('Islamic Arabic word overrides and Samvruthokaram', () {
      expect(ArabiMalayalamEngine.malayalamToArabi('അസ്സലാമു'), 'السَّلَامُ');
      expect(ArabiMalayalamEngine.malayalamToArabi('അലൈക്കും'), 'عَلَيْكُمْ');
      expect(ArabiMalayalamEngine.malayalamToArabi('ബിസ്മില്ലാഹ്'), 'بِسْمِ اللّٰهِ');
      expect(ArabiMalayalamEngine.malayalamToArabi('അതു്'), '\u0627\u064E\u062A\u064F');
      expect(ArabiMalayalamEngine.malayalamToArabi('എന്താണ്;'), '\u0627\u065A\u0646\u0652\u062A\u064E\u0627\u06B9\u0652\u061B');
    });

    test('ManglishEngine converts common words and doubles', () {
      expect(ManglishEngine.toMalayalam('malayalam'), 'മലയാളം');
      expect(ManglishEngine.toMalayalam('assalamu alaikum'), 'അസ്സലാമു അലൈക്കും');
      expect(ManglishEngine.toMalayalam('keralam'), 'കേരളം');
      expect(ManglishEngine.toMalayalam('ambalam'), 'അമ്പലം');
    });

    test('SuggestionEngine produces starters, live word, and next word chips', () {
      final starters = SuggestionEngine.suggest(inputText: '', modeIndex: 0);
      expect(starters, isNotEmpty);

      final live = SuggestionEngine.suggest(inputText: 'ker', modeIndex: 0);
      expect(live.first.isLiveWord, isTrue);

      final nextWord = SuggestionEngine.suggest(inputText: 'assalamu ', modeIndex: 0);
      expect(nextWord.any((e) => e.manglish == 'alaikum'), isTrue);
    });

    test('smart aspirated consonant keyboard insertion attaches diacritic to base', () {
      const kha = '\u06A9\u06BE'; // کھ
      final r1 = ArabiMalayalamEngine.smartInsert(
        kha,
        kha.length,
        kha.length,
        ArabiMalayalamEngine.fatha,
      );
      expect(r1.text, '\u06A9\u064E\u06BE'); // کَھ

      const dha = '\u062F\u06BE'; // دھ
      final r2 = ArabiMalayalamEngine.insertSmartDiacriticAtCursor(
        dha,
        dha.length,
        ArabiMalayalamEngine.shadda,
      );
      final r3 = ArabiMalayalamEngine.insertSmartDiacriticAtCursor(
        r2.text,
        r2.cursorOffset,
        ArabiMalayalamEngine.kasra,
      );
      expect(r3.text, '\u062F\u0651\u0650\u06BE'); // دِّھ

      final r4 = ArabiMalayalamEngine.insertSmartDiacriticAtCursor(
        r2.text,
        r2.cursorOffset,
        ArabiMalayalamEngine.shortO,
      );
      expect(r4.text, '\u062F\u0651\u065B\u06BE');
    });

    test('Whiteboard ArabicHarakatHelper redirects mark from ھ to base', () {
      const word = '\u062F\u064F\u0647\u0652\u06A9\u06BE'; // دُهْکھ
      final clusters = ArabicHarakatHelper.splitIntoClusters(word);
      final heIndex = clusters.length - 1;
      final edited = ArabicHarakatHelper.applyHarakatAtCluster(
        word,
        heIndex,
        ArabicHarakatHelper.fatha,
      );
      expect(edited.text, '\u062F\u064F\u0647\u0652\u06A9\u064E\u06BE');
    });

    test('ArabicHarakatHelper preserves nuqta dots and V/inverted-V harakat', () {
      // Base `ب` + 3 single-tap dots below + inverted-V tick (`ٛ`) above
      final strokes = <List<Offset>>[
        // Main Beh body stroke
        [const Offset(40, 100), const Offset(80, 130), const Offset(130, 130), const Offset(140, 100)],
        // 3 compact dots below
        [const Offset(80, 152)],
        [const Offset(94, 152)],
        [const Offset(87, 162)],
        // Inverted-V tick above (`ٛ`)
        [const Offset(76, 76), const Offset(88, 62), const Offset(100, 76)],
      ];
      final res = ArabicHarakatHelper.attachHandwrittenHarakat(
        recognizedText: '\u0628',
        strokes: strokes,
        enableArabiMalayalamNuqta: true,
      );
      expect(res, '\u067E\u065B'); // پٛ
    });

    test('optional Arabic-Indic digits and loanword Fa toggles', () {
      expect(
        ArabiMalayalamEngine.transliterate(
          'ഫലം 2026',
          options: const ArabiMalayalamOptions(
            useArabicIndicDigits: true,
            useArabicFa: true,
          ),
        ),
        '\u0641\u064E\u0644\u064E\u0645\u0652 \u0662\u0660\u0662\u0666',
      );
    });
  });
}
