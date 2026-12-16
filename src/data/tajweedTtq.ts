export interface TtqLocalized {
  en: string;
  ml: string;
}

export type TtqLetterTone = "light" | "heavy" | "conditional";

export interface TtqLetterEntry {
  letterAr: string;
  nameAr: string;
  tone: TtqLetterTone;
  category: TtqLocalized;
  note: TtqLocalized;
  exampleAr: string;
}

export interface TtqComparisonRow {
  aspect: TtqLocalized;
  leftValue: TtqLocalized;
  rightValue: TtqLocalized;
  leftAr?: string;
  rightAr?: string;
}

export interface TtqRuleItem {
  title: TtqLocalized;
  badgeAr?: string;
  detail: TtqLocalized;
  examplesAr?: string[];
  isWarning?: boolean;
}

export interface TtqQuranExample {
  surahRef: TtqLocalized;
  arabicText: string;
  ruleNote: TtqLocalized;
}

export type TtqBlock =
  | {
      kind: "intro";
      heading: TtqLocalized;
      body: TtqLocalized;
      highlightAr?: string;
    }
  | {
      kind: "diagram";
      assetPath: string;
      title: TtqLocalized;
      caption: TtqLocalized;
      labels?: TtqLocalized[];
    }
  | {
      kind: "letterGrid";
      title: TtqLocalized;
      subtitle?: TtqLocalized;
      letters: TtqLetterEntry[];
    }
  | {
      kind: "comparison";
      title: TtqLocalized;
      leftTitle: TtqLocalized;
      rightTitle: TtqLocalized;
      rows: TtqComparisonRow[];
    }
  | {
      kind: "ruleList";
      title: TtqLocalized;
      items: TtqRuleItem[];
    }
  | {
      kind: "poem";
      title: TtqLocalized;
      linesAr: string[];
      meaning: TtqLocalized;
    }
  | {
      kind: "ayahExamples";
      title: TtqLocalized;
      examples: TtqQuranExample[];
    };

export interface TtqLesson {
  id: string;
  lessonNumber: number;
  title: TtqLocalized;
  subtitle: TtqLocalized;
  arabicTitle: string;
  pagesRef: string;
  accentLight: string;
  accentDark: string;
  blocks: TtqBlock[];
}

export interface TtqUnit {
  id: string;
  unitNumber: number;
  title: TtqLocalized;
  subtitle: TtqLocalized;
  arabicTitle: string;
  pagesRange: string;
  accentLight: string;
  accentDark: string;
  lessons: TtqLesson[];
}

export const TTQ_UNITS: TtqUnit[] = [
  {
    "id": "ttq_unit_1",
    "unitNumber": 1,
    "title": {
      "en": "Arabic Alphabet & Heavy vs. Light Letters",
      "ml": "അറബി അക്ഷരമാലയും കനവും നേർമയും"
    },
    "subtitle": {
      "en": "28 Letters, Isti'la (7 Heavy) & Conditional Letters",
      "ml": "28 അക്ഷരങ്ങൾ, ഇസ്തിഅ്‌ലാഅ് (7 കനം) & നിയമങ്ങൾ"
    },
    "arabicTitle": "الحُرُوفُ وَالتَّفْخِيمُ",
    "pagesRange": "1–6",
    "accentLight": "#0B7A43",
    "accentDark": "#4CD994",
    "lessons": [
      {
        "id": "ttq_l1",
        "lessonNumber": 1,
        "title": {
          "en": "The 28 Arabic Letters Overview",
          "ml": "28 അറബി അക്ഷരങ്ങളുടെ പൊതുപരിചയം"
        },
        "subtitle": {
          "en": "Color-coded chart of heavy, conditional & light letters",
          "ml": "കനം, നേർമ, വ്യവസ്ഥാപിത അക്ഷരങ്ങളുടെ സംവേദനാത്മക പട്ടിക"
        },
        "arabicTitle": "الحُرُوفُ الهِجَائِيَّة",
        "pagesRef": "1–2",
        "accentLight": "#0B7A43",
        "accentDark": "#4CD994",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "Welcome to Thadreebu Tajweedul Quran (TTQ)",
              "ml": "തദ്‌രീബു തജ്‌വീദിൽ ഖുർആനിലേക്ക് സ്വാഗതം"
            },
            "body": {
              "en": "Accurate Quranic recitation begins by recognizing each of the 28 letters and whether its sound stays elevated/heavy (Tafkheem) or relaxed/light (Tarqeeq).",
              "ml": "വിശുദ്ധ ഖുർആൻ ശരിയായ തജ്‌വീദോടെ പാരായണം ചെയ്യാൻ 28 അറബി അക്ഷരങ്ങളുടെയും ഉച്ചാരണ രീതിയും അവയിൽ കനത്തിൽ (തഫ്ഖീം) ഉച്ചരിക്കേണ്ടവയും നേർപ്പിച്ച് (തർഖീഖ്) ഉച്ചരിക്കേണ്ടവയും വേർതിരിച്ചറിയേണ്ടതുണ്ട്."
            },
            "highlightAr": "خُصَّ ضَغْطٍ قِظْ"
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 28-Letter TTQ Grid",
              "ml": "28 അക്ഷരങ്ങളുടെ ഇന്ററാക്ടീവ് പട്ടിക"
            },
            "subtitle": {
              "en": "Red = Always Heavy · Amber = Conditional (ا ل ر) · Green/Ink = Always Light",
              "ml": "ചുവപ്പ് = എപ്പോഴും കനം · മഞ്ഞ/ആംബർ = സന്ദർഭാനുസൃതം (ا ل ر) · മറ്റുള്ളവ = എപ്പോഴും നേർമ"
            },
            "letters": [
              {
                "letterAr": "أ",
                "nameAr": "أَلِف / هَمْزَة",
                "tone": "conditional",
                "category": {
                  "en": "Conditionally Heavy (Alif) / Light (Hamza)",
                  "ml": "അക്ഷരത്തിനനുസരിച്ച് കനം മാറും (അലിഫ്)"
                },
                "note": {
                  "en": "Hamza is always light (Tarqeeq). Alif Madd follows the preceding letter: heavy after Tafkheem, light after Tarqeeq.",
                  "ml": "ഹംസ എപ്പോഴും നേർപ്പിച്ചാണ് ഉച്ചരിക്കുക. എന്നാൽ മദ്ദ് അലിഫ് തൊട്ടുമുമ്പുള്ള അക്ഷരം കനമുള്ളതാണെങ്കിൽ കനത്തിലും, അല്ലെങ്കിൽ നേർപ്പിച്ചും ഉച്ചരിക്കണം."
                },
                "exampleAr": "قَالَ · كَانَ"
              },
              {
                "letterAr": "ب",
                "nameAr": "بَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Pronounced lightly from both lips; acquires Qalqalah bounce when carrying Sukoon.",
                  "ml": "ഇരു ചുണ്ടുകളിൽ നിന്നും നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂൻ വരുമ്പോൾ ഖൽഖലത്ത് ഉണ്ടാകും."
                },
                "exampleAr": "بِسْمِ · حَبْلٌ"
              },
              {
                "letterAr": "ت",
                "nameAr": "تَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tip of the tongue against the base of the upper front teeth; light with gentle breath on Sukoon.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയ്ക്കൽ ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "تَبَّتْ · يَتْلُو"
              },
              {
                "letterAr": "ث",
                "nameAr": "ثَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tip of the tongue gently touches the edge of the upper front teeth with soft airflow.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊട്ട് മൃദുവായി ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "ثُمَّ · كَثِيرًا"
              },
              {
                "letterAr": "ج",
                "nameAr": "جِيم",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Middle of the tongue against the middle palate; never soften into \"zh\". Qalqalah when Sakinah.",
                  "ml": "നാക്കിന്റെ മധ്യഭാഗം മുകളിലെ അണ്ണാക്കിന്റെ മധ്യത്തിൽ ചേർത്ത് ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത് വരും."
                },
                "exampleAr": "جَعَلَ · أَجْرٌ"
              },
              {
                "letterAr": "ح",
                "nameAr": "حَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light · Middle Throat",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · മധ്യ തൊണ്ട"
                },
                "note": {
                  "en": "Clear, whispery breath from the middle throat (Wasat al-Halq), completely light.",
                  "ml": "തൊണ്ടയുടെ മധ്യഭാഗത്ത് നിന്ന് തെളിഞ്ഞ വായു പ്രവാഹത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "الرَّحْمَٰنِ · حَمِدَ"
              },
              {
                "letterAr": "خ",
                "nameAr": "خَاء",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la) · Upper Throat",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "One of the 7 always-heavy letters (خص ضغط قظ), articulated from the upper throat.",
                  "ml": "എപ്പോഴും കനത്തിൽ ഉച്ചരിക്കേണ്ട 7 അക്ഷരങ്ങളിൽ (خص ضغط قظ) ഒന്ന്. തൊണ്ടയുടെ മുകൾഭാഗത്ത് നിന്ന് വരുന്നു."
                },
                "exampleAr": "خَالِدِينَ · أَخَذَ"
              },
              {
                "letterAr": "د",
                "nameAr": "دَال",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Light letter from tongue tip and upper gum-line; bounces with Qalqalah on Sukoon.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ പല്ലുകളുടെ കടയിൽ ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത്."
                },
                "exampleAr": "دِينِ · قَدْ"
              },
              {
                "letterAr": "ذ",
                "nameAr": "ذَال",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tongue tip at upper front teeth edge, voiced and completely light (never make it heavy like ظ).",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു (ظ പോലെ കനമാക്കരുത്)."
                },
                "exampleAr": "ذَٰلِكَ · أَخَذَ"
              },
              {
                "letterAr": "ر",
                "nameAr": "رَاء",
                "tone": "conditional",
                "category": {
                  "en": "Conditionally Heavy or Light",
                  "ml": "സന്ദർഭമനുസരിച്ച് കനവും നേർമയും"
                },
                "note": {
                  "en": "Heavy with Fathah/Dammah; light with Kasrah (Tarqeeq ar-Raa) and specific Sukoon cases.",
                  "ml": "ഫത്ഹ്, ളമ്മ് എന്നിവയിൽ കനത്തിലും, കസ്റിലും ചില സുകൂൻ അവസ്ഥകളിലും നേർപ്പിച്ചും ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "رَبِّ · بَرِقَ · فِرْعَوْنَ"
              },
              {
                "letterAr": "ز",
                "nameAr": "زَاي",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Sharp buzzing Safir sound with tongue tip near lower front teeth, always light.",
                  "ml": "കീഴത്തെ മുൻപല്ലുകൾക്ക് സമീപത്ത് നിന്ന് സഫീർ ശബ്ദത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "زَكَرِيَّا · رِزْقًا"
              },
              {
                "letterAr": "س",
                "nameAr": "سِين",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Clean light whistle (Safir) — keep distinct from heavy ص.",
                  "ml": "ശുദ്ധവും നേർപ്പിച്ചതുമായ സഫീർ ശബ്ദം; കനമുള്ള ص-യുമായി മാറിപ്പോകരുത്."
                },
                "exampleAr": "سَبَّحَ · السَّمَاءِ"
              },
              {
                "letterAr": "ش",
                "nameAr": "شِين",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Spreading breath sound (Tafashshi) from the middle of the tongue, always light.",
                  "ml": "നാക്കിന്റെ മധ്യത്തിൽ നിന്ന് വായു പരത്തി (തഫശ്ശി) നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "شَرِبَ · شَكَرَ"
              },
              {
                "letterAr": "ص",
                "nameAr": "صَاد",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Heavy elevated whistle letter with full tongue elevation.",
                  "ml": "നാക്ക് മുകളിലേക്ക് ഉയർത്തി കനത്തിൽ ഉച്ചരിക്കുന്ന സഫീർ അക്ഷരം."
                },
                "exampleAr": "الصِّرَاطَ · صَالِحًا"
              },
              {
                "letterAr": "ض",
                "nameAr": "ضَاد",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Edge(s) of the tongue pressed against upper molars with fullness and Istitalah.",
                  "ml": "നാക്കിന്റെ വശം മുകളിലെ അണപ്പല്ലുകളിൽ അമർത്തി കനത്തിൽ ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "الضَّالِّينَ · أَرْضًا"
              },
              {
                "letterAr": "ط",
                "nameAr": "طَاء",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Strongest Arabic letter — always heavy with Qalqalah when carrying Sukoon.",
                  "ml": "ഏറ്റവും ശക്തിയുള്ള കനമുള്ള അക്ഷരം; സുകൂനിൽ ശക്തമായ ഖൽഖലത്ത് ഉണ്ടാകും."
                },
                "exampleAr": "طُوًى · مُحِيطٌ"
              },
              {
                "letterAr": "ظ",
                "nameAr": "ظَاء",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Tongue tip at upper front teeth edge like ذ, but with full heavy back-tongue elevation.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊട്ട് നാക്കിന്റെ പിൻഭാഗം ഉയർത്തി കനത്തിൽ ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "ظَلَمُوا · عَظِيمٌ"
              },
              {
                "letterAr": "ع",
                "nameAr": "عَيْن",
                "tone": "light",
                "category": {
                  "en": "Always Light · Middle Throat",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · മധ്യ തൊണ്ട"
                },
                "note": {
                  "en": "Produced smoothly from the middle throat (epiglottis area); avoid nasalizing it.",
                  "ml": "തൊണ്ടയുടെ മധ്യഭാഗത്ത് (ലിസാനുൽ മിസ്മാർ) നിന്ന് മൂക്കിൽ കലർത്താതെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "عَبَدَ · يَعْلَمُونَ"
              },
              {
                "letterAr": "غ",
                "nameAr": "غَيْن",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la) · Upper Throat",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Voiced heavy letter from the upper throat / soft palate region.",
                  "ml": "തൊണ്ടയുടെ വായ്‌ഭാഗത്ത് നിന്ന് ശബ്ദത്തോടെ കനത്തിൽ ഉച്ചരിക്കുന്ന അക്ഷരം."
                },
                "exampleAr": "غَيْرِ · المَغْضُوبِ"
              },
              {
                "letterAr": "ف",
                "nameAr": "فَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Inner edge of the lower lip meets the tips of the upper front teeth lightly.",
                  "ml": "മുകളിലെ മുൻപല്ലുകളുടെ അറ്റം കീഴ്ചുണ്ടിന്റെ ഉൾഭാഗത്ത് തൊട്ട് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "فَشَكَرَ · فِيهِ"
              },
              {
                "letterAr": "ق",
                "nameAr": "قَاف",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Deepest tongue root against the soft palate; always heavy with Qalqalah on Sukoon.",
                  "ml": "നാക്കിന്റെ അങ്ങേ അറ്റം മൃദുവായ അണ്ണാക്കിൽ തട്ടി കനത്തിൽ ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത്."
                },
                "exampleAr": "قُلْ · خَلَقَ · حَقٌّ"
              },
              {
                "letterAr": "ك",
                "nameAr": "كَاف",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tongue root slightly forward of ق against the hard/soft palate; always light with gentle Hams on Sukoon.",
                  "ml": "ق-നേക്കാൾ അല്പം മുന്നിൽ നിന്ന് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു; സുകൂനിൽ നേരിയ ശ്വാസം (ഹംസ്) ഉണ്ടാകും."
                },
                "exampleAr": "كَانَ · أَكْبَرُ"
              },
              {
                "letterAr": "ل",
                "nameAr": "لَام",
                "tone": "conditional",
                "category": {
                  "en": "Light (Heavy only in اللَّهُ)",
                  "ml": "നേർപ്പിച്ചത് (اللَّهُ-വിൽ മാത്രം കനം വരും)"
                },
                "note": {
                  "en": "Always light except in the Name of Allah (اللَّهُ) when preceded by Fathah or Dammah.",
                  "ml": "സാധാരണ എപ്പോഴും നേർപ്പിച്ചാണ്; എന്നാൽ اللَّهُ എന്ന പദത്തിൽ മുമ്പ് ഫത്ഹോ ളമ്മോ വന്നാൽ കനത്തിൽ ഉച്ചരിക്കണം."
                },
                "exampleAr": "لَهُ · قَالَ اللَّهُ · بِسْمِ اللَّهِ"
              },
              {
                "letterAr": "م",
                "nameAr": "مِيم",
                "tone": "light",
                "category": {
                  "en": "Always Light · Lips + Khayshoom",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · ചുണ്ട് + മൂക്ക്"
                },
                "note": {
                  "en": "Lips close together gently with nasal resonance (Ghunnah); always light.",
                  "ml": "ഇരു ചുണ്ടുകളും ചേർത്ത് നേരിയ മണത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "مَالِكِ · ثُمَّ"
              },
              {
                "letterAr": "ن",
                "nameAr": "نُون",
                "tone": "light",
                "category": {
                  "en": "Always Light · Tongue + Khayshoom",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · നാക്ക് + മൂക്ക്"
                },
                "note": {
                  "en": "Tongue tip at upper gums accompanied by nasal Ghunnah; always light.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ പല്ലുകളുടെ കടയിൽ തൊട്ട് മൂക്കിലൂടെയുള്ള ശബ്ദത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "نَعْبُدُ · إِنَّ"
              },
              {
                "letterAr": "ه",
                "nameAr": "هَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light · Deepest Throat",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · തൊണ്ടയുടെ അങ്ങേ അറ്റം"
                },
                "note": {
                  "en": "Soft airflow from the vocal cords (Aqsa al-Halq); give full clarity on Sukoon and end of words.",
                  "ml": "തൊണ്ടയുടെ അങ്ങേ അറ്റത്ത് (സ്വരതന്തുക്കൾ) നിന്ന് തെളിച്ചത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "اهْدِنَا · اللَّهُ"
              },
              {
                "letterAr": "و",
                "nameAr": "وَاو",
                "tone": "light",
                "category": {
                  "en": "Always Light · Lips / Jawf",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · ചുണ്ടുകൾ"
                },
                "note": {
                  "en": "Round both lips cleanly without pinching; acts as a Madd letter when Sakinah after Dammah.",
                  "ml": "ഇരു ചുണ്ടുകളും വട്ടത്തിൽ കൂട്ടി നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു; ളമ്മിന് ശേഷം സുകൂനായി വന്നാൽ മദ്ദാകും."
                },
                "exampleAr": "وَلَا · يَقُولُ"
              },
              {
                "letterAr": "ي",
                "nameAr": "يَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light · Tongue / Jawf",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · നാക്കിന്റെ മധ്യം"
                },
                "note": {
                  "en": "Middle tongue rises toward palate; acts as a Madd letter when Sakinah after Kasrah.",
                  "ml": "നാക്കിന്റെ മധ്യം ഉയർത്തി നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു; കസ്റിന് ശേഷം സുകൂനായി വന്നാൽ മദ്ദാകും."
                },
                "exampleAr": "يَوْمِ · قِيلَ"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l2",
        "lessonNumber": 2,
        "title": {
          "en": "Tafkheem (Heavy) vs. Tarqeeq (Light)",
          "ml": "തഫ്ഖീം (കനം) & തർഖീഖ് (നേർമ)"
        },
        "subtitle": {
          "en": "Huruf al-Isti'la, Conditional ا ل ر & Huruf al-Istifalah",
          "ml": "ഇസ്തിഅ്‌ലാഅ് അക്ഷരങ്ങൾ, ا ل ر, ഇസ്തിഫാല അക്ഷരങ്ങൾ"
        },
        "arabicTitle": "التَّفْخِيمُ وَالتَّرْقِيقُ",
        "pagesRef": "3–6",
        "accentLight": "#C62828",
        "accentDark": "#FF8A80",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "Three Letter Weight Groups",
              "ml": "അക്ഷരങ്ങളുടെ മൂന്ന് വിഭാഗങ്ങൾ"
            },
            "leftTitle": {
              "en": "Group & Rule",
              "ml": "വിഭാഗവും നിയമവും"
            },
            "rightTitle": {
              "en": "Count & Characteristics",
              "ml": "എണ്ണവും സ്വഭാവവും"
            },
            "rows": [
              {
                "aspect": {
                  "en": "1. Always Heavy (Tafkheem)",
                  "ml": "1. എപ്പോഴും കനം (തഫ്ഖീം)"
                },
                "leftValue": {
                  "en": "Huruf al-Isti'la: Back of the tongue always rises toward the upper palate.",
                  "ml": "ഹുറൂഫുൽ ഇസ്തിഅ്‌ലാഅ്: നാക്കിന്റെ പിൻഭാഗം ഉയർത്തി എപ്പോഴും കനത്തിൽ ഉച്ചരിക്കണം."
                },
                "rightValue": {
                  "en": "7 Heavy Letters (never pronounced light).",
                  "ml": "7 കനത്ത അക്ഷരങ്ങൾ (ഒരിക്കലും നേർപ്പിക്കരുത്)."
                },
                "rightAr": "خ ص ض غ ط ق ظ"
              },
              {
                "aspect": {
                  "en": "2. Conditional Weight",
                  "ml": "2. സന്ദർഭാനുസൃതം"
                },
                "leftValue": {
                  "en": "Sometimes heavy and sometimes light depending on surrounding vowels or letters.",
                  "ml": "തൊട്ടടുത്ത ഹറകത്തുകളും അക്ഷരങ്ങളും അനുസരിച്ച് ചിലപ്പോൾ കനത്തിലും ചിലപ്പോൾ നേർപ്പിച്ചും വരും."
                },
                "rightValue": {
                  "en": "3 Conditional Letters (Alif, Lam of Allah, Raa).",
                  "ml": "3 അക്ഷരങ്ങൾ (അലിഫ്, അല്ലാഹുവിലെ ലാം, റാഅ്)."
                },
                "rightAr": "ا  ل  ر"
              },
              {
                "aspect": {
                  "en": "3. Always Light (Tarqeeq)",
                  "ml": "3. എപ്പോഴും നേർമ (തർഖീഖ്)"
                },
                "leftValue": {
                  "en": "Huruf al-Istifalah: Remaining letters stay thin and relaxed; never thicken them next to heavy letters.",
                  "ml": "ഹുറൂഫുൽ ഇസ്തിഫാല: ബാക്കി അക്ഷരങ്ങളെല്ലാം എപ്പോഴും നേർപ്പിച്ചാണ് ഉച്ചരിക്കേണ്ടത്."
                },
                "rightValue": {
                  "en": "Remaining 18 Light Letters (keep light even beside heavy letters).",
                  "ml": "ബാക്കിയുള്ള 18 അക്ഷരങ്ങൾ (കനമുള്ള അക്ഷരത്തോട് ചേർന്നാലും കനമാക്കരുത്)."
                },
                "rightAr": "أ ب ت ث ج ح د ذ ز س ش ع ف ك م ن هـ و ي"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Key Practical Rules & Common Mistakes",
              "ml": "പ്രായോഗിക നിയമങ്ങളും ശ്രദ്ധിക്കേണ്ട പിഴവുകളും"
            },
            "items": [
              {
                "title": {
                  "en": "Keep Light Letters Light Beside Heavy Letters",
                  "ml": "കനമുള്ള അക്ഷരത്തിനടുത്തുള്ള നേർത്ത അക്ഷരം കനമാക്കരുത്"
                },
                "detail": {
                  "en": "When a light letter meets a heavy letter, keep each letter pure: pronounce Hamza (أَ) light, Khaa (خَ) heavy, and Dhal (ذَ) light again without letting heaviness spill over.",
                  "ml": "കനമുള്ള അക്ഷരത്തോട് ചേർന്നുവരുന്ന നേർത്ത അക്ഷരങ്ങളിലേക്ക് കനം പടർത്തരുത്. ഉദാഹരണമായി ആദ്യത്തെയും അവസാനത്തെയും നേർത്ത അക്ഷരങ്ങൾ നേർപ്പിച്ച് തന്നെ ഉച്ചരിക്കുകയും മധ്യത്തിലുള്ള കനത്ത അക്ഷരം മാത്രം കനത്തിൽ ഓതുകയും വേണം."
                },
                "examplesAr": [
                  "أَخَذَ",
                  "مَخْمَصَةٍ",
                  "خَلَقَ",
                  "عَصَا",
                  "مُخْلِصِينَ"
                ]
              },
              {
                "title": {
                  "en": "How the 3 Conditional Letters (ا ل ر) Behave",
                  "ml": "അലിഫ്, ലാം, റാഅ് എന്നിവയുടെ നിയമ സംഗ്രഹം"
                },
                "detail": {
                  "en": "Alif follows the letter before it (heavy after heavy, light after light). Lam is heavy only in the Name of Allah preceded by Fathah or Dammah. Raa depends on its vowel and surrounding Kasrah or Fathah/Dammah.",
                  "ml": "മദ്ദ് അലിഫ് തൊട്ടുമുമ്പുള്ള അക്ഷരത്തെ പിന്തുടരുന്നു (കനമുള്ള അക്ഷരത്തിന് ശേഷം കനത്തിലും നേർത്തവയ്ക്ക് ശേഷം നേർപ്പിച്ചും). ലാം \"അല്ലാഹു\" എന്ന പദത്തിൽ ഫത്ഹിനോ ളമ്മിനോ ശേഷം മാത്രം കനമാകും. റാഅ് ഹറകത്തും സുകൂനും അനുസരിച്ച് മാറും."
                },
                "examplesAr": [
                  "قَالَ · كَانَ",
                  "قُلْ هُوَ اللَّهُ · بِسْمِ اللَّهِ",
                  "رَبِّ · رِزْقًا"
                ]
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_2",
    "unitNumber": 2,
    "title": {
      "en": "Makharij Foundations: 5 Zones & Throat",
      "ml": "മഖ്‌റജുകളുടെ അടിസ്ഥാനം: 5 സ്ഥാനങ്ങളും തൊണ്ടയും"
    },
    "subtitle": {
      "en": "Anatomical vocal-tract diagrams & 6 Throat Letters",
      "ml": "ശരീരശാസ്ത്ര ചിത്രസഹിതം 5 സ്ഥാനങ്ങളും തൊണ്ടയിലെ 6 അക്ഷരങ്ങളും"
    },
    "arabicTitle": "مَخَارِجُ الحُرُوفِ",
    "pagesRange": "7–13",
    "accentLight": "#0277BD",
    "accentDark": "#64B5F6",
    "lessons": [
      {
        "id": "ttq_l3",
        "lessonNumber": 3,
        "title": {
          "en": "The 5 Major Articulation Zones",
          "ml": "അക്ഷരങ്ങളുടെ 5 പ്രധാന ഉച്ചാരണ സ്ഥാനങ്ങൾ"
        },
        "subtitle": {
          "en": "Al-Jawf, Al-Halq, Al-Lisan, Ash-Shafatan & Al-Khayshoom",
          "ml": "അൽ-ജൗഫ്, അൽ-ഹൽഖ്, അൽ-ലിസാൻ, അശ്ശഫതാൻ, അൽ-ഖൈശൂം"
        },
        "arabicTitle": "المَخَارِجُ الخَمْسَةُ",
        "pagesRef": "7–9",
        "accentLight": "#0277BD",
        "accentDark": "#64B5F6",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makharij_sagittal_zones.png",
            "title": {
              "en": "Sagittal Map of the 5 Articulation Zones",
              "ml": "5 പ്രധാന ഉച്ചാരണ സ്ഥാനങ്ങളുടെ ചിത്രം"
            },
            "caption": {
              "en": "Every Arabic letter originates from one of five main areas inside the vocal tract.",
              "ml": "അറബി അക്ഷരങ്ങളെല്ലാം താഴെ കാണുന്ന അഞ്ച് പ്രധാന മേഖലകളിൽ നിന്നാണ് ഉത്ഭവിക്കുന്നത്."
            },
            "labels": [
              {
                "en": "1. Al-Jawf (الجَوْف): Empty space of throat & mouth — Madd letters ا و ي",
                "ml": "1. അൽ-ജൗഫ് (الجَوْف): തൊണ്ടയുടെയും വായയുടെയും ഉള്ളിലെ ശൂന്യത — മദ്ദ് അക്ഷരങ്ങൾ (ا و ي)"
              },
              {
                "en": "2. Al-Halq (الحَلْق): Throat — 6 letters (ء هـ · ع ح · غ خ)",
                "ml": "2. അൽ-ഹൽഖ് (الحَلْق): തൊണ്ട — 6 അക്ഷരങ്ങൾ (ء هـ · ع ح · غ خ)"
              },
              {
                "en": "3. Al-Lisan (اللِّسَان): Tongue — 18 letters across 10 sub-points",
                "ml": "3. അൽ-ലിസാൻ (اللِّسَان): നാക്ക് — 10 സ്ഥാനങ്ങളിലായി 18 അക്ഷരങ്ങൾ"
              },
              {
                "en": "4. Ash-Shafatan (الشَّفَتَان): Lips — 4 letters (ف و ب م)",
                "ml": "4. അശ്ശഫതാൻ (الشَّفَتَان): ചുണ്ടുകൾ — 4 അക്ഷരങ്ങൾ (ف و ب م)"
              },
              {
                "en": "5. Al-Khayshoom (الخَيْشُوم): Nasal passage — Ghunnah resonance of ن & م",
                "ml": "5. അൽ-ഖൈശൂം (الخَيْشُوم): മൂക്കിന്റെ ഉൾഭാഗം — നൂൻ, മീം എന്നിവയുടെ മണം (ഗുന്നത്ത്)"
              }
            ]
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makharij_overview_panels.png",
            "title": {
              "en": "Articulation Cross-Sections Overview",
              "ml": "ഉച്ചാരണ അവയവങ്ങളുടെ ക്രോസ്-സെക്ഷൻ ചിത്രം"
            },
            "caption": {
              "en": "Visual comparison of lip closure, tongue elevation, nasal opening, and throat constriction.",
              "ml": "ചുണ്ടുകളുടെ ചേർച്ച, നാക്കിന്റെ ചലനം, മൂക്കിലൂടെയുള്ള ശബ്ദപ്രവാഹം, തൊണ്ടയുടെ സങ്കോചം എന്നിവയുടെ ചിത്രീകരണം."
            }
          }
        ]
      },
      {
        "id": "ttq_l4",
        "lessonNumber": 4,
        "title": {
          "en": "Throat Part 1: Deepest & Middle Throat",
          "ml": "തൊണ്ടയുടെ അങ്ങേ അറ്റവും മധ്യഭാഗവും"
        },
        "subtitle": {
          "en": "Aqsa al-Halq (ء هـ) & Wasat al-Halq (ع ح)",
          "ml": "അഖ്സ്വൽ ഹൽഖ് (ء هـ) & വസതുൽ ഹൽഖ് (ع ح)"
        },
        "arabicTitle": "أَقْصَى الحَلْقِ وَوَسَطُهُ",
        "pagesRef": "10–12",
        "accentLight": "#00838F",
        "accentDark": "#4DD0E1",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/halq_aqsa.png",
            "title": {
              "en": "1. Deepest Throat — Aqsa al-Halq (ء هـ)",
              "ml": "1. തൊണ്ടയുടെ അങ്ങേ അറ്റം — അഖ്സ്വൽ ഹൽഖ് (ء هـ)"
            },
            "caption": {
              "en": "Articulated from the vocal cords region (منطقة الأوتار الصوتية) at the base of the throat.",
              "ml": "തൊണ്ടയുടെ ഏറ്റവും താഴെ സ്വരതന്തുക്കളുടെ ഭാഗത്ത് (തൊണ്ടയുടെ അങ്ങേ അറ്റം) നിന്ന് ഉച്ചരിക്കുന്നു."
            },
            "labels": [
              {
                "en": "Hamza (ء): Crisp glottal stop/release without excessive tension or throat popping.",
                "ml": "ഹംസ (ء): സ്വരതന്തുക്കൾ കൃത്യമായി അടച്ചു തുറന്ന് ഉച്ചരിക്കുന്നു; അമിത ബലം ഒഴിവാക്കുക."
              },
              {
                "en": "Haa (هـ): Smooth, open breath from the vocal cords; keep it distinct on Sukoon like اهْدِنَا.",
                "ml": "ഹാഅ് (هـ): സുഗമമായ ശ്വാസത്തോടെ ഉച്ചരിക്കുന്നു; اهْدِنَا പോലുള്ള സുകൂനിൽ വ്യക്തമായി കേൾക്കണം."
              }
            ]
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/halq_wasat.png",
            "title": {
              "en": "2. Middle Throat — Wasat al-Halq (ع ح)",
              "ml": "2. തൊണ്ടയുടെ മധ്യഭാഗം — വസതുൽ ഹൽഖ് (ع ح)"
            },
            "caption": {
              "en": "Articulated at the epiglottis region (منطقة لسان المزمار) in the middle of the throat.",
              "ml": "തൊണ്ടയുടെ മധ്യഭാഗത്തെ എപ്പിഗ്ലോട്ടിസ് (ലിസാനുൽ മിസ്മാർ) ഭാഗത്ത് നിന്ന് ഉച്ചരിക്കുന്നു."
            },
            "labels": [
              {
                "en": "'Ayn (ع): Smooth voiced resonance from middle throat; never let it drift into the nose.",
                "ml": "ഐൻ (ع): തൊണ്ടയുടെ മധ്യത്തിൽ നിന്ന് മൂക്കിലേക്ക് പോകാതെ വ്യക്തമായി ഉച്ചരിക്കുന്നു."
              },
              {
                "en": "Haa (ح): Clear, frictionless breath sound — thinner and sharper than هـ.",
                "ml": "ഹാഅ് (ح): هـ-നേക്കാൾ തെളിഞ്ഞതും നേർത്തതുമായ വായു പ്രവാഹത്തോടെ തൊണ്ടയുടെ മധ്യത്തിൽ നിന്ന് ഉച്ചരിക്കുന്നു."
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Practice Words",
              "ml": "പരിശീലന പദങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "Aqsa & Wasat al-Halq Drills",
                  "ml": "തൊണ്ടയുടെ അറ്റവും മധ്യവും പരിശീലനം"
                },
                "badgeAr": "ء هـ · ع ح",
                "detail": {
                  "en": "Recite slowly, sensing each letter's exact throat depth without tightening the jaw.",
                  "ml": "താടിയെല്ലിന് അമിത സമ്മർദ്ദം നൽകാതെ തൊണ്ടയിലെ കൃത്യമായ ആഴത്തിൽ നിന്ന് പതുക്കെ ഉച്ചരിച്ചു ശീലിക്കുക."
                },
                "examplesAr": [
                  "أَعُوذُ",
                  "اهْدِنَا",
                  "نَعْبُدُ",
                  "الرَّحْمَٰنِ",
                  "يُؤْمِنُونَ"
                ]
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l5",
        "lessonNumber": 5,
        "title": {
          "en": "Throat Part 2: Upper Throat (غ خ)",
          "ml": "തൊണ്ടയുടെ വായ് ഭാഗം (അദ്നൽ ഹൽഖ് — غ خ)"
        },
        "subtitle": {
          "en": "Adna al-Halq — tongue root & soft palate",
          "ml": "നാക്കിന്റെ കടയും മൃദുവായ അണ്ണാക്കും ചേരുന്ന ഭാഗം"
        },
        "arabicTitle": "أَدْنَى الحَلْقِ",
        "pagesRef": "13",
        "accentLight": "#00695C",
        "accentDark": "#4DB6AC",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/halq_adna.png",
            "title": {
              "en": "3. Upper Throat — Adna al-Halq (غ خ)",
              "ml": "3. തൊണ്ടയുടെ വായ് ഭാഗം — അദ്നൽ ഹൽഖ് (غ خ)"
            },
            "caption": {
              "en": "Originates where the root of the tongue meets the fleshy soft palate/uvula (جذر اللسان مع الحنك اللحمي).",
              "ml": "തൊണ്ടയുടെ മുകൾഭാഗത്ത് നാക്കിന്റെ വേരും മൃദുവായ അണ്ണാക്കും (ഹനകുൽ ലഹ്മി) ചേരുന്ന ഭാഗത്ത് നിന്ന് ഉത്ഭവിക്കുന്നു."
            },
            "labels": [
              {
                "en": "Ghayn (غ): Voiced and always heavy; keep it slightly smoother than Khaa (خ).",
                "ml": "ഗൈൻ (غ): ശബ്ദത്തോടെയും കനത്തോടെയും ഉച്ചരിക്കുന്നു; പരുക്കൻ ശബ്ദം ഒഴിവാക്കുക."
              },
              {
                "en": "Khaa (خ): Unvoiced heavy breath from the upper throat; avoid harsh snoring/scraping.",
                "ml": "ഖാഅ് (خ): കനമുള്ള ശ്വാസത്തോടെ തൊണ്ടയുടെ മുകൾഭാഗത്ത് നിന്ന് ഉച്ചരിക്കുന്നു; അമിതമായി ഉരസുന്ന ശബ്ദം ഒഴിവാക്കുക."
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Practice Words",
              "ml": "പരിശീലന പദങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "Ghayn & Khaa Clarity",
                  "ml": "غ · خ വ്യക്തത പരിശീലനം"
                },
                "badgeAr": "غ خ",
                "detail": {
                  "en": "Watch that غ before heavy ض (as in المَغْضُوبِ) stays smooth without turning into ق or Qalqalah bounce.",
                  "ml": "المَغْضُوبِ പോലുള്ള പദങ്ങളിൽ غ-ന് സുകൂൻ വരുമ്പോൾ ق പോലെയോ ഖൽഖലത്ത് പോലെയോ തട്ടാതെ സുഗമമായി ഉച്ചരിക്കണം."
                },
                "examplesAr": [
                  "غَيْرِ",
                  "المَغْضُوبِ",
                  "خَالِدِينَ",
                  "يَخْلُقُ"
                ]
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_3",
    "unitNumber": 3,
    "title": {
      "en": "Core Harakat, Raa & Ism al-Jalalah",
      "ml": "ഹറകത്തുകൾ, റാഅ്, അല്ലാഹുവിന്റെ നാമം"
    },
    "subtitle": {
      "en": "Fathah/Kasrah/Dammah contrast, Tarqeeq ar-Raa & اللَّهُ",
      "ml": "ഫത്ഹ്, കസ്ർ, ളമ്മ് പരിശീലനം, റാഇന്റെ തർഖീഖ്, اللَّهُ"
    },
    "arabicTitle": "الحَرَكَاتُ وَالرَّاءُ وَالجَلَالَةُ",
    "pagesRange": "14–28",
    "accentLight": "#B45309",
    "accentDark": "#FFB74D",
    "lessons": [
      {
        "id": "ttq_l6",
        "lessonNumber": 6,
        "title": {
          "en": "Fathah, Kasrah & Dammah Balance",
          "ml": "ഫത്ഹ്, കസ്ർ, ളമ്മ് ഉച്ചാരണ സന്തുലനം"
        },
        "subtitle": {
          "en": "Preventing vowel slant (Imalah) & multi-vowel drills",
          "ml": "സ്വരങ്ങൾ ചരിഞ്ഞുപോകാതെ ഉച്ചരിക്കലും വാക്ക് പരിശീലനവും"
        },
        "arabicTitle": "الحَرَكَاتُ الثَّلَاثُ",
        "pagesRef": "14–27",
        "accentLight": "#B45309",
        "accentDark": "#FFB74D",
        "blocks": [
          {
            "kind": "ruleList",
            "title": {
              "en": "Core Rules of the Three Harakat",
              "ml": "മൂന്ന് ഹറകത്തുകളുടെ പ്രധാന നിയമങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "Fathah (ـَ) — Clean Mouth Opening",
                  "ml": "ഫത്ഹ് (ـَ) — കൃത്യമായ വായ തുറക്കൽ"
                },
                "badgeAr": "أَ خَ ذَ",
                "detail": {
                  "en": "Open the mouth vertically for light letters (أَ, ذَ) and maintain vertical resonance for heavy letters (خَ) without rounding the lips.",
                  "ml": "നേർത്ത അക്ഷരങ്ങളിൽ (أَ, ذَ) വായ നേരെ തുറന്നും, കനമുള്ളവയിൽ (خَ) ചുണ്ട് ഉരുട്ടാതെ കനം നൽകിയും ഉച്ചരിക്കുക."
                },
                "examplesAr": [
                  "أَخَذَ",
                  "فَخَلَفَ",
                  "كَتَبَ"
                ]
              },
              {
                "title": {
                  "en": "Kasrah (ـِ) & Dammah (ـُ)",
                  "ml": "കസ്ർ (ـِ) & ളമ്മ് (ـُ)"
                },
                "badgeAr": "شَرِبَ · ذُبِحَ",
                "detail": {
                  "en": "Lower the jaw clearly for a crisp Kasrah (never half-\"e\"), and round the lips cleanly forward for Dammah (never slackened into \"o\").",
                  "ml": "കസ്റിൽ താഴത്തെ താടി വ്യക്തമായി താഴ്ത്തുക; ളമ്മിൽ ചുണ്ടുകൾ കൃത്യമായി മുന്നോട്ട് ഉരുട്ടുക."
                },
                "examplesAr": [
                  "شَرِبَ",
                  "رَضِيَ فَشَكَرَ",
                  "أَحَدَ عَشَرَ",
                  "عَبَدَ وَحَمِدَ",
                  "ذُبِحَ وَأُكِلَ"
                ]
              }
            ]
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Vowel-Contrast Letter Reference",
              "ml": "അക്ഷരങ്ങളുടെ കനം-നേർമ പരിശോധന"
            },
            "letters": [
              {
                "letterAr": "أ",
                "nameAr": "أَلِف / هَمْزَة",
                "tone": "conditional",
                "category": {
                  "en": "Conditionally Heavy (Alif) / Light (Hamza)",
                  "ml": "അക്ഷരത്തിനനുസരിച്ച് കനം മാറും (അലിഫ്)"
                },
                "note": {
                  "en": "Hamza is always light (Tarqeeq). Alif Madd follows the preceding letter: heavy after Tafkheem, light after Tarqeeq.",
                  "ml": "ഹംസ എപ്പോഴും നേർപ്പിച്ചാണ് ഉച്ചരിക്കുക. എന്നാൽ മദ്ദ് അലിഫ് തൊട്ടുമുമ്പുള്ള അക്ഷരം കനമുള്ളതാണെങ്കിൽ കനത്തിലും, അല്ലെങ്കിൽ നേർപ്പിച്ചും ഉച്ചരിക്കണം."
                },
                "exampleAr": "قَالَ · كَانَ"
              },
              {
                "letterAr": "ب",
                "nameAr": "بَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Pronounced lightly from both lips; acquires Qalqalah bounce when carrying Sukoon.",
                  "ml": "ഇരു ചുണ്ടുകളിൽ നിന്നും നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂൻ വരുമ്പോൾ ഖൽഖലത്ത് ഉണ്ടാകും."
                },
                "exampleAr": "بِسْمِ · حَبْلٌ"
              },
              {
                "letterAr": "ت",
                "nameAr": "تَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tip of the tongue against the base of the upper front teeth; light with gentle breath on Sukoon.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയ്ക്കൽ ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "تَبَّتْ · يَتْلُو"
              },
              {
                "letterAr": "ث",
                "nameAr": "ثَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tip of the tongue gently touches the edge of the upper front teeth with soft airflow.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊട്ട് മൃദുവായി ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "ثُمَّ · كَثِيرًا"
              },
              {
                "letterAr": "ج",
                "nameAr": "جِيم",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Middle of the tongue against the middle palate; never soften into \"zh\". Qalqalah when Sakinah.",
                  "ml": "നാക്കിന്റെ മധ്യഭാഗം മുകളിലെ അണ്ണാക്കിന്റെ മധ്യത്തിൽ ചേർത്ത് ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത് വരും."
                },
                "exampleAr": "جَعَلَ · أَجْرٌ"
              },
              {
                "letterAr": "ح",
                "nameAr": "حَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light · Middle Throat",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · മധ്യ തൊണ്ട"
                },
                "note": {
                  "en": "Clear, whispery breath from the middle throat (Wasat al-Halq), completely light.",
                  "ml": "തൊണ്ടയുടെ മധ്യഭാഗത്ത് നിന്ന് തെളിഞ്ഞ വായു പ്രവാഹത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "الرَّحْمَٰنِ · حَمِدَ"
              },
              {
                "letterAr": "خ",
                "nameAr": "خَاء",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la) · Upper Throat",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "One of the 7 always-heavy letters (خص ضغط قظ), articulated from the upper throat.",
                  "ml": "എപ്പോഴും കനത്തിൽ ഉച്ചരിക്കേണ്ട 7 അക്ഷരങ്ങളിൽ (خص ضغط قظ) ഒന്ന്. തൊണ്ടയുടെ മുകൾഭാഗത്ത് നിന്ന് വരുന്നു."
                },
                "exampleAr": "خَالِدِينَ · أَخَذَ"
              },
              {
                "letterAr": "د",
                "nameAr": "دَال",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Light letter from tongue tip and upper gum-line; bounces with Qalqalah on Sukoon.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ പല്ലുകളുടെ കടയിൽ ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത്."
                },
                "exampleAr": "دِينِ · قَدْ"
              },
              {
                "letterAr": "ذ",
                "nameAr": "ذَال",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tongue tip at upper front teeth edge, voiced and completely light (never make it heavy like ظ).",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു (ظ പോലെ കനമാക്കരുത്)."
                },
                "exampleAr": "ذَٰلِكَ · أَخَذَ"
              },
              {
                "letterAr": "ر",
                "nameAr": "رَاء",
                "tone": "conditional",
                "category": {
                  "en": "Conditionally Heavy or Light",
                  "ml": "സന്ദർഭമനുസരിച്ച് കനവും നേർമയും"
                },
                "note": {
                  "en": "Heavy with Fathah/Dammah; light with Kasrah (Tarqeeq ar-Raa) and specific Sukoon cases.",
                  "ml": "ഫത്ഹ്, ളമ്മ് എന്നിവയിൽ കനത്തിലും, കസ്റിലും ചില സുകൂൻ അവസ്ഥകളിലും നേർപ്പിച്ചും ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "رَبِّ · بَرِقَ · فِرْعَوْنَ"
              },
              {
                "letterAr": "ز",
                "nameAr": "زَاي",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Sharp buzzing Safir sound with tongue tip near lower front teeth, always light.",
                  "ml": "കീഴത്തെ മുൻപല്ലുകൾക്ക് സമീപത്ത് നിന്ന് സഫീർ ശബ്ദത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "زَكَرِيَّا · رِزْقًا"
              },
              {
                "letterAr": "س",
                "nameAr": "سِين",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Clean light whistle (Safir) — keep distinct from heavy ص.",
                  "ml": "ശുദ്ധവും നേർപ്പിച്ചതുമായ സഫീർ ശബ്ദം; കനമുള്ള ص-യുമായി മാറിപ്പോകരുത്."
                },
                "exampleAr": "سَبَّحَ · السَّمَاءِ"
              },
              {
                "letterAr": "ش",
                "nameAr": "شِين",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Spreading breath sound (Tafashshi) from the middle of the tongue, always light.",
                  "ml": "നാക്കിന്റെ മധ്യത്തിൽ നിന്ന് വായു പരത്തി (തഫശ്ശി) നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "شَرِبَ · شَكَرَ"
              },
              {
                "letterAr": "ص",
                "nameAr": "صَاد",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Heavy elevated whistle letter with full tongue elevation.",
                  "ml": "നാക്ക് മുകളിലേക്ക് ഉയർത്തി കനത്തിൽ ഉച്ചരിക്കുന്ന സഫീർ അക്ഷരം."
                },
                "exampleAr": "الصِّرَاطَ · صَالِحًا"
              },
              {
                "letterAr": "ض",
                "nameAr": "ضَاد",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Edge(s) of the tongue pressed against upper molars with fullness and Istitalah.",
                  "ml": "നാക്കിന്റെ വശം മുകളിലെ അണപ്പല്ലുകളിൽ അമർത്തി കനത്തിൽ ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "الضَّالِّينَ · أَرْضًا"
              },
              {
                "letterAr": "ط",
                "nameAr": "طَاء",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Strongest Arabic letter — always heavy with Qalqalah when carrying Sukoon.",
                  "ml": "ഏറ്റവും ശക്തിയുള്ള കനമുള്ള അക്ഷരം; സുകൂനിൽ ശക്തമായ ഖൽഖലത്ത് ഉണ്ടാകും."
                },
                "exampleAr": "طُوًى · مُحِيطٌ"
              },
              {
                "letterAr": "ظ",
                "nameAr": "ظَاء",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Tongue tip at upper front teeth edge like ذ, but with full heavy back-tongue elevation.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊട്ട് നാക്കിന്റെ പിൻഭാഗം ഉയർത്തി കനത്തിൽ ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "ظَلَمُوا · عَظِيمٌ"
              },
              {
                "letterAr": "ع",
                "nameAr": "عَيْن",
                "tone": "light",
                "category": {
                  "en": "Always Light · Middle Throat",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · മധ്യ തൊണ്ട"
                },
                "note": {
                  "en": "Produced smoothly from the middle throat (epiglottis area); avoid nasalizing it.",
                  "ml": "തൊണ്ടയുടെ മധ്യഭാഗത്ത് (ലിസാനുൽ മിസ്മാർ) നിന്ന് മൂക്കിൽ കലർത്താതെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "عَبَدَ · يَعْلَمُونَ"
              },
              {
                "letterAr": "غ",
                "nameAr": "غَيْن",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la) · Upper Throat",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Voiced heavy letter from the upper throat / soft palate region.",
                  "ml": "തൊണ്ടയുടെ വായ്‌ഭാഗത്ത് നിന്ന് ശബ്ദത്തോടെ കനത്തിൽ ഉച്ചരിക്കുന്ന അക്ഷരം."
                },
                "exampleAr": "غَيْرِ · المَغْضُوبِ"
              },
              {
                "letterAr": "ف",
                "nameAr": "فَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Inner edge of the lower lip meets the tips of the upper front teeth lightly.",
                  "ml": "മുകളിലെ മുൻപല്ലുകളുടെ അറ്റം കീഴ്ചുണ്ടിന്റെ ഉൾഭാഗത്ത് തൊട്ട് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "فَشَكَرَ · فِيهِ"
              },
              {
                "letterAr": "ق",
                "nameAr": "قَاف",
                "tone": "heavy",
                "category": {
                  "en": "Always Heavy (Isti'la)",
                  "ml": "എപ്പോഴും കനമുള്ളത് (ഇസ്തിഅ്‌ലാഅ്)"
                },
                "note": {
                  "en": "Deepest tongue root against the soft palate; always heavy with Qalqalah on Sukoon.",
                  "ml": "നാക്കിന്റെ അങ്ങേ അറ്റം മൃദുവായ അണ്ണാക്കിൽ തട്ടി കനത്തിൽ ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത്."
                },
                "exampleAr": "قُلْ · خَلَقَ · حَقٌّ"
              },
              {
                "letterAr": "ك",
                "nameAr": "كَاف",
                "tone": "light",
                "category": {
                  "en": "Always Light (Istifalah)",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് (ഇസ്തിഫാല)"
                },
                "note": {
                  "en": "Tongue root slightly forward of ق against the hard/soft palate; always light with gentle Hams on Sukoon.",
                  "ml": "ق-നേക്കാൾ അല്പം മുന്നിൽ നിന്ന് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു; സുകൂനിൽ നേരിയ ശ്വാസം (ഹംസ്) ഉണ്ടാകും."
                },
                "exampleAr": "كَانَ · أَكْبَرُ"
              },
              {
                "letterAr": "ل",
                "nameAr": "لَام",
                "tone": "conditional",
                "category": {
                  "en": "Light (Heavy only in اللَّهُ)",
                  "ml": "നേർപ്പിച്ചത് (اللَّهُ-വിൽ മാത്രം കനം വരും)"
                },
                "note": {
                  "en": "Always light except in the Name of Allah (اللَّهُ) when preceded by Fathah or Dammah.",
                  "ml": "സാധാരണ എപ്പോഴും നേർപ്പിച്ചാണ്; എന്നാൽ اللَّهُ എന്ന പദത്തിൽ മുമ്പ് ഫത്ഹോ ളമ്മോ വന്നാൽ കനത്തിൽ ഉച്ചരിക്കണം."
                },
                "exampleAr": "لَهُ · قَالَ اللَّهُ · بِسْمِ اللَّهِ"
              },
              {
                "letterAr": "م",
                "nameAr": "مِيم",
                "tone": "light",
                "category": {
                  "en": "Always Light · Lips + Khayshoom",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · ചുണ്ട് + മൂക്ക്"
                },
                "note": {
                  "en": "Lips close together gently with nasal resonance (Ghunnah); always light.",
                  "ml": "ഇരു ചുണ്ടുകളും ചേർത്ത് നേരിയ മണത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "مَالِكِ · ثُمَّ"
              },
              {
                "letterAr": "ن",
                "nameAr": "نُون",
                "tone": "light",
                "category": {
                  "en": "Always Light · Tongue + Khayshoom",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · നാക്ക് + മൂക്ക്"
                },
                "note": {
                  "en": "Tongue tip at upper gums accompanied by nasal Ghunnah; always light.",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ പല്ലുകളുടെ കടയിൽ തൊട്ട് മൂക്കിലൂടെയുള്ള ശബ്ദത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "نَعْبُدُ · إِنَّ"
              },
              {
                "letterAr": "ه",
                "nameAr": "هَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light · Deepest Throat",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · തൊണ്ടയുടെ അങ്ങേ അറ്റം"
                },
                "note": {
                  "en": "Soft airflow from the vocal cords (Aqsa al-Halq); give full clarity on Sukoon and end of words.",
                  "ml": "തൊണ്ടയുടെ അങ്ങേ അറ്റത്ത് (സ്വരതന്തുക്കൾ) നിന്ന് തെളിച്ചത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "اهْدِنَا · اللَّهُ"
              },
              {
                "letterAr": "و",
                "nameAr": "وَاو",
                "tone": "light",
                "category": {
                  "en": "Always Light · Lips / Jawf",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · ചുണ്ടുകൾ"
                },
                "note": {
                  "en": "Round both lips cleanly without pinching; acts as a Madd letter when Sakinah after Dammah.",
                  "ml": "ഇരു ചുണ്ടുകളും വട്ടത്തിൽ കൂട്ടി നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു; ളമ്മിന് ശേഷം സുകൂനായി വന്നാൽ മദ്ദാകും."
                },
                "exampleAr": "وَلَا · يَقُولُ"
              },
              {
                "letterAr": "ي",
                "nameAr": "يَاء",
                "tone": "light",
                "category": {
                  "en": "Always Light · Tongue / Jawf",
                  "ml": "എപ്പോഴും നേർപ്പിച്ചത് · നാക്കിന്റെ മധ്യം"
                },
                "note": {
                  "en": "Middle tongue rises toward palate; acts as a Madd letter when Sakinah after Kasrah.",
                  "ml": "നാക്കിന്റെ മധ്യം ഉയർത്തി നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു; കസ്റിന് ശേഷം സുകൂനായി വന്നാൽ മദ്ദാകും."
                },
                "exampleAr": "يَوْمِ · قِيلَ"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l7",
        "lessonNumber": 7,
        "title": {
          "en": "Tarqeeq ar-Raa (Light Raa Rules)",
          "ml": "റാഅ് നേർപ്പിച്ച് ഉച്ചരിക്കുന്ന സന്ദർഭങ്ങൾ"
        },
        "subtitle": {
          "en": "Kasrah, Sakinah after Kasrah, and stopping after Yaa/Kasrah",
          "ml": "കസ്റുള്ള റാഅ്, കസ്റിന് ശേഷമുള്ള സുകൂൻ, യാഇന് ശേഷമുള്ള വഖ്ഫ്"
        },
        "arabicTitle": "تَرْقِيقُ الرَّاءِ",
        "pagesRef": "20–24",
        "accentLight": "#D84315",
        "accentDark": "#FF8A65",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "When Raa (ر) is Light vs. Heavy",
              "ml": "റാഅ് എപ്പോൾ നേർപ്പിക്കണം? എപ്പോൾ കനമാക്കണം?"
            },
            "leftTitle": {
              "en": "Light Raa (Tarqeeq)",
              "ml": "നേർപ്പിച്ച റാഅ് (തർഖീഖ്)"
            },
            "rightTitle": {
              "en": "Heavy Raa (Tafkheem)",
              "ml": "കനമുള്ള റാഅ് (തഫ്ഖീം)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Voweled Raa",
                  "ml": "ഹറകത്തുള്ള റാഅ്"
                },
                "leftValue": {
                  "en": "When Raa itself carries Kasrah (رِ)",
                  "ml": "റാഇന് കസ്ർ വന്നാൽ (رِ)"
                },
                "rightValue": {
                  "en": "When Raa carries Fathah or Dammah (رَ / رُ)",
                  "ml": "റാഇന് ഫത്ഹോ ളമ്മോ വന്നാൽ (رَ / رُ)"
                },
                "leftAr": "بَرِقَ · شَرِبَ",
                "rightAr": "رَبِّ · رُزِقْنَا"
              },
              {
                "aspect": {
                  "en": "Raa Sakinah",
                  "ml": "സുകൂനുള്ള റാഅ്"
                },
                "leftValue": {
                  "en": "Raa Sakinah after original Kasrah with no Isti'la letter right after it",
                  "ml": "അസലായ കസ്റിന് ശേഷം റാഅ് സുകൂനായി വരിക (ശേഷം ഇസ്തിഅ്‌ലാഅ് അക്ഷരം ഇല്ലെങ്കിൽ)"
                },
                "rightValue": {
                  "en": "Raa Sakinah after Fathah/Dammah, or followed by an Isti'la letter in same word",
                  "ml": "ഫത്ഹിനോ ളമ്മിനോ ശേഷമുള്ള റാഅ് സുകൂൻ, അല്ലെങ്കിൽ ശേഷം ഇസ്തിഅ്‌ലാഅ് അക്ഷരം വന്നാൽ"
                },
                "leftAr": "فِرْعَوْنَ · أَنذِرْهُمْ",
                "rightAr": "قَرْيَةً · مِرْصَادًا"
              },
              {
                "aspect": {
                  "en": "Stopping (Waqf)",
                  "ml": "വഖ്ഫ് ചെയ്യുമ്പോൾ"
                },
                "leftValue": {
                  "en": "Stopping on Raa preceded by Sukoon + Kasrah (حِجْرْ) or Yaa Sakinah (قَدِيرْ)",
                  "ml": "കസ്റും സുകൂനും ശേഷമുള്ള വഖ്ഫ് (حِجْرْ) അല്ലെങ്കിൽ യാഅ് സുകൂനിന് ശേഷം (قَدِيرْ)"
                },
                "rightValue": {
                  "en": "Stopping on Raa preceded by Fathah/Dammah or Alif/Waw Madd",
                  "ml": "ഫത്ഹ്/ളമ്മ് അല്ലെങ്കിൽ അലിഫ്/വാവ് മദ്ദിന് ശേഷം വഖ്ഫ് ചെയ്താൽ"
                },
                "leftAr": "حِجْرْ · قَدِيرْ · خَيْرْ",
                "rightAr": "القَدْرْ · الغَفُورْ · النَّارْ"
              },
              {
                "aspect": {
                  "en": "Special Words & Imalah",
                  "ml": "പ്രത്യേക പദങ്ങളും ഇമാലയും"
                },
                "leftValue": {
                  "en": "Imalah (مَجْر۪يهَا) is always light; in القِطْرِ on pause, Tarqeeq is preferred.",
                  "ml": "ഇമാലയുള്ള مَجْر۪يهَا എപ്പോഴും നേർപ്പിച്ചതാണ്; القِطْرِ നിർത്തുമ്പോൾ തർഖീഖ് ഉത്തമം."
                },
                "rightValue": {
                  "en": "In مِصْرَ on pause, Tafkheem is preferred; فِرْقٍ allows both (Tarqeeq in connection).",
                  "ml": "مِصْرَ നിർത്തുമ്പോൾ തഫ്ഖീം ഉത്തമം; فِرْقٍ എന്നതിൽ ചേർക്കുമ്പോൾ തർഖീഖ് ആവാം."
                },
                "leftAr": "مَجْر۪يهَا · القِطْرِ",
                "rightAr": "مِصْرَ · فِرْقٍ"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l8",
        "lessonNumber": 8,
        "title": {
          "en": "Ism al-Jalalah — Lam in اللَّهُ",
          "ml": "അല്ലാഹു എന്ന പദത്തിലെ ലാം നിയമം"
        },
        "subtitle": {
          "en": "When Lam of اللَّهُ / اللَّهُمَّ is Heavy vs. Light",
          "ml": "اللَّهُ / اللَّهُمَّ കനത്തിലും നേർമയിലും വരുന്ന സന്ദർഭങ്ങൾ"
        },
        "arabicTitle": "لَامُ اسْمِ الجَلَالَةِ",
        "pagesRef": "28",
        "accentLight": "#1B5E20",
        "accentDark": "#81C784",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "Rule of Lam in اللَّهُ and اللَّهُمَّ",
              "ml": "اللَّهُ എന്ന പദത്തിലെ ലാമിന്റെ നിയമം"
            },
            "leftTitle": {
              "en": "Heavy (Tafkheem)",
              "ml": "കനത്തിൽ (തഫ്ഖീം)"
            },
            "rightTitle": {
              "en": "Light (Tarqeeq)",
              "ml": "നേർപ്പിച്ച് (തർഖീഖ്)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Preceding Vowel",
                  "ml": "തൊട്ടുമുമ്പുള്ള ഹറകത്ത്"
                },
                "leftValue": {
                  "en": "Preceded by Fathah (ـَ) or Dammah (ـُ), or starting at the beginning of speech",
                  "ml": "തൊട്ടുമുമ്പിൽ ഫത്ഹോ (ـَ) ളമ്മോ (ـُ) വന്നാൽ (തുടക്കത്തിൽ വായിക്കുമ്പോഴും)"
                },
                "rightValue": {
                  "en": "Preceded by Kasrah (ـِ), whether permanent or joined",
                  "ml": "തൊട്ടുമുമ്പിൽ കസ്ർ (ـِ) വന്നാൽ"
                }
              },
              {
                "aspect": {
                  "en": "Examples",
                  "ml": "ഉദാഹരണങ്ങൾ"
                },
                "leftValue": {
                  "en": "Full throat resonance on Lam",
                  "ml": "നാക്കിന്റെ പിൻഭാഗം ഉയർത്തി കനം നൽകുക"
                },
                "rightValue": {
                  "en": "Light, thin Lam without puffing cheeks",
                  "ml": "കവിൾ വീർപ്പിക്കാതെ നേർപ്പിച്ച് ഉച്ചരിക്കുക"
                },
                "leftAr": "قَالَ اللَّهُ · عَبْدُ اللَّهِ · اللَّهُ",
                "rightAr": "بِسْمِ اللَّهِ · لِلَّهِ · دِينِ اللَّهِ"
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_4",
    "unitNumber": 4,
    "title": {
      "en": "Foundations of Madd (Lengthening)",
      "ml": "മദ്ദിന്റെ അടിസ്ഥാന നിയമങ്ങൾ"
    },
    "subtitle": {
      "en": "Madd Asli, Sifr Mustadir, Madd Far'i, Muttasil/Munfasil & Silah",
      "ml": "മദ്ദ് ത്വബീഈ, സിഫ്ർ മുസ്തദീർ, മുത്തസ്വിൽ, മുൻഫസ്വിൽ, സ്വില"
    },
    "arabicTitle": "أَحْكَامُ المَدِّ",
    "pagesRange": "29–62",
    "accentLight": "#6A1B9A",
    "accentDark": "#CE93D8",
    "lessons": [
      {
        "id": "ttq_l9",
        "lessonNumber": 9,
        "title": {
          "en": "Huruf al-Madd, Madd Asli & Sifr Mustadir",
          "ml": "മദ്ദിന്റെ അക്ഷരങ്ങൾ, മദ്ദ് അസ്‌ലി, സിഫ്ർ മുസ്തദീർ"
        },
        "subtitle": {
          "en": "ا و ي (2 counts) & Silent Alif after Waw al-Jama'ah",
          "ml": "ا و ي (2 ഹറകത്ത് നീട്ടൽ) & വായിക്കാത്ത സിഫ്ർ മുസ്തദീർ"
        },
        "arabicTitle": "المَدُّ الطَّبِيعِيُّ",
        "pagesRef": "29–44",
        "accentLight": "#6A1B9A",
        "accentDark": "#CE93D8",
        "blocks": [
          {
            "kind": "ruleList",
            "title": {
              "en": "Three Letters of Madd (حُرُوفُ المَدّ)",
              "ml": "മദ്ദിന്റെ മൂന്ന് അക്ഷരങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "1. Alif Madd (ا)",
                  "ml": "1. അലിഫ് മദ്ദ് (ا)"
                },
                "badgeAr": "ـَ ا",
                "detail": {
                  "en": "Alif Sakinah preceded by Fathah — stretched 2 counts (Harakatan). Heavy after heavy letters (قَالَ) and light after light letters (كَانَ).",
                  "ml": "ഫത്ഹിന് ശേഷം വരുന്ന അലിഫ് 2 ഹറകത്ത് നീട്ടണം. കനമുള്ള അക്ഷരത്തിന് ശേഷം കനത്തിലും നേർത്തവയ്ക്ക് ശേഷം നേർപ്പിച്ചും നീട്ടുക."
                },
                "examplesAr": [
                  "قَالَ",
                  "كَانَ",
                  "صَادِقِينَ"
                ]
              },
              {
                "title": {
                  "en": "2. Yaa Madd (ي)",
                  "ml": "2. യാഅ് മദ്ദ് (ي)"
                },
                "badgeAr": "ـِ ي",
                "detail": {
                  "en": "Yaa Sakinah preceded by Kasrah — stretched 2 counts.",
                  "ml": "കസ്റിന് ശേഷം സുകൂനായി വരുന്ന യാഅ് 2 ഹറകത്ത് നീട്ടണം."
                },
                "examplesAr": [
                  "فِيهِ",
                  "قِيلَ",
                  "دِينِ"
                ]
              },
              {
                "title": {
                  "en": "3. Waw Madd (و)",
                  "ml": "3. വാവ് മദ്ദ് (و)"
                },
                "badgeAr": "ـُ و",
                "detail": {
                  "en": "Waw Sakinah preceded by Dammah — stretched 2 counts.",
                  "ml": "ളമ്മിന് ശേഷം സുകൂനായി വരുന്ന വാവ് 2 ഹറകത്ത് നീട്ടണം."
                },
                "examplesAr": [
                  "يَقُولُ",
                  "نُورٌ",
                  "غَفُورٌ"
                ]
              },
              {
                "title": {
                  "en": "Sifr Mustadir (ا۟) — Do Not Pronounce",
                  "ml": "സിഫ്ർ മുസ്തദീർ (ا۟) — ഉച്ചരിക്കരുത്"
                },
                "badgeAr": "كُلُوا۟ · جَعَلُوا۟",
                "detail": {
                  "en": "A small round circle above Alif (as at the end of plural verbs كُلُوا۟, جَعَلُوا۟) means the Alif is silent both when continuing and when stopping; stretch only the Waw for 2 counts.",
                  "ml": "كُلُوا۟, جَعَلُوا۟ പോലുള്ള പദങ്ങളിൽ അലിഫിന് മുകളിൽ കാണുന്ന ചെറിയ വട്ടം (സിഫ്ർ മുസ്തദീർ) ആ അലിഫ് എപ്പോഴും ഉച്ചരിക്കരുത് എന്ന് സൂചിപ്പിക്കുന്നു; വാവ് മാത്രം 2 ഹറകത്ത് നീട്ടുക."
                },
                "examplesAr": [
                  "كُلُوا۟",
                  "جَعَلُوا۟",
                  "قَالُوا۟"
                ],
                "isWarning": true
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l10",
        "lessonNumber": 10,
        "title": {
          "en": "Madd Far'i Overview (Secondary Madd)",
          "ml": "മദ്ദ് ഫർഈ (വിപുലമായ മദ്ദ്) പൊതുരൂപം"
        },
        "subtitle": {
          "en": "Madd extended beyond 2 counts due to Hamza (ء) or Sukoon/Shaddah",
          "ml": "ഹംസ (ء) അല്ലെങ്കിൽ സുകൂൻ/ശദ്ദ് കാരണം 2-ൽ കൂടുതൽ നീട്ടുന്ന മദ്ദുകൾ"
        },
        "arabicTitle": "المَدُّ الفَرْعِيُّ",
        "pagesRef": "45–46",
        "accentLight": "#4A148C",
        "accentDark": "#BA68C8",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/madd_fari_tree.png",
            "title": {
              "en": "TTQ Madd Far'i Branching Diagram",
              "ml": "മദ്ദ് ഫർഈ ശാഖകളുടെ ചിത്രം"
            },
            "caption": {
              "en": "When a Madd letter (ا و ي) is followed by Hamza (ء) or Sukoon/Shaddah (ْ / ّ), it branches into secondary Madd.",
              "ml": "മദ്ദ് അക്ഷരത്തിന് (ا و ي) ശേഷം ഹംസ (ء) അല്ലെങ്കിൽ സുകൂൻ/ശദ്ദ് (ْ / ّ) വരുമ്പോഴാണ് മദ്ദ് ഫർഈ ഉണ്ടാകുന്നത്."
            },
            "labels": [
              {
                "en": "Caused by Hamza (ء): Madd Muttasil (جَاءَ), Madd Munfasil (لَا أُقْسِمُ), Madd Silah Kubra (عِنْدَهُ إِلَّا)",
                "ml": "ഹംസ കാരണം: മദ്ദ് മുത്തസ്വിൽ (جَاءَ), മദ്ദ് മുൻഫസ്വിൽ (لَا أُقْسِمُ), മദ്ദ് സ്വില കുബ്റാ (عِنْدَهُ إِلَّا)"
              },
              {
                "en": "Caused by Sukoon / Shaddah: Covered in Phases 2 & 3 (Madd Lazim & Madd 'Arid)",
                "ml": "സുകൂൻ/ശദ്ദ് കാരണം: മദ്ദ് ലാസിം, മദ്ദ് ആരിള് (തുടർന്നുള്ള പാഠങ്ങളിൽ)"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l11",
        "lessonNumber": 11,
        "title": {
          "en": "Madd Muttasil vs. Madd Munfasil",
          "ml": "മദ്ദ് മുത്തസ്വിലും മദ്ദ് മുൻഫസ്വിലും"
        },
        "subtitle": {
          "en": "Same word (4–5 counts Wajib) vs. Two words (2/4/5 counts Jaiz)",
          "ml": "ഒരു വാക്കിൽ (4–5 നിർബന്ധം) vs രണ്ട് വാക്കിൽ (2/4/5 അനുവദനീയം)"
        },
        "arabicTitle": "المُتَّصِلُ وَالمُنْفَصِلُ",
        "pagesRef": "47–55",
        "accentLight": "#1565C0",
        "accentDark": "#64B5F6",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/madd_muttasil_vs_munfasil.png",
            "title": {
              "en": "TTQ Comparison Chart: Muttasil vs. Munfasil",
              "ml": "മദ്ദ് മുത്തസ്വിൽ & മദ്ദ് മുൻഫസ്വിൽ താരതമ്യ ചിത്രം"
            },
            "caption": {
              "en": "Visual rule chart comparing word boundary, ruling (Wajib vs. Jaiz), and count lengths.",
              "ml": "ഒറ്റ വാക്കിലും രണ്ട് വാക്കിലുമായി വരുന്നതിന്റെ വ്യത്യാസവും നിയമവും ഹറകത്തുകളും കാണിക്കുന്ന ചിത്രം."
            }
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Side-by-Side Comparison",
              "ml": "വിശദമായ താരതമ്യം"
            },
            "leftTitle": {
              "en": "Madd Muttasil (مُتَّصِل)",
              "ml": "മദ്ദ് മുത്തസ്വിൽ"
            },
            "rightTitle": {
              "en": "Madd Munfasil (مُنْفَصِل)",
              "ml": "മദ്ദ് മുൻഫസ്വിൽ"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Position",
                  "ml": "സ്ഥാനം"
                },
                "leftValue": {
                  "en": "Madd letter & Hamza in the SAME word (فِي كَلِمَةٍ)",
                  "ml": "മദ്ദും ഹംസയും ഒരേ പദത്തിൽ"
                },
                "rightValue": {
                  "en": "Madd at end of word 1, Hamza at start of word 2 (فِي كَلِمَتَيْنِ)",
                  "ml": "മദ്ദ് ആദ്യ പദത്തിലും ഹംസ രണ്ടാം പദത്തിലും"
                }
              },
              {
                "aspect": {
                  "en": "Ruling & Length",
                  "ml": "നിയമവും അളവും"
                },
                "leftValue": {
                  "en": "Wajib (Mandatory) — 4 or 5 counts",
                  "ml": "വാജിബ് (നിർബന്ധം) — 4 അല്ലെങ്കിൽ 5 ഹറകത്ത്"
                },
                "rightValue": {
                  "en": "Jaiz (Permissible) — 4 or 5 counts (Hafs Shatibiyyah; 2 in short way)",
                  "ml": "ജാഇസ് — 4 അല്ലെങ്കിൽ 5 ഹറകത്ത് (ചില ഖിറാഅത്തിൽ 2)"
                }
              },
              {
                "aspect": {
                  "en": "Examples",
                  "ml": "ഉദാഹരണങ്ങൾ"
                },
                "leftValue": {
                  "en": "Notice single-word Hamza",
                  "ml": "ഒറ്റ പദത്തിൽ ഹംസ"
                },
                "rightValue": {
                  "en": "Notice two-word split (Note: يَا أَيُّهَا is two words)",
                  "ml": "രണ്ട് പദങ്ങളായി പിരിയുന്നു (يَا + أَيُّهَا)"
                },
                "leftAr": "جَاءَ · السَّمَاءِ · سُوءَ · هَٰؤُلَاءِ",
                "rightAr": "لَا أُقْسِمُ · وَلَا أَنتُمْ · إِنَّا أَعْطَيْنَاكَ"
              }
            ]
          },
          {
            "kind": "poem",
            "title": {
              "en": "Classic Tajweed Verse (Tuhfatul Atfal)",
              "ml": "തുഹ്ഫതുൽ അത്ഫാലിലെ തജ്‌വീദ് കവിതാശകലം"
            },
            "linesAr": [
              "فَوَاجِبٌ إِنْ جَاءَ هَمْزٌ بَعْدَ مَدْ  *  فِي كِلْمَةٍ وَذَا بِمُتَّصِلٍ يُعَدْ",
              "وَجَائِزٌ مَدٌّ وَقَصْرٌ إِنْ فُصِلْ  *  كُلٌّ بِكِلْمَةٍ وَهَٰذَا المُنْفَصِلْ"
            ],
            "meaning": {
              "en": "\"Mandatory (Wajib) when Hamza follows Madd inside one word — this is Muttasil. Permissible (Jaiz) to lengthen or shorten when separated across two words — this is Munfasil.\"",
              "ml": "ഒരു പദത്തിൽ തന്നെ മദ്ദിന് ശേഷം ഹംസ വന്നാൽ അത് നിർബന്ധമായ മദ്ദ് മുത്തസ്വിൽ ആകുന്നു; മദ്ദും ഹംസയും രണ്ട് പദങ്ങളിലായി വേർപിരിഞ്ഞു വന്നാൽ അത് ജാഇസായ മദ്ദ് മുൻഫസ്വിൽ ആകുന്നു."
            }
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Examples",
              "ml": "ഖുർആനിൽ നിന്നുള്ള ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Kawthar 108:1",
                  "ml": "സൂറത്തുൽ കൗസർ 108:1"
                },
                "arabicText": "إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ",
                "ruleNote": {
                  "en": "إِنَّا أَعْطَيْنَاكَ shows Madd Munfasil across two words (4–5 counts).",
                  "ml": "إِنَّا أَعْطَيْنَاكَ എന്നത് രണ്ട് വാക്കുകളിലായി വരുന്ന മദ്ദ് മുൻഫസ്വിൽ ആണ്."
                }
              },
              {
                "surahRef": {
                  "en": "An-Nasr 110:1",
                  "ml": "സൂറത്തുന്നസ്ർ 110:1"
                },
                "arabicText": "إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ",
                "ruleNote": {
                  "en": "جَاءَ shows Madd Muttasil inside a single word (4–5 counts Wajib).",
                  "ml": "جَاءَ എന്നത് ഒരേ പദത്തിൽ വരുന്ന നിർബന്ധമായ മദ്ദ് മുത്തസ്വിൽ ആണ്."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l12",
        "lessonNumber": 12,
        "title": {
          "en": "Madd al-Silah (Sughra & Kubra)",
          "ml": "മദ്ദ് സ്വില (സ്വുഗ്റാ & കുബ്റാ)"
        },
        "subtitle": {
          "en": "Stretching Pronoun Ha (ـهُ / ـهِ) & when NOT to stretch",
          "ml": "സർവ്വനാമമായ ഹാഅ് (ـهُ / ـهِ) നീട്ടേണ്ടതും നീട്ടാൻ പാടില്ലാത്തതുമായ സ്ഥലങ്ങൾ"
        },
        "arabicTitle": "مَدُّ الصِّلَةِ",
        "pagesRef": "56–62",
        "accentLight": "#00796B",
        "accentDark": "#4DB6AC",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/madd_silah_rule.png",
            "title": {
              "en": "Condition for Stretching Pronoun Ha (ـهُ / ـهِ)",
              "ml": "ഹാഉള്ളമീർ (ـهُ / ـهِ) എപ്പോൾ നീട്ടണം?"
            },
            "caption": {
              "en": "Pronoun Ha is stretched ONLY when BOTH the letter before it and the letter after it have a vowel (Harakah).",
              "ml": "സർവ്വനാമമായ ഹാഇന് മുമ്പും ശേഷവുമുള്ള അക്ഷരങ്ങൾക്ക് ഹറകത്ത് ഉണ്ടെങ്കിൽ മാത്രമേ നീട്ടാവൂ."
            },
            "labels": [
              {
                "en": "✓ Stretched: لَهُ مَا (both لَ and مَ have vowels)",
                "ml": "✓ നീട്ടും: لَهُ مَا (മുമ്പുള്ള لَ-ക്കും ശേഷമുള്ള مَ-ക്കും ഹറകത്തുണ്ട്)"
              },
              {
                "en": "✗ NOT Stretched: When preceded by Sukoon/Madd (فِيهِ, عَلَيْهِ, عَنْهُ) or followed by Sukoon (لَهُ الْمُلْكُ)",
                "ml": "✗ നീട്ടില്ല: മുമ്പിലോ ശേഷമോ സുകൂനോ മദ്ദോ വന്നാൽ (فِيهِ, عَلَيْهِ, عَنْهُ, لَهُ الْمُلْكُ) നീട്ടാൻ പാടില്ല."
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Silah Sughra vs. Silah Kubra",
              "ml": "സ്വില സ്വുഗ്റായും സ്വില കുബ്റായും"
            },
            "leftTitle": {
              "en": "Silah Sughra (صُغْرَى)",
              "ml": "സ്വില സ്വുഗ്റാ (ചെറുത്)"
            },
            "rightTitle": {
              "en": "Silah Kubra (كُبْرَى)",
              "ml": "സ്വില കുബ്റാ (വലുത്)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Following Letter",
                  "ml": "ശേഷമുള്ള അക്ഷരം"
                },
                "leftValue": {
                  "en": "Any voweled letter EXCEPT Hamza",
                  "ml": "ഹംസ ഒഴികെ മറ്റേതെങ്കിലും ഹറകത്തുള്ള അക്ഷരം"
                },
                "rightValue": {
                  "en": "Followed specifically by Hamza (ء)",
                  "ml": "ശേഷം ഹംസ (ء) വരുന്നത്"
                }
              },
              {
                "aspect": {
                  "en": "Count Length",
                  "ml": "നീട്ടേണ്ട അളവ്"
                },
                "leftValue": {
                  "en": "2 counts (same as Madd Asli)",
                  "ml": "2 ഹറകത്ത് (സാധാരണ മദ്ദ് പോലെ)"
                },
                "rightValue": {
                  "en": "4 or 5 counts (same as Madd Munfasil)",
                  "ml": "4 അല്ലെങ്കിൽ 5 ഹറകത്ത് (മുൻഫസ്വിൽ പോലെ)"
                }
              },
              {
                "aspect": {
                  "en": "Examples",
                  "ml": "ഉദാഹരണങ്ങൾ"
                },
                "leftValue": {
                  "en": "Little و / ے symbol printed after Ha",
                  "ml": "ചെറിയ വാവ് / യാഅ് ചിഹ്നം കാണാം"
                },
                "rightValue": {
                  "en": "Little و / ے with Madd wave (~)",
                  "ml": "മദ്ദ് ചിഹ്നത്തോടുകൂടിയ ചെറിയ വാവ് / യാഅ്"
                },
                "leftAr": "لَهُۥ مَا · إِنَّهُۥ كَانَ · وَلَا تَضُرُّونَهُۥ شَيْئًا",
                "rightAr": "عِندَهُۥٓ إِلَّا · دُونِهِۦٓ آلِهَةً"
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Examples (Including Non-Stretched Exceptions)",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങളും നീട്ടാത്ത സ്ഥലങ്ങളും"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Baqarah 2:255 (Ayatul Kursi)",
                  "ml": "അൽ-ബഖറ 2:255 (ആയത്തുൽ കുർസി)"
                },
                "arabicText": "مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ",
                "ruleNote": {
                  "en": "عِندَهُ إِلَّا is Madd Silah Kubra (4–5 counts before Hamza).",
                  "ml": "عِندَهُ إِلَّا എന്നത് 4–5 ഹറകത്ത് നീട്ടേണ്ട മദ്ദ് സ്വില കുബ്റാ ആണ്."
                }
              },
              {
                "surahRef": {
                  "en": "An-Nasr 110:3 (Both Cases)",
                  "ml": "സൂറത്തുന്നസ്ർ 110:3 (രണ്ട് ഉദാഹരണങ്ങൾ)"
                },
                "arabicText": "فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا",
                "ruleNote": {
                  "en": "وَاسْتَغْفِرْهُ is NOT stretched because رْ before هُ has Sukoon; إِنَّهُ كَانَ IS stretched 2 counts (Silah Sughra).",
                  "ml": "وَاسْتَغْفِرْهُ എന്നതിൽ ഹാഇന് മുമ്പ് رْ സുകൂനായതിനാൽ നീട്ടില്ല; എന്നാൽ إِنَّهُ كَانَ എന്നത് 2 ഹറകത്ത് നീട്ടും (സ്വില സ്വുഗ്റാ)."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_5",
    "unitNumber": 5,
    "title": {
      "en": "Tanween, Sukoon & Qalqalah",
      "ml": "തൻവീൻ, സുകൂൻ & ഖൽഖലത്ത്"
    },
    "subtitle": {
      "en": "Fathatan/Kasratan/Dammatan, Madd 'Iwad & 5 Qalqalah Letters",
      "ml": "തൻവീൻ, മദ്ദ് ഇവള്, താഉൽ മർബൂത്വ, ഖൽഖലത്ത് (ق ط ب ج د)"
    },
    "arabicTitle": "التَّنْوِينُ وَالسُّكُونُ وَالقَلْقَلَةُ",
    "pagesRange": "63–86",
    "accentLight": "#00838F",
    "accentDark": "#4DD0E1",
    "lessons": [
      {
        "id": "u5_l1_tanween_iwad",
        "lessonNumber": 13,
        "title": {
          "en": "Tanween & Madd al-'Iwad",
          "ml": "തൻവീനും മദ്ദ് അൽ-ഇവളും"
        },
        "subtitle": {
          "en": "Three Tanween forms, Ta Marbutah stop & 2-count Madd 'Iwad",
          "ml": "മൂന്ന് തൻവീനുകൾ, താഉൽ മർബൂത്വ & മദ്ദ് ഇവള്"
        },
        "arabicTitle": "التَّنْوِينُ وَمَدُّ العِوَضِ",
        "pagesRef": "63–81",
        "accentLight": "#00838F",
        "accentDark": "#4DD0E1",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "What is Tanween (تَنْوِين)?",
              "ml": "എന്താണ് തൻവീൻ (تَنْوِين)?"
            },
            "body": {
              "en": "Tanween is an extra Noon Sakinah pronounced at the end of nouns in speech and connection, written as doubled vowel marks (ـً, ـٍ, ـٌ) rather than an actual letter ن. When stopping on a word, Tanween drops.",
              "ml": "പദങ്ങളുടെ അവസാനത്തിൽ എഴുതാതെ ഉച്ചാരണത്തിൽ മാത്രം വരുന്ന അധിക നൂൻ സാകിനയാണ് തൻവീൻ. ഇത് ഇരട്ട ഹറകത്തുകളായി (ـً, ـٍ, ـٌ) അടയാളപ്പെടുത്തുന്നു. വഖ്ഫ് ചെയ്യുമ്പോൾ തൻവീൻ ഒഴിവാക്കപ്പെടും."
            },
            "highlightAr": "بًا · بٍ · بٌ"
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Spelling & Stopping Rules of Fathatan (ـً)",
              "ml": "ഫത്ഹതൈൻ (ـً) എഴുതുമ്പോഴും നിർത്തുമ്പോഴുമുള്ള നിയമങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "Madd al-'Iwad (مَدُّ العِوَض) — 2 Counts on Stop",
                  "ml": "മദ്ദ് അൽ-ഇവള് (2 ഹറകത്ത്)"
                },
                "badgeAr": "حَمِيمًا ← حَمِيمَا",
                "detail": {
                  "en": "When stopping on Fathatan (ـًا or ـًى), replace the \"n\" sound with a clear 2-count Alif Madd. When continuing, read the normal Tanween according to Noon Sakinah rules.",
                  "ml": "ഫത്ഹതൈനിൽ (ـًا / ـًى) വഖ്ഫ് ചെയ്യുമ്പോൾ തൻവീനിന്റെ 'ൻ' ശബ്ദം ഒഴിവാക്കി 2 ഹറകത്ത് അലിഫ് മദ്ദായി നീട്ടി നിർത്തണം (ഉദാ: هُدًى ← هُدَا)."
                },
                "examplesAr": [
                  "عَلِيمًا",
                  "حَكِيمًا",
                  "هُدًى",
                  "مَاءً"
                ]
              },
              {
                "title": {
                  "en": "Exception 1: Hamza Preceded by Alif (مَاءً)",
                  "ml": "ഒഴിവാക്കൽ 1: അലിഫിന് ശേഷമുള്ള ഹംസ (مَاءً)"
                },
                "badgeAr": "لَا تَقُومُ الهَمْزَةُ بَيْنَ الأَلِفَيْنِ",
                "detail": {
                  "en": "When Fathatan sits on a Hamza preceded by an Alif (like مَاءً, سَمَاءً), no extra Alif is written after it — because Hamza does not stand between two Alifs — yet on stopping it still stretches 2 counts as Madd 'Iwad.",
                  "ml": "അലിഫിന് ശേഷം വരുന്ന ഹംസയ്ക്ക് ഫത്ഹതൈൻ വന്നാൽ ശേഷം വേറെ അലിഫ് എഴുതില്ല (രണ്ട് അലിഫുകൾക്കിടയിൽ ഹംസ വരില്ല). എങ്കിലും നിർത്തുമ്പോൾ 2 ഹറകത്ത് മദ്ദ് ഇവളായി നീട്ടും."
                },
                "examplesAr": [
                  "مَاءً",
                  "سَمَاءً",
                  "دُعَاءً"
                ]
              },
              {
                "title": {
                  "en": "Exception 2: Ta Marbutah (ـةً) Stops as Quiet Ha (هْ)",
                  "ml": "ഒഴിവാക്കൽ 2: താഉൽ മർബൂത്വ (ـةً) ഹാഅ് ആയി നിർത്തണം"
                },
                "badgeAr": "رَحْمَةً ← رَحْمَهْ",
                "detail": {
                  "en": "If Fathatan is on a round Ta Marbutah (ةً), NEVER stretch it as Madd 'Iwad! Convert the Ta Marbutah to a soft, breathy Sukoon Ha (هْ) when stopping.",
                  "ml": "ഉരുണ്ട താഇൽ (ةً) ഫത്ഹതൈൻ വന്നാൽ നിർത്തുമ്പോൾ മദ്ദ് ഇവളായി നീട്ടരുത്; പകരം സുകൂനുള്ള ഹാഅ് (رَحْمَهْ) ആയി ഉച്ചരിച്ച് നിർത്തണം."
                },
                "examplesAr": [
                  "رَحْمَةً",
                  "جَنَّةً",
                  "نَاصِبَةً"
                ],
                "isWarning": true
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Examples of Madd al-'Iwad & Ta Marbutah",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Baqarah 2:2",
                  "ml": "അൽ-ബഖറ 2:2"
                },
                "arabicText": "ذَٰلِكَ الْكِتَابُ لَا رَيْبَ فِيهِ هُدًى لِّلْمُتَّقِينَ",
                "ruleNote": {
                  "en": "Stopping at هُدًى produces 2-count Madd 'Iwad (هُدَا). Connecting merges Tanween into لِّ without Ghunnah.",
                  "ml": "هُدًى എന്നതിൽ നിർത്തിയാൽ 2 ഹറകത്ത് മദ്ദ് ഇവള്; ചേർത്ത് ഓതിയാൽ ബിലാ ഗുന്ന ഇദ്ഗാം."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Ghashiyah 88:3–4",
                  "ml": "അൽ-ഗാശിയ 88:3–4"
                },
                "arabicText": "عَامِلَةٌ نَّاصِبَةٌ ۝ تَصْلَىٰ نَارًا حَامِيَةً",
                "ruleNote": {
                  "en": "Stopping on نَّاصِبَةٌ and حَامِيَةً turns Ta Marbutah into soft هْ (no Madd 'Iwad).",
                  "ml": "അവസാനത്തിലെ ةً / ةٌ നിർത്തുമ്പോൾ ഹാഅ് സുകൂനായി (هْ) മാറും; നീട്ടരുത്."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u5_l2_sukoon_qalqalah",
        "lessonNumber": 14,
        "title": {
          "en": "Sukoon & 5 Qalqalah Letters",
          "ml": "സുകൂനും 5 ഖൽഖലത്ത് അക്ഷരങ്ങളും"
        },
        "subtitle": {
          "en": "Mushaf Sukoon (head of Ha) & echoing bounce on ق ط ب ج د",
          "ml": "മുസ്ഹഫിലെ സുകൂൻ ചിഹ്നവും ق ط ب ج د പ്രതിധ്വനിയും"
        },
        "arabicTitle": "السُّكُونُ وَالقَلْقَلَةُ",
        "pagesRef": "82–86",
        "accentLight": "#00838F",
        "accentDark": "#4DD0E1",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "Sukoon in the Quran: Head of Ha (حـ)",
              "ml": "ഖുർആനിലെ സുകൂൻ ചിഹ്നം (رأسُ حَاء)"
            },
            "body": {
              "en": "Unlike general Arabic script which uses a small circle (ـْ), the Uthmani Mushaf marks a letter pronounced with Sukoon using a tiny open \"head of Ha\" (ـۡ). A plain circle above an Alif/Waw/Ya in the Mushaf means the letter is completely silent and NOT pronounced (like وَأُولَٰئِكَ).",
              "ml": "ഉസ്മാനീ മുസ്ഹഫിൽ ഉച്ചരിക്കേണ്ട സുകൂനിന് 'ഹാഅ്' അക്ഷരത്തിന്റെ തലയുടെ ആകൃതിയിലുള്ള ചിഹ്നമാണ് (ـۡ) ഉപയോഗിക്കുന്നത്. എന്നാൽ ചെറിയ വട്ടം (ـْ) അക്ഷരം ഉച്ചരിക്കേണ്ടതില്ല (സായിദ്) എന്നതിനെ സൂചിപ്പിക്കുന്നു."
            },
            "highlightAr": "أَبْ · أَجْ · أَدْ · أَطْ · أَقْ"
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 5 Qalqalah Letters (قُطْبُ جَدٍّ)",
              "ml": "ഇന്ററാക്ടീവ് 5 ഖൽഖലത്ത് അക്ഷരങ്ങൾ (قُطْبُ جَدٍّ)"
            },
            "subtitle": {
              "en": "Tap any letter to inspect its echoing articulation on Sukoon",
              "ml": "ഓരോ അക്ഷരത്തിന്റെയും പ്രതിധ്വനി ഉദാഹരണം കാണാൻ ടാപ്പ് ചെയ്യുക"
            },
            "letters": [
              {
                "letterAr": "ق",
                "nameAr": "قَاف",
                "tone": "heavy",
                "category": {
                  "en": "Qalqalah · Heavy (قُطْبُ جَدٍّ)",
                  "ml": "ഖൽഖലത്ത് · കനമുള്ളത് (قُطْبُ جَدٍّ)"
                },
                "note": {
                  "en": "Back of tongue lifts cleanly then bounces on Sukoon without adding a vowel sound.",
                  "ml": "നാക്കിന്റെ പിൻഭാഗം അണ്ണാക്കിൽ തട്ടി സുകൂനിൽ ഹറകത്ത് കലരാതെ ശക്തിയായി പ്രതിധ്വനിക്കും."
                },
                "exampleAr": "يَقْطَعُونَ · الفَلَقْ"
              },
              {
                "letterAr": "ط",
                "nameAr": "طَاء",
                "tone": "heavy",
                "category": {
                  "en": "Qalqalah · Heavy (قُطْبُ جَدٍّ)",
                  "ml": "ഖൽഖലത്ത് · കനമുള്ളത് (قُطْبُ جَدٍّ)"
                },
                "note": {
                  "en": "Strong emphatic bounce from tongue tip & upper gum-line; keep full Tafkheem during echo.",
                  "ml": "കനത്ത ഇത്വ്ബാഖ് സ്വഭാവത്തോടെ സുകൂനിൽ ശക്തമായി പ്രതിധ്വനിക്കുന്നു."
                },
                "exampleAr": "يَطْمَعُ · مُحِيطْ"
              },
              {
                "letterAr": "ب",
                "nameAr": "بَاء",
                "tone": "light",
                "category": {
                  "en": "Qalqalah · Light (قُطْبُ جَدٍّ)",
                  "ml": "ഖൽഖലത്ത് · നേർപ്പിച്ചത് (قُطْبُ جَدٍّ)"
                },
                "note": {
                  "en": "Lips close firmly then release swiftly with a clear light bounce.",
                  "ml": "ചുണ്ടുകൾ ചേർത്തുപിടിച്ച് പെട്ടെന്ന് വിടർത്തുമ്പോൾ ഉണ്ടാകുന്ന നേർമയുള്ള പ്രതിധ്വനി."
                },
                "exampleAr": "حَبْلٌ · وَتَبَّ"
              },
              {
                "letterAr": "ج",
                "nameAr": "جِيم",
                "tone": "light",
                "category": {
                  "en": "Qalqalah · Light (قُطْبُ جَدٍّ)",
                  "ml": "ഖൽഖലത്ത് · നേർപ്പിച്ചത് (قُطْبُ جَدٍّ)"
                },
                "note": {
                  "en": "Middle tongue releases cleanly from hard palate on Sukoon; avoid softening into \"zh\".",
                  "ml": "നാക്കിന്റെ മധ്യം അണ്ണാക്കിൽ തട്ടി വിടുമ്പോൾ തെളിഞ്ഞ പ്രതിധ്വനി ഉണ്ടാകുന്നു."
                },
                "exampleAr": "أَجْرٌ · البُرُوجْ"
              },
              {
                "letterAr": "د",
                "nameAr": "دَال",
                "tone": "light",
                "category": {
                  "en": "Qalqalah · Light (قُطْبُ جَدٍّ)",
                  "ml": "ഖൽഖലത്ത് · നേർപ്പിച്ചത് (قُطْبُ جَدٍّ)"
                },
                "note": {
                  "en": "Tongue tip releases crisply from upper front gum-line (e.g., قَدْ, أَحَدْ).",
                  "ml": "നാക്കിന്റെ അറ്റം മുകളിലെ പല്ലുകളുടെ കടയിൽ നിന്ന് വിടുമ്പോൾ പ്രതിധ്വനിക്കുന്നു."
                },
                "exampleAr": "قَدْ · أَحَدْ"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Levels & Common Mistakes in Qalqalah",
              "ml": "ഖൽഖലത്തിന്റെ പടികളും ശ്രദ്ധിക്കേണ്ട പിഴവുകളും"
            },
            "items": [
              {
                "title": {
                  "en": "1. Qalqalah Sughra (Mid-Word / Connected)",
                  "ml": "1. ഖൽഖല സ്വുഗ്റാ (വാക്കിന്റെ മധ്യത്തിൽ)"
                },
                "badgeAr": "أَبْصَارِهِمْ · يَدْخُلُونَ",
                "detail": {
                  "en": "Light, crisp bounce when any of ق ط ب ج د carries Sukoon in the middle of a word or phrase.",
                  "ml": "വാക്കിന്റെ മധ്യത്തിൽ സുകൂൻ വരുമ്പോൾ ചെറിയ പ്രതിധ്വനിയോടെ ഉച്ചരിക്കുന്നു."
                }
              },
              {
                "title": {
                  "en": "2. Qalqalah Kubra & Akbar (At Stopping Points)",
                  "ml": "2. ഖൽഖല കുബ്റാ & അക്ബർ (നിർത്തുന്ന സ്ഥലത്ത്)"
                },
                "badgeAr": "أَحَدٌ ۝ · وَتَبَّ ۝",
                "detail": {
                  "en": "Stronger, clearer bounce when stopping on the letter (Kubra), and strongest when stopping on a Shaddah like وَتَبَّ or الحَقُّ (Akbar).",
                  "ml": "ആയത്തിന്റെ അവസാനത്തിൽ നിർത്തുമ്പോൾ ശക്തമായ പ്രതിധ്വനിയും (കുബ്റാ), ശദ്ദിൽ നിർത്തുമ്പോൾ ഏറ്റവും ശക്തവുമാകും (അക്ബർ)."
                }
              },
              {
                "title": {
                  "en": "Avoid Mixing Fathah/Kasrah Into Qalqalah!",
                  "ml": "മുന്നറിയിപ്പ്: ഖൽഖലത്തിൽ ഹറകത്ത് കലർത്തരുത്!"
                },
                "detail": {
                  "en": "Never turn أَحَدْ into \"ahada\" or يَقْطَعُونَ into \"yaqata'una\". Release the makhraj neutrally without moving toward Fathah, Kasrah, or Dammah.",
                  "ml": "ഖൽഖലത്ത് ചെയ്യുമ്പോൾ ഫത്ഹോ കസ്റോ ചേർന്ന ശബ്ദം ഉണ്ടാകാതിരിക്കാൻ (ഉദാ: അഹദാ എന്ന് ആവാതെ) ശ്രദ്ധിക്കണം."
                },
                "isWarning": true
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Surah Al-Ikhlas & Al-Masad Practice",
              "ml": "ഖുർആൻ പാരായണ പരിശീലനം"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Ikhlas 112:1–4",
                  "ml": "സൂറത്തുൽ ഇഖ്‌ലാസ് 112:1–4"
                },
                "arabicText": "قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ",
                "ruleNote": {
                  "en": "Every stopping د carries clear Qalqalah Kubra; avoid holding or nasalizing the bounce.",
                  "ml": "എല്ലാ വഖ്ഫുകളിലെയും د അക്ഷരത്തിൽ വ്യക്തമായ ഖൽഖലത്ത് കുബ്റാ നൽകുക."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Masad 111:1",
                  "ml": "സൂറത്തുൽ മസദ് 111:1"
                },
                "arabicText": "تَبَّتْ يَدَا أَبِي لَهَبٍ وَتَبَّ",
                "ruleNote": {
                  "en": "Stopping on وَتَبَّ is Qalqalah Akbar (hold the doubled ب briefly, then release with strong echo).",
                  "ml": "وَتَبَّ എന്നതിൽ ശദ്ദിൽ നിർത്തുന്നതിനാൽ ഖൽഖലത്ത് അക്ബർ ആകുന്നു."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_6",
    "unitNumber": 6,
    "title": {
      "en": "Hamzatul Wasl & Lam al-Ta'reef",
      "ml": "ഹംസതുൽ വസ്‌ലും അൽ-ലാമും"
    },
    "subtitle": {
      "en": "Connecting Hamza rules, 14 Lam Qamariyyah & 14 Lam Shamsiyyah",
      "ml": "ഹംസതുൽ വസ്‌ൽ, ലാം ഖമരിയ്യ & ശംസിയ്യ നിയമങ്ങൾ"
    },
    "arabicTitle": "هَمْزَةُ الوَصْلِ وَال القَمَرِيَّةُ وَالشَّمْسِيَّةُ",
    "pagesRange": "87–115",
    "accentLight": "#1565C0",
    "accentDark": "#64B5F6",
    "lessons": [
      {
        "id": "u6_l1_hamzatul_wasl",
        "lessonNumber": 15,
        "title": {
          "en": "Hamzatul Wasl vs. Hamzatul Qat'",
          "ml": "ഹംസതുൽ വസ്‌ലും ഹംസതുൽ ഖത്ഉം"
        },
        "subtitle": {
          "en": "Mushaf sign (ٱ), connection drops & 4 starter rules",
          "ml": "മുസ്ഹഫ് ചിഹ്നം (ٱ), തുടങ്ങുമ്പോഴുള്ള ഹറകത്ത് നിയമങ്ങൾ"
        },
        "arabicTitle": "هَمْزَتَا الوَصْلِ وَالقَطْعِ",
        "pagesRef": "87–98",
        "accentLight": "#1565C0",
        "accentDark": "#64B5F6",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "Hamzatul Wasl vs. Hamzatul Qat'",
              "ml": "ഹംസതുൽ വസ്‌ലും ഹംസതുൽ ഖത്ഉം തമ്മിലുള്ള വ്യത്യാസം"
            },
            "leftTitle": {
              "en": "Hamzatul Wasl (ٱ)",
              "ml": "ഹംസതുൽ വസ്‌ൽ (ٱ)"
            },
            "rightTitle": {
              "en": "Hamzatul Qat' (أ / إ / أُ)",
              "ml": "ഹംസതുൽ ഖത്അ് (أ / إ)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "When Starting",
                  "ml": "തുടങ്ങുമ്പോൾ"
                },
                "leftValue": {
                  "en": "Pronounced at the start (with Fathah, Kasrah, or Dammah)",
                  "ml": "തുടങ്ങുമ്പോൾ ഹറകത്ത് നൽകി ഉച്ചരിക്കുന്നു"
                },
                "rightValue": {
                  "en": "Always pronounced",
                  "ml": "എപ്പോഴും ഉച്ചരിക്കുന്നു"
                }
              },
              {
                "aspect": {
                  "en": "When Connecting",
                  "ml": "ചേർത്ത് ഓതുമ്പോൾ"
                },
                "leftValue": {
                  "en": "DROPPED silently during connection (تَسْقُطُ وَصْلًا)",
                  "ml": "ചേർത്ത് ഓതുമ്പോൾ ഉച്ചാരണത്തിൽ നിന്ന് വീണുപോകുന്നു"
                },
                "rightValue": {
                  "en": "Still pronounced clearly even mid-sentence",
                  "ml": "ചേർത്ത് ഓതിയാലും വ്യക്തമായി ഉച്ചരിക്കണം"
                },
                "leftAr": "وَٱلسَّمَاءِ (وَالسَّمَاءِ)",
                "rightAr": "إِيَّاكَ · وَأَنزَلَ"
              },
              {
                "aspect": {
                  "en": "Mushaf Symbol",
                  "ml": "മുസ്ഹഫ് അടയാളം"
                },
                "leftValue": {
                  "en": "Alif with tiny Sad head (ٱ = وَصْل) above it",
                  "ml": "അലിഫിന് മുകളിൽ ചെറിയ സ്വാദ് തല (ٱ)"
                },
                "rightValue": {
                  "en": "Clear Hamza head (ء) above or below Alif",
                  "ml": "അലിഫിന് മുകളിലോ താഴെയോ വ്യക്തമായ ഹംസ (ء)"
                }
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "4 Categories of Hamzatul Wasl",
              "ml": "ഹംസതുൽ വസ്‌ലിന്റെ 4 വിഭാഗങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "1. Definite Article (لَامُ التَّعْرِيف — ال)",
                  "ml": "1. അൽ-ലാം (ال)"
                },
                "badgeAr": "اَلْحَمْدُ · اَلشَّمْسُ",
                "detail": {
                  "en": "Always starts with Fathah (اَ) when beginning directly on a word with ال.",
                  "ml": "ال ചേർന്ന പദത്തിൽ തുടങ്ങുമ്പോൾ എപ്പോഴും ഫത്ഹ് (اَ) നൽകി തുടങ്ങണം."
                }
              },
              {
                "title": {
                  "en": "2. Seven/Ten Specific Nouns in the Quran",
                  "ml": "2. പ്രത്യേക നാമങ്ങൾ (اسْم، ابْن، امْرَأَة...)"
                },
                "badgeAr": "اِسْمِ · اِبْنُ · اِثْنَيْنِ",
                "detail": {
                  "en": "Nouns like اسْم، ابْن، ابْنَة، امْرُؤ، امْرَأَة، اثْنَان، اثْنَتَان always begin with Kasrah (إِ).",
                  "ml": "اسْم، ابْن തുടങ്ങിയ നാമങ്ങൾ തുടങ്ങുമ്പോൾ എപ്പോഴും കസ്ർ (إِ) നൽകണം."
                }
              },
              {
                "title": {
                  "en": "3. Imperative of 3-Letter Verbs (أَمْرُ الثُّلَاثِي)",
                  "ml": "3. ത്രിവചന ക്രിയകളുടെ കല്പനാ രൂപം"
                },
                "badgeAr": "اُدْعُ · اِقْرَأْ · اِهْدِنَا",
                "detail": {
                  "en": "Look at the 3rd root letter: if it has a true Dammah (اُدْعُ، اُتْلُ), start with Dammah; if it has Fathah or Kasrah (اِقْرَأْ، اِهْدِنَا), start with Kasrah!",
                  "ml": "മൂന്നാമത്തെ അക്ഷരത്തിന് സ്ഥിരമായ ളമ്മ് ഉണ്ടെങ്കിൽ ളമ്മും (اُدْعُ), ഫത്ഹോ കസ്റോ ആണെങ്കിൽ കസ്റും (اِقْرَأْ) നൽകി തുടങ്ങുക."
                }
              },
              {
                "title": {
                  "en": "4. 5-Letter & 6-Letter Verbs & Past Tense",
                  "ml": "4. അഞ്ചക്ഷര, ആറക്ഷര ക്രിയകൾ"
                },
                "badgeAr": "اِنطَلَقَ · اِسْتَغْفِرْ",
                "detail": {
                  "en": "Always begin with Kasrah (إِ) in imperatives, past tense, and verbal nouns.",
                  "ml": "ഇവ തുടങ്ങുമ്പോൾ എപ്പോഴും കസ്ർ (إِ) നൽകണം."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u6_l2_lam_qamariyyah_shamsiyyah",
        "lessonNumber": 16,
        "title": {
          "en": "Lam Qamariyyah & Lam Shamsiyyah",
          "ml": "ലാം ഖമരിയ്യയും ലാം ശംസിയ്യയും"
        },
        "subtitle": {
          "en": "14+14 Letter Grids, Tuhfatul Atfal Poems & Ayah Drills",
          "ml": "14+14 അക്ഷരപ്പട്ടികകൾ, കവിതകൾ & ഖുർആൻ പരിശീലനം"
        },
        "arabicTitle": "لَامُ القَمَرِيَّةُ وَالشَّمْسِيَّةُ",
        "pagesRef": "99–115",
        "accentLight": "#1565C0",
        "accentDark": "#64B5F6",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "Comparing the Two \"Al-\" Rulings",
              "ml": "ലാം ഖമരിയ്യയും ശംസിയ്യയും താരതമ്യം"
            },
            "leftTitle": {
              "en": "Lam Qamariyyah (الْ)",
              "ml": "ലാം ഖമരിയ്യ (الْ)"
            },
            "rightTitle": {
              "en": "Lam Shamsiyyah (ال)",
              "ml": "ലാം ശംസിയ്യ (ال)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Rule Name",
                  "ml": "നിയമം"
                },
                "leftValue": {
                  "en": "Idhhar (Clear Pronunciation)",
                  "ml": "ഇള്ഹാർ (വ്യക്തമായി ഉച്ചരിക്കൽ)"
                },
                "rightValue": {
                  "en": "Idgham (Silent Lam -> Shaddah)",
                  "ml": "ഇദ്ഗാം (ലാം ഉച്ചരിക്കാതെ ലയിപ്പിക്കൽ)"
                }
              },
              {
                "aspect": {
                  "en": "Mushaf Sign",
                  "ml": "മുസ്ഹഫ് ചിഹ്നം"
                },
                "leftValue": {
                  "en": "Lam carries Sukoon (الْقَمَرُ)",
                  "ml": "ലാമിന് മുകളിൽ സുകൂൻ ഉണ്ടാകും"
                },
                "rightValue": {
                  "en": "Lam is bare; next letter has Shaddah (الشَّمْسُ)",
                  "ml": "ലാമിന് സുകൂനില്ല; അടുത്ത അക്ഷരത്തിന് ശദ്ദ് ഉണ്ടാകും"
                }
              },
              {
                "aspect": {
                  "en": "14 Letters",
                  "ml": "14 അക്ഷരങ്ങൾ"
                },
                "leftValue": {
                  "en": "إِبْغِ حَجَّكَ وَخَفْ عَقِيمَهُ",
                  "ml": "إِبْغِ حَجَّكَ وَخَفْ عَقِيمَهُ"
                },
                "rightValue": {
                  "en": "Remaining 14 letters (ط ث ص ر ت...)",
                  "ml": "ബാക്കിയുള്ള 14 അക്ഷരങ്ങൾ"
                }
              }
            ]
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "14 Lam Qamariyyah Letters (الْ المُظْهَرَة)",
              "ml": "14 ലാം ഖമരിയ്യ അക്ഷരങ്ങൾ"
            },
            "subtitle": {
              "en": "Tap any letter to see its Qamariyyah example",
              "ml": "ഉദാഹരണം കാണാൻ അക്ഷരത്തിൽ തൊടുക"
            },
            "letters": [
              {
                "letterAr": "ا",
                "nameAr": "أَلِف / هَمْزَة",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Al-Lam is pronounced clearly before Hamza.",
                  "ml": "ഹംസയ്ക്ക് മുമ്പ് അൽ-ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "الأَرْضِ"
              },
              {
                "letterAr": "ب",
                "nameAr": "بَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Al-Lam is pronounced clearly before Ba.",
                  "ml": "ബാഇന് മുമ്പ് അൽ-ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "البَرْقِ"
              },
              {
                "letterAr": "غ",
                "nameAr": "غَيْن",
                "tone": "heavy",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly while keeping Ghayn heavy.",
                  "ml": "ലാം വ്യക്തമായി ഉച്ചരിച്ച് ഗൈൻ കനത്തിൽ ഓതുക."
                },
                "exampleAr": "الغَاشِيَةُ"
              },
              {
                "letterAr": "ح",
                "nameAr": "حَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before middle-throat Ha.",
                  "ml": "ഹാഇന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "الحَمْدُ"
              },
              {
                "letterAr": "ج",
                "nameAr": "جِيم",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Al-Lam carries Sukoon and is read clearly.",
                  "ml": "ലാം സുകൂനോടെ വ്യക്തമായി ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "الجِبَالُ"
              },
              {
                "letterAr": "ك",
                "nameAr": "كَاف",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before Kaf.",
                  "ml": "കാഫിന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "الكِتَابُ"
              },
              {
                "letterAr": "و",
                "nameAr": "وَاو",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before Waw.",
                  "ml": "വാവിന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "الوَالِدَيْنِ"
              },
              {
                "letterAr": "خ",
                "nameAr": "خَاء",
                "tone": "heavy",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Keep Lam light, then pronounce heavy Kha.",
                  "ml": "ലാം നേർപ്പിച്ച് ഓതിയ ശേഷം ഖാഅ് കനത്തിൽ ഉച്ചരിക്കുക."
                },
                "exampleAr": "الخَيْرُ"
              },
              {
                "letterAr": "ف",
                "nameAr": "فَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before Fa.",
                  "ml": "ഫാഇന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "الفَجْرِ"
              },
              {
                "letterAr": "ع",
                "nameAr": "عَيْن",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before 'Ayn.",
                  "ml": "ഐനിന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "العَالَمِينَ"
              },
              {
                "letterAr": "ق",
                "nameAr": "قَاف",
                "tone": "heavy",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Keep Lam light before heavy Qaf.",
                  "ml": "ഖാഫിന് മുമ്പ് ലാം വ്യക്തമായും നേർപ്പിച്ചും ഓതുക."
                },
                "exampleAr": "القُرْآنُ"
              },
              {
                "letterAr": "ي",
                "nameAr": "يَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before Ya.",
                  "ml": "യാഇന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "اليَوْمُ"
              },
              {
                "letterAr": "م",
                "nameAr": "مِيم",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before Meem.",
                  "ml": "മീമിന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "المُسْتَقِيمَ"
              },
              {
                "letterAr": "ه",
                "nameAr": "هَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Qamariyyah · Idhhar",
                  "ml": "ലാം ഖമരിയ്യ · ഇള്ഹാർ"
                },
                "note": {
                  "en": "Pronounce Lam clearly before Ha.",
                  "ml": "ഹാഇന് മുമ്പ് ലാം വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "الهُدَى"
              }
            ]
          },
          {
            "kind": "poem",
            "title": {
              "en": "Tuhfatul Atfal: Lam Qamariyyah",
              "ml": "തുഹ്ഫതുൽ അത്‌ഫാൽ: ലാം ഖമരിയ്യ കവിത"
            },
            "linesAr": [
              "لِلَامِ أَلْ حَالَانِ قَبْلَ الأَحْرُفِ ۞ أُولَاهُمَا إِظْهَارُهَا فَلْتَعْرِفِ",
              "قَبْلَ ارْبَعٍ مَعْ عَشْرَةٍ خُذْ عِلْمَهُ ۞ مِنِ ابْغِ حَجَّكَ وَخَفْ عَقِيمَهُ"
            ],
            "meaning": {
              "en": "Before the 28 letters, \"Al-\" has two states. The first is clear Idhhar before 14 letters gathered in: \"Ibghi hajjaka wa khaf 'aqeemahu.\"",
              "ml": "അക്ഷരങ്ങൾക്ക് മുമ്പ് അൽ-ലാമിന് രണ്ട് അവസ്ഥകളുണ്ട്; ഒന്നാമത്തേത് \"ഇബ്ഗി ഹജ്ജക്ക വ ഖഫ് അഖീമഹു\" എന്നതിലെ 14 അക്ഷരങ്ങൾക്ക് മുമ്പ് വ്യക്തമായി ഉച്ചരിക്കലാണ്."
            }
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "14 Lam Shamsiyyah Letters (ال المُدْغَمَة)",
              "ml": "14 ലാം ശംസിയ്യ അക്ഷരങ്ങൾ"
            },
            "subtitle": {
              "en": "Tap any letter — notice نّ also receives 2-count Ghunnah",
              "ml": "ഉദാഹരണം കാണാൻ അക്ഷരത്തിൽ തൊടുക (نّ-ന് 2 ഹറകത്ത് ഗുന്നത്തുണ്ട്)"
            },
            "letters": [
              {
                "letterAr": "ط",
                "nameAr": "طَاء",
                "tone": "heavy",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam is silent and merges completely into heavy طّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ طّ എന്ന അക്ഷരത്തിലേക്ക് ശദ്ദായി ലയിപ്പിക്കുക."
                },
                "exampleAr": "الطَّيِّبَاتُ"
              },
              {
                "letterAr": "ث",
                "nameAr": "ثَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam is silent and merges into doubled ثّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ ثّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الثَّمَرَاتِ"
              },
              {
                "letterAr": "ص",
                "nameAr": "صَاد",
                "tone": "heavy",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam is silent and merges into heavy صّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ صّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الصِّدِّيقِينَ"
              },
              {
                "letterAr": "ر",
                "nameAr": "رَاء",
                "tone": "conditional",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled رّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ رّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الرَّحْمَٰنِ"
              },
              {
                "letterAr": "ت",
                "nameAr": "تَاء",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled تّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ تّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "التِّينِ"
              },
              {
                "letterAr": "ض",
                "nameAr": "ضَاد",
                "tone": "heavy",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into heavy ضّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ ضّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الضُّحَى"
              },
              {
                "letterAr": "ذ",
                "nameAr": "ذَال",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled ذّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ ذّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الذِّكْرُ"
              },
              {
                "letterAr": "ن",
                "nameAr": "نُون",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham + Ghunnah",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം + ഗുന്ന"
                },
                "note": {
                  "en": "Lam merges into نّ which must be held with 2-count Ghunnah!",
                  "ml": "ലാം نّ-ലേക്ക് ലയിക്കുകയും 2 ഹറകത്ത് ഗുന്നത്ത് നൽകുകയും വേണം."
                },
                "exampleAr": "النَّاسِ"
              },
              {
                "letterAr": "د",
                "nameAr": "دَال",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled دّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ دّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الدُّنْيَا"
              },
              {
                "letterAr": "س",
                "nameAr": "سِين",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled سّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ سّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "السَّمَاءُ"
              },
              {
                "letterAr": "ظ",
                "nameAr": "ظَاء",
                "tone": "heavy",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into heavy ظّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ ظّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الظُّلُمَاتِ"
              },
              {
                "letterAr": "ز",
                "nameAr": "زَاي",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled زّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ زّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الزَّكَاةُ"
              },
              {
                "letterAr": "ش",
                "nameAr": "شِين",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "Lam merges completely into doubled شّ.",
                  "ml": "ലാം ഉച്ചരിക്കാതെ شّ-ലേക്ക് ലയിപ്പിക്കുക."
                },
                "exampleAr": "الشَّمْسُ"
              },
              {
                "letterAr": "ل",
                "nameAr": "لَام",
                "tone": "light",
                "category": {
                  "en": "Lam Shamsiyyah · Idgham",
                  "ml": "ലാം ശംസിയ്യ · ഇദ്ഗാം"
                },
                "note": {
                  "en": "First Lam merges into the second doubled لّ.",
                  "ml": "ആദ്യത്തെ ലാം രണ്ടാമത്തെ لّ-ലേക്ക് ലയിക്കുന്നു."
                },
                "exampleAr": "اللَّيْلِ"
              }
            ]
          },
          {
            "kind": "poem",
            "title": {
              "en": "Tuhfatul Atfal: Lam Shamsiyyah",
              "ml": "തുഹ്ഫതുൽ അത്‌ഫാൽ: ലാം ശംസിയ്യ കവിത"
            },
            "linesAr": [
              "ثَانِيهِمَا إِدْغَامُهَا فِي أَرْبَعِ ۞ وَعَشْرَةٍ أَيْضًا وَرَمْزَهَا فَعِ",
              "طِبْ ثُمَّ صِلْ رَحِمًا تَفُزْ ضِفْ ذَا نِعَمْ ۞ دَعْ سُوءَ ظَنٍّ زُرْ شَرِيفًا لِلْكَرَمْ"
            ],
            "meaning": {
              "en": "The second state is complete Idgham into 14 letters, encoded as the first letter of each word in the second verse.",
              "ml": "രണ്ടാമത്തേത് ബാക്കി 14 അക്ഷരങ്ങളിൽ ലാം ലയിപ്പിക്കലാണ് — രണ്ടാം വരിയിലെ ഓരോ പദത്തിന്റെയും ആദ്യ അക്ഷരങ്ങൾ അവയാണ്."
            }
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Mixed Quranic Practice",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Baqarah 2:27",
                  "ml": "അൽ-ബഖറ 2:27"
                },
                "arabicText": "وَيَقْطَعُونَ مَا أَمَرَ اللَّهُ بِهِ أَن يُوصَلَ وَيُفْسِدُونَ فِي الْأَرْضِ",
                "ruleNote": {
                  "en": "فِي الْأَرْضِ: Qamariyyah Lam with Sukoon after dropped Madd Ya.",
                  "ml": "فِي الْأَرْضِ എന്നതിൽ ഹംസതുൽ വസ്‌ൽ വീഴുകയും ലാം ഖമരിയ്യ വ്യക്തമാകുകയും ചെയ്യുന്നു."
                }
              },
              {
                "surahRef": {
                  "en": "Ash-Shams 91:1–2",
                  "ml": "അശ്ശംസ് 91:1–2"
                },
                "arabicText": "وَالشَّمْسِ وَضُحَاهَا ۝ وَالْقَمَرِ إِذَا تَلَاهَا",
                "ruleNote": {
                  "en": "وَالشَّمْسِ = Lam Shamsiyyah (silent Lam -> شّ); وَالْقَمَرِ = Lam Qamariyyah (clear لْ).",
                  "ml": "وَالشَّمْسِ ലാം ശംസിയ്യയും وَالْقَمَرِ ലാം ഖമരിയ്യയുമാണ്."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_7",
    "unitNumber": 7,
    "title": {
      "en": "Shaddah & Ghunnah Mastery",
      "ml": "ശദ്ദും ഗുന്നത്തും"
    },
    "subtitle": {
      "en": "Two-letter breakdown of Shaddah & 2-count Ghunnah on نّ / مّ",
      "ml": "ശദ്ദിന്റെ അക്ഷരവിഭജനവും نّ / مّ ഗുന്നത്തും"
    },
    "arabicTitle": "الشَّدَّةُ وَالغُنَّةُ",
    "pagesRange": "116–130",
    "accentLight": "#AD1457",
    "accentDark": "#F48FB1",
    "lessons": [
      {
        "id": "u7_l1_shaddah_breakdown",
        "lessonNumber": 17,
        "title": {
          "en": "Shaddah Structure & 3 Vowels",
          "ml": "ശദ്ദിന്റെ ഘടനയും ഉച്ചാരണവും"
        },
        "subtitle": {
          "en": "Sukoon + Harakah fusion (بَّ / بِّ / بُّ) & balanced hold",
          "ml": "സുകൂൻ + ഹറകത്ത് സംയോജനവും കൃത്യമായ അമർത്തലും"
        },
        "arabicTitle": "الشَّدَّةُ وَتَرْكِيبُهَا",
        "pagesRef": "116–122",
        "accentLight": "#AD1457",
        "accentDark": "#F48FB1",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "A Doubled Letter = Sukoon + Vowel",
              "ml": "ശദ്ദുള്ള അക്ഷരം = സുകൂൻ + ഹറകത്ത്"
            },
            "body": {
              "en": "Every Mushaddad letter (like بَّ) actually consists of two identical letters: the first carries Sukoon (بْ) and the second carries a vowel (بَ / بِ / بُ). When reciting, lock cleanly onto the first Sakinah part briefly, then release into the vowel.",
              "ml": "ശദ്ദുള്ള (ـّ) ഓരോ അക്ഷരവും രണ്ട് ഒരേ അക്ഷരങ്ങൾ ചേർന്നതാണ്: ആദ്യത്തേത് സുകൂനുള്ളതും (بْ), രണ്ടാമത്തേത് ഹറകത്തുള്ളതും (بَ / بِ / بُ). ആദ്യത്തെ അക്ഷരത്തിൽ കൃത്യമായി ഊന്നിപ്പിടിച്ച ശേഷമേ രണ്ടാമത്തേതിലേക്ക് കടക്കാവൂ."
            },
            "highlightAr": "بَّ = بْ + بَ  |  بِّ = بْ + بِ  |  بُّ = بْ + بُ"
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Three Forms & Recitation Guidance",
              "ml": "മൂന്ന് രൂപങ്ങളും ശ്രദ്ധിക്കേണ്ട കാര്യങ്ങളും"
            },
            "items": [
              {
                "title": {
                  "en": "Shaddah + Fathah / Kasrah / Dammah",
                  "ml": "ശദ്ദ് + ഫത്ഹ് / കസ്ർ / ളമ്മ്"
                },
                "badgeAr": "فَقَّ · مَمَّ · كَيْدَهُنَّ",
                "detail": {
                  "en": "Notice how Kasrah under Shaddah is often printed directly beneath the Shaddah mark (رَبِّ) above the line in Uthmani Mushafs, not below the letter!",
                  "ml": "ഉസ്മാനീ മുസ്ഹഫിൽ ശദ്ദിന് താഴെയുള്ള കസ്ർ അക്ഷരത്തിന് താഴെയല്ല, ശദ്ദ് ചിഹ്നത്തിന് തൊട്ടുതാഴെയാണ് അടയാളപ്പെടുത്തുക (ഉദാ: رَبِّ)."
                }
              },
              {
                "title": {
                  "en": "Warning: Do Not Rush Past Shaddah",
                  "ml": "മുന്നറിയിപ്പ്: ശദ്ദ് ഒഴിവാക്കി വേഗത്തിൽ ഓതരുത്"
                },
                "detail": {
                  "en": "Skipping the weight of Shaddah turns إِيَّاكَ into إِيَاكَ (changing meaning!). Give the doubled consonant its full rhythmic weight.",
                  "ml": "ശദ്ദ് വിട്ടുകളഞ്ഞാൽ വാക്കിന്റെ അർത്ഥം തന്നെ മാറിപ്പോകും (ഉദാ: إِيَّاكَ എന്നതിന് പകരം إِيَاكَ ആകരുത്)."
                },
                "isWarning": true
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Shaddah Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Fatihah 1:5",
                  "ml": "അൽ-ഫാതിഹ 1:5"
                },
                "arabicText": "إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ",
                "ruleNote": {
                  "en": "Press the middle tongue cleanly on يَّ before stretching the Alif.",
                  "ml": "إِيَّاكَ എന്നതിൽ يَّ-ക്ക് കൃത്യമായ ഊന്നൽ നൽകിയ ശേഷം നീട്ടുക."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u7_l2_ghunnah_mushaddadah",
        "lessonNumber": 18,
        "title": {
          "en": "Noon & Meem Mushaddadah (Ghunnah)",
          "ml": "നൂനും മീമും മുശദ്ദദത്ത് (ഗുന്ന)"
        },
        "subtitle": {
          "en": "The 2 Letters of Nasal Resonance held for 2 counts (نّ & مّ)",
          "ml": "2 ഹറകത്ത് മൂക്കിൽ മണിക്കേണ്ട نّ, مّ അക്ഷരങ്ങൾ"
        },
        "arabicTitle": "حَرْفَا غُنَّةٍ مُشَدَّدَتَانِ",
        "pagesRef": "123–130",
        "accentLight": "#AD1457",
        "accentDark": "#F48FB1",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "Most Complete Ghunnah: نّ and مّ",
              "ml": "ഗുന്നത്തിന്റെ രണ്ട് അക്ഷരങ്ങൾ: نّ, مّ"
            },
            "body": {
              "en": "Whenever Noon (نّ) or Meem (مّ) appears with a Shaddah anywhere in a word — whether at the middle or end — you must hold a rich nasal resonance from Al-Khayshum (the nasal cavity) for 2 full counts (حَرَكَتَيْنِ).",
              "ml": "വാക്കിന്റെ മധ്യത്തിലോ അവസാനത്തിലോ نّ അല്ലെങ്കിൽ مّ ശദ്ദോടെ വന്നാൽ മൂക്കിലൂടെ (ഖൈശൂം) 2 ഹറകത്ത് നേരം പൂർണ്ണമായി മണിക്കണം (ഗുന്നത്ത്)."
            },
            "highlightAr": "إِنَّ · ثُمَّ · عَمَّ · لَكِنَّ · جَنَّتَانِ"
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Key Practice Points",
              "ml": "ശ്രദ്ധിക്കേണ്ട പ്രധാന കാര്യങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "Equal 2-Count Hold Regardless of Harakah",
                  "ml": "ഏത് ഹറകത്ത് വന്നാലും 2 ഹറകത്ത് ഗുന്നത്ത്"
                },
                "badgeAr": "كَيْدَهُنَّ · لَنَرْجُمَنَّكُمْ · سَمَّيْتُمُوهَا",
                "detail": {
                  "en": "Whether followed by Fathah, Kasrah, or Dammah — and even when stopping on نّ or مّ (like جَانٌّ or غَمٍّ) — the 2-count Ghunnah remains obligatory.",
                  "ml": "ഫത്ഹ്, കസ്ർ, ളമ്മ് ഇവയിലേത് വന്നാലും നിർത്തിയാലും نّ, مّ എന്നിവയിൽ 2 ഹറകത്ത് മണിക്കൽ നിർബന്ധമാണ്."
                },
                "examplesAr": [
                  "عَمَّ يَتَسَاءَلُونَ",
                  "ثُمَّ إِنَّكُمْ",
                  "جَنَّتَانِ",
                  "دَمَّرْنَا"
                ]
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Examples (Tajweed Pink Highlight)",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "An-Naba 78:1–2",
                  "ml": "അന്നബഅ് 78:1–2"
                },
                "arabicText": "عَمَّ يَتَسَاءَلُونَ ۝ عَنِ النَّبَإِ الْعَظِيمِ",
                "ruleNote": {
                  "en": "Both عَمَّ (مّ) and النَّبَإِ (نّ) require a full 2-count Ghunnah.",
                  "ml": "عَمَّ-യിലെ مّ-ലും النَّبَإِ-യിലെ نّ-ലും 2 ഹറകത്ത് മണിക്കുക."
                }
              },
              {
                "surahRef": {
                  "en": "An-Nas 114:1",
                  "ml": "അന്നാസ് 114:1"
                },
                "arabicText": "قُلْ أَعُوذُ بِرَبِّ النَّاسِ",
                "ruleNote": {
                  "en": "Lam Shamsiyyah merges into نّ with 2-count Ghunnah before Madd 'Arid.",
                  "ml": "ലാം ശംസിയ്യ نّ-ലേക്ക് ലയിച്ച് 2 ഹറകത്ത് മണിക്കണം."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_8",
    "unitNumber": 8,
    "title": {
      "en": "Noon Sakinah, Tanween & Meem Sakinah",
      "ml": "നൂൻ സാകിന, തൻവീൻ & മീം സാകിന നിയമങ്ങൾ"
    },
    "subtitle": {
      "en": "Idhhar, Idgham, Iqlab, Ikhfa & 3 Meem Sakinah (Shafawi) rules",
      "ml": "നൂൻ സാകിനയിലെ 4 നിയമങ്ങളും മീം സാകിനയിലെ 3 നിയമങ്ങളും"
    },
    "arabicTitle": "أَحْكَامُ النُّونِ وَالْمِيمِ السَّاكِنَتَيْنِ",
    "pagesRange": "131–192",
    "accentLight": "#2E7D32",
    "accentDark": "#81C784",
    "lessons": [
      {
        "id": "u8_l1_idhhar_halqi",
        "lessonNumber": 19,
        "title": {
          "en": "1. Idhhar Halqi (Clear Throat Rule)",
          "ml": "1. ഇള്ഹാർ ഹൽഖി (വ്യക്തമാക്കൽ)"
        },
        "subtitle": {
          "en": "6 Throat letters (ء هـ ع ح غ خ) in 1 or 2 words",
          "ml": "തൊണ്ടയിലെ 6 അക്ഷരങ്ങൾ (ء هـ ع ح غ خ)"
        },
        "arabicTitle": "الإِظْهَارُ الحَلْقِيُّ",
        "pagesRef": "131–147",
        "accentLight": "#2E7D32",
        "accentDark": "#81C784",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/noon_sakinah_cycle.png",
            "title": {
              "en": "The 4 Rules of Noon Sakinah & Tanween",
              "ml": "നൂൻ സാകിനയുടെയും തൻവീനിന്റെയും 4 നിയമങ്ങൾ"
            },
            "caption": {
              "en": "Depending on which of the 28 Arabic letters follows Noon Sakinah (نْ) or Tanween (ـً ـٍ ـٌ), the recitation follows one of 4 rules: Idhhar (6 letters), Idgham (6), Iqlab (1), or Ikhfa (15).",
              "ml": "സുകൂനുള്ള നൂനിനോ തൻവീനിനോ ശേഷം വരുന്ന അക്ഷരത്തിനനുസരിച്ച് 4 നിയമങ്ങളിൽ ഒന്നാണ് ബാധകമാവുക: ഇള്ഹാർ (6), ഇദ്ഗാം (6), ഇഖ്‌ലാബ് (1), ഇഖ്ഫാഅ് (15)."
            },
            "labels": [
              {
                "en": "الإِظْهَار (Idhhar) — 6 throat letters: ء هـ ع ح غ خ",
                "ml": "الإِظْهَار — 6 അക്ഷരങ്ങൾ: ء هـ ع ح غ خ"
              },
              {
                "en": "الإِدْغَام (Idgham) — 6 letters: ي ر م ل و ن",
                "ml": "الإِدْغَام — 6 അക്ഷരങ്ങൾ: ي ر م ل و ن"
              },
              {
                "en": "الإِقْلَاب (Iqlab) — 1 letter: ب",
                "ml": "الإِقْلَاب — 1 അക്ഷരം: ب"
              },
              {
                "en": "الإِخْفَاء (Ikhfa) — 15 remaining letters",
                "ml": "الإِخْفَاء — ബാക്കി 15 അക്ഷരങ്ങൾ"
              }
            ]
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "6 Throat Letters of Idhhar Halqi (حُرُوفُ الحَلْق)",
              "ml": "ഇള്ഹാർ ഹൽഖിയുടെ 6 തൊണ്ടയക്ഷരങ്ങൾ"
            },
            "subtitle": {
              "en": "Tap each throat letter to inspect both single-word and two-word examples",
              "ml": "ഒറ്റ വാക്കിലും രണ്ട് വാക്കിലുമുള്ള ഉദാഹരണങ്ങൾക്കായി ടാപ്പ് ചെയ്യുക"
            },
            "letters": [
              {
                "letterAr": "ء",
                "nameAr": "هَمْزَة",
                "tone": "light",
                "category": {
                  "en": "Idhhar Halqi · Deep Throat",
                  "ml": "ഇള്ഹാർ ഹൽഖി · തൊണ്ടയുടെ അറ്റം"
                },
                "note": {
                  "en": "Pronounce Noon Sakinah / Tanween clearly without Ghunnah hold.",
                  "ml": "നൂൻ സാകിനയും തൻവീനും അധികം നീട്ടാതെ വ്യക്തമായി ഉച്ചരിക്കുക."
                },
                "exampleAr": "وَيَنْأَوْنَ · مَنْ آمَنَ"
              },
              {
                "letterAr": "ه",
                "nameAr": "هَاء",
                "tone": "light",
                "category": {
                  "en": "Idhhar Halqi · Deep Throat",
                  "ml": "ഇള്ഹാർ ഹൽഖി · തൊണ്ടയുടെ അറ്റം"
                },
                "note": {
                  "en": "Clear separation between Noon and Ha in one or two words.",
                  "ml": "ഒറ്റ വാക്കിലായാലും രണ്ട് വാക്കിലായാലും നൂനിനെ വ്യക്തമായി ഓതുക."
                },
                "exampleAr": "وَيَنْهَوْنَ · مِنْ هَادٍ"
              },
              {
                "letterAr": "ع",
                "nameAr": "عَيْن",
                "tone": "light",
                "category": {
                  "en": "Idhhar Halqi · Middle Throat",
                  "ml": "ഇള്ഹാർ ഹൽഖി · മധ്യ തൊണ്ട"
                },
                "note": {
                  "en": "Hold tongue briefly at Noon makhraj without nasal stretch, then pronounce 'Ayn.",
                  "ml": "നൂൻ വ്യക്തമായി ഉച്ചരിച്ച ഉടൻ 'അയ്ൻ' ഓതുക."
                },
                "exampleAr": "أَنْعَمْتَ · سَمِيعٌ عَلِيمٌ"
              },
              {
                "letterAr": "ح",
                "nameAr": "حَاء",
                "tone": "light",
                "category": {
                  "en": "Idhhar Halqi · Middle Throat",
                  "ml": "ഇള്ഹാർ ഹൽഖി · മധ്യ തൊണ്ട"
                },
                "note": {
                  "en": "Pronounce Noon cleanly before breathy middle-throat Ha.",
                  "ml": "മധ്യ തൊണ്ടയിലെ ഹാഇന് മുമ്പ് നൂൻ വ്യക്തമായി ഓതുക."
                },
                "exampleAr": "وَانْحَرْ · عَلِيمٌ حَكِيمٌ"
              },
              {
                "letterAr": "غ",
                "nameAr": "غَيْن",
                "tone": "heavy",
                "category": {
                  "en": "Idhhar Halqi · Upper Throat",
                  "ml": "ഇള്ഹാർ ഹൽഖി · മുകൾ തൊണ്ട"
                },
                "note": {
                  "en": "Keep Noon light and clear before heavy Ghayn.",
                  "ml": "നൂൻ നേർപ്പിച്ചും വ്യക്തമായും ഓതിയ ശേഷം ഗൈൻ കനത്തിൽ ഓതുക."
                },
                "exampleAr": "فَسَيُنْغِضُونَ · مَاءً غَدَقًا"
              },
              {
                "letterAr": "خ",
                "nameAr": "خَاء",
                "tone": "heavy",
                "category": {
                  "en": "Idhhar Halqi · Upper Throat",
                  "ml": "ഇള്ഹാർ ഹൽഖി · മുകൾ തൊണ്ട"
                },
                "note": {
                  "en": "Pronounce Noon clearly without bouncing or merging into Kha.",
                  "ml": "നൂനിനെ ഖാഇൽ ലയിപ്പിക്കാതെ തെളിച്ചത്തോടെ ഉച്ചരിക്കുക."
                },
                "exampleAr": "وَالمُنْخَنِقَةُ · مِنْ خَيْرٍ"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Mushaf Clues for Idhhar",
              "ml": "മുസ്ഹഫിൽ ഇള്ഹാർ തിരിച്ചറിയുന്ന രീതി"
            },
            "items": [
              {
                "title": {
                  "en": "Clear Sukoon (نۡ) & Parallel Tanween Bars",
                  "ml": "നൂനിന് മുകളിൽ സുകൂനും ഒരേപോലുള്ള തൻവീൻ വരകളും"
                },
                "badgeAr": "سَمِيعٌ عَلِيمٌ · حَاسِدٍ إِذَا",
                "detail": {
                  "en": "In Uthmani Mushafs, Noon Sakinah of Idhhar ALWAYS carries its Sukoon mark (نۡ), and Tanween marks align evenly above/below each other.",
                  "ml": "ഇള്ഹാറിന്റെ നൂനിന് മുകളിൽ സുകൂൻ ചിഹ്നം (ـۡ) വ്യക്തമായി കാണാം; തൻവീൻ വരകളും കൃത്യമായി അടുക്കിയിരിക്കും."
                },
                "examplesAr": [
                  "وَيَنْأَوْنَ",
                  "وَيَنْهَوْنَ",
                  "أَنْعَمْتَ",
                  "وَانْحَرْ",
                  "فَسَيُنْغِضُونَ",
                  "وَالمُنْخَنِقَةُ"
                ]
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Idhhar Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Fatihah 1:7",
                  "ml": "അൽ-ഫാതിഹ 1:7"
                },
                "arabicText": "صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ",
                "ruleNote": {
                  "en": "أَنْعَمْتَ: Pronounce نْ cleanly before ع without stretching or bouncing.",
                  "ml": "أَنْعَمْتَ-ൽ ع-ന് മുമ്പ് نْ വ്യക്തമായി ഉച്ചരിക്കുക."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Qadr 97:5",
                  "ml": "അൽ-ഖദ്ർ 97:5"
                },
                "arabicText": "سَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ",
                "ruleNote": {
                  "en": "سَلَامٌ هِيَ: Tanween before هـ is read clearly as Idhhar Halqi.",
                  "ml": "سَلَامٌ هِيَ എന്നതിൽ هـ-ന് മുമ്പ് തൻവീൻ വ്യക്തമായി ഓതുക."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u8_l2_idgham_mutlaq",
        "lessonNumber": 20,
        "title": {
          "en": "2. Idgham & Idhar Mutlaq",
          "ml": "2. ഇദ്ഗാമും ഇള്ഹാർ മുത്‌ലഖും"
        },
        "subtitle": {
          "en": "يَرْمُلُونَ (Bi-Ghunnah vs. Bila Ghunnah) + 4 Quranic Exceptions",
          "ml": "ഗുന്നത്തോടെയും ഗുന്നത്തില്ലാതെയുമുള്ള ഇദ്ഗാമും 4 അപവാദങ്ങളും"
        },
        "arabicTitle": "الإِدْغَامُ وَالإِظْهَارُ المُطْلَقُ",
        "pagesRef": "148–166",
        "accentLight": "#2E7D32",
        "accentDark": "#81C784",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "Two Sub-Types of Idgham (يَرْمُلُونَ)",
              "ml": "ഇദ്ഗാമിന്റെ രണ്ട് വിഭാഗങ്ങൾ (يَرْمُلُونَ)"
            },
            "leftTitle": {
              "en": "Idgham bi-Ghunnah (ي ن م و)",
              "ml": "ഇദ്ഗാം ബി-ഗുന്ന (ي ن م و)"
            },
            "rightTitle": {
              "en": "Idgham bila Ghunnah (ل ر)",
              "ml": "ഇദ്ഗാം ബിലാ ഗുന്ന (ل ر)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Letters",
                  "ml": "അക്ഷരങ്ങൾ"
                },
                "leftValue": {
                  "en": "4 letters: ي ن م و (يَنْمُو)",
                  "ml": "4 അക്ഷരങ്ങൾ: ي ن م و (يَنْمُو)"
                },
                "rightValue": {
                  "en": "2 letters: ل and ر",
                  "ml": "2 അക്ഷരങ്ങൾ: ل, ر"
                }
              },
              {
                "aspect": {
                  "en": "Nasal Ghunnah",
                  "ml": "മണിക്കൽ (ഗുന്ന)"
                },
                "leftValue": {
                  "en": "Held for 2 nasal counts",
                  "ml": "2 ഹറകത്ത് മൂക്കിൽ മണിക്കണം"
                },
                "rightValue": {
                  "en": "ZERO nasal sound — complete merge!",
                  "ml": "മണിക്കൽ തീരെ പാടില്ല — പൂർണ്ണമായി ലയിപ്പിക്കുക"
                },
                "leftAr": "مَن يَقُولُ · هُدًى وَرَحْمَةٌ",
                "rightAr": "مِن رَّبِّهِمْ · عِبْرَةً لِّمَن"
              }
            ]
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 6 Idgham Letters (يَرْمُلُونَ)",
              "ml": "ഇദ്ഗാമിന്റെ 6 അക്ഷരങ്ങൾ (يَرْمُلُونَ)"
            },
            "subtitle": {
              "en": "Tap each letter to check whether it takes 2-count Ghunnah or zero Ghunnah",
              "ml": "ഗുന്നത്തുള്ളതോ ഇല്ലാത്തതോ എന്ന് കാണാൻ അക്ഷരത്തിൽ തൊടുക"
            },
            "letters": [
              {
                "letterAr": "ي",
                "nameAr": "يَاء",
                "tone": "light",
                "category": {
                  "en": "Idgham bi-Ghunnah (يَرْمُلُونَ)",
                  "ml": "ഇദ്ഗാം ബി-ഗുന്ന (2 ഹറകത്ത്)"
                },
                "note": {
                  "en": "Merge Noon/Tanween into ي with 2-count nasal Ghunnah (except 4 single-word Idhar Mutlaq words).",
                  "ml": "നൂൻ/തൻവീനിനെ യാഇൽ ലയിപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക (ഒറ്റ വാക്കിൽ ഒഴികെ)."
                },
                "exampleAr": "مَن يَقُولُ · يَوْمَئِذٍ يَصْدُرُ"
              },
              {
                "letterAr": "ر",
                "nameAr": "رَاء",
                "tone": "conditional",
                "category": {
                  "en": "Idgham bila Ghunnah (ل ر)",
                  "ml": "ഇദ്ഗാം ബിലാ ഗുന്ന (മണിക്കാതെ)"
                },
                "note": {
                  "en": "Complete merge into رّ with ZERO nasal Ghunnah.",
                  "ml": "നൂൻ പൂർണ്ണമായി റാഇൽ ലയിപ്പിക്കുക; മണിക്കൽ തീരെ പാടില്ല."
                },
                "exampleAr": "مِن رَّبِّهِمْ · عِيشَةٍ رَّاضِيَةٍ"
              },
              {
                "letterAr": "م",
                "nameAr": "مِيم",
                "tone": "light",
                "category": {
                  "en": "Idgham bi-Ghunnah (يَرْمُلُونَ)",
                  "ml": "ഇദ്ഗാം ബി-ഗുന്ന (2 ഹറകത്ത്)"
                },
                "note": {
                  "en": "Complete merge into مّ accompanied by 2-count Ghunnah.",
                  "ml": "നൂൻ പൂർണ്ണമായി മീമിൽ ലയിപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مِن مَّاءٍ · قَوْمًا مَّا"
              },
              {
                "letterAr": "ل",
                "nameAr": "لَام",
                "tone": "light",
                "category": {
                  "en": "Idgham bila Ghunnah (ل ر)",
                  "ml": "ഇദ്ഗാം ബിലാ ഗുന്ന (മണിക്കാതെ)"
                },
                "note": {
                  "en": "Complete merge into لّ with ZERO nasal Ghunnah.",
                  "ml": "നൂൻ പൂർണ്ണമായി ലാമിൽ ലയിപ്പിക്കുക; മണിക്കരുത്."
                },
                "exampleAr": "لَئِن لَّمْ · عِبْرَةً لِّمَن"
              },
              {
                "letterAr": "و",
                "nameAr": "وَاو",
                "tone": "light",
                "category": {
                  "en": "Idgham bi-Ghunnah (يَرْمُلُونَ)",
                  "ml": "ഇദ്ഗാം ബി-ഗുന്ന (2 ഹറകത്ത്)"
                },
                "note": {
                  "en": "Merge Noon/Tanween into و with 2-count nasal Ghunnah (except قِنْوَانٌ, صِنْوَانٌ).",
                  "ml": "നൂൻ/തൻവീനിനെ വാവിൽ ലയിപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക (ഒറ്റ വാക്കിൽ ഒഴികെ)."
                },
                "exampleAr": "مِن وَرَائِهِمْ · هُدًى وَرَحْمَةٌ"
              },
              {
                "letterAr": "ن",
                "nameAr": "نُون",
                "tone": "light",
                "category": {
                  "en": "Idgham bi-Ghunnah (يَرْمُلُونَ)",
                  "ml": "ഇദ്ഗാം ബി-ഗുന്ന (2 ഹറകത്ത്)"
                },
                "note": {
                  "en": "Complete merge into نّ accompanied by 2-count Ghunnah.",
                  "ml": "നൂൻ മറ്റേ നൂനിൽ ലയിപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "لَن نَّدْخُلَهَا · يَوْمَئِذٍ نَّاعِمَةٌ"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Crucial Exception: Idhar Mutlaq",
              "ml": "പ്രധാന അപവാദം: ഇള്ഹാർ മുത്‌ലഖ് (4 വാക്കുകൾ)"
            },
            "items": [
              {
                "title": {
                  "en": "4 Single-Word Exceptions — NEVER Merge!",
                  "ml": "ഒറ്റ വാക്കിൽ ഇദ്ഗാം പാടില്ല (4 വാക്കുകൾ മാത്രം)"
                },
                "badgeAr": "الدُّنْيَا · بُنْيَانٌ · قِنْوَانٌ · صِنْوَانٌ",
                "detail": {
                  "en": "Idgham ONLY happens between TWO separate words! In the entire Quran, there are exactly 4 words where نْ meets ي or و inside ONE word. Here you MUST pronounce نْ clearly (Idhar Mutlaq) without Ghunnah.",
                  "ml": "ഇദ്ഗാം രണ്ട് വാക്കുകൾക്കിടയിൽ മാത്രമേ ഉണ്ടാകൂ. ഖുർആനിൽ ഈ 4 വാക്കുകളിൽ ഒരേ വാക്കിനകത്ത് نْ-ന് ശേഷം ي അല്ലെങ്കിൽ و വന്നതിനാൽ ലയിപ്പിക്കാതെ നൂൻ വ്യക്തമായി (ഇള്ഹാർ മുത്‌ലഖ്) ഉച്ചരിക്കണം."
                },
                "examplesAr": [
                  "الدُّنْيَا",
                  "بُنْيَانٌ",
                  "قِنْوَانٌ",
                  "صِنْوَانٌ"
                ],
                "isWarning": true
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Idgham & Mutlaq Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Az-Zalzalah 99:7",
                  "ml": "അസ്സൽസല 99:7"
                },
                "arabicText": "فَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُ",
                "ruleNote": {
                  "en": "مَن يَعْمَلْ and خَيْرًا يَرَهُ = Idgham bi-Ghunnah (2 counts); ذَرَّةٍ خَيْرًا = Idhhar Halqi.",
                  "ml": "مَن يَعْمَلْ, خَيْرًا يَرَهُ എന്നിവ ഗുന്നത്തോടുകൂടിയ ഇദ്ഗാമും ذَرَّةٍ خَيْرًا ഇള്ഹാറുമാണ്."
                }
              },
              {
                "surahRef": {
                  "en": "Ar-Ra'd 13:4",
                  "ml": "അർ-റഅ്ദ് 13:4"
                },
                "arabicText": "صِنْوَانٌ وَغَيْرُ صِنْوَانٍ يُسْقَىٰ بِمَاءٍ وَاحِدٍ",
                "ruleNote": {
                  "en": "صِنْوَانٌ has نْ + و inside ONE word -> clear Idhar Mutlaq! Meanwhile صِنْوَانٍ يُسْقَىٰ across two words -> Idgham bi-Ghunnah.",
                  "ml": "صِنْوَانٌ എന്നതിനുള്ളിലെ نْ വ്യക്തമായി (ഇള്ഹാർ മുത്‌ലഖ്) ഓതണം; എന്നാൽ അതിന് ശേഷം ي വന്നാൽ ഇദ്ഗാം ബി-ഗുന്ന."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u8_l3_iqlab",
        "lessonNumber": 21,
        "title": {
          "en": "3. Iqlab (Converting to Meem)",
          "ml": "3. ഇഖ്‌ലാബ് (മീം ആയി മറിക്കൽ)"
        },
        "subtitle": {
          "en": "Noon Sakinah or Tanween before ب -> concealed Meem (2 counts)",
          "ml": "ب-ന് മുമ്പ് നൂനിനെ മറച്ച മീമാക്കി 2 ഹറകത്ത് മണിക്കൽ"
        },
        "arabicTitle": "الإِقْلَابُ",
        "pagesRef": "167–174",
        "accentLight": "#2E7D32",
        "accentDark": "#81C784",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "1 Letter Only: Ba (ب)",
              "ml": "ഒരേയൊരു അക്ഷരം: ബാഅ് (ب)"
            },
            "body": {
              "en": "When Noon Sakinah (نْ) or Tanween (ـً ـٍ ـٌ) is followed by the letter Ba (ب), the Noon flips completely into a concealed Meem (م) accompanied by a 2-count nasal Ghunnah. The Mushaf prints a small upright م above the Noon or replaces the second Tanween bar with م.",
              "ml": "നൂൻ സാകിനയ്ക്കോ തൻവീനിനോ ശേഷം ب വന്നാൽ, നൂനിനെ 'മീം' (م) ആക്കി മാറ്റി ചുണ്ടുകൾ മൃദുവായി ചേർത്ത് 2 ഹറകത്ത് മണിക്കണം (ഇഖ്‌ലാബ്). മുസ്ഹഫിൽ ഇതിന് മുകളിൽ ഒരു ചെറിയ م അടയാളം കാണാം."
            },
            "highlightAr": "نْ + ب  ←  مۡ ب  (بِغُنَّةٍ حَرَكَتَيْنِ)"
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "How to Articulate Iqlab Correctly",
              "ml": "ഇഖ്‌ലാബ് കൃത്യമായി ഉച്ചരിക്കുന്ന രീതി"
            },
            "items": [
              {
                "title": {
                  "en": "Gentle Lip Contact (Without Hard Pressing)",
                  "ml": "ചുണ്ടുകൾ അമർത്താതെ മൃദുവായി ചേർക്കുക"
                },
                "badgeAr": "مِن بَعْدِ · فَأَنبَتْنَا · سَمِيعٌ بَصِيرٌ",
                "detail": {
                  "en": "Lightly bring both lips together with zero muscular tension while holding the 2-count nasal hum, then release on Ba.",
                  "ml": "രണ്ട് ചുണ്ടുകളും കടുപ്പമില്ലാതെ മൃദുവായി ചേർത്ത് 2 ഹറകത്ത് മൂക്കിൽ മണിച്ച ശേഷം ب ഉച്ചരിക്കുക."
                },
                "examplesAr": [
                  "مِن بَعْدِ",
                  "أَنبِئْهُمْ",
                  "سَمِيعٌ بَصِيرٌ",
                  "كِرَامٍ بَرَرَةٍ"
                ]
              },
              {
                "title": {
                  "en": "Relation to Ikhfa Shafawi",
                  "ml": "മീം സാകിനയിലെ ഇഖ്ഫാഉമായുള്ള ബന്ധം (مْ + ب)"
                },
                "detail": {
                  "en": "In essence, Iqlab turns (نْ + ب) into (مْ + ب), which is then pronounced identically to Ikhfa Shafawi with 2-count Ghunnah.",
                  "ml": "ചുരുക്കത്തിൽ نْ + ب എന്നത് മ് + ب ആയി മാറി മീമിന്റെ ഇഖ്ഫാഅ് പോലെ 2 ഹറകത്ത് മണിക്കപ്പെടുന്നു."
                }
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Iqlab Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Insan 76:2",
                  "ml": "അൽ-ഇൻസാൻ 76:2"
                },
                "arabicText": "فَجَعَلْنَاهُ سَمِيعًا بَصِيرًا",
                "ruleNote": {
                  "en": "سَمِيعًا بَصِيرًا: Tanween before ب flips to concealed Meem with 2-count Ghunnah.",
                  "ml": "سَمِيعًا بَصِيرًا എന്നതിൽ തൻവീൻ ب-ന് മുമ്പ് മീമായി മാറി 2 ഹറകത്ത് മണിക്കണം."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Baqarah 2:27",
                  "ml": "അൽ-ബഖറ 2:27"
                },
                "arabicText": "الَّذِينَ يَنقُضُونَ عَهْدَ اللَّهِ مِن بَعْدِ مِيثَاقِهِ",
                "ruleNote": {
                  "en": "مِن بَعْدِ shows classic single-letter Noon Iqlab; يَنقُضُونَ demonstrates Heavy Ikhfa before ق.",
                  "ml": "مِن بَعْدِ എന്നത് ഇഖ്‌ലാബും يَنقُضُونَ എന്നത് കനത്തിലുള്ള ഇഖ്ഫാഉമാണ്."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u8_l4_ikhfa_shaddah_madd",
        "lessonNumber": 22,
        "title": {
          "en": "4. Ikhfa Haqiqi & Shaddah-Madd",
          "ml": "4. ഇഖ്ഫാഅ് ഹഖീഖിയും ശദ്ദ്-മദ്ദും"
        },
        "subtitle": {
          "en": "15 Ikhfa letters (Heavy vs. Light Ghunnah) & Shaddah + Madd",
          "ml": "15 ഇഖ്ഫാഅ് അക്ഷരങ്ങൾ (കനവും നേർമയും) & ശദ്ദോടുകൂടിയ മദ്ദ്"
        },
        "arabicTitle": "الإِخْفَاءُ الحَقِيقِيُّ",
        "pagesRef": "175–192",
        "accentLight": "#2E7D32",
        "accentDark": "#81C784",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "Between Idhhar and Idgham",
              "ml": "ഇള്ഹാറിനും ഇദ്ഗാമിനും ഇടയിലുള്ള അവസ്ഥ"
            },
            "body": {
              "en": "Ikhfa Haqiqi conceals the Noon Sakinah or Tanween (without putting a Shaddah on the next letter) while keeping a 2-count Ghunnah. Crucially, the Ghunnah sounds HEAVY before 5 heavy letters (ص ض ط ظ ق) and LIGHT before the other 10 letters!",
              "ml": "അടുത്ത അക്ഷരത്തിന് ശദ്ദ് നൽകാതെ, നൂനിനെ മറച്ച് 2 ഹറകത്ത് മൂക്കിൽ മണിക്കുന്നതിനാണ് ഇഖ്ഫാഅ് എന്ന് പറയുന്നത്. ഇതിൽ 5 കനമുള്ള അക്ഷരങ്ങൾക്ക് (ص ض ط ظ ق) മുമ്പ് മണിക്കലും കനത്തിലും, ബാക്കി 10 അക്ഷരങ്ങൾക്ക് മുമ്പ് നേർപ്പിച്ചും ആയിരിക്കണം."
            },
            "highlightAr": "وَأَنزَلْنَا · فَانصَبْ · يَنطِقُونَ · مَنضُودٍ"
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 15 Ikhfa Letters",
              "ml": "ഇന്ററാക്ടീവ് 15 ഇഖ്ഫാഅ് അക്ഷരങ്ങൾ"
            },
            "subtitle": {
              "en": "Orange = Heavy Ghunnah (ص ض ط ظ ق) · Green = Light Ghunnah (10 letters)",
              "ml": "ഓറഞ്ച് = കനമുള്ള മണിക്കൽ (ص ض ط ظ ق) · പച്ച = നേർപ്പിച്ച മണിക്കൽ"
            },
            "letters": [
              {
                "letterAr": "ص",
                "nameAr": "صَاد",
                "tone": "heavy",
                "category": {
                  "en": "Ikhfa · Heavy Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · കനത്തിലുള്ള മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near ص with 2-count HEAVY Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് ص-ന് അനുസൃതമായി കനത്തിൽ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "أَنصَارٍ · عَمَلًا صَالِحًا"
              },
              {
                "letterAr": "ذ",
                "nameAr": "ذَال",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near ذ with 2-count light Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് നേർമയോടെ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مُنذِرٌ · يَتِيمًا ذَا"
              },
              {
                "letterAr": "ث",
                "nameAr": "ثَاء",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near ث with 2-count light Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് നേർമയോടെ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مَنثُورًا · قَوْلًا ثَقِيلًا"
              },
              {
                "letterAr": "ك",
                "nameAr": "كَاف",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Close back of tongue slightly toward ك without hard contact; 2-count light Ghunnah.",
                  "ml": "നാക്കിന്റെ പിൻഭാഗം കാഫിന്റെ ഭാഗത്തേക്ക് അടുപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مِنكُمْ · كِتَابٌ كَرِيمٌ"
              },
              {
                "letterAr": "ج",
                "nameAr": "جِيم",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near middle-palate ج with 2-count light Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് നേർമയോടെ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "أَنجَيْنَا · فَصَبْرٌ جَمِيلٌ"
              },
              {
                "letterAr": "ش",
                "nameAr": "شِين",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near ش with 2-count light Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് നേർമയോടെ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مِن شَرِّ · عَظِيمٍ شَدِيدٍ"
              },
              {
                "letterAr": "ق",
                "nameAr": "قَاف",
                "tone": "heavy",
                "category": {
                  "en": "Ikhfa · Heavy Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · കനത്തിലുള്ള മണിക്കൽ"
                },
                "note": {
                  "en": "Back of tongue prepares for ق with 2-count HEAVY Ghunnah.",
                  "ml": "ഖാഫിന്റെ കനത്തോടെ നൂനിനെ മറച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مِن قَبْلُ · سَمِيعٌ قَرِيبٌ"
              },
              {
                "letterAr": "س",
                "nameAr": "سِين",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near س with 2-count light Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് നേർമയോടെ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "الإِنسَانُ · بَشَرًا سَوِيًّا"
              },
              {
                "letterAr": "د",
                "nameAr": "دَال",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Hover tongue tip near upper gums (do not press!) during 2-count light Ghunnah.",
                  "ml": "നാക്കിന്റെ അറ്റം അണ്ണാക്കിൽ മുട്ടിക്കാതെ മറച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "أَندَادًا · كَأْسًا دِهَاقًا"
              },
              {
                "letterAr": "ط",
                "nameAr": "طَاء",
                "tone": "heavy",
                "category": {
                  "en": "Ikhfa · Heavy Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · കനത്തിലുള്ള മണിക്കൽ"
                },
                "note": {
                  "en": "Prepare tongue for heavy ط with 2-count HEAVY Ghunnah.",
                  "ml": "ത്വാഇന്റെ കനത്തോടെ നൂനിനെ മറച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "يَنطِقُونَ · صَعِيدًا طَيِّبًا"
              },
              {
                "letterAr": "ز",
                "nameAr": "زَاي",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon near ز with 2-count light Ghunnah.",
                  "ml": "നൂനിനെ മറച്ച് നേർമയോടെ 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "أَنزَلْنَا · نَفْسًا زَكِيَّةً"
              },
              {
                "letterAr": "ف",
                "nameAr": "فَاء",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Bring upper teeth close to inner lower lip with 2-count light Ghunnah.",
                  "ml": "ഫാഇന്റെ സ്ഥാനത്തേക്ക് അടുപ്പിച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "فَانصَبْ · خَالِدًا فِيهَا"
              },
              {
                "letterAr": "ت",
                "nameAr": "تَاء",
                "tone": "light",
                "category": {
                  "en": "Ikhfa · Light Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · നേർപ്പിച്ച മണിക്കൽ"
                },
                "note": {
                  "en": "Hover tongue tip near upper gum-line with 2-count light Ghunnah.",
                  "ml": "നാക്കിന്റെ അറ്റം മുട്ടിക്കാതെ മറച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "أَنتُمْ · جَنَّاتٍ تَجْرِي"
              },
              {
                "letterAr": "ض",
                "nameAr": "ضَاد",
                "tone": "heavy",
                "category": {
                  "en": "Ikhfa · Heavy Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · കനത്തിലുള്ള മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon with 2-count HEAVY Ghunnah before ض.",
                  "ml": "ളാദിന്റെ കനത്തോടെ നൂനിനെ മറച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "مَنضُودٍ · قَوْمًا ضَالِّينَ"
              },
              {
                "letterAr": "ظ",
                "nameAr": "ظَاء",
                "tone": "heavy",
                "category": {
                  "en": "Ikhfa · Heavy Ghunnah",
                  "ml": "ഇഖ്ഫാഅ് · കനത്തിലുള്ള മണിക്കൽ"
                },
                "note": {
                  "en": "Conceal Noon with 2-count HEAVY Ghunnah before ظ.",
                  "ml": "ളാഇന്റെ കനത്തോടെ നൂനിനെ മറച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "exampleAr": "يَنظُرُونَ · ظِلًّا ظَلِيلًا"
              }
            ]
          },
          {
            "kind": "poem",
            "title": {
              "en": "Tuhfatul Atfal: 15 Ikhfa Letters Mnemonic",
              "ml": "തുഹ്ഫതുൽ അത്‌ഫാൽ: 15 ഇഖ്ഫാഅ് അക്ഷരങ്ങളുടെ കവിത"
            },
            "linesAr": [
              "صِفْ ذَا ثَنَا كَمْ جَادَ شَخْصٌ قَدْ سَمَا ۞ دُمْ طَيِّبًا زِدْ فِي تُقًى ضَعْ ظَالِمَا"
            ],
            "meaning": {
              "en": "The opening letter of each of the 15 words in this famous line gives every Ikhfa Haqiqi letter.",
              "ml": "ഈ കവിതയിലെ 15 പദങ്ങളുടെ ആദ്യ അക്ഷരങ്ങളാണ് ഇഖ്ഫാഇന്റെ 15 അക്ഷരങ്ങൾ."
            }
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Shaddah + Madd Combinations (Hal 14–16)",
              "ml": "ശദ്ദും മദ്ദും ഒരുമിച്ചു വരുമ്പോൾ (ഹാൽ 14–16)"
            },
            "items": [
              {
                "title": {
                  "en": "Lock the Shaddah, Then Stretch the Madd Clearly",
                  "ml": "ശദ്ദ് ഊന്നിയ ശേഷം മദ്ദ് 2 ഹറകത്ത് നീട്ടുക"
                },
                "badgeAr": "إِيَّاكَ · نُنَجِّيكَ · أُمِّيُّونَ",
                "detail": {
                  "en": "When a Mushaddad letter carries a Madd letter (Alif, Ya, or Waw), give the doubled consonant its crisp hold first, then stretch the vowel cleanly for 2 counts.",
                  "ml": "ശദ്ദുള്ള അക്ഷരത്തിന് ശേഷം മദ്ദ് അക്ഷരം വന്നാൽ (كفَّارَةٌ, نُنَجِّيكَ, أُمِّيُّونَ) ശദ്ദ് കൃത്യമായി ഉച്ചരിച്ച ശേഷം മദ്ദ് നീട്ടണം."
                },
                "examplesAr": [
                  "كَفَّارَةٌ",
                  "غَفَّارٌ",
                  "نُنَجِّيكَ",
                  "أُمِّيُّونَ"
                ]
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Ikhfa Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Inshirah 94:7–8",
                  "ml": "അൽ-ഇൻശിറാഹ് 94:7–8"
                },
                "arabicText": "فَإِذَا فَرَغْتَ فَانصَبْ ۝ وَإِلَىٰ رَبِّكَ فَارْغَب",
                "ruleNote": {
                  "en": "فَانصَبْ: Heavy Ikhfa (2 counts) before ص because ص is Isti'la + Itbaq, followed by Qalqalah on ب.",
                  "ml": "فَانصَبْ-ൽ ص-ന് മുമ്പ് കനത്തിലുള്ള 2 ഹറകത്ത് ഇഖ്ഫാഉം അവസാനം ഖൽഖലത്തും."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Muzzammil 73:14",
                  "ml": "അൽ-മുസ്സമ്മിൽ 73:14"
                },
                "arabicText": "وَكَانَتِ الْجِبَالُ كَثِيبًا مَّهِيلًا",
                "ruleNote": {
                  "en": "كَثِيبًا مَّهِيلًا: Idgham bi-Ghunnah (2 counts), ending with Madd 'Iwad.",
                  "ml": "كَثِيبًا مَّهِيلًا എന്നതിൽ ഇദ്ഗാം ബി-ഗുന്നയും അവസാനം മദ്ദ് ഇവളുമാണ്."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u8_l5_meem_sakinah",
        "lessonNumber": 23,
        "title": {
          "en": "5. Ahkam al-Meem al-Sakinah (3 Shafawi Rules)",
          "ml": "5. അഹ്കാമുൽ മീമിസ്സാകിന (മീം സാകിന നിയമങ്ങൾ)"
        },
        "subtitle": {
          "en": "Idgham Shafawi (م), Ikhfa Shafawi (ب) & Idhhar Shafawi (26 letters)",
          "ml": "ഇദ്ഗാം ശഫവി (م), ഇഖ്ഫാഅ് ശഫവി (ب), ഇള്ഹാർ ശഫവി (26 അക്ഷരങ്ങൾ)"
        },
        "arabicTitle": "أَحْكَامُ الْمِيمِ السَّاكِنَةِ",
        "pagesRef": "131–192 · Chart",
        "accentLight": "#0F766E",
        "accentDark": "#5EEAD4",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "How Meem Sakinah (مْ) Interacts With the Following Letter",
              "ml": "സുകൂനുള്ള മീമിന് (مْ) ശേഷമുള്ള അക്ഷരങ്ങൾ വരുമ്പോൾ"
            },
            "body": {
              "en": "Meem Sakinah is a vowelless Meem (مْ) fixed in both continuation and pause. Because Meem is articulated from the two lips (Ash-Shafatan), all three of its rules are titled Shafawi (Labial): Idgham Shafawi before م, Ikhfa Shafawi before ب, and Idhhar Shafawi before the remaining 26 letters.",
              "ml": "വഖ്ഫിലും വസ്‌ലിലും സ്ഥിരമായി നിൽക്കുന്ന സുകൂനുള്ള മീമാണ് (مْ) മീം സാകിന. മീം ചുണ്ടുകളിൽ (അശ്ശഫതാൻ) നിന്നാണ് ഉച്ചരിക്കുന്നത് എന്നതിനാൽ ഇതിന്റെ 3 നിയമങ്ങളും ശഫവി എന്ന് അറിയപ്പെടുന്നു."
            },
            "highlightAr": "مْ + م (إِدْغَامٌ) · مْ + ب (إِخْفَاءٌ) · مْ + ٢٦ (إِظْهَارٌ)"
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/meem_sakinah_rules.jpg",
            "title": {
              "en": "The 3 Rules of Meem Sakinah",
              "ml": "സാക്കിനായ മീമിന്റെ 3 നിയമങ്ങൾ"
            },
            "caption": {
              "en": "Idgham Shafawi merges مْ into م with 2-count Ghunnah; Ikhfa Shafawi conceals مْ lightly before ب with 2-count Ghunnah; Idhhar Shafawi pronounces مْ clearly without extra hold before all other 26 letters.",
              "ml": "മീമിന് ശേഷം മീം വന്നാൽ ലയിപ്പിച്ച് മണിക്കുക (ഇദ്ഗാം ശഫവി), ബാഅ് വന്നാൽ ചുണ്ടുകൾ മറച്ച് മണിക്കുക (ഇഖ്ഫാഅ് ശഫവി), മറ്റു 26 അക്ഷരങ്ങൾ വന്നാൽ വ്യക്തമാക്കി ഉച്ചരിക്കുക (ഇള്ഹാർ ശഫവി)."
            },
            "labels": [
              {
                "en": "1. Idgham Shafawi (إِدْغَامٌ شَفَوِيٌّ): مْ + م — Full 2-count Ghunnah",
                "ml": "1. ഇദ്ഗാം ശഫവി: مْ + م — ശദ്ദോടെ 2 ഹറകത്ത് മണിക്കുക"
              },
              {
                "en": "2. Ikhfa Shafawi (إِخْفَاءٌ شَفَوِيٌّ): مْ + ب — Light lip contact + 2-count Ghunnah",
                "ml": "2. ഇഖ്ഫാഅ് ശഫവി: مْ + ب — മൃദുവായി മറച്ച് 2 ഹറകത്ത് മണിക്കുക"
              },
              {
                "en": "3. Idhhar Shafawi (إِظْهَارٌ شَفَوِيٌّ): مْ + 26 letters — Crisp & clear, NO extra Ghunnah",
                "ml": "3. ഇള്ഹാർ ശഫവി: مْ + 26 അക്ഷരങ്ങൾ — അധിക മണിക്കലില്ലാതെ വ്യക്തമാക്കുക"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Detailed Rules & Crucial Recitation Cautions",
              "ml": "വിശദ നിയമങ്ങളും ശ്രദ്ധിക്കേണ്ട കാര്യങ്ങളും"
            },
            "items": [
              {
                "title": {
                  "en": "1. Idgham Shafawi (Idgham Mithlayn Saghir)",
                  "ml": "1. ഇദ്ഗാം ശഫവി (രണ്ട് മീമുകൾ ലയിക്കൽ)"
                },
                "badgeAr": "مْ + م",
                "detail": {
                  "en": "When Meem Sakinah is followed by a vowelled Meem (م), merge both into one stressed Meem (مّ) with a full 2-count nasal Ghunnah.",
                  "ml": "മീം സാകിനക്ക് ശേഷം ഹറകത്തുള്ള മറ്റൊരു മീം വന്നാൽ രണ്ടിനെയും ഒന്നിപ്പിച്ച് ശദ്ദുള്ള മീമായി 2 ഹറകത്ത് മണിക്കുക."
                },
                "examplesAr": [
                  "قَبْلَهُمْ مِّنْ قَرْيَةٍ",
                  "لَهُمْ مَّغْفِرَةٌ",
                  "أَطْعَمَهُمْ مِّن جُوعٍ"
                ]
              },
              {
                "title": {
                  "en": "2. Ikhfa Shafawi (Labial Concealment)",
                  "ml": "2. ഇഖ്ഫാഅ് ശഫവി (ബാഇന് മുമ്പിൽ മറയ്ക്കൽ)"
                },
                "badgeAr": "مْ + ب",
                "detail": {
                  "en": "When Meem Sakinah meets Baa (ب) across two words, close the lips gently without pressing hard or forcing a gap, holding a 2-count Ghunnah.",
                  "ml": "മീം സാകിനക്ക് ശേഷം ബാഅ് (ب) വന്നാൽ ചുണ്ടുകൾ അമിതമായി അമർത്താതെ മൃദുവായി ചേർത്തുപിടിച്ച് 2 ഹറകത്ത് മണിക്കുക."
                },
                "examplesAr": [
                  "تَرْمِيهِمْ بِحِجَارَةٍ",
                  "تَأْتِيهِمْ بَغْتَةً",
                  "وَمَا هُمْ بِمُؤْمِنِينَ"
                ]
              },
              {
                "title": {
                  "en": "3. Idhhar Shafawi (Clear Pronunciation)",
                  "ml": "3. ഇള്ഹാർ ശഫവി (വ്യക്തമാക്കി ഉച്ചരിക്കൽ)"
                },
                "badgeAr": "مْ + ٢٦ حَرْفًا",
                "detail": {
                  "en": "Before the remaining 26 Arabic letters, pronounce Meem Sakinah cleanly and quickly from the lips without lingering Ghunnah. Pay EXTRA attention before Waw (و) and Faa (ف) so you do not accidentally hide the Meem.",
                  "ml": "മീം, ബാഅ് എന്നിവയൊഴികെയുള്ള 26 അക്ഷരങ്ങൾക്ക് മുമ്പിൽ മീം വ്യക്തമാക്കി ഉച്ചരിക്കുക. വാവ് (و), ഫാഅ് (ف) എന്നിവ വരുമ്പോൾ മീം മറഞ്ഞുപോകാതെ പ്രത്യേകം ശ്രദ്ധിക്കണം."
                },
                "examplesAr": [
                  "أَنْعَمْتَ عَلَيْهِمْ غَيْرِ",
                  "عَلَيْهِمْ وَلَا الضَّالِّينَ",
                  "هُمْ فِيهَا خَالِدُونَ"
                ],
                "isWarning": true
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Meem Sakinah vs. Noon Sakinah at a Glance",
              "ml": "മീം സാകിനയും നൂൻ സാകിനയും — താരതമ്യം"
            },
            "leftTitle": {
              "en": "Meem Sakinah (مْ)",
              "ml": "മീം സാകിന (مْ)"
            },
            "rightTitle": {
              "en": "Noon Sakinah (نْ)",
              "ml": "നൂൻ സാകിന (نْ)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Total Rules",
                  "ml": "ആകെ നിയമങ്ങൾ"
                },
                "leftValue": {
                  "en": "3 Rules: Idgham Shafawi (م), Ikhfa Shafawi (ب), Idhhar Shafawi (26 letters)",
                  "ml": "3 നിയമങ്ങൾ: ഇദ്ഗാം (م), ഇഖ്ഫാഅ് (ب), ഇള്ഹാർ (26)"
                },
                "rightValue": {
                  "en": "4 Rules: Idhhar (6), Idgham (6), Iqlab (1), Ikhfa (15)",
                  "ml": "4 നിയമങ്ങൾ: ഇള്ഹാർ (6), ഇദ്ഗാം (6), ഇഖ്‌ലാബ് (1), ഇഖ്ഫാഅ് (15)"
                }
              },
              {
                "aspect": {
                  "en": "Before Baa (ب)",
                  "ml": "ബാഅ് (ب) വന്നാൽ"
                },
                "leftValue": {
                  "en": "Ikhfa Shafawi directly (مْ + ب)",
                  "ml": "നേരിട്ട് ഇഖ്ഫാഅ് ശഫവി"
                },
                "rightValue": {
                  "en": "Iqlab converts نْ into مْ first, then Ikhfa",
                  "ml": "ഇഖ്‌ലാബ് വഴി മീമായി മാറി ഇഖ്ഫാഅ്"
                },
                "leftAr": "تَرْمِيهِمْ بِحِجَارَةٍ",
                "rightAr": "سَمِيعٌ ۢ بَصِيرٌ"
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Meem Sakinah Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Fil 105:4",
                  "ml": "അൽ-ഫീൽ 105:4"
                },
                "arabicText": "تَرْمِيهِم بِحِجَارَةٍ مِّن سِجِّيلٍ",
                "ruleNote": {
                  "en": "تَرْمِيهِم بِحِجَارَةٍ: Ikhfa Shafawi (مْ + ب) with gentle lip closure and 2-count Ghunnah.",
                  "ml": "تَرْمِيهِم بِحِجَارَةٍ എന്നതിൽ മീമിന് ശേഷം ബാഅ് വന്നതിനാൽ ഇഖ്ഫാഅ് ശഫവി."
                }
              },
              {
                "surahRef": {
                  "en": "Quraysh 106:4",
                  "ml": "ഖുറൈശ് 106:4"
                },
                "arabicText": "الَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ",
                "ruleNote": {
                  "en": "أَطْعَمَهُم مِّن and وَآمَنَهُم مِّنْ: Idgham Shafawi (مْ + م) with 2-count Ghunnah.",
                  "ml": "രണ്ടിടത്തും മീം സാകിനക്ക് ശേഷം മീം വന്നതിനാൽ ഇദ്ഗാം ശഫവി."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Fatihah 1:7",
                  "ml": "അൽ-ഫാതിഹ 1:7"
                },
                "arabicText": "صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ",
                "ruleNote": {
                  "en": "أَنْعَمْتَ (مْ + ت), عَلَيْهِمْ غَيْرِ (مْ + غ), عَلَيْهِمْ وَلَا (مْ + و): All three are Idhhar Shafawi — pronounce Meem crisply, especially before Waw (و)!",
                  "ml": "മൂന്നിടത്തും ഇള്ഹാർ ശഫവിയാണ്; പ്രത്യേകിച്ച് عَلَيْهِمْ وَلَا-ൽ വാവ് വരുന്നതിനാൽ മീം വ്യക്തമായി ഉച്ചരിക്കണം."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_9",
    "unitNumber": 9,
    "title": {
      "en": "Madd Lazim & Huroof al-Muqatta'at",
      "ml": "മദ്ദ് ലാസിമും ഹുറൂഫുൽ മുഖത്തആത്തും"
    },
    "subtitle": {
      "en": "Kalimi & Harfi 6-count Madd + All 29 Muqatta'at Surahs",
      "ml": "കലിമി/ഹർഫി 6 ഹറകത്ത് മദ്ദുകളും 29 മുഖത്തആത്ത് സൂറത്തുകളും"
    },
    "arabicTitle": "المَدُّ اللَّازِمُ وَالحُرُوفُ المُقَطَّعَةُ",
    "pagesRange": "193–214",
    "accentLight": "#4527A0",
    "accentDark": "#B39DDB",
    "lessons": [
      {
        "id": "u9_l1_madd_lazim_types",
        "lessonNumber": 24,
        "title": {
          "en": "Madd Lazim: Kalimi & Harfi (6 Counts)",
          "ml": "മദ്ദ് ലാസിം: കലിമിയും ഹർഫിയും (6 ഹറകത്ത്)"
        },
        "subtitle": {
          "en": "Muthaqqal vs. Mukhaffaf in words & Quranic opening letters",
          "ml": "മുസഖലും മുഖഫഫും — പദങ്ങളിലും മുഖത്തആത്ത് അക്ഷരങ്ങളിലും"
        },
        "arabicTitle": "المَدُّ اللَّازِمُ الكَلِمِيُّ وَالحَرْفِيُّ",
        "pagesRef": "193–198",
        "accentLight": "#4527A0",
        "accentDark": "#B39DDB",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/madd_lazim_tree.png",
            "title": {
              "en": "4 Branches of Madd Lazim",
              "ml": "മദ്ദ് ലാസിമിന്റെ 4 ശാഖകൾ"
            },
            "caption": {
              "en": "Madd Lazim happens whenever an original Sukoon (or Shaddah) directly follows a Madd letter. Every single branch MUST be stretched for 6 full counts (Luzoom = mandatory).",
              "ml": "മദ്ദ് അക്ഷരത്തിന് ശേഷം സ്ഥിരമായ സുകൂനോ ശദ്ദോ വന്നാൽ മദ്ദ് ലാസിം ആകും. ഇതിന്റെ 4 ശാഖകളും നിർബന്ധമായും 6 ഹറകത്ത് നീട്ടണം."
            },
            "labels": [
              {
                "en": "كَلِمِي مُثَقَّل — Inside a word with Shaddah (الضَّالِّينَ)",
                "ml": "കലിമി മുസഖൽ — വാക്കിനുള്ളിൽ ശദ്ദോട് കൂടി (الضَّالِّينَ)"
              },
              {
                "en": "كَلِمِي مُخَفَّف — Inside a word with Sukoon (آلْآنَ only)",
                "ml": "കലിമി മുഖഫഫ് — വാക്കിനുള്ളിൽ സുകൂനോടെ (آلْآنَ മാത്രം)"
              },
              {
                "en": "حَرْفِي مُثَقَّل — Muqatta'at letter merging via Idgham (لَامْ-مِيمْ)",
                "ml": "ഹർഫി മുസഖൽ — അടുത്ത അക്ഷരത്തിലേക്ക് ഇദ്ഗാമോടെ (الم)"
              },
              {
                "en": "حَرْفِي مُخَفَّف — Muqatta'at letter without Idgham (ق، ص، ن)",
                "ml": "ഹർഫി മുഖഫഫ് — ഇദ്ഗാമില്ലാത്ത 6 ഹറകത്ത് അക്ഷരം (ق، ص، ن)"
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Kalimi vs. Harfi Comparison (All 6 Counts)",
              "ml": "കലിമിയും ഹർഫിയും താരതമ്യം (എല്ലാം 6 ഹറകത്ത്)"
            },
            "leftTitle": {
              "en": "Madd Lazim Kalimi (In Words)",
              "ml": "മദ്ദ് ലാസിം കലിമി (വാക്കുകളിൽ)"
            },
            "rightTitle": {
              "en": "Madd Lazim Harfi (Muqatta'at)",
              "ml": "മദ്ദ് ലാസിം ഹർഫി (മുഖത്തആത്തിൽ)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Muthaqqal (Heavy)",
                  "ml": "മുസഖൽ (ശദ്ദ് / ഇദ്ഗാം ഉള്ളത്)"
                },
                "leftValue": {
                  "en": "Madd followed by Shaddah inside a word",
                  "ml": "വാക്കിൽ മദ്ദിന് ശേഷം ശദ്ദ് വരുന്നത്"
                },
                "rightValue": {
                  "en": "3-letter name ends in Sakinah that merges into next letter",
                  "ml": "മൂന്നക്ഷര നാമത്തിന്റെ അവസാനം അടുത്തതിൽ ലയിക്കുന്നത്"
                },
                "leftAr": "وَلَا الضَّالِّينَ · الطَّامَّةُ",
                "rightAr": "الم (لَامْ ← مِيمْ) · طسم"
              },
              {
                "aspect": {
                  "en": "Mukhaffaf (Light)",
                  "ml": "മുഖഫഫ് (സുകൂൻ മാത്രം)"
                },
                "leftValue": {
                  "en": "Madd followed by plain Sukoon (only آلْآنَ in Surah Yunus)",
                  "ml": "മദ്ദിന് ശേഷം സുകൂൻ മാത്രം (ആൽആന മാത്രം)"
                },
                "rightValue": {
                  "en": "3-letter name ends in Sakinah without merging",
                  "ml": "ലയിക്കാതെ സുകൂനിൽ നിൽക്കുന്നത്"
                },
                "leftAr": "آلْآنَ (يونس 10:51, 91)",
                "rightAr": "ق · ص · ن · يس"
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Madd Lazim Examples",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Fatihah 1:7",
                  "ml": "അൽ-ഫാതിഹ 1:7"
                },
                "arabicText": "غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ",
                "ruleNote": {
                  "en": "الضَّالِّينَ: Madd Lazim Kalimi Muthaqqal — stretch Alif 6 counts with Tafkheem, then press on لِّ.",
                  "ml": "الضَّالِّينَ: 6 ഹറകത്ത് കനത്തിൽ നീട്ടിയ ശേഷം ശദ്ദുള്ള لِّ വ്യക്തമായി ഓതുക."
                }
              },
              {
                "surahRef": {
                  "en": "Yunus 10:51",
                  "ml": "സൂറത്ത് യൂനുസ് 10:51"
                },
                "arabicText": "أَثُمَّ إِذَا مَا وَقَعَ آمَنتُم بِهِ آلْآنَ وَقَدْ كُنتُم بِهِ تَسْتَعْجِلُونَ",
                "ruleNote": {
                  "en": "آلْآنَ is the ONLY example of Madd Lazim Kalimi Mukhaffaf in the Quran (6 counts before لْ).",
                  "ml": "ഖുർആനിൽ മദ്ദ് ലാസിം കലിമി മുഖഫഫിനുള്ള ഏക ഉദാഹരണമാണ് آلْآنَ (6 ഹറകത്ത്)."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "u9_l2_huroof_muqattaat",
        "lessonNumber": 25,
        "title": {
          "en": "Huroof al-Muqatta'at (29 Surahs)",
          "ml": "ഹുറൂഫുൽ മുഖത്തആത്ത് (29 സൂറത്തുകൾ)"
        },
        "subtitle": {
          "en": "4-Color Duration Key, 14 Letters & All Combinations",
          "ml": "4 നിറങ്ങളിലുള്ള നീട്ടൽ നിയമവും 14 കൂട്ടക്ഷര രൂപങ്ങളും"
        },
        "arabicTitle": "الحُرُوفُ المُقَطَّعَةُ",
        "pagesRef": "199–214",
        "accentLight": "#4527A0",
        "accentDark": "#B39DDB",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/muqattaat_4color_key.png",
            "title": {
              "en": "4-Color Duration Key for Opening Letters",
              "ml": "മുഖത്തആത്ത് അക്ഷരങ്ങളുടെ 4 നിറത്തിലുള്ള നീട്ടൽ ചാർട്ട്"
            },
            "caption": {
              "en": "Every one of the 14 Muqatta'at letters falls into one of 4 duration groups shown above.",
              "ml": "29 സൂറത്തുകളുടെ തുടക്കത്തിൽ വരുന്ന 14 അക്ഷരങ്ങളും മുകളിലെ 4 വിഭാഗങ്ങളിലായി തിരിച്ചിരിക്കുന്നു."
            },
            "labels": [
              {
                "en": "Yellow (لا يُمَدّ): ا — 0 counts (No Madd)",
                "ml": "മഞ്ഞ (നീട്ടരുത്): ا — 0 ഹറകത്ത്"
              },
              {
                "en": "Black (حَيٌّ طَهُرَ): ح ي ط هـ ر — 2 counts (Madd Tabi'i)",
                "ml": "കറുപ്പ് (حَيٌّ طَهُرَ): ح ي ط هـ ر — 2 ഹറകത്ത്"
              },
              {
                "en": "Red (نَقَصَ عَسَلُكُمْ minus ع): ل م ق ك ص ن س — 6 counts (Madd Lazim)",
                "ml": "ചുവപ്പ്: ل م ق ك ص ن س — 6 ഹറകത്ത്"
              },
              {
                "en": "Green (عَيْن): ع — 4 or 6 counts (Madd Leen, 6 preferred)",
                "ml": "പച്ച: ع — 4 അല്ലെങ്കിൽ 6 ഹറകത്ത് (മദ്ദ് ലീൻ)"
              }
            ]
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/muqattaat_color_chart.png",
            "title": {
              "en": "All 14 Muqatta'at Combinations Across 29 Surahs",
              "ml": "29 സൂറത്തുകളിലെ 14 മുഖത്തആത്ത് കൂട്ടങ്ങളുടെ വർണ്ണ പട്ടിക"
            },
            "caption": {
              "en": "Notice how every letter inside each Surah opening follows the exact 4-color key (Yellow = 0, Black = 2, Red = 6, ع = 4/6).",
              "ml": "ഓരോ കൂട്ടക്ഷരത്തിലും എത്ര ഹറകത്ത് നീട്ടണമെന്ന് നിറങ്ങളിലൂടെ ഒറ്റനോട്ടത്തിൽ മനസ്സിലാക്കാം."
            }
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 14 Muqatta'at Letters (صِلْهُ سُحَيْرًا مَنْ قَطَعَكَ)",
              "ml": "ഇന്ററാക്ടീവ് 14 മുഖത്തആത്ത് അക്ഷരങ്ങൾ"
            },
            "subtitle": {
              "en": "Tap any letter to verify its exact spelling and Tajweed count",
              "ml": "ഓരോ അക്ഷരത്തിന്റെയും ഉച്ചാരണവും ഹറകത്ത് എണ്ണവും കാണാൻ ടാപ്പ് ചെയ്യുക"
            },
            "letters": [
              {
                "letterAr": "ا",
                "nameAr": "أَلِف (لا يُمَدّ)",
                "tone": "light",
                "category": {
                  "en": "0 Counts · No Madd",
                  "ml": "0 ഹറകത്ത് · നീട്ടരുത്"
                },
                "note": {
                  "en": "Spelled أَلِف (no Madd letter in the middle), so it is never stretched.",
                  "ml": "അക്ഷരത്തിന്റെ നാമത്തിൽ മദ്ദ് അക്ഷരമില്ലാത്തതിനാൽ നീട്ടേണ്ടതില്ല."
                },
                "exampleAr": "الم · الر"
              },
              {
                "letterAr": "ح",
                "nameAr": "حَا (حَيٌّ طَهُرَ)",
                "tone": "light",
                "category": {
                  "en": "2 Counts · Madd Tabi'i Harfi",
                  "ml": "2 ഹറകത്ത് · മദ്ദ് ത്വബീഈ ഹർഫി"
                },
                "note": {
                  "en": "Read as حَا (2 counts only, without adding Hamza حَاءْ).",
                  "ml": "ഹംസ ചേർക്കാതെ حَا എന്ന് 2 ഹറകത്ത് മാത്രം നീട്ടുക."
                },
                "exampleAr": "حم"
              },
              {
                "letterAr": "ي",
                "nameAr": "يَا (حَيٌّ طَهُرَ)",
                "tone": "light",
                "category": {
                  "en": "2 Counts · Madd Tabi'i Harfi",
                  "ml": "2 ഹറകത്ത് · മദ്ദ് ത്വബീഈ ഹർഫി"
                },
                "note": {
                  "en": "Read as يَا (2 counts only).",
                  "ml": "يَا എന്ന് 2 ഹറകത്ത് മാത്രം നീട്ടുക."
                },
                "exampleAr": "يس · كهيعص"
              },
              {
                "letterAr": "ط",
                "nameAr": "طَا (حَيٌّ طَهُرَ)",
                "tone": "heavy",
                "category": {
                  "en": "2 Counts · Madd Tabi'i Harfi",
                  "ml": "2 ഹറകത്ത് · മദ്ദ് ത്വബീഈ ഹർഫി"
                },
                "note": {
                  "en": "Read as heavy طَا (2 counts only).",
                  "ml": "طَا എന്ന് കനത്തിൽ 2 ഹറകത്ത് നീട്ടുക."
                },
                "exampleAr": "طه · طسم · طس"
              },
              {
                "letterAr": "ه",
                "nameAr": "هَا (حَيٌّ طَهُرَ)",
                "tone": "light",
                "category": {
                  "en": "2 Counts · Madd Tabi'i Harfi",
                  "ml": "2 ഹറകത്ത് · മദ്ദ് ത്വബീഈ ഹർഫി"
                },
                "note": {
                  "en": "Read as هَا (2 counts only).",
                  "ml": "هَا എന്ന് 2 ഹറകത്ത് മാത്രം നീട്ടുക."
                },
                "exampleAr": "طه · كهيعص"
              },
              {
                "letterAr": "ر",
                "nameAr": "رَا (حَيٌّ طَهُرَ)",
                "tone": "heavy",
                "category": {
                  "en": "2 Counts · Madd Tabi'i Harfi",
                  "ml": "2 ഹറകത്ത് · മദ്ദ് ത്വബീഈ ഹർഫി"
                },
                "note": {
                  "en": "Read as heavy رَا (2 counts only).",
                  "ml": "رَا എന്ന് കനത്തിൽ 2 ഹറകത്ത് നീട്ടുക."
                },
                "exampleAr": "الر · المر"
              },
              {
                "letterAr": "ك",
                "nameAr": "كَافْ",
                "tone": "light",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം ഹർഫി"
                },
                "note": {
                  "en": "Spelled كَافْ — Alif followed by Sukoon Fa; stretch 6 counts.",
                  "ml": "كَافْ എന്ന് 6 ഹറകത്ത് നീട്ടുക."
                },
                "exampleAr": "كهيعص"
              },
              {
                "letterAr": "م",
                "nameAr": "مِيمْ",
                "tone": "light",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം ഹർഫി"
                },
                "note": {
                  "en": "Spelled مِيمْ — stretch 6 counts; merges cleanly if followed by another م.",
                  "ml": "مِيمْ എന്ന് 6 ഹറകത്ത് നീട്ടുക."
                },
                "exampleAr": "الم · حم · طسم"
              },
              {
                "letterAr": "ل",
                "nameAr": "لَامْ",
                "tone": "light",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം ഹർഫി"
                },
                "note": {
                  "en": "Spelled لَامْ — 6 counts; Muthaqqal before م (الم) with 2-count Ghunnah, Mukhaffaf before ر (الر).",
                  "ml": "لَامْ 6 ഹറകത്ത്; الم-യിൽ മീമിലേക്ക് ഇദ്ഗാമും ഗുന്നത്തും (മുസഖൽ) വരും."
                },
                "exampleAr": "الم · الر"
              },
              {
                "letterAr": "ق",
                "nameAr": "قَافْ",
                "tone": "heavy",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം ഹർഫി"
                },
                "note": {
                  "en": "Spelled قَافْ — heavy Alif stretched 6 counts.",
                  "ml": "قَافْ എന്ന് കനത്തിൽ 6 ഹറകത്ത് നീട്ടുക."
                },
                "exampleAr": "ق · عسق"
              },
              {
                "letterAr": "ص",
                "nameAr": "صَادْ",
                "tone": "heavy",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi + Qalqalah",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം + ഖൽഖലത്ത്"
                },
                "note": {
                  "en": "Spelled صَادْ — 6 counts heavy stretch ending in crisp دْ Qalqalah.",
                  "ml": "صَادْ 6 ഹറകത്ത് നീട്ടി അവസാനം دْ ഖൽഖലത്ത് നൽകുക."
                },
                "exampleAr": "ص · المص · كهيعص"
              },
              {
                "letterAr": "ن",
                "nameAr": "نُونْ",
                "tone": "light",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം ഹർഫി"
                },
                "note": {
                  "en": "Spelled نُونْ — 6 counts; Idhhar when pausing or in Surah Al-Qalam (according to Hafs).",
                  "ml": "نُونْ എന്ന് 6 ഹറകത്ത് നീട്ടുക."
                },
                "exampleAr": "ن وَالْقَلَمِ"
              },
              {
                "letterAr": "س",
                "nameAr": "سِينْ",
                "tone": "light",
                "category": {
                  "en": "6 Counts · Madd Lazim Harfi",
                  "ml": "6 ഹറകത്ത് · മദ്ദ് ലാസിം ഹർഫി"
                },
                "note": {
                  "en": "Spelled سِينْ — 6 counts; Muthaqqal in طسم (merges into م with Ghunnah), Ikhfa in عسق before ق.",
                  "ml": "سِينْ 6 ഹറകത്ത്; طسم-ൽ മീമിലേക്ക് ഇദ്ഗാം, عسق-ൽ ഇഖ്ഫാഅ് വരും."
                },
                "exampleAr": "يس · طس · طسم"
              },
              {
                "letterAr": "ع",
                "nameAr": "عَيْنْ",
                "tone": "conditional",
                "category": {
                  "en": "4 or 6 Counts · Madd Leen Harfi",
                  "ml": "4 അല്ലെങ്കിൽ 6 ഹറകത്ത് · മദ്ദ് ലീൻ"
                },
                "note": {
                  "en": "Spelled عَيْنْ (Ya Sakinah after Fathah). Stretched 4 or 6 counts (6 preferred); Ikhfa on closing نْ before ص/ق.",
                  "ml": "عَيْنْ എന്നത് മദ്ദ് ലീൻ ആയതിനാൽ 4 അല്ലെങ്കിൽ 6 ഹറകത്ത് നീട്ടാം (6 ആണ് ഉത്തമം)."
                },
                "exampleAr": "كهيعص · عسق"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Letter-by-Letter Breakdown",
              "ml": "പ്രധാന കൂട്ടക്ഷരങ്ങളുടെ അക്ഷരവിശകലനം"
            },
            "items": [
              {
                "title": {
                  "en": "الم (Al-Baqarah, Ali 'Imran, etc.)",
                  "ml": "الم (അൽ-ബഖറ, ആലു ഇംറാൻ തുടങ്ങിയവ)"
                },
                "badgeAr": "أَلِفْ · لَامْ · مِيمْ",
                "detail": {
                  "en": "أَلِفْ (0) -> لَامْ (6 counts, Muthaqqal merging into م with 2-count Ghunnah) -> مِيمْ (6 counts, Mukhaffaf).",
                  "ml": "അലിഫ് (നീട്ടില്ല) · ലാം (6 ഹറകത്ത് + മീമിലേക്ക് 2 ഹറകത്ത് ഗുന്നത്തോടെ ഇദ്ഗാം) · മീം (6 ഹറകത്ത്)."
                }
              },
              {
                "title": {
                  "en": "كهيعص (Surah Maryam 19:1)",
                  "ml": "كهيعص (സൂറത്ത് മർയം 19:1)"
                },
                "badgeAr": "كَافْ · هَا · يَا · عَيْنْ · صَادْ",
                "detail": {
                  "en": "كَافْ (6) · هَا (2) · يَا (2) · عَيْنْ (4 or 6, with Ikhfa of نْ before ص!) · صَادْ (6 with دْ Qalqalah).",
                  "ml": "കാഫ് (6) · ഹാ (2) · യാ (2) · അയ്ൻ (4/6 + ص-ന് മുമ്പ് ഇഖ്ഫാഅ്) · സ്വാദ് (6 + ഖൽഖലത്ത്)."
                }
              },
              {
                "title": {
                  "en": "طسم & طس & المص & الر & يس & طه",
                  "ml": "طسم, طس, المص, الر, يس, طه"
                },
                "badgeAr": "طَا سِينْ مِيمْ · يَا سِينْ",
                "detail": {
                  "en": "• طسم: طَا (2) · سِينْ (6, Muthaqqal merging نْ into مّ with 2-count Ghunnah) · مِيمْ (6).\n• الر: أَلِفْ (0) · لَامْ (6, Mukhaffaf) · رَا (2).\n• المص: أَلِفْ (0) · لَامْ (6 Muthaqqal) · مِيمْ (6) · صَادْ (6 + Qalqalah).\n• يس: يَا (2) · سِينْ (6). طه: طَا (2) · هَا (2).",
                  "ml": "• طسم: ത്വാ (2) · സീൻ (6 + മീമിലേക്ക് ഗുന്ന ഇദ്ഗാം) · മീം (6).\n• الر: അലിഫ് (0) · ലാം (6) · റാ (2).\n• المص: അലിഫ് (0) · ലാം (6 ഇദ്ഗാം) · മീം (6) · സ്വാദ് (6 + ഖൽഖല).\n• يس: യാ (2) · സീൻ (6). طه: ത്വാ (2) · ഹാ (2)."
                }
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Opening Ayah Practice",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Ash-Shura 42:1–2",
                  "ml": "അശ്ശൂറാ 42:1–2"
                },
                "arabicText": "حم ۝ عسق",
                "ruleNote": {
                  "en": "حَا (2) · مِيمْ (6) | عَيْنْ (4/6, Ikhfa before س) · سِينْ (6, heavy Ikhfa before ق) · قَافْ (6).",
                  "ml": "ഹാ (2), മീം (6) | അയ്ൻ (4/6 + ഇഖ്ഫാഅ്), സീൻ (6 + കനത്തിലുള്ള ഇഖ്ഫാഅ്), ഖാഫ് (6)."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Qalam 68:1",
                  "ml": "അൽ-ഖലം 68:1"
                },
                "arabicText": "ن ۚ وَالْقَلَمِ وَمَا يَسْطُرُونَ",
                "ruleNote": {
                  "en": "نُونْ (6 counts) with clear Idhhar on نْ when connecting into وَالْقَلَمِ (Hafs exception).",
                  "ml": "നൂൻ 6 ഹറകത്ത് നീട്ടണം; ചേർത്ത് ഓതിയാലും നൂൻ വ്യക്തമായി (ഇള്ഹാർ) ഉച്ചരിക്കും."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_10",
    "unitNumber": 10,
    "title": {
      "en": "Deep Hamzatul Wasl & Iltiqa' as-Sakinayn",
      "ml": "ഹംസതുൽ വസ്‌ൽ ക്രിയകളും ഇൽതിഖാഉസ്സാകിനൈനും"
    },
    "subtitle": {
      "en": "10 Nouns, 3/5/6-Letter Verbs, Double Sukoon & آلْآنَ",
      "ml": "10 നാമങ്ങൾ, ക്രിയാ രൂപങ്ങൾ, സുകൂനുകളുടെ സംഗമം"
    },
    "arabicTitle": "هَمْزَةُ الوَصْلِ وَالقَطْعِ",
    "pagesRange": "215–239",
    "accentLight": "#00695C",
    "accentDark": "#4DB6AC",
    "lessons": [
      {
        "id": "ttq_l25",
        "lessonNumber": 26,
        "title": {
          "en": "Hamzatul Wasl in the 10 Nouns & Definite Article",
          "ml": "പത്ത് നാമങ്ങളിലും അൽ-ലാമിലും ഹംസതുൽ വസ്‌ൽ"
        },
        "subtitle": {
          "en": "Wasl vs. Qat', Definite Al- & 7 Quranic Special Nouns",
          "ml": "വസ്‌ലും ഖത്ഉം, لَامُ التَّعْرِيفِ & 7 ഖുർആൻ നാമങ്ങൾ"
        },
        "arabicTitle": "أَسْمَاءُ هَمْزَةِ الوَصْلِ",
        "pagesRef": "215–227",
        "accentLight": "#00695C",
        "accentDark": "#4DB6AC",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "Hamzatul Wasl vs. Hamzatul Qat'",
              "ml": "ഹംസതുൽ വസ്‌ലും ഹംസതുൽ ഖത്ഉം തമ്മിലുള്ള വ്യത്യാസം"
            },
            "body": {
              "en": "• Hamzatul Wasl (ٱ) is pronounced ONLY when beginning a word after a pause and drops completely when linked to the preceding word (مِيثَاقَ الَّذِينَ, وَاهْدِنَا, وَالْكِتَابِ).\n• Hamzatul Qat' (أ / إ / أُ) is written and pronounced in ALL positions—both at start and mid-sentence (أَحْمَد ، إِبْرَاهِيم ، أَمَرَ).\n• On Definite الـ (Qamariyyah & Shamsiyyah), Hamzatul Wasl always begins with Fathah (اَ). On the 10 Special Nouns, it ALWAYS begins with Kasrah (اِ).",
              "ml": "• ഹംസതുൽ വസ്‌ൽ (ٱ) ഒറ്റയ്ക്ക് തുടങ്ങുമ്പോൾ മാത്രം ഉച്ചരിക്കുകയും, മുമ്പത്തെ വാക്കുമായി ചേർത്ത് ഓതുമ്പോൾ വീണുപോവുകയും ചെയ്യുന്നു (مِيثَاقَ الَّذِينَ, وَاهْدِنَا).\n• ഹംസതുൽ ഖത്അ് (أ / إ) തുടക്കത്തിലും ഇടയിലും എപ്പോഴും ഉച്ചരിക്കണം (أَحْمَد ، إِبْرَاهِيم).\n• അൽ (الـ) ഉപയോഗിക്കുന്ന പദങ്ങളിൽ തുടങ്ങുമ്പോൾ ഫത്ഹും (اَ), പത്ത് പ്രത്യേക നാമങ്ങളിൽ കസ്റും (اِ) നൽകണം."
            },
            "highlightAr": "الَّذِينَ · اهْدِنَا · مِيثَاقَ الَّذِينَ · وَاهْدِنَا"
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "7 Quranic Wasl Nouns (from the Classical 10)",
              "ml": "ഖുർആനിൽ വരുന്ന 7 ഹംസതുൽ വസ്‌ൽ നാമങ്ങൾ"
            },
            "subtitle": {
              "en": "Tap any noun to view its Kasrah start & linked Quranic ayah (plus classical 3: اِسْت, اَيْمُ اللَّه, اَيْمُنُ اللَّه)",
              "ml": "ക്ലിക്ക് ചെയ്ത് നിയമവും ഉദാഹരണവും കാണുക (ബാക്കി 3: اِسْت, اَيْمُ اللَّه, اَيْمُنُ اللَّه)"
            },
            "letters": [
              {
                "letterAr": "اِسْم",
                "nameAr": "اِسْم (الحجرات ٤٩:١١)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "Always starts with Kasrah (اِسْم) when begun independently; drops in link (بِئْسَ الِاسْمُ).",
                  "ml": "തുടങ്ങുമ്പോൾ കസ്റോടെ (اِسْم) ഉച്ചരിക്കും; ചേർത്ത് ഓതുമ്പോൾ ഹംസ വീഴും."
                },
                "exampleAr": "بِئْسَ الِاسْمُ الْفُسُوقُ"
              },
              {
                "letterAr": "اِثْنَانِ",
                "nameAr": "اِثْنَانِ (التوبة ٩:٣٦)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "Masculine \"two\": begins with Kasrah (اِثْنَا عَشَرَ), silent in continuous reading (عِندَ اللَّهِ اثْنَا عَشَرَ).",
                  "ml": "തുടങ്ങുമ്പോൾ കസ്ർ (اِثْنَا عَشَرَ); ചേർത്ത് വായിക്കുമ്പോൾ ഹംസ ഉച്ചരിക്കില്ല."
                },
                "exampleAr": "إِنَّ عِدَّةَ الشُّهُورِ عِندَ اللَّهِ اثْنَا عَشَرَ"
              },
              {
                "letterAr": "اِثْنَتَانِ",
                "nameAr": "اِثْنَتَانِ (البقرة ٢:٦٠)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "Feminine \"two\": starts with Kasrah (اِثْنَتَا عَشَرَةَ), dropped when linked (مِنْهُ اثْنَتَا).",
                  "ml": "സ്ത്രീലിംഗ സംഖ്യ: തുടങ്ങുമ്പോൾ കസ്ർ (اِثْنَتَا), ചേർക്കുമ്പോൾ ഉച്ചരിക്കില്ല."
                },
                "exampleAr": "فَانفَجَرَتْ مِنْهُ اثْنَتَا عَشَرَةَ عَيْنًا"
              },
              {
                "letterAr": "اِبْن",
                "nameAr": "اِبْن (لقمان ٣١:١٣)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "\"Son\": starts with Kasrah (اِبْن) when standing alone; dropped when linked (لِابْنِهِ).",
                  "ml": "തുടങ്ങുമ്പോൾ കസ്റോടെ (اِبْن); ചേർത്ത് വായിക്കുമ്പോൾ വീഴും (لِابْنِهِ)."
                },
                "exampleAr": "وَإِذْ قَالَ لُقْمَانُ لِابْنِهِ"
              },
              {
                "letterAr": "اِبْنَتَ",
                "nameAr": "اِبْنَة (التحريم ٦٦:١٢)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "\"Daughter\": starts with Kasrah (اِبْنَتَ), linked smoothly after Maryam (وَمَرْيَمَ ابْنَتَ).",
                  "ml": "മകൾ എന്നർത്ഥം: ചേർത്ത് ഓതുമ്പോൾ ഹംസ ഉച്ചരിക്കാതെ മർയം ഇബ്നത എന്ന് ഓതും."
                },
                "exampleAr": "وَمَرْيَمَ ابْنَتَ عِمْرَانَ"
              },
              {
                "letterAr": "اِمْرُؤ",
                "nameAr": "اِمْرُؤ (المعارج ٧٠:٣٨)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "\"Person / Man\" (also appears as اِمْرِئٍ / اِمْرَأً): always starts with Kasrah.",
                  "ml": "മനുഷ്യൻ/വ്യക്തി: ഏത് രൂപത്തിലും തുടക്കത്തിൽ കസ്ർ നൽകണം."
                },
                "exampleAr": "أَيَطْمَعُ كُلُّ امْرِئٍ مِّنْهُمْ"
              },
              {
                "letterAr": "اِمْرَأَتَ",
                "nameAr": "اِمْرَأَة (التحريم ٦٦:١٠)",
                "tone": "light",
                "category": {
                  "en": "Quranic Noun · Starts with Kasrah",
                  "ml": "ഖുർആൻ നാമം · കസ്റോടെ ആരംഭിക്കുക"
                },
                "note": {
                  "en": "\"Woman / Wife\": starts with Kasrah (اِمْرَأَتَ); linked seamlessly in recitation.",
                  "ml": "സ്ത്രീ/ഭാര്യ: തുടങ്ങുമ്പോൾ കസ്ർ; ചേർക്കുമ്പോൾ ഹംസ വീഴും."
                },
                "exampleAr": "امْرَأَتَ نُوحٍ وَامْرَأَتَ لُوطٍ"
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Examples for Wasl Nouns",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Hujurat 49:11",
                  "ml": "അൽ-ഹുജുറാത്ത് 49:11"
                },
                "arabicText": "بِئْسَ الِاسْمُ الْفُسُوقُ بَعْدَ الْإِيمَانِ",
                "ruleNote": {
                  "en": "Notice الِاسْمُ: when linked after بِئْسَ, Lam gets Kasrah because of Iltiqa' as-Sakinayn; starting directly on اِسْمُ takes Kasrah.",
                  "ml": "بِئْسَ الِاسْمُ എന്നിടത്ത് ചേർത്ത് ഓതുമ്പോൾ ലാമിന് കസ്ർ (الِاسْمُ) ലഭിക്കും; اِسْم എന്നുമാത്രം തുടങ്ങുമ്പോൾ കസ്റോടെ വായിക്കണം."
                }
              },
              {
                "surahRef": {
                  "en": "At-Tahrim 66:10 & 66:12",
                  "ml": "അത്തഹ്‌രീം 66:10 & 12"
                },
                "arabicText": "امْرَأَتَ نُوحٍ وَامْرَأَتَ لُوطٍ · وَمَرْيَمَ ابْنَتَ عِمْرَانَ",
                "ruleNote": {
                  "en": "Starting on امْرَأَتَ or ابْنَتَ uses Kasrah; linking after وَ drops Hamzatul Wasl smoothly.",
                  "ml": "امْرَأَتَ, ابْنَتَ എന്നിവ തുടങ്ങുമ്പോൾ കസ്ർ നൽകണം; ചേർത്ത് ഓതുമ്പോൾ ഹംസ ഉച്ചരിക്കില്ല."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l26",
        "lessonNumber": 27,
        "title": {
          "en": "Hamzatul Wasl in Verbs (3-, 5- & 6-Letter Forms)",
          "ml": "ക്രിയകളിലെ ഹംസതുൽ വസ്‌ൽ (ത്രിയക്ഷര, പഞ്ചാക്ഷര, ഷഡക്ഷര രൂപങ്ങൾ)"
        },
        "subtitle": {
          "en": "3rd-Letter Vowel Rule (اُكْتُبْ / اِقْرَأْ) & 5/6-Letter Conjugations",
          "ml": "മൂന്നാം അക്ഷരത്തിന്റെ ഹറകത്ത് നിയമവും ഖുമാസി-സുദാസി പട്ടികകളും"
        },
        "arabicTitle": "هَمْزَةُ الوَصْلِ فِي الأَفْعَالِ",
        "pagesRef": "228–236",
        "accentLight": "#00695C",
        "accentDark": "#4DB6AC",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "How to Vowel Hamzatul Wasl on Verbs when Starting",
              "ml": "ക്രിയകളിൽ തുടങ്ങുമ്പോൾ ഹംസതുൽ വസ്‌ലിന് നൽകേണ്ട ഹറകത്ത്"
            },
            "leftTitle": {
              "en": "3-Letter Root Imperative (أَمْرُ الثُّلَاثِيّ)",
              "ml": "ത്രിയക്ഷര ആജ്ഞാക്രിയ"
            },
            "rightTitle": {
              "en": "5- & 6-Letter Verbs (خُمَاسِيّ وَسُدَاسِيّ)",
              "ml": "5 & 6 അക്ഷര ക്രിയകൾ"
            },
            "rows": [
              {
                "aspect": {
                  "en": "3rd Letter = Dammah (ـُ)",
                  "ml": "3-ാം അക്ഷരത്തിന് ളമ്മ് (ـُ)"
                },
                "leftValue": {
                  "en": "Begin with DAMMAH (اُ)",
                  "ml": "ളമ്മ് (اُ) നൽകി തുടങ്ങുക"
                },
                "rightValue": {
                  "en": "Past, Imperative & Masdar ALL begin with KASRAH (اِ)",
                  "ml": "ഭൂതം, ആജ്ഞ, മസ്ദർ എന്നിവയിലെല്ലാം കസ്ർ (اِ)"
                },
                "leftAr": "كَتَبَ -> اُكْتُبْ · سَجَدَ -> اُسْجُدْ",
                "rightAr": "اِنْتَصَرَ · اِنْتَصِرْ · اِنْتِصَار"
              },
              {
                "aspect": {
                  "en": "3rd Letter = Fathah / Kasrah",
                  "ml": "3-ാം അക്ഷരത്തിന് ഫത്ഹ് / കസ്ർ"
                },
                "leftValue": {
                  "en": "Begin with KASRAH (اِ)",
                  "ml": "കസ്ർ (اِ) നൽകി തുടങ്ങുക"
                },
                "rightValue": {
                  "en": "5-letter & 6-letter examples from TTQ",
                  "ml": "പുസ്തകത്തിലെ ഉദാഹരണ രൂപങ്ങൾ"
                },
                "leftAr": "قَرَأَ -> اِقْرَأْ · ضَرَبَ -> اِضْرِبْ",
                "rightAr": "اِقْتَرَبَ/اِقْتَرِبْ · اِسْتَغْفَرَ/اِسْتَغْفِرْ"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "5 Essential Exception Verbs (Accidental Dammah)",
              "ml": "ശ്രദ്ധിക്കേണ്ട 5 പ്രത്യേക ക്രിയകൾ (ആകസ്മിക ളമ്മ്)"
            },
            "items": [
              {
                "title": {
                  "en": "Begin with KASRAH (اِ), NOT Dammah!",
                  "ml": "ളമ്മ് കണ്ട് തെറ്റിദ്ധരിക്കരുത് — കസ്ർ (اِ) നൽകി തുടങ്ങുക!"
                },
                "badgeAr": "اِمْشُوا · اِقْضُوا · اِبْنُوا · اِئْتُوا · اِمْضُوا",
                "isWarning": true,
                "detail": {
                  "en": "In these 5 Quranic verbs, the Dammah on the 3rd visible letter came because of plural Waw (their true original 3rd letter has Kasrah). Therefore start all 5 with Kasrah: اِمْشُوا (imshee), اِقْضُوا, اِبْنُوا, اِئْتُوا (eetoo), اِمْضُوا.",
                  "ml": "ഈ 5 ക്രിയകളിൽ കാണുന്ന ളമ്മ് ബഹുവചന വാവിന് വേണ്ടി വന്നതാണ് (യഥാർത്ഥ മൂന്നാം അക്ഷരത്തിന് കസ്റാണ്). അതിനാൽ ഇവയിൽ തുടങ്ങുമ്പോൾ കസ്ർ (اِمْشُوا, اِقْضُوا, اِبْنُوا, اِئْتُوا, اِمْضُوا) നൽകണം."
                }
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Verb Drills",
              "ml": "ഖുർആൻ പരിശീലന ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-'Alaq 96:1",
                  "ml": "അൽ-അലഖ് 96:1"
                },
                "arabicText": "اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ",
                "ruleNote": {
                  "en": "Start اقْرَأْ with Kasrah (3rd letter رَ has Fathah); drop Wasl in بِاسْمِ and الَّذِي when linked.",
                  "ml": "اقْرَأْ എന്നതിൽ 3-ാം അക്ഷരം رَ ഫത്ഹായതിനാൽ കസ്റോടെ (اِقْرَأْ) തുടങ്ങുക; بِاسْمِ, الَّذِي എന്നിവയിൽ ഹംസ വീഴും."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Baqarah 2:60",
                  "ml": "അൽ-ബഖറ 2:60"
                },
                "arabicText": "وَإِذِ اسْتَسْقَىٰ مُوسَىٰ لِقَوْمِهِ فَقُلْنَا اضْرِب بِّعَصَاكَ الْحَجَرَ",
                "ruleNote": {
                  "en": "Contains 6-letter verb اسْتَسْقَىٰ (Kasrah if started alone) and 3-letter imperative اضْرِب (Kasrah if started alone).",
                  "ml": "اسْتَسْقَىٰ (6-അക്ഷര ക്രിയ), اضْرِب (3-അക്ഷര ആജ്ഞ) എന്നിവ തനിയെ തുടങ്ങുമ്പോൾ കസ്റോടെ വായിക്കണം."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l27",
        "lessonNumber": 28,
        "title": {
          "en": "Iltiqa' as-Sakinayn & Istifham on Wasl (آلْآنَ)",
          "ml": "ഇൽതിഖാഉസ്സാകിനൈനും ചോദ്യഹംസയും (آلْآنَ)"
        },
        "subtitle": {
          "en": "Resolving Double Sukoons & the 6 Quranic Ibdal/Tasheel Words",
          "ml": "രണ്ട് സുകൂനുകളുടെ സംഗമവും ഇസ്തിഫ്ഹാം ഹംസയും"
        },
        "arabicTitle": "اِلْتِقَاءُ السَّاكِنَيْنِ وَدُخُولُ الاِسْتِفْهَامِ",
        "pagesRef": "237–239 · 280–283",
        "accentLight": "#00695C",
        "accentDark": "#4DB6AC",
        "blocks": [
          {
            "kind": "ruleList",
            "title": {
              "en": "How Arabic Resolves Two Consecutive Sukoons",
              "ml": "രണ്ട് സുകൂനുകൾ ഒരുമിച്ച് വന്നാൽ പരിഹരിക്കുന്ന 4 വഴികൾ"
            },
            "items": [
              {
                "title": {
                  "en": "1. Drop a Madd Letter Before Sukoon",
                  "ml": "1. മദ്ദ് അക്ഷരമാണെങ്കിൽ അതിനെ ഒഴിവാക്കുക"
                },
                "badgeAr": "فِي الأَرْضِ · وَقَالَا الحَمْدُ",
                "detail": {
                  "en": "When word 1 ends in Madd (ا / و / ي) and word 2 starts with Sukoon, skip the Madd length and join directly.",
                  "ml": "ആദ്യ പദാവസാനം മദ്ദും (ا/و/ي) രണ്ടാം പദാദിയിൽ സുകൂനും വന്നാൽ നീട്ടാതെ നേരിട്ട് ചേർക്കുക."
                }
              },
              {
                "title": {
                  "en": "2. Add Kasrah (Default Vowel Resolution)",
                  "ml": "2. കസ്ർ നൽകുക (പൊതുവായ രീതി — തൻവീൻ ഉൾപ്പെടെ)"
                },
                "badgeAr": "يَوْمَئِذٍ الْمَسَاقُ -> يَوْمَئِذِ نِ الْمَسَاقُ",
                "detail": {
                  "en": "Including Tanween + Sukoon (such as يَوْمَئِذٍ الْمَسَاقُ, خَيْرًا الْوَصِيَّةُ) or consonant + Sukoon (قُلِ اللَّهُمَّ, أَوِ انْقُصْ).",
                  "ml": "തൻവീനിന് ശേഷം സുകൂൻ വന്നാൽ തൻവീനിലെ നൂനിന് കസ്ർ നൽകണം (ഉദാ: يَوْمَئِذِ نِ الْمَسَاقُ). അതുപോലെ قُلِ اللَّهُمَّ."
                }
              },
              {
                "title": {
                  "en": "3. Add Fathah (With مِنَ) or Dammah (With مِيمُ الجَمْعِ / أَوْ)",
                  "ml": "3. ഫത്ഹ് (مِنَ) അല്ലെങ്കിൽ ളമ്മ് (أَنْتُمُ)"
                },
                "badgeAr": "مِنَ اللَّهِ · أَنْتُمُ الفُقَرَاءُ",
                "detail": {
                  "en": "Preposition مِنْ opens with Fathah before الـ (مِنَ اللَّهِ), while plural pronoun مْ opens with Dammah (أَنْتُمُ الفُقَرَاءُ).",
                  "ml": "مِنْ എന്നതിന്റെ നൂനിന് ഫത്ഹും (مِنَ اللَّهِ), ബഹുവചന മീമിന് ളമ്മും (أَنْتُمُ الفُقَرَاءُ) നൽകുന്നു."
                }
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Question Hamza (أَ) Entering Hamzatul Wasl",
              "ml": "ചോദ്യ ഹംസ (هَمْزَةُ الاِسْتِفْهَام) ഹംസതുൽ വസ്‌ലിൽ പ്രവേശിക്കുമ്പോൾ"
            },
            "leftTitle": {
              "en": "On Verbs (Drops Wasl)",
              "ml": "ക്രിയകളിൽ (ഹംസ വീഴും)"
            },
            "rightTitle": {
              "en": "On الـ Definite Nouns (6 Quranic Places)",
              "ml": "അൽ (الـ) പദങ്ങളിൽ (2 രീതികൾ)"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Rule & Recitation",
                  "ml": "നിയമവും പാരായണവും"
                },
                "leftValue": {
                  "en": "Hamzatul Wasl is omitted completely in writing & speech.",
                  "ml": "എഴുത്തിലും വായനയിലും ഹംസതുൽ വസ്‌ൽ വീഴുന്നു."
                },
                "rightValue": {
                  "en": "Kept and read EITHER with Ibdal (6-count Madd Lazim) OR Tasheel (softened).",
                  "ml": "ഒഴിവാക്കാതെ 6 ഹറകത്ത് ഇബ്ദാൽ ആയിട്ടോ തസ്ഹീൽ ആയിട്ടോ ഓതണം."
                },
                "leftAr": "أَ + افْتَرَى = أَفْتَرَى · أَ + اطَّلَعَ = أَطَّلَعَ\nأَ + اسْتَكْبَرْتَ = أَسْتَكْبَرْتَ · أَ + اصْطَفَى = أَصْطَفَى",
                "rightAr": "١. آلذَّكَرَيْنِ (الأنعام ١٤٣، ١٤٤)\n٢. آلْآنَ (يونس ٥١، ٩١)\n٣. آللَّهُ (يونس ٥٩، النمل ٥٩)"
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Practice",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Qiyamah 75:30",
                  "ml": "അൽ-ഖിയാമ 75:30"
                },
                "arabicText": "إِلَىٰ رَبِّكَ يَوْمَئِذٍ الْمَسَاقُ",
                "ruleNote": {
                  "en": "Tanween on يَوْمَئِذٍ meets Lam Qamariyyah: insert linking Kasrah -> يَوْمَئِذِ نِ الْمَسَاقُ.",
                  "ml": "തൻവീനും ലാം സുകൂനും ചേരുന്നിടത്ത് കസ്ർ ചേർത്ത് യൗമഇദി-നി-ൽ മസാഖ് എന്ന് ഓതുക."
                }
              },
              {
                "surahRef": {
                  "en": "Yunus 10:91",
                  "ml": "യൂനുസ് 10:91"
                },
                "arabicText": "آلْآنَ وَقَدْ عَصَيْتَ قَبْلُ",
                "ruleNote": {
                  "en": "Combines 6-count Madd Lazim Kalimi Mukhaffaf (on ءَا before لْ) with 2-count Madd Badal (on آ before نَ), or Tasheel.",
                  "ml": "6 ഹറകത്ത് മദ്ദ് ലാസിം കലിമി മുഖഫ്ഫഫ് (അല്ലെങ്കിൽ തസ്ഹീൽ) ഉം 2 ഹറകത്ത് മദ്ദ് ബദലും വരുന്നു."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_11",
    "unitNumber": 11,
    "title": {
      "en": "Madd 'Arid, Leen & Strongest Madd Hierarchy",
      "ml": "മദ്ദ് ആരിള്, ലീൻ & അഖ്‌വസ്സബബൈൻ"
    },
    "subtitle": {
      "en": "Pause Lengthening, Precedence Ladder & Stopping on Shaddah",
      "ml": "മദ്ദുകളുടെ ബലക്രമം, ലീൻ മദ്ദ് & ശദ്ദിൽ നിർത്തുമ്പോൾ ഉള്ള നിയമം"
    },
    "arabicTitle": "المَدُّ العَارِضُ وَاللِّينُ وَأَقْوَى السَّبَبَيْنِ",
    "pagesRange": "240–258",
    "accentLight": "#283593",
    "accentDark": "#7986CB",
    "lessons": [
      {
        "id": "ttq_l28",
        "lessonNumber": 29,
        "title": {
          "en": "Madd 'Arid lis-Sukoon & Madd al-Leen",
          "ml": "മദ്ദ് ആരിള് ലിസ്സുകൂനും മദ്ദ് അൽ-ലീനും"
        },
        "subtitle": {
          "en": "Stopping on Natural Madd vs. Soft Diphthongs (وْ / يْ) & 'Iwad",
          "ml": "നിർത്തുമ്പോൾ ഉണ്ടാകുന്ന 2/4/6 ഹറകത്ത് മദ്ദുകളും മദ്ദ് ഇവളും"
        },
        "arabicTitle": "المَدُّ العَارِضُ وَمَدُّ اللِّينِ",
        "pagesRef": "240–246",
        "accentLight": "#283593",
        "accentDark": "#7986CB",
        "blocks": [
          {
            "kind": "comparison",
            "title": {
              "en": "Madd 'Arid lis-Sukoon vs. Madd al-Leen",
              "ml": "മദ്ദ് ആരിള് ലിസ്സുകൂൻ vs മദ്ദ് ലീൻ താരതമ്യം"
            },
            "leftTitle": {
              "en": "Madd 'Arid lis-Sukoon (عَارِض)",
              "ml": "മദ്ദ് ആരിള് ലിസ്സുകൂൻ"
            },
            "rightTitle": {
              "en": "Madd al-Leen (لِين)",
              "ml": "മദ്ദ് ലീൻ"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Condition",
                  "ml": "വരുന്ന സാഹചര്യം"
                },
                "leftValue": {
                  "en": "Madd letter (ا و ي) followed by a temporarily stopped final letter.",
                  "ml": "മദ്ദ് അക്ഷരത്തിന് ശേഷം നിർത്തൽ കാരണം സുകൂനായ അക്ഷരം."
                },
                "rightValue": {
                  "en": "Unvoweled وْ or يْ after Fathah (ـَ) followed by a stopped final letter.",
                  "ml": "ഫത്ഹിന് ശേഷം സുകൂനായ وْ അല്ലെങ്കിൽ يْ വന്ന് അവസാനം നിർത്തുമ്പോൾ."
                }
              },
              {
                "aspect": {
                  "en": "At Pause (Waqf)",
                  "ml": "നിർത്തുമ്പോൾ"
                },
                "leftValue": {
                  "en": "2, 4, or 6 counts (Jaiz — keep consistent in one sitting).",
                  "ml": "2, 4, അല്ലെങ്കിൽ 6 ഹറകത്ത് (ഒരു പാരായണത്തിൽ ഒരേ അളവ് പാലിക്കുക)."
                },
                "rightValue": {
                  "en": "2, 4, or 6 counts (Jaiz — must be ≤ 'Arid length if same session).",
                  "ml": "2, 4, അല്ലെങ്കിൽ 6 ഹറകത്ത് (ആരിളിനേക്കാൾ കൂടരുത്)."
                }
              },
              {
                "aspect": {
                  "en": "When Continuing (Wasl)",
                  "ml": "ചേർത്ത് ഓതുമ്പോൾ"
                },
                "leftValue": {
                  "en": "2 counts ONLY (returns to Natural Madd).",
                  "ml": "2 ഹറകത്ത് മാത്രം (സാധാരണ മദ്ദ് ആകുന്നു)."
                },
                "rightValue": {
                  "en": "0 counts (NO lengthening when continuing!).",
                  "ml": "നീട്ടലില്ല (സാധാരണ അക്ഷരമായി വായിക്കും)."
                },
                "leftAr": "الرَّحِيمِ · العَالَمِينَ · نَسْتَعِينُ",
                "rightAr": "قُرَيْشٍ · وَالصَّيْفِ · البَيْتِ · خَوْفٍ"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Pause Note: Madd 'Iwad vs. 'Arid on Hamza",
              "ml": "നിർത്തുമ്പോൾ ശ്രദ്ധിക്കേണ്ട മദ്ദ് ഇവളും (وَأَنزَلَ مِنَ السَّمَاءِ مَاءً)"
            },
            "items": [
              {
                "title": {
                  "en": "Stopping on Fathatan (مَاءً -> مَاءَا)",
                  "ml": "തൻവീൻ ഫത്ഹിൽ നിർത്തുമ്പോൾ (മദ്ദ് ഇവള്)"
                },
                "badgeAr": "مَاءً -> مَاءَا (٢ حركات)",
                "detail": {
                  "en": "In وَأَنزَلَ مِنَ السَّمَاءِ مَاءً: pausing on مَاءً gives 2 counts (Madd 'Iwad). Pausing on السَّمَاءِ gives 4, 5, or 6 counts (Madd Muttasil + 'Arid).",
                  "ml": "مَاءً എന്നതിൽ നിർത്തുമ്പോൾ 2 ഹറകത്ത് (മദ്ദ് ഇവള്) ലഭിക്കും. എന്നാൽ السَّمَاءِ എന്നതിൽ നിർത്തിയാൽ മുത്തസ്വിലും ആരിളും ചേർന്ന് 4/5/6 ഹറകത്ത് നീട്ടണം."
                }
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Practice",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Quraysh 106:1–4",
                  "ml": "ഖുറൈശ് 106:1–4"
                },
                "arabicText": "لِإِيلَافِ قُرَيْشٍ ۝ إِيلَافِهِمْ رِحْلَةَ الشِّتَاءِ وَالصَّيْفِ ۝ فَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ ۝ الَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ",
                "ruleNote": {
                  "en": "Every verse ending here (قُرَيْشٍ, وَالصَّيْفِ, الْبَيْتِ, خَوْفٍ) demonstrates Madd al-Leen (2/4/6 counts at pause).",
                  "ml": "ഈ നാല് ആയത്തുകളുടെയും അവസാന പദങ്ങൾ മദ്ദ് ലീനിന് മികച്ച ഉദാഹരണങ്ങളാണ്."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l29",
        "lessonNumber": 30,
        "title": {
          "en": "Strongest Madd Hierarchy & Stopping on Shaddah",
          "ml": "അഖ്‌വസ്സബബൈൻ (ബലക്രമം) & ശദ്ദിൽ നിർത്തുമ്പോൾ ഉള്ള നിയമം"
        },
        "subtitle": {
          "en": "Aqwa as-Sababayn Precedence Ladder & Shaddah Qalqalah / Ghunnah",
          "ml": "മദ്ദുകളുടെ ശക്തിക്രമവും ജാന്ന് / വതബ്ബ പോലുള്ള വഖ്ഫ് നിയമങ്ങളും"
        },
        "arabicTitle": "أَقْوَى السَّبَبَيْنِ وَالوَقْفُ عَلَى المُشَدَّدِ",
        "pagesRef": "247–258",
        "accentLight": "#283593",
        "accentDark": "#7986CB",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/aqwa_sababayn_hierarchy.png",
            "title": {
              "en": "TTQ Strongest Madd Hierarchy (أَقْوَى السَّبَبَيْنِ)",
              "ml": "മദ്ദുകളുടെ ബലക്രമം (അഖ്‌വസ്സബബൈൻ)"
            },
            "caption": {
              "en": "When two Madd causes meet on one Madd letter, the STRONGER cause always wins.",
              "ml": "ഒരു മദ്ദ് അക്ഷരത്തിൽ രണ്ട് കാരണങ്ങൾ ഒരുമിച്ച് വന്നാൽ അവയിൽ ഏറ്റവും ശക്തമായതിനാണ് മുൻഗണന."
            },
            "labels": [
              {
                "en": "1 (Strongest): Madd Lazim (اللَّازِمُ — 6 counts) > 2: Muttasil (المُتَّصِلُ — 4–5)",
                "ml": "1 (ഏറ്റവും ശക്തം): മദ്ദ് ലാസിം (6) > 2: മദ്ദ് മുത്തസ്വിൽ (4–5)"
              },
              {
                "en": "3: Madd 'Arid (العَارِضُ — 2/4/6) > 4: Munfasil (المُنْفَصِلُ — 4–5) > 5: Badal (البَدَلُ — 2)",
                "ml": "3: മദ്ദ് ആരിള് (2/4/6) > 4: മദ്ദ് മുൻഫസ്വിൽ (4–5) > 5: മദ്ദ് ബദൽ (2)"
              }
            ]
          },
          {
            "kind": "poem",
            "title": {
              "en": "Classical Precedence Verse",
              "ml": "ബലക്രമം ഓർത്തിരിക്കാനുള്ള കവിതാശകലം"
            },
            "linesAr": [
              "أَقْوَى المُدُودِ لَازِمٌ فَمَا اتَّصَلْ  *  فَعَارِضٌ فَذُو انْفِصَالٍ فَبَدَلْ"
            ],
            "meaning": {
              "en": "\"Strongest of Madds is Lazim, then Muttasil, then 'Arid, then Munfasil, and finally Badal.\"",
              "ml": "\"മദ്ദുകളിൽ ഏറ്റവും ശക്തം ലാസിം; തുടർന്ന് മുത്തസ്വിൽ, പിന്നെ ആരിള്, പിന്നെ മുൻഫസ്വിൽ, അവസാനം ബദൽ.\""
            }
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Collision Rules & Stopping on a Shaddah Letter",
              "ml": "മദ്ദ് സംഗമങ്ങളും ശദ്ദുള്ള അക്ഷരത്തിൽ നിർത്തുമ്പോഴുള്ള നിയമവും"
            },
            "items": [
              {
                "title": {
                  "en": "Badal + Lazim -> Lazim Wins (6 Counts)",
                  "ml": "ബദലും ലാസിമും ചേർന്നാൽ -> ലാസിം വിജയിക്കുന്നു (6 ഹറകത്ത്)"
                },
                "badgeAr": "ءَامِّينَ · أَتُحَاجُّونِّي",
                "detail": {
                  "en": "In ءَامِّينَ (Al-Ma'idah 5:2), Hamza precedes Alif (Badal = 2) AND Shaddah follows Alif (Lazim = 6). Because Lazim > Badal, read 6 counts!",
                  "ml": "ءَامِّينَ എന്നതിൽ ഹംസ കാരണമായ ബദലും ശദ്ദ് കാരണമായ ലാസിമും ഉണ്ട്; ലാസിം ശക്തമായതിനാൽ 6 ഹറകത്ത് നീട്ടണം."
                }
              },
              {
                "title": {
                  "en": "Stopping on Qalqalah Shaddah (ق ط ب ج د)",
                  "ml": "ഖൽഖലത്ത് ശദ്ദിൽ നിർത്തുമ്പോൾ (وَتَبَّ · لَحَقٌّ)"
                },
                "badgeAr": "وَتَبَّ · لَحَقٌّ",
                "detail": {
                  "en": "Pause cleanly for a moment of double articulation tension (Nabr) before releasing a crisp, emphatic Qalqalah Kubra!",
                  "ml": "ആദ്യം ശദ്ദിന്റെ അമർത്തൽ (നബ്ർ) നൽകി തൊട്ടുപിന്നാലെ ശക്തമായ ഖൽഖലത്ത് പുറപ്പെടുവിക്കുക."
                }
              },
              {
                "title": {
                  "en": "Stopping on Ghunnah Shaddah (نّ / مّ)",
                  "ml": "ഗുന്ന ശദ്ദിൽ നിർത്തുമ്പോൾ (جَانٌّ · حُبًّا جَمًّا)"
                },
                "badgeAr": "جَانٌّ · فَطَلٌّ",
                "detail": {
                  "en": "In جَانٌّ (Ar-Rahman 55:39): hold 6 counts (Madd Lazim Kalimi Muthaqqal) THEN hold closing نّ with full 2-count Ghunnah!",
                  "ml": "جَانٌّ എന്നതിൽ 6 ഹറകത്ത് മദ്ദ് ലാസിം നീട്ടിയ ശേഷം അവസാനം നൂനിൽ 2 ഹറകത്ത് ഗുന്നത്തും നിർബന്ധമാണ്."
                }
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Practice",
              "ml": "ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Masad 111:1",
                  "ml": "അൽ-മസദ് 111:1"
                },
                "arabicText": "تَبَّتْ يَدَا أَبِي لَهَبٍ وَتَبَّ",
                "ruleNote": {
                  "en": "Ending on وَتَبَّ demonstrates a doubled بّ stopped with firm Nabr and strong Qalqalah.",
                  "ml": "വതബ്ബ എന്നതിൽ അവസാനം ശദ്ദുള്ള ബാഇൽ നിർത്തുമ്പോൾ ശക്തമായ ഖൽഖലത്ത് നൽകണം."
                }
              },
              {
                "surahRef": {
                  "en": "Yunus 10:53",
                  "ml": "യൂനുസ് 10:53"
                },
                "arabicText": "وَيَسْتَنبِئُونَكَ أَحَقٌّ هُوَ ۖ قُلْ إِي وَرَبِّي إِنَّهُ لَحَقٌّ",
                "ruleNote": {
                  "en": "Stopping at لَحَقٌّ closes on doubled قّ with emphasized heavy Qalqalah.",
                  "ml": "ലഹഖ്ഖുൻ എന്നതിൽ നിർത്തുമ്പോൾ ശദ്ദുള്ള ഖാഫിന് വ്യക്തമായ ഖൽഖലത്ത് നൽകുക."
                }
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_12",
    "unitNumber": 12,
    "title": {
      "en": "Waqf Traffic-Light Guide, Special Readings & 7 Alifs",
      "ml": "വഖ്ഫ് ചിഹ്നങ്ങൾ, ഇമാല/ഇശ്മാം/തസ്ഹീൽ & 7 അലിഫുകൾ"
    },
    "subtitle": {
      "en": "Pause Etiquette, Hafs Special Recitations & Seven Alifs Table",
      "ml": "ട്രാഫിക് ലൈറ്റ് വഖ്ഫ്, പ്രത്യേക പാരായണങ്ങൾ & ഏഴ് അലിഫുകൾ"
    },
    "arabicTitle": "عَلَامَاتُ الوَقْفِ وَالأَلِفَاتُ السَّبْعَةُ",
    "pagesRange": "259–295",
    "accentLight": "#B45309",
    "accentDark": "#FFB74D",
    "lessons": [
      {
        "id": "ttq_l30",
        "lessonNumber": 31,
        "title": {
          "en": "Waqf Signs & Traffic-Light Pause Guide",
          "ml": "വഖ്ഫ് ചിഹ്നങ്ങളും ട്രാഫിക്-ലൈറ്റ് ഗൈഡും"
        },
        "subtitle": {
          "en": "Must Stop (مـ), Never Stop (لا), Permissible (ج), Awla & Mu'anaqah",
          "ml": "നിർബന്ധം (مـ), നിഷിദ്ധം (لا), അനുവദനീയം (ج), സക്ത (س), മുആനഖ (∴ ∴)"
        },
        "arabicTitle": "عَلَامَاتُ الوَقْفِ فِي المُصْحَفِ",
        "pagesRef": "273–276",
        "accentLight": "#B45309",
        "accentDark": "#FFB74D",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/waqf_traffic_light.png",
            "title": {
              "en": "Traffic-Light Waqf Chart",
              "ml": "ട്രാഫിക്-ലൈറ്റ് വഖ്ഫ് ഗൈഡ്"
            },
            "caption": {
              "en": "Visual guide mapping Quranic pause symbols from Mandatory Stop (Red مـ) through Optional (ج) to Do Not Stop (Green لا). Note: always follow both the Arabic symbol and text meaning.",
              "ml": "ഖുർആനിലെ വഖ്ഫ് ചിഹ്നങ്ങൾ എളുപ്പത്തിൽ ഓർക്കാനുള്ള ട്രാഫിക്-ലൈറ്റ് ചിത്രം."
            },
            "labels": [
              {
                "en": "● RED — مـ (Waqf Lazim): MUST STOP! Continuing alters intended meaning.",
                "ml": "● ചുവപ്പ് — مـ (വഖ്ഫ് ലാസിം): നിർബന്ധമായും നിർത്തണം; തുടർന്നാൽ അർത്ഥം മാറാം."
              },
              {
                "en": "● AMBER — قلى (Stop Better) · ج (Either Allowed) · صلى (Continue Better)",
                "ml": "● മഞ്ഞ — قلى (നിർത്തൽ ഉത്തമം) · ج (രണ്ടും സമം) · صلى (ചേർക്കൽ ഉത്തമം)"
              },
              {
                "en": "● GREEN — لا (Waqf Mamnoo'): DON'T STOP! Stopping breaks meaning (restart slightly back if out of breath).",
                "ml": "● പച്ച — لا (നിർത്തരുത്): ഇവിടെ നിർത്താതെ തുടർന്ന് ഓതുക (ശ്വാസം മുട്ടിയാൽ അല്പം പിന്നിൽ നിന്ന് എടുക്കുക)."
              },
              {
                "en": "● SPECIAL — س (Saktah: brief breathless pause) · ∴ ∴ (Mu'anaqah: stop at ONE of the two marks, never both).",
                "ml": "● പ്രത്യേകം — س (സക്ത: ശ്വാസം വിടാതെ നിമിഷനേരം നിർത്തുക) · ∴ ∴ (മുആനഖ: രണ്ട് സ്ഥലങ്ങളിൽ ഒന്നിൽ മാത്രം നിർത്തുക)."
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Interactive Waqf Symbol Reference Matrix",
              "ml": "വഖ്ഫ് ചിഹ്നങ്ങളുടെ വിശദമായ പട്ടിക"
            },
            "leftTitle": {
              "en": "Symbol & Arabic Name",
              "ml": "ചിഹ്നവും പേരും"
            },
            "rightTitle": {
              "en": "Recitation Action",
              "ml": "പാരായണ രീതി"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Mandatory Stop",
                  "ml": "നിർബന്ധ വഖ്ഫ്"
                },
                "leftValue": {
                  "en": "Waqf Lazim (الوَقْفُ اللَّازِم)",
                  "ml": "വഖ്ഫ് ലാസിം"
                },
                "rightValue": {
                  "en": "Stop here cleanly and restart on the next word.",
                  "ml": "നിർബന്ധമായും നിർത്തി അടുത്ത വാക്കിൽ നിന്ന് തുടങ്ങുക."
                },
                "leftAr": "مـ / ۘ",
                "rightAr": "إِنَّمَا يَسْتَجِيبُ الَّذِينَ يَسْمَعُونَ ۘ"
              },
              {
                "aspect": {
                  "en": "Prohibited Stop",
                  "ml": "നിഷിദ്ധ വഖ്ഫ്"
                },
                "leftValue": {
                  "en": "Waqf Mamnoo' (الوَقْفُ المَمْنُوع)",
                  "ml": "വഖ്ഫ് മംനൂഅ്"
                },
                "rightValue": {
                  "en": "Do NOT stop inside an ayah at لا (except at an ayah-end marker).",
                  "ml": "ആയത്തിന്റെ ഇടയിൽ നിർത്തരുത്; ശ്വാസം മുട്ടിയാൽ പിന്നിൽ നിന്ന് എടുക്കുക."
                },
                "leftAr": "لا",
                "rightAr": "الَّذِينَ تَتَوَفَّاهُمُ الْمَلَائِكَةُ طَيِّبِينَ ۙ"
              },
              {
                "aspect": {
                  "en": "Permissible / Preferred",
                  "ml": "അനുവദനീയം / ഉത്തമം"
                },
                "leftValue": {
                  "en": "ج (Equal) · قلى (Stop Better) · صلى (Link Better)",
                  "ml": "ج (സമം) · قلى (നിർത്തൽ ഉത്തമം) · صلى (ചേർക്കൽ ഉത്തമം)"
                },
                "rightValue": {
                  "en": "Both stopping & continuing are valid; honor preferred direction when breath allows.",
                  "ml": "നിർത്തലും ചേർക്കലും അനുവദനീയം; قلى-ൽ നിർത്തലും صلى-ൽ ചേർക്കലും ഉത്തമം."
                },
                "leftAr": "ج · قلى · صلى",
                "rightAr": "قُل رَّبِّي أَعْلَمُ بِعِدَّتِهِم ۗ"
              },
              {
                "aspect": {
                  "en": "Paired Dots (Mu'anaqah)",
                  "ml": "മുആനഖ (∴ ∴)"
                },
                "leftValue": {
                  "en": "Waqf al-Mu'anaqah (المُعَانَقَة)",
                  "ml": "വഖ്ഫ് അൽ-മുആനഖ"
                },
                "rightValue": {
                  "en": "Stop at the 1st mark OR the 2nd mark — never both!",
                  "ml": "ആദ്യത്തേതിലോ രണ്ടാമത്തേതിലോ ഒന്നിൽ മാത്രം നിർത്തുക — രണ്ടിലും നിർത്തരുത്."
                },
                "leftAr": "ۛ ... ۛ (∴ ... ∴)",
                "rightAr": "ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l31",
        "lessonNumber": 32,
        "title": {
          "en": "Special Hafs Readings: Imalah, Ishmam, Tasheel & Saktah",
          "ml": "പ്രത്യേക പാരായണങ്ങൾ: ഇമാല, ഇശ്മാം, തസ്ഹീൽ & സക്ത"
        },
        "subtitle": {
          "en": "مَجْر۪يهَا (11:41), تَأْمَنَّا (12:11), ءَا۬عْجَمِيٌّ (41:44) & 4 Mandatory Saktahs",
          "ml": "ഹഫ്സ് ഖിറാഅത്തിലെ അപൂർവ്വ പാരായണ നിയമങ്ങളും ചുണ്ട് ചിത്രവും"
        },
        "arabicTitle": "الإِمَالَةُ وَالإِشْمَامُ وَالتَّسْهِيلُ وَالسَّكْتُ",
        "pagesRef": "259–272",
        "accentLight": "#B45309",
        "accentDark": "#FFB74D",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/ishmam_lip_diagram.png",
            "title": {
              "en": "Visual Lip Posture During Ishmam",
              "ml": "ഇശ്മാം സമയത്തെ ചുണ്ടുകളുടെ ആകൃതി"
            },
            "caption": {
              "en": "Ishmam (الإِشْمَام) means silently rounding the lips forward as if pronouncing Dammah without producing any vowel sound—visible to onlookers only.",
              "ml": "ശബ്ദമുണ്ടാക്കാതെ ളമ്മിന്റെ രൂപത്തിൽ ചുണ്ടുകൾ മുന്നോട്ട് കൂർപ്പിച്ചു കാണിക്കുന്നതാണ് ഇശ്മാം (കാണുന്നവർക്ക് മാത്രം മനസ്സിലാകുന്നത്)."
            },
            "labels": [
              {
                "en": "In Yusuf 12:11 (لَا تَأْمَنَّا): during the 2-count Ghunnah of نّ, gently round lips once to signal the omitted Dammah (from تَأْمَنُنَا).",
                "ml": "സൂറത്ത് യൂസുഫ് 12:11-ൽ (لَا تَأْمَنَّا) 2 ഹറകത്ത് ഗുന്നത്തിനിടയിൽ ചുണ്ടുകൾ വട്ടത്തിൽ കൂർപ്പിക്കുക."
              },
              {
                "en": "General Waqf Ishmam: also optionally shown immediately after stopping with Sukoon on any Dammah-ending word (like الرَّحِيمُ / نَسْتَعِينُ).",
                "ml": "പൊതുവായ വഖ്ഫ്: ളമ്മോടെ അവസാനിക്കുന്ന വാക്കുകളിൽ (نَسْتَعِينُ) സുകൂനാക്കി നിർത്തിയ ഉടൻ ചുണ്ടുകൾ കൂർപ്പിച്ച് ഇശ്മാം ചെയ്യാം."
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "All 4 Special Hafs 'an 'Asim Recitations",
              "ml": "ഹഫ്സ് ഖിറാഅത്തിലെ 4 പ്രത്യേക പാരായണ നിയമങ്ങൾ"
            },
            "leftTitle": {
              "en": "Phenomenon & Only/Key Word",
              "ml": "നിയമവും പദവും"
            },
            "rightTitle": {
              "en": "Exact Articulation Method",
              "ml": "ഉച്ചാരണ രീതി"
            },
            "rows": [
              {
                "aspect": {
                  "en": "1. Imalah (الإِمَالَة)",
                  "ml": "1. ഇമാല (ചരിച്ചോതൽ)"
                },
                "leftValue": {
                  "en": "Hud 11:41 (ONLY instance in Hafs)",
                  "ml": "ഹൂദ് 11:41 (ഹഫ്സിൽ ഇവിടെ മാത്രം)"
                },
                "rightValue": {
                  "en": "Tilt Fathah halfway toward Kasrah & Alif toward Ya (\"maj-ree-ha\" blended between \"aa\" & \"ee\"), making Raa LIGHT.",
                  "ml": "ഫത്ഹിനെ കസ്റിലേക്കും അലിഫിനെ യാഇലേക്കും ചരിച്ച് (ഏകദേശം \"മജ്റേഹാ\" പോലെ) നേർത്ത റാഓടെ ഓതുക."
                },
                "leftAr": "بِسْمِ اللَّهِ مَجْر۪يهَا وَمُرْسَاهَا"
              },
              {
                "aspect": {
                  "en": "2. Ishmam / Rawm (الإِشْمَام)",
                  "ml": "2. ഇശ്മാം / റൗം"
                },
                "leftValue": {
                  "en": "Yusuf 12:11 (لَا تَأْمَنَّا)",
                  "ml": "യൂസുഫ് 12:11 (لَا تَأْمَنَّا)"
                },
                "rightValue": {
                  "en": "Round lips silently during نّ Ghunnah (Ishmam), OR recite a faint quick 1/3 Dammah before نّ (Rawm).",
                  "ml": "ഗുന്നത്തിനിടയിൽ ശബ്ദമില്ലാതെ ചുണ്ട് കൂർപ്പിക്കുക (ഇശ്മാം), അല്ലെങ്കിൽ നേർത്ത ളമ്മോടെ ഓതുക (റൗം)."
                },
                "leftAr": "مَا لَكَ لَا تَأْمَنَّا عَلَىٰ يُوسُفَ"
              },
              {
                "aspect": {
                  "en": "3. Tasheel (التَّسْهِيل)",
                  "ml": "3. തസ്ഹീൽ (ലഘൂകരണം)"
                },
                "leftValue": {
                  "en": "Fussilat 41:44 (ءَا۬عْجَمِيٌّ)",
                  "ml": "ഫുസ്സിലത് 41:44 (ءَا۬عْجَمِيٌّ)"
                },
                "rightValue": {
                  "en": "Pronounce 1st Hamza clearly, then soften 2nd Hamza smoothly between Hamza and Alif (no \"h\", no full glottal stop).",
                  "ml": "ആദ്യ ഹംസ വ്യക്തമായി ഉച്ചരിച്ച്, രണ്ടാമത്തെ ഹംസയെ ഹംസയ്ക്കും അലിഫിനും ഇടയിൽ മൃദുവായി (\"ഹ\" ആക്കാതെ) ഉച്ചരിക്കുക."
                },
                "leftAr": "ءَا۬عْجَمِيٌّ وَعَرَبِيٌّ"
              },
              {
                "aspect": {
                  "en": "4. Saktah (السَّكْت)",
                  "ml": "4. സക്ത (ശ്വാസരഹിത വിരാമം)"
                },
                "leftValue": {
                  "en": "4 Obligatory Places (plus optional 69:28)",
                  "ml": "4 നിർബന്ധ സ്ഥലങ്ങൾ"
                },
                "rightValue": {
                  "en": "Pause ~2 counts WITHOUT taking a breath: (1) عِوَجَا ۜ قَيِّمًا 18:1–2 · (2) مَرْقَدِنَا ۜ هَٰذَا 36:52 · (3) مَنْ ۜ رَاقٍ 75:27 · (4) بَلْ ۜ رَانَ 83:14.",
                  "ml": "ശ്വാസം എടുക്കാതെ 2 ഹറകത്ത് അളവിൽ നിർത്തി തുടരുക: عِوَجَا ۜ · مَرْقَدِنَا ۜ · مَنْ ۜ رَاقٍ · بَلْ ۜ رَانَ."
                },
                "leftAr": "عِوَجَا ۜ · مَرْقَدِنَا ۜ · مَنْ ۜ رَاقٍ · بَلْ ۜ رَانَ"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l32",
        "lessonNumber": 33,
        "title": {
          "en": "The Seven Alifs (الأَلِفَاتُ السَّبْعَةُ) & Silent Circles",
          "ml": "ഏഴ് അലിഫുകളും (الأَلِفَاتُ السَّبْعَةُ) ശൂന്യ ചിഹ്നങ്ങളും"
        },
        "subtitle": {
          "en": "Pronounced at Pause, Dropped When Continuing · طُوًى & أُولَٰئِكَ",
          "ml": "നിർത്തുമ്പോൾ നീട്ടുകയും ചേർക്കുമ്പോൾ വീഴുകയും ചെയ്യുന്ന 7 പദങ്ങൾ"
        },
        "arabicTitle": "الأَلِفَاتُ السَّبْعَةُ وَالصِّفْرُ",
        "pagesRef": "268–269 · 284–295",
        "accentLight": "#B45309",
        "accentDark": "#FFB74D",
        "blocks": [
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive Guide: The 7 Alifs in Hafs 'an 'Asim",
              "ml": "ഏഴ് അലിഫുകൾ (ഓരോ പദത്തിലും തൊട്ട് നിയമം കാണുക)"
            },
            "subtitle": {
              "en": "Marked with an upright oval circle (۟) — kept 2 counts at Waqf, omitted in Wasl",
              "ml": "നീണ്ട വൃത്ത ചിഹ്നം (۟): നിർത്തുമ്പോൾ 2 ഹറകത്ത് നീട്ടണം, ചേർത്ത് ഓതുമ്പോൾ നീട്ടില്ല"
            },
            "letters": [
              {
                "letterAr": "أَنَا",
                "nameAr": "أَنَا (في كلّ القرآن)",
                "tone": "conditional",
                "category": {
                  "en": "Alif 1 · Pronounced at Waqf ONLY",
                  "ml": "അലിഫ് 1 · നിർത്തുമ്പോൾ മാത്രം നീട്ടുക"
                },
                "note": {
                  "en": "Pronounced أَنَا (2 counts) when stopping; dropped to short أَنَ when continuing (except when followed by Hamza in some recitations — Hafs keeps it short in Wasl).",
                  "ml": "നിർത്തുമ്പോൾ أَنَا എന്ന് 2 ഹറകത്ത് നീട്ടണം; ചേർത്ത് ഓതുമ്പോൾ أَنَ എന്ന് ഹ്രസ്വമായി ഓതണം."
                },
                "exampleAr": "وَلَا أَنَا عَابِدٌ مَّا عَبَدتُّمْ"
              },
              {
                "letterAr": "لَٰكِنَّا",
                "nameAr": "لَّٰكِنَّا (الكهف ١٨:٣٨)",
                "tone": "conditional",
                "category": {
                  "en": "Alif 2 · Pronounced at Waqf ONLY",
                  "ml": "അലിഫ് 2 · നിർത്തുമ്പോൾ മാത്രം നീട്ടുക"
                },
                "note": {
                  "en": "Originally لَٰكِنْ أَنَا: in Wasl read as لَّٰكِنَّ هُوَ اللَّهُ (short); at Waqf lengthen final Alif 2 counts.",
                  "ml": "ചേർത്ത് ഓതുമ്പോൾ ലാകിന്ന ഹുവ എന്ന് ഹ്രസ്വമായും നിർത്തുമ്പോൾ ലാകിന്നാ എന്ന് നീട്ടിയും ഓതുക."
                },
                "exampleAr": "لَّٰكِنَّا هُوَ اللَّهُ رَبِّي"
              },
              {
                "letterAr": "الظُّنُونَا",
                "nameAr": "الظُّنُونَا (الأحزاب ٣٣:١٠)",
                "tone": "conditional",
                "category": {
                  "en": "Alif 3 · Pronounced at Waqf ONLY",
                  "ml": "അലിഫ് 3 · നിർത്തുമ്പോൾ മാത്രം നീട്ടുക"
                },
                "note": {
                  "en": "Stop on الظُّنُونَا with 2-count Alif; continue as الظُّنُونَ هُنَالِكَ without Alif.",
                  "ml": "നിർത്തുമ്പോൾ അള്-ളുനൂനാ; ചേർത്ത് ഓതുമ്പോൾ അള്-ളുനൂന ഹുനാലിക."
                },
                "exampleAr": "وَتَظُنُّونَ بِاللَّهِ الظُّنُونَا ۝ هُنَالِكَ"
              },
              {
                "letterAr": "الرَّسُولَا",
                "nameAr": "الرَّسُولَا (الأحزاب ٣٣:٦٦)",
                "tone": "conditional",
                "category": {
                  "en": "Alif 4 · Pronounced at Waqf ONLY",
                  "ml": "അലിഫ് 4 · നിർത്തുമ്പോൾ മാത്രം നീട്ടുക"
                },
                "note": {
                  "en": "At ayah end (Waqf): الرَّسُولَا (2 counts); when joining to 33:67: الرَّسُولَ وَقَالُوا.",
                  "ml": "ആയത്തിന്റെ അറ്റത്ത് നിർത്തുമ്പോൾ അർറസൂലാ; ചേർക്കുമ്പോൾ അർറസൂല."
                },
                "exampleAr": "أَطَعْنَا اللَّهَ وَأَطَعْنَا الرَّسُولَا"
              },
              {
                "letterAr": "السَّبِيلَا",
                "nameAr": "السَّبِيلَا (الأحزاب ٣٣:٦٧)",
                "tone": "conditional",
                "category": {
                  "en": "Alif 5 · Pronounced at Waqf ONLY",
                  "ml": "അലിഫ് 5 · നിർത്തുമ്പോൾ മാത്രം നീട്ടുക"
                },
                "note": {
                  "en": "At ayah end (Waqf): السَّبِيلَا (2 counts); when joining to 33:68: السَّبِيلَ رَبَّنَا.",
                  "ml": "നിർത്തുമ്പോൾ അസ്സബീലാ; അടുത്ത ആയത്തുമായി ചേർക്കുമ്പോൾ അസ്സബീല."
                },
                "exampleAr": "فَأَضَلُّونَا السَّبِيلَا ۝ رَبَّنَا"
              },
              {
                "letterAr": "سَلَاسِلَا",
                "nameAr": "سَلَاسِلَا (الإنسان ٧٦:٤)",
                "tone": "heavy",
                "category": {
                  "en": "Alif 6 · Two Allowed Waqf Ways",
                  "ml": "അലിഫ് 6 · നിർത്തുമ്പോൾ 2 രീതി അനുവദനീയം"
                },
                "note": {
                  "en": "In Wasl: سَلَاسِلَ وَأَغْلَالًا (no Alif). At Waqf in Hafs, BOTH سَلَاسِلْ (Sukoon) and سَلَاسِلَا (with Alif) are permitted!",
                  "ml": "ചേർക്കുമ്പോൾ അലിഫ് ഇല്ല (സലാസില). നിർത്തുമ്പോൾ سَلَاسِلْ എന്നോ سَلَاسِلَا എന്നോ ഓതാം."
                },
                "exampleAr": "إِنَّا أَعْتَدْنَا لِلْكَافِرِينَ سَلَاسِلَا وَأَغْلَالًا"
              },
              {
                "letterAr": "قَوَارِيرَا",
                "nameAr": "قَوَارِيرَا (الإنسان ٧٦:١٥ vs ١٦)",
                "tone": "heavy",
                "category": {
                  "en": "Alif 7 · Ayah 15 Only (Not 16!)",
                  "ml": "അലിഫ് 7 · ആയത്ത് 15 മാത്രം (16-ലില്ല)"
                },
                "note": {
                  "en": "End of 76:15 keeps Alif at Waqf (قَوَارِيرَا), dropped in Wasl. The SECOND قَوَارِيرَ in 76:16 drops Alif in BOTH Waqf (قَوَارِيرْ) & Wasl!",
                  "ml": "76:15 അവസാനം നിർത്തുമ്പോൾ ഖവാരീറാ എന്ന് നീട്ടും. എന്നാൽ 76:16-ലെ രണ്ടാമത്തെ قَوَارِيرَ നിർത്തുമ്പോഴും ചേർക്കുമ്പോഴും നീട്ടില്ല (നിർത്തുമ്പോൾ قَوَارِيرْ)."
                },
                "exampleAr": "كَانَتْ قَوَارِيرَا ۝ قَوَارِيرَ مِن فِضَّةٍ"
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Round Zero (ْ) vs. Upright Oval Zero (۟) & Special Nouns",
              "ml": "വട്ട പൂജ്യവും (الصفر المستدير) നീണ്ട പൂജ്യവും (الصفر المستطيل)"
            },
            "leftTitle": {
              "en": "Round Zero (ْ) — Always Silent",
              "ml": "വട്ട ചിഹ്നം — എപ്പോഴും നിശ്ശബ്ദം"
            },
            "rightTitle": {
              "en": "Oval Zero (۟) — Kept at Pause Only",
              "ml": "നീണ്ട വൃത്തം — നിർത്തുമ്പോൾ മാത്രം"
            },
            "rows": [
              {
                "aspect": {
                  "en": "Rule",
                  "ml": "നിയമം"
                },
                "leftValue": {
                  "en": "Written in script (e.g. Waw in أُولَٰئِكَ, Alif in قَالُوا) but NEVER pronounced in Wasl or Waqf.",
                  "ml": "നിർത്തുമ്പോഴും ചേർക്കുമ്പോഴും ഉച്ചരിക്കാത്ത അക്ഷരത്തിന് മുകളിൽ വരുന്നു."
                },
                "rightValue": {
                  "en": "Written on the 7 Alifs: dropped in continuous reading (Wasl) and pronounced 2 counts at pause (Waqf).",
                  "ml": "ഏഴ് അലിഫുകളിൽ വരുന്നു: ചേർക്കുമ്പോൾ വീഴും, നിർത്തുമ്പോൾ 2 ഹറകത്ത് നീട്ടും."
                },
                "leftAr": "أُولَٰئِكَ · سَأُورِيكُمْ · أَفَإِن مَّاتَ",
                "rightAr": "أَنَا · لَٰكِنَّا · الظُّنُونَا · الرَّسُولَا"
              },
              {
                "aspect": {
                  "en": "Pause on طُوًى",
                  "ml": "طُوًى നിർത്തുമ്പോൾ"
                },
                "leftValue": {
                  "en": "In Wasl: pronounce Tanween (طُوَن).",
                  "ml": "ചേർത്ത് ഓതുമ്പോൾ തൻവീൻ ഉച്ചരിക്കും."
                },
                "rightValue": {
                  "en": "At Waqf: Alif Maqsurah turns into 2-count Madd 'Iwad -> طُوَا!",
                  "ml": "നിർത്തുമ്പോൾ 2 ഹറകത്ത് മദ്ദ് ഇവളായി (طُوَا) ഉച്ചരിക്കും."
                },
                "leftAr": "بِالْوَادِ الْمُقَدَّسِ طُوًى",
                "rightAr": "طُوًى -> طُوَا (مد عوض)"
              }
            ]
          }
        ]
      }
    ]
  },
  {
    "id": "ttq_unit_13",
    "unitNumber": 13,
    "title": {
      "en": "Idgham Relations, Sifat & Complete Makharij Atlas",
      "ml": "ഇദ്ഗാം ബന്ധങ്ങൾ, സിഫാത്ത് & പൂർണ്ണ മഖ്റജ് അറ്റ്‌ലസ്"
    },
    "subtitle": {
      "en": "Mutamathilayn/Mutajanisayn/Mutaqaribayn, Sifat al-Huruf & Tongue/Lip Anatomy",
      "ml": "അക്ഷരബന്ധങ്ങൾ, അക്ഷര ഗുണങ്ങൾ (സിഫാത്ത്) & സമ്പൂർണ്ണ മഖ്റജ് അറ്റ്‌ലസ്"
    },
    "arabicTitle": "عَلَاقَاتُ الحُرُوفِ وَالصِّفَاتُ وَالمَخَارِجُ",
    "pagesRange": "296–342",
    "accentLight": "#0B7A43",
    "accentDark": "#4CD994",
    "lessons": [
      {
        "id": "ttq_l33",
        "lessonNumber": 34,
        "title": {
          "en": "Letter Relations: Mutamathilayn, Mutajanisayn & Mutaqaribayn",
          "ml": "അക്ഷരബന്ധങ്ങൾ: മുതമാസിലൈൻ, മുതജാനിസൈൻ & മുതഖാരിബൈൻ"
        },
        "subtitle": {
          "en": "Why Letters Merge (Idgham) Across Identical, Shared-Place & Close Letters",
          "ml": "ഒരേ മഖ്റജിലും അടുത്ത മഖ്റജിലുമുള്ള അക്ഷരങ്ങളുടെ ലയന നിയമങ്ങൾ"
        },
        "arabicTitle": "المُتَمَاثِلَانِ وَالمُتَجَانِسَانِ وَالمُتَقَارِبَانِ",
        "pagesRef": "296–303",
        "accentLight": "#0B7A43",
        "accentDark": "#4CD994",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/idgham_analogy.png",
            "title": {
              "en": "Linguistic Meaning of Idgham",
              "ml": "ഇദ്ഗാമിന്റെ ഭാഷാർത്ഥ ഉദാഹരണങ്ങൾ"
            },
            "caption": {
              "en": "Literally \"insertion\" (الإدخال) — just as a bridle is inserted into a horse's mouth or a sword into its sheath, the first unvoweled consonant merges completely into the second voweled one.",
              "ml": "അകത്തേക്ക് പ്രവേശിപ്പിക്കുക എന്നാണ് ഇദ്ഗാമിന്റെ അർത്ഥം — കടിഞ്ഞാൺ കുതിരയുടെ വായിലും വാൾ ഉറയിലും പ്രവേശിക്കുന്നത് പോലെ ആദ്യ അക്ഷരം രണ്ടാമത്തേതിലേക്ക് ലയിക്കുന്നു."
            }
          },
          {
            "kind": "comparison",
            "title": {
              "en": "Three Letter-Relation Categories of Idgham",
              "ml": "മൂന്ന് തരം അക്ഷരലയന നിയമങ്ങൾ"
            },
            "leftTitle": {
              "en": "Category & Definition",
              "ml": "വിഭാഗവും നിർവ്വചനവും"
            },
            "rightTitle": {
              "en": "Quranic Pairs & How Read",
              "ml": "ഉദാഹരണങ്ങളും വായനാരീതിയും"
            },
            "rows": [
              {
                "aspect": {
                  "en": "1. Mutamathilayn (المُتَمَاثِلَان)",
                  "ml": "1. മുതമാസിലൈൻ (സമാന അക്ഷരങ്ങൾ)"
                },
                "leftValue": {
                  "en": "Identical Makhraj & identical Sifat (e.g. دْ + دَ, لْ + لَ, كْ + كُ). Exception: Madd letters (فِي يَوْمٍ) NEVER merge!",
                  "ml": "മഖ്റജും സ്വഭാവവും ഒന്നുതന്നെയായ രണ്ട് അക്ഷരങ്ങൾ. (മദ്ദ് അക്ഷരങ്ങളിൽ ഇദ്ഗാം പാടില്ല: فِي يَوْمٍ)."
                },
                "rightValue": {
                  "en": "Always merge completely (read with a single Shaddah).",
                  "ml": "പൂർണ്ണമായി ലയിപ്പിച്ച് ശദ്ദോടെ ഓതുക."
                },
                "leftAr": "دْ+دَ · لْ+لَ · كْ+كُ",
                "rightAr": "وَقَد دَّخَلُوا · بَل لَّا · يُدْرِككُّمُ · يُكْرِههُّنَّ"
              },
              {
                "aspect": {
                  "en": "2. Mutajanisayn (المُتَجَانِسَان)",
                  "ml": "2. മുതജാനിസൈൻ (ഒരേ മഖ്റജ്)"
                },
                "leftValue": {
                  "en": "SAME Makhraj, different Sifat (ط د ت · ظ ذ ث · ب م).",
                  "ml": "ഒരേ മഖ്റജിൽ നിന്ന് വരുന്ന വ്യത്യസ്ത സ്വഭാവമുള്ള അക്ഷരങ്ങൾ."
                },
                "rightValue": {
                  "en": "Full merge except طْ -> ت (أَحَطتُ, بَسَطتَّ), which is INCOMPLETE Idgham keeping heavy Isti'la without Qalqalah!",
                  "ml": "പൂർണ്ണ ഇദ്ഗാം വരും; എന്നാൽ طْ -> ت (بَسَطتَّ) എന്നിടത്ത് ത്വാഇന്റെ കനം നിലനിർത്തിയുള്ള അപൂർണ്ണ ഇദ്ഗാം."
                },
                "leftAr": "دْ->ت · تْ->د/ط · ذْ->ظ · ثْ->ذ · بْ->م",
                "rightAr": "قَد تَّبَيَّنَ · إِذ ظَّلَمْتُمْ · يَلْهَث ذَّٰلِكَ · ارْكَب مَّعَنَا · بَسَطتَّ"
              },
              {
                "aspect": {
                  "en": "3. Mutaqaribayn (المُتَقَارِبَان)",
                  "ml": "3. മുതഖാരിബൈൻ (അടുത്ത മഖ്റജ്)"
                },
                "leftValue": {
                  "en": "Close Makhraj & close Sifat (لْ -> ر and قْ -> ك).",
                  "ml": "മഖ്റജും സ്വഭാവവും അടുത്തുനിൽക്കുന്ന അക്ഷരങ്ങൾ."
                },
                "rightValue": {
                  "en": "قُل رَّبِّ merges Lam completely (قُرَّبِّ); أَلَمْ نَخْلُقكُّم allows complete merge (preferred) or partial.",
                  "ml": "قُل رَّبِّ പൂർണ്ണ ഇദ്ഗാം; نَخْلُقكُّم പൂർണ്ണ ഇദ്ഗാമാണ് (കഫ് ശദ്ദായി) പ്രബലം."
                },
                "leftAr": "لْ->ر · قْ->ك",
                "rightAr": "قُل رَّبِّ -> قُرَّبِّ · أَلَمْ نَخْلُقكُّم"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l34",
        "lessonNumber": 35,
        "title": {
          "en": "Makharij Atlas I: Back, Middle & Edges of the Tongue",
          "ml": "മഖ്റജ് അറ്റ്‌ലസ് 1: നാവിന്റെ പിൻഭാഗം, മധ്യം & പാർശ്വങ്ങൾ"
        },
        "subtitle": {
          "en": "Anatomical Cross-Sections & Dental Maps for ق ك · ج ش ي · ض ل",
          "ml": "നാവിന്റെ പിൻ-മധ്യ-പാർശ്വ ഭാഗങ്ങളുടെ ശാസ്ത്രീയ ചിത്രങ്ങളും ശുദ്ധ മലയാളവും"
        },
        "arabicTitle": "أَقْصَى اللِّسَانِ وَوَسَطُهُ وَحَافَتَاهُ",
        "pagesRef": "304–326",
        "accentLight": "#0B7A43",
        "accentDark": "#4CD994",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_kaf.png",
            "title": {
              "en": "Deep Tongue Articulation (أَقْصَى اللِّسَان — ق & ك)",
              "ml": "നാവിന്റെ പിൻഭാഗം (അഖ്സ്വൽ ലിസാൻ: ق & ك)"
            },
            "caption": {
              "en": "Cross-section showing the back of the tongue rising toward the junction of the soft and hard palate.",
              "ml": "നാവിന്റെ പിൻഭാഗം മേൽ അണ്ണാക്കിന്റെ പിൻഭാഗത്തോട് ചേർന്ന് ق, ك അക്ഷരങ്ങൾ ഉച്ചരിക്കുന്ന ശരീരശാസ്ത്ര ചിത്രം."
            },
            "labels": [
              {
                "en": "ق (Qaf): Deepest back of tongue + soft fleshy palate (near uvula). Heavy Isti'la & Qalqalah.",
                "ml": "ق (ഖാഫ്): ചെറുനാവിനരികിലുള്ള മൃദുവായ അണ്ണാക്കിൽ തട്ടുന്നു (കനവും ഖൽഖലത്തുമുള്ളത്)."
              },
              {
                "en": "ك (Kaf): Just forward of ق where soft and hard palate meet. Light with gentle Hams release.",
                "ml": "ك (കാഫ്): ഖാഫിനേക്കാൾ അല്പം മുന്നിലായി ഖരവും മൃദുവുമായ അണ്ണാക്കുകൾ ചേരുന്നിടത്ത് നിന്ന് (നേർമ)."
              }
            ]
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_wasat_jeem.png",
            "title": {
              "en": "Middle Tongue Articulation (وَسَطُ اللِّسَان — ج ش ي)",
              "ml": "നാവിന്റെ മധ്യഭാഗം (വസത്തുൽ ലിസാൻ: ج ش ي)"
            },
            "caption": {
              "en": "Sagittal cross-section for the Shajariyyah letters (ج, ش, and non-Madd ي) articulated between the middle of the tongue and middle of the hard palate.",
              "ml": "നാവിന്റെ മധ്യഭാഗം മേൽ അണ്ണാക്കിന്റെ മധ്യഭാഗവുമായി ചേരുന്നിടത്ത് നിന്ന് ج, ش, മദ്ദല്ലാത്ത ي എന്നിവ പുറപ്പെടുന്നു."
            },
            "labels": [
              {
                "en": "ج (Jeem): Firm closure with middle palate (no breathiness); Qalqalah when sakin.",
                "ml": "ج (ജീം): അണ്ണാക്കിൽ ഉറച്ചു തട്ടി (തടഞ്ഞ്) ശക്തമായി ഉച്ചരിക്കണം."
              },
              {
                "en": "ش (Sheen): Wide spreading air sound (Tafashshi) without protruding lips.",
                "ml": "ش (ശീൻ): ചുണ്ട് കൂർപ്പിക്കാതെ വായു വായിൽ പരത്തി (തഫശ്ശി) ഉച്ചരിക്കുക."
              },
              {
                "en": "ي (Non-Madd Ya): Voweled or Leen ي rises closer to palate cleanly without nasalization.",
                "ml": "ي (മദ്ദല്ലാത്ത യാഅ്): മൂക്കിലേക്ക് ശബ്ദം കയറാതെ മധ്യത്തിൽ നിന്ന് വ്യക്തമായി ഉച്ചരിക്കുക."
              }
            ]
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_hafah_tongue.png",
            "title": {
              "en": "Tongue Edges Zone Map (حَافَةُ اللِّسَان — ض & ل)",
              "ml": "നാവിന്റെ പാർശ്വ മേഖലകൾ (ഹാഫത്തുൽ ലിസാൻ: ض & ل)"
            },
            "caption": {
              "en": "Green band shows the back/side edge (أقصى الحافة — used for ض); yellow band shows the front edge to tip (أدنى الحافة — used for ل).",
              "ml": "പച്ച നിറം: നാവിന്റെ പിൻ-പാർശ്വം (ض-ന് ഉപയോഗിക്കുന്നത്); മഞ്ഞ നിറം: നാവിന്റെ മുൻ-പാർശ്വം (ل-ന് ഉപയോഗിക്കുന്നത്)."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_daad_dental.png",
            "title": {
              "en": "Upper Molar Contact Map for Daad (مَخْرَجُ الضَّادِ)",
              "ml": "ളാദിന്റെ (ض) അണപ്പല്ല് സമ്പർക്ക ഭൂപടം"
            },
            "caption": {
              "en": "Purple squares mark the molar pressure zone along the upper molars (left, right, or both); yellow squares mark light contact without pressing forward.",
              "ml": "നീല/പർപ്പിൾ ചതുരങ്ങൾ: അമർത്തി ഊന്നേണ്ട അണപ്പല്ല് മേഖല; മഞ്ഞ ചതുരങ്ങൾ: സമ്മർദ്ദമില്ലാതെ മൃദുവായി തൊടേണ്ട മുൻഭാഗം."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_lam_dental.png",
            "title": {
              "en": "Upper Gumline Contact Map for Lam (مَخْرَجُ اللَّامِ)",
              "ml": "ലാമിന്റെ (ل) ഊന് സമ്പർക്ക ഭൂപടം"
            },
            "caption": {
              "en": "Yellow markers show the frontmost edge of the tongue touching the upper gum ridge from the first premolar around the front incisors.",
              "ml": "മഞ്ഞ ചതുരങ്ങൾ: നാവിന്റെ അരുവിന്റെ അറ്റം മേലേ മുൻപല്ലു മുതൽ ചിരിപ്പല്ലു വരെയുള്ള ഊനിൽ തട്ടുന്ന സ്ഥാനം."
            }
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 7 Letters: Back, Middle & Edges of Tongue",
              "ml": "നാവിന്റെ പിൻ-മധ്യ-പാർശ്വ അക്ഷരങ്ങൾ (തൊട്ട് പരിശോധിക്കുക)"
            },
            "letters": [
              {
                "letterAr": "ق",
                "nameAr": "قَافْ (أَقْصَى اللِّسَان)",
                "tone": "heavy",
                "category": {
                  "en": "Deepest Tongue + Soft Palate",
                  "ml": "നാവിന്റെ ഏറ്റവും പിൻഭാഗം + മൃദു അണ്ണാക്ക്"
                },
                "note": {
                  "en": "Back of tongue meets soft fleshy palate (uvula region). Heavy Isti'la + Qalqalah when sakin.",
                  "ml": "നാവിന്റെ ഏറ്റവും പിൻഭാഗം ചെറുനാവിനരികിലുള്ള മൃദു അണ്ണാക്കിൽ തട്ടി ഉച്ചരിക്കുന്നു. കനവും ഖൽഖലത്തുമുള്ള അക്ഷരം."
                },
                "exampleAr": "قُلْ هُوَ اللَّهُ أَحَدٌ · يَخْلُقُ"
              },
              {
                "letterAr": "ك",
                "nameAr": "كَافْ (أَقْصَى اللِّسَان)",
                "tone": "light",
                "category": {
                  "en": "Back Tongue + Hard/Soft Palate Junction",
                  "ml": "നാവിന്റെ പിൻഭാഗം + ഖര-മൃദു അണ്ണാക്ക് സംഗമം"
                },
                "note": {
                  "en": "Slightly forward of ق where soft & hard palates meet. Light letter with subtle breath release (Hams) when sakin.",
                  "ml": "ഖാഫിന് അല്പം മുന്നിലായി ഖരവും മൃദുവുമായ അണ്ണാക്കുകൾ ചേരുന്നിടത്ത് നിന്ന്; ശദ്ദും ഹംസും ശ്രദ്ധിക്കുക."
                },
                "exampleAr": "قِبْلَتَكَ · لَكُمْ دِينُكُمْ"
              },
              {
                "letterAr": "ج",
                "nameAr": "جِيمْ (وَسَطُ اللِّسَان)",
                "tone": "light",
                "category": {
                  "en": "Middle Tongue + Middle Palate",
                  "ml": "നാവിന്റെ മധ്യഭാഗം + മേൽ അണ്ണാക്കിന്റെ മധ്യം"
                },
                "note": {
                  "en": "Complete firm closure of middle tongue against middle roof; never soften into English \"zh\" or \"ch\". Qalqalah when sakin.",
                  "ml": "നാവിന്റെ മധ്യഭാഗം മേൽ അണ്ണാക്കിൽ ഉറച്ചു തട്ടണം (ഇംഗ്ലീഷ് Z/Ch പോലെ അയയരുത്). സുകൂനിൽ ഖൽഖലത്ത് ഉണ്ട്."
                },
                "exampleAr": "وَجَعَلْنَا · الفَجْرِ"
              },
              {
                "letterAr": "ش",
                "nameAr": "شِينْ (وَسَطُ اللِّسَان)",
                "tone": "light",
                "category": {
                  "en": "Middle Tongue + Spreading Sound",
                  "ml": "നാവിന്റെ മധ്യം · തഫശ്ശി (വ്യാപിക്കുന്ന ശബ്ദം)"
                },
                "note": {
                  "en": "Middle tongue approaches middle palate leaving a wide channel for air spread (Tafashshi) without over-rounding lips.",
                  "ml": "ചുണ്ടുകൾ അനാവശ്യമായി മുന്നോട്ട് കൂർപ്പിക്കാതെ നാവിന്റെ മധ്യഭാഗത്ത് നിന്ന് വായു പരത്തി (തഫശ്ശി) ഉച്ചരിക്കുക."
                },
                "exampleAr": "الشَّمْسُ · يَشْعُرُونَ"
              },
              {
                "letterAr": "ي",
                "nameAr": "يَاء غَيْر مَدِّيَّة (وَسَطُ اللِّسَان)",
                "tone": "light",
                "category": {
                  "en": "Non-Madd Ya · Middle Tongue",
                  "ml": "മദ്ദല്ലാത്ത യാഅ് · നാവിന്റെ മധ്യം"
                },
                "note": {
                  "en": "Voweled ي or Leen يْ rises higher toward middle palate than Madd يِ, preventing nasalization.",
                  "ml": "ഹറകത്തുള്ള യാഉം ലീൻ യാഉം നാവിന്റെ മധ്യത്തിൽ നിന്ന് മൂക്കിലേക്ക് ശബ്ദം കയറാതെ വ്യക്തമായി ഉച്ചരിക്കണം."
                },
                "exampleAr": "إِيَّاكَ · بَيْتٍ · يَوْمَ"
              },
              {
                "letterAr": "ض",
                "nameAr": "ضَادْ (حَافَةُ اللِّسَان)",
                "tone": "heavy",
                "category": {
                  "en": "Tongue Edge(s) + Upper Molars",
                  "ml": "നാവിന്റെ പാർശ്വം + മേലേ അണപ്പല്ലുകൾ"
                },
                "note": {
                  "en": "Back/side edge of tongue presses against left, right, or both upper molars with Istitalah (gradual forward gliding sound); NO Qalqalah!",
                  "ml": "നാവിന്റെ അരുക് മേലേ അണപ്പല്ലുകളുടെ ഉൾഭാഗത്ത് അമർത്തി നീണ്ടു വരുന്ന (ഇസ്തിത്വാല) ശബ്ദം. ഖൽഖലത്ത് നൽകരുത്."
                },
                "exampleAr": "وَلَا الضَّالِّينَ · أَفَضْتُمْ"
              },
              {
                "letterAr": "ل",
                "nameAr": "لَامْ (أَدْنَى حَافَةِ اللِّسَان)",
                "tone": "conditional",
                "category": {
                  "en": "Front Edge of Tongue + Upper Gums",
                  "ml": "നാവിന്റെ മുന്നറ്റ പാർശ്വം + മേൽ പല്ലിന്റെ ഊന്"
                },
                "note": {
                  "en": "Frontmost edges of tongue to tip touch upper gumline from premolar to premolar. Light generally; heavy only in Allah after Fathah/Dammah.",
                  "ml": "നാവിന്റെ പാർശ്വത്തിന്റെ മുൻഭാഗം മുതൽ അറ്റം വരെ മേലേ ചിരിപ്പല്ലു മുതൽ മുൻപല്ലു വരെയുള്ള ഊനിൽ തട്ടുന്നു."
                },
                "exampleAr": "الْحَمْدُ لِلَّهِ · قَالَ اللَّهُ"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l35",
        "lessonNumber": 36,
        "title": {
          "en": "Makharij Atlas II: Tip of the Tongue (11 Letters)",
          "ml": "മഖ്റജ് അറ്റ്‌ലസ് 2: നാവറ്റത്തെ 11 അക്ഷരങ്ങൾ"
        },
        "subtitle": {
          "en": "Anatomical Comparisons for ن ر · ط د ت · ص س ز · ظ ذ ث",
          "ml": "നാവറ്റം, മേൽ-താഴെ മുൻപല്ലുകൾ, ഊനുകൾ എന്നിവയുടെ താരതമ്യ ചിത്രങ്ങൾ"
        },
        "arabicTitle": "مَخَارِجُ طَرَفِ اللِّسَانِ",
        "pagesRef": "327–336",
        "accentLight": "#0B7A43",
        "accentDark": "#4CD994",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_taraf_tip.png",
            "title": {
              "en": "Tongue Tip Articulation Zone (طَرَفُ اللِّسَانِ)",
              "ml": "നാവറ്റത്തിന്റെ സ്ഥാനം (ത്വറഫുൽ ലിസാൻ)"
            },
            "caption": {
              "en": "The yellow-highlighted tip and blade of the tongue produce 11 Arabic letters across 5 distinct upper-gum and incisor positions.",
              "ml": "മഞ്ഞ നിറത്തിൽ അടയാളപ്പെടുത്തിയ നാവറ്റം വഴി 5 വ്യത്യസ്ത സ്ഥാനങ്ങളിലായി 11 അറബി അക്ഷരങ്ങൾ പുറപ്പെടുന്നു."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_noon_raa.png",
            "title": {
              "en": "Noon (النُّون) vs. Raa (الرَّاء) Sagittal Atlas",
              "ml": "നൂൻ (ن), റാഅ് (ر) എന്നിവയുടെ മഖ്റജ് ചിത്രം"
            },
            "caption": {
              "en": "Left: Noon combines tongue-tip contact on the upper gum ridge with nasal airflow (Khayshum). Right: Raa cups slightly deeper on the ridge without nasalization or excessive trill.",
              "ml": "ഇടത് (ن): നാവറ്റം മേൽ ഊനിൽ തട്ടുന്നതിനോടൊപ്പം മൂക്കിലൂടെയും ശബ്ദം പ്രവഹിക്കുന്നു. വലത് (ر): അല്പം ഉള്ളിലായി വായുവൊഴുക്കോടെ, അമിതമായി വിറപ്പിക്കാതെ ഉച്ചരിക്കുന്നു."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_taa_dal_taa.png",
            "title": {
              "en": "Root of Upper Incisors: د ت vs. Heavy ط",
              "ml": "മേൽ മുൻപല്ലിന്റെ മുരട്: د ت vs കനമുള്ള ط"
            },
            "caption": {
              "en": "Notice on the right diagram how the back of the tongue rises steeply toward the soft palate for heavy ط, while remaining flat for light د and ت.",
              "ml": "വലതുവശത്തെ ط-ൽ നാവിന്റെ പിൻഭാഗം ഉയർന്നുനിൽക്കുന്നതും, ഇടതുവശത്തെ د, ت എന്നിവയിൽ നാവ് താഴ്ന്നിരിക്കുന്നതും ശ്രദ്ധിക്കുക."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_saad_seen_zay.png",
            "title": {
              "en": "Sibilant Letters (حُرُوفُ الصَّفِير): س ز vs. Heavy ص",
              "ml": "വിസിൽ അക്ഷരങ്ങൾ: س ز vs കനമുള്ള ص"
            },
            "caption": {
              "en": "Tip approaches the inner plate of the lower central incisors so whistling air passes cleanly between the upper and lower incisors.",
              "ml": "നാവറ്റം താഴേ മുൻപല്ലുകളുടെ ഉൾഭാഗത്ത് ചേർന്ന് ശബ്ദം മേൽ-താഴെ പല്ലുകൾക്കിടയിലൂടെ വിസിൽ നാദത്തോടെ (സ്വഫീർ) പുറപ്പെടുന്നു."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_dhaa_dhal_thaa.png",
            "title": {
              "en": "Interdental Letters: ذ ث vs. Heavy ظ",
              "ml": "മേൽ മുൻപല്ലിന്റെ അറ്റം: ذ ث vs കനമുള്ള ظ"
            },
            "caption": {
              "en": "Tip gently meets the bottom edges of the upper central incisors; back of tongue rises ONLY for heavy ظ.",
              "ml": "നാവറ്റം മേൽ മുൻപല്ലുകളുടെ അറ്റത്ത് മൃദുവായി തട്ടുന്നു; ظ-ൽ മാത്രം നാവിന്റെ പിൻഭാഗം ഉയരും."
            }
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 11 Tongue-Tip Letters",
              "ml": "നാവറ്റത്തെ 11 അക്ഷരങ്ങൾ (തൊട്ട് പരിശോധിക്കുക)"
            },
            "letters": [
              {
                "letterAr": "ن",
                "nameAr": "نُونْ (طَرَفُ اللِّسَان)",
                "tone": "light",
                "category": {
                  "en": "Tongue Tip + Upper Gum Ridge + Nose",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ ഊന് + മൂക്ക്"
                },
                "note": {
                  "en": "Tip of tongue touches upper gum ridge while nasal resonance (Ghunnah) naturally accompanies from Khayshum.",
                  "ml": "നാവറ്റം മേൽ മുൻപല്ലിന് തൊട്ടു മുകളിലുള്ള ഊനിൽ തട്ടുമ്പോൾ മൂക്കിൽ നിന്ന് ഗുന്നത്തോടെ പുറപ്പെടുന്നു."
                },
                "exampleAr": "أَنْعَمْتَ · النَّاسِ"
              },
              {
                "letterAr": "ر",
                "nameAr": "رَاء (طَرَفُ اللِّسَان)",
                "tone": "conditional",
                "category": {
                  "en": "Curved Tip + Gum Ridge (No Excess Trill)",
                  "ml": "നാവറ്റത്തിന്റെ പിൻഭാഗം + ഊന് (അധികം വിറപ്പിക്കരുത്)"
                },
                "note": {
                  "en": "Slightly behind نْ ridge with a small central gap (Inhiraf) preventing excessive rolling (Takreer); heavy with Fathah/Dammah, light with Kasrah.",
                  "ml": "നൂനിനേക്കാൾ അല്പം ഉള്ളിലേക്ക് മാറി നാവറ്റം വളഞ്ഞ് തട്ടുന്നു; നാവ് അമിതമായി വിറപ്പിക്കരുത്."
                },
                "exampleAr": "الرَّحْمَٰنِ · رِزْقًا"
              },
              {
                "letterAr": "ط",
                "nameAr": "طَاء (نِطْعِيَّة · مُطْبَق)",
                "tone": "heavy",
                "category": {
                  "en": "Tip + Upper Incisor Roots (Heavy)",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ മുരട് (കനം)"
                },
                "note": {
                  "en": "Strongest letter in Arabic: tip meets upper incisor roots while back of tongue rises (Isti'la) and tongue adheres upward (Itbaq). No Hams breath!",
                  "ml": "ഏറ്റവും ശക്തമായ അക്ഷരം: നാവറ്റം മേൽ മുൻപല്ലിന്റെ മുരടിൽ തട്ടുമ്പോൾ നാവിന്റെ പിൻഭാഗം ഉയരണം; വായു പുറത്തുവിടരുത്."
                },
                "exampleAr": "طَابَ · الصِّرَاطَ · أَحَطتُ"
              },
              {
                "letterAr": "د",
                "nameAr": "دَالْ (نِطْعِيَّة)",
                "tone": "light",
                "category": {
                  "en": "Tip + Upper Incisor Roots (Light)",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ മുരട് (നേർമ)"
                },
                "note": {
                  "en": "Same gum-root point as ط but back of tongue stays flat & light. Clear Qalqalah when sakin.",
                  "ml": "ത്വാഇന്റെ അതേ സ്ഥാനമാണെങ്കിലും നാവിന്റെ പിൻഭാഗം ഉയർത്താതെ നേർമയോടെയും ഖൽഖലത്തോടെയും ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "قَدْ أَفْلَحَ · أَحَدٌ"
              },
              {
                "letterAr": "ت",
                "nameAr": "تَاء (نِطْعِيَّة · مَهْمُوس)",
                "tone": "light",
                "category": {
                  "en": "Tip + Upper Incisor Roots + Soft Hams",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ മുരട് + ഹംസ്"
                },
                "note": {
                  "en": "Same point as ط and د, light and releases gentle natural Hams air at the end when sakin—do not hiss like \"ts\".",
                  "ml": "അതേ സ്ഥാനത്തു നിന്ന് നേർമയോടെ; സുകൂനിൽ സ്വാഭാവികമായ ചെറിയ വായുപ്രവാഹം (ഹംസ്) ഉണ്ടാകും."
                },
                "exampleAr": "تَبَّتْ · جَنَّاتٍ"
              },
              {
                "letterAr": "ص",
                "nameAr": "صَادْ (أَسَلِيَّة · صَفِير)",
                "tone": "heavy",
                "category": {
                  "en": "Tip + Lower Incisor Inner Plate (Heavy)",
                  "ml": "നാവറ്റം + താഴേ മുൻപല്ലിന്റെ ഉൾവശം (കനം)"
                },
                "note": {
                  "en": "Whistling (Safeer) heavy letter: sound exits over tip between upper and lower incisors while back of tongue stays raised.",
                  "ml": "നാവറ്റം താഴേ മുൻപല്ലിന്റെ ഉൾവശത്ത് ചേർത്ത് നാവിന്റെ പിൻഭാഗം ഉയർത്തി വിസിൽ ശബ്ദത്തോടെ (സ്വഫീർ) കനത്തിൽ ഓതുക."
                },
                "exampleAr": "الصِّرَاطَ · قَصَصًا"
              },
              {
                "letterAr": "س",
                "nameAr": "سِينْ (أَسَلِيَّة · صَفِير)",
                "tone": "light",
                "category": {
                  "en": "Tip + Lower Incisor Plate (Light)",
                  "ml": "നാവറ്റം + താഴേ മുൻപല്ലിന്റെ ഉൾവശം (നേർമ)"
                },
                "note": {
                  "en": "Same sibilant passage as ص but light with flat tongue back.",
                  "ml": "സ്വാദിന്റെ അതേ സ്ഥാനത്തു നിന്ന് കനമില്ലാതെ നേർമയായ വിസിൽ ശബ്ദത്തോടെ ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "بِسْمِ · النَّاسِ"
              },
              {
                "letterAr": "ز",
                "nameAr": "زَايْ (أَسَلِيَّة · جَهْر)",
                "tone": "light",
                "category": {
                  "en": "Tip + Lower Incisor Plate (Voiced)",
                  "ml": "നാവറ്റം + താഴേ മുൻപല്ലിന്റെ ഉൾവശം (ശബ്ദത്തോടെ)"
                },
                "note": {
                  "en": "Same position as س and ص, voiced (Jahr) with buzzing sibilant resonance.",
                  "ml": "സീനിന്റെ സ്ഥാനത്ത് ശബ്ദവും വൈബ്രേഷനും (ജഹ്ർ) ചേർത്ത് ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "زَكَاةً · يُزَكِّيهِمْ"
              },
              {
                "letterAr": "ظ",
                "nameAr": "ظَاء (لِثَوِيَّة · مُطْبَق)",
                "tone": "heavy",
                "category": {
                  "en": "Tip + Edges of Upper Incisors (Heavy)",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ അറ്റം (കനം)"
                },
                "note": {
                  "en": "Interdental heavy letter: flat tip gently meets edges of upper central incisors while tongue back rises; never sound like \"z\".",
                  "ml": "നാവറ്റം മേൽ മുൻപല്ലുകളുടെ അറ്റത്ത് തട്ടി നാവിന്റെ പിൻഭാഗം ഉയർത്തി കനത്തിൽ ഉച്ചരിക്കുക (z പോലെ ഉച്ചരിക്കരുത്)."
                },
                "exampleAr": "ظَلَمُوا · العَظِيمُ"
              },
              {
                "letterAr": "ذ",
                "nameAr": "ذَالْ (لِثَوِيَّة · جَهْر)",
                "tone": "light",
                "category": {
                  "en": "Tip + Edges of Upper Incisors (Light)",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ അറ്റം (നേർമ)"
                },
                "note": {
                  "en": "Voiced light interdental letter (like \"th\" in \"this\"). Never pronounce as \"z\" or stop sound completely.",
                  "ml": "നാവറ്റം മേൽ മുൻപല്ലിന്റെ അറ്റത്ത് മൃദുവായി തട്ടി നേർമയോടെ (\"this\"-ലെ th പോലെ) ഉച്ചരിക്കുക."
                },
                "exampleAr": "الَّذِينَ · ذَٰلِكَ"
              },
              {
                "letterAr": "ث",
                "nameAr": "ثَاء (لِثَوِيَّة · هَمْس)",
                "tone": "light",
                "category": {
                  "en": "Tip + Edges of Upper Incisors (Breath)",
                  "ml": "നാവറ്റം + മേൽ മുൻപല്ലിന്റെ അറ്റം (ഹംസ്)"
                },
                "note": {
                  "en": "Breath-flowing light interdental letter (like \"th\" in \"think\"). Keep air flowing smoothly.",
                  "ml": "നാവറ്റം മേൽ മുൻപല്ലിന്റെ അറ്റത്ത് തട്ടി ശ്വാസപ്രവാഹത്തോടെ (\"think\"-ലെ th പോലെ) ഉച്ചരിക്കുക."
                },
                "exampleAr": "ثُمَّ · كَثِيرًا"
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l36",
        "lessonNumber": 37,
        "title": {
          "en": "Makharij Atlas III: The Two Lips & Nasal Passage",
          "ml": "മഖ്റജ് അറ്റ്‌ലസ് 3: ചുണ്ടുകളും ഖൈശൂമും (ف و ب م)"
        },
        "subtitle": {
          "en": "Labiodental ف, Rounded و, Oral ب, Nasal م & Complete 17-Point Review",
          "ml": "ചുണ്ടുകളുടെ 4 അക്ഷരങ്ങളും മൂക്കിന്റെ നാദവും · സമ്പൂർണ്ണ അവലോകനം"
        },
        "arabicTitle": "مَخْرَجُ الشَّفَتَيْنِ وَالخَيْشُومِ",
        "pagesRef": "337–342",
        "accentLight": "#0B7A43",
        "accentDark": "#4CD994",
        "blocks": [
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_faa_lips.png",
            "title": {
              "en": "Makhraj of Faa (مَخْرَجُ الفَاءِ — ف)",
              "ml": "ഫാഇന്റെ മഖ്റജ് (ف)"
            },
            "caption": {
              "en": "Inner moist part of the lower lip touches the edges of the upper front two incisors.",
              "ml": "കീഴ്ച്ചുണ്ടിന്റെ ഉൾവശം മേലേ രണ്ട് മുൻപല്ലുകളുടെ അറ്റത്ത് തട്ടിയാണ് ف പുറപ്പെടുന്നത്."
            }
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/makhraj_waw_baa_meem.png",
            "title": {
              "en": "Lip Articulations Compared: و (Non-Madd) · ب · م",
              "ml": "രണ്ട് ചുണ്ടുകളുടെ മഖ്റജ് താരതമ്യം: و · ب · م"
            },
            "caption": {
              "en": "Left (و): both lips round forward with an open center. Middle (ب): firm lip closure, purely oral. Right (م): gentle lip closure with active nasal resonance in Al-Khayshum.",
              "ml": "ഇടത് (و): ചുണ്ടുകൾ മുന്നോട്ട് വട്ടത്തിൽ കൂർപ്പിച്ച്. നടുവ് (ب): മൂക്കിൽ കയറ്റാതെ ചുണ്ടുകൾ ഉറച്ചു ചേർത്ത്. വലത് (م): ചുണ്ടുകൾ ചേർക്കുന്നതോടൊപ്പം മൂക്കിൽ (ഖൈശൂം) നിന്ന് ഗുന്നത്തോടെ."
            },
            "labels": [
              {
                "en": "ف: Inner lower lip + upper incisor edges",
                "ml": "ف: കീഴ്ച്ചുണ്ടിന്റെ ഉൾഭാഗം + മേൽ മുൻപല്ലുകളുടെ അറ്റം"
              },
              {
                "en": "و (Non-Madd): Both lips circled forward without upper-teeth contact",
                "ml": "و (മദ്ദല്ലാത്തത്): രണ്ട് ചുണ്ടുകളും മുന്നോട്ട് കൂർപ്പിച്ച്"
              },
              {
                "en": "ب: Firm bilabial seal (oral stop + Qalqalah when sakin)",
                "ml": "ب: ചുണ്ടുകൾ ഉറച്ചു ചേർത്ത് (വായിലൂടെ മാത്രം, ഖൽഖലത്തോടെ)"
              },
              {
                "en": "م: Soft bilabial seal + nasal Khayshum resonance (Ghunnah)",
                "ml": "م: ചുണ്ടുകൾ മൃദുവായി ചേർത്ത് + മൂക്കിലെ ഗുന്നത്ത്"
              }
            ]
          },
          {
            "kind": "letterGrid",
            "title": {
              "en": "Interactive 4 Lip Letters & Al-Khayshum",
              "ml": "ചുണ്ടുകളിലെ 4 അക്ഷരങ്ങളും ഖൈശൂമും"
            },
            "letters": [
              {
                "letterAr": "ف",
                "nameAr": "فَاء (الشَّفَتَان)",
                "tone": "light",
                "category": {
                  "en": "Inner Lower Lip + Upper Incisor Edges",
                  "ml": "കീഴ്ച്ചുണ്ടിന്റെ ഉൾഭാഗം + മേൽ മുൻപല്ലുകളുടെ അറ്റം"
                },
                "note": {
                  "en": "Inner moist surface of the lower lip meets the edges of the upper two front teeth gently allowing air flow (Rakhawah & Hams).",
                  "ml": "മേലേ രണ്ട് മുൻപല്ലുകളുടെ അറ്റം കീഴ്ച്ചുണ്ടിന്റെ ഉൾഭാഗത്ത് തട്ടി വായുപ്രവാഹത്തോടെ ഉച്ചരിക്കുന്നു."
                },
                "exampleAr": "فِيهِ · يَفْعَلُونَ"
              },
              {
                "letterAr": "و",
                "nameAr": "وَاو غَيْر مَدِّيَّة (الشَّفَتَان)",
                "tone": "light",
                "category": {
                  "en": "Both Lips Rounded Forward",
                  "ml": "രണ്ട് ചുണ്ടുകളും മുന്നോട്ട് കൂർപ്പിച്ച്"
                },
                "note": {
                  "en": "Voweled و or Leen وْ forms a tight round circle with both lips leaving a small opening without upper-teeth contact.",
                  "ml": "ഹറകത്തുള്ള വാഉം ലീൻ വാഉം ചുണ്ടുകൾ മുന്നോട്ട് വട്ടത്തിൽ കൂർപ്പിച്ച് (മേൽപല്ല് തട്ടാതെ) ഉച്ചരിക്കുക."
                },
                "exampleAr": "وَلَا · خَوْفٍ · يَوْمَ"
              },
              {
                "letterAr": "ب",
                "nameAr": "بَاء (الشَّفَتَان)",
                "tone": "light",
                "category": {
                  "en": "Both Lips Closed Firmly (No Nose)",
                  "ml": "രണ്ട് ചുണ്ടുകളും ഉറച്ചു ചേർത്ത് (മൂക്കില്ലാതെ)"
                },
                "note": {
                  "en": "Firm bilabial closure purely oral (velum blocks nasal cavity); Qalqalah bounce when sakin.",
                  "ml": "രണ്ട് ചുണ്ടുകളും ചേർത്ത് പൂർണ്ണമായും വായിലൂടെ (മൂക്കിൽ കയറ്റാതെ) ഉച്ചരിക്കുക; സുകൂനിൽ ഖൽഖലത്ത് നൽകുക."
                },
                "exampleAr": "بِسْمِ · كَسَبَ · يَتُبْ"
              },
              {
                "letterAr": "م",
                "nameAr": "مِيمْ (الشَّفَتَان + الخَيْشُوم)",
                "tone": "light",
                "category": {
                  "en": "Both Lips Closed + Nasal Resonance",
                  "ml": "രണ്ട് ചുണ്ടുകളും ചേർത്ത് + മൂക്കിലെ നാദം"
                },
                "note": {
                  "en": "Gentle closure of both lips accompanied by natural nasal airflow through Al-Khayshum (2-count Ghunnah when Mushaddadah or in Ikhfa/Idgham Shafawi).",
                  "ml": "ചുണ്ടുകൾ മൃദുവായി അടയ്ക്കുമ്പോൾ മൂക്കിലെ അന്തർനാളത്തിലൂടെ (ഖൈശൂം) ഗുന്നത്ത് പ്രവഹിക്കുന്നു."
                },
                "exampleAr": "مَلِكِ · ثُمَّ · تَرْمِيهِم بِحِجَارَةٍ"
              },
              {
                "letterAr": "غُنَّة",
                "nameAr": "الخَيْشُوم (صِفَةُ الغُنَّة)",
                "tone": "conditional",
                "category": {
                  "en": "Upper Nasal Cavity · Shared by ن & م",
                  "ml": "മൂക്കിന്റെ ഉൾവശം (ഖൈശൂം) · നൂനും മീമും"
                },
                "note": {
                  "en": "Al-Khayshum is the hidden nasal chamber behind the nose emitting the pure resonance of Noon and Meem without tongue action.",
                  "ml": "നാവിനോ ചുണ്ടിനോ നേരിട്ട് ബന്ധമില്ലാതെ മൂക്കിന്റെ മുകൾ അന്തർനാളത്തിൽ നിന്ന് വരുന്ന ഗുന്നത്ത് ശബ്ദത്തിന്റെ സ്ഥാനം."
                },
                "exampleAr": "إِنَّ · عَمَّ · مِن قَبْلُ"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "Course Mastery Summary: All 5 Major Articulation Zones (17 Points)",
              "ml": "സമ്പൂർണ്ണ അവലോകനം: 5 പ്രധാന മഖ്റജ് മേഖലകൾ (17 സ്ഥാനങ്ങൾ)"
            },
            "items": [
              {
                "title": {
                  "en": "1. Al-Jawf (الجَوْف) — 1 Point, 3 Madd Letters",
                  "ml": "1. അൽ-ജൗഫ് (വായിലെയും തൊണ്ടയിലെയും ഒഴിഞ്ഞ സ്ഥലം)"
                },
                "badgeAr": "ا و ي (مدّ)",
                "detail": {
                  "en": "Empty space of throat & mouth emitting prolonged Madd Alif, Waw, and Ya.",
                  "ml": "മദ്ദ് അക്ഷരങ്ങളായ അലിഫ്, വാവ്, യാഅ് എന്നിവയുടെ സ്ഥാനം."
                }
              },
              {
                "title": {
                  "en": "2. Al-Halq (الحَلْق) — 3 Points, 6 Throat Letters",
                  "ml": "2. അൽ-ഹൽഖ് (തൊണ്ടയിലെ 3 ഭാഗങ്ങൾ, 6 അക്ഷരങ്ങൾ)"
                },
                "badgeAr": "ء هـ · ع ح · غ خ",
                "detail": {
                  "en": "Deepest (ء هـ), Middle (ع ح), and Upper (غ خ) throat.",
                  "ml": "തൊണ്ടയുടെ അടിഭാഗം (ء هـ), മധ്യഭാഗം (ع ح), മേൽഭാഗം (غ خ)."
                }
              },
              {
                "title": {
                  "en": "3. Al-Lisan (اللِّسَان) — 10 Points, 18 Letters",
                  "ml": "3. അൽ-ലിസാൻ (നാവിലെ 10 സ്ഥാനങ്ങൾ, 18 അക്ഷരങ്ങൾ)"
                },
                "badgeAr": "ق ك · ج ش ي · ض ل · ن ر · ط د ت · ص س ز · ظ ذ ث",
                "detail": {
                  "en": "Deep tongue, middle tongue, edges, and tip across gums and teeth.",
                  "ml": "നാവിന്റെ പിൻഭാഗം, മധ്യം, പാർശ്വങ്ങൾ, അറ്റം എന്നിവയിലൂടെ 18 അക്ഷരങ്ങൾ."
                }
              },
              {
                "title": {
                  "en": "4. Ash-Shafatan (الشَّفَتَان) — 2 Points, 4 Letters",
                  "ml": "4. അശ്ശഫതാൻ (ചുണ്ടുകളിലെ 2 സ്ഥാനങ്ങൾ, 4 അക്ഷരങ്ങൾ)"
                },
                "badgeAr": "ف · و ب م",
                "detail": {
                  "en": "Lower lip + upper incisors (ف), and both lips together (و ب م).",
                  "ml": "കീഴ്ച്ചുണ്ടും മേൽപല്ലും (ف), രണ്ട് ചുണ്ടുകളും (و ب م)."
                }
              },
              {
                "title": {
                  "en": "5. Al-Khayshum (الخَيْشُوم) — 1 Point (Ghunnah)",
                  "ml": "5. അൽ-ഖൈശൂം (മൂക്കിന്റെ ഉൾവശം — ഗുന്നത്ത്)"
                },
                "badgeAr": "نّ · مّ (غُنَّة)",
                "detail": {
                  "en": "Nasal chamber giving resonance to Noon & Meem in Ghunnah, Idgham, Ikhfa & Iqlab.",
                  "ml": "നൂനിനും മീമിനും മണിക്കൽ (ഗുന്നത്ത്) നൽകുന്ന മൂക്കിന്റെ അന്തർനാളം."
                }
              }
            ]
          }
        ]
      },
      {
        "id": "ttq_l38_sifat_al_huruf",
        "lessonNumber": 38,
        "title": {
          "en": "Sifat al-Huruf: Intrinsic Qualities of Letters",
          "ml": "സ്വിഫാത്തുൽ ഹുറൂഫ്: അക്ഷരങ്ങളുടെ സ്വഭാവ ഗുണങ്ങൾ"
        },
        "subtitle": {
          "en": "5 Opposing Pairs (Hams/Jahr, Shiddah/Rakhawah, Isti'la/Istifalah, Itbaq/Infitah) & 7 Unique Qualities",
          "ml": "വിപരീതമുള്ള 10 ഗുണങ്ങളും വിപരീതമില്ലാത്ത 7 പ്രത്യേക ഗുണങ്ങളും"
        },
        "arabicTitle": "صِفَاتُ الحُرُوفِ الأَصْلِيَّة",
        "pagesRef": "304–342 · Sifat",
        "accentLight": "#0F766E",
        "accentDark": "#5EEAD4",
        "blocks": [
          {
            "kind": "intro",
            "heading": {
              "en": "Why Sifat Matter Alongside Makharij",
              "ml": "മഖ്റജിനൊപ്പം സ്വിഫാത്ത് (അക്ഷരഗുണങ്ങൾ) എന്തിനാണ്?"
            },
            "body": {
              "en": "While a Makhraj identifies WHERE a letter exits, its Sifat (qualities) define HOW it sounds—controlling breath, vocal cord vibration, tongue height, and airflow. Letters sharing the exact same Makhraj (such as ط د ت or ظ ذ ث) are distinguished solely by their Sifat.",
              "ml": "അക്ഷരം പുറപ്പെടുന്ന സ്ഥാനമാണ് മഖ്റജ് എങ്കിൽ, ആ അക്ഷരത്തിന്റെ ശബ്ദഗുണവും ഉച്ചാരണ സ്വഭാവവുമാണ് സ്വിഫത്ത്. ഒരേ മഖ്റജിൽ നിന്നുള്ള അക്ഷരങ്ങളെ (ഉദാ: ط د ت അഥവാ ظ ذ ث) വേർതിരിച്ചറിയുന്നത് അവയുടെ സ്വിഫത്തുകൾ കൊണ്ടാണ്."
            },
            "highlightAr": "الحَمْسُ · الشِّدَّةُ · الاِسْتِعْلَاءُ · الإِطْبَاقُ · القَلْقَلَةُ"
          },
          {
            "kind": "diagram",
            "assetPath": "/assets/data/tajweed_ttq/sifat_al_huruf_matrix.jpg",
            "title": {
              "en": "Core Sifat Matrix: Breath, Tongue Posture & Airflow",
              "ml": "അടിസ്ഥാന സ്വിഫത്തുകളുടെ ചിത്രരൂപം"
            },
            "caption": {
              "en": "Visual comparison of Vocal Fold Vibration (Jahr vs. Hams), Tongue Root Posture (Isti'la vs. Istifalah), and Sound Continuity (Shiddah, Tawassut, Rakhawah).",
              "ml": "ശ്വാസപ്രവാഹം (ജഹ്ർ / ഹംസ്), നാക്കിന്റെ ഉയർച്ച (ഇസ്തിഅ്‌ലാഅ് / ഇസ്തിഫാല), ശബ്ദത്തിന്റെ ഒഴുക്ക് (ശിദ്ദത്ത് / തവസ്സുത്വ് / റഖാവത്ത്) എന്നിവയുടെ താരതമ്യം."
            },
            "labels": [
              {
                "en": "1. Breath: Hams (فَحَثَّهُ شَخْصٌ سَكَتَ — 10 letters) vs. Jahr (18 voiced letters)",
                "ml": "1. ശ്വാസം: ഹംസ് (10 അക്ഷരങ്ങൾ) vs ജഹ്ർ (ശബ്ദത്തോടെയുള്ള 18 അക്ഷരങ്ങൾ)"
              },
              {
                "en": "2. Airflow: Shiddah (أَجِدْ قَطٍ بَكَتْ) · Tawassut (لِنْ عُمَرْ) · Rakhawah (rest)",
                "ml": "2. ശബ്ദ ഒഴുക്ക്: ശിദ്ദത്ത് (അടയൽ) · തവസ്സുത്വ് (لِنْ عُمَرْ) · റഖാവത്ത് (ഒഴുക്ക്)"
              },
              {
                "en": "3. Elevation: Isti'la (خُصَّ ضَغْطٍ قِظْ — 7 Heavy) vs. Istifalah (21 Light)",
                "ml": "3. കനം: ഇസ്തിഅ്‌ലാഅ് (خُصَّ ضَغْطٍ قِظْ — 7 കനം) vs ഇസ്തിഫാല (21 നേർമ)"
              }
            ]
          },
          {
            "kind": "comparison",
            "title": {
              "en": "The 5 Opposing Pairs of Sifat (الصِّفَاتُ المُتَضَادَّة)",
              "ml": "വിപരീത ജോഡികളായ 5 പ്രധാന സ്വിഫത്തുകൾ"
            },
            "leftTitle": {
              "en": "Primary / Strong Quality",
              "ml": "പ്രഥമ ഗുണം"
            },
            "rightTitle": {
              "en": "Opposing Quality",
              "ml": "വിപരീത ഗുണം"
            },
            "rows": [
              {
                "aspect": {
                  "en": "1. Breath Flow",
                  "ml": "1. ശ്വാസപ്രവാഹം"
                },
                "leftValue": {
                  "en": "Hams (الهَمْس): Soft breath flows (فَحَثَّهُ شَخْصٌ سَكَتَ — 10 letters)",
                  "ml": "ഹംസ്: ശ്വാസം ഒഴുകുന്നു (فَحَثَّهُ شَخْصٌ سَكَتَ — 10)"
                },
                "rightValue": {
                  "en": "Jahr (الجَهْر): Vocal cords vibrate, breath held (remaining 18)",
                  "ml": "ജഹ്ർ: ശബ്ദതന്തുക്കൾ കമ്പനം ചെയ്യുന്നു (ബാക്കി 18)"
                },
                "leftAr": "ف ح ث هـ ش خ ص س ك ت",
                "rightAr": "باقي الحروف (١٨)"
              },
              {
                "aspect": {
                  "en": "2. Sound Continuity",
                  "ml": "2. ശബ്ദത്തിന്റെ ഒഴുക്ക്"
                },
                "leftValue": {
                  "en": "Shiddah (الشِّدَّة): Complete stop (أَجِدْ قَطٍ بَكَتْ) · Tawassut: لِنْ عُمَرْ",
                  "ml": "ശിദ്ദത്ത്: പൂർണ്ണ തടസ്സം (أَجِدْ قَطٍ بَكَتْ) · തവസ്സുത്വ്: لِنْ عُمَرْ"
                },
                "rightValue": {
                  "en": "Rakhawah (الرَّخَاوَة): Smooth continuous airflow (remaining 15)",
                  "ml": "റഖാവത്ത്: ശബ്ദം സുഗമമായി ഒഴുകുന്നു (ബാക്കി 15)"
                },
                "leftAr": "أ ج د ق ط ب ك ت / ل ن ع م ر",
                "rightAr": "ث ح خ ذ ز س ش ص ض ظ غ ف هـ و ي"
              },
              {
                "aspect": {
                  "en": "3. Tongue Height (Weight)",
                  "ml": "3. നാക്കിന്റെ ഉയർച്ച (കനം)"
                },
                "leftValue": {
                  "en": "Isti'la (الاِسْتِعْلَاء): Back tongue rises — 7 Always Heavy (خُصَّ ضَغْطٍ قِظْ)",
                  "ml": "ഇസ്തിഅ്‌ലാഅ്: നാക്ക് ഉയർന്ന് കനമാകുന്നു (خُصَّ ضَغْطٍ قِظْ)"
                },
                "rightValue": {
                  "en": "Istifalah (الاِسْتِفَال): Tongue rests low — light Tarqeeq (21 letters)",
                  "ml": "ഇസ്തിഫാല: നാക്ക് താഴ്ന്ന് നേർമയാകുന്നു (21 അക്ഷരങ്ങൾ)"
                },
                "leftAr": "خ ص ض غ ط ق ظ",
                "rightAr": "باقي الحروف (٢١)"
              },
              {
                "aspect": {
                  "en": "4. Palate Enclosure",
                  "ml": "4. അണ്ണാക്കിലേക്കുള്ള അടുപ്പം"
                },
                "leftValue": {
                  "en": "Itbaq (الإِطْبَاق): Strongest enclosure against upper palate (ص ض ط ظ)",
                  "ml": "ഇത്വ്ബാഖ്: നാക്ക് അണ്ണാക്കിലേക്ക് ചേർന്നു നിൽക്കുന്നു (ص ض ط ظ)"
                },
                "rightValue": {
                  "en": "Infitah (الاِنْفِتَاح): Open space between tongue and palate (24 letters)",
                  "ml": "ഇൻഫിതാഹ്: നാക്കിനും അണ്ണാക്കിനുമിടയിൽ തുറസ്സുണ്ട് (24)"
                },
                "leftAr": "ص ض ط ظ",
                "rightAr": "باقي الحروف (٢٤)"
              },
              {
                "aspect": {
                  "en": "5. Fluency & Ease",
                  "ml": "5. ഉച്ചാരണ വേഗത"
                },
                "leftValue": {
                  "en": "Idhlaq (الإِذْلَاق): Quick tip/lip letters (فِرَّ مِنْ لُبٍّ — 6 letters)",
                  "ml": "ഇദ്‌ലാഖ്: നാക്കറ്റത്തോ ചുണ്ടിലോ വേഗത്തിൽ (فِرَّ مِنْ لُبٍّ)"
                },
                "rightValue": {
                  "en": "Ismat (الإِصْمَات): Steady, weighty articulation (22 letters)",
                  "ml": "ഇസ്മാത്ത്: ഉറപ്പോടെ ഉച്ചരിക്കുന്നവ (22 അക്ഷരങ്ങൾ)"
                },
                "leftAr": "ف ر م ن ل ب",
                "rightAr": "باقي الحروف (٢٢)"
              }
            ]
          },
          {
            "kind": "ruleList",
            "title": {
              "en": "The 7 Non-Opposing Unique Sifat (الصِّفَاتُ الَّتِي لَا ضِدَّ لَهَا)",
              "ml": "വിപരീതമില്ലാത്ത 7 പ്രത്യേക ഗുണങ്ങൾ"
            },
            "items": [
              {
                "title": {
                  "en": "1. Safir (الصَّفِير) — Sharp Whistle",
                  "ml": "1. സ്വഫീർ — മൂർച്ചയുള്ള സീൽക്കാര ശബ്ദം"
                },
                "badgeAr": "ص · ز · س",
                "detail": {
                  "en": "Sharp hissing/whistling resonance between tongue tip and lower incisors.",
                  "ml": "നാക്കിന്റെ അറ്റവും കീഴ്‌പ്പല്ലുകളും ചേരുമ്പോൾ ഉണ്ടാകുന്ന സീൽക്കാര ശബ്ദം."
                }
              },
              {
                "title": {
                  "en": "2. Qalqalah (القَلْقَلَة) — Echoing Bounce",
                  "ml": "2. ഖൽഖലത്ത് — പ്രതിധ്വനിക്കുന്ന ഉച്ചാരണം"
                },
                "badgeAr": "قُطْبُ جَدٍّ (ق ط ب ج د)",
                "detail": {
                  "en": "Crisp release bounce when any of the 5 letters carries Sukoon (stronger on pause/Shaddah).",
                  "ml": "ق ط ب ج د എന്നീ 5 അക്ഷരങ്ങൾക്ക് സുകൂൻ വന്നാൽ മഖ്റജിൽ നിന്നുള്ള വ്യക്തമായ പ്രതിധ്വനി."
                }
              },
              {
                "title": {
                  "en": "3. Leen (اللِّين) — Soft Glide",
                  "ml": "3. ലീൻ — മൃദുവായ ഉച്ചാരണം"
                },
                "badgeAr": "وْ · يْ (بَعْدَ فَتْحٍ)",
                "detail": {
                  "en": "Effortless, soft release of Waw Sakinah or Yaa Sakinah preceded by Fathah.",
                  "ml": "ഫത്ഹിന് ശേഷം വരുന്ന സുകൂനുള്ള വാവും യാഉം (خَوْفٌ, بَيْتٌ) പ്രയാസമില്ലാതെ ഉച്ചരിക്കൽ."
                }
              },
              {
                "title": {
                  "en": "4. Inhiraf (الاِنْحِرَاف) — Airflow Deflection",
                  "ml": "4. ഇൻഹിറാഫ് — ശബ്ദഗതി മാറ്റം"
                },
                "badgeAr": "ل · ر",
                "detail": {
                  "en": "Airflow gently bends around the tongue sides for Lam and toward the tip center for Raa.",
                  "ml": "ലാമിന്റെയും റാഇന്റെയും ഉച്ചാരണത്തിൽ ശബ്ദം നാക്കിന്റെ അരികുകളിലേക്ക് ചെരിയുന്ന ഗുണം."
                }
              },
              {
                "title": {
                  "en": "5. Takrir (التَّكْرِير) — Controlled Trill (Caution)",
                  "ml": "5. തക്‌രീർ — നാക്കറ്റത്തിന്റെ കമ്പനം (അധികരിക്കരുത്)"
                },
                "badgeAr": "ر",
                "detail": {
                  "en": "Natural slight vibration of Raa — studied so reciters AVOID multiple rolling trills on Raa.",
                  "ml": "റാഅ് ഉച്ചരിക്കുമ്പോൾ നാക്കറ്റത്തുണ്ടാകുന്ന നേരിയ വിറയൽ; ഇത് പലതവണ ആവർത്തിക്കാതെ നിയന്ത്രിക്കണം."
                },
                "isWarning": true
              },
              {
                "title": {
                  "en": "6. Tafashshi (التَّفَشِّي) — Spreading Air",
                  "ml": "6. തഫശ്ശി — വായയിലുടനീളം ശബ്ദവ്യാപനം"
                },
                "badgeAr": "ش",
                "detail": {
                  "en": "Wide spreading of breath across the middle palate exclusively for Sheen (ش).",
                  "ml": "ശീൻ (ش) ഉച്ചരിക്കുമ്പോൾ വായിലുടനീളം വായു പരന്നൊഴുകുന്ന ഗുണം."
                }
              },
              {
                "title": {
                  "en": "7. Istitalah (الاِسْتِطَالَة) — Elongated Side-Tongue Glide",
                  "ml": "7. ഇസ്തിത്വാലത്ത് — നാക്കിന്റെ പാർശ്വത്തിലൂടെ നീണ്ട ചലനം"
                },
                "badgeAr": "ض",
                "detail": {
                  "en": "Unique forward glide along the tongue edge against the upper molars exclusively for Daad (ض).",
                  "ml": "ള്വാദ് (ض) ഉച്ചരിക്കുമ്പോൾ നാക്കിന്റെ അരിക് അണപ്പല്ലുകളിൽ ചേർന്ന് അല്പം മുന്നോട്ട് നീങ്ങുന്ന ഗുണം."
                }
              }
            ]
          },
          {
            "kind": "ayahExamples",
            "title": {
              "en": "Quranic Sifat Contrast Examples",
              "ml": "സ്വിഫാത്ത് ഖുർആൻ ഉദാഹരണങ്ങൾ"
            },
            "examples": [
              {
                "surahRef": {
                  "en": "Al-Ikhlas 112:1",
                  "ml": "അൽ-ഇഖ്‌ലാസ് 112:1"
                },
                "arabicText": "قُلْ هُوَ اللَّهُ أَحَدٌ",
                "ruleNote": {
                  "en": "قُ (Isti'la + Qalqalah on root), هُ (Hams + Rakhawah), دٌ (Jahr + Shiddah + Qalqalah on pause).",
                  "ml": "ഖാഫ് കനത്തിലും (ഇസ്തിഅ്‌ലാഅ്), ദാൽ നിർത്തുമ്പോൾ ഖൽഖലത്തോടും കൂടി ഉച്ചരിക്കുക."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Asr 103:1–3",
                  "ml": "അൽ-അസ്ർ 103:1–3"
                },
                "arabicText": "وَالْعَصْرِ ۝ إِنَّ الْإِنسَانَ لَفِي خُسْرٍ",
                "ruleNote": {
                  "en": "عَصْرِ contrasts heavy ص (Itbaq + Safir) against sibilant س in الْإِنسَانَ and خُسْرٍ (light Istifalah).",
                  "ml": "عَصْرِ-ലെ കനമുള്ള ص (ഇത്വ്ബാഖ് + സ്വഫീർ), خُسْرٍ-ലെ നേർത്ത س എന്നിവ തമ്മിലുള്ള വ്യത്യാസം ശ്രദ്ധിക്കുക."
                }
              },
              {
                "surahRef": {
                  "en": "Al-Qari'ah 101:4",
                  "ml": "അൽ-ഖാരിഅ 101:4"
                },
                "arabicText": "يَوْمَ يَكُونُ النَّاسُ كَالْفَرَاشِ الْمَبْثُوثِ",
                "ruleNote": {
                  "en": "يَوْمَ (Leen), كَالْفَرَاشِ (Tafashshi on ش), الْمَبْثُوثِ (Qalqalah on ب + Hams/Rakhawah on ث).",
                  "ml": "يَوْمَ (ലീൻ), ش (തഫശ്ശി), بْ (ഖൽഖലത്ത്), ث (ഹംസ് + റഖാവത്ത്) എന്നിവ ഒറ്റ ആയത്തിൽ പരിശീലിക്കാം."
                }
              }
            ]
          }
        ]
      }
    ]
  }
];
