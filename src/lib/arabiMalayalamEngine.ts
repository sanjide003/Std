export interface TransliterationOptions {
  useArabicIndicDigits?: boolean;
  useArabicFa?: boolean;
}

interface VowelParts {
  diacritic: string;
  extension: string;
}

interface ConsonantDef {
  base: string;
  aspirated: boolean;
}

export interface KeyboardKeyDef {
  label: string;
  value: string;
  hint?: string;
  isDiacritic?: boolean;
}

export interface EditResult {
  text: string;
  cursorPos: number;
}

export interface SuggestionItem {
  manglish: string;
  malayalam: string;
  arabi: string;
  isLiveWord?: boolean;
}

export const AM_DIACRITICS = {
  FATHA: '\u064E',
  KASRA: '\u0650',
  DAMMA: '\u064F',
  SHORT_E: '\u065A',
  SHORT_O: '\u065B',
  SUKUN: '\u0652',
  SHADDA: '\u0651',
} as const;

export const AM_LETTERS = {
  ALIF: '\u0627',
  ALIF_MADDA: '\u0622',
  YEH: '\u064A',
  WAW: '\u0648',
  DOACHASHMEE_HE: '\u06BE',
  MEEM: '\u0645',
  HEH: '\u0647',
  REH_DOT_BELOW: '\u0694',
  NOON: '\u0646',
  SHEEN_THREE_DOTS: '\u06FA',
} as const;

export const ASPIRATED_BASES = new Set<string>([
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
]);

// ============================================================================
// 1. MANGLISH -> MALAYALAM ENGINE
// ============================================================================

const MANGLISH_WORD_OVERRIDES: Record<string, string> = {
  ambalam: 'അമ്പലം',
  sambhavam: 'സംഭവം',
  nell: 'നെല്ല്',
  dukkham: 'ദുഃഖം',
  duHkham: 'ദുഃഖം',
  duhkham: 'ദുഃഖം',
  malayalam: 'മലയാളം',
  arabimalayalam: 'അറബിമലയാളം',
  keralam: 'കേരളം',
  ente: 'എന്റെ',
  ninte: 'നിന്റെ',
  avante: 'അവന്റെ',
  njangal: 'ഞങ്ങൾ',
  ningal: 'നിങ്ങൾ',
  koottukaar: 'കൂട്ടുകാർ',
  kuttikal: 'കുട്ടികൾ',
  veedu: 'വീട്',
  naadu: 'നാട്',
  vellam: 'വെള്ളം',
  palli: 'പള്ളി',
  assalamu: 'അസ്സലാമു',
  alaikum: 'അലൈക്കും',
  warahmathullahi: 'വറഹ്മത്തുല്ലാഹി',
  wabarakathuhu: 'വബറകാതുഹു',
  bismillah: 'ബിസ്മില്ലാഹ്',
  alhamdulillah: 'അൽഹംദുലില്ലാഹ്',
  allahu: 'അല്ലാഹു',
  akbar: 'അക്ബർ',
  inshallah: 'ഇൻഷാഅല്ലാഹ്',
  mashallah: 'മാഷാഅല്ലാഹ്',
  subhanallah: 'സുബ്ഹാനല്ലാഹ്',
  muhammad: 'മുഹമ്മദ്',
  quran: 'ഖുർആൻ',
  rasool: 'റസൂൽ',
  nabi: 'നബി',
  masjid: 'മസ്ജിദ്',
  madrasa: 'മദ്രസ',
  usthad: 'ഉസ്താദ്',
  kithab: 'കിതാബ്',
  dua: 'ദുആ',
  ameen: 'ആമീൻ',
  shukran: 'ശുക്രൻ',
  namaskaram: 'നമസ്കാരം',
  amma: 'അമ്മ',
  achchan: 'അച്ഛൻ',
  nanni: 'നന്ദി',
  ezhutham: 'എഴുതാം',
  vaayikkam: 'വായിക്കാം',
  khadim: 'ഖാദിം',
  bhakthi: 'ഭക്തി',
  phalam: 'ഫലം',
  buddhi: 'ബുദ്ധി',
  peru: 'പേര്',
  sukhamaano: 'സുഖമാണോ',
  santhosham: 'സന്തോഷം',
  jeevitham: 'ജീവിതം',
  pusthakam: 'പുസ്തകം',
  vidyalayam: 'വിദ്യാലയം',
  padikkam: 'പഠിക്കാം',
  varoo: 'വരൂ',
  pokam: 'പോകാം',
};

const MANGLISH_CONSONANTS: Array<{ token: string; ml: string }> = [
  { token: 'ksh', ml: 'ക്ഷ' },
  { token: 'chh', ml: 'ഛ' },
  { token: 'nth', ml: 'ന്ത' },
  { token: 'ndh', ml: 'ന്ധ' },
  { token: 'ntr', ml: 'ന്റ' },
  { token: 'kh', ml: 'ഖ' },
  { token: 'gh', ml: 'ഘ' },
  { token: 'ng', ml: 'ങ' },
  { token: 'ch', ml: 'ച' },
  { token: 'jh', ml: 'ഝ' },
  { token: 'nj', ml: 'ഞ' },
  { token: 'Th', ml: 'ഠ' },
  { token: 'Dh', ml: 'ഢ' },
  { token: 'th', ml: 'ത' },
  { token: 'dh', ml: 'ധ' },
  { token: 'ph', ml: 'ഫ' },
  { token: 'bh', ml: 'ഭ' },
  { token: 'sh', ml: 'ശ' },
  { token: 'Sh', ml: 'ഷ' },
  { token: 'zh', ml: 'ഴ' },
  { token: 'nt', ml: 'ന്റ' },
  { token: 'tt', ml: 'റ്റ' },
  { token: 'rr', ml: 'റ്റ' },
  { token: 'k', ml: 'ക' },
  { token: 'g', ml: 'ഗ' },
  { token: 'c', ml: 'ച' },
  { token: 'j', ml: 'ജ' },
  { token: 'T', ml: 'ട' },
  { token: 'D', ml: 'ഡ' },
  { token: 'N', ml: 'ണ' },
  { token: 't', ml: 'ത' },
  { token: 'd', ml: 'ദ' },
  { token: 'n', ml: 'ന' },
  { token: 'p', ml: 'പ' },
  { token: 'f', ml: 'ഫ' },
  { token: 'b', ml: 'ബ' },
  { token: 'm', ml: 'മ' },
  { token: 'y', ml: 'യ' },
  { token: 'r', ml: 'ര' },
  { token: 'l', ml: 'ല' },
  { token: 'v', ml: 'വ' },
  { token: 'w', ml: 'വ' },
  { token: 'S', ml: 'ഷ' },
  { token: 's', ml: 'സ' },
  { token: 'h', ml: 'ഹ' },
  { token: 'L', ml: 'ള' },
  { token: 'R', ml: 'റ' },
  { token: 'z', ml: 'ഴ' },
  { token: 'x', ml: 'ക്ഷ' },
];

const MANGLISH_VOWELS: Array<{ token: string; indep: string; dep: string }> = [
  { token: 'aa', indep: 'ആ', dep: 'ാ' },
  { token: 'A', indep: 'ആ', dep: 'ാ' },
  { token: 'ee', indep: 'ഈ', dep: 'ീ' },
  { token: 'ii', indep: 'ഈ', dep: 'ീ' },
  { token: 'I', indep: 'ഈ', dep: 'ീ' },
  { token: 'oo', indep: 'ഊ', dep: 'ൂ' },
  { token: 'uu', indep: 'ഊ', dep: 'ൂ' },
  { token: 'U', indep: 'ഊ', dep: 'ൂ' },
  { token: 'ai', indep: 'ഐ', dep: 'ൈ' },
  { token: 'au', indep: 'ഔ', dep: 'ൗ' },
  { token: 'ou', indep: 'ഔ', dep: 'ൗ' },
  { token: 'ae', indep: 'ഏ', dep: 'േ' },
  { token: 'E', indep: 'ഏ', dep: 'േ' },
  { token: 'O', indep: 'ഓ', dep: 'ോ' },
  { token: 'a', indep: 'അ', dep: '' },
  { token: 'i', indep: 'ഇ', dep: 'ി' },
  { token: 'u', indep: 'ഉ', dep: 'ു' },
  { token: 'e', indep: 'എ', dep: 'െ' },
  { token: 'o', indep: 'ഒ', dep: 'ൊ' },
];

const FINAL_CHILLUS: Record<string, string> = {
  ന: 'ൻ',
  ണ: 'ൺ',
  ര: 'ർ',
  ല: 'ൽ',
  ള: 'ൾ',
  മ: 'ം',
};

const ASCII_VOWELS = new Set(['a', 'e', 'i', 'o', 'u', 'A', 'E', 'I', 'O', 'U']);
const LABIAL_FOLLOWS = new Set(['p', 'b', 'f', 'm']);

function matchManglishVowel(word: string, index: number) {
  for (const v of MANGLISH_VOWELS) {
    if (word.startsWith(v.token, index)) return v;
  }
  const lower = word.toLowerCase();
  for (const v of MANGLISH_VOWELS) {
    if (v.token === v.token.toLowerCase() && lower.startsWith(v.token, index)) {
      return v;
    }
  }
  return null;
}

function matchManglishConsonant(word: string, index: number) {
  for (const c of MANGLISH_CONSONANTS) {
    if (word.startsWith(c.token, index)) return c;
  }
  const lower = word.toLowerCase();
  for (const c of MANGLISH_CONSONANTS) {
    if (c.token === c.token.toLowerCase() && lower.startsWith(c.token, index)) {
      return c;
    }
  }
  return null;
}

function convertManglishWord(word: string): string {
  const exact = MANGLISH_WORD_OVERRIDES[word];
  if (exact) return exact;
  const lower = MANGLISH_WORD_OVERRIDES[word.toLowerCase()];
  if (lower) return lower;

  let out = '';
  let i = 0;

  while (i < word.length) {
    if (word[i] === 'H') {
      out += '\u0D03'; // ഃ
      i++;
      continue;
    }

    const v = matchManglishVowel(word, i);
    if (v) {
      out += v.indep;
      i += v.token.length;
      continue;
    }

    if (
      i + 1 < word.length &&
      word[i] === word[i + 1] &&
      !ASCII_VOWELS.has(word[i]) &&
      word[i].toLowerCase() !== 't' &&
      word[i].toLowerCase() !== 'r'
    ) {
      const single = matchManglishConsonant(word, i);
      if (single && single.token.length === 1) {
        let nextIdx = i + 2;
        const fv = matchManglishVowel(word, nextIdx);
        out += `${single.ml}\u0D4D${single.ml}`;
        if (fv) {
          out += fv.dep;
          nextIdx += fv.token.length;
        } else if (nextIdx >= word.length) {
          out += '\u0D41\u0D4D'; // ു്
        } else {
          out += '\u0D4D';
        }
        i = nextIdx;
        continue;
      }
    }

    const c = matchManglishConsonant(word, i);
    if (c) {
      const nextIdx = i + c.token.length;
      const fv = matchManglishVowel(word, nextIdx);
      if (fv) {
        out += `${c.ml}${fv.dep}`;
        i = nextIdx + fv.token.length;
        continue;
      }

      if (nextIdx >= word.length) {
        out += FINAL_CHILLUS[c.ml] ?? `${c.ml}\u0D4D`;
        i = nextIdx;
        continue;
      }

      if (c.ml === 'മ' && LABIAL_FOLLOWS.has(word[nextIdx].toLowerCase())) {
        out += 'ം';
        i = nextIdx;
        continue;
      }

      out += `${c.ml}\u0D4D`;
      i = nextIdx;
      continue;
    }

    out += word[i];
    i++;
  }

  return out;
}

export function manglishToMalayalam(input: string): string {
  if (!input) return '';
  return input.replace(/[a-zA-Z]+/g, (word) => convertManglishWord(word));
}

// ============================================================================
// 2. MALAYALAM -> ARABI-MALAYALAM ENGINE
// ============================================================================

export const ISLAMIC_WORD_OVERRIDES: Record<string, string> = {
  അസ്സലാമു: 'السَّلَامُ',
  അലൈക്കും: 'عَلَيْكُمْ',
  വറഹ്മത്തുല്ലാഹി: 'وَرَحْمَةُ اللّٰهِ',
  വബറകാതുഹു: 'وَبَرَكَاتُهُ',
  ബിസ്മില്ലാഹ്: 'بِسْمِ اللّٰهِ',
  ബിസ്മില്ലാഹി: 'بِسْمِ اللّٰهِ',
  അൽഹംദുലില്ലാഹ്: 'الْحَمْدُ لِلّٰهِ',
  അൽഹംദുലില്ലാഹി: 'الْحَمْدُ لِلّٰهِ',
  അല്ലാഹു: 'اللّٰهُ',
  അക്ബർ: 'أَكْبَر',
  ഇൻഷാഅല്ലാഹ്: 'إِنْ شَاءَ اللّٰهُ',
  മാഷാഅല്ലാഹ്: 'مَا شَاءَ اللّٰهِ',
  സുബ്ഹാനല്ലാഹ്: 'سُبْحَانَ اللّٰهِ',
  അസ്തഗ്ഫിറുല്ലാഹ്: 'أَسْتَغْفِرُ اللّٰهَ',
  ജസാക്കല്ലാഹു: 'جَزَاكَ اللّٰهُ',
  മുഹമ്മദ്: 'مُحَمَّد',
  ഖുർആൻ: 'الْقُرْآن',
  റസൂൽ: 'رَسُول',
  നബി: 'نَبِيّ',
  മസ്ജിദ്: 'مَسْجِد',
  മദ്രസ: 'مَدْرَسَة',
  ഉസ്താദ്: 'أُسْتَاذ',
  കിതാബ്: 'كِتَاب',
  ദുആ: 'دُعَاء',
  ആമീൻ: 'آمِين',
  ശുക്രൻ: 'شُكْرًا',
  ഫാത്തിമ: 'فَاطِمَة',
  സലാം: 'سَلَام',
  റഹ്മത്ത്: 'رَحْمَة',
  ബറക്കത്ത്: 'بَرَكَة',
  ഈമാൻ: 'إِيمَان',
  ഇസ്ലാം: 'إِسْلَام',
  ഹദീസ്: 'حَدِيث',
  തജ്വീദ്: 'تَجْوِيد',
  റമദാൻ: 'رَمَضَان',
  റമളാൻ: 'رَمَضَان',
  ജുമുഅ: 'جُمُعَة',
  ഖൈർ: 'خَيْر',
};

const INDEPENDENT_VOWELS: Record<string, string> = {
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

const INHERENT_VOWEL: VowelParts = {
  diacritic: '\u064E',
  extension: '',
};

const VIRAMA_VOWEL: VowelParts = {
  diacritic: '\u0652',
  extension: '',
};

const SAMVRUTHOKARAM_VOWEL: VowelParts = {
  diacritic: '\u064F',
  extension: '',
};

const DEPENDENT_VOWELS: Record<string, VowelParts> = {
  '\u0D3E': { diacritic: '\u064E', extension: '\u0627' }, // ാ
  '\u0D3F': { diacritic: '\u0650', extension: '' }, // ി
  '\u0D40': { diacritic: '\u0650', extension: '\u064A' }, // ീ (no sukun)
  '\u0D41': { diacritic: '\u064F', extension: '' }, // ു
  '\u0D42': { diacritic: '\u064F', extension: '\u0648' }, // ൂ (no sukun)
  '\u0D43': { diacritic: '\u0652', extension: '\u0694\u0652' }, // ൃ
  '\u0D44': { diacritic: '\u0652', extension: '\u0694\u0652' }, // ൄ
  '\u0D46': { diacritic: '\u065A', extension: '' }, // െ
  '\u0D47': { diacritic: '\u065A', extension: '\u064A' }, // േ (no sukun)
  '\u0D48': { diacritic: '\u064E', extension: '\u064A\u0652' }, // ൈ (diphthong)
  '\u0D4A': { diacritic: '\u065B', extension: '' }, // ൊ
  '\u0D4B': { diacritic: '\u065B', extension: '\u0648' }, // ോ (no sukun)
  '\u0D57': { diacritic: '\u064E', extension: '\u0648\u0652' }, // ൗ (diphthong)
  '\u0D4C': { diacritic: '\u064E', extension: '\u0648\u0652' }, // ൌ (diphthong)
  '\u0D4D': VIRAMA_VOWEL, // ്
};

const CONSONANTS: Record<string, ConsonantDef> = {
  '\u0D15': { base: '\u06A9', aspirated: false }, // ക
  '\u0D16': { base: '\u06A9', aspirated: true }, // ഖ
  '\u0D17': { base: '\u06AF', aspirated: false }, // ഗ
  '\u0D18': { base: '\u06AF', aspirated: true }, // ഘ
  '\u0D19': { base: '\u063A', aspirated: false }, // ങ
  '\u0D1A': { base: '\u0686', aspirated: false }, // ച
  '\u0D1B': { base: '\u0686', aspirated: true }, // ഛ
  '\u0D1C': { base: '\u062C', aspirated: false }, // ജ
  '\u0D1D': { base: '\u062C', aspirated: true }, // ഝ
  '\u0D1E': { base: '\u06BF', aspirated: false }, // ഞ
  '\u0D1F': { base: '\u068A', aspirated: false }, // ട
  '\u0D20': { base: '\u068A', aspirated: true }, // ഠ
  '\u0D21': { base: '\u0697', aspirated: false }, // ഡ
  '\u0D22': { base: '\u0697', aspirated: true }, // ഢ
  '\u0D23': { base: '\u06B9', aspirated: false }, // ണ
  '\u0D24': { base: '\u062A', aspirated: false }, // ത
  '\u0D25': { base: '\u062A', aspirated: true }, // ഥ
  '\u0D26': { base: '\u062F', aspirated: false }, // ദ
  '\u0D27': { base: '\u062F', aspirated: true }, // ധ
  '\u0D28': { base: '\u0646', aspirated: false }, // ന
  '\u0D2A': { base: '\u067E', aspirated: false }, // പ
  '\u0D2B': { base: '\u067E', aspirated: true }, // ഫ
  '\u0D2C': { base: '\u0628', aspirated: false }, // ബ
  '\u0D2D': { base: '\u0628', aspirated: true }, // ഭ
  '\u0D2E': { base: '\u0645', aspirated: false }, // മ
  '\u0D2F': { base: '\u064A', aspirated: false }, // യ
  '\u0D30': { base: '\u0694', aspirated: false }, // ര
  '\u0D32': { base: '\u0644', aspirated: false }, // ല
  '\u0D35': { base: '\u0648', aspirated: false }, // വ
  '\u0D36': { base: '\u0634', aspirated: false }, // ശ
  '\u0D37': { base: '\u06FA', aspirated: false }, // ഷ
  '\u0D38': { base: '\u0633', aspirated: false }, // സ
  '\u0D39': { base: '\u0647', aspirated: false }, // ഹ
  '\u0D33': { base: '\u0636', aspirated: false }, // ള
  '\u0D34': { base: '\u0698', aspirated: false }, // ഴ
  '\u0D31': { base: '\u0631', aspirated: false }, // റ
};

const CHILLUS: Record<string, string> = {
  '\u0D7A': '\u06B9\u0652', // ൺ -> ڹْ
  '\u0D7B': '\u0646\u0652', // ൻ -> نْ
  '\u0D7C': '\u0694\u0652', // ർ -> ڔْ
  '\u0D7D': '\u0644\u0652', // ൽ -> لْ
  '\u0D7E': '\u0636\u0652', // ൾ -> ضْ
  '\u0D7F': '\u06A9\u0652', // ൿ -> کْ
};

const ANUSVARA_VISARGA: Record<string, string> = {
  '\u0D02': '\u0645\u0652', // ം -> مْ
  '\u0D03': '\u0647\u0652', // ഃ -> هْ
};

const ARABIC_INDIC_DIGITS = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

export function emitConsonant(
  base: string,
  aspirated: boolean,
  shadda: boolean,
  vowelObj: VowelParts
): string {
  return (
    base +
    (shadda ? '\u0651' : '') +
    vowelObj.diacritic +
    (aspirated ? '\u06BE' : '') +
    vowelObj.extension
  );
}

function normalizeMalayalamInput(input: string): string {
  return input
    .replace(/\u0D23\u0D4D\u200D/g, '\u0D7A')
    .replace(/\u0D28\u0D4D\u200D/g, '\u0D7B')
    .replace(/\u0D30\u0D4D\u200D/g, '\u0D7C')
    .replace(/\u0D32\u0D4D\u200D/g, '\u0D7D')
    .replace(/\u0D33\u0D4D\u200D/g, '\u0D7E')
    .replace(/\u0D15\u0D4D\u200D/g, '\u0D7F')
    .replace(/[\u200D\u200C]/g, '')
    .replace(/\u0D46\u0D3E/g, '\u0D4A')
    .replace(/\u0D47\u0D3E/g, '\u0D4B')
    .replace(/\u0D46\u0D57/g, '\u0D4C');
}

function consumeFollowingVowel(
  chars: string[],
  idxAfterConsonant: number
): { vowel: VowelParts; nextIndex: number } {
  const next = chars[idxAfterConsonant];
  if (
    next === '\u0D41' &&
    idxAfterConsonant + 1 < chars.length &&
    chars[idxAfterConsonant + 1] === '\u0D4D'
  ) {
    return {
      vowel: SAMVRUTHOKARAM_VOWEL,
      nextIndex: idxAfterConsonant + 2,
    };
  }
  if (next && DEPENDENT_VOWELS[next]) {
    return {
      vowel: DEPENDENT_VOWELS[next],
      nextIndex: idxAfterConsonant + 1,
    };
  }
  return {
    vowel: INHERENT_VOWEL,
    nextIndex: idxAfterConsonant,
  };
}

function getConsonantDef(
  ch: string | undefined,
  options: TransliterationOptions
): ConsonantDef | null {
  if (!ch) return null;
  if (ch === '\u0D2B' && options.useArabicFa) {
    return { base: '\u0641', aspirated: false }; // ف
  }
  return CONSONANTS[ch] ?? null;
}

function convertNonMalayalamSegment(
  seg: string,
  options: TransliterationOptions
): string {
  const arabicDigits = options.useArabicIndicDigits ?? true;
  let out = '';
  for (const ch of seg) {
    if (ch === ',') {
      out += '\u060C';
    } else if (ch === '?') {
      out += '\u061F';
    } else if (ch === ';') {
      out += '\u061B';
    } else {
      const code = ch.codePointAt(0) ?? 0;
      if (code >= 0x30 && code <= 0x39) {
        const d = code - 0x30;
        out += arabicDigits ? ARABIC_INDIC_DIGITS[d] : String(d);
      } else {
        out += ch;
      }
    }
  }
  return out;
}

function convertMalayalamRun(
  normalized: string,
  options: TransliterationOptions
): string {
  const arabicDigits = options.useArabicIndicDigits ?? true;
  const chars = Array.from(normalized);
  let out = '';
  let i = 0;

  while (i < chars.length) {
    const ch = chars[i];
    const next1 = chars[i + 1];
    const next2 = chars[i + 2];

    if (ch === '\u0D31' && next1 === '\u0D4D' && next2 === '\u0D31') {
      const { vowel, nextIndex } = consumeFollowingVowel(chars, i + 3);
      out += emitConsonant('\u0694', false, true, vowel);
      i = nextIndex;
      continue;
    }

    if (
      (ch === '\u0D28' || ch === '\u0D7B') &&
      next1 === '\u0D4D' &&
      next2 === '\u0D31'
    ) {
      const { vowel, nextIndex } = consumeFollowingVowel(chars, i + 3);
      out += '\u0646\u0652' + emitConsonant('\u0694', false, false, vowel);
      i = nextIndex;
      continue;
    }

    if (ch === '\u0D15' && next1 === '\u0D4D' && next2 === '\u0D37') {
      const { vowel, nextIndex } = consumeFollowingVowel(chars, i + 3);
      out += '\u06A9\u0652' + emitConsonant('\u06FA', false, false, vowel);
      i = nextIndex;
      continue;
    }

    const c1 = getConsonantDef(ch, options);
    if (c1) {
      if (next1 === '\u0D4D' && next2) {
        const c2 = getConsonantDef(next2, options);
        if (c2 && !c1.aspirated && c1.base === c2.base) {
          const { vowel, nextIndex } = consumeFollowingVowel(chars, i + 3);
          out += emitConsonant(c2.base, c2.aspirated, true, vowel);
          i = nextIndex;
          continue;
        }
      }

      const { vowel, nextIndex } = consumeFollowingVowel(chars, i + 1);
      out += emitConsonant(c1.base, c1.aspirated, false, vowel);
      i = nextIndex;
      continue;
    }

    if (INDEPENDENT_VOWELS[ch]) {
      out += INDEPENDENT_VOWELS[ch];
      i++;
      continue;
    }
    if (ANUSVARA_VISARGA[ch]) {
      out += ANUSVARA_VISARGA[ch];
      i++;
      continue;
    }
    if (CHILLUS[ch]) {
      out += CHILLUS[ch];
      i++;
      continue;
    }

    const code = ch.codePointAt(0) ?? 0;
    if (code >= 0x0d66 && code <= 0x0d6f) {
      const d = code - 0x0d66;
      out += arabicDigits ? ARABIC_INDIC_DIGITS[d] : String(d);
      i++;
      continue;
    }

    out += ch;
    i++;
  }

  return out;
}

export function transliterateMalayalamToArabiMalayalam(
  rawInput: string,
  options: TransliterationOptions = {}
): string {
  if (!rawInput) return '';
  const mergedOptions: TransliterationOptions = {
    useArabicIndicDigits: options.useArabicIndicDigits ?? true,
    useArabicFa: options.useArabicFa ?? false,
  };

  const malayalamRunRegex = /[\u0D00-\u0D7F\u200C\u200D]+/g;
  let out = '';
  let pos = 0;

  for (const match of rawInput.matchAll(malayalamRunRegex)) {
    const start = match.index ?? 0;
    if (start > pos) {
      out += convertNonMalayalamSegment(rawInput.slice(pos, start), mergedOptions);
    }
    const normalizedRun = normalizeMalayalamInput(match[0]);
    const override = ISLAMIC_WORD_OVERRIDES[normalizedRun];
    out +=
      override ?? convertMalayalamRun(normalizedRun, mergedOptions);
    pos = start + match[0].length;
  }

  if (pos < rawInput.length) {
    out += convertNonMalayalamSegment(rawInput.slice(pos), mergedOptions);
  }

  return out;
}

// ============================================================================
// 3. 7-ROW (10 KEYS/ROW) + ?123 KEYBOARD LAYOUT & SMART DIACRITIC INSERTION
// ============================================================================

export const STUDIO_KEYBOARD_ROWS: KeyboardKeyDef[][] = [
  [
    { label: 'ـَ', value: '\u064E', hint: 'അ', isDiacritic: true },
    { label: 'ـِ', value: '\u0650', hint: 'ഇ', isDiacritic: true },
    { label: 'ـُ', value: '\u064F', hint: 'ഉ', isDiacritic: true },
    { label: 'ـٚ', value: '\u065A', hint: 'എ', isDiacritic: true },
    { label: 'ـٛ', value: '\u065B', hint: 'ഒ', isDiacritic: true },
    { label: 'ـْ', value: '\u0652', hint: '്', isDiacritic: true },
    { label: 'ـّ', value: '\u0651', hint: 'ഇരട്ട', isDiacritic: true },
    { label: 'ا', value: 'ا', hint: 'ആ' },
    { label: 'آ', value: 'آ', hint: 'ആാ' },
    { label: 'ء', value: 'ء', hint: 'അ്' },
  ],
  [
    { label: 'ـً', value: '\u064B', hint: 'അൻ', isDiacritic: true },
    { label: 'ـٍ', value: '\u064D', hint: 'ഇൻ', isDiacritic: true },
    { label: 'ـٌ', value: '\u064C', hint: 'ഉൻ', isDiacritic: true },
    { label: 'ـٰ', value: '\u0670', hint: 'ആ', isDiacritic: true },
    { label: 'ـٓ', value: '\u0653', hint: 'മദ്ദ്', isDiacritic: true },
    { label: 'أ', value: 'أ', hint: 'അ' },
    { label: 'إ', value: 'إ', hint: 'ഇ' },
    { label: 'ؤ', value: 'ؤ', hint: 'ഉ' },
    { label: 'ئ', value: 'ئ', hint: 'ഇ' },
    { label: 'ى', value: 'ى', hint: 'ആ' },
  ],
  [
    { label: 'ک', value: 'ک', hint: 'ക' },
    { label: 'کھ', value: 'کھ', hint: 'ഖ' },
    { label: 'گ', value: 'گ', hint: 'ഗ' },
    { label: 'گھ', value: 'گھ', hint: 'ഘ' },
    { label: 'غ', value: 'غ', hint: 'ങ' },
    { label: 'چ', value: 'چ', hint: 'ച' },
    { label: 'چھ', value: 'چھ', hint: 'ഛ' },
    { label: 'ج', value: 'ج', hint: 'ജ' },
    { label: 'جھ', value: 'جھ', hint: 'ഝ' },
    { label: 'ڿ', value: 'ڿ', hint: 'ഞ' },
  ],
  [
    { label: 'ڊ', value: 'ڊ', hint: 'ട' },
    { label: 'ڊھ', value: 'ڊھ', hint: 'ഠ' },
    { label: 'ڗ', value: 'ڗ', hint: 'ഡ' },
    { label: 'ڗھ', value: 'ڗھ', hint: 'ഢ' },
    { label: 'ڹ', value: 'ڹ', hint: 'ണ' },
    { label: 'ت', value: 'ت', hint: 'ത' },
    { label: 'تھ', value: 'تھ', hint: 'ഥ' },
    { label: 'د', value: 'د', hint: 'ദ' },
    { label: 'دھ', value: 'دھ', hint: 'ധ' },
    { label: 'ن', value: 'ن', hint: 'ന' },
  ],
  [
    { label: 'پ', value: 'پ', hint: 'പ' },
    { label: 'پھ', value: 'پھ', hint: 'ഫ' },
    { label: 'ب', value: 'ب', hint: 'ബ' },
    { label: 'بھ', value: 'بھ', hint: 'ഭ' },
    { label: 'م', value: 'م', hint: 'മ' },
    { label: 'ي', value: 'ي', hint: 'യ' },
    { label: 'ڔ', value: 'ڔ', hint: 'ര' },
    { label: 'ل', value: 'ل', hint: 'ല' },
    { label: 'و', value: 'و', hint: 'വ' },
    { label: 'ه', value: 'ه', hint: 'ഹ' },
  ],
  [
    { label: 'ش', value: 'ش', hint: 'ശ' },
    { label: 'ۺ', value: 'ۺ', hint: 'ഷ' },
    { label: 'س', value: 'س', hint: 'സ' },
    { label: 'ض', value: 'ض', hint: 'ള' },
    { label: 'ژ', value: 'ژ', hint: 'ഴ' },
    { label: 'ر', value: 'ر', hint: 'റ' },
    { label: 'ع', value: 'ع', hint: 'ഐൻ' },
    { label: 'ف', value: 'ف', hint: 'ഫ' },
    { label: 'ق', value: 'ق', hint: 'ഖ്' },
    { label: 'ث', value: 'ث', hint: 'ഥ്' },
  ],
  [
    { label: 'ح', value: 'ح', hint: 'ഹ്' },
    { label: 'خ', value: 'خ', hint: 'ഖ്' },
    { label: 'ذ', value: 'ذ', hint: 'ദ്' },
    { label: 'ز', value: 'ز', hint: 'സ്' },
    { label: 'ص', value: 'ص', hint: 'സ്വ' },
    { label: 'ط', value: 'ط', hint: 'ത്വ' },
    { label: 'ظ', value: 'ظ', hint: 'ഴ്വ' },
    { label: 'ك', value: 'ك', hint: 'ക' },
    { label: 'ة', value: 'ة', hint: 'ത' },
    { label: 'لا', value: 'لا', hint: 'ലാ' },
  ],
];

export const NUMERIC_SYMBOL_ROWS: KeyboardKeyDef[][] = [
  [
    { label: '١', value: '١', hint: '1' },
    { label: '٢', value: '٢', hint: '2' },
    { label: '٣', value: '٣', hint: '3' },
    { label: '٤', value: '٤', hint: '4' },
    { label: '٥', value: '٥', hint: '5' },
    { label: '٦', value: '٦', hint: '6' },
    { label: '٧', value: '٧', hint: '7' },
    { label: '٨', value: '٨', hint: '8' },
    { label: '٩', value: '٩', hint: '9' },
    { label: '٠', value: '٠', hint: '0' },
  ],
  [
    { label: '1', value: '1', hint: 'ഒന്ന്' },
    { label: '2', value: '2', hint: 'രണ്ട്' },
    { label: '3', value: '3', hint: 'മൂന്ന്' },
    { label: '4', value: '4', hint: 'നാല്' },
    { label: '5', value: '5', hint: 'അഞ്ച്' },
    { label: '6', value: '6', hint: 'ആറ്' },
    { label: '7', value: '7', hint: 'ഏഴ്' },
    { label: '8', value: '8', hint: 'എട്ട്' },
    { label: '9', value: '9', hint: 'ഒൻപത്' },
    { label: '0', value: '0', hint: 'പൂജ്യം' },
  ],
  [
    { label: '،', value: '،', hint: 'കോമ' },
    { label: '؟', value: '؟', hint: 'ചോദ്യം' },
    { label: '؛', value: '؛', hint: 'സെമി' },
    { label: '!', value: '!', hint: 'ആശ്ച.' },
    { label: ':', value: ':', hint: 'കോളൻ' },
    { label: '(', value: '(', hint: 'തുറ' },
    { label: ')', value: ')', hint: 'അട' },
    { label: '[', value: '[', hint: 'ബ്രാ.' },
    { label: ']', value: ']', hint: 'ബ്രാ.' },
    { label: '/', value: '/', hint: 'സ്ലാഷ്' },
  ],
  [
    { label: '.', value: '.', hint: 'കുത്ത്' },
    { label: ',', value: ',', hint: 'കോമ' },
    { label: '-', value: '-', hint: 'വര' },
    { label: '+', value: '+', hint: 'പ്ലസ്' },
    { label: '=', value: '=', hint: 'സമം' },
    { label: '@', value: '@', hint: 'അറ്റ്' },
    { label: '#', value: '#', hint: 'ഹാഷ്' },
    { label: '%', value: '%', hint: 'ശത.' },
    { label: '"', value: '"', hint: 'ഉദ്ധ.' },
    { label: "'", value: "'", hint: 'അപോ.' },
  ],
];

// Preserved legacy exports for backward compatibility
export const LAYER1_DIACRITIC_BAR: KeyboardKeyDef[] = [
  { label: 'ـَ', value: '\u064E', isDiacritic: true },
  { label: 'ـِ', value: '\u0650', isDiacritic: true },
  { label: 'ـُ', value: '\u064F', isDiacritic: true },
  { label: 'ـٚ', value: '\u065A', isDiacritic: true },
  { label: 'ـٛ', value: '\u065B', isDiacritic: true },
  { label: 'ـْ', value: '\u0652', isDiacritic: true },
  { label: 'ـّ', value: '\u0651', isDiacritic: true },
  { label: 'ا', value: 'ا' },
  { label: 'آ', value: 'آ' },
  { label: 'ي', value: 'ي' },
  { label: 'و', value: 'و' },
  { label: 'ء', value: 'ء' },
];

export const LAYER1_CONSONANT_ROWS: string[][] = [
  ['ک', 'کھ', 'گ', 'گھ', 'غ'],
  ['چ', 'چھ', 'ج', 'جھ', 'ڿ'],
  ['ڊ', 'ڊھ', 'ڗ', 'ڗھ', 'ڹ'],
  ['ت', 'تھ', 'د', 'دھ', 'ن'],
  ['پ', 'پھ', 'ب', 'بھ', 'م'],
  ['ي', 'ڔ', 'ل', 'و', 'ش'],
  ['ۺ', 'س', 'ه', 'ض', 'ژ', 'ر'],
];

export const LAYER2_ARABIC_LETTERS: string[] = [
  'ث', 'ح', 'خ', 'ذ', 'ز', 'ص', 'ط', 'ظ', 'ع', 'ف', 'ق', 'ة', 'ى', 'ك',
  'أ', 'إ', 'ؤ', 'ئ', 'لا',
];

export const LAYER2_TANWEEN_AND_MARKS: KeyboardKeyDef[] = [
  { label: 'ـً', value: '\u064B', isDiacritic: true },
  { label: 'ـٍ', value: '\u064D', isDiacritic: true },
  { label: 'ـٌ', value: '\u064C', isDiacritic: true },
  { label: 'ـٰ', value: '\u0670', isDiacritic: true },
  { label: 'ـٓ', value: '\u0653', isDiacritic: true },
];

export const LAYER2_NUMERALS: string[] = [
  '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
];

export function isCombiningArabicMarkCode(code: number): boolean {
  return (
    (code >= 0x0610 && code <= 0x061a) ||
    (code >= 0x064b && code <= 0x065f) ||
    code === 0x0670 ||
    (code >= 0x06d6 && code <= 0x06ed) ||
    (code >= 0x08d3 && code <= 0x08ff)
  );
}

export function isCombiningString(value: string): boolean {
  if (!value) return false;
  for (const ch of Array.from(value)) {
    const code = ch.codePointAt(0) ?? 0;
    if (!isCombiningArabicMarkCode(code)) return false;
  }
  return true;
}

function isArabicBaseCode(code: number): boolean {
  return (
    (code >= 0x0620 && code <= 0x064a) ||
    (code >= 0x066e && code <= 0x06d5 && code !== 0x0670) ||
    (code >= 0x06ee && code <= 0x06ff) ||
    (code >= 0x0750 && code <= 0x077f) ||
    (code >= 0x08a0 && code <= 0x08cf)
  );
}

function mergeDiacriticIntoMarks(existingMarks: string, mark: string): string {
  const existing = Array.from(existingMarks);
  const shadda = '\u0651';
  const hasShadda = existing.includes(shadda);
  const nonShadda = existing.filter((m) => m !== shadda);

  if (mark === shadda) {
    return (hasShadda ? '' : shadda) + nonShadda.join('');
  }
  if (nonShadda.length === 1 && nonShadda[0] === mark) {
    return hasShadda ? shadda : '';
  }
  return (hasShadda ? shadda : '') + mark;
}

export function smartInsert(
  current: string,
  start: number,
  end: number,
  insert: string
): EditResult {
  const safeStart = Math.max(0, Math.min(start, current.length));
  const safeEnd = Math.max(safeStart, Math.min(end, current.length));

  if (safeStart !== safeEnd || !isCombiningString(insert)) {
    const before = current.slice(0, safeStart);
    const after = current.slice(safeEnd);
    return {
      text: before + insert + after,
      cursorPos: safeStart + insert.length,
    };
  }

  return insertSmartDiacriticAtCursor(current, safeStart, insert);
}

export function insertSmartDiacriticAtCursor(
  text: string,
  cursorPos: number,
  mark: string
): EditResult {
  const safeCursor = Math.max(0, Math.min(cursorPos, text.length));
  const before = text.slice(0, safeCursor);
  const after = text.slice(safeCursor);

  if (before.length === 0) {
    return { text: mark + after, cursorPos: mark.length };
  }

  if (before.endsWith('\u06BE') || before.endsWith('\u0647')) {
    const heChar = before.slice(-1);
    const beforeHe = before.slice(0, -1);
    let idx = beforeHe.length;
    while (idx > 0 && isCombiningArabicMarkCode(beforeHe.charCodeAt(idx - 1))) {
      idx--;
    }
    if (idx > 0) {
      const baseChar = beforeHe.slice(idx - 1, idx);
      if (ASPIRATED_BASES.has(baseChar)) {
        const existingMarks = beforeHe.slice(idx);
        const nextMarks = mergeDiacriticIntoMarks(existingMarks, mark);
        const updatedBefore = beforeHe.slice(0, idx) + nextMarks + heChar;
        return {
          text: updatedBefore + after,
          cursorPos: updatedBefore.length,
        };
      }
    }
  }

  let idx = before.length;
  while (idx > 0 && isCombiningArabicMarkCode(before.charCodeAt(idx - 1))) {
    idx--;
  }
  if (idx > 0) {
    const baseChar = before.slice(idx - 1, idx);
    const code = baseChar.codePointAt(0) ?? 0;
    if (isArabicBaseCode(code) && baseChar !== '\u06BE') {
      const existingMarks = before.slice(idx);
      const nextMarks = mergeDiacriticIntoMarks(existingMarks, mark);
      const updatedBefore = before.slice(0, idx) + nextMarks;
      return {
        text: updatedBefore + after,
        cursorPos: updatedBefore.length,
      };
    }
  }

  return {
    text: before + mark + after,
    cursorPos: before.length + mark.length,
  };
}

export function insertTextAtCursor(
  text: string,
  cursorPos: number,
  insertion: string
): EditResult {
  const safeCursor = Math.max(0, Math.min(cursorPos, text.length));
  const before = text.slice(0, safeCursor);
  const after = text.slice(safeCursor);
  return {
    text: before + insertion + after,
    cursorPos: before.length + insertion.length,
  };
}

export function backspaceAtCursor(
  text: string,
  cursorPos: number
): EditResult {
  const safeCursor = Math.max(0, Math.min(cursorPos, text.length));
  if (safeCursor === 0) return { text, cursorPos: 0 };
  const before = text.slice(0, safeCursor);
  const after = text.slice(safeCursor);
  const chars = Array.from(before);
  chars.pop();
  const nextBefore = chars.join('');
  return {
    text: nextBefore + after,
    cursorPos: nextBefore.length,
  };
}

// ============================================================================
// 4. LIVE WORD & NEXT-WORD SUGGESTION ENGINE
// ============================================================================

const SUGGESTION_DICTIONARY: Array<{
  manglish: string;
  malayalam: string;
  arabi: string;
}> = [
  { manglish: 'assalamu', malayalam: 'അസ്സലാമു', arabi: 'السَّلَامُ' },
  { manglish: 'alaikum', malayalam: 'അലൈക്കും', arabi: 'عَلَيْكُمْ' },
  {
    manglish: 'warahmathullahi',
    malayalam: 'വറഹ്മത്തുല്ലാഹി',
    arabi: 'وَرَحْمَةُ اللّٰهِ',
  },
  {
    manglish: 'wabarakathuhu',
    malayalam: 'വബറകാതുഹു',
    arabi: 'وَبَرَكَاتُهُ',
  },
  { manglish: 'bismillah', malayalam: 'ബിസ്മില്ലാഹ്', arabi: 'بِسْمِ اللّٰهِ' },
  {
    manglish: 'alhamdulillah',
    malayalam: 'അൽഹംദുലില്ലാഹ്',
    arabi: 'الْحَمْدُ لِلّٰهِ',
  },
  { manglish: 'allahu', malayalam: 'അല്ലാഹു', arabi: 'اللّٰهُ' },
  { manglish: 'akbar', malayalam: 'അക്ബർ', arabi: 'أَكْبَر' },
  {
    manglish: 'inshallah',
    malayalam: 'ഇൻഷാഅല്ലാഹ്',
    arabi: 'إِنْ شَاءَ اللّٰهُ',
  },
  {
    manglish: 'mashallah',
    malayalam: 'മാഷാഅല്ലാഹ്',
    arabi: 'مَا شَاءَ اللّٰهِ',
  },
  {
    manglish: 'subhanallah',
    malayalam: 'സുബ്ഹാനല്ലാഹ്',
    arabi: 'سُبْحَانَ اللّٰهِ',
  },
  { manglish: 'muhammad', malayalam: 'മുഹമ്മദ്', arabi: 'مُحَمَّد' },
  { manglish: 'quran', malayalam: 'ഖുർആൻ', arabi: 'الْقُرْآن' },
  { manglish: 'rasool', malayalam: 'റസൂൽ', arabi: 'رَسُول' },
  { manglish: 'nabi', malayalam: 'നബി', arabi: 'نَبِيّ' },
  { manglish: 'masjid', malayalam: 'മസ്ജിദ്', arabi: 'مَسْجِد' },
  { manglish: 'madrasa', malayalam: 'മദ്രസ', arabi: 'مَدْرَسَة' },
  { manglish: 'usthad', malayalam: 'ഉസ്താദ്', arabi: 'أُسْتَاذ' },
  { manglish: 'kithab', malayalam: 'കിതാബ്', arabi: 'كِتَاب' },
  { manglish: 'dua', malayalam: 'ദുആ', arabi: 'دُعَاء' },
  { manglish: 'ameen', malayalam: 'ആമീൻ', arabi: 'آمِين' },
  { manglish: 'shukran', malayalam: 'ശുക്രൻ', arabi: 'شُكْرًا' },
  {
    manglish: 'arabimalayalam',
    malayalam: 'അറബിമലയാളം',
    arabi: 'اَرَبِمَلَيَاضَمْ',
  },
  { manglish: 'malayalam', malayalam: 'മലയാളം', arabi: 'مَلَيَاضَمْ' },
  { manglish: 'namaskaram', malayalam: 'നമസ്കാരം', arabi: 'نَمَسْکَاڔَمْ' },
  { manglish: 'ente', malayalam: 'എന്റെ', arabi: 'اٚنْڔٚ' },
  { manglish: 'ninte', malayalam: 'നിന്റെ', arabi: 'نِنْڔٚ' },
  { manglish: 'keralam', malayalam: 'കേരളം', arabi: 'کٚيڔَضَمْ' },
  { manglish: 'naadu', malayalam: 'നാട്', arabi: 'نَاڊْ' },
  { manglish: 'veedu', malayalam: 'വീട്', arabi: 'وِيڊْ' },
  { manglish: 'palli', malayalam: 'പള്ളി', arabi: 'پَضِّ' },
  { manglish: 'amma', malayalam: 'അമ്മ', arabi: 'اَمَّ' },
  { manglish: 'achchan', malayalam: 'അച്ഛൻ', arabi: 'اَچْچھَنْ' },
  { manglish: 'koottukaar', malayalam: 'കൂട്ടുകാർ', arabi: 'کُوڊُّکَاڔْ' },
  { manglish: 'kuttikal', malayalam: 'കുട്ടികൾ', arabi: 'کُڊِّکَضْ' },
  { manglish: 'pusthakam', malayalam: 'പുസ്തകം', arabi: 'پُسْتَکَمْ' },
  { manglish: 'vidyalayam', malayalam: 'വിദ്യാലയം', arabi: 'وِدْيَالَيَمْ' },
  { manglish: 'sukhamaano', malayalam: 'സുഖമാണോ', arabi: 'سُکَھمَاڹٛو' },
  { manglish: 'santhosham', malayalam: 'സന്തോഷം', arabi: 'سَنْتٛوۺَمْ' },
  { manglish: 'nanni', malayalam: 'നന്ദി', arabi: 'نَنْدِ' },
  { manglish: 'padikkam', malayalam: 'പഠിക്കാം', arabi: 'پَڊِھکَّامْ' },
  { manglish: 'ezhutham', malayalam: 'എഴുതാം', arabi: 'اٚژُتَامْ' },
  { manglish: 'vaayikkam', malayalam: 'വായിക്കാം', arabi: 'وَايِکَّامْ' },
  { manglish: 'khadim', malayalam: 'ഖാദിം', arabi: 'کَھادِمْ' },
  { manglish: 'bhakthi', malayalam: 'ഭക്തി', arabi: 'بَھکْتِ' },
  { manglish: 'dukkham', malayalam: 'ദുഃഖം', arabi: 'دُهْکَھمْ' },
  { manglish: 'phalam', malayalam: 'ഫലം', arabi: 'پَھلَمْ' },
  { manglish: 'buddhi', malayalam: 'ബുദ്ധി', arabi: 'بُدِّھ' },
  { manglish: 'vellam', malayalam: 'വെള്ളം', arabi: 'وٚضَّمْ' },
  { manglish: 'njangal', malayalam: 'ഞങ്ങൾ', arabi: 'ڿَغَّضْ' },
  { manglish: 'ningal', malayalam: 'നിങ്ങൾ', arabi: 'نِغَّضْ' },
  { manglish: 'varoo', malayalam: 'വരൂ', arabi: 'وَڔُو' },
  { manglish: 'pokam', malayalam: 'പോകാം', arabi: 'پٛوکَامْ' },
  { manglish: 'jeevitham', malayalam: 'ജീവിതം', arabi: 'جِيوِتَمْ' },
  { manglish: 'peru', malayalam: 'പേര്', arabi: 'پٚيڔْ' },
];

const STARTER_KEYS = [
  'assalamu',
  'bismillah',
  'arabimalayalam',
  'namaskaram',
  'ente',
  'keralam',
];

const NEXT_WORD_MAP: Record<string, string[]> = {
  assalamu: ['alaikum', 'warahmathullahi', 'wabarakathuhu'],
  السلام: ['alaikum', 'warahmathullahi', 'wabarakathuhu'],
  അസ്സലാമു: ['alaikum', 'warahmathullahi', 'wabarakathuhu'],
  alaikum: ['warahmathullahi', 'wabarakathuhu', 'sukhamaano'],
  عليكم: ['warahmathullahi', 'wabarakathuhu', 'sukhamaano'],
  അലൈക്കും: ['warahmathullahi', 'wabarakathuhu', 'sukhamaano'],
  warahmathullahi: ['wabarakathuhu'],
  ورحمة: ['wabarakathuhu'],
  bismillah: ['alhamdulillah', 'inshallah', 'padikkam'],
  بسم: ['alhamdulillah', 'inshallah', 'padikkam'],
  allahu: ['akbar', 'alhamdulillah', 'subhanallah'],
  الله: ['akbar', 'alhamdulillah', 'subhanallah'],
  അല്ലാഹു: ['akbar', 'alhamdulillah', 'subhanallah'],
  ente: ['keralam', 'naadu', 'veedu', 'peru', 'pusthakam'],
  انر: ['keralam', 'naadu', 'veedu', 'peru', 'pusthakam'],
  എന്റെ: ['keralam', 'naadu', 'veedu', 'peru', 'pusthakam'],
  namaskaram: ['sukhamaano', 'santhosham', 'nanni'],
  njangal: ['padikkam', 'ezhutham', 'vaayikkam', 'pokam'],
  ഞങ്ങൾ: ['padikkam', 'ezhutham', 'vaayikkam', 'pokam'],
  madrasa: ['usthad', 'kithab', 'kuttikal'],
  مدرسة: ['usthad', 'kithab', 'kuttikal'],
  masjid: ['dua', 'quran', 'ameen'],
  مسجد: ['dua', 'quran', 'ameen'],
};

const SUGGESTION_BY_KEY = new Map(
  SUGGESTION_DICTIONARY.map((item) => [item.manglish, item])
);

function stripArabicDiacritics(text: string): string {
  let out = '';
  for (const ch of Array.from(text)) {
    const code = ch.codePointAt(0) ?? 0;
    if (!isCombiningArabicMarkCode(code)) {
      out += ch;
    }
  }
  return out;
}

function toSuggestionItem(
  entry: { manglish: string; malayalam: string; arabi: string },
  options: TransliterationOptions
): SuggestionItem {
  const defaultAr = transliterateMalayalamToArabiMalayalam(entry.malayalam);
  const arabi =
    entry.arabi === defaultAr
      ? transliterateMalayalamToArabiMalayalam(entry.malayalam, options)
      : entry.arabi;
  return {
    manglish: entry.manglish,
    malayalam: entry.malayalam,
    arabi,
  };
}

export function getSuggestions({
  inputText,
  modeIndex,
  useArabicFa = false,
  useArabicIndicDigits = true,
}: {
  inputText: string;
  modeIndex: number;
  useArabicFa?: boolean;
  useArabicIndicDigits?: boolean;
}): SuggestionItem[] {
  const maxChips = 7;
  const results: SuggestionItem[] = [];
  const seenArabi = new Set<string>();
  const opts: TransliterationOptions = { useArabicFa, useArabicIndicDigits };

  const addUnique = (item: SuggestionItem) => {
    if (results.length >= maxChips) return;
    if (!item.arabi.trim()) return;
    if (!seenArabi.has(item.arabi)) {
      seenArabi.add(item.arabi);
      results.push(item);
    }
  };

  if (!inputText.trim()) {
    for (const key of STARTER_KEYS) {
      const entry = SUGGESTION_BY_KEY.get(key);
      if (entry) addUnique(toSuggestionItem(entry, opts));
    }
    return results;
  }

  const endsWithSpace = /\s$/.test(inputText);
  const tokens = inputText.trim().split(/\s+/);
  const lastToken = tokens[tokens.length - 1] ?? '';

  if (endsWithSpace) {
    const lowerLast = lastToken.toLowerCase();
    const strippedLast = stripArabicDiacritics(lastToken);
    const nextKeys =
      NEXT_WORD_MAP[lowerLast] ??
      NEXT_WORD_MAP[lastToken] ??
      NEXT_WORD_MAP[strippedLast];
    if (nextKeys) {
      for (const key of nextKeys) {
        const entry = SUGGESTION_BY_KEY.get(key);
        if (entry) addUnique(toSuggestionItem(entry, opts));
      }
    }
    for (const key of STARTER_KEYS) {
      const entry = SUGGESTION_BY_KEY.get(key);
      if (entry) addUnique(toSuggestionItem(entry, opts));
    }
    return results;
  }

  if (modeIndex === 0) {
    const mlWord = manglishToMalayalam(lastToken);
    const arWord = transliterateMalayalamToArabiMalayalam(mlWord, opts);
    if (arWord.trim()) {
      addUnique({
        manglish: lastToken,
        malayalam: mlWord,
        arabi: arWord,
        isLiveWord: true,
      });
    }
  } else if (modeIndex === 1) {
    const arWord = transliterateMalayalamToArabiMalayalam(lastToken, opts);
    if (arWord.trim()) {
      addUnique({
        manglish: lastToken,
        malayalam: lastToken,
        arabi: arWord,
        isLiveWord: true,
      });
    }
  }

  const qLower = lastToken.toLowerCase();
  const qStripped = stripArabicDiacritics(lastToken);

  for (const d of SUGGESTION_DICTIONARY) {
    const dStripped = stripArabicDiacritics(d.arabi);
    const matches =
      modeIndex === 0
        ? d.manglish.startsWith(qLower)
        : modeIndex === 1
          ? d.malayalam.startsWith(lastToken)
          : d.arabi.startsWith(lastToken) ||
            (qStripped.length > 0 && dStripped.startsWith(qStripped));
    if (matches) addUnique(toSuggestionItem(d, opts));
  }

  for (const d of SUGGESTION_DICTIONARY) {
    if (results.length >= maxChips) break;
    const dStripped = stripArabicDiacritics(d.arabi);
    const matches =
      modeIndex === 0
        ? !d.manglish.startsWith(qLower) && d.manglish.includes(qLower)
        : modeIndex === 1
          ? !d.malayalam.startsWith(lastToken) &&
            d.malayalam.includes(lastToken)
          : !d.arabi.startsWith(lastToken) &&
            (d.arabi.includes(lastToken) ||
              (qStripped.length > 0 && dStripped.includes(qStripped)));
    if (matches) addUnique(toSuggestionItem(d, opts));
  }

  return results;
}

export const MANDATORY_TRANSLITERATION_TESTS: Array<{
  malayalam: string;
  expected: string;
}> = [
  { malayalam: 'മലയാളം', expected: 'مَلَيَاضَمْ' },
  { malayalam: 'അറബിമലയാളം', expected: 'اَرَبِمَلَيَاضَمْ' },
  { malayalam: 'അമ്മ', expected: '\u0627\u064E\u0645\u0651\u064E' }, // اَمَّ
  { malayalam: 'പള്ളി', expected: '\u067E\u064E\u0636\u0651\u0650' }, // پَضِّ
  { malayalam: 'കേരളം', expected: 'کٚيڔَضَمْ' },
  { malayalam: 'എന്റെ', expected: 'اٚنْڔٚ' },
  { malayalam: 'അക്ഷരം', expected: 'اَکْۺَڔَمْ' },
  { malayalam: 'വീട്', expected: 'وِيڊْ' },
  { malayalam: 'ദുഃഖം', expected: 'دُهْکَھمْ' },
  { malayalam: 'ഭക്തി', expected: 'بَھکْتِ' },
  { malayalam: 'ഫലം', expected: 'پَھلَمْ' },
  { malayalam: 'ഖാദിം', expected: 'کَھادِمْ' },
  { malayalam: 'ബുദ്ധി', expected: '\u0628\u064F\u062F\u0651\u0650\u06BE' }, // بُدِّھ
  {
    malayalam: 'കൂട്ടുകാർ',
    expected: '\u06A9\u064F\u0648\u068A\u0651\u064F\u06A9\u064E\u0627\u0694\u0652',
  }, // کُوڊُّکَاڔْ
];
