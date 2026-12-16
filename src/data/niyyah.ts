export type NiyyahRole = 'munfarid' | 'imam' | 'mamoom';

export interface FardNiyyahVariant {
  role: NiyyahRole;
  labelEn: string;
  labelMl: string;
  labelAr: string;
  arabic: string;
  transliterationMl: string;
  meaningMl: string;
  meaningEn: string;
}

export interface FardNiyyahPrayer {
  id: string;
  titleEn: string;
  titleMl: string;
  titleAr: string;
  rakaat: number;
  variants: FardNiyyahVariant[];
}

export interface GeneralNiyyahItem {
  id: string;
  titleEn: string;
  titleMl: string;
  titleAr: string;
  noteEn: string;
  noteMl: string;
  arabic: string;
  transliterationMl: string;
  meaningMl: string;
  meaningEn: string;
  pointsMl?: string[];
  pointsEn?: string[];
}

export const FARD_NIYYAH_PRAYERS: FardNiyyahPrayer[] = [
  {
    id: 'fajr',
    titleEn: 'Fajr (Dawn Prayer)',
    titleMl: 'സ്വുബ്ഹ് (ഫജ്ർ) നിസ്കാരം',
    titleAr: 'صلاة الصبح',
    rakaat: 2,
    variants: [
      {
        role: 'munfarid',
        labelEn: 'Individual (Munfarid)',
        labelMl: 'ഒറ്റയ്ക്ക് (മുൻഫരിദ്)',
        labelAr: 'منفرداً',
        arabic:
          'أُصَلِّي فَرْضَ الصُّبْحِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളസ്സ്വുബ്ഹി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഫജ്ർ ഫർള് രണ്ട് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the two obligatory Fard raka\'at of Fajr facing the Qiblah for Allah the Exalted.',
      },
      {
        role: 'imam',
        labelEn: 'Imam (Leading Prayer)',
        labelMl: 'ഇമാം (നിസ്കാരം നയിക്കുമ്പോൾ)',
        labelAr: 'إماماً',
        arabic:
          'أُصَلِّي فَرْضَ الصُّبْحِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً إِمَامًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളസ്സ്വുബ്ഹി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ഇമാമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഫജ്ർ ഫർള് രണ്ട് റക്അത്ത് ഇമാമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the two obligatory Fard raka\'at of Fajr as the Imam facing the Qiblah for Allah.',
      },
      {
        role: 'mamoom',
        labelEn: 'Ma\'moom (Following Imam)',
        labelMl: 'മഅ്മൂം (ഇമാമിനെ തുടർന്ന്)',
        labelAr: 'مأموماً',
        arabic:
          'أُصَلِّي فَرْضَ الصُّبْحِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً مَأْمُومًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളസ്സ്വുബ്ഹി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ മഅ്മൂമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഫജ്ർ ഫർള് രണ്ട് റക്അത്ത് മഅ്മൂമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the two obligatory Fard raka\'at of Fajr following the Imam facing the Qiblah for Allah.',
      },
    ],
  },
  {
    id: 'dhuhr',
    titleEn: 'Dhuhr (Noon Prayer)',
    titleMl: 'ളുഹർ നിസ്കാരം',
    titleAr: 'صلاة الظهر',
    rakaat: 4,
    variants: [
      {
        role: 'munfarid',
        labelEn: 'Individual (Munfarid)',
        labelMl: 'ഒറ്റയ്ക്ക് (മുൻഫരിദ്)',
        labelAr: 'منفرداً',
        arabic:
          'أُصَلِّي فَرْضَ الظُّهْرِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളള്ളുഹ്‌രി അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ളുഹർ ഫർള് നാല് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Dhuhr facing the Qiblah for Allah.',
      },
      {
        role: 'imam',
        labelEn: 'Imam (Leading Prayer)',
        labelMl: 'ഇമാം (നിസ്കാരം നയിക്കുമ്പോൾ)',
        labelAr: 'إماماً',
        arabic:
          'أُصَلِّي فَرْضَ الظُّهْرِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً إِمَامًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളള്ളുഹ്‌രി അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ഇമാമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ളുഹർ ഫർള് നാല് റക്അത്ത് ഇമാമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Dhuhr as the Imam facing the Qiblah for Allah.',
      },
      {
        role: 'mamoom',
        labelEn: 'Ma\'moom (Following Imam)',
        labelMl: 'മഅ്മൂം (ഇമാമിനെ തുടർന്ന്)',
        labelAr: 'مأموماً',
        arabic:
          'أُصَلِّي فَرْضَ الظُّهْرِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً مَأْمُومًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളള്ളുഹ്‌രി അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ മഅ്മൂമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ളുഹർ ഫർള് നാല് റക്അത്ത് മഅ്മൂമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Dhuhr following the Imam facing the Qiblah for Allah.',
      },
    ],
  },
  {
    id: 'asr',
    titleEn: 'Asr (Afternoon Prayer)',
    titleMl: 'അസർ നിസ്കാരം',
    titleAr: 'صلاة العصر',
    rakaat: 4,
    variants: [
      {
        role: 'munfarid',
        labelEn: 'Individual (Munfarid)',
        labelMl: 'ഒറ്റയ്ക്ക് (മുൻഫരിദ്)',
        labelAr: 'منفرداً',
        arabic:
          'أُصَلِّي فَرْضَ الْعَصْرِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ അസ്വ്‌രി അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് അസർ ഫർള് നാല് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Asr facing the Qiblah for Allah.',
      },
      {
        role: 'imam',
        labelEn: 'Imam (Leading Prayer)',
        labelMl: 'ഇമാം (നിസ്കാരം നയിക്കുമ്പോൾ)',
        labelAr: 'إماماً',
        arabic:
          'أُصَلِّي فَرْضَ الْعَصْرِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً إِمَامًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ അസ്വ്‌രി അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ഇമാമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് അസർ ഫർള് നാല് റക്അത്ത് ഇമാമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Asr as the Imam facing the Qiblah for Allah.',
      },
      {
        role: 'mamoom',
        labelEn: 'Ma\'moom (Following Imam)',
        labelMl: 'മഅ്മൂം (ഇമാമിനെ തുടർന്ന്)',
        labelAr: 'مأموماً',
        arabic:
          'أُصَلِّي فَرْضَ الْعَصْرِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً مَأْمُومًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ അസ്വ്‌രി അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ മഅ്മൂമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് അസർ ഫർള് നാല് റക്അത്ത് മഅ്മൂമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Asr following the Imam facing the Qiblah for Allah.',
      },
    ],
  },
  {
    id: 'maghrib',
    titleEn: 'Maghrib (Sunset Prayer)',
    titleMl: 'മഗ്‌രിബ് നിസ്കാരം',
    titleAr: 'صلاة المغرب',
    rakaat: 3,
    variants: [
      {
        role: 'munfarid',
        labelEn: 'Individual (Munfarid)',
        labelMl: 'ഒറ്റയ്ക്ക് (മുൻഫരിദ്)',
        labelAr: 'منفرداً',
        arabic:
          'أُصَلِّي فَرْضَ الْمَغْرِبِ ثَلَاثَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ മഗ്‌രിബി സലാസ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് മഗ്‌രിബ് ഫർള് മൂന്ന് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the three obligatory Fard raka\'at of Maghrib facing the Qiblah for Allah.',
      },
      {
        role: 'imam',
        labelEn: 'Imam (Leading Prayer)',
        labelMl: 'ഇമാം (നിസ്കാരം നയിക്കുമ്പോൾ)',
        labelAr: 'إماماً',
        arabic:
          'أُصَلِّي فَرْضَ الْمَغْرِبِ ثَلَاثَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً إِمَامًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ മഗ്‌രിബി സലാസ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ഇമാമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് മഗ്‌രിബ് ഫർള് മൂന്ന് റക്അത്ത് ഇമാമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the three obligatory Fard raka\'at of Maghrib as the Imam facing the Qiblah for Allah.',
      },
      {
        role: 'mamoom',
        labelEn: 'Ma\'moom (Following Imam)',
        labelMl: 'മഅ്മൂം (ഇമാമിനെ തുടർന്ന്)',
        labelAr: 'مأموماً',
        arabic:
          'أُصَلِّي فَرْضَ الْمَغْرِبِ ثَلَاثَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً مَأْمُومًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ മഗ്‌രിബി സലാസ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ മഅ്മൂമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് മഗ്‌രിബ് ഫർള് മൂന്ന് റക്അത്ത് മഅ്മൂമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the three obligatory Fard raka\'at of Maghrib following the Imam facing the Qiblah for Allah.',
      },
    ],
  },
  {
    id: 'isha',
    titleEn: 'Isha (Night Prayer)',
    titleMl: 'ഇശാഅ് നിസ്കാരം',
    titleAr: 'صلاة العشاء',
    rakaat: 4,
    variants: [
      {
        role: 'munfarid',
        labelEn: 'Individual (Munfarid)',
        labelMl: 'ഒറ്റയ്ക്ക് (മുൻഫരിദ്)',
        labelAr: 'منفرداً',
        arabic:
          'أُصَلِّي فَرْضَ الْعِشَاءِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ ഇശാഇ അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഇശാഅ് ഫർള് നാല് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Isha facing the Qiblah for Allah.',
      },
      {
        role: 'imam',
        labelEn: 'Imam (Leading Prayer)',
        labelMl: 'ഇമാം (നിസ്കാരം നയിക്കുമ്പോൾ)',
        labelAr: 'إماماً',
        arabic:
          'أُصَلِّي فَرْضَ الْعِشَاءِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً إِمَامًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ ഇശാഇ അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ഇമാമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഇശാഅ് ഫർള് നാല് റക്അത്ത് ഇമാമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Isha as the Imam facing the Qiblah for Allah.',
      },
      {
        role: 'mamoom',
        labelEn: 'Ma\'moom (Following Imam)',
        labelMl: 'മഅ്മൂം (ഇമാമിനെ തുടർന്ന്)',
        labelAr: 'مأموماً',
        arabic:
          'أُصَلِّي فَرْضَ الْعِشَاءِ أَرْبَعَ رَكَعَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً مَأْمُومًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ ഇശാഇ അർബഅ റകആതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ മഅ്മൂമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഇശാഅ് ഫർള് നാല് റക്അത്ത് മഅ്മൂമായി അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the four obligatory Fard raka\'at of Isha following the Imam facing the Qiblah for Allah.',
      },
    ],
  },
  {
    id: 'jumuah',
    titleEn: 'Jumu\'ah (Friday Prayer)',
    titleMl: 'ജുമുഅ നിസ്കാരം',
    titleAr: 'صلاة الجمعة',
    rakaat: 2,
    variants: [
      {
        role: 'mamoom',
        labelEn: 'With Imam (Ma\'moom)',
        labelMl: 'ഇമാമിനോടൊപ്പം (മഅ്മൂം)',
        labelAr: 'مع الإمام',
        arabic:
          'أُصَلِّي فَرْضَ الْجُمُعَةِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى مَعَ الْإِمَامِ',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ ജുമുഅതി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ മഅൽ ഇമാം.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഇമാമിനോടൊപ്പം ജുമുഅ ഫർള് രണ്ട് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the two obligatory Fard raka\'at of Jumu\'ah facing the Qiblah with the Imam for Allah the Exalted.',
      },
      {
        role: 'imam',
        labelEn: 'Imam (Leading Jumu\'ah)',
        labelMl: 'ഇമാം (നിസ്കാരം നയിക്കുമ്പോൾ)',
        labelAr: 'إماماً',
        arabic:
          'أُصَلِّي فَرْضَ الْجُمُعَةِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً إِمَامًا لِلَّهِ تَعَالَى',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ ജുമുഅതി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ഇമാമൻ ലില്ലാഹി തആലാ.',
        meaningMl:
          'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഇമാമായി ജുമുഅ ഫർള് രണ്ട് റക്അത്ത് അദാആയി ഞാൻ നിസ്കരിക്കുന്നു.',
        meaningEn:
          'I intend to pray the two obligatory Fard raka\'at of Jumu\'ah as the Imam facing the Qiblah for Allah.',
      },
      {
        role: 'munfarid',
        labelEn: 'Note (Requires Jama\'ah)',
        labelMl: 'ശ്രദ്ധിക്കുക (ജമാഅത്ത് നിർബന്ധം)',
        labelAr: 'جماعة',
        arabic:
          'أُصَلِّي فَرْضَ الْجُمُعَةِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى مَعَ الْإِمَامِ',
        transliterationMl:
          'ഉസ്വല്ലീ ഫർളൽ ജുമുഅതി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ മഅൽ ഇമാം.',
        meaningMl:
          'ജുമുഅ നിസ്കാരം ഒറ്റയ്ക്ക് നിസ്കരിക്കാവുന്നതല്ല; ഇമാമിനോടൊപ്പം ജമാഅത്തായാണ് നിസ്കരിക്കേണ്ടത്. ജുമുഅ നഷ്ടപ്പെട്ടാൽ ളുഹർ 4 റക്അത്ത് നിസ്കരിക്കണം.',
        meaningEn:
          'Jumu\'ah cannot be prayed individually — it requires congregation (Jama\'ah) with an Imam. If missed, pray 4 raka\'at Dhuhr instead.',
      },
    ],
  },
];

export const SUNNAH_NIYYAH_ITEMS: GeneralNiyyahItem[] = [
  {
    id: 'witr_two',
    titleEn: 'Witr Prayer (2 Raka\'at Portion)',
    titleMl: 'വിത്ർ നിസ്കാരം (ആദ്യ 2 റക്അത്ത്)',
    titleAr: 'صلاة الوتر (ركعتين)',
    noteEn:
      'In Shafi\'i Fiqh, 3 raka\'at Witr is best prayed as 2 raka\'at followed by 1 separate raka\'ah.',
    noteMl:
      'ശാഫിഈ മദ്ഹബിൽ 3 റക്അത്ത് വിത്ർ നിസ്കരിക്കുമ്പോൾ ആദ്യം 2 റക്അത്ത് സലാം വീട്ടി, ശേഷം 1 റക്അത്ത് പ്രത്യേകം നിസ്കരിക്കുന്നതാണ് ഏറ്റവും ഉത്തമം.',
    arabic:
      'أُصَلِّي سُنَّةً مِنَ الْوِتْرِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതൻ മിനൽ വിത്‌രി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് വിത്‌റിൽ നിന്നുള്ള രണ്ട് റക്അത്ത് സുന്നത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at Sunnah from the Witr prayer facing the Qiblah for Allah.',
  },
  {
    id: 'witr_one',
    titleEn: 'Witr Prayer (1 Final Raka\'ah)',
    titleMl: 'വിത്ർ നിസ്കാരം (അവസാന 1 റക്അത്ത്)',
    titleAr: 'صلاة الوتر (ركعة واحدة)',
    noteEn:
      'Prays 1 raka\'ah with Surah Al-Ikhlas & Mu\'awwidhatayn (plus Qunoot during the second half of Ramadan).',
    noteMl:
      'അവസാന ഒറ്റ റക്അത്തിൽ ഫാതിഹയ്ക്ക് ശേഷം ഇഖ്‌ലാസ്, ഫലഖ്, നാസ് സൂറത്തുകൾ ഓതുക (റമളാൻ അവസാന പകുതിയിൽ ഖുനൂത്തും ഓതണം).',
    arabic:
      'أُصَلِّي سُنَّةَ الْوِتْرِ رَكْعَةً مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതൽ വിത്‌രി റക്അതൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഒരു റക്അത്ത് വിത്ർ സുന്നത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray one raka\'ah of Witr Sunnah facing the Qiblah for Allah.',
  },
  {
    id: 'duha',
    titleEn: 'Salat al-Duha (Forenoon Prayer)',
    titleMl: 'ളുഹാ നിസ്കാരം',
    titleAr: 'صلاة الضحى',
    noteEn:
      '2 to 8 raka\'at (prayed two by two) from 20 minutes after sunrise until shortly before Dhuhr.',
    noteMl:
      'സൂര്യോദയത്തിന് ഏകദേശം 20 മിനിറ്റ് ശേഷം മുതൽ ളുഹറിന് തൊട്ടുമുമ്പ് വരെ 2 മുതൽ 8 റക്അത്ത് വരെ രണ്ട് വീതം നിസ്കരിക്കാം.',
    arabic:
      'أُصَلِّي سُنَّةَ الضُّحَى رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതള്ളുഹാ റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ളുഹാ സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Sunnah al-Duha facing the Qiblah for Allah.',
  },
  {
    id: 'tahajjud',
    titleEn: 'Tahajjud (Night Vigil Prayer)',
    titleMl: 'തഹജ്ജുദ് നിസ്കാരം',
    titleAr: 'صلاة التهجد',
    noteEn:
      'Performed in sets of 2 raka\'at after waking up from sleep during the night.',
    noteMl:
      'ഇശാഇന് ശേഷം ഉറങ്ങി ഉണർന്നതിന് ശേഷം രാത്രിയിൽ രണ്ട് റക്അത്ത് വീതം എത്രയും നിസ്കരിക്കാവുന്നതാണ്.',
    arabic:
      'أُصَلِّي سُنَّةَ التَّهَجُّدِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതത്തഹജ്ജുദി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് തഹജ്ജുദ് സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Tahajjud Sunnah facing the Qiblah for Allah.',
  },
  {
    id: 'taraweeh',
    titleEn: 'Taraweeh Prayer (Ramadan Night)',
    titleMl: 'തറാവീഹ് നിസ്കാരം',
    titleAr: 'صلاة التراويح',
    noteEn:
      '20 raka\'at in Ramadan nights prayed in 10 sets of 2 raka\'at each (add Ma\'mooman/Imaman in Jama\'ah).',
    noteMl:
      'റമളാൻ രാത്രികളിൽ രണ്ട് റക്അത്ത് വീതം 20 റക്അത്തുകളായി ജമാഅത്തായോ ഒറ്റയ്ക്കോ നിസ്കരിക്കുന്നു.',
    arabic:
      'أُصَلِّي سُنَّةَ التَّرَاوِيحِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതത്തറാവീഹി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് തറാവീഹ് സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Taraweeh Sunnah facing the Qiblah for Allah.',
  },
  {
    id: 'eid_fitr',
    titleEn: 'Eid-ul-Fitr Prayer',
    titleMl: 'ചെറിയ പെരുന്നാൾ നിസ്കാരം (ഈദുൽ ഫിത്വർ)',
    titleAr: 'صلاة عيد الفطر',
    noteEn:
      '2 raka\'at with 7 extra Takbirs in the 1st raka\'ah and 5 extra Takbirs in the 2nd raka\'ah.',
    noteMl:
      'രണ്ട് റക്അത്ത്; ആദ്യ റക്അത്തിൽ തക്ബീറതുൽ ഇഹ്‌റാമിന് ശേഷം 7 തക്ബീറുകളും രണ്ടാം റക്അത്തിൽ 5 തക്ബീറുകളും ചൊല്ലുന്നു.',
    arabic:
      'أُصَلِّي سُنَّةَ عِيدِ الْفِطْرِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നത ഈദിൽ ഫിത്‌രി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഈദുൽ ഫിത്വർ സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Eid-ul-Fitr Sunnah facing the Qiblah for Allah.',
  },
  {
    id: 'eid_adha',
    titleEn: 'Eid-ul-Adha Prayer',
    titleMl: 'ബലിപെരുന്നാൾ നിസ്കാരം (ഈദുൽ അദ്ഹ)',
    titleAr: 'صلاة عيد الأضحى',
    noteEn:
      '2 raka\'at on 10th Dhu al-Hijjah morning with 7 and 5 extra Takbirs.',
    noteMl:
      'ദുൽഹിജ്ജ 10-ന് രാവിലെ രണ്ട് റക്അത്ത് (ആദ്യ റക്അത്തിൽ 7 തക്ബീറും രണ്ടാമത്തേതിൽ 5 തക്ബീറും).',
    arabic:
      'أُصَلِّي سُنَّةَ عِيدِ الْأَضْحَى رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നത ഈദിൽ അദ്ഹാ റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഈദുൽ അദ്ഹ സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Eid-ul-Adha Sunnah facing the Qiblah for Allah.',
  },
  {
    id: 'istikhara',
    titleEn: 'Salat al-Istikhara (Seeking Guidance)',
    titleMl: 'ഇസ്തിഖാറത്ത് നിസ്കാരം',
    titleAr: 'صلاة الاستخارة',
    noteEn:
      'Pray 2 raka\'at and recite the Istikhara Dua afterward when deciding on an important permissible matter.',
    noteMl:
      'ഒരു നല്ല കാര്യത്തിൽ തീരുമാനം എടുക്കുമ്പോൾ രണ്ട് റക്അത്ത് നിസ്കരിച്ച് ശേഷം ഇസ്തിഖാറത്ത് ദുആ ഓതുക.',
    arabic:
      'أُصَلِّي سُنَّةَ الِاسْتِخَارَةِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതൽ ഇസ്തിഖാറതി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഇസ്തിഖാറത്ത് സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Salat al-Istikhara facing the Qiblah for Allah.',
  },
  {
    id: 'taubah',
    titleEn: 'Salat al-Taubah (Prayer of Repentance)',
    titleMl: 'തൗബ നിസ്കാരം (പശ്ചാത്താപ നിസ്കാരം)',
    titleAr: 'صلاة التوبة',
    noteEn:
      'Perform fresh Wudu, pray 2 raka\'at sincerely, and seek forgiveness from Allah.',
    noteMl:
      'വൃത്തിയായി വുളൂഅ് ചെയ്ത് രണ്ട് റക്അത്ത് നിസ്കരിച്ച് ആത്മാർത്ഥമായി അല്ലാഹുവിനോട് പാപമോചനം തേടുക.',
    arabic:
      'أُصَلِّي سُنَّةَ التَّوْبَةِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നതത്തൗബതി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് തൗബ സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Salat al-Taubah facing the Qiblah for Allah.',
  },
  {
    id: 'kusuf',
    titleEn: 'Salat al-Kusuf (Solar Eclipse Prayer)',
    titleMl: 'സൂര്യഗ്രഹണ നിസ്കാരം (കുസൂഫ്)',
    titleAr: 'صلاة كسوف الشمس',
    noteEn:
      '2 raka\'at with two Qiyams, two Fatiha recitations, and two Rukus in each raka\'ah.',
    noteMl:
      'ഓരോ റക്അത്തിലും രണ്ട് ഖിയാമും രണ്ട് ഫാതിഹയും രണ്ട് റുകൂഉം ഉൾക്കൊള്ളുന്ന രണ്ട് റക്അത്ത് നിസ്കാരം.',
    arabic:
      'أُصَلِّي سُنَّةَ كُسُوفِ الشَّمْسِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നത കുസൂഫിശ്ശംസി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് സൂര്യഗ്രഹണ സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Solar Eclipse Sunnah facing the Qiblah for Allah.',
  },
  {
    id: 'khusuf',
    titleEn: 'Salat al-Khusuf (Lunar Eclipse Prayer)',
    titleMl: 'ചന്ദ്രഗ്രഹണ നിസ്കാരം (ഖുസൂഫ്)',
    titleAr: 'صلاة خسوف القمر',
    noteEn:
      '2 raka\'at with two Qiyams and two Rukus per raka\'ah during a lunar eclipse, recited aloud.',
    noteMl:
      'ചന്ദ്രഗ്രഹണ സമയത്ത് ഉറക്കെ ഖിറാഅത്ത് ഓതിക്കൊണ്ട് ഓരോ റക്അത്തിലും രണ്ട് ഖിയാമും രണ്ട് റുകൂഉമായി നിസ്കരിക്കുന്നു.',
    arabic:
      'أُصَلِّي سُنَّةَ خُسُوفِ الْقَمَرِ رَكْعَتَيْنِ مُتَوَجِّهًا إِلَى الْقِبْلَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലീ സുന്നത ഖുസൂഫിൽ ഖമരി റക്അതൈനി മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ചന്ദ്രഗ്രഹണ സുന്നത്ത് രണ്ട് റക്അത്ത് ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray two raka\'at of Lunar Eclipse Sunnah facing the Qiblah for Allah.',
  },
];

export const OTHER_NIYYAH_ITEMS: GeneralNiyyahItem[] = [
  {
    id: 'mayyith_salah',
    titleEn: 'Mayyith Salah (Funeral Prayer)',
    titleMl: 'മയ്യിത്ത് നിസ്കാരത്തിന്റെ നിയ്യത്ത്',
    titleAr: 'صلاة الجنازة',
    noteEn:
      'Say 4 Takbirs standing without Ruku or Sujood. For a female deceased, هَٰذِهِ الْمَيِّتَةِ may also be used.',
    noteMl:
      'റുകൂഉം സുജൂദും ഇല്ലാതെ നിന്ന് നാല് തക്ബീറുകളായി നിസ്കരിക്കുക. സ്ത്രീയാണെങ്കിൽ هَٰذِهِ الْمَيِّتَةِ എന്നും ഉപയോഗിക്കാം.',
    arabic:
      'أُصَلِّي الْفَرْضَ عَلَى هَٰذَا الْمَيِّتِ أَرْبَعَ تَكْبِيرَاتٍ مُتَوَجِّهًا إِلَى الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    transliterationMl:
      'ഉസ്വല്ലിൽ ഫർള അലാ ഹാദൽ മയ്യിതി അർബഅ തക്ബീറാതിൻ മുതവജ്ജിഹൻ ഇലൽ ഖിബ്‌ലതി അദാഅൻ ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഖിബ്‌ലയിലേക്ക് തിരിഞ്ഞ് ഈ മയ്യിത്തിന്മേൽ നാല് തക്ബീറുകളായി ഫർള് കിഫായത്തായ മയ്യിത്ത് നിസ്കാരം ഞാൻ നിസ്കരിക്കുന്നു.',
    meaningEn:
      'I intend to pray the obligatory funeral prayer of four Takbirs over this deceased facing the Qiblah for Allah the Exalted.',
  },
  {
    id: 'fasting_ramadan',
    titleEn: 'Fasting in Ramadan (Sawm)',
    titleMl: 'നോമ്പിന്റെ നിയ്യത്ത് (റമളാൻ)',
    titleAr: 'نية الصوم',
    noteEn:
      'Hold this intention in the heart every night before Fajr for the next day\'s obligatory Ramadan fast.',
    noteMl:
      'റമളാനിലെ ഓരോ ദിവസത്തെയും ഫർള് നോമ്പിന് രാത്രി ഫജ്‌റിന് മുമ്പായി മനസ്സിൽ നിയ്യത്ത് കരുതേണ്ടതാണ്.',
    arabic:
      'نَوَيْتُ صَوْمَ غَدٍ عَنْ أَدَاءِ فَرْضِ رَمَضَانَ هَٰذِهِ السَّنَةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'നവയ്തു സ്വൗമ ഗദിൻ അൻ അദാഇ ഫർളി റമളാന ഹാദിഹിസ്സനതി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഈ വർഷത്തെ റമളാനിലെ നാളത്തെ ഫർള് നോമ്പ് അദാആയി നോൽക്കാൻ ഞാൻ കരുതി.',
    meaningEn:
      'I intend to fast tomorrow in fulfillment of the obligatory fast of Ramadan of this year for Allah the Exalted.',
  },
  {
    id: 'itikaf',
    titleEn: 'I\'tikaf (Mosque Retreat)',
    titleMl: 'ഇഅ്തികാഫിന്റെ നിയ്യത്ത്',
    titleAr: 'نية الإعتكاف',
    noteEn:
      'Make this intention upon entering and staying in a Masjid for worship.',
    noteMl:
      'പള്ളിയിൽ പ്രവേശിക്കുമ്പോഴും ഇഅ്തികാഫ് ഇരിക്കുമ്പോഴും ഈ നിയ്യത്ത് കരുതുക.',
    arabic: 'نَوَيْتُ الْإِعْتِكَافَ فِي هَٰذَا الْمَسْجِدِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'നവയ്തുൽ ഇഅ്തികാഫ ഫീ ഹാദൽ മസ്ജിദി ലില്ലാഹി തആലാ.',
    meaningMl:
      'അല്ലാഹു തആലായ്ക്ക് വേണ്ടി ഈ പള്ളിയിൽ ഇഅ്തികാഫ് ഇരിക്കാൻ ഞാൻ കരുതി.',
    meaningEn: 'I intend to observe I\'tikaf in this Masjid for Allah the Exalted.',
  },
  {
    id: 'wudu',
    titleEn: 'Wudu (Ablution)',
    titleMl: 'വുളൂഇന്റെ നിയ്യത്ത്',
    titleAr: 'نية الوضوء',
    noteEn:
      'Intend any one of the options below in your heart while washing the face.',
    noteMl: 'ഇവയിലേതെങ്കിലുമാണ് മുഖം കഴുകലോടു കൂടെ കരുതുക.',
    arabic: 'نَوَيْتُ رَفْعَ الْحَدَثِ الْأَصْغَرِ فَرْضًا لِلَّهِ تَعَالَى',
    transliterationMl:
      'നവയ്തു റഫ്അൽ ഹദസിൽ അസ്വ്‌ഗരി ഫർളൻ ലില്ലാഹി തആലാ.',
    meaningMl:
      'ചെറിയ അശുദ്ധിയെ ഉയർത്താനായി വുളൂഅ് എന്ന ഫർളിനെ ഞാൻ കരുതി.',
    meaningEn:
      'I intend to lift minor ritual impurity (Wudu) as an obligation for Allah the Exalted.',
    pointsMl: [
      '1) വുളൂഅ് എന്ന ഫർളിനെ ഞാൻ വീട്ടുന്നു.',
      '2) ചെറിയ അശുദ്ധിയെ ഞാൻ ഉയർത്തുന്നു.',
      '3) നിസ്കാരത്തെ ഞാൻ ഹലാലാക്കുന്നു.',
    ],
    pointsEn: [
      '1) I fulfill the Fard act of Wudu.',
      '2) I lift minor ritual impurity.',
      '3) I make Salah permissible.',
    ],
  },
  {
    id: 'ghusl',
    titleEn: 'Obligatory Bath (Fard Ghusl)',
    titleMl: 'കുളിയുടെ നിയ്യത്ത് (നിർബന്ധ കുളി)',
    titleAr: 'نية الغسل الواجب',
    noteEn:
      'Hold this intention in the heart at the beginning when pouring water over the body in obligatory Ghusl.',
    noteMl:
      'നിർബന്ധമായ കുളിയിൽ ശരീരത്തിൽ വെള്ളം ഒഴിക്കുന്നതിന്റെ ആദ്യത്തിൽ മനസ്സിൽ കരുതുക.',
    arabic: 'نَوَيْتُ رَفْعَ الْحَدَثِ الْأَكْبَرِ فَرْضًا لِلَّهِ تَعَالَى',
    transliterationMl:
      'നവയ്തു റഫ്അൽ ഹദസിൽ അക്ബരി ഫർളൻ ലില്ലാഹി തആലാ.',
    meaningMl:
      'വലിയ അശുദ്ധിയെ ഉയർത്താനായി ഫർളായ കുളിയെ ഞാൻ കരുതി.',
    meaningEn:
      'I intend to remove major ritual impurity (obligatory Ghusl) for Allah the Exalted.',
    pointsMl: [
      '1) കുളി എന്ന ഫർളിനെ ഞാൻ വീട്ടുന്നു.',
      '2) വലിയ അശുദ്ധിയെ ഞാൻ ഉയർത്തുന്നു.',
    ],
    pointsEn: [
      '1) I fulfill the obligation of Ghusl.',
      '2) I lift major ritual impurity.',
    ],
  },
  {
    id: 'tayammum',
    titleEn: 'Tayammum (Dry Ablution)',
    titleMl: 'തയമ്മുമിന്റെ നിയ്യത്ത്',
    titleAr: 'نية التيمم',
    noteEn:
      'Intend while transferring clean earth/dust to the face in Tayammum.',
    noteMl: 'മുഖത്തേക്ക് മണ്ണ് തടവുന്നതിനോടൊപ്പം മനസ്സിൽ കരുതുക.',
    arabic:
      'نَوَيْتُ التَّيَمُّمَ لِاسْتِبَاحَةِ فَرْضِ الصَّلَاةِ لِلَّهِ تَعَالَى',
    transliterationMl:
      'നവയ്തുത്തയമ്മുമ ലിസ്തിബാഹതി ഫർളിസ്സ്വലാതി ലില്ലാഹി തആലാ.',
    meaningMl: 'ഫർള് നിസ്കാരത്തെ ഹലാലാക്കാൻ വേണ്ടി ഞാൻ തയമ്മും ചെയ്യുന്നു.',
    meaningEn:
      'I perform Tayammum to make obligatory Salah permissible for Allah the Exalted.',
  },
];
