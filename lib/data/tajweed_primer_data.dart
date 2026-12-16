import 'package:flutter/material.dart';

class TajweedPrimerText {
  final String en;
  final String ml;

  const TajweedPrimerText({
    required this.en,
    required this.ml,
  });

  String forLang(String expLang) => expLang == 'ml' ? ml : en;
}

sealed class TajweedPrimerBlock {
  const TajweedPrimerBlock();
}

class TajweedParagraphBlock extends TajweedPrimerBlock {
  final TajweedPrimerText? heading;
  final TajweedPrimerText body;

  const TajweedParagraphBlock({
    this.heading,
    required this.body,
  });
}

class TajweedCalloutBlock extends TajweedPrimerBlock {
  final TajweedPrimerText title;
  final List<TajweedPrimerText> points;
  final bool isWarning;

  const TajweedCalloutBlock({
    required this.title,
    required this.points,
    this.isWarning = false,
  });
}

class TajweedRulePoint {
  final String? badgeAr;
  final TajweedPrimerText? label;
  final TajweedPrimerText description;
  final List<String> examplesAr;

  const TajweedRulePoint({
    this.badgeAr,
    this.label,
    required this.description,
    this.examplesAr = const [],
  });
}

class TajweedRuleGroupBlock extends TajweedPrimerBlock {
  final TajweedPrimerText title;
  final List<TajweedRulePoint> items;

  const TajweedRuleGroupBlock({
    required this.title,
    required this.items,
  });
}

class TajweedMakharijRow {
  final String letterAr;
  final TajweedPrimerText articulation;
  final String exampleAr;

  const TajweedMakharijRow({
    required this.letterAr,
    required this.articulation,
    required this.exampleAr,
  });
}

class TajweedMakharijTableBlock extends TajweedPrimerBlock {
  final TajweedPrimerText? caption;
  final List<TajweedMakharijRow> rows;

  const TajweedMakharijTableBlock({
    this.caption,
    required this.rows,
  });
}

class TajweedWaqfRow {
  final String symbolAr;
  final TajweedPrimerText label;
  final TajweedPrimerText meaning;

  const TajweedWaqfRow({
    required this.symbolAr,
    required this.label,
    required this.meaning,
  });
}

class TajweedWaqfTableBlock extends TajweedPrimerBlock {
  final TajweedPrimerText? caption;
  final List<TajweedWaqfRow> rows;

  const TajweedWaqfTableBlock({
    this.caption,
    required this.rows,
  });
}

class TajweedPrimerChapter {
  final String id;
  final TajweedPrimerText badge;
  final TajweedPrimerText title;
  final TajweedPrimerText subtitle;
  final String? arabicTitle;
  final Color accentLight;
  final Color accentDark;
  final List<TajweedPrimerBlock> blocks;

  const TajweedPrimerChapter({
    required this.id,
    required this.badge,
    required this.title,
    required this.subtitle,
    this.arabicTitle,
    required this.accentLight,
    required this.accentDark,
    required this.blocks,
  });

  Color accentFor(bool isDark) => isDark ? accentDark : accentLight;
}

class TajweedPrimerData {
  const TajweedPrimerData._();

  static const List<TajweedPrimerChapter> chapters = [
    // -------------------------------------------------------------------------
    // INTRODUCTION
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'intro',
      badge: TajweedPrimerText(en: 'Intro', ml: 'ആമുഖം'),
      arabicTitle: 'آدَابُ التِّلَاوَةِ',
      title: TajweedPrimerText(
        en: 'Etiquettes of Recitation & Core Foundations',
        ml: 'ഖുർആൻ പാരായണ മര്യാദകളും അടിസ്ഥാന നിയമങ്ങളും',
      ),
      subtitle: TajweedPrimerText(
        en: 'Wudu, Isti’adhah, Basmalah, 3 Golden Rules & Harakat',
        ml: 'വുളൂ, അഊദു-ബിസ്മി, 3 പ്രധാന നിയമങ്ങൾ, ഹറകത്തുകൾ',
      ),
      accentLight: Color(0xFF0B6B4F),
      accentDark: Color(0xFF34D399),
      blocks: [
        TajweedParagraphBlock(
          body: TajweedPrimerText(
            en: 'The Holy Quran is a mercy and book of guidance for humanity, meant to purify human life and lead toward the pleasure of Allah. Reciting it is an act of immense reward—every word carries blessing—and it should be recited with reverence rather than casually like an ordinary book.',
            ml: 'മനുഷ്യലോകത്തിനുള്ള കാരുണ്യവും മാർഗദർശക ഗ്രന്ഥവുമാണ് വിശുദ്ധ ഖുർആൻ. മനുഷ്യജീവിതത്തെ സംസ്കരിക്കുകയും ദൈവികപൊരുത്തത്തിലേക്ക് നയിക്കുകയുമാണ് ഖുർആന്റെ അടിസ്ഥാന ലക്ഷ്യം. ഖുർആൻ സാധാരണ പുസ്തകങ്ങൾ വായിക്കുന്ന ലാഘവത്തോടെ വായിക്കാതെ ആദരവോടും ഭക്തിയോടും കൂടിയാണ് പാരായണം ചെയ്യേണ്ടത്.',
          ),
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Etiquettes (Adab) of Recitation',
            ml: 'പാരായണ മര്യാദകൾ',
          ),
          items: [
            TajweedRulePoint(
              description: TajweedPrimerText(
                en: 'Maintain physical purity and perform Wudu before touching and reciting the Mushaf.',
                ml: 'ശരീരവും വസ്ത്രവും വൃത്തിയായിരിക്കലും വുളൂവോടുകൂടി പാരായണം ചെയ്യലും പ്രധാനമാണ്.',
              ),
            ),
            TajweedRulePoint(
              badgeAr: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
              description: TajweedPrimerText(
                en: 'Seek refuge in Allah from Shaytan (Isti’adhah) before starting, then begin with Basmalah.',
                ml: 'പാരായണം തുടങ്ങുന്നതിന് മുമ്പ് പിശാചിൽ നിന്ന് ശരണം തേടുകയും (അഊദു) തുടർന്ന് ബിസ്മി ഓതുകയും വേണം.',
              ),
              examplesAr: ['بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'],
            ),
            TajweedRulePoint(
              description: TajweedPrimerText(
                en: 'Recite with humility knowing it is the Speech of Allah; avoid interruptions, unnecessary talk, or rushing, and recite clearly in a pleasant voice.',
                ml: 'ഇത് അല്ലാഹുവിന്റെ വചനമാണെന്ന ബോധത്തോടും ഭക്തിയോടും കൂടി പാരായണം ചെയ്യുക. പാരായണത്തിനിടയിൽ സംസാരിക്കുകയോ അശ്രദ്ധ കാണിക്കുകയോ ചെയ്യാതെ തജ്‌വീദ് പാലിച്ച് ഈണത്തിൽ ഓതുക.',
              ),
            ),
          ],
        ),
        TajweedCalloutBlock(
          title: TajweedPrimerText(
            en: '3 Essential Rules for Accurate Recitation',
            ml: 'ഖുർആൻ ശരിയായി ഓതാൻ ശ്രദ്ധിക്കേണ്ട 3 കാര്യങ്ങൾ',
          ),
          points: [
            TajweedPrimerText(
              en: '1. Observe every letter and its vowel sign (Harakat) carefully before pronouncing.',
              ml: '1. ഓരോ അക്ഷരവും അതിന്റെ ഹറകത്തുകളും (ചിഹ്നങ്ങളും) കൃത്യമായി നോക്കി ഉച്ചരിക്കുക.',
            ),
            TajweedPrimerText(
              en: '2. Never stretch a short vowel into a long one, and never shorten a letter that requires elongation (Madd).',
              ml: '2. നീട്ടേണ്ട അക്ഷരം നീട്ടാതിരിക്കുകയോ, നീട്ടേണ്ടാത്ത അക്ഷരം നീട്ടി ഓതുകയോ ചെയ്യരുത്.',
            ),
            TajweedPrimerText(
              en: '3. Pronounce every Arabic letter clearly from its true articulation point (Makhraj).',
              ml: '3. ഓരോ അക്ഷരവും അതിന്റെ ശരിയായ ഉച്ചാരണസ്ഥാനത്ത് (മഖ്റജ്) നിന്ന് വ്യക്തമായി ഉച്ചരിക്കുക.',
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Vowels (Harakat) & Sukoon',
            ml: 'ഹറകത്തുകളും സുകൂനും',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ـَ',
              label: TajweedPrimerText(en: 'Fathah', ml: 'ഫത്ഹ്'),
              description: TajweedPrimerText(
                en: 'Short open "a" sound above the letter (not stretched).',
                ml: 'അക്ഷരത്തിന് മുകളിൽ വരുന്ന ചെറിയ "അ" ശബ്ദം (നീട്ടരുത്).',
              ),
              examplesAr: ['بَ', 'كَتَبَ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـِ',
              label: TajweedPrimerText(en: 'Kasrah', ml: 'കസ്ർ'),
              description: TajweedPrimerText(
                en: 'Short crisp "i" sound below the letter (not stretched).',
                ml: 'അക്ഷരത്തിന് താഴെ വരുന്ന ചെറിയ "ഇ" ശബ്ദം (നീട്ടരുത്).',
              ),
              examplesAr: ['بِ', 'عَلِمَ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـُ',
              label: TajweedPrimerText(en: 'Dammah', ml: 'ളമ്മ്'),
              description: TajweedPrimerText(
                en: 'Short rounded "u" sound above the letter (not stretched).',
                ml: 'അക്ഷരത്തിന് മുകളിൽ വരുന്ന ചെറിയ "ഉ" ശബ്ദം (നീട്ടരുത്).',
              ),
              examplesAr: ['بُ', 'كُتُبٌ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـْ',
              label: TajweedPrimerText(en: 'Sukoon', ml: 'സുകൂൻ'),
              description: TajweedPrimerText(
                en: 'Vowelless consonant stop; links cleanly from the previous vowel.',
                ml: 'അക്ഷരത്തെ നിറുത്തി ഉച്ചരിക്കാനുള്ള അടയാളം; തൊട്ടുമുമ്പുള്ള ഹറകത്തുമായി ചേർത്ത് വായിക്കുന്നു.',
              ),
              examplesAr: ['مَنْ', 'قُلْ', 'بَلْ'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 1: MAKHARIJ (28 LETTERS)
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_1',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'مَخَارِجُ الحُرُوفِ',
      title: TajweedPrimerText(
        en: 'Articulation Points (Makharij al-Huruf)',
        ml: 'അക്ഷരങ്ങളുടെ ഉച്ചാരണസ്ഥാനങ്ങൾ (മഖ്റജുകൾ)',
      ),
      subtitle: TajweedPrimerText(
        en: 'Clear pronunciation & complete 28-letter articulation table',
        ml: 'ഓരോ അക്ഷരവും കൃത്യമായി ഉച്ചരിക്കാനുള്ള 28 അക്ഷര പട്ടിക',
      ),
      accentLight: Color(0xFF1E5F8A),
      accentDark: Color(0xFF60A5FA),
      blocks: [
        TajweedParagraphBlock(
          body: TajweedPrimerText(
            en: 'In Arabic, changing the sound of a letter can completely alter the meaning of a word (for example, قَلْب means heart while كَلْب means dog). Every letter must emerge from its proper zone—throat, tongue, palate, lips, or nasal cavity—without substituting local sounds.',
            ml: 'തൊണ്ട, നാവ്, മേലണ്ണാക്ക്, ചുണ്ടുകൾ, മൂക്ക് തുടങ്ങിയ സ്ഥാനങ്ങളിൽ നിന്നാണ് അറബി അക്ഷരങ്ങൾ ഉച്ചരിക്കപ്പെടുന്നത്. ഉച്ചാരണസ്ഥാനം തെറ്റിയാൽ അർത്ഥം തന്നെ മാറിപ്പോകാം. സമാനമായ അക്ഷരങ്ങൾ (ഉദാ: ت/ط, د/ض, ذ/ز/ظ, س/ص/ث, ح/هـ, ع/ء) തമ്മിൽ വേർതിരിച്ച് കൃത്യമായി ഉച്ചരിക്കണം.',
          ),
        ),
        TajweedMakharijTableBlock(
          caption: TajweedPrimerText(
            en: '28 Arabic Letters & Articulation Points',
            ml: '28 അറബി അക്ഷരങ്ങളും ഉച്ചാരണസ്ഥാനങ്ങളും',
          ),
          rows: [
            TajweedMakharijRow(
              letterAr: 'أ / ء',
              articulation: TajweedPrimerText(
                en: 'Deepest throat (Aqsa al-Halq); clear glottal stop.',
                ml: 'തൊണ്ടയുടെ അടിഭാഗത്തു നിന്ന് വ്യക്തമായി ഉച്ചരിക്കുക.',
              ),
              exampleAr: 'أَنعَمْتَ · يَأْكُلُونَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ب',
              articulation: TajweedPrimerText(
                en: 'Pressing both lips together cleanly.',
                ml: 'ഇരു ചുണ്ടുകളും ചേർത്തുപിടിച്ച് ഉച്ചരിക്കുക.',
              ),
              exampleAr: 'بِسْمِ · رَبِّ',
            ),
            TajweedMakharijRow(
              letterAr: 'ت',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue against roots of upper front incisors (soft "t").',
                ml: 'നാവിന്റെ അഗ്രം മുകളിലെ മുൻപല്ലുകളുടെ കടഭാഗത്ത് തട്ടി മൃദുവായി.',
              ),
              exampleAr: 'تَبَّتْ · كَتَبَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ث',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue lightly touching edge of upper front teeth.',
                ml: 'നാവിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അറ്റത്ത് മൃദുവായി തൊട്ട്.',
              ),
              exampleAr: 'ثُمَّ · كَثِيرًا',
            ),
            TajweedMakharijRow(
              letterAr: 'ج',
              articulation: TajweedPrimerText(
                en: 'Middle of tongue pressed against upper palate (clean "j").',
                ml: 'നാവിന്റെ മധ്യഭാഗം മേലണ്ണാക്കിൽ തട്ടി ("ജ" വ്യക്തമായി).',
              ),
              exampleAr: 'جَعَلَ · الْجَنَّةِ',
            ),
            TajweedMakharijRow(
              letterAr: 'ح',
              articulation: TajweedPrimerText(
                en: 'Middle throat (Wasat al-Halq); crisp breathy "h" without rasp.',
                ml: 'തൊണ്ടയുടെ മധ്യഭാഗത്തു നിന്ന് ശ്വാസത്തോടെ തെളിമയോടെ.',
              ),
              exampleAr: 'الْحَمْدُ · الرَّحْمَٰنِ',
            ),
            TajweedMakharijRow(
              letterAr: 'خ',
              articulation: TajweedPrimerText(
                en: 'Upper throat (Adna al-Halq); gentle throaty friction.',
                ml: 'തൊണ്ടയുടെ മുകൾഭാഗത്തു നിന്ന് കനപ്പിച്ച് ചെറിയ ഘർഷണത്തോടെ.',
              ),
              exampleAr: 'خَلَقَ · خَيْرٌ',
            ),
            TajweedMakharijRow(
              letterAr: 'د',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue against roots of upper front incisors (clear "d").',
                ml: 'നാവിന്റെ അഗ്രം മുകളിലെ മുൻപല്ലുകളുടെ കടഭാഗത്ത് തട്ടി ("ദ" വ്യക്തമായി).',
              ),
              exampleAr: 'الدِّينِ · قَدْ',
            ),
            TajweedMakharijRow(
              letterAr: 'ذ',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue touching edge of upper front teeth softly (distinct from د & ز).',
                ml: 'നാവിന്റെ അറ്റം മുകളിലെ മുൻപല്ലിന്റെ അറ്റത്ത് മൃദുവായി തൊട്ട് ("ദ", "സ" എന്നിവയിൽ നിന്ന് വ്യത്യസ്തമായി).',
              ),
              exampleAr: 'الَّذِينَ · ذَٰلِكَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ر',
              articulation: TajweedPrimerText(
                en: 'Tip/top edge of tongue tapping upper gum ridge.',
                ml: 'നാവിന്റെ അറ്റത്തിന്റെ മുകൾഭാഗം മുകളിലെ മോണയിൽ തട്ടി.',
              ),
              exampleAr: 'رَبِّ · الرَّحِيمِ',
            ),
            TajweedMakharijRow(
              letterAr: 'ز',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue near lower incisors with sharp buzzing ("z").',
                ml: 'നാവിന്റെ അഗ്രം താഴത്തെ പല്ലിനടുത്ത് വെച്ച് മൂളലോടെ ("Z" ശബ്ദം).',
              ),
              exampleAr: 'أَنزَلْنَا · زَكَاةً',
            ),
            TajweedMakharijRow(
              letterAr: 'س',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue near lower incisors with light crisp "s".',
                ml: 'നാവിന്റെ അറ്റം താഴത്തെ പല്ലിനടുത്ത് വെച്ച് മയത്തിൽ ("സ").',
              ),
              exampleAr: 'النَّاسِ · سَبَّحَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ش',
              articulation: TajweedPrimerText(
                en: 'Middle of tongue raised toward palate with spreading breath ("sh").',
                ml: 'നാവിന്റെ മധ്യഭാഗം മേലണ്ണാക്കിലേക്ക് ഉയർത്തി വായു പരത്തി ("ഷ").',
              ),
              exampleAr: 'الشَّمْسِ · شَيْءٍ',
            ),
            TajweedMakharijRow(
              letterAr: 'ص',
              articulation: TajweedPrimerText(
                en: 'Same front position as س, with back of tongue raised (heavy "s").',
                ml: '‘സ’ യുടെ സ്ഥാനത്ത് നിന്ന് തന്നെ നാവിന്റെ പിൻഭാഗം ഉയർത്തി കനപ്പിച്ച്.',
              ),
              exampleAr: 'الصِّرَاطَ · صَبْرًا',
            ),
            TajweedMakharijRow(
              letterAr: 'ض',
              articulation: TajweedPrimerText(
                en: 'Side edge of tongue pressed against inner upper molars (unique heavy "d").',
                ml: 'നാവിന്റെ ഒരു അരികൊ ഇരു അരികുകളോ മുകളിലെ അണപ്പല്ലുകളുടെ ഉൾവശത്ത് അമർത്തി കനപ്പിച്ച്.',
              ),
              exampleAr: 'الضَّالِّينَ · أَرْضًا',
            ),
            TajweedMakharijRow(
              letterAr: 'ط',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue against upper roots with back of tongue raised (heaviest "t").',
                ml: 'നാവിന്റെ അറ്റം മുകളിലെ പല്ലുകളുടെ കടഭാഗത്തും പിൻഭാഗം മേലണ്ണാക്കിലേക്കും ഉയർത്തി കനപ്പിച്ച്.',
              ),
              exampleAr: 'الطَّامَّةُ · صِرَاطَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ظ',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue on upper incisors edge with back of tongue raised (heavy interdental).',
                ml: 'നാവിന്റെ അറ്റം മുകളിലെ പല്ലിന്റെ അറ്റത്ത് തൊട്ട് പിൻഭാഗം ഉയർത്തി കനപ്പിച്ച് ("ള" അല്ല).',
              ),
              exampleAr: 'الظَّالِمِينَ · عَظِيمٍ',
            ),
            TajweedMakharijRow(
              letterAr: 'ع',
              articulation: TajweedPrimerText(
                en: 'Middle throat cleanly constricted (distinct from ء and غ).',
                ml: 'തൊണ്ടയുടെ മധ്യഭാഗത്ത് നിന്ന് അല്പം അമർത്തി (ء ൽ നിന്നും غ ൽ നിന്നും വ്യത്യസ്തമായി).',
              ),
              exampleAr: 'نَعْبُدُ · الْعَالَمِينَ',
            ),
            TajweedMakharijRow(
              letterAr: 'غ',
              articulation: TajweedPrimerText(
                en: 'Upper throat (Adna al-Halq); voiced soft throat sound.',
                ml: 'തൊണ്ടയുടെ മുകൾഭാഗത്ത് നിന്ന് മൃദുവായി ഗാംഭീര്യത്തോടെ.',
              ),
              exampleAr: 'غَيْرِ · الْمَغْضُوبِ',
            ),
            TajweedMakharijRow(
              letterAr: 'ف',
              articulation: TajweedPrimerText(
                en: 'Inner lower lip touching edge of upper front incisors.',
                ml: 'മുകളിലെ മുൻപല്ലുകളുടെ അറ്റം താഴത്തെ ചുണ്ടിന്റെ ഉൾഭാഗത്ത് തട്ടി.',
              ),
              exampleAr: 'فِي · يَفْعَلُونَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ق',
              articulation: TajweedPrimerText(
                en: 'Deepest back of tongue touching soft palate (deep heavy "q").',
                ml: 'നാവിന്റെ ഏറ്റവും പിൻഭാഗം മേലണ്ണാക്കിന്റെ മൃദുഭാഗത്ത് തട്ടി കനപ്പിച്ച്.',
              ),
              exampleAr: 'قُلْ · الْمُسْتَقِيمَ',
            ),
            TajweedMakharijRow(
              letterAr: 'ك',
              articulation: TajweedPrimerText(
                en: 'Back of tongue slightly forward of ق against palate (clear "k").',
                ml: '‘ഖ്’ ന്റെ സ്ഥാനത്തേക്കാൾ അല്പം മുന്നിൽ മേലണ്ണാക്കിൽ തട്ടി മയത്തിൽ.',
              ),
              exampleAr: 'إِيَّاكَ · كِتَابٌ',
            ),
            TajweedMakharijRow(
              letterAr: 'ل',
              articulation: TajweedPrimerText(
                en: 'Front edge of tongue touching upper front gums ("l").',
                ml: 'നാവിന്റെ മുൻവശം മുകളിലെ പല്ലുകളുടെ മോണയിൽ തട്ടി.',
              ),
              exampleAr: 'لِلَّهِ · قُلْ',
            ),
            TajweedMakharijRow(
              letterAr: 'م',
              articulation: TajweedPrimerText(
                en: 'Closing both lips with gentle nasal resonance.',
                ml: 'ഇരു ചുണ്ടുകളും ചേർത്തുപിടിച്ച് മൂക്കിലൂടെ അല്പം ശബ്ദം കടത്തി.',
              ),
              exampleAr: 'مَالِكِ · مُحَمَّدٌ',
            ),
            TajweedMakharijRow(
              letterAr: 'ن',
              articulation: TajweedPrimerText(
                en: 'Tip of tongue against upper gums with gentle nasal resonance.',
                ml: 'നാവിന്റെ അറ്റം മുകളിലെ മോണയിൽ തട്ടി മൂക്കിലൂടെ ശബ്ദം കടത്തി.',
              ),
              exampleAr: 'نَسْتَعِينُ · مِنَ',
            ),
            TajweedMakharijRow(
              letterAr: 'هـ',
              articulation: TajweedPrimerText(
                en: 'Deepest throat (Aqsa al-Halq); light open breath.',
                ml: 'തൊണ്ടയുടെ ഏറ്റവും അടിഭാഗത്തു നിന്ന് തുറന്ന ശ്വാസത്തോടെ.',
              ),
              exampleAr: 'اهْدِنَا · اللَّهُ',
            ),
            TajweedMakharijRow(
              letterAr: 'و',
              articulation: TajweedPrimerText(
                en: 'Rounding both lips forward smoothly without full closure.',
                ml: 'ഇരു ചുണ്ടുകളും വട്ടത്തിൽ കൂട്ടിപ്പിടിച്ച് ഉച്ചരിക്കുക.',
              ),
              exampleAr: 'وَلَا · يَوْمِ',
            ),
            TajweedMakharijRow(
              letterAr: 'ي',
              articulation: TajweedPrimerText(
                en: 'Middle of tongue raised toward palate without pressing shut.',
                ml: 'നാവിന്റെ മധ്യഭാഗം മേലണ്ണാക്കിലേക്ക് ഉയർത്തി മൃദുലമായി.',
              ),
              exampleAr: 'إِيَّاكَ · يَعْلَمُونَ',
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 2: MADD (ELONGATION)
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_2',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'أَحْكَامُ المَدِّ',
      title: TajweedPrimerText(
        en: 'Elongation Rules (Ahkam al-Madd)',
        ml: 'നീട്ടി ഓതേണ്ട നിയമങ്ങൾ (മദ്ദ്)',
      ),
      subtitle: TajweedPrimerText(
        en: '2, 4–5 & 6 counts, Muqatta’at, Leen, Silah & exceptions',
        ml: 'സ്വാഭാവിക മദ്ദ്, 4–5 ഹറകത്ത്, 6 ഹറകത്ത്, മുഖത്തആത്ത്, സില',
      ),
      accentLight: Color(0xFFB45309),
      accentDark: Color(0xFFFBBF24),
      blocks: [
        TajweedParagraphBlock(
          body: TajweedPrimerText(
            en: 'Madd means lengthening a vowel sound. Its unit is one Harakah (roughly the natural time of pronouncing a single short vowel). The three Madd letters are bare Alif (ا after Fathah), Waw Sakinah (وْ after Dammah), and Ya Sakinah (يْ after Kasrah), along with standing Fathah (ـٰ), inverted Dammah (ـٗ), and standing Kasrah (ـٖ).',
            ml: 'സ്വരത്തെ നീട്ടി ഉച്ചരിക്കുന്നതിനെയാണ് "മദ്ദ്" എന്നു പറയുന്നത്. അക്ഷരങ്ങളുടെ സ്വരവും നീട്ടലും അനുസരിച്ച് 2, 4–5, 6 ഹറകത്തുകൾ എന്നിങ്ങനെ അളവുകൾ വ്യത്യാസപ്പെടുന്നു. മദ്ദിന്റെ അക്ഷരങ്ങൾ മൂന്നാണ്: ഫത്ഹിന് ശേഷം അലിഫ് (ا), ളമ്മിന് ശേഷം സുകൂനുള്ള വാവ് (وْ), കസ്റിന് ശേഷം സുകൂനുള്ള യാഅ് (يْ). കൂടാതെ മുകളിലെ ചെറിയ അലിഫ് (ـٰ), തലതിരിഞ്ഞ ളമ്മ് (ـٗ), താഴത്തെ ചെറിയ അലിഫ് (ـٖ) എന്നിവയും 2 ഹറകത്ത് നീട്ടണം.',
          ),
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: '1. Natural Madd (Madd Tabi’i — 2 Counts)',
            ml: '1. സ്വാഭാവിക മദ്ദ് (മദ്ദ് തബീഈ — 2 ഹറകത്ത്)',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ا · و · ي',
              description: TajweedPrimerText(
                en: 'When ا, وْ, or يْ follows its matching short vowel and has no Hamza or Sukoon after it, stretch cleanly for 2 counts.',
                ml: 'ഫത്ഹിന് ശേഷം (ا), ളമ്മിന് ശേഷം (وْ), കസ്റിന് ശേഷം (يْ) എന്നിവ വന്ന് പിന്നാലെ ഹംസയോ സുകൂനോ ഇല്ലാതിരുന്നാൽ 2 ഹറകത്ത് നീട്ടുക.',
              ),
              examplesAr: ['قَالَ', 'يَقُولُ', 'قِيلَ', 'نُوحِيهَا', 'آمَنُوا'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـٰ · ـٗ · ـٖ',
              description: TajweedPrimerText(
                en: 'Standing vertical Fathah, inverted Dammah, and standing Kasrah are also stretched for 2 counts.',
                ml: 'കുത്തനെയുള്ള ഫത്ഹ്, തലതിരിഞ്ഞ ളമ്മ്, കുത്തനെയുള്ള കസ്ർ എന്നിവയും 2 ഹറകത്ത് നീട്ടുക.',
              ),
              examplesAr: ['الرَّحْمَٰنِ', 'ذَٰلِكَ', 'وَمَلَائِكَتِهِ', 'إِيَّاكَ'],
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: '2. Madd with Hamza (Muttasil & Munfasil — 4 to 5 Counts)',
            ml: '2. ഹംസയോടുകൂടിയ മദ്ദ് (4 മുതൽ 5 ഹറകത്ത് വരെ)',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ـٓ + ء',
              label: TajweedPrimerText(
                en: 'Madd Muttasil (Same Word)',
                ml: 'മദ്ദ് മുത്തസ്വിൽ (ഒരേ പദത്തിൽ)',
              ),
              description: TajweedPrimerText(
                en: 'When a Madd letter is followed by Hamza (ء) inside the same word, stretch obligatorily for 4–5 counts.',
                ml: 'മദ്ദിന്റെ അക്ഷരത്തിന് ശേഷം അതേ പദത്തിൽ ഹംസ (ء) വന്നാൽ നിർബന്ധമായും 4–5 ഹറകത്ത് നീട്ടണം.',
              ),
              examplesAr: ['مَآءً', 'السَّمَآءِ', 'سُوءَ', 'قُرُوءٍ', 'سِيٓئَتْ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـٓ # أ',
              label: TajweedPrimerText(
                en: 'Madd Munfasil (Across Words)',
                ml: 'മദ്ദ് മുൻഫസ്വിൽ (അടുത്ത പദത്തിന്റെ തുടക്കത്തിൽ)',
              ),
              description: TajweedPrimerText(
                en: 'When a Madd letter ends a word and the next word begins with Hamza (أ/إ), stretch 4–5 counts in Hafs recitation.',
                ml: 'മദ്ദ് പദത്തിന്റെ അവസാനത്തിലും ഹംസ അടുത്ത പദത്തിന്റെ തുടക്കത്തിലും വന്നാൽ 4–5 ഹറകത്ത് നീട്ടുക.',
              ),
              examplesAr: ['يَآ أَيُّهَا', 'إِنَّآ أَعْطَيْنَاكَ', 'قُوٓا أَنفُسَكُمْ', 'فِيٓ أَنْفُسِكُمْ'],
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: '3. Compulsory Madd (Madd Lazim — 6 Counts)',
            ml: '3. അനിവാര്യ മദ്ദ് (മദ്ദ് ലാസിം — 6 ഹറകത്ത്)',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ـٓ + ـّ / ـْ',
              description: TajweedPrimerText(
                en: 'When a Madd letter is immediately followed by a Shaddah (ـّ) or an original Sukoon, hold for a full 6 counts.',
                ml: 'മദ്ദിന്റെ അക്ഷരത്തിന് ശേഷം ശദ്ദോ (ـّ) സ്ഥിരമായ സുകൂനോ വന്നാൽ 6 ഹറകത്ത് നീട്ടണം.',
              ),
              examplesAr: ['وَلَا الضَّآلِّينَ', 'الْحَآقَّةُ', 'الطَّآمَّةُ', 'آلْآنَ'],
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: '4. Disjointed Opening Letters (Huroof Muqatta’at)',
            ml: '4. സൂറത്തുകളുടെ തുടക്കത്തിലെ അക്ഷരങ്ങൾ (ഹുറൂഫുൽ മുഖത്തആത്ത്)',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ك م ع س ل ن ق ص',
              label: TajweedPrimerText(
                en: '6 Counts (Kam ‘Asal Naqas)',
                ml: '6 ഹറകത്ത് നീട്ടേണ്ടവ',
              ),
              description: TajweedPrimerText(
                en: 'Each of these 8 letters in Surah openings is stretched 6 counts (ع may be read 4 or 6 counts).',
                ml: 'സൂറത്തുകളുടെ തുടക്കത്തിൽ വരുന്ന (ك م ع س ل ن ق ص) എന്നീ അക്ഷരങ്ങൾ 6 ഹറകത്ത് നീട്ടണം (ع ന് 4 അല്ലെങ്കിൽ 6 ആകാം).',
              ),
              examplesAr: ['الٓمٓ', 'صٓ', 'قٓ', 'نٓ', 'يسٓ', 'حمٓ', 'طسٓمٓ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ح ي ط هـ ر',
              label: TajweedPrimerText(
                en: '2 Counts (Hayy Tahur) & Alif (No Madd)',
                ml: '2 ഹറകത്ത് നീട്ടേണ്ടവയും അലിഫും',
              ),
              description: TajweedPrimerText(
                en: 'Pronounce ح ي ط هـ ر with 2 counts only (e.g. ر in الٓرَ, ح in حمٓ, ي in يسٓ, ط هـ in طه). Alif (ا) is pronounced "Alif" with zero Madd.',
                ml: '(ح ي ط هـ ر) എന്നീ അക്ഷരങ്ങൾ 2 ഹറകത്ത് മാത്രം നീട്ടുക (ഉദാ: الٓرَ ലെ ر, حمٓ ലെ ح, يسٓ ലെ ي, طه ലെ ط هـ). അലിഫ് (ا) നീട്ടാതെ "അലിഫ്" എന്ന് വായിക്കണം.',
              ),
              examplesAr: ['الٓرَ', 'طه', 'طسٓ', 'كهيعص'],
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: '5. Pause Madd, Leen & Silah (Pronoun Ha)',
            ml: '5. നിർത്തുമ്പോൾ നീട്ടേണ്ടവയും സിലയും',
          ),
          items: [
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: 'Madd ‘Arid lis-Sukoon (2, 4, or 6 Counts)',
                ml: 'മദ്ദ് ആരിള് ലിസ്സുകൂൻ (നിർത്തുമ്പോൾ 2, 4, അല്ലെങ്കിൽ 6)',
              ),
              description: TajweedPrimerText(
                en: 'When stopping on a word whose second-to-last letter is a Madd letter, stretch 2, 4, or 6 counts consistently.',
                ml: 'അവസാന അക്ഷരത്തിന് തൊട്ടുമുമ്പ് മദ്ദ് വരുന്ന പദത്തിൽ നിർത്തി ഓതുമ്പോൾ 2, 4, അല്ലെങ്കിൽ 6 ഹറകത്ത് നീട്ടുക.',
              ),
              examplesAr: ['الْعَالَمِينَ', 'الرَّحِيمِ', 'نَسْتَعِينُ', 'الْمُفْلِحُونَ'],
            ),
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: 'Madd Leen (يْ / وْ after Fathah)',
                ml: 'മദ്ദ് ലീൻ (ഫത്ഹിന് ശേഷം يْ / وْ)',
              ),
              description: TajweedPrimerText(
                en: 'When stopping on a word ending after Fathah + يْ or وْ, stretch 2, 4, or 6 counts (no stretch if continuing).',
                ml: 'ഫത്ഹിന് ശേഷം സുകൂനുള്ള يْ അല്ലെങ്കിൽ وْ വന്ന പദത്തിൽ നിർത്തുമ്പോൾ 2, 4, അല്ലെങ്കിൽ 6 ഹറകത്ത് നീട്ടുക.',
              ),
              examplesAr: ['قُرَيْشٍ', 'بَيْتٍ', 'الصَّيْفِ', 'خَوْفٍ', 'مَوْتٍ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـهٗ / ـهِۦ',
              label: TajweedPrimerText(
                en: 'Madd Silah (Pronoun Ha — 2 or 4–5 Counts)',
                ml: 'മദ്ദ് സ്വില (സർവ്വനാമമായ ഹാഅ് — هـ)',
              ),
              description: TajweedPrimerText(
                en: 'When singular pronoun هـ sits between two voweled letters, stretch 2 counts (Silah Sughra), or 4–5 counts if followed by Hamza (Silah Kubra).',
                ml: 'രണ്ട് ഹറകത്തുള്ള അക്ഷരങ്ങൾക്കിടയിൽ هـ വന്നാൽ 2 ഹറകത്ത് നീട്ടുക; പിന്നാലെ ഹംസ വന്നാൽ 4–5 ഹറകത്ത് നീട്ടണം.',
              ),
              examplesAr: ['إِنَّهُ كَانَ', 'بِهِ بَصِيرًا', 'عِندَهُ إِلَّا', 'مَالَهُ أَخْلَدَهُ'],
            ),
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: 'When هـ Is NOT Elongated',
                ml: 'ഹാഅ് (هـ) നീട്ടാൻ പാടില്ലാത്ത സന്ദർഭങ്ങൾ',
              ),
              description: TajweedPrimerText(
                en: 'Do not stretch هـ if preceded or followed by Sukoon (عَنْهُ, لَهُ الْمُلْكُ), when stopping directly on هـ (e.g. pausing on خُذُوهُ), or in the exception يَرْضَهُ لَكُمْ (39:7).',
                ml: 'ഹായിന് മുമ്പോ ശേഷമോ സുകൂൻ വന്നാൽ (ഉദാ: عَنْهُ, مِنْهُ, لَا تُطِعْهُ, لَهُ الْمُلْكُ) നീട്ടരുത്. അതുപോലെ خُذُوهُ എന്ന പദത്തിൽ നിർത്തുമ്പോഴും, ഖുർആനിലെ പ്രത്യേക സ്ഥലമായ يَرْضَهُ لَكُمْ (39:7) ലും നീട്ടുന്നതല്ല.',
              ),
              examplesAr: ['عَنْهُ', 'لَا تُطِعْهُ', 'لَهُ الْمُلْكُ', 'يَرْضَهُ لَكُمْ'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 3: SHADDAH, GHUNNAH & IDGHAM
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_3',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'الشَّدَّةُ وَالغُنَّةُ وَالإِدْغَامُ',
      title: TajweedPrimerText(
        en: 'Shaddah, Ghunnah & Idgham',
        ml: 'ശദ്ദ്, ഗുന്ന, ഇദ്ഗാം നിയമങ്ങൾ',
      ),
      subtitle: TajweedPrimerText(
        en: 'Doubling, 2-count nasalization & 3 merging types',
        ml: 'അക്ഷരം ഇരട്ടിപ്പിക്കൽ, മണിച്ചു നീട്ടൽ, 3 തരം ലയിപ്പിക്കലുകൾ',
      ),
      accentLight: Color(0xFF047857),
      accentDark: Color(0xFF4ADE80),
      blocks: [
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Shaddah (ـّ) & Ghunnah',
            ml: 'ശദ്ദും (ـّ) ഗുന്നയും',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ـّ',
              label: TajweedPrimerText(
                en: 'Shaddah (Doubled Letter)',
                ml: 'ശദ്ദ് (ഇരട്ടിപ്പ്)',
              ),
              description: TajweedPrimerText(
                en: 'Shaddah combines a Sukoon letter and a voweled letter into one emphasized double sound.',
                ml: 'ഒരു സുകൂനുള്ള അക്ഷരവും അതേ ഹറകത്തുള്ള അക്ഷരവും ചേർന്ന ഇരട്ട ശബ്ദമാണ് ശദ്ദ്; അമർത്തി വ്യക്തമായി ഉച്ചരിക്കണം.',
              ),
              examplesAr: ['رَبِّ', 'حَقَّ', 'مَسَّ'],
            ),
            TajweedRulePoint(
              badgeAr: 'نّ · مّ',
              label: TajweedPrimerText(
                en: 'Ghunnah (2-Count Nasal Resonance)',
                ml: 'ഗുന്ന (2 ഹറകത്ത് മൂക്കിലൂടെ മണിക്കൽ)',
              ),
              description: TajweedPrimerText(
                en: 'Noon Mushaddadah (نّ) and Meem Mushaddadah (مّ) must always be held with clear nasal resonance for 2 counts. Other Shaddah letters are stressed without nasalization.',
                ml: 'ശദ്ദുള്ള നൂൻ (نّ), ശദ്ദുള്ള മീം (مّ) എന്നിവ വരുമ്പോൾ നിർബന്ധമായും 2 ഹറകത്ത് അളവിൽ മൂക്കിലൂടെ മണിച്ചു നിർത്തണം (മറ്റ് അക്ഷരങ്ങളിൽ മണിക്കലില്ലാതെ അമർത്തിയാൽ മതി).',
              ),
              examplesAr: ['إِنَّ', 'ثُمَّ', 'عَمَّ', 'أَنَّ', 'مِمَّا'],
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Three Types of Idgham (Merging)',
            ml: 'മൂന്ന് തരം ഇദ്ഗാമുകൾ (ലയിപ്പിക്കൽ)',
          ),
          items: [
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: '1. Idgham Mutamathilayn (Identical Letters)',
                ml: '1. മുതമാസിലൈൻ (ഒരേ അക്ഷരങ്ങൾ ചേരുമ്പോൾ)',
              ),
              description: TajweedPrimerText(
                en: 'When two identical letters meet (first with Sukoon), merge completely into one doubled letter.',
                ml: 'സുകൂനുള്ള ഒരു അക്ഷരത്തിന് ശേഷം അതേ അക്ഷരം തന്നെ വന്നാൽ ഒന്നായി ലയിപ്പിച്ച് ശദ്ദോടെ വായിക്കുക.',
              ),
              examplesAr: ['اِضْرِب بِّعَصَاكَ', 'وَقَد دَّخَلُوا', 'رَبِحَت تِّجَارَتُهُمْ'],
            ),
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: '2. Idgham Mutajanisayn (Same Articulation Point)',
                ml: '2. മുതജാനിസൈൻ (ഒരേ മഖ്റജിലുള്ള വ്യത്യസ്ത അക്ഷരങ്ങൾ)',
              ),
              description: TajweedPrimerText(
                en: 'Certain letters sharing the same articulation point merge: ت into ط (وَقَالَت طَّائِفَةٌ), د into ت, ذ into ظ, ث into ذ, ب into م. When heavy ط precedes ت (فَرَّطتُ), merge incompletely keeping ط’s heaviness.',
                ml: 'ഒരേ ഉച്ചാരണസ്ഥാനത്തുള്ള ചില അക്ഷരങ്ങൾ തമ്മിൽ ലയിക്കുന്നു (ഉദാ: ت പിന്നെ ط വന്നാൽ وَقَالَت طَّائِفَةٌ; ദ പിന്നെ ത, ബ പിന്നെ മ). എന്നാൽ ط ക്ക് ശേഷം ت വന്നാൽ (فَرَّطتُ) ط യുടെ കനം നിലനിർത്തി വേണം ലയിപ്പിക്കാൻ.',
              ),
              examplesAr: ['وَقَالَت طَّائِفَةٌ', 'قَد تَّبَيَّنَ', 'يَلْهَث ذَّٰلِكَ', 'ارْكَب مَّعَنَا'],
            ),
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: '3. Idgham Mutaqaribayn (Nearby Articulation)',
                ml: '3. മുതഖാരിബൈൻ (അടുത്തുള്ള മഖ്റജുകൾ)',
              ),
              description: TajweedPrimerText(
                en: 'Close letters merge smoothly, such as ل into ر, ق into ك, and Al-Shamsiyyah ل into solar letters.',
                ml: 'അടുത്തടുത്ത സ്ഥാനങ്ങളിലുള്ള അക്ഷരങ്ങൾ ലയിക്കുന്നു — ഉദാഹരണത്തിന് ل ഉം ر ഉം, ق ഉം ك ഉം.',
              ),
              examplesAr: ['قُل رَّبِّ', 'بَل رَّفَعَهُ', 'أَلَمْ نَخْلُقكُّم'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 4: AL-SHAMSIYYAH & AL-QAMARIYYAH
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_4',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'الشَّمْسِيَّةُ وَالقَمَرِيَّةُ',
      title: TajweedPrimerText(
        en: 'Al-Shamsiyyah & Al-Qamariyyah',
        ml: 'അൽ-ശംസിയ്യ, അൽ-ഖമരിയ്യ നിയമങ്ങൾ',
      ),
      subtitle: TajweedPrimerText(
        en: '14 Sun Letters (merge ال) & 14 Moon Letters (pronounce ال)',
        ml: '14 ശംസിയ്യ അക്ഷരങ്ങളും 14 ഖമരിയ്യ അക്ഷരങ്ങളും',
      ),
      accentLight: Color(0xFF0F766E),
      accentDark: Color(0xFF2DD4BF),
      blocks: [
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: '14 Solar & 14 Lunar Letters',
            ml: 'ശംസിയ്യയും ഖമരിയ്യയും (14 + 14 അക്ഷരങ്ങൾ)',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ت ث د ذ ر ز س ش ص ض ط ظ ل ن',
              label: TajweedPrimerText(
                en: 'Al-Shamsiyyah (Sun Letters — 14)',
                ml: 'അൽ-ശംസിയ്യ (14 അക്ഷരങ്ങൾ)',
              ),
              description: TajweedPrimerText(
                en: 'When "ال" precedes any of these 14 letters, the Lam (ل) is silent and merges with Shaddah into the following letter.',
                ml: 'ഈ 14 അക്ഷരങ്ങൾക്ക് മുമ്പ് "ال" വന്നാൽ ലാം (ل) ഉച്ചരിക്കാതെ അടുത്ത അക്ഷരത്തിലേക്ക് ശദ്ദായി ലയിപ്പിച്ചു വായിക്കണം.',
              ),
              examplesAr: ['الشَّمْسُ', 'التِّينِ', 'الصَّلَاةُ', 'النَّاسُ', 'الرَّحْمَٰنُ'],
            ),
            TajweedRulePoint(
              badgeAr: 'أ ب ج ح خ ع غ ف ق ك م هـ و ي',
              label: TajweedPrimerText(
                en: 'Al-Qamariyyah (Moon Letters — 14)',
                ml: 'അൽ-ഖമരിയ്യ (14 അക്ഷരങ്ങൾ)',
              ),
              description: TajweedPrimerText(
                en: 'When "ال" precedes any of these 14 letters (collected in ابغ حجك وخف عقيمه), the Lam (لْ) carries Sukoon and is pronounced clearly.',
                ml: 'ഈ 14 അക്ഷരങ്ങൾക്ക് മുമ്പ് "ال" വന്നാൽ ലാം (لْ) സുകൂനോടെ വ്യക്തമായി ഉച്ചരിക്കണം.',
              ),
              examplesAr: ['الْقَمَرُ', 'الْحَمْدُ', 'الْكِتَابُ', 'الْعَالَمِينَ', 'الْيَوْمِ'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 5: TAFKHEEM & TARQEEQ
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_5',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'التَّفْخِيمُ وَالتَّرْقِيقُ',
      title: TajweedPrimerText(
        en: 'Heavy (Tafkheem) & Light (Tarqeeq)',
        ml: 'കനപ്പിച്ചും (തഫ്ഖീം) മയപ്പെടുത്തിയും (തർഖീഖ്) ഓതേണ്ടവ',
      ),
      subtitle: TajweedPrimerText(
        en: '7 Heavy Letters (خص ضغط قظ), Name of Allah & Rules of Raa',
        ml: '7 കനത്ത അക്ഷരങ്ങൾ, "അല്ലാഹ്" എന്ന നാമം, റാഅ് (ر) നിയമങ്ങൾ',
      ),
      accentLight: Color(0xFF9333EA),
      accentDark: Color(0xFFC084FC),
      blocks: [
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Three Core Rules of Heaviness & Lightness',
            ml: 'തഫ്ഖീമും തർഖീഖും പാലിക്കേണ്ട 3 പ്രധാന വിഭാഗങ്ങൾ',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'خ ص ض غ ط ق ظ',
              label: TajweedPrimerText(
                en: '1. The 7 Permanently Heavy Letters (Isti’la)',
                ml: '1. എപ്പോഴും കനപ്പിക്കേണ്ട 7 അക്ഷരങ്ങൾ (خص ضغط قظ)',
              ),
              description: TajweedPrimerText(
                en: 'Pronounced with full resonance by raising the back of the tongue (strongest with Fathah + Alif, lightest with Kasrah). All remaining letters are normally light except ل in اللَّهُ and ر in specific cases.',
                ml: '(خ ص ض غ ط ق ظ) എന്നീ 7 അക്ഷരങ്ങൾ നാവിന്റെ പിൻഭാഗം ഉയർത്തി എപ്പോഴും കനപ്പിച്ചു ഉച്ചരിക്കണം. (മറ്റു അക്ഷരങ്ങൾ പൊതുവെ മയത്തിൽ ഉച്ചരിക്കേണ്ടവയാണ്; എന്നാൽ اللَّهُ ലെ ലാമും ر ഉം സന്ദർഭമനുസരിച്ച് കനപ്പും മയവും മാറും).',
              ),
              examplesAr: ['خَالِدِينَ', 'الصِّرَاطَ', 'الضَّالِّينَ', 'غَيْرِ', 'طَغَى', 'قَالَ', 'الظَّالِمِينَ'],
            ),
            TajweedRulePoint(
              badgeAr: 'اللَّهُ',
              label: TajweedPrimerText(
                en: '2. Lam in the Majestic Name of Allah',
                ml: '2. "അല്ലാഹ്" എന്ന നാമത്തിലെ ലാം (ل)',
              ),
              description: TajweedPrimerText(
                en: 'Heavy (Tafkheem) after Fathah or Dammah (قُلْ هُوَ اللَّهُ · نَصْرُ اللَّهِ); Light (Tarqeeq) after Kasrah (بِسْمِ اللَّهِ · لِلَّهِ).',
                ml: 'ഫത്ഹിനോ ളമ്മിനോ ശേഷമാണെങ്കിൽ കനപ്പിച്ചും (ഉദാ: قُلْ هُوَ اللَّهُ, نَصْرُ اللَّهِ), കസ്റിന് ശേഷമാണെങ്കിൽ മയപ്പെടുത്തിയും (ഉദാ: بِسْمِ اللَّهِ, لِلَّهِ) ഉച്ചരിക്കണം.',
              ),
              examplesAr: ['قُلْ هُوَ اللَّهُ', 'نَصْرُ اللَّهِ', 'بِسْمِ اللَّهِ', 'لِلَّهِ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ر',
              label: TajweedPrimerText(
                en: '3. Rules of Raa (ر)',
                ml: '3. റാഅ് (ر) ഉച്ചാരണ നിയമങ്ങൾ',
              ),
              description: TajweedPrimerText(
                en: 'Heavy when ر carries Fathah/Dammah, or رْ follows Fathah/Dammah (or precedes a heavy letter in the same word). Light when ر carries Kasrah, or رْ follows an original Kasrah (without a following heavy letter), or when stopping after يْ (خَيْرٌ · قَدِيرٌ).',
                ml: 'റാഇന് ഫത്ഹോ ളമ്മോ ഉള്ളപ്പോഴും, ഫത്ഹ്/ളമ്മിന് ശേഷം സുകൂനുള്ള رْ വരുമ്പോഴും കനപ്പിക്കുക. കസ്റുള്ളപ്പോഴും, കസ്റിന് ശേഷം സുകൂനുള്ള رْ (തുടർന്ന് കനത്ത അക്ഷരമില്ലാതെ) വരുമ്പോഴും, يْ ന് ശേഷം നിർത്തുമ്പോഴും മയപ്പെടുത്തുക.',
              ),
              examplesAr: ['رَبِّ', 'قُرْآنٌ', 'رِزْقًا', 'فِرْعَوْنَ', 'خَيْرٌ', 'قَدِيرٌ'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 6: NOON SAKINAH, TANWEEN & MEEM SAKINAH
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_6',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'النُّونُ وَالمِيمُ السَّاكِنَتَانِ',
      title: TajweedPrimerText(
        en: 'Noon Sakinah, Tanween & Meem Sakinah',
        ml: 'നൂൻ സാക്കിൻ, തൻവീൻ, മീം സാക്കിൻ നിയമങ്ങൾ',
      ),
      subtitle: TajweedPrimerText(
        en: 'Idhhar, Idgham, Iqlab, Ikhfa & Meem Sakinah rules',
        ml: 'ഇള്ഹാർ, ഇദ്ഗാം, ഇഖ്‌ലാബ്, ഇഖ്ഫാ, മീം സാക്കിൻ നിയമങ്ങൾ',
      ),
      accentLight: Color(0xFFC62828),
      accentDark: Color(0xFFFB7185),
      blocks: [
        TajweedParagraphBlock(
          body: TajweedPrimerText(
            en: 'Noon Sakinah (نْ) and Tanween (ـً ـٍ ـٌ) share 4 exact rules depending on the letter that follows them. Meem Sakinah (مْ) has 3 parallel rules based on the next letter.',
            ml: 'സുകൂനുള്ള നൂൻ (نْ), തൻവീൻ (ـً ـٍ ـٌ) എന്നിവയ്ക്ക് ശേഷം വരുന്ന അക്ഷരമനുസരിച്ച് 4 പ്രധാന നിയമങ്ങളുണ്ട്. ഇവയോടൊപ്പം സുകൂനുള്ള മീമിനും (مْ) 3 നിയമങ്ങളുണ്ട്.',
          ),
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Noon Sakinah (نْ) & Tanween (ـً ـٍ ـٌ) — 4 Rules',
            ml: 'നൂൻ സാക്കിനും തൻവീനും — 4 നിയമങ്ങൾ',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ء هـ ع ح غ خ',
              label: TajweedPrimerText(
                en: '1. Idhhar Halqi (Clear Pronunciation — 6 Throat Letters)',
                ml: '1. ഇള്ഹാർ (വ്യക്തമാക്കി വായിക്കൽ — 6 തൊണ്ടയക്ഷരങ്ങൾ)',
              ),
              description: TajweedPrimerText(
                en: 'Pronounce نْ or Tanween clearly from its Makhraj with zero extra nasal hold before the 6 throat letters.',
                ml: 'ഈ 6 തൊണ്ടയക്ഷരങ്ങൾക്ക് മുമ്പ് نْ അല്ലെങ്കിൽ തൻവീൻ വന്നാൽ മണിക്കലോ നിർത്തലോ ഇല്ലാതെ വ്യക്തമായി ഉച്ചരിക്കണം.',
              ),
              examplesAr: ['مَنْ آمَنَ', 'مِنْهُمْ', 'فَجٍّ عَمِيقٍ', 'عَلِيمٌ حَكِيمٌ', 'مِنْ غِلٍّ', 'يَوْمَئِذٍ خَاشِعَةٌ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ي ن م و',
              label: TajweedPrimerText(
                en: '2A. Idgham with Ghunnah (2 Counts)',
                ml: '2A. ഇദ്ഗാം ബി-ഗുന്ന (മണിച്ചു ലയിപ്പിക്കൽ — ي ن م و)',
              ),
              description: TajweedPrimerText(
                en: 'Between two words, merge نْ or Tanween into ي ن م و with a 2-count nasal hum. Inside a single word, pronounce clearly without merging (Izhar Mutlaq: الدُّنْيَا · بُنْيَانٌ · قِنْوَانٌ · صِنْوَانٌ).',
                ml: 'രണ്ട് പദങ്ങൾക്കിടയിലായി (ي ن م و) വന്നാൽ 2 ഹറകത്ത് മണിച്ചു ലയിപ്പിക്കുക. എന്നാൽ ഒരേ പദത്തിനകത്ത് വന്നാൽ ലയിപ്പിക്കാതെ വ്യക്തമായി വായിക്കണം (ഉദാ: الدُّنْيَا, بُنْيَانٌ, قِنْوَانٌ, صِنْوَانٌ).',
              ),
              examplesAr: ['مَن يَقُولُ', 'مِن نِّعْمَةٍ', 'خَيْرٌ مِّنْ', 'مِن وَاقٍ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ل ر',
              label: TajweedPrimerText(
                en: '2B. Idgham without Ghunnah',
                ml: '2B. ഇദ്ഗാം ബിലാ ഗുന്ന (മണിക്കാതെ ലയിപ്പിക്കൽ — ل ر)',
              ),
              description: TajweedPrimerText(
                en: 'Before ل or ر, merge completely into the next letter with zero nasal sound.',
                ml: 'ل അല്ലെങ്കിൽ ر എന്നിവയ്ക്ക് മുമ്പ് نْ / തൻവീൻ വന്നാൽ മൂക്കിലൂടെ മണിക്കാതെ പൂർണ്ണമായി ലയിപ്പിക്കുക.',
              ),
              examplesAr: ['مِن لَّدُنْهُ', 'هُدًى لِّلْمُتَّقِينَ', 'مِن رَّبِّهِمْ', 'غَفُورٌ رَّحِيمٌ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ب',
              label: TajweedPrimerText(
                en: '3. Iqlab (Conversion to Hidden Meem — 2 Counts)',
                ml: '3. ഇഖ്‌ലാബ് (മീം ശബ്ദമാക്കി മണിക്കൽ — ب മാത്രം)',
              ),
              description: TajweedPrimerText(
                en: 'Exclusively before ب, convert نْ or Tanween into a light closed Meem sound held with 2-count Ghunnah.',
                ml: 'ب എന്ന അക്ഷരത്തിന് മുമ്പ് نْ അല്ലെങ്കിൽ തൻവീൻ വന്നാൽ മാത്രം, നൂനിനെ ചെറിയ മീം ശബ്ദമാക്കി 2 ഹറകത്ത് മണിച്ചു വായിക്കുക.',
              ),
              examplesAr: ['مِنۢ بَعْدِ', 'مِنۢ بَاقِيَةٍ', 'أَنۢبِئْنَا', 'رَجْعٌۢ بَعِيدٌ', 'سَمِيعٌۢ بَصِيرٌ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ت ث ج د ذ ز س ش ص ض ط ظ ف ق ك',
              label: TajweedPrimerText(
                en: '4. Ikhfa Haqiqi (Concealment — 15 Letters, 2 Counts)',
                ml: '4. ഇഖ്ഫാ (മറച്ചു മണിച്ചു വായിക്കൽ — 15 അക്ഷരങ്ങൾ)',
              ),
              description: TajweedPrimerText(
                en: 'Hide نْ or Tanween softly between Idhhar and Idgham while preparing the tongue for the next letter and holding a 2-count Ghunnah.',
                ml: 'ബാക്കിയുള്ള 15 അക്ഷരങ്ങൾക്ക് മുമ്പ് نْ / തൻവീൻ വന്നാൽ പൂർണ്ണമായി തെളിയിക്കാതെ മറച്ചുപിടിച്ച് 2 ഹറകത്ത് മൂക്കിലൂടെ മണിക്കുക.',
              ),
              examplesAr: ['أَن جَاءَهُمْ', 'أَنزَلْنَا', 'يَوْمَئِذٍ زُرْقًا', 'رِيحًا صَرْصَرًا', 'مَن كَانَ', 'شَيْءٍ قَدِيرٌ'],
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'Meem Sakinah (مْ) — 3 Rules',
            ml: 'മീം സാക്കിൻ (مْ) — 3 നിയമങ്ങൾ',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'مْ + ب',
              label: TajweedPrimerText(
                en: 'Ikhfa Shafawi (Labial Concealment)',
                ml: 'ഇഖ്ഫാ ശഫവി (മീമിന് ശേഷം ب)',
              ),
              description: TajweedPrimerText(
                en: 'When مْ is followed by ب, gently close the lips with a 2-count nasal hum.',
                ml: 'സുകൂനുള്ള മീമിന് ശേഷം ب വന്നാൽ ചുണ്ടുകൾ മൃദുവായി ചേർത്ത് 2 ഹറകത്ത് മണിച്ചു വായിക്കുക.',
              ),
              examplesAr: ['وَهُمْ بِالْآخِرَةِ', 'أَيَّدَكُم بِنَصْرِهِ', 'تَرْمِيهِم بِحِجَارَةٍ'],
            ),
            TajweedRulePoint(
              badgeAr: 'مْ + م',
              label: TajweedPrimerText(
                en: 'Idgham Shafawi (Labial Merging)',
                ml: 'ഇദ്ഗാം ശഫവി (മീമിന് ശേഷം م)',
              ),
              description: TajweedPrimerText(
                en: 'When مْ meets another م, merge them into one doubled Meem with 2-count Ghunnah.',
                ml: 'സുകൂനുള്ള മീമിന് ശേഷം മറ്റൊരു م വന്നാൽ ഒരൊറ്റ മീമായി ലയിപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക.',
              ),
              examplesAr: ['يُخْرِجَاكُم مِّنْ أَرْضِكُمْ', 'لَهُم مَّغْفِرَةٌ'],
            ),
            TajweedRulePoint(
              badgeAr: 'مْ + 26',
              label: TajweedPrimerText(
                en: 'Idhhar Shafawi (Clear Pronunciation)',
                ml: 'ഇള്ഹാർ ശഫവി (മറ്റെല്ലാ അക്ഷരങ്ങളിലും)',
              ),
              description: TajweedPrimerText(
                en: 'Before all other 26 letters, pronounce مْ clearly without extra Ghunnah (take extra care before و and ف).',
                ml: 'മറ്റേത് അക്ഷരം വന്നാലും മണിക്കാതെ വ്യക്തമായി ഉച്ചരിക്കുക (പ്രത്യേകിച്ച് و, ف എന്നിവയ്ക്ക് മുമ്പ്).',
              ),
              examplesAr: ['كُنتُمْ خَيْرَ أُمَّةٍ', 'هُمْ فِيهَا', 'عَلَيْهِمْ وَلَا'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 7: HAMZATUL WASL
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_7',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'هَمْزَةُ الوَصْلِ',
      title: TajweedPrimerText(
        en: 'Connecting Hamza (Hamzatul Wasl)',
        ml: 'ഹംസത്തുൽ വസ്‌ല് (ചേർത്തു വായിക്കുമ്പോൾ ഒഴിവാകുന്ന അലിഫ്)',
      ),
      subtitle: TajweedPrimerText(
        en: 'Silent in connection; Fathah, Dammah, or Kasrah when starting',
        ml: 'ചേർത്തു വായിക്കുമ്പോൾ ഉച്ചരിക്കാത്തതും തുടക്കത്തിൽ ഹറകത്ത് നൽകേണ്ടതും',
      ),
      accentLight: Color(0xFF0369A1),
      accentDark: Color(0xFF38BDF8),
      blocks: [
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'How to Read Hamzatul Wasl (ٱ)',
            ml: 'ഹംസത്തുൽ വസ്‌ല് വായിക്കേണ്ട രീതി',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ٱ',
              label: TajweedPrimerText(
                en: 'When Continuing from a Preceding Word',
                ml: 'മുമ്പുള്ള പദവുമായി ചേർത്തു വായിക്കുമ്പോൾ',
              ),
              description: TajweedPrimerText(
                en: 'Hamzatul Wasl is written without ء (usually marked with a small ص above Alif) and is completely dropped when connected from the word before it.',
                ml: 'മുമ്പുള്ള പദവുമായി ചേർത്തു വായിക്കുമ്പോൾ ഹംസത്തുൽ വസ്‌ല് (ٱ) ഉച്ചരിക്കുന്നില്ല.',
              ),
              examplesAr: ['وَاذْهَبْ', 'فَاسْتَغْفِرُوا', 'بِسْمِ اللَّهِ'],
            ),
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: 'When Starting Directly on the Word',
                ml: 'ഈ പദത്തിൽ നിന്നാണ് തുടങ്ങുന്നതെങ്കിൽ',
              ),
              description: TajweedPrimerText(
                en: '• With Fathah ("a") in "الـ" definite nouns (الْحَمْدُ).\n• With Dammah ("u") in verbs whose 3rd letter has an original Dammah (ادْعُ · انظُرْ).\n• With Kasrah ("i") in all other verbs and standard nouns (اذْهَبْ · اهْدِنَا · انْشَقَّتْ · اسْتَغْفِرُوا · اسْمُ).',
                ml: '• "الـ" ലാം അലിഫിൽ: ഫത്ഹ് ("അ") നൽകി തുടങ്ങുക (الْحَمْدُ).\n• ക്രിയയിലെ മൂന്നാം അക്ഷരത്തിന് സ്ഥിരമായ ളമ്മ് ആണെങ്കിൽ: ളമ്മ് ("ഉ") നൽകുക (ادْعُ, انظُرْ).\n• മറ്റെല്ലാ ക്രിയകളിലും നാമങ്ങളിലും: കസ്ർ ("ഇ") നൽകി തുടങ്ങുക (اذْهَبْ, اهْدِنَا, انْشَقَّتْ, اسْتَغْفِرُوا, اسْمُ).',
              ),
              examplesAr: ['الْحَمْدُ', 'ادْعُ', 'انظُرْ', 'اذْهَبْ', 'اهْدِنَا', 'اسْتَغْفِرُوا'],
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // LESSON 8: WAQF (PAUSE SIGNS & STOPPING RULES)
    // -------------------------------------------------------------------------
    TajweedPrimerChapter(
      id: 'lesson_8',
      badge: TajweedPrimerText(en: '', ml: ''),
      arabicTitle: 'عَلَامَاتُ الوَقْفِ',
      title: TajweedPrimerText(
        en: 'Pause Signs & Stopping Rules (Waqf)',
        ml: 'വഖ്ഫ് (നിർത്തേണ്ട) അടയാളങ്ങളും നിയമങ്ങളും',
      ),
      subtitle: TajweedPrimerText(
        en: '11 Mushaf pause symbols, Saktah & how to end on a word',
        ml: '11 വഖ്ഫ് ചിഹ്നങ്ങൾ, സക്‌ത, പദം അവസാനിപ്പിക്കേണ്ട രീതി',
      ),
      accentLight: Color(0xFF6D28D9),
      accentDark: Color(0xFFA78BFA),
      blocks: [
        TajweedWaqfTableBlock(
          caption: TajweedPrimerText(
            en: 'Mushaf Pause Symbols (Waqf Signs)',
            ml: 'ഖുർആൻ പാരായണത്തിലെ പ്രധാന വഖ്ഫ് അടയാളങ്ങൾ',
          ),
          rows: [
            TajweedWaqfRow(
              symbolAr: 'مـ',
              label: TajweedPrimerText(en: 'Waqf Lazim', ml: 'നിർബന്ധ വഖ്ഫ്'),
              meaning: TajweedPrimerText(
                en: 'Must stop here; continuing could alter the intended meaning.',
                ml: 'ഇവിടെ നിർബന്ധമായും നിർത്തി വായിക്കണം (തുടർന്നാൽ അർത്ഥം മാറിപ്പോകാം).',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'لا',
              label: TajweedPrimerText(en: 'La Taqf', ml: 'നിർത്തരുത്'),
              meaning: TajweedPrimerText(
                en: 'Do not stop mid-Ayah; continue smoothly without pausing.',
                ml: 'ഇവിടെ നിർത്തരുത്; തുടർന്ന് വായിക്കണം.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'ج',
              label: TajweedPrimerText(en: 'Waqf Ja’iz', ml: 'അനുവദനീയ വഖ്ഫ്'),
              meaning: TajweedPrimerText(
                en: 'Permissible to stop or continue (both are equally sound).',
                ml: 'നിർത്താനും തുടർന്ന് വായിക്കാനും ഒരുപോലെ അനുവദനീയമാണ്.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'قلے',
              label: TajweedPrimerText(en: 'Al-Waqf Awla', ml: 'നിർത്തൽ ഉത്തമം'),
              meaning: TajweedPrimerText(
                en: 'Stopping is preferable, though continuing is permitted.',
                ml: 'നിർത്തി വായിക്കലാണ് കൂടുതൽ ഉത്തമം (തുടരാനും അനുവാദമുണ്ട്).',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'صلے',
              label: TajweedPrimerText(en: 'Al-Wasl Awla', ml: 'ചേർത്തൽ ഉത്തമം'),
              meaning: TajweedPrimerText(
                en: 'Continuing is preferable, though stopping is permitted.',
                ml: 'നിർത്താതെ ചേർത്തു വായിക്കലാണ് ഉത്തമം (ആവശ്യമെങ്കിൽ നിർത്താം).',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'ۛ  ۛ',
              label: TajweedPrimerText(en: 'Mu’anaqah (Twin Dots)', ml: 'മുആനഖ (ഇരട്ട മുക്കുത്തുകൾ)'),
              meaning: TajweedPrimerText(
                en: 'Two paired marks: stop at ONE of the two places, not both.',
                ml: 'അടുത്തടുത്തായി കാണുന്ന രണ്ട് മൂന്ന്-കുത്തുകളിൽ ഏതെങ്കിലും ഒന്നിൽ മാത്രം നിർത്തുക; രണ്ടിലും നിർത്തരുത്.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'ط',
              label: TajweedPrimerText(en: 'Waqf Mutlaq', ml: 'പൂർണ്ണ വഖ്ഫ്'),
              meaning: TajweedPrimerText(
                en: 'Meaning is complete here; recommended to pause.',
                ml: 'ആശയം പൂർണ്ണമാകുന്ന സ്ഥലം; നിർത്തുന്നത് നല്ലതാണ്.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'ز',
              label: TajweedPrimerText(en: 'Waqf Mujawwaz', ml: 'തുടരൽ നല്ലത്'),
              meaning: TajweedPrimerText(
                en: 'Continuing is better; stopping is allowed if needed.',
                ml: 'ചേർത്തുവായിക്കലാണ് നല്ലത്; ആവശ്യമെങ്കിൽ നിർത്താം.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'ص',
              label: TajweedPrimerText(en: 'Waqf Murakhkhas', ml: 'ശ്വാസത്തിന് ഇളവ്'),
              meaning: TajweedPrimerText(
                en: 'Pause permitted if short of breath; otherwise continue.',
                ml: 'ശ്വാസം മുട്ടിയാൽ നിർത്താൻ ഇളവുണ്ട്; അല്ലാത്തപക്ഷം തുടരുക.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'ق',
              label: TajweedPrimerText(en: 'Qila ‘Alayhil-Waqf', ml: 'തുടരൽ പ്രബലം'),
              meaning: TajweedPrimerText(
                en: 'Better not to stop unless necessary.',
                ml: 'ഇവിടെ നിർത്താതെ തുടർന്ന് വായിക്കലാണ് ഉത്തമം.',
              ),
            ),
            TajweedWaqfRow(
              symbolAr: 'س / ۜ',
              label: TajweedPrimerText(en: 'Saktah (Breathless Pause)', ml: 'സക്‌ത (ശ്വാസമെടുക്കാതെ നിർത്തൽ)'),
              meaning: TajweedPrimerText(
                en: 'Pause voice briefly (~2 counts) WITHOUT taking a breath, then continue (4 places in Hafs: مَنْ ۜ رَاقٍ, عِوَجَا ۜ قَيِّمًا, مَرْقَدِنَا ۜ هَٰذَا, بَلْ ۜ رَانَ).',
                ml: 'ശ്വാസം എടുക്കാതെ 2 ഹറകത്ത് അളവിൽ ശബ്ദം മാത്രം ചെറുതായി നിർത്തി തുടരുക (ഉദാ: مَنْ ۜ رَاقٍ, عِوَجَا ۜ قَيِّمًا, مَرْقَدِنَا ۜ هَٰذَا, بَلْ ۜ رَانَ).',
              ),
            ),
          ],
        ),
        TajweedRuleGroupBlock(
          title: TajweedPrimerText(
            en: 'How to Pronounce the Final Letter When Stopping',
            ml: 'നിർത്തുമ്പോൾ അവസാന അക്ഷരം ഉച്ചരിക്കേണ്ട നിയമങ്ങൾ',
          ),
          items: [
            TajweedRulePoint(
              badgeAr: 'ـَ ـِ ـُ ـٍ ـٌ → ـْ',
              label: TajweedPrimerText(
                en: '1. Short Vowels & Kasratan/Dammatan -> Sukoon',
                ml: '1. സാധാരണ ഹറകത്തുകളും (ـٍ ـٌ) തൻവീനും സുകൂൻ ആകുന്നു',
              ),
              description: TajweedPrimerText(
                en: 'Drop the final Fathah, Kasrah, Dammah, ـٍ, or ـٌ and stop with Sukoon.',
                ml: 'അവസാന അക്ഷരത്തിന് ഫത്ഹ്, കസ്ർ, ളമ്മ്, അല്ലെങ്കിൽ ـٍ, ـٌ എന്നിവയാണെങ്കിൽ അവ ഉപേക്ഷിച്ച് സുകൂൻ നൽകി നിർത്തണം.',
              ),
              examplesAr: ['الْعَالَمِينْ', 'حَكِيمْ', 'أَحَدْ'],
            ),
            TajweedRulePoint(
              badgeAr: 'ـًا → ـَا',
              label: TajweedPrimerText(
                en: '2. Fathatan (ـًا) -> Madd ‘Iwad (2 Counts)',
                ml: '2. തൻവീൻ ഫത്ഹ് (ـًا) -> 2 ഹറകത്ത് അലിഫ് നീട്ടി നിർത്തൽ',
              ),
              description: TajweedPrimerText(
                en: 'When stopping on double Fathah (ـًا), replace the Tanween with a 2-count Alif Madd sound.',
                ml: 'അവസാന അക്ഷരത്തിന് തൻവീൻ ഫത്ഹ് (ـًا) ആണെങ്കിൽ തൻവീൻ ഒഴിവാക്കി 2 ഹറകത്ത് അലിഫ് നീട്ടി നിർത്തണം.',
              ),
              examplesAr: ['عَلِيمًا → عَلِيمَا', 'رَحِيمًا → رَحِيمَا'],
            ),
            TajweedRulePoint(
              badgeAr: 'ة → هْ',
              label: TajweedPrimerText(
                en: '3. Round Ta (ة) -> Ha with Sukoon (هْ)',
                ml: '3. ഉരുണ്ട താഅ് (ة) -> സുകൂനുള്ള ഹാഅ് (هْ)',
              ),
              description: TajweedPrimerText(
                en: 'Round Ta (ة) always turns into a soft breathy هْ when stopping, regardless of its vowel or Tanween.',
                ml: 'അവസാന അക്ഷരം ഉരുണ്ട താഅ് (ة) ആണെങ്കിൽ ഹറകത്തോ തൻവീനോ നോക്കാതെ സുകൂനുള്ള ഹാഅ് (هْ) ആക്കി നിർത്തണം.',
              ),
              examplesAr: ['الْقَارِعَةُ → الْقَارِعَهْ', 'رَحْمَةً → رَحْمَهْ'],
            ),
            TajweedRulePoint(
              label: TajweedPrimerText(
                en: '4. Stopping Mid-Ayah for Breath',
                ml: '4. ശ്വാസം മുട്ടി ആയത്തിന്റെ നടുവിൽ നിർത്തിയാൽ',
              ),
              description: TajweedPrimerText(
                en: 'If you must pause mid-verse for breath, step back a word or two to connect the meaning cleanly when resuming.',
                ml: 'ശ്വാസം തികയാതെ നടുവിൽ നിർത്തേണ്ടി വന്നാൽ തൊട്ടുമുമ്പുള്ള ഒന്നോ രണ്ടോ പദം കൂടി ചേർത്ത് വീണ്ടും വായിക്കണം.',
              ),
            ),
          ],
        ),
      ],
    ),
  ];
}
