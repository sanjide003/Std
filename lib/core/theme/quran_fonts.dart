import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum QuranScriptType {
  uthmani,
  indopak,
}

class QuranFontOption {
  final String id;
  final QuranScriptType script;
  final String englishName;
  final String malayalamName;
  final String arabicName;
  final String? bundledFamily;
  final double lineHeight;
  final double scaleFactor;

  const QuranFontOption({
    required this.id,
    required this.script,
    required this.englishName,
    required this.malayalamName,
    required this.arabicName,
    this.bundledFamily,
    required this.lineHeight,
    required this.scaleFactor,
  });

  bool get isIndoPak => script == QuranScriptType.indopak;
  bool get isUthmani => script == QuranScriptType.uthmani;

  String displayName(String appLang) {
    switch (appLang) {
      case 'ml':
        return malayalamName;
      case 'ar':
        return arabicName;
      default:
        return englishName;
    }
  }
}

class QuranFonts {
  QuranFonts._();

  static const String defaultFontId = 'uthmanic_hafs';

  static const String sampleUthmaniText =
      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ۝١ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ';
  static const String sampleIndoPakText =
      'بِسۡمِ اللهِ الرَّحۡمٰنِ الرَّحِيۡمِ ۝١ اَلۡحَمۡدُ لِلّٰهِ رَبِّ الۡعٰلَمِيۡنَۙ';

  static const List<QuranFontOption> catalog = [
    QuranFontOption(
      id: 'uthmanic_hafs',
      script: QuranScriptType.uthmani,
      englishName: 'KFGQPC Uthmani Hafs',
      malayalamName: 'ഉസ്മാനി ഹഫ്സ് (KFGQPC)',
      arabicName: 'مصحف المدينة (حفص)',
      bundledFamily: 'UthmanicHafs',
      lineHeight: 2.05,
      scaleFactor: 1.06,
    ),
    QuranFontOption(
      id: 'amiri_quran',
      script: QuranScriptType.uthmani,
      englishName: 'Amiri Quran',
      malayalamName: 'അമീരി ഖുർആൻ',
      arabicName: 'أميري قرآن',
      bundledFamily: 'AmiriQuran',
      lineHeight: 2.15,
      scaleFactor: 1.00,
    ),
    QuranFontOption(
      id: 'scheherazade_new',
      script: QuranScriptType.uthmani,
      englishName: 'Scheherazade New',
      malayalamName: 'ഷെഹറസാദ് ന്യൂ',
      arabicName: 'شهرزاد الجديد',
      lineHeight: 1.95,
      scaleFactor: 1.04,
    ),
    QuranFontOption(
      id: 'noto_naskh',
      script: QuranScriptType.uthmani,
      englishName: 'Noto Naskh Arabic',
      malayalamName: 'നോട്ടോ നസ്ഖ് അറബിക്',
      arabicName: 'نوتو نسخ عربي',
      lineHeight: 1.95,
      scaleFactor: 0.94,
    ),
    QuranFontOption(
      id: 'indopak_nastaleeq',
      script: QuranScriptType.indopak,
      englishName: 'IndoPak Nastaleeq',
      malayalamName: 'ഇന്തോ-പാക് നസ്തഅ്‌ലീഖ്',
      arabicName: 'نستعليق (إندو باك)',
      bundledFamily: 'IndoPakNastaleeq',
      lineHeight: 2.30,
      scaleFactor: 1.08,
    ),
    QuranFontOption(
      id: 'al_qalam_majeed',
      script: QuranScriptType.indopak,
      englishName: 'Al Qalam Quran Majeed',
      malayalamName: 'അൽ ഖലം ഖുർആൻ മജീദ്',
      arabicName: 'القلم قرآن مجيد',
      bundledFamily: 'AlQalamQuranMajeed',
      lineHeight: 2.20,
      scaleFactor: 1.04,
    ),
  ];

  static List<QuranFontOption> byScript(QuranScriptType script) =>
      catalog.where((f) => f.script == script).toList(growable: false);

  static QuranFontOption resolve(String? fontId) {
    if (fontId != null) {
      for (final f in catalog) {
        if (f.id == fontId) return f;
      }
    }
    return catalog.firstWhere(
      (f) => f.id == defaultFontId,
      orElse: () => catalog.first,
    );
  }

  static QuranScriptType scriptForFont(String? fontId) => resolve(fontId).script;

  /// Step 1 global cleanup: strip BOM (\uFEFF) and normalize legacy Alef Wavy
  /// Hamza Above (\u0672) to combining Superscript Alif (\u0670) so it attaches
  /// cleanly without dotted circles across all Quran fonts and Tajweed rules.
  static String normalizeQuranText(String text) {
    if (text.isEmpty) return text;
    var out = text;
    if (out.contains('\uFEFF')) {
      out = out.replaceAll('\uFEFF', '');
    }
    if (out.contains('\u0672')) {
      out = out.replaceAll('\u0672', '\u0670');
    }
    return out;
  }

  static final RegExp _uthmanicHafsShapeRegex =
      RegExp(r'[\u0652\u06DF\u06EB]');

  /// Step 3 display shaping: after Tajweed tokenization, maps codepoints that
  /// render as dotted circles in KFGQPC UthmanicHafs1Ver18 to the font's valid
  /// glyphs (\u0652 -> \u06E1, \u06DF -> \u0652, \u06EB -> \u06EC).
  static String shapeForFont(String text, String? fontId) {
    final cleaned = normalizeQuranText(text);
    if (cleaned.isEmpty) return cleaned;
    if (resolve(fontId).id != 'uthmanic_hafs') return cleaned;
    if (!_uthmanicHafsShapeRegex.hasMatch(cleaned)) return cleaned;
    return cleaned.replaceAllMapped(_uthmanicHafsShapeRegex, (m) {
      switch (m.group(0)) {
        case '\u0652':
          return '\u06E1';
        case '\u06DF':
          return '\u0652';
        case '\u06EB':
          return '\u06EC';
        default:
          return m.group(0)!;
      }
    });
  }

  static TextStyle buildTextStyle(
    String? fontId, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
  }) {
    final option = resolve(fontId);
    final double calibratedSize = fontSize * option.scaleFactor;
    final double resolvedHeight = height ?? option.lineHeight;

    switch (option.id) {
      case 'scheherazade_new':
        return GoogleFonts.scheherazadeNew(
          fontSize: calibratedSize,
          color: color,
          fontWeight: fontWeight,
          height: resolvedHeight,
        );
      case 'noto_naskh':
        return GoogleFonts.notoNaskhArabic(
          fontSize: calibratedSize,
          color: color,
          fontWeight: fontWeight,
          height: resolvedHeight,
        );
      default:
        return TextStyle(
          fontFamily: option.bundledFamily ?? 'AmiriQuran',
          fontFamilyFallback: const ['Amiri', 'Noto Naskh Arabic'],
          fontSize: calibratedSize,
          color: color,
          fontWeight: fontWeight,
          height: resolvedHeight,
        );
    }
  }
}
