import {
  KeyboardKeyDef,
  getSuggestions,
  manglishToMalayalam,
  transliterateMalayalamToArabiMalayalam,
} from './arabiMalayalamEngine';
import { isCombiningArabicMarkCode } from './arabicHarakatHelper';

export type BoardLang = 'arabiMalayalam' | 'arabic' | 'malayalam' | 'english';

export interface QuickPhrase {
  label: string;
  text: string;
}

export const ARABIC_STUDIO_KEYBOARD_ROWS: KeyboardKeyDef[][] = [
  // Row 1: Core Harakat + Shadda + Sukun + Tanween
  [
    { label: 'ـَ', value: '\u064E', hint: 'Fatha', isDiacritic: true },
    { label: 'ـِ', value: '\u0650', hint: 'Kasra', isDiacritic: true },
    { label: 'ـُ', value: '\u064F', hint: 'Damma', isDiacritic: true },
    { label: 'ـْ', value: '\u0652', hint: 'Sukun', isDiacritic: true },
    { label: 'ـّ', value: '\u0651', hint: 'Shadda', isDiacritic: true },
    { label: 'ـً', value: '\u064B', hint: 'An', isDiacritic: true },
    { label: 'ـٍ', value: '\u064D', hint: 'In', isDiacritic: true },
    { label: 'ـٌ', value: '\u064C', hint: 'Un', isDiacritic: true },
    { label: 'ـٰ', value: '\u0670', hint: 'Alif', isDiacritic: true },
    { label: 'ـٓ', value: '\u0653', hint: 'Madd', isDiacritic: true },
  ],
  // Row 2
  [
    { label: 'ض', value: 'ض', hint: 'd' },
    { label: 'ص', value: 'ص', hint: 's' },
    { label: 'ث', value: 'ث', hint: 'th' },
    { label: 'ق', value: 'ق', hint: 'q' },
    { label: 'ف', value: 'ف', hint: 'f' },
    { label: 'غ', value: 'غ', hint: 'gh' },
    { label: 'ع', value: 'ع', hint: 'a' },
    { label: 'ه', value: 'ه', hint: 'h' },
    { label: 'خ', value: 'خ', hint: 'kh' },
    { label: 'ح', value: 'ح', hint: 'H' },
  ],
  // Row 3
  [
    { label: 'ج', value: 'ج', hint: 'j' },
    { label: 'د', value: 'د', hint: 'd' },
    { label: 'ش', value: 'ش', hint: 'sh' },
    { label: 'س', value: 'س', hint: 's' },
    { label: 'ي', value: 'ي', hint: 'y' },
    { label: 'ب', value: 'ب', hint: 'b' },
    { label: 'ل', value: 'ل', hint: 'l' },
    { label: 'ا', value: 'ا', hint: 'a' },
    { label: 'ت', value: 'ت', hint: 't' },
    { label: 'ن', value: 'ن', hint: 'n' },
  ],
  // Row 4
  [
    { label: 'م', value: 'م', hint: 'm' },
    { label: 'ك', value: 'ك', hint: 'k' },
    { label: 'ط', value: 'ط', hint: 't' },
    { label: 'ظ', value: 'ظ', hint: 'z' },
    { label: 'ز', value: 'ز', hint: 'z' },
    { label: 'و', value: 'و', hint: 'w' },
    { label: 'ة', value: 'ة', hint: 'ah' },
    { label: 'ى', value: 'ى', hint: 'aa' },
    { label: 'ر', value: 'ر', hint: 'r' },
    { label: 'ذ', value: 'ذ', hint: 'dh' },
  ],
  // Row 5
  [
    { label: 'أ', value: 'أ', hint: 'a' },
    { label: 'إ', value: 'إ', hint: 'i' },
    { label: 'آ', value: 'آ', hint: 'aa' },
    { label: 'ؤ', value: 'ؤ', hint: 'u' },
    { label: 'ئ', value: 'ئ', hint: 'i' },
    { label: 'ء', value: 'ء', hint: "'" },
    { label: 'لا', value: 'لا', hint: 'la' },
    { label: 'لأ', value: 'لأ', hint: 'la' },
    { label: 'لإ', value: 'لإ', hint: 'li' },
    { label: 'ـ', value: 'ـ', hint: 'ksh' },
  ],
];

const SUN_LETTERS = new Set([
  'ت', 'ث', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ل', 'ن',
]);

const PHRASE_LEXICON: Record<string, string> = {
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
  'ما شاء الله': 'مَا شَاءَ اللّٰهِ',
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

const WORD_LEXICON: Record<string, string> = {
  بسم: 'بِسْمِ',
  الله: 'اللّٰهُ',
  لله: 'لِلّٰهِ',
  بالله: 'بِاللّٰهِ',
  اللهم: 'اللّٰهُمَّ',
  الرحمن: 'الرَّحْمٰنِ',
  الرحيم: 'الرَّحِيمِ',
  السلام: 'السَّلَامُ',
  سلام: 'سَلَامٌ',
  عليكم: 'عَلَيْكُمْ',
  ورحمة: 'وَرَحْمَةُ',
  رحمة: 'رَحْمَةٌ',
  وبركاته: 'وَبَرَكَاتُهُ',
  بركة: 'بَرَكَةٌ',
  الحمد: 'الْحَمْدُ',
  حمد: 'حَمْدٌ',
  رب: 'رَبِّ',
  العالمين: 'الْعَالَمِينَ',
  سبحان: 'سُبْحَانَ',
  اكبر: 'أَكْبَرُ',
  استغفر: 'أَسْتَغْفِرُ',
  العظيم: 'الْعَظِيمِ',
  الكريم: 'الْكَرِيمِ',
  المجيد: 'الْمَجِيدِ',
  محمد: 'مُحَمَّدٌ',
  رسول: 'رَسُولُ',
  نبي: 'نَبِيٌّ',
  النبي: 'النَّبِيُّ',
  القران: 'الْقُرْآنُ',
  قران: 'قُرْآنٌ',
  سورة: 'سُورَةُ',
  اية: 'آيَةٌ',
  ايات: 'آيَاتٌ',
  حديث: 'حَدِيثٌ',
  الحديث: 'الْحَدِيثُ',
  تجويد: 'تَجْوِيدٌ',
  تفسير: 'تَفْسِيرٌ',
  فقه: 'فِقْهٌ',
  عقيدة: 'عَقِيدَةٌ',
  اسلام: 'إِسْلَامٌ',
  الاسلام: 'الْإِسْلَامُ',
  ايمان: 'إِيمَانٌ',
  الايمان: 'الْإِيمَانُ',
  احسان: 'إِحْسَانٌ',
  تقوى: 'تَقْوَى',
  صلاة: 'صَلَاةٌ',
  الصلاة: 'الصَّلَاةُ',
  زكاة: 'زَكَاةٌ',
  صوم: 'صَوْمٌ',
  حج: 'حَجٌّ',
  وضوء: 'وُضُوءٌ',
  دعاء: 'دُعَاءٌ',
  الدعاء: 'الدُّعَاءُ',
  امين: 'آمِين',
  ذكر: 'ذِكْرٌ',
  تسبيح: 'تَسْبِيحٌ',
  شكر: 'شُكْرٌ',
  شكرا: 'شُكْرًا',
  صبر: 'صَبْرٌ',
  توبة: 'تَوْبَةٌ',
  هداية: 'هِدَايَةٌ',
  نور: 'نُورٌ',
  خير: 'خَيْرٌ',
  خيرا: 'خَيْرًا',
  مسجد: 'مَسْجِدٌ',
  المسجد: 'الْمَسْجِدُ',
  مدرسة: 'مَدْرَسَةٌ',
  المدرسة: 'الْمَدْرَسَةُ',
  جمعة: 'جُمُعَةٌ',
  الجمعة: 'الْجُمُعَةُ',
  رمضان: 'رَمَضَانُ',
  عيد: 'عِيدٌ',
  جنة: 'جَنَّةٌ',
  الجنة: 'الْجَنَّةُ',
  علم: 'عِلْمٌ',
  العلم: 'الْعِلْمُ',
  كتاب: 'كِتَابٌ',
  الكتاب: 'الْكِتَابُ',
  قلم: 'قَلَمٌ',
  درس: 'دَرْسٌ',
  معلم: 'مُعَلِّمٌ',
  استاذ: 'أُسْتَاذٌ',
  طالب: 'طَالِبٌ',
  طلاب: 'طُلَّابٌ',
  سنة: 'سُنَّةٌ',
  السنة: 'السُّنَّةُ',
  دين: 'دِينٌ',
  الدين: 'الدِّينُ',
  دنيا: 'دُنْيَا',
  الدنيا: 'الدُّنْيَا',
  اخرة: 'آخِرَةٌ',
  مغفرة: 'مَغْفِرَةٌ',
  شفاء: 'شِفَاءٌ',
  توفيق: 'تَوْفِيقٌ',
  صدق: 'صِدْقٌ',
  حق: 'حَقٌّ',
  الحق: 'الْحَقُّ',
  قلب: 'قَلْبٌ',
  روح: 'رُوحٌ',
  عمل: 'عَمَلٌ',
  صالح: 'صَالِحٌ',
  صلى: 'صَلَّى',
  سلم: 'سَلَّمَ',
  رضي: 'رَضِيَ',
  تعالى: 'تَعَالَى',
  جزاك: 'جَزَاكَ',
  جزاكم: 'جَزَاكُمُ',
  بارك: 'بَارَكَ',
  عليه: 'عَلَيْهِ',
  عليها: 'عَلَيْهَا',
  عنه: 'عَنْهُ',
  عنها: 'عَنْهَا',
  في: 'فِي',
  من: 'مِنْ',
  الى: 'إِلَى',
  على: 'عَلَى',
  عن: 'عَنْ',
  مع: 'مَعَ',
  بين: 'بَيْنَ',
  عند: 'عِنْدَ',
  بعد: 'بَعْدَ',
  قبل: 'قَبْلَ',
  تحت: 'تَحْتَ',
  فوق: 'فَوْقَ',
  امام: 'أَمَامَ',
  خلف: 'خَلْفَ',
  هذا: 'هٰذَا',
  هذه: 'هٰذِهِ',
  ذلك: 'ذٰلِكَ',
  تلك: 'تِلْكَ',
  هو: 'هُوَ',
  هي: 'هِيَ',
  هم: 'هُمْ',
  انا: 'أَنَا',
  نحن: 'نَحْنُ',
  انت: 'أَنْتَ',
  انتم: 'أَنْتُمْ',
  كل: 'كُلُّ',
  بعض: 'بَعْضُ',
  غير: 'غَيْرُ',
  مثل: 'مِثْلُ',
  كان: 'كَانَ',
  يكون: 'يَكُونُ',
  قال: 'قَالَ',
  يقول: 'يَقُولُ',
  كتب: 'كَتَبَ',
  يكتب: 'يَكْتُبُ',
  قرا: 'قَرَأَ',
  يقرا: 'يَقْرَأُ',
  تعلم: 'تَعَلَّمَ',
  فهم: 'فَهِمَ',
  يوم: 'يَوْمٌ',
  اليوم: 'الْيَوْمَ',
  ليلة: 'لَيْلَةٌ',
  شهر: 'شَهْرٌ',
  بيت: 'بَيْتٌ',
  باب: 'بَابٌ',
  ماء: 'مَاءٌ',
  اسم: 'اِسْمٌ',
  كلمة: 'كَلِمَةٌ',
  جملة: 'جُمْلَةٌ',
  صفحة: 'صَفْحَةٌ',
  ان: 'إِنْ',
  ما: 'مَا',
  لا: 'لَا',
  الا: 'إِلَّا',
  شاء: 'شَاءَ',
  وبحمده: 'وَبِحَمْدِهِ',
  فيك: 'فِيكَ',
  حول: 'حَوْلَ',
  قوة: 'قُوَّةَ',
  مليالم: 'مَلَيَاضَمْ',
  عربي: 'اَرَبِي',
  كيرض: 'کٚيڔَضَمْ',
  پضي: 'پَضِّ',
  ويڊ: 'وِيڊْ',
  ناڊ: 'نَاڊْ',
  استاد: 'اُسْتَاذْ',
  کتاب: 'کِتَابْ',
  منسل: 'مَنْسِلْ',
  پستکم: 'پُسْتَکَمْ',
  ودياليم: 'وِدْيَالَيَمْ',
  سنتوۺم: 'سَنْتٛوۺَمْ',
  نندي: 'نَنْدِ',
  انر: 'اٚنْڔٚ',
  ننر: 'نِنْڔٚ',
};

function stripArabicMarks(input: string): string {
  return Array.from(input)
    .filter((ch) => !isCombiningArabicMarkCode(ch.codePointAt(0) ?? 0))
    .join('');
}

function normalizeLookupKey(word: string): string {
  return stripArabicMarks(word)
    .replace(/[أإآ]/g, 'ا')
    .replace(/ى/g, 'ي')
    .trim();
}

function isArabicBaseLetter(ch: string): boolean {
  const code = ch.codePointAt(0) ?? 0;
  return (
    (code >= 0x0620 && code <= 0x064a) ||
    (code >= 0x066e && code <= 0x06d5 && code !== 0x0670) ||
    (code >= 0x06ee && code <= 0x06ff) ||
    (code >= 0x0750 && code <= 0x077f) ||
    (code >= 0x08a0 && code <= 0x08cf)
  );
}

function hasAnyHarakat(text: string): boolean {
  return Array.from(text).some((ch) => isCombiningArabicMarkCode(ch.codePointAt(0) ?? 0));
}

function applyMorphologicalHarakat(bareWord: string, isArabiMalayalam: boolean): string {
  const chars = Array.from(bareWord);
  if (chars.length === 0) return bareWord;
  let out = '';
  let i = 0;

  if (chars.length >= 4 && (chars[0] === 'و' || chars[0] === 'ف') && chars[1] === 'ا' && chars[2] === 'ل') {
    out += `${chars[0]}\u064E`;
    i = 1;
  } else if (chars.length >= 4 && chars[0] === 'ب' && chars[1] === 'ا' && chars[2] === 'ل') {
    out += 'بِ';
    i = 1;
  } else if (chars.length >= 3 && chars[0] === 'ل' && chars[1] === 'ل') {
    out += 'لِ';
    i = 1;
  }

  if (i + 2 < chars.length && chars[i] === 'ا' && chars[i + 1] === 'ل') {
    const after = chars[i + 2];
    out += 'ا';
    if (SUN_LETTERS.has(after)) {
      out += `ل${after}\u0651\u064E`;
      i += 3;
    } else {
      out += 'ل\u0652';
      i += 2;
    }
  }

  while (i < chars.length) {
    const ch = chars[i];
    const next = i + 1 < chars.length ? chars[i + 1] : null;
    const isFirst = i === 0;
    const isLast = i === chars.length - 1;

    if (ch === '\u06BE' || ch === 'ة') {
      out += ch;
      i++;
      continue;
    }

    if (ch === 'ا' || ch === 'أ' || ch === 'إ' || ch === 'آ' || ch === 'ى') {
      if (isFirst) {
        if (ch === 'أ') out += 'أ\u064E';
        else if (ch === 'إ') out += 'إ\u0650';
        else if (ch === 'ا' && chars.length >= 4 && chars[1] === 'س' && chars[2] === 'ت') out += 'ا\u0650';
        else out += ch;
      } else {
        out += ch;
      }
      i++;
      continue;
    }

    if ((ch === 'و' || ch === 'ي') && !isFirst && !isLast) {
      out += ch;
      i++;
      continue;
    }

    out += ch;
    const effectiveNext =
      next === '\u06BE' && i + 2 < chars.length ? chars[i + 2] : next;

    if (effectiveNext === 'ا' || effectiveNext === 'ى' || effectiveNext === 'ة') {
      out += '\u064E';
    } else if (effectiveNext === 'ي' && i + 1 < chars.length - 1) {
      out += '\u0650';
    } else if (effectiveNext === 'و' && i + 1 < chars.length - 1) {
      out += '\u064F';
    } else if (isLast) {
      if (isArabiMalayalam || (ch !== 'ي' && ch !== 'و')) {
        out += '\u0652';
      }
    } else {
      out += '\u064E';
    }
    i++;
  }

  return out;
}

export function autoVocalizeHarakat(input: string, isArabiMalayalam = false): string {
  if (!input.trim()) return input;

  const normalizedWhole = normalizeLookupKey(input.replace(/\s+/g, ' '));
  for (const [k, v] of Object.entries(PHRASE_LEXICON)) {
    if (normalizeLookupKey(k) === normalizedWhole) {
      return v;
    }
  }

  let working = input;
  if (!hasAnyHarakat(working)) {
    for (const [k, v] of Object.entries(PHRASE_LEXICON)) {
      const kNorm = normalizeLookupKey(k);
      if (normalizedWhole.includes(kNorm)) {
        const parts = working.split(/(\s+)/);
        const keyWords = k.split(' ');
        const wordIndices: number[] = [];
        for (let i = 0; i < parts.length; i++) {
          if (parts[i].trim()) wordIndices.push(i);
        }
        for (let start = 0; start <= wordIndices.length - keyWords.length; start++) {
          let ok = true;
          for (let j = 0; j < keyWords.length; j++) {
            if (normalizeLookupKey(parts[wordIndices[start + j]]) !== normalizeLookupKey(keyWords[j])) {
              ok = false;
              break;
            }
          }
          if (ok) {
            parts.splice(
              wordIndices[start],
              wordIndices[start + keyWords.length - 1] - wordIndices[start] + 1,
              v
            );
            working = parts.join('');
            break;
          }
        }
      }
    }
  }

  const tokens = working.split(/(\s+)/);
  return tokens
    .map((tok) => {
      if (!tok.trim()) return tok;
      const m = /^([^\u0600-\u08FF]*)(.+?)([^\u0600-\u08FF]*)$/.exec(tok);
      if (!m) return tok;
      const [, lead, core, trail] = m;
      const chars = Array.from(core);
      const baseCount = chars.filter(isArabicBaseLetter).length;
      if (baseCount === 0) return tok;
      const markCount = chars.filter((c) => isCombiningArabicMarkCode(c.codePointAt(0) ?? 0)).length;
      if (markCount >= Math.ceil(baseCount / 2) && markCount > 0) return tok;

      const bare = stripArabicMarks(core);
      const direct = WORD_LEXICON[bare] ?? WORD_LEXICON[normalizeLookupKey(core)];
      if (direct) return `${lead}${direct}${trail}`;
      return `${lead}${applyMorphologicalHarakat(bare, isArabiMalayalam)}${trail}`;
    })
    .join('');
}

export const QUICK_PHRASES: Record<BoardLang, QuickPhrase[]> = {
  arabiMalayalam: [
    { label: 'ബിസ്മില്ലാഹ്', text: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ' },
    { label: 'സലാം', text: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ' },
    { label: 'അൽഹംദുലില്ലാഹ്', text: 'الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ' },
    { label: 'അറബിമലയാളം', text: 'اَرَبِمَلَيَاضَمْ' },
    { label: 'ഇൻഷാഅല്ലാഹ്', text: 'إِنْ شَاءَ اللّٰهُ' },
    { label: 'മാഷാഅല്ലാഹ്', text: 'مَا شَاءَ اللّٰهُ' },
    { label: 'സുഖമാണോ?', text: 'سُکَھمَاڹٛو؟' },
    { label: 'പഠിക്കാം', text: 'نَمُکْ پَڊِھکَّامْ' },
  ],
  arabic: [
    { label: 'بِسْمِ اللّٰهِ', text: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ' },
    { label: 'السَّلَامُ عَلَيْكُمْ', text: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ' },
    { label: 'الْحَمْدُ لِلّٰهِ', text: 'الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِينَ' },
    { label: 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ', text: 'صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ' },
    { label: 'سُبْحَانَ اللّٰهِ', text: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ' },
    { label: 'إِنْ شَاءَ اللّٰهُ', text: 'إِنْ شَاءَ اللّٰهُ' },
    { label: 'جَزَاكَ اللّٰهُ خَيْرًا', text: 'جَزَاكَ اللّٰهُ خَيْرًا' },
    { label: 'آمِين', text: 'آمِينَ يَا رَبَّ الْعَالَمِينَ' },
  ],
  malayalam: [
    { label: 'ബിസ്മില്ലാഹ്', text: 'ബിസ്മില്ലാഹി റഹ്മാനി റഹീം' },
    { label: 'അസ്സലാമു അലൈക്കും', text: 'അസ്സലാമു അലൈക്കും വറഹ്മത്തുല്ലാഹി വബറകാതുഹു' },
    { label: 'അൽഹംദുലില്ലാഹ്', text: 'അൽഹംദുലില്ലാഹ്' },
    { label: 'ഇൻഷാഅല്ലാഹ്', text: 'ഇൻഷാഅല്ലാഹ്' },
    { label: 'മാഷാഅല്ലാഹ്', text: 'മാഷാഅല്ലാഹ്' },
    { label: 'സുഖമാണോ?', text: 'സുഖമാണോ?' },
    { label: 'വായിക്കാം', text: 'നമുക്ക് ഒരുമിച്ച് പഠിക്കാം' },
    { label: 'നന്ദി', text: 'വളരെ നന്ദി' },
  ],
  english: [
    { label: 'Bismillah', text: 'Bismillahir Rahmanir Rahim' },
    { label: 'Salam', text: 'Assalamu Alaikum Warahmatullahi Wabarakatuh' },
    { label: 'Alhamdulillah', text: 'Alhamdulillah Rabbil Alamin' },
    { label: 'InshaAllah', text: 'InshaAllah' },
    { label: 'JazakAllahu Khayran', text: 'JazakAllahu Khayran' },
    { label: 'Lesson Notes', text: 'Lesson Notes:' },
    { label: 'Summary', text: 'Key Summary:' },
    { label: 'Ameen', text: 'Ameen Ya Rabbal Alamin' },
  ],
};

const ARABIC_WORDS = [
  'بِسْمِ', 'اللّٰهِ', 'الرَّحْمٰنِ', 'الرَّحِيمِ', 'السَّلَامُ', 'عَلَيْكُمْ',
  'وَرَحْمَةُ', 'وَبَرَكَاتُهُ', 'الْحَمْدُ', 'لِلّٰهِ', 'رَبِّ', 'الْعَالَمِينَ',
  'سُبْحَانَ', 'أَكْبَرُ', 'أَسْتَغْفِرُ', 'الْقُرْآنُ', 'سُورَةُ', 'آيَةٌ',
  'حَدِيثٌ', 'تَجْوِيدٌ', 'صَلَّى', 'عَلَيْهِ', 'وَسَلَّمَ', 'مُحَمَّدٌ',
  'مَسْجِدٌ', 'مَدْرَسَةٌ', 'كِتَابٌ', 'عِلْمٌ', 'قَلَمٌ', 'دَرْسٌ',
  'دُعَاءٌ', 'آمِين', 'خَيْرًا', 'شُكْرًا', 'إِنْ', 'شَاءَ', 'مَا',
  'جُمُعَةٌ', 'رَمَضَانُ', 'إِسْلَامٌ', 'إِيمَانٌ', 'صَلَاةٌ',
];

const MALAYALAM_WORDS = [
  'അസ്സലാമു', 'അലൈക്കും', 'ബിസ്മില്ലാഹ്', 'അൽഹംദുലില്ലാഹ്', 'ഇൻഷാഅല്ലാഹ്',
  'മാഷാഅല്ലാഹ്', 'സുബ്ഹാനല്ലാഹ്', 'ഖുർആൻ', 'സൂറത്ത്', 'ആയത്ത്', 'ഹദീസ്',
  'തജ്‌വീദ്', 'ദുആ', 'നമസ്കാരം', 'മസ്ജിദ്', 'മദ്രസ', 'ഉസ്താദ്', 'കിതാബ്',
  'മലയാളം', 'അറബിമലയാളം', 'കേരളം', 'പഠിക്കാം', 'എഴുതാം', 'വായിക്കാം',
  'സന്തോഷം', 'നന്ദി', 'സുഖമാണോ', 'കുട്ടികൾ', 'പുസ്തകം', 'വിദ്യാലയം',
];

const ENGLISH_WORDS = [
  'Bismillah', 'Assalamu', 'Alaikum', 'Alhamdulillah', 'SubhanAllah',
  'Allahu', 'Akbar', 'InshaAllah', 'MashaAllah', 'JazakAllahu', 'Khayran',
  'Quran', 'Surah', 'Ayah', 'Tajweed', 'Hadith', 'Salah', 'Dua', 'Ameen',
  'Masjid', 'Madrasa', 'Knowledge', 'Lesson', 'Summary', 'Important',
  'Definition', 'Example', 'Question', 'Answer', 'Homework',
];

const NEXT_PREDICTIONS: Record<string, string[]> = {
  'السَّلَامُ': ['عَلَيْكُمْ', 'وَرَحْمَةُ', 'اللّٰهِ'],
  'بِسْمِ': ['اللّٰهِ', 'الرَّحْمٰنِ', 'الرَّحِيمِ'],
  'الْحَمْدُ': ['لِلّٰهِ', 'رَبِّ', 'الْعَالَمِينَ'],
  'صَلَّى': ['اللّٰهُ', 'عَلَيْهِ', 'وَسَلَّمَ'],
  അസ്സലാമു: ['അലൈക്കും', 'വറഹ്മത്തുല്ലാഹി', 'വബറകാതുഹു'],
  അൽഹംദുലില്ലാഹ്: ['റബ്ബിൽ', 'ആലമീൻ', 'ഇൻഷാഅല്ലാഹ്'],
  നമുക്ക്: ['പഠിക്കാം', 'എഴുതാം', 'വായിക്കാം'],
  Assalamu: ['Alaikum', 'Warahmatullahi', 'Wabarakatuh'],
  Alhamdulillah: ['Rabbil', 'Alamin', 'InshaAllah'],
  JazakAllahu: ['Khayran', 'Kaseeran'],
  Lesson: ['Summary', 'Notes', 'Example'],
};

export function convertPhoneticToArabiMalayalam(input: string): {
  malayalam: string;
  arabiMalayalam: string;
} {
  const trimmed = input.trim();
  if (!trimmed) return { malayalam: '', arabiMalayalam: '' };
  const hasMal = /[\u0D00-\u0D7F]/.test(trimmed);
  const malayalam = hasMal ? trimmed : manglishToMalayalam(trimmed);
  const arabiMalayalam = transliterateMalayalamToArabiMalayalam(malayalam);
  return { malayalam, arabiMalayalam };
}

export function getSmartSuggestionsForLanguage(
  lang: BoardLang,
  contextText: string,
  prefixQuery = ''
): string[] {
  const trimmedQ = prefixQuery.trim();
  const tokens = contextText.trim() ? contextText.trim().split(/\s+/) : [];
  const lastWord = tokens.length > 0 ? tokens[tokens.length - 1] : '';
  const activeQuery = trimmedQ || lastWord;

  if (lang === 'arabiMalayalam') {
    const hasLatin = /[A-Za-z]/.test(activeQuery);
    const hasMal = /[\u0D00-\u0D7F]/.test(activeQuery);
    const modeIndex = hasMal ? 1 : hasLatin ? 0 : 2;
    const items = getSuggestions({
      inputText: !contextText.trim() && !trimmedQ ? '' : trimmedQ || contextText,
      modeIndex,
    });
    return items.map((item) => item.arabi);
  }

  const endsWithSpace = !trimmedQ && /\s$/.test(contextText);
  if (endsWithSpace && lastWord && NEXT_PREDICTIONS[lastWord]) {
    return NEXT_PREDICTIONS[lastWord];
  }

  const pool =
    lang === 'arabic'
      ? ARABIC_WORDS
      : lang === 'malayalam'
      ? MALAYALAM_WORDS
      : ENGLISH_WORDS;

  if (!activeQuery) return pool.slice(0, 8);

  const qLower = activeQuery.toLowerCase();
  const qBare = stripArabicMarks(activeQuery);
  const starts: string[] = [];
  const contains: string[] = [];

  for (const w of pool) {
    const wBare = stripArabicMarks(w);
    if (lang === 'english') {
      if (w.toLowerCase().startsWith(qLower)) starts.push(w);
      else if (w.toLowerCase().includes(qLower)) contains.push(w);
    } else {
      if (w.startsWith(activeQuery) || (qBare && wBare.startsWith(qBare))) starts.push(w);
      else if (w.includes(activeQuery) || (qBare && wBare.includes(qBare))) contains.push(w);
    }
  }

  const merged = [...starts, ...contains];
  return (merged.length > 0 ? merged : pool).slice(0, 8);
}
