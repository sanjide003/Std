export type MakhrajZone = 'jawf' | 'halq' | 'lisan' | 'shafatan' | 'khayshoom';

export type MakhrajWeight = 'heavy' | 'light' | 'conditional';

export interface MakhrajLoc {
  ml: string;
  en: string;
}

export interface MakharijAtlasEntry {
  id: string;
  makhrajOrder: number;
  alphaOrder: number;
  letterAr: string;
  nameAr: string;
  nameMl: string;
  nameEn: string;
  zone: MakhrajZone;
  subZoneAr: string;
  subZone: MakhrajLoc;
  weight: MakhrajWeight;
  imagePath: string;
  secondaryImagePath?: string;
  articulation: MakhrajLoc;
  mistakeToAvoid: MakhrajLoc;
  examplesAr: string[];
  compareGroupId: string;
}

export interface MakharijComparisonItem {
  lettersAr: string;
  nameAr: string;
  weight: MakhrajWeight;
  posture: MakhrajLoc;
  keyCue: MakhrajLoc;
  exampleAr: string;
}

export interface MakharijComparisonGroup {
  id: string;
  zone: MakhrajZone;
  titleAr: string;
  title: MakhrajLoc;
  subtitle: MakhrajLoc;
  diagramPath: string;
  secondaryDiagramPath?: string;
  items: MakharijComparisonItem[];
  tip: MakhrajLoc;
}

export const MAKHRAJ_ZONES_META: {
  id: MakhrajZone | 'all';
  labelAr: string;
  label: MakhrajLoc;
}[] = [
  { id: 'all', labelAr: 'الْكُلّ', label: { ml: 'എല്ലാം', en: 'All' } },
  { id: 'jawf', labelAr: 'الْجَوْف', label: { ml: 'അൽ-ജൗഫ്', en: 'Jawf' } },
  { id: 'halq', labelAr: 'الْحَلْق', label: { ml: 'തൊണ്ട', en: 'Throat' } },
  { id: 'lisan', labelAr: 'اللِّسَان', label: { ml: 'നാക്ക്', en: 'Tongue' } },
  { id: 'shafatan', labelAr: 'الشَّفَتَان', label: { ml: 'ചുണ്ടുകൾ', en: 'Lips' } },
  { id: 'khayshoom', labelAr: 'الْخَيْشُوم', label: { ml: 'മൂക്ക് (ഗുന്നത്ത്)', en: 'Nasal' } },
];

export const MAKHARIJ_ATLAS_ENTRIES: MakharijAtlasEntry[] = [
  {
    id: 'jawf_madd',
    makhrajOrder: 1,
    alphaOrder: 1,
    letterAr: 'ا و ي',
    nameAr: 'حُرُوفُ الْمَدِّ (الْجَوْف)',
    nameMl: 'മദ്ദ് അക്ഷരങ്ങൾ (അലിഫ്, വാവ്, യാഅ്)',
    nameEn: 'Madd Letters (Alif, Waw, Yaa)',
    zone: 'jawf',
    subZoneAr: 'الْجَوْفُ (خَلَاءُ الْفَمِ وَالْحَلْقِ)',
    subZone: {
      ml: 'അൽ-ജൗഫ് (തൊണ്ടയുടെയും വായയുടെയും ഉള്ളിലെ ശൂന്യത)',
      en: 'Al-Jawf (Open cavity of throat and mouth)',
    },
    weight: 'conditional',
    imagePath: '/assets/data/tajweed_ttq/makhraj_jawf_madd.jpg',
    articulation: {
      ml: 'തൊണ്ടയുടെയും വായയുടെയും ഉള്ളിലെ ശൂന്യമായ സ്ഥലത്തുനിന്ന് നാക്കോ ചുണ്ടോ തടസ്സപ്പെടുത്താതെ ശബ്ദം നീട്ടി ഉച്ചരിക്കുന്നു. അലിഫ് മുമ്പുള്ള അക്ഷരത്തിന്റെ കനമനുസരിച്ച് കനത്തിലോ നേർമയിലോ വരും.',
      en: 'Sound flows freely through the open throat and mouth cavity without constriction. Alif follows the heavy or light weight of the preceding letter.',
    },
    mistakeToAvoid: {
      ml: 'മദ്ദ് നീട്ടുമ്പോൾ ശബ്ദം മൂക്കിലേക്ക് കയറാതെ വായയിലൂടെ തെളിച്ചത്തോടെ പുറത്തുവിടുക.',
      en: 'Avoid nasalizing Madd vowels; keep the airflow clear through the mouth.',
    },
    examplesAr: ['قَالَ', 'يَقُولُ', 'قِيلَ'],
    compareGroupId: 'cmp_jawf_vs_consonant',
  },
  {
    id: 'letter_hamza',
    makhrajOrder: 2,
    alphaOrder: 2,
    letterAr: 'ء',
    nameAr: 'هَمْزَة',
    nameMl: 'ഹംസ (അലിഫ്)',
    nameEn: 'Hamza',
    zone: 'halq',
    subZoneAr: 'أَقْصَى الْحَلْقِ',
    subZone: {
      ml: 'തൊണ്ടയുടെ അങ്ങേ അറ്റം (സ്വരതന്തുക്കൾ)',
      en: 'Deepest throat (vocal cords)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/halq_aqsa.png',
    articulation: {
      ml: 'തൊണ്ടയുടെ ഏറ്റവും താഴെ സ്വരതന്തുക്കൾ (Vocal Cords) കൃത്യമായി ചേർന്നു തുറക്കുമ്പോൾ ഹംസ ഉത്ഭവിക്കുന്നു. എപ്പോഴും നേർപ്പിച്ചാണ് ഉച്ചരിക്കുക.',
      en: 'Articulated cleanly at the vocal cords at the base of the throat; always light (Tarqeeq).',
    },
    mistakeToAvoid: {
      ml: 'സുകൂൻ വരുമ്പോൾ തൊണ്ടയിൽ അമിത സമ്മർദ്ദമോ അനാവശ്യ ഛർദ്ദൽ ശബ്ദമോ ഉണ്ടാക്കരുത്.',
      en: 'Avoid harsh throat popping or straining when pronouncing Sakinah Hamza.',
    },
    examplesAr: ['أَنْعَمْتَ', 'يُؤْمِنُونَ', 'السَّمَاءُ'],
    compareGroupId: 'cmp_aqsa_halq',
  },
  {
    id: 'letter_haa_throat',
    makhrajOrder: 3,
    alphaOrder: 27,
    letterAr: 'هـ',
    nameAr: 'هَاء',
    nameMl: 'ഹാഅ് (ചെറിയ ഹാഅ്)',
    nameEn: 'Haa (Deep Throat)',
    zone: 'halq',
    subZoneAr: 'أَقْصَى الْحَلْقِ',
    subZone: {
      ml: 'തൊണ്ടയുടെ അങ്ങേ അറ്റം (സ്വരതന്തുക്കൾ)',
      en: 'Deepest throat (vocal cords)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/halq_aqsa.png',
    articulation: {
      ml: 'സ്വരതന്തുക്കൾ അല്പം മാത്രം തുറന്ന് മൃദുവായ ശ്വാസപ്രവാഹത്തോടെ തൊണ്ടയുടെ അങ്ങേ അറ്റത്തുനിന്ന് ഉച്ചരിക്കുന്നു.',
      en: 'Produced with smooth open airflow from the vocal cords at the deepest throat.',
    },
    mistakeToAvoid: {
      ml: 'പദത്തിന്റെ അവസാനത്തിലോ സുകൂനിലോ വരുമ്പോൾ ശബ്ദം ദുർബലമായി മറഞ്ഞുപോകാതെ വ്യക്തമാക്കുക.',
      en: 'Keep it audible on Sukoon or at word endings rather than letting it fade.',
    },
    examplesAr: ['اهْدِنَا', 'اللَّهُ', 'هُدًى'],
    compareGroupId: 'cmp_aqsa_halq',
  },
  {
    id: 'letter_ayn',
    makhrajOrder: 4,
    alphaOrder: 19,
    letterAr: 'ع',
    nameAr: 'عَيْن',
    nameMl: 'ഐൻ',
    nameEn: "'Ayn",
    zone: 'halq',
    subZoneAr: 'وَسَطُ الْحَلْقِ',
    subZone: {
      ml: 'തൊണ്ടയുടെ മധ്യഭാഗം (ലിസാനുൽ മിസ്മാർ)',
      en: 'Middle throat (epiglottis)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_ayn.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/halq_wasat.png',
    articulation: {
      ml: 'തൊണ്ടയുടെ മധ്യഭാഗത്തുള്ള എപ്പിഗ്ലോട്ടിസ് പിന്നിലേക്ക് അല്പം ചലിപ്പിച്ച് ശബ്ദത്തോടെയും നേർമയോടെയും ഉച്ചരിക്കുന്നു.',
      en: 'Smooth voiced resonance from the middle throat (epiglottis region); always light.',
    },
    mistakeToAvoid: {
      ml: 'ഐൻ ഉച്ചരിക്കുമ്പോൾ മൂക്കിലൂടെ ശബ്ദം കലർത്തുകയോ ഹംസ പോലെയാക്കുകയോ ചെയ്യരുത്.',
      en: 'Do not nasalize it or cut it off sharply like Hamza.',
    },
    examplesAr: ['عَلَيْهِمْ', 'يَعْلَمُونَ', 'نَعْبُدُ'],
    compareGroupId: 'cmp_wasat_halq',
  },
  {
    id: 'letter_haa_mid',
    makhrajOrder: 5,
    alphaOrder: 7,
    letterAr: 'ح',
    nameAr: 'حَاء',
    nameMl: 'ഹാഅ് (വലിയ ഹാഅ് / തൊണ്ടയിലെ ഹാഅ്)',
    nameEn: 'Haa (Middle Throat)',
    zone: 'halq',
    subZoneAr: 'وَسَطُ الْحَلْقِ',
    subZone: {
      ml: 'തൊണ്ടയുടെ മധ്യഭാഗം (ലിസാനുൽ മിസ്മാർ)',
      en: 'Middle throat (epiglottis)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_haa_mid.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/halq_wasat.png',
    articulation: {
      ml: 'തൊണ്ടയുടെ മധ്യഭാഗത്തുനിന്ന് ശുദ്ധവും തെളിഞ്ഞതുമായ വായു പ്രവാഹത്തോടെ ഉച്ചരിക്കുന്നു. هـ-നേക്കാൾ ഉയർന്നതും മൂർച്ചയുള്ളതുമായ ശ്വാസശബ്ദം.',
      en: 'Pure, crisp frictionless breath from the middle throat, sharper and higher than هـ.',
    },
    mistakeToAvoid: {
      ml: 'خ പോലെ കരകരപ്പുള്ള ശബ്ദമോ هـ പോലെ താഴ്ന്ന ശബ്ദമോ ആകാതെ മധ്യതൊണ്ടയിൽ തെളിച്ചത്തോടെ ഉച്ചരിക്കുക.',
      en: 'Avoid scraping the upper throat like خ or dropping too low like هـ.',
    },
    examplesAr: ['الرَّحْمَٰنِ', 'الْحَمْدُ', 'أَحَدٌ'],
    compareGroupId: 'cmp_wasat_halq',
  },
  {
    id: 'letter_ghayn',
    makhrajOrder: 6,
    alphaOrder: 20,
    letterAr: 'غ',
    nameAr: 'غَيْن',
    nameMl: 'ഗൈൻ',
    nameEn: 'Ghayn',
    zone: 'halq',
    subZoneAr: 'أَدْنَى الْحَلْقِ',
    subZone: {
      ml: 'തൊണ്ടയുടെ വായ്‌ഭാഗം (മുകൾഭാഗം)',
      en: 'Upper throat (near soft palate)',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/letter_ghayn.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/halq_adna.png',
    articulation: {
      ml: 'തൊണ്ടയുടെ ഏറ്റവും മുകൾഭാഗവും നാക്കിന്റെ വേരും ചേരുന്ന ഇടത്തുനിന്ന് ശബ്ദത്തോടെയും കനത്തിലും (തഫ്ഖീം) ഉച്ചരിക്കുന്നു.',
      en: 'Voiced always-heavy letter produced where the tongue root meets the soft palate.',
    },
    mistakeToAvoid: {
      ml: 'അമിതമായി കുലുക്കി ഉച്ചരിക്കുകയോ തൊണ്ടയിലെ ചുരണ്ടൽ ശബ്ദം കൂട്ടുകയോ ചെയ്യരുത്; കസ്റിൽ നേർപ്പിച്ചു പോകരുത്.',
      en: 'Avoid over-gargling or dropping Tafkheem when it carries Kasrah.',
    },
    examplesAr: ['غَيْرِ', 'الْمَغْضُوبِ', 'اسْتَغْفِرْ'],
    compareGroupId: 'cmp_adna_halq',
  },
  {
    id: 'letter_khaa',
    makhrajOrder: 7,
    alphaOrder: 8,
    letterAr: 'خ',
    nameAr: 'خَاء',
    nameMl: 'ഖാഅ്',
    nameEn: 'Khaa',
    zone: 'halq',
    subZoneAr: 'أَدْنَى الْحَلْقِ',
    subZone: {
      ml: 'തൊണ്ടയുടെ വായ്‌ഭാഗം (മുകൾഭാഗം)',
      en: 'Upper throat (near soft palate)',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/letter_khaa.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/halq_adna.png',
    articulation: {
      ml: 'തൊണ്ടയുടെ വായ്‌ഭാഗത്തുനിന്ന് ശ്വാസപ്രവാഹത്തോടെ എപ്പോഴും കനത്തിൽ (ഇസ്തിഅ്‌ലാഅ്) ഉച്ചരിക്കുന്ന അക്ഷരം.',
      en: 'Breath-heavy (Hams + Isti’la) letter from the upper throat near the soft palate.',
    },
    mistakeToAvoid: {
      ml: 'തൊണ്ടയിൽ അമിത പരുഷതയുണ്ടാക്കാതെയും നേർത്തു പോകാതെയും സുഗമമായ കനത്തോടെ ഉച്ചരിക്കുക.',
      en: 'Avoid excessive harsh scraping; keep smooth fullness even with Kasrah.',
    },
    examplesAr: ['خَالِدِينَ', 'أَخَذَ', 'خَلَقَ'],
    compareGroupId: 'cmp_adna_halq',
  },
  {
    id: 'letter_qaf',
    makhrajOrder: 8,
    alphaOrder: 22,
    letterAr: 'ق',
    nameAr: 'قَاف',
    nameMl: 'ഖാഫ്',
    nameEn: 'Qaf',
    zone: 'lisan',
    subZoneAr: 'أَقْصَى اللِّسَانِ مَعَ الْحَنَكِ اللَّحْمِيِّ',
    subZone: {
      ml: 'നാക്കിന്റെ അങ്ങേ അറ്റം + മൃദുവായ അണ്ണാക്ക്',
      en: 'Deepest tongue root + soft palate',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/letter_qaf.jpg',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_qaf_vs_kaf.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ ഏറ്റവും പിൻഭാഗം മുകളിലെ മൃദുവായ അണ്ണാക്കിൽ (ചെറുനാക്കിനരികിൽ) അമർത്തി കനത്തിൽ ഉച്ചരിക്കുന്നു. സുകൂനിൽ ശക്തമായ ഖൽഖലത്ത് ഉണ്ടാകും.',
      en: 'Deepest back of the tongue presses the fleshy soft palate; always heavy with Qalqalah on Sukoon.',
    },
    mistakeToAvoid: {
      ml: 'മുന്നോട്ടുള്ള കട്ടിയുള്ള അണ്ണാക്കിൽ തട്ടി ക (ك) പോലെയോ غ പോലെയോ ആകരുത്.',
      en: 'Do not move forward like ك or leave a gap like غ.',
    },
    examplesAr: ['قُلْ', 'خَلَقَ', 'الْفَلَقِ'],
    compareGroupId: 'cmp_qaf_kaf',
  },
  {
    id: 'letter_kaf',
    makhrajOrder: 9,
    alphaOrder: 23,
    letterAr: 'ك',
    nameAr: 'كَاف',
    nameMl: 'കാഫ്',
    nameEn: 'Kaf',
    zone: 'lisan',
    subZoneAr: 'أَقْصَى اللِّسَانِ مَعَ الْحَنَكِ الصُّلْبِ وَاللَّحْمِيِّ',
    subZone: {
      ml: 'നാക്കിന്റെ അങ്ങേ അറ്റം (ഖാഫിന് അല്പം മുന്നിൽ)',
      en: 'Back tongue slightly forward of Qaf',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_kaf.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_qaf_vs_kaf.jpg',
    articulation: {
      ml: 'ഖാഫിന്റെ സ്ഥാനത്തിന് അല്പം മുന്നിലായി കട്ടിയുള്ള അണ്ണാക്കും മൃദു അണ്ണാക്കും ചേരുന്ന ഭാഗത്ത് നാക്കിന്റെ പിൻഭാഗം തൊട്ട് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂനിൽ നേരിയ ശ്വാസം (ഹംസ്) വരും.',
      en: 'Articulated slightly forward of ق at the hard/soft palate junction; always light with gentle Hams on Sukoon.',
    },
    mistakeToAvoid: {
      ml: 'ഹംസ് അമിതമായി ശബ്ദമാക്കുകയോ പിന്നിലേക്ക് മാറ്റി ق പോലെ കനമാക്കുകയോ ചെയ്യരുത്.',
      en: 'Avoid over-aspirating Hams or pulling back into heavy ق.',
    },
    examplesAr: ['كَانَ', 'أَكْبَرُ', 'مَلِكِ'],
    compareGroupId: 'cmp_qaf_kaf',
  },
  {
    id: 'letter_jeem',
    makhrajOrder: 10,
    alphaOrder: 6,
    letterAr: 'ج',
    nameAr: 'جِيم',
    nameMl: 'ജീം',
    nameEn: 'Jeem',
    zone: 'lisan',
    subZoneAr: 'وَسَطُ اللِّسَانِ مَعَ وَسَطِ الْحَنَكِ الْأَعْلَى',
    subZone: {
      ml: 'നാക്കിന്റെ മധ്യം + മുകളിലെ അണ്ണാക്കിന്റെ മധ്യം',
      en: 'Middle tongue + middle hard palate',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_jeem.jpg',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_wasat_jeem_sheen_yaa.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ മധ്യഭാഗം മുകളിലെ അണ്ണാക്കിന്റെ മധ്യത്തിൽ പൂർണ്ണമായി ചേർത്ത് (വായു തടഞ്ഞു) നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത് ഉണ്ടാകും.',
      en: 'Middle of the tongue seals firmly against the middle hard palate; light with Qalqalah on Sukoon.',
    },
    mistakeToAvoid: {
      ml: 'അണ്ണാക്കിൽ പൂർണ്ണമായി ചേർക്കാതെ "ഴ" പോലെ അയവുള്ള ശബ്ദത്തിൽ ഓതരുത്.',
      en: 'Never soften into a French "zh" sound by leaving a gap.',
    },
    examplesAr: ['جَعَلَ', 'أَجْرٌ', 'الْحَجُّ'],
    compareGroupId: 'cmp_wasat_lisan',
  },
  {
    id: 'letter_sheen',
    makhrajOrder: 11,
    alphaOrder: 14,
    letterAr: 'ش',
    nameAr: 'شِين',
    nameMl: 'ശീൻ',
    nameEn: 'Sheen',
    zone: 'lisan',
    subZoneAr: 'وَسَطُ اللِّسَانِ (تَفَشِّي)',
    subZone: {
      ml: 'നാക്കിന്റെ മധ്യം (ചെറിയ വിടവോടെ വായു പരത്തുന്നു)',
      en: 'Middle tongue (open airflow gap)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_sheen.jpg',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_wasat_jeem_sheen_yaa.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ മധ്യഭാഗം അണ്ണാക്കിന് അടുത്തേക്ക് ഉയർത്തി ചെറിയ വിടവിലൂടെ വായു വായിൽ പരത്തി (തഫശ്ശി) നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു.',
      en: 'Middle tongue rises near the palate leaving a narrow channel for spreading breath (Tafashshi).',
    },
    mistakeToAvoid: {
      ml: 'ചുണ്ടുകൾ മുന്നോട്ട് കൂർപ്പിച്ച് ഉച്ചരിക്കരുത്; വായു പരത്തൽ സ്വാഭാവികമായി നാക്കിന്റെ മധ്യത്തിൽ നിന്നാകണം.',
      en: 'Do not protrude the lips; keep spreading airflow inside the mouth.',
    },
    examplesAr: ['شَكَرَ', 'أَشْهَدُ', 'بَشِيرٌ'],
    compareGroupId: 'cmp_wasat_lisan',
  },
  {
    id: 'letter_yaa_nonmadd',
    makhrajOrder: 12,
    alphaOrder: 29,
    letterAr: 'ي',
    nameAr: 'يَاء غَيْرُ الْمَدِّيَّةِ',
    nameMl: 'യാഅ് (ഹറകത്തുള്ളതും ലീനും)',
    nameEn: 'Yaa (Consonant / Leen)',
    zone: 'lisan',
    subZoneAr: 'وَسَطُ اللِّسَانِ',
    subZone: {
      ml: 'നാക്കിന്റെ മധ്യഭാഗം അണ്ണാക്കിലേക്ക് ഉയർത്തുന്നു',
      en: 'Middle tongue arched toward palate',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_yaa_nonmadd.jpg',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_wasat_jeem_sheen_yaa.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ മധ്യഭാഗം അണ്ണാക്കിന് നേരെ വളച്ച് തുറന്ന പാതയിലൂടെ ശബ്ദത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു.',
      en: 'Middle tongue arches toward the middle palate with open voiced flow; always light.',
    },
    mistakeToAvoid: {
      ml: 'ശദ്ദ് ഉള്ളപ്പോൾ അമിതമായി അമർത്തി ج പോലെയോ കനമുള്ളതായോ ആക്കരുത്.',
      en: 'When doubled (Shaddah), keep crisp without closing completely like ج.',
    },
    examplesAr: ['يَوْمِ', 'إِيَّاكَ', 'بَيْتٍ'],
    compareGroupId: 'cmp_wasat_lisan',
  },
  {
    id: 'letter_daad',
    makhrajOrder: 13,
    alphaOrder: 16,
    letterAr: 'ض',
    nameAr: 'ضَاد',
    nameMl: 'ള്വാദ്',
    nameEn: 'Daad',
    zone: 'lisan',
    subZoneAr: 'حَافَةُ اللِّسَانِ مَعَ الْأَضْرَاسِ الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ വശം (അരികിൻഭാഗം) + മുകളിലെ അണപ്പല്ലുകൾ',
      en: 'Tongue side edge(s) + upper molars',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/makhraj_daad_sagittal.jpg',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_daad_dental.png',
    articulation: {
      ml: 'നാക്കിന്റെ ഒരു വശമോ ഇരുവശങ്ങളുമോ മുകളിലെ അണപ്പല്ലുകളുടെ ഉൾവശത്ത് അമർത്തി പിൻഭാഗം ഉയർത്തി കനത്തോടും നീളത്തോടും (ഇസ്തിത്വാല) ഉച്ചരിക്കുന്നു.',
      en: 'Side edge(s) of the tongue press against the inner upper molars with back-tongue elevation and Istitalah lengthening.',
    },
    mistakeToAvoid: {
      ml: 'നാക്കിന്റെ അറ്റം മാത്രം തട്ടി د പോലെയോ പുറത്തേക്കിട്ട് ظ പോലെയോ ഉച്ചരിക്കരുത്.',
      en: 'Never articulate from the tongue tip like د or protrude between the teeth like ظ.',
    },
    examplesAr: ['الضَّالِّينَ', 'أَرْضًا', 'فَضْلٌ'],
    compareGroupId: 'cmp_daad_vs_dal_dhaa',
  },
  {
    id: 'letter_lam',
    makhrajOrder: 14,
    alphaOrder: 24,
    letterAr: 'ل',
    nameAr: 'لَام',
    nameMl: 'ലാം',
    nameEn: 'Lam',
    zone: 'lisan',
    subZoneAr: 'أَدْنَى حَافَةِ اللِّسَانِ إِلَى مُنْتَهَى طَرَفِهِ',
    subZone: {
      ml: 'നാക്കിന്റെ മുന്നറ്റത്തെ അരികുകൾ + മുകളിലെ പല്ലുകളുടെ ഊന്ന്',
      en: 'Front edges & tip of tongue + upper gum ridge',
    },
    weight: 'conditional',
    imagePath: '/assets/data/tajweed_ttq/makhraj_lam_dental.png',
    articulation: {
      ml: 'നാക്കിന്റെ മുൻവശത്തെ അരിക് മുകളിലെ മുൻപല്ലുകളുടെയും അണപ്പല്ലിന് മുന്നിലുള്ള പല്ലുകളുടെയും ഊനിൽ ചേർത്ത് ഉച്ചരിക്കുന്നു. സാധാരണ നേർമയും, "അല്ലാഹു" എന്ന പദത്തിൽ ഫത്ഹ്/ളമ്മിന് ശേഷം കനവുമാണ്.',
      en: 'Front edges of the tongue touch the upper gum ridge. Light everywhere except in the Name of Allah after Fathah/Dammah.',
    },
    mistakeToAvoid: {
      ml: 'സാധാരണ പദങ്ങളിൽ (وَلَا، لَطِيفٌ) കനമാക്കാതെയും സുകൂനിൽ ഖൽഖലത്ത് വരാതെയും ശ്രദ്ധിക്കുക.',
      en: 'Avoid thickening Lam in regular words or bouncing it on Sukoon.',
    },
    examplesAr: ['لَطِيفٌ', 'الْحَمْدُ', 'قُلْ هُوَ اللَّهُ'],
    compareGroupId: 'cmp_lam_noon_raa',
  },
  {
    id: 'letter_noon',
    makhrajOrder: 15,
    alphaOrder: 26,
    letterAr: 'ن',
    nameAr: 'نُون',
    nameMl: 'നൂൻ',
    nameEn: 'Noon',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ + الْخَيْشُوم',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ പല്ലിന്റെ കടയിൽ + മൂക്കിലൂടെ ഗുന്നത്ത്',
      en: 'Tongue tip at upper gum ridge + nasal Ghunnah',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_noon.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_noon_raa.png',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ ഊനിൽ (ലാമിന് അല്പം താഴെ) തൊടുന്നതോടൊപ്പം മൂക്കിന്റെ ഉൾഭാഗത്തിലൂടെയുള്ള മണം (ഗുന്നത്ത്) ചേർത്ത് ഉച്ചരിക്കുന്നു.',
      en: 'Tongue tip touches the upper gum ridge just below Lam while nasal Ghunnah resonates through Al-Khayshoom.',
    },
    mistakeToAvoid: {
      ml: 'നാക്കിന്റെ അറ്റം അമിതമായി പിറകിലേക്ക് മടക്കി ر പോലെയാക്കരുത്; സുകൂനിൽ തരില്ലാതെ തെളിച്ചം നൽകുക.',
      en: 'Do not curl the tongue back like ر; keep Ghunnah balanced.',
    },
    examplesAr: ['نَعْبُدُ', 'إِنَّ', 'مِنْ'],
    compareGroupId: 'cmp_noon_raa',
  },
  {
    id: 'letter_raa',
    makhrajOrder: 16,
    alphaOrder: 11,
    letterAr: 'ر',
    nameAr: 'رَاء',
    nameMl: 'റാഅ്',
    nameEn: 'Raa',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ ظَهْرِهِ',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റവും അല്പം മേൽഭാഗവും + മുകളിലെ ഊന്ന്',
      en: 'Tongue tip & upper surface + upper gum ridge',
    },
    weight: 'conditional',
    imagePath: '/assets/data/tajweed_ttq/letter_raa.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_noon_raa.png',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം അല്പം ഉൾവശത്തേക്ക് വളച്ച് മുകളിലെ ഊനിൽ നേരിയ വിടവോടെ തൊട്ട് ഉച്ചരിക്കുന്നു. ഫത്ഹ്/ളമ്മിൽ കനവും കസ്റിൽ നേർമയുമാണ്.',
      en: 'Tongue tip curls slightly against the upper gum ridge with a tiny central gap; heavy with Fathah/Dammah and light with Kasrah.',
    },
    mistakeToAvoid: {
      ml: 'നാക്കിന്റെ അറ്റം പലതവണ വിറപ്പിക്കുന്നത് (അമിത തക്‌രീർ) ഒഴിവാക്കുക — ഒറ്റത്തവണ മാത്രം മൃദുവായി തൊടുക.',
      en: 'Avoid multiple harsh trills (excess Takreer); use a single controlled tap.',
    },
    examplesAr: ['رَبِّ', 'رِزْقًا', 'الْعَصْرِ'],
    compareGroupId: 'cmp_noon_raa',
  },
  {
    id: 'letter_taa_heavy',
    makhrajOrder: 17,
    alphaOrder: 17,
    letterAr: 'ط',
    nameAr: 'طَاء',
    nameMl: 'ത്വാഅ് (കനത്ത ത്വാഅ്)',
    nameEn: 'Taa (Heavy)',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ أُصُولِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയിൽ + പിൻനാക്ക് ഉയർത്തി',
      en: 'Tongue tip at upper teeth base + raised back tongue',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/makhraj_taa_dal_taa.png',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയിൽ അമർത്തുകയും നാക്കിന്റെ പിൻഭാഗം ഉയർത്തി അണ്ണാക്കിലേക്ക് ചേർക്കുകയും ചെയ്ത് കനത്തിൽ ഉച്ചരിക്കുന്നു. സുകൂനിൽ ശക്തമായ ഖൽഖലത്ത്.',
      en: 'Tongue tip meets the base of the upper front teeth while the back tongue elevates fully toward the palate (strongest Arabic letter).',
    },
    mistakeToAvoid: {
      ml: 'പിൻനാക്ക് ഉയർത്താതെ ت പോലെ നേർത്തതാക്കരുത്; ശ്വാസം പുറത്തുവിട്ട് ഹംസ് ഉണ്ടാക്കരുത്.',
      en: 'Never drop the back tongue to sound like ت, and never add breathy Hams.',
    },
    examplesAr: ['طُوًى', 'مُحِيطٌ', 'أَطْعَمَهُمْ'],
    compareGroupId: 'cmp_taa_dal_taa',
  },
  {
    id: 'letter_dal',
    makhrajOrder: 18,
    alphaOrder: 9,
    letterAr: 'د',
    nameAr: 'دَال',
    nameMl: 'ദാൽ',
    nameEn: 'Dal',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ أُصُولِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയിൽ (പിൻനാക്ക് താഴ്ത്തി)',
      en: 'Tongue tip at upper teeth base (relaxed back tongue)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_taa_dal_taa.png',
    articulation: {
      ml: 'ط ഉത്ഭവിക്കുന്ന അതേ സ്ഥാനത്തുനിന്ന് നാക്കിന്റെ പിൻഭാഗം താഴ്ത്തി ശബ്ദത്തോടെ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂനിൽ ഖൽഖലത്ത് ഉണ്ട്.',
      en: 'Same front contact point as ط, but with relaxed flat back tongue; voiced and light with Qalqalah on Sukoon.',
    },
    mistakeToAvoid: {
      ml: 'ط പോലെ കനമാക്കുകയോ ت പോലെ ശ്വാസം കലർത്തുകയോ ചെയ്യരുത്.',
      en: 'Avoid making it heavy like ط or breathy like ت.',
    },
    examplesAr: ['دِينِ', 'قَدْ', 'أَحَدٌ'],
    compareGroupId: 'cmp_taa_dal_taa',
  },
  {
    id: 'letter_taa_light',
    makhrajOrder: 19,
    alphaOrder: 4,
    letterAr: 'ت',
    nameAr: 'تَاء',
    nameMl: 'താഅ് (നേർത്ത താഅ്)',
    nameEn: 'Taa (Light)',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ أُصُولِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയിൽ (നേർപ്പിച്ച്)',
      en: 'Tongue tip at upper teeth base (light + gentle Hams)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_taa_dal_taa.png',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ കടയിൽ ചേർത്ത് പിൻനാക്ക് താഴ്ത്തി നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂനിൽ മൃദുവായ ശ്വാസം (ഹംസ്) കേൾക്കും.',
      en: 'Tongue tip at the base of the upper front teeth with flat back tongue; always light with gentle Hams on Sukoon.',
    },
    mistakeToAvoid: {
      ml: 'നാക്കിന്റെ അറ്റം കൂടുതൽ ഉള്ളിലേക്ക് വലിക്കാതെ കൃത്യമായി പല്ലിന്റെ കടയിൽ തൊടുക; ശ്വാസം അമിതമായി "ച്ച" പോലെയാക്കരുത്.',
      en: 'Avoid retroflex curling or harsh affricate "ts" breathiness.',
    },
    examplesAr: ['تَبَّتْ', 'أَنْعَمْتَ', 'كَوْثَرَ'],
    compareGroupId: 'cmp_taa_dal_taa',
  },
  {
    id: 'letter_saad',
    makhrajOrder: 20,
    alphaOrder: 15,
    letterAr: 'ص',
    nameAr: 'صَاد',
    nameMl: 'സ്വാദ് (കനത്ത സഫീർ)',
    nameEn: 'Saad',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ الثَّنَايَا السُّفْلَى',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം കീഴത്തെ മുൻപല്ലിന് സമീപം + പിൻനാക്ക് ഉയർത്തി',
      en: 'Tongue tip near lower front teeth + raised back tongue',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/makhraj_saad_seen_zay.png',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം താഴത്തെ മുൻപല്ലുകളുടെ ഉൾവശത്തേക്ക് താഴ്ത്തുകയും പിൻനാക്ക് മുകളിലേക്ക് ഉയർത്തുകയും ചെയ്ത് കനത്ത സഫീർ (വിസിൽ) ശബ്ദത്തോടെ ഉച്ചരിക്കുന്നു.',
      en: 'Tongue tip near lower incisors while the back tongue elevates high for heavy Safir resonance.',
    },
    mistakeToAvoid: {
      ml: 'ചുണ്ടുകൾ കൂർപ്പിച്ച് "ഷ്വ" ആക്കരുത്; കനം നാക്കിന്റെ പിൻഭാഗത്തുനിന്നാണ് വരേണ്ടത്.',
      en: 'Do not round the lips to fake heaviness; elevate the back tongue instead.',
    },
    examplesAr: ['الصِّرَاطَ', 'صَالِحًا', 'أَصْحَابُ'],
    compareGroupId: 'cmp_saad_seen_zay',
  },
  {
    id: 'letter_seen',
    makhrajOrder: 21,
    alphaOrder: 13,
    letterAr: 'س',
    nameAr: 'سِين',
    nameMl: 'സീൻ (നേർത്ത സഫീർ)',
    nameEn: 'Seen',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ الثَّنَايَا السُّفْلَى',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം കീഴത്തെ മുൻപല്ലിന് സമീപം (പിൻനാക്ക് താഴ്ത്തി)',
      en: 'Tongue tip near lower front teeth (flat back tongue)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_saad_seen_zay.png',
    articulation: {
      ml: 'ص ഉത്ഭവിക്കുന്ന അതേ മുൻസ്ഥാനത്തുനിന്ന് നാക്കിന്റെ പിൻഭാഗം താഴ്ത്തി ശുദ്ധവും നേർപ്പിച്ചതുമായ സഫീർ ശബ്ദത്തിൽ ഉച്ചരിക്കുന്നു.',
      en: 'Same front position as ص, with relaxed back tongue for a crisp, light whistle (Safir).',
    },
    mistakeToAvoid: {
      ml: 'കനമുള്ള ص-ക്ക് അടുത്തു വരുമ്പോൾ س കനമായി പോകാതെ ശ്രദ്ധിക്കുക.',
      en: 'Keep س strictly light even next to heavy letters.',
    },
    examplesAr: ['سَبَّحَ', 'بِسْمِ', 'مُسْتَقِيمَ'],
    compareGroupId: 'cmp_saad_seen_zay',
  },
  {
    id: 'letter_zay',
    makhrajOrder: 22,
    alphaOrder: 12,
    letterAr: 'ز',
    nameAr: 'زَاي',
    nameMl: 'സായ്',
    nameEn: 'Zay',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ الثَّنَايَا السُّفْلَى',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം കീഴത്തെ മുൻപല്ലിന് സമീപം (ശബ്ദത്തോടെ)',
      en: 'Tongue tip near lower front teeth (voiced buzzing Safir)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_saad_seen_zay.png',
    articulation: {
      ml: 'സീൻ ഉച്ചരിക്കുന്ന അതേ സ്ഥാനത്തുനിന്ന് സ്വരതന്തുക്കളുടെ കമ്പനത്തോടെ (ശബ്ദത്തോടെ) മൂർച്ചയുള്ള സഫീർ ശബ്ദത്തിൽ നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു.',
      en: 'Articulated at the same site as س with full vocal-cord vibration (buzzing Safir); always light.',
    },
    mistakeToAvoid: {
      ml: 'ذ പോലെ പല്ലുകൾക്കിടയിലേക്ക് നാക്ക് നീട്ടാതെ പല്ലുകൾക്ക് ഉള്ളിൽനിന്ന് ഉച്ചരിക്കുക.',
      en: 'Do not place the tongue between the teeth like ذ.',
    },
    examplesAr: ['زَكَرِيَّا', 'رِزْقًا', 'الْمِيزَانِ'],
    compareGroupId: 'cmp_saad_seen_zay',
  },
  {
    id: 'letter_dhaa',
    makhrajOrder: 23,
    alphaOrder: 18,
    letterAr: 'ظ',
    nameAr: 'ظَاء',
    nameMl: 'ളാഅ് (കനത്ത ളാഅ്)',
    nameEn: 'Dhaa (Heavy)',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ أَطْرَافِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലിന്റെ അഗ്രത്തിൽ + പിൻനാക്ക് ഉയർത്തി',
      en: 'Tongue tip at upper front teeth edge + raised back tongue',
    },
    weight: 'heavy',
    imagePath: '/assets/data/tajweed_ttq/makhraj_dhaa_dhal_thaa_hd.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊടുകയും നാക്കിന്റെ പിൻഭാഗം മുകളിലേക്ക് ഉയർത്തുകയും ചെയ്ത് കനത്തിൽ ഉച്ചരിക്കുന്നു.',
      en: 'Tongue tip touches the edge of the upper front teeth while the back tongue rises high for heavy Tafkheem.',
    },
    mistakeToAvoid: {
      ml: 'നാക്ക് പുറത്തേക്ക് തള്ളാതെ ذ പോലെ നേർത്തതാക്കാതെ കൃത്യമായി കനത്തോടെ ഉച്ചരിക്കുക.',
      en: 'Keep back tongue elevated so it never collapses into light ذ.',
    },
    examplesAr: ['ظَلَمُوا', 'عَظِيمٌ', 'انْظُرْ'],
    compareGroupId: 'cmp_dhaa_dhal_thaa',
  },
  {
    id: 'letter_dhal',
    makhrajOrder: 24,
    alphaOrder: 10,
    letterAr: 'ذ',
    nameAr: 'ذَال',
    nameMl: 'ദാൽ (മൃദുവായ ദാൽ)',
    nameEn: 'Dhal',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ أَطْرَافِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലിന്റെ അഗ്രത്തിൽ (പിൻനാക്ക് താഴ്ത്തി)',
      en: 'Tongue tip at upper front teeth edge (flat back tongue)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_dhaa_dhal_thaa_hd.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ ചേർത്ത് പിൻനാക്ക് താഴ്ത്തി ശബ്ദത്തോടെയും നേർമയോടെയും ഉച്ചരിക്കുന്നു.',
      en: 'Tongue tip gently touches the edge of the upper front teeth with relaxed back tongue; voiced and light.',
    },
    mistakeToAvoid: {
      ml: 'ظ പോലെ കനമാക്കുകയോ ز പോലെ പല്ലിനുള്ളിൽനിന്ന് വിസിൽ ശബ്ദത്തിൽ ഓതുകയോ ചെയ്യരുത്.',
      en: 'Never thicken into ظ or pull inside to buzz like ز.',
    },
    examplesAr: ['ذَٰلِكَ', 'الَّذِي', 'أَخَذَ'],
    compareGroupId: 'cmp_dhaa_dhal_thaa',
  },
  {
    id: 'letter_thaa',
    makhrajOrder: 25,
    alphaOrder: 5,
    letterAr: 'ث',
    nameAr: 'ثَاء',
    nameMl: 'സാഅ് (നാവിന്റെ അറ്റത്തെ സാഅ്)',
    nameEn: 'Thaa',
    zone: 'lisan',
    subZoneAr: 'طَرَفُ اللِّسَانِ مَعَ أَطْرَافِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലിന്റെ അഗ്രത്തിൽ (ശ്വാസത്തോടെ)',
      en: 'Tongue tip at upper front teeth edge (soft breath)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_dhaa_dhal_thaa_hd.jpg',
    articulation: {
      ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊട്ട് നേർത്ത ശ്വാസപ്രവാഹത്തോടെ മൃദുവായി ഉച്ചരിക്കുന്നു.',
      en: 'Tongue tip meets the edge of the upper front teeth with gentle breathy airflow; always light.',
    },
    mistakeToAvoid: {
      ml: 'س പോലെ സഫീർ ശബ്ദത്തിലേക്ക് മാറിപ്പോകാതെ പല്ലിന്റെ അഗ്രത്തിൽ തൊടുക.',
      en: 'Do not pull the tongue inward and hiss like س.',
    },
    examplesAr: ['ثُمَّ', 'كَثِيرًا', 'الْكَوْثَرَ'],
    compareGroupId: 'cmp_dhaa_dhal_thaa',
  },
  {
    id: 'letter_faa',
    makhrajOrder: 26,
    alphaOrder: 21,
    letterAr: 'ف',
    nameAr: 'فَاء',
    nameMl: 'ഫാഅ്',
    nameEn: 'Faa',
    zone: 'shafatan',
    subZoneAr: 'بَطْنُ الشَّفَةِ السُّفْلَى مَعَ أَطْرَافِ الثَّنَايَا الْعُلْيَا',
    subZone: {
      ml: 'കീഴ്ചുണ്ടിന്റെ ഉൾഭാഗം + മുകളിലെ മുൻപല്ലുകളുടെ അറ്റം',
      en: 'Inner lower lip + edge of upper front teeth',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makhraj_faa_lips.png',
    articulation: {
      ml: 'മുകളിലെ മുൻപല്ലുകളുടെ അറ്റം കീഴ്ചുണ്ടിന്റെ ഉൾഭാഗത്ത് മൃദുവായി തൊട്ട് വായു പുറത്തുവിട്ട് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു.',
      en: 'Upper front teeth edges rest lightly on the inner surface of the lower lip with clean breath; always light.',
    },
    mistakeToAvoid: {
      ml: 'കീഴ്ചുണ്ടിന്റെ പുറംഭാഗം ഉപയോഗിക്കുകയോ ഇരു ചുണ്ടുകളും കൂട്ടി "പ" പോലെയാക്കുകയോ ചെയ്യരുത്.',
      en: 'Do not close both lips together like "p" or bite the outer lip.',
    },
    examplesAr: ['فِيهِ', 'فَشَكَرَ', 'مُفْلِحُونَ'],
    compareGroupId: 'cmp_shafatan',
  },
  {
    id: 'letter_waw_nonmadd',
    makhrajOrder: 27,
    alphaOrder: 28,
    letterAr: 'و',
    nameAr: 'وَاو غَيْرُ الْمَدِّيَّةِ',
    nameMl: 'വാവ് (ഹറകത്തുള്ളതും ലീനും)',
    nameEn: 'Waw (Consonant / Leen)',
    zone: 'shafatan',
    subZoneAr: 'الشَّفَتَانِ (بِانْضِمَامِهِمَا)',
    subZone: {
      ml: 'ഇരു ചുണ്ടുകളും വട്ടത്തിൽ കൂർപ്പിച്ച്',
      en: 'Rounding both lips forward with open center',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_waw_nonmadd.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_waw_baa_meem.png',
    articulation: {
      ml: 'ഇരു ചുണ്ടുകളും മുന്നോട്ട് വട്ടത്തിൽ കൂർപ്പിച്ച് നടുവിൽ ചെറിയ വിടവിലൂടെ ശബ്ദം പുറത്തുവിട്ട് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു.',
      en: 'Both lips round forward cleanly leaving a central opening without touching teeth to lip; always light.',
    },
    mistakeToAvoid: {
      ml: 'മുകളിലെ പല്ല് കീഴ്ചുണ്ടിൽ തൊട്ട് ഇംഗ്ലീഷ് "V" പോലെയാക്കരുത്.',
      en: 'Never let upper teeth touch the lower lip (avoid "V" sound).',
    },
    examplesAr: ['وَلَا', 'يَوْمَ', 'خَوْفٍ'],
    compareGroupId: 'cmp_shafatan',
  },
  {
    id: 'letter_baa',
    makhrajOrder: 28,
    alphaOrder: 3,
    letterAr: 'ب',
    nameAr: 'بَاء',
    nameMl: 'ബാഅ്',
    nameEn: 'Baa',
    zone: 'shafatan',
    subZoneAr: 'الشَّفَتَانِ (بِانْطِبَاقِهِمَا)',
    subZone: {
      ml: 'ഇരു ചുണ്ടുകളും പൂർണ്ണമായി ചേർത്ത്',
      en: 'Complete closure of both lips',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_baa.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_waw_baa_meem.png',
    articulation: {
      ml: 'ഇരു ചുണ്ടുകളും ദൃഢമായി ചേർത്തുവെച്ച് തുറന്ന് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു. സുകൂൻ വരുമ്പോൾ ഖൽഖലത്ത് ഉണ്ടാകും.',
      en: 'Both lips close firmly and release cleanly; light with Qalqalah bounce when Sakinah.',
    },
    mistakeToAvoid: {
      ml: 'ചുണ്ടുകൾ അയവായി ചേർത്ത് م പോലെ മൂക്കിലേക്ക് ശബ്ദം കയറരുത്.',
      en: 'Avoid letting nasal resonance leak in as with م.',
    },
    examplesAr: ['بِسْمِ', 'حَبْلٌ', 'كَسَبَ'],
    compareGroupId: 'cmp_shafatan',
  },
  {
    id: 'letter_meem',
    makhrajOrder: 29,
    alphaOrder: 25,
    letterAr: 'م',
    nameAr: 'مِيم',
    nameMl: 'മീം',
    nameEn: 'Meem',
    zone: 'shafatan',
    subZoneAr: 'الشَّفَتَانِ + الْخَيْشُوم',
    subZone: {
      ml: 'ഇരു ചുണ്ടുകളും മൃദുവായി ചേർത്ത് + മൂക്കിലൂടെ ഗുന്നത്ത്',
      en: 'Gentle lip closure + nasal Ghunnah',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/letter_meem.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/makhraj_waw_baa_meem.png',
    articulation: {
      ml: 'ഇരു ചുണ്ടുകളും മൃദുവായി ചേർത്തുകൊണ്ട് മൂക്കിന്റെ ഉൾഭാഗത്തിലൂടെയുള്ള മണം (ഗുന്നത്ത്) ചേർത്ത് നേർപ്പിച്ച് ഉച്ചരിക്കുന്നു.',
      en: 'Both lips close softly while sound resonates smoothly through the nasal passage (Ghunnah).',
    },
    mistakeToAvoid: {
      ml: 'ഇഖ്ഫാഉ ശഫവിയിലോ ഇദ്ഗാമിലോ ചുണ്ടുകൾ അമിതമായി അമർത്തിപ്പിടിക്കരുത്.',
      en: 'Avoid pressing lips excessively hard during Meem Sakinah rules.',
    },
    examplesAr: ['مَالِكِ', 'ثُمَّ', 'عَلَيْهِمْ'],
    compareGroupId: 'cmp_shafatan',
  },
  {
    id: 'khayshoom_ghunnah',
    makhrajOrder: 30,
    alphaOrder: 30,
    letterAr: 'نّ · مّ',
    nameAr: 'الْخَيْشُومُ (الْغُنَّةُ)',
    nameMl: 'അൽ-ഖൈശൂം (ഗുന്നത്ത് — മണിക്കൽ)',
    nameEn: 'Al-Khayshoom (Nasal Ghunnah)',
    zone: 'khayshoom',
    subZoneAr: 'الْخَيْشُومُ (أَعْلَى الْأَنْفِ)',
    subZone: {
      ml: 'മൂക്കിന്റെ ഉൾഭാഗം (നൂൻ, മീം എന്നിവയുടെ മണം)',
      en: 'Nasal cavity (inherent resonance of Noon & Meem)',
    },
    weight: 'light',
    imagePath: '/assets/data/tajweed_ttq/makharij_sagittal_zones.png',
    secondaryImagePath: '/assets/data/tajweed_ttq/letter_noon.png',
    articulation: {
      ml: 'നൂൻ (ن), മീം (م) എന്നീ അക്ഷരങ്ങൾ ഉച്ചരിക്കുമ്പോൾ മൂക്കിന്റെ ഉൾവശമായ ഖൈശൂമിൽനിന്ന് ഉണ്ടാകുന്ന മണമാണ് ഗുന്നത്ത്. ശദ്ദുള്ള നൂനിലും മീമിലും ഇത് 2 ഹറകത്ത് നീളത്തിൽ വ്യക്തമാക്കണം.',
      en: 'Nasal resonance originating from the nasal cavity whenever Noon or Meem is articulated, held fully for 2 counts on Mushaddadah نّ and مّ.',
    },
    mistakeToAvoid: {
      ml: 'മറ്റു അക്ഷരങ്ങളിലേക്കോ മദ്ദ് അക്ഷരങ്ങളിലേക്കോ മൂക്കിലെ ശബ്ദം കലർത്തരുത്.',
      en: 'Keep nasal resonance restricted to Noon and Meem, never leaking into vowels.',
    },
    examplesAr: ['إِنَّ', 'عَمَّ', 'مِنْ مَّاءٍ'],
    compareGroupId: 'cmp_noon_raa',
  },
];

export const MAKHARIJ_COMPARISON_GROUPS: MakharijComparisonGroup[] = [
  {
    id: 'cmp_qaf_kaf',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ الْقَافِ وَالْكَافِ',
    title: {
      ml: 'ഖാഫ് (ق) vs കാഫ് (ك)',
      en: 'Qaf (ق) vs. Kaf (ك)',
    },
    subtitle: {
      ml: 'നാക്കിന്റെ പിൻഭാഗം തൊടുന്ന സ്ഥാനത്തിലെ ചെറിയ വ്യത്യാസവും കനവും',
      en: 'Soft palate deep contact (heavy) vs. forward palate junction (light)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_qaf_vs_kaf.jpg',
    items: [
      {
        lettersAr: 'ق',
        nameAr: 'القَاف',
        weight: 'heavy',
        posture: {
          ml: 'നാക്കിന്റെ അങ്ങേ അറ്റം മൃദുവായ അണ്ണാക്കിൽ (ചെറുനാക്കിനരികിൽ) അമർത്തുന്നു.',
          en: 'Deepest tongue root presses the fleshy soft palate.',
        },
        keyCue: {
          ml: 'എപ്പോഴും കനം (തഫ്ഖീം) · സുകൂനിൽ ഖൽഖലത്ത്',
          en: 'Always heavy · Qalqalah on Sukoon',
        },
        exampleAr: 'قُلْ · خَلَقَ',
      },
      {
        lettersAr: 'ك',
        nameAr: 'الكَاف',
        weight: 'light',
        posture: {
          ml: 'ഖാഫിന് അല്പം മുന്നിലായി കട്ടിയുള്ളതും മൃദുവായതുമായ അണ്ണാക്ക് ചേരുന്നിടത്ത് തൊടുന്നു.',
          en: 'Touches slightly forward at the hard/soft palate junction.',
        },
        keyCue: {
          ml: 'എപ്പോഴും നേർമ (തർഖീഖ്) · സുകൂനിൽ നേരിയ ഹംസ്',
          en: 'Always light · Gentle Hams breath on Sukoon',
        },
        exampleAr: 'كَانَ · أَكْبَرُ',
      },
    ],
    tip: {
      ml: 'ق ഉച്ചരിക്കുമ്പോൾ വായ നിറയുന്ന കനവും, ك ഉച്ചരിക്കുമ്പോൾ നേർത്ത ശബ്ദവും ഉറപ്പാക്കുക.',
      en: 'Keep Qaf resonant and deep in the back palate; keep Kaf crisp and forward.',
    },
  },
  {
    id: 'cmp_taa_dal_taa',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ الطَّاءِ وَالدَّالِ وَالتَّاءِ',
    title: {
      ml: 'ത്വാഅ് (ط) vs ദാൽ & താഅ് (د · ت)',
      en: 'Heavy Taa (ط) vs. Light Dal & Taa (د · ت)',
    },
    subtitle: {
      ml: 'ഒരേ മുൻസ്ഥാനം; എന്നാൽ നാക്കിന്റെ പിൻഭാഗം ഉയരുന്നതാണ് വ്യത്യാസം',
      en: 'Identical tongue-tip placement; back-tongue elevation separates ط from د/ت',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_taa_dal_taa.png',
    items: [
      {
        lettersAr: 'ط',
        nameAr: 'الطَّاء',
        weight: 'heavy',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റം മുൻപല്ലിന്റെ കടയിൽ ചേർക്കുമ്പോൾ നാക്കിന്റെ പിൻഭാഗം അണ്ണാക്കിലേക്ക് ഉയരുന്നു.',
          en: 'Tongue tip at upper gum base while back tongue rises high toward soft palate.',
        },
        keyCue: {
          ml: 'ഏറ്റവും ശക്തമായ കനം · ശക്തമായ ഖൽഖലത്ത് · ഹംസ് ഇല്ല',
          en: 'Strongest heavy posture · Strong Qalqalah · No breath leak',
        },
        exampleAr: 'طُوًى · مُحِيطٌ',
      },
      {
        lettersAr: 'د · ت',
        nameAr: 'الدَّالُ وَالتَّاء',
        weight: 'light',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റം അതേ സ്ഥാനത്ത് തൊടുമ്പോഴും നാക്കിന്റെ പിൻഭാഗം താഴ്ന്ന് പരന്നിരിക്കുന്നു.',
          en: 'Same tongue-tip touch, but back of the tongue stays relaxed and flat.',
        },
        keyCue: {
          ml: 'د: ശബ്ദവും ഖൽഖലത്തും · ت: നേർമയും സുകൂനിൽ ഹംസും',
          en: 'د: voiced + Qalqalah · ت: light + gentle Hams on Sukoon',
        },
        exampleAr: 'دِينِ · قَدْ · تَبَّتْ',
      },
    ],
    tip: {
      ml: 'ചിത്രത്തിൽ കാണുന്നതുപോലെ ط-യിൽ നാക്കിന്റെ പിൻഭാഗം മുകളിലേക്ക് വളഞ്ഞിരിക്കുന്നതും د/ت-യിൽ താഴ്ന്നിരിക്കുന്നതും ശ്രദ്ധിക്കുക.',
      en: 'Compare the back-tongue arch in the diagram: lifted for ط, flat for د and ت.',
    },
  },
  {
    id: 'cmp_saad_seen_zay',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ الصَّادِ وَالسِّينِ وَالزَّايِ',
    title: {
      ml: 'സ്വാദ് (ص) vs സീൻ & സായ് (س · ز)',
      en: 'Heavy Saad (ص) vs. Light Seen & Zay (س · ز)',
    },
    subtitle: {
      ml: 'സഫീർ (വിസിൽ) അക്ഷരങ്ങളിൽ കനവും നേർമയും വേർതിരിക്കുന്ന സ്ഥാനം',
      en: 'Comparing heavy back-tongue Safir (ص) against light flat Safir (س · ز)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_saad_seen_zay.png',
    items: [
      {
        lettersAr: 'ص',
        nameAr: 'الصَّاد',
        weight: 'heavy',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റം കീഴത്തെ പല്ലിനോട് ചേരുമ്പോൾ പിൻനാക്ക് പൂർണ്ണമായി ഉയരുന്നു.',
          en: 'Back of the tongue elevates toward soft palate while tip rests near lower incisors.',
        },
        keyCue: {
          ml: 'കനത്ത സഫീർ · ചുണ്ടുകൾ കൂർപ്പിക്കരുത്',
          en: 'Heavy Safir whistle · Keep lips neutral (do not round)',
        },
        exampleAr: 'الصِّرَاطَ · صَالِحًا',
      },
      {
        lettersAr: 'س · ز',
        nameAr: 'السِّينُ وَالزَّاي',
        weight: 'light',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റം അതേ സ്ഥാനത്ത് നിൽക്കുമ്പോൾ പിൻനാക്ക് താഴ്ന്നിരിക്കുന്നു.',
          en: 'Back tongue remains relaxed and low for crisp light airflow.',
        },
        keyCue: {
          ml: 'س: ശ്വാസമുള്ള നേർത്ത വിസിൽ · ز: സ്വരകമ്പനമുള്ള വിസിൽ',
          en: 'س: unvoiced light whistle · ز: voiced buzzing Safir',
        },
        exampleAr: 'السَّمَاءِ · رِزْقًا',
      },
    ],
    tip: {
      ml: 'ص ഉച്ചരിക്കുമ്പോൾ ചുണ്ടുകൾ മുന്നോട്ട് ഉരുട്ടാതെ നാക്കിന്റെ പിൻഭാഗം ഉയർത്തിയാണ് കനം വരുത്തേണ്ടത്.',
      en: 'Never round the lips for ص; heaviness comes purely from elevating the back tongue.',
    },
  },
  {
    id: 'cmp_dhaa_dhal_thaa',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ الظَّاءِ وَالذَّالِ وَالثَّاءِ',
    title: {
      ml: 'ളാഅ് (ظ) vs ദാൽ & സാഅ് (ذ · ث)',
      en: 'Heavy Dhaa (ظ) vs. Light Dhal & Thaa (ذ · ث)',
    },
    subtitle: {
      ml: 'മുൻപല്ലുകളുടെ അഗ്രത്തിൽ തൊടുന്ന മൂന്ന് അക്ഷരങ്ങളുടെ താരതമ്യം',
      en: 'Interdental tongue-tip letters: heavy elevated back vs. flat light tongue',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_dhaa_dhal_thaa_hd.jpg',
    items: [
      {
        lettersAr: 'ظ',
        nameAr: 'الظَّاء',
        weight: 'heavy',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റം മുകളിലെ മുൻപല്ലിന്റെ അഗ്രത്തിൽ തൊടുമ്പോൾ പിൻനാക്ക് ഉയർന്നിരിക്കുന്നു.',
          en: 'Tongue tip at upper incisors edge with high back-tongue elevation.',
        },
        keyCue: {
          ml: 'കനവും ഇത്വ്ബാഖും (ശബ്ദം വായിൽ നിറയുന്നു)',
          en: 'Heavy Tafkheem + Itbaq fullness',
        },
        exampleAr: 'ظَلَمُوا · عَظِيمٌ',
      },
      {
        lettersAr: 'ذ · ث',
        nameAr: 'الذَّالُ وَالثَّاء',
        weight: 'light',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റം അതേ പല്ലഗ്രത്തിൽ തൊടുന്നു; എന്നാൽ പിൻനാക്ക് പൂർണ്ണമായി താഴ്ന്നിരിക്കുന്നു.',
          en: 'Same upper teeth edge contact with flat, relaxed back tongue.',
        },
        keyCue: {
          ml: 'ذ: ശബ്ദത്തോടെ · ث: നേർത്ത ശ്വാസത്തോടെ (ഹംസ്)',
          en: 'ذ: voiced light · ث: unvoiced breathy light',
        },
        exampleAr: ['ذَٰلِكَ · ثُمَّ'].join(''),
      },
    ],
    tip: {
      ml: 'ഉദാഹരണമായി "أَنْذَرَ"-യും "انْظُرْ"-ഉം മാറിപ്പോകാതെ ذ നേർപ്പിച്ചും ظ കനത്തിലും ഓതുക.',
      en: 'Practice minimal pairs like ذ vs ظ carefully so ذ never absorbs heaviness.',
    },
  },
  {
    id: 'cmp_wasat_lisan',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ الْجِيمِ وَالشِّينِ وَالْيَاءِ',
    title: {
      ml: 'ജീം (ج) vs ശീൻ (ش) vs യാഅ് (ي)',
      en: 'Jeem (ج) vs. Sheen (ش) vs. Yaa (ي)',
    },
    subtitle: {
      ml: 'നാക്കിന്റെ മധ്യഭാഗത്തുനിന്നുള്ള 3 അക്ഷരങ്ങളുടെ അണ്ണാക്കുമായുള്ള അകലം',
      en: 'Full closure (ج) vs. narrow spreading gap (ش) vs. open voiced arch (ي)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_wasat_jeem_sheen_yaa.jpg',
    items: [
      {
        lettersAr: 'ج',
        nameAr: 'الجِيم',
        weight: 'light',
        posture: {
          ml: 'നാക്കിന്റെ മധ്യം അണ്ണാക്കിൽ പൂർണ്ണമായി ചേർന്ന് വായു തടയുന്നു.',
          en: 'Complete airtight closure between middle tongue and middle palate.',
        },
        keyCue: {
          ml: 'ശദ്ദും ജഹ്‌റും · സുകൂനിൽ ഖൽഖലത്ത്',
          en: 'Complete stop · Qalqalah on Sukoon',
        },
        exampleAr: 'جَعَلَ · أَجْرٌ',
      },
      {
        lettersAr: 'ش',
        nameAr: 'الشِّين',
        weight: 'light',
        posture: {
          ml: 'നാക്കിന്റെ മധ്യം ഉയർന്ന് ചെറിയ വിടവ് നൽകുന്നതിനാൽ വായു വായിൽ പരക്കുന്നു.',
          en: 'Small gap allows wide spreading airflow (Tafashshi).',
        },
        keyCue: {
          ml: 'തഫശ്ശി (വായു പരത്തൽ) · ഖൽഖലത്ത് ഇല്ല',
          en: 'Spreading breath · Continuous sound',
        },
        exampleAr: 'شَكَرَ · يَشَاءُ',
      },
      {
        lettersAr: 'ي',
        nameAr: 'اليَاء غَيْرُ المَدِّيَّة',
        weight: 'light',
        posture: {
          ml: 'നാക്കിന്റെ മധ്യം വളഞ്ഞ് തുറന്ന മാർഗ്ഗത്തിലൂടെ ശബ്ദം ഒഴുകുന്നു.',
          en: 'Arched tongue leaves open voiced resonance.',
        },
        keyCue: {
          ml: 'സ്വരകമ്പനമുള്ള സുഗമമായ ഒഴുക്ക്',
          en: 'Smooth voiced flow',
        },
        exampleAr: 'يَوْمِ · إِيَّاكَ',
      },
    ],
    tip: {
      ml: 'ج ഉച്ചരിക്കുമ്പോൾ അണ്ണാക്കിൽ ഉറപ്പിച്ചു പിടിക്കാനും ش-യിൽ വായു പരത്താനും ശ്രദ്ധിക്കുക.',
      en: 'Seal completely for ج; keep an open channel for ش and ي.',
    },
  },
  {
    id: 'cmp_wasat_halq',
    zone: 'halq',
    titleAr: 'مُقَارَنَةُ الْعَيْنِ وَالْحَاءِ',
    title: {
      ml: 'ഐൻ (ع) vs ഹാഅ് (ح)',
      en: "'Ayn (ع) vs. Haa (ح)",
    },
    subtitle: {
      ml: 'തൊണ്ടയുടെ മധ്യഭാഗത്തെ എപ്പിഗ്ലോട്ടിസ് മേഖലയിലെ ശബ്ദവും ശ്വാസവും',
      en: 'Middle throat resonance: voiced constriction (ع) vs. pure open breath (ح)',
    },
    diagramPath: '/assets/data/tajweed_ttq/halq_wasat.png',
    items: [
      {
        lettersAr: 'ع',
        nameAr: 'العَيْن',
        weight: 'light',
        posture: {
          ml: 'ലിസാനുൽ മിസ്മാർ അല്പം പിറകോട്ടമർന്ന് സ്വരതന്തുക്കളുടെ ശബ്ദത്തോടെ തെളിഞ്ഞു വരുന്നു.',
          en: 'Epiglottis draws back smoothly with voiced resonance.',
        },
        keyCue: {
          ml: 'തൊണ്ടയുടെ മധ്യത്തിൽനിന്നുള്ള മൃദുവായ ശബ്ദം (മൂക്കിൽ കലർത്തരുത്)',
          en: 'Smooth voiced middle-throat tone (zero nasalization)',
        },
        exampleAr: 'نَعْبُدُ · يَعْلَمُونَ',
      },
      {
        lettersAr: 'ح',
        nameAr: 'الحَاء',
        weight: 'light',
        posture: {
          ml: 'അതേ മധ്യതൊണ്ടയിൽനിന്ന് വായു ഒഴുക്കിലൂടെ മാത്രം ശുദ്ധമായ ശ്വാസശബ്ദമായി പുറത്തുവരുന്നു.',
          en: 'Same region with clean, sharp whispery breath (no voice cord buzz).',
        },
        keyCue: {
          ml: 'هـ-നേക്കാൾ തെളിഞ്ഞ മധ്യതൊണ്ട ശ്വാസം',
          en: 'Cleaner and sharper breath than deep-throat هـ',
        },
        exampleAr: 'الرَّحْمَٰنِ · الْحَمْدُ',
      },
    ],
    tip: {
      ml: 'ع ഉച്ചരിക്കുമ്പോൾ മൂക്ക് അടച്ചുപിടിച്ചാലും ശബ്ദത്തിന് മാറ്റം വരാൻ പാടില്ല; വരുകയാണെങ്കിൽ മൂക്കിൽ കലരുന്നുണ്ടെന്നർത്ഥം.',
      en: 'Pinching your nose while saying ع should not change its sound.',
    },
  },
  {
    id: 'cmp_adna_halq',
    zone: 'halq',
    titleAr: 'مُقَارَنَةُ الْغَيْنِ وَالْخَاءِ',
    title: {
      ml: 'ഗൈൻ (غ) vs ഖാഅ് (خ)',
      en: 'Ghayn (غ) vs. Khaa (خ)',
    },
    subtitle: {
      ml: 'തൊണ്ടയുടെ വായ്‌ഭാഗത്തുനിന്നുള്ള കനത്ത അക്ഷര ജോഡി',
      en: 'Upper throat heavy letters: voiced (غ) vs. breathy (خ)',
    },
    diagramPath: '/assets/data/tajweed_ttq/halq_adna.png',
    items: [
      {
        lettersAr: 'غ',
        nameAr: 'الغَيْن',
        weight: 'heavy',
        posture: {
          ml: 'നാക്കിന്റെ വേര് മൃദുവായ അണ്ണാക്കിനോട് ചേർന്ന് ശബ്ദത്തോടെ വരുന്നു.',
          en: 'Tongue root near soft palate with voiced vibration.',
        },
        keyCue: {
          ml: 'കനം + സ്വരശബ്ദം (അമിത കുലുക്കം വേണ്ട)',
          en: 'Voiced heavy resonance without harsh gargling',
        },
        exampleAr: 'غَيْرِ · الْمَغْضُوبِ',
      },
      {
        lettersAr: 'خ',
        nameAr: 'الخَاء',
        weight: 'heavy',
        posture: {
          ml: 'അതേ ഭാഗത്തുനിന്ന് ശ്വാസപ്രവാഹത്തോടെ കനത്തിൽ ഉച്ചരിക്കുന്നു.',
          en: 'Same upper throat region with strong breathy airflow.',
        },
        keyCue: {
          ml: 'കനം + ശ്വാസം (ഹംസ്)',
          en: 'Heavy + strong airflow (Hams)',
        },
        exampleAr: 'خَالِدِينَ · أَخَذَ',
      },
    ],
    tip: {
      ml: 'غ-യും خ-യും തൊണ്ടയുടെ മുകൾഭാഗത്താണ്; പക്ഷെ അമിതമായി ചുരണ്ടാതെ സുഗമമായ കനത്തിൽ ഉച്ചരിക്കുക.',
      en: 'Keep both smooth and elevated without scraping the throat excessively.',
    },
  },
  {
    id: 'cmp_aqsa_halq',
    zone: 'halq',
    titleAr: 'مُقَارَنَةُ الْهَمْزَةِ وَالْهَاءِ (وَ ح)',
    title: {
      ml: 'ഹംസ (ء) & ഹാഅ് (هـ) · (هـ vs ح)',
      en: 'Hamza (ء) & Haa (هـ) · Deep vs. Middle Throat',
    },
    subtitle: {
      ml: 'തൊണ്ടയുടെ അങ്ങേ അറ്റത്തുള്ള സ്വരതന്തുക്കളുടെ ഉച്ചാരണവും ح-യുമായുള്ള വ്യത്യാസവും',
      en: 'Vocal cords stop (ء) vs. deep open breath (هـ) vs. middle-throat (ح)',
    },
    diagramPath: '/assets/data/tajweed_ttq/halq_aqsa.png',
    secondaryDiagramPath: '/assets/data/tajweed_ttq/letter_haa_mid.png',
    items: [
      {
        lettersAr: 'ء · هـ',
        nameAr: 'أَقْصَى الحَلْق',
        weight: 'light',
        posture: {
          ml: 'തൊണ്ടയുടെ ഏറ്റവും താഴെയുള്ള സ്വരതന്തുക്കളിൽനിന്ന് ء (അടച്ചു തുറക്കൽ), هـ (തുറന്ന ശ്വാസം) എന്നിവ വരുന്നു.',
          en: 'Deepest throat at vocal cords: crisp release for ء, deep soft breath for هـ.',
        },
        keyCue: {
          ml: 'രണ്ടും എപ്പോഴും നേർപ്പിച്ചത് · هـ താഴ്ന്ന തൊണ്ടയിൽനിന്ന്',
          en: 'Both light · هـ originates deepest near chest',
        },
        exampleAr: 'أَنَا · اهْدِنَا',
      },
      {
        lettersAr: 'ح',
        nameAr: 'وَسَطُ الحَلْق',
        weight: 'light',
        posture: {
          ml: 'هـ-നേക്കാൾ അല്പം മുകളിൽ തൊണ്ടയുടെ മധ്യഭാഗത്തുനിന്നാണ് ح ഉത്ഭവിക്കുന്നത്.',
          en: 'Articulated higher up at the middle throat (epiglottis).',
        },
        keyCue: {
          ml: 'ഹൃദയത്തിൽനിന്ന് ആശ്വസിക്കുംപോലെ മധ്യതൊണ്ടയിലെ തെളിഞ്ഞ ശ്വാസം',
          en: 'Clear, sharp breath higher in the middle throat',
        },
        exampleAr: 'حَمِدَ · الرَّحِيمِ',
      },
    ],
    tip: {
      ml: '"يَهْدِي" (هـ) ഉം "أَحَدٌ" (ح) ഉം തമ്മിലുള്ള തൊണ്ടയുടെ ആഴത്തിലെ വ്യത്യാസം ശ്രദ്ധിക്കുക.',
      en: 'Feel the vertical throat shift between lower هـ and middle ح.',
    },
  },
  {
    id: 'cmp_noon_raa',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ النُّونِ وَالرَّاءِ',
    title: {
      ml: 'നൂൻ (ن) vs റാഅ് (ر)',
      en: 'Noon (ن) vs. Raa (ر)',
    },
    subtitle: {
      ml: 'മൂക്കിലൂടെയുള്ള ഗുന്നത്ത് (ن) vs നാവിൻതുമ്പിന്റെ പുറംഭാഗം (ر)',
      en: 'Nasal Khayshoom resonance (ن) vs. curled tongue-tip tap (ر)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_noon_raa.png',
    items: [
      {
        lettersAr: 'ن',
        nameAr: 'النُّون',
        weight: 'light',
        posture: {
          ml: 'നാവിൻതുമ്പ് മുകളിലെ പല്ലിന്റെ കടയിൽ തൊടുമ്പോൾ ശബ്ദത്തിന്റെ ഒരു ഭാഗം മൂക്കിലൂടെ (ഖൈശൂം) പുറത്തുവരുന്നു.',
          en: 'Tongue tip touches upper gum ridge while air resonates through the nasal passage.',
        },
        keyCue: {
          ml: 'ഗുന്നത്ത് (മൂക്കിലെ മണം) നിർബന്ധം · എപ്പോഴും നേർമ',
          en: 'Inherent nasal Ghunnah · Always light',
        },
        exampleAr: 'نَعْبُدُ · إِنَّ',
      },
      {
        lettersAr: 'ر',
        nameAr: 'الرَّاء',
        weight: 'conditional',
        posture: {
          ml: 'നാക്കിന്റെ അറ്റവും മേൽഭാഗവും അല്പം ഉള്ളിലേക്ക് വളച്ച് ഊനിൽ തൊടുന്നു; മൂക്കിൽ ശബ്ദം കലരുന്നില്ല.',
          en: 'Tip & upper back of tip curl gently against the upper gum ridge; zero nasal resonance.',
        },
        keyCue: {
          ml: 'ഫത്ഹ്/ളമ്മിൽ കനം · കസ്റിൽ നേർമ · അമിത വിറയൽ വേണ്ട',
          en: 'Heavy on Fathah/Dammah · Light on Kasrah · Single tap',
        },
        exampleAr: 'رَبِّ · رِزْقًا',
      },
    ],
    tip: {
      ml: 'ചിത്രത്തിൽ നൂനിന് മൂക്കിനുള്ളിൽ (خيشوم) ശബ്ദതരംഗങ്ങൾ കാണാം; റാഇന് വായിലൂടെ മാത്രമാണ് ഒഴുക്ക്.',
      en: 'Notice the glowing nasal chamber in ن vs. oral-only path in ر.',
    },
  },
  {
    id: 'cmp_lam_noon_raa',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ اللَّامِ وَالنُّونِ وَالرَّاءِ',
    title: {
      ml: 'ലാം (ل) vs നൂൻ (ن) · റാഅ് (ر)',
      en: 'Lam (ل) vs. Noon (ن) · Raa (ر)',
    },
    subtitle: {
      ml: 'നാക്കിന്റെ മുന്നറ്റത്തെ അരികുകൾ തൊടുന്ന സ്ഥലങ്ങൾ (ദന്ത മാപ്പ് താരതമ്യം)',
      en: 'Comparing the broad front-edge ridge (ل) vs. central tip points (ن · ر)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_lam_dental.png',
    secondaryDiagramPath: '/assets/data/tajweed_ttq/makhraj_taraf_tip.png',
    items: [
      {
        lettersAr: 'ل',
        nameAr: 'اللَّام',
        weight: 'conditional',
        posture: {
          ml: 'നാക്കിന്റെ മുൻഭാഗത്തെ അരികുകൾ മുൻപല്ലു മുതൽ ചിരിപ്പല്ലു വരെയുള്ള ഊനിൽ ചേരുന്നു.',
          en: 'Broad front tongue edges touch across the upper front and premolar gum ridge.',
        },
        keyCue: {
          ml: 'ഏറ്റവും വിശാലമായ ഉച്ചാരണ സ്ഥാനം · اللَّهُ-വിൽ മാത്രം കനം',
          en: 'Widest edge contact · Heavy only in اللَّهُ after Fathah/Dammah',
        },
        exampleAr: 'لَهُ · قُلْ هُوَ اللَّهُ',
      },
      {
        lettersAr: 'ن · ر',
        nameAr: 'النُّونُ وَالرَّاء',
        weight: 'conditional',
        posture: {
          ml: 'ن: ലാമിന് അല്പം താഴെ നാക്കിന്റെ അറ്റം + മൂക്കിൽ ഗുന്നത്ത്. ر: നാക്കിന്റെ അറ്റവും മേൽഭാഗവും അല്പം പിറകിലായി.',
          en: 'ن touches central tip slightly below ل with nasal Ghunnah; ر curls tip slightly inward.',
        },
        keyCue: {
          ml: 'ن (മണം) · ر (ഒറ്റത്തവണ തട്ടൽ, അമിത വിറയൽ വേണ്ട)',
          en: 'ن has nasal resonance · ر uses single controlled tip tap',
        },
        exampleAr: 'نَعْبُدُ · رَبِّ',
      },
    ],
    tip: {
      ml: 'പല്ല് മാപ്പിലെ മഞ്ഞ ചതുരങ്ങൾ ലാമിന്റെ വിശാലമായ തൊടൽ സ്ഥലം വ്യക്തമാക്കുന്നു.',
      en: 'Notice how broadly ل spans the upper gum ridge compared to the narrower central touch of ن and ر.',
    },
  },
  {
    id: 'cmp_shafatan',
    zone: 'shafatan',
    titleAr: 'مُقَارَنَةُ حُرُوفِ الشَّفَتَيْنِ (ف · و · ب · م)',
    title: {
      ml: 'ഫാഅ് (ف) vs വാവ് (و) · ബാഅ് (ب) · മീം (م)',
      en: 'Lip Letters: Faa (ف) vs. Waw (و) · Baa (ب) · Meem (م)',
    },
    subtitle: {
      ml: 'പല്ലും ചുണ്ടും (ف), ചുണ്ട് ഉരുട്ടൽ (و), ചുണ്ട് അടയ്ക്കൽ (ب/م) എന്നിവ തമ്മിലുള്ള വ്യത്യാസം',
      en: 'Labiodental (ف) vs. lip rounding (و) vs. oral closure (ب) vs. nasal closure (م)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_waw_baa_meem.png',
    secondaryDiagramPath: '/assets/data/tajweed_ttq/makhraj_faa_lips.png',
    items: [
      {
        lettersAr: 'ف · و',
        nameAr: 'الفَاءُ وَالوَاو',
        weight: 'light',
        posture: {
          ml: 'ف: മുകളിലെ പല്ല് കീഴ്ചുണ്ടിന്റെ ഉൾവശത്ത് തൊടുന്നു. و: പല്ല് തൊടാതെ ഇരു ചുണ്ടുകളും വട്ടത്തിൽ കൂർപ്പിക്കുന്നു.',
          en: 'ف uses upper teeth on inner lower lip; و rounds both lips without tooth contact.',
        },
        keyCue: {
          ml: 'വായുവിന്റെ വഴിയും ചുണ്ടിന്റെ ആകൃതിയും ശ്രദ്ധിക്കുക',
          en: 'Never mix V-like lip-bite into و',
        },
        exampleAr: 'فِيهِ · وَلَا',
      },
      {
        lettersAr: 'ب · م',
        nameAr: 'البَاءُ وَالمِيم',
        weight: 'light',
        posture: {
          ml: 'രണ്ടിലും ചുണ്ടുകൾ ചേരുന്നു; എന്നാൽ ب വായിലൂടെ മാത്രം തുറക്കുമ്പോൾ م മൂക്കിലൂടെയുള്ള ഗുന്നത്തോടെ പുറത്തുവരുന്നു.',
          en: 'Both close both lips; ب releases orally with Qalqalah on Sukoon while م resonates nasally.',
        },
        keyCue: {
          ml: 'ب: ശുദ്ധമായ ചുണ്ട് തുറക്കൽ · م: ഖൈശൂമിൽ ഗുന്നത്ത്',
          en: 'ب: pure oral stop · م: nasal Ghunnah chamber',
        },
        exampleAr: 'بِسْمِ · ثُمَّ',
      },
    ],
    tip: {
      ml: 'و ഉച്ചരിക്കുമ്പോൾ ഒരിക്കലും പല്ല് ചുണ്ടിൽ തൊടരുത്; മൃദുവായി ചുണ്ട് ഉരുട്ടുക മാത്രം ചെയ്യുക.',
      en: 'Keep upper teeth completely away from the lower lip when saying و.',
    },
  },
  {
    id: 'cmp_daad_vs_dal_dhaa',
    zone: 'lisan',
    titleAr: 'مُقَارَنَةُ الضَّادِ وَالدَّالِ وَالظَّاءِ',
    title: {
      ml: 'ള്വാദ് (ض) vs ദാൽ (د) & ളാഅ് (ظ)',
      en: 'Daad (ض) vs. Dal (د) & Dhaa (ظ)',
    },
    subtitle: {
      ml: 'അണപ്പല്ലിൽ അമർത്തുന്ന ള്വാദും നാക്കിന്റെ അറ്റത്തെ അക്ഷരങ്ങളും',
      en: 'Side-edge molar pressure (ض) vs. tongue-tip contact (د · ظ)',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_daad_sagittal.jpg',
    secondaryDiagramPath: '/assets/data/tajweed_ttq/makhraj_daad_dental.png',
    items: [
      {
        lettersAr: 'ض',
        nameAr: 'الضَّاد',
        weight: 'heavy',
        posture: {
          ml: 'നാക്കിന്റെ വശം മുകളിലെ അണപ്പല്ലുകളിൽ അമർത്തി (നീല അടയാളം) അൽപ്പം മുന്നോട്ട് തെന്നി (ഇസ്തിത്വാല) ഉച്ചരിക്കുന്നു.',
          en: 'Side edge(s) press upper molars firmly (blue zone) with slight forward Istitalah glide.',
        },
        keyCue: {
          ml: 'അണപ്പല്ല് അമർത്തൽ + ഇസ്തിത്വാല · ഖൽഖലത്ത് ഇല്ല',
          en: 'Molar compression + Istitalah · No Qalqalah bounce',
        },
        exampleAr: 'الضَّالِّينَ · أَرْضًا',
      },
      {
        lettersAr: 'د · ظ',
        nameAr: 'الدَّالُ وَالظَّاء',
        weight: 'conditional',
        posture: {
          ml: 'د: നാക്കിന്റെ അറ്റം പല്ലിന്റെ കടയിൽ തട്ടി ഖൽഖലത്തോടെ · ظ: അറ്റം പല്ലഗ്രത്തിൽ തൊട്ട്.',
          en: 'د taps upper teeth base; ظ touches upper teeth edge.',
        },
        keyCue: {
          ml: 'ض-നെ ഒരിക്കലും നാക്കിന്റെ അറ്റത്തേക്ക് മാറ്റരുത്',
          en: 'Never replace molar ض with tongue-tip د or ظ',
        },
        exampleAr: 'قَدْ · ظَلَمُوا',
      },
    ],
    tip: {
      ml: 'പല്ല് മാപ്പിലെ നീല നിറമുള്ള അണപ്പല്ലുകളിലാണ് ض അമരുന്നത്; മഞ്ഞ നിറമുള്ള മുൻഭാഗത്ത് ل/ن/ر എന്നിവയാണ്.',
      en: 'Use the dental map: blue molars = ض pressure zone; yellow front ridge = ل/ن/ر.',
    },
  },
  {
    id: 'cmp_jawf_vs_consonant',
    zone: 'jawf',
    titleAr: 'الْجَوْفُ مُقَابِلَ مَخَارِجِ الْفَمِ',
    title: {
      ml: 'മദ്ദ് (ا و ي — ജൗഫ്) vs വ്യഞ്ജനം (ء و ي)',
      en: 'Open Jawf Madd (ا و ي) vs. Articulated Consonants (ء و ي)',
    },
    subtitle: {
      ml: 'ശൂന്യമായ വായ്‌ക്കുഴിയിലൂടെ നീട്ടുന്ന മദ്ദും കൃത്യമായ സ്ഥാനത്തുനിന്നുള്ള ഉച്ചാരണവും',
      en: 'Unobstructed vocal-tract cavity vowels vs. fixed contact-point consonants',
    },
    diagramPath: '/assets/data/tajweed_ttq/makhraj_jawf_madd.jpg',
    secondaryDiagramPath: '/assets/data/tajweed_ttq/makharij_sagittal_zones.png',
    items: [
      {
        lettersAr: 'ا و ي',
        nameAr: 'مَخْرَجُ الجَوْف (الْمَدّ)',
        weight: 'conditional',
        posture: {
          ml: 'നാക്കോ ചുണ്ടോ തൊണ്ടയോ ശബ്ദത്തെ തടയാതെ തുറന്ന വഴിയിലൂടെ ശബ്ദം ഒഴുകി അവസാനിക്കുന്നു.',
          en: 'No tongue/lip contact; pure open resonance ending smoothly in air.',
        },
        keyCue: {
          ml: 'മൂക്കിൽ കലർത്താതെ 2+ ഹറകത്ത് നീട്ടൽ',
          en: 'Clean oral prolongation without nasal buzz',
        },
        exampleAr: 'نُوحِيهَا',
      },
      {
        lettersAr: 'ء · و · ي',
        nameAr: 'المَخَارِجُ المُحَقَّقَة',
        weight: 'light',
        posture: {
          ml: 'ء തൊണ്ടയിലും, ഹറകത്തുള്ള و ചുണ്ടിലും, ഹറകത്തുള്ള ي നാക്കിന്റെ മധ്യത്തിലും കൃത്യമായ സ്ഥാനത്താണ് ഉത്ഭവിക്കുന്നത്.',
          en: 'ء hits vocal cords, consonant و rounds lips, consonant ي arches middle tongue.',
        },
        keyCue: {
          ml: 'കൃത്യമായ ഉച്ചാരണ സ്ഥാനവും അക്ഷരഗുണവും',
          en: 'Definite contact/constriction point',
        },
        exampleAr: 'أَمَرَ · يَوْمَ · وَالْفَجْرِ',
      },
    ],
    tip: {
      ml: '"نُوحِيهَا" എന്ന ഒറ്റ പദത്തിൽ മൂന്ന് ജൗഫ് മദ്ദ് അക്ഷരങ്ങളും (و, ي, ا) ഒരുമിച്ച് പരിശീലിക്കാം.',
      en: 'The single word نُوحِيهَا contains all three Jawf Madd letters in sequence.',
    },
  },
];
