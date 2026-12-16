import type { AppLanguage, QuranFontId, QuranScriptType } from '@/types';

export interface QuranFontOption {
  id: QuranFontId;
  script: QuranScriptType;
  englishName: string;
  malayalamName: string;
  arabicName: string;
  cssFontFamily: string;
  canvasFontFamily: string;
  lineHeight: number;
  scaleFactor: number;
}

export const DEFAULT_QURAN_FONT_ID: QuranFontId = 'uthmanic_hafs';

export const SAMPLE_UTHMANI_PREVIEW =
  'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ۝١ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ';

export const SAMPLE_INDOPAK_PREVIEW =
  'بِسۡمِ اللهِ الرَّحۡمٰنِ الرَّحِيۡمِ ۝١ اَلۡحَمۡدُ لِلّٰهِ رَبِّ الۡعٰلَمِيۡنَۙ';

export const QURAN_FONT_CATALOG: QuranFontOption[] = [
  {
    id: 'uthmanic_hafs',
    script: 'uthmani',
    englishName: 'KFGQPC Uthmani Hafs',
    malayalamName: 'ഉസ്മാനി ഹഫ്സ് (KFGQPC)',
    arabicName: 'مصحف المدينة (حفص)',
    cssFontFamily: '"UthmanicHafs", var(--font-amiri), serif',
    canvasFontFamily: '"UthmanicHafs", "Amiri", serif',
    lineHeight: 2.05,
    scaleFactor: 1.06,
  },
  {
    id: 'amiri_quran',
    script: 'uthmani',
    englishName: 'Amiri Quran',
    malayalamName: 'അമീരി ഖുർആൻ',
    arabicName: 'أميري قرآن',
    cssFontFamily: '"AmiriQuran", var(--font-amiri), serif',
    canvasFontFamily: '"AmiriQuran", "Amiri", serif',
    lineHeight: 2.15,
    scaleFactor: 1.0,
  },
  {
    id: 'scheherazade_new',
    script: 'uthmani',
    englishName: 'Scheherazade New',
    malayalamName: 'ഷെഹറസാദ് ന്യൂ',
    arabicName: 'شهرزاد الجديد',
    cssFontFamily: 'var(--font-scheherazade), var(--font-amiri), serif',
    canvasFontFamily: '"Scheherazade New", "Amiri", serif',
    lineHeight: 1.95,
    scaleFactor: 1.04,
  },
  {
    id: 'noto_naskh',
    script: 'uthmani',
    englishName: 'Noto Naskh Arabic',
    malayalamName: 'നോട്ടോ നസ്ഖ് അറബിക്',
    arabicName: 'نوتو نسخ عربي',
    cssFontFamily: 'var(--font-noto-naskh), var(--font-arabic), serif',
    canvasFontFamily: '"Noto Naskh Arabic", "Amiri", serif',
    lineHeight: 1.95,
    scaleFactor: 0.94,
  },
  {
    id: 'indopak_nastaleeq',
    script: 'indopak',
    englishName: 'IndoPak Nastaleeq',
    malayalamName: 'ഇന്തോ-പാക് നസ്തഅ്‌ലീഖ്',
    arabicName: 'نستعليق (إندو باك)',
    cssFontFamily: '"IndoPakNastaleeq", var(--font-scheherazade), serif',
    canvasFontFamily: '"IndoPakNastaleeq", "Scheherazade New", serif',
    lineHeight: 2.3,
    scaleFactor: 1.08,
  },
  {
    id: 'al_qalam_majeed',
    script: 'indopak',
    englishName: 'Al Qalam Quran Majeed',
    malayalamName: 'അൽ ഖലം ഖുർആൻ മജീദ്',
    arabicName: 'القلم قرآن مجيد',
    cssFontFamily: '"AlQalamQuranMajeed", var(--font-scheherazade), serif',
    canvasFontFamily: '"AlQalamQuranMajeed", "Scheherazade New", serif',
    lineHeight: 2.2,
    scaleFactor: 1.04,
  },
];

export function resolveQuranFont(fontId?: string | null): QuranFontOption {
  return (
    QURAN_FONT_CATALOG.find((f) => f.id === fontId) ??
    QURAN_FONT_CATALOG.find((f) => f.id === DEFAULT_QURAN_FONT_ID) ??
    QURAN_FONT_CATALOG[0]
  );
}

export function scriptForQuranFont(fontId?: string | null): QuranScriptType {
  return resolveQuranFont(fontId).script;
}

export function quranFontDisplayName(font: QuranFontOption, lang: AppLanguage): string {
  if (lang === 'ml') return font.malayalamName;
  if (lang === 'ar') return font.arabicName;
  return font.englishName;
}

/**
 * Step 1 global cleanup: strip BOM (\uFEFF) and normalize legacy Alef Wavy
 * Hamza Above (\u0672) to combining Superscript Alif (\u0670) so it attaches
 * cleanly without dotted circles across all Quran fonts and Tajweed rules.
 */
export function normalizeQuranText(text: string): string {
  if (!text) return text;
  let out = text;
  if (out.includes('\uFEFF')) {
    out = out.replace(/\uFEFF/g, '');
  }
  if (out.includes('\u0672')) {
    out = out.replace(/\u0672/g, '\u0670');
  }
  return out;
}

const UTHMANIC_HAFS_SHAPE_REGEX = /[\u0652\u06DF\u06EB]/g;

/**
 * Step 3 display shaping: after Tajweed tokenization, maps codepoints that
 * render as dotted circles in KFGQPC UthmanicHafs1Ver18 to the font's valid
 * glyphs (\u0652 -> \u06E1, \u06DF -> \u0652, \u06EB -> \u06EC).
 */
export function shapeQuranTextForFont(text: string, fontId?: string | null): string {
  const cleaned = normalizeQuranText(text);
  if (!cleaned) return cleaned;
  if (fontId == null || resolveQuranFont(fontId).id !== 'uthmanic_hafs') {
    return cleaned;
  }
  if (!/[\u0652\u06DF\u06EB]/.test(cleaned)) return cleaned;
  return cleaned.replace(UTHMANIC_HAFS_SHAPE_REGEX, (ch) => {
    if (ch === '\u0652') return '\u06E1';
    if (ch === '\u06DF') return '\u0652';
    if (ch === '\u06EB') return '\u06EC';
    return ch;
  });
}
