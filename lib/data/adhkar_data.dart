import '../models/adhkar_tasbih_model.dart';

class AdhkarCatalog {
  const AdhkarCatalog._();

  static const List<String> dhikrCategoryKeys = [
    'morning',
    'evening',
    'after_salah',
    'inside_salah',
    'adhan_iqamah',
  ];

  static const List<String> duaCategoryKeys = [
    'general_daily',
    'after_five_prayers',
    'after_adhan',
    'after_wudu',
    'tarawih',
    'sunnah_prayers',
  ];

  static const List<String> comingSoonDuaCategories = [
    'tarawih',
    'sunnah_prayers',
  ];

  static const List<AdhkarEntry> entries = [
    // =========================================================================
    // PART A: DHIKRS (ദിക്റുകൾ)
    // =========================================================================

    // --- MORNING DHIKRS ---
    AdhkarEntry(
      id: 'am_ayat_kursi',
      kind: 'dhikr',
      source: 'quran',
      category: 'morning',
      titleEn: 'Ayat al-Kursi (Morning · Evening · After Salah)',
      titleMl: 'ആയത്തുൽ കുർസി (രാവിലെ · വൈകിട്ട് · നിസ്കാര ശേഷം)',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      translationEn:
          'Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. Who is it that can intercede with Him except by His permission? He knows what is before them and what will be after them, and they encompass not a thing of His knowledge except for what He wills. His Kursi extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great. Recite morning, evening, and after every obligatory prayer.',
      translationMl:
          'അല്ലാഹു — അവനല്ലാതെ മറ്റൊരു ആരാധ്യനില്ല. അവൻ എന്നെന്നും ജീവിച്ചിരിക്കുന്നവനും സർവ്വനിയന്താവുമാണ്. മയക്കമോ ഉറക്കമോ അവനെ ബാധിക്കുകയില്ല. ആകാശഭൂമികളിലുള്ളതെല്ലാം അവന്റേതാണ്. അവന്റെ അനുമതിയില്ലാതെ അവന്റെ അടുക്കൽ ശുപാർശ ചെയ്യാൻ ആരാണുള്ളത്? അവരുടെ മുന്നിലുള്ളതും പിന്നിലുള്ളതും അവൻ അറിയുന്നു. അവൻ ഉദ്ദേശിക്കുന്നതല്ലാതെ അവന്റെ അറിവിൽ നിന്ന് യാതൊന്നും അവർക്ക് ഗ്രഹിക്കാൻ കഴിയില്ല. അവന്റെ കുർസി ആകാശഭൂമികളെ മുഴുവൻ ഉൾക്കൊള്ളുന്നു. അവ രണ്ടിനെയും സംരക്ഷിക്കുക എന്നത് അവന് ഒട്ടും ഭാരമുള്ളതല്ല. അവൻ അത്യുന്നതനും മഹാനുമാണ്. (രാവിലെയും വൈകിട്ടും ഓരോ ഫർള് നിസ്കാര ശേഷവും ഓതുക.)',
      reference: 'Al-Baqarah 2:255 · Al-Hakim · An-Nasa\'i',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_law_anzalna',
      kind: 'dhikr',
      source: 'quran',
      category: 'morning',
      titleEn: 'Law Anzalna (Al-Hashr 59:21–24)',
      titleMl: 'ലൗ അൻസൽന (അൽ-ഹശ്ർ 59:21–24)',
      arabic:
          'لَوْ أَنزَلْنَا هَٰذَا الْقُرْآنَ عَلَىٰ جَبَلٍ لَّرَأَيْتَهُ خَاشِعًا مُّتَصَدِّعًا مِّنْ خَشْيَةِ اللَّهِ ۚ وَتِلْكَ الْأَمْثَالُ نَضْرِبُهَا لِلنَّاسِ لَعَلَّهُمْ يَتَفَكَّرُونَ ۝ هُوَ اللَّهُ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ ۖ عَالِمُ الْغَيْبِ وَالشَّهَادَةِ ۖ هُوَ الرَّحْمَٰنُ الرَّحِيمُ ۝ هُوَ اللَّهُ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْمَلِكُ الْقُدُّوسُ السَّلَامُ الْمُؤْمِنُ الْمُهَيْمِنُ الْعَزِيزُ الْجَبَّارُ الْمُتَكَبِّرُ ۚ سُبْحَانَ اللَّهِ عَمَّا يُشْرِكُونَ ۝ هُوَ اللَّهُ الْخَالِقُ الْبَارِئُ الْمُصَوِّرُ ۖ لَهُ الْأَسْمَاءُ الْحُسْنَىٰ ۚ يُسَبِّحُ لَهُ مَا فِي السَّمَاوَاتِ وَالْأَرْضِ ۖ وَهُوَ الْعَزِيزُ الْحَكِيمُ',
      translationEn:
          'If We had sent down this Quran upon a mountain, you would have seen it humbled and coming apart from fear of Allah. And these examples We present to the people that perhaps they will give thought. He is Allah, other than whom there is no deity, Knower of the unseen and the witnessed. He is the Entirely Merciful, the Especially Merciful. He is Allah, the Sovereign, the Pure, the Perfection, the Bestower of Faith, the Overseer, the Exalted in Might, the Compeller, the Superior. Exalted is Allah above whatever they associate with Him. He is Allah, the Creator, the Inventor, the Fashioner; to Him belong the best names.',
      translationMl:
          'ഈ ഖുർആൻ നാം ഒരു പർവ്വതത്തിന്മേൽ അവതരിപ്പിച്ചിരുന്നെങ്കിൽ അല്ലാഹുവോടുള്ള ഭയത്താൽ അത് വിനയാന്വിതമാവുകയും പൊട്ടിപ്പിളരുകയും ചെയ്യുന്നത് നിനക്ക് കാണാമായിരുന്നു. അവൻ അല്ലാഹുവാണ്; അവനല്ലാതെ ആരാധ്യനില്ല. അദൃശ്യവും ദൃശ്യവും അറിയുന്നവനും പരമകാരുണികനും കരുണാനിധിയുമാണ് അവൻ. അവൻ രാജാധികാരിയും പരമപരിശുദ്ധനും സമാധാനദായകനും അഭയദായകനും സർവ്വശക്തനും പ്രതാപശാലിയും മഹോന്നതനുമാണ്. അവന് ഏറ്റവും ഉത്തമമായ നാമങ്ങളുണ്ട്.',
      reference: 'Al-Hashr 59:21–24',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'am_three_quls',
      kind: 'dhikr',
      source: 'quran',
      category: 'morning',
      titleEn: 'Three Quls — Al-Ikhlas, Al-Falaq & An-Nas (Morning & Evening)',
      titleMl: 'മൂന്ന് ഖുൽ സൂറത്തുകൾ (രാവിലെയും വൈകിട്ടും 3 തവണ)',
      arabic:
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n'
          'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ\n\n'
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n'
          'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ\n\n'
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n'
          'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
      translationEn:
          'Al-Ikhlas (112), Al-Falaq (113), and An-Nas (114): Recite three times each morning and evening for complete sufficiency and protection.',
      translationMl:
          'അൽ-ഇഖ്‌ലാസ് (112), അൽ-ഫലഖ് (113), അൻ-നാസ് (114) എന്നീ സൂറത്തുകൾ രാവിലെയും വൈകുന്നേരവും 3 തവണ വീതം ഓതുക; എല്ലാ ഉപദ്രവങ്ങളിൽ നിന്നും സംരക്ഷണം ലഭിക്കും.',
      reference: 'Surahs 112, 113, 114 · Abu Dawud 5082',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'am_hasbi_allah',
      kind: 'dhikr',
      source: 'quran',
      category: 'morning',
      titleEn: 'Sufficiency of Allah (Hasbi Allah)',
      titleMl: 'എനിക്ക് അല്ലാഹു മതി (ഹസ്ബിയല്ലാഹു...)',
      arabic:
          'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ۖ عَلَيْهِ تَوَكَّلْتُ ۖ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      translationEn:
          'Sufficient for me is Allah; there is no deity except Him. On Him I have relied, and He is the Lord of the Great Throne.',
      translationMl:
          'എനിക്ക് അല്ലാഹു മതി; അവനല്ലാതെ മറ്റൊരു ആരാധ്യനില്ല. അവനിലാണ് ഞാൻ ഭരമേൽപ്പിച്ചിരിക്കുന്നത്. അവൻ മഹത്തായ അർശിന്റെ നാഥനാണ്.',
      reference: 'At-Tawbah 9:129',
      targetCount: 7,
    ),
    AdhkarEntry(
      id: 'am_asbahna',
      kind: 'dhikr',
      source: 'hadith',
      category: 'morning',
      titleEn: 'Morning Praise & Sovereignty',
      titleMl: 'പ്രഭാത സ്തുതിയും തവക്കുലും',
      arabic:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translationEn:
          'We have reached the morning and all sovereignty belongs to Allah. All praise is for Allah. None has the right to be worshipped except Allah alone; He has power over all things.',
      translationMl:
          'ഞങ്ങളും സർവ്വാധിപത്യവും അല്ലാഹുവിന്റെതായ പ്രഭാതത്തിലേക്ക് പ്രവേശിച്ചിരിക്കുന്നു. സർവ്വസ്തുതിയും അല്ലാഹുവിന്. അവനല്ലാതെ ആരാധ്യനില്ല, അവൻ സർവ്വശക്തനാണ്.',
      reference: 'Sahih Muslim 2723',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'am_sayyid_istighfar',
      kind: 'dhikr',
      source: 'hadith',
      category: 'morning',
      titleEn: 'Sayyid al-Istighfar (Morning & Evening)',
      titleMl: 'സയ്യിദുൽ ഇസ്തിഗ്ഫാർ (രാവിലെയും വൈകുന്നേരവും)',
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      translationEn:
          'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant. I acknowledge Your favor upon me and confess my sin, so forgive me, for none forgives sins except You.',
      translationMl:
          'അല്ലാഹുവേ, നീ എന്റെ രക്ഷിതാവാണ്; നീയല്ലാതെ ആരാധ്യനില്ല. നീ എന്നെ സൃഷ്ടിച്ചു, ഞാൻ നിന്റെ അടിമയാണ്. നീ എനിക്ക് നൽകിയ അനുഗ്രഹങ്ങളും എന്റെ തെറ്റുകളും ഞാൻ ഏറ്റുപറയുന്നു. എനിക്ക് പൊറുത്തുതരേണമേ.',
      reference: 'Sahih al-Bukhari 6306',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'am_bismillah_protect',
      kind: 'dhikr',
      source: 'hadith',
      category: 'morning',
      titleEn: 'Shield From All Harm (Morning & Evening)',
      titleMl: 'എല്ലാ ഉപദ്രവങ്ങളിൽ നിന്നും കാവൽ (രാവിലെയും വൈകിട്ടും)',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      translationEn:
          'In the Name of Allah, with whose Name nothing on earth or in heaven can cause harm, and He is the All-Hearing, All-Knowing.',
      translationMl:
          'ആകാശത്തോ ഭൂമിയിലോ ഉള്ള യാതൊന്നിനും തന്റെ നാമത്തോടൊപ്പം ഉപദ്രവം ചെയ്യാൻ കഴിയാത്ത അല്ലാഹുവിന്റെ നാമത്തിൽ. അവൻ എല്ലാം കേൾക്കുന്നവനും അറിയുന്നവനുമാണ്.',
      reference: 'Abu Dawud 5088 · At-Tirmidhi 3388',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'am_raditu',
      kind: 'dhikr',
      source: 'hadith',
      category: 'morning',
      titleEn: 'Contentment With Allah & Islam',
      titleMl: 'അല്ലാഹുവിനെയും ഇസ്‌ലാമിനെയും തൃപ്തിപ്പെടൽ',
      arabic:
          'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
      translationEn:
          'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad (peace be upon him) as my Prophet.',
      translationMl:
          'അല്ലാഹുവിനെ രക്ഷിതാവായും ഇസ്‌ലാമിനെ മതമായും മുഹമ്മദ് നബി(സ)യെ പ്രവാചകനായും ഞാൻ തൃപ്തിപ്പെട്ടിരിക്കുന്നു.',
      reference: 'Ahmad · Abu Dawud 5072',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'am_subhanallah_bihamdih',
      kind: 'dhikr',
      source: 'hadith',
      category: 'morning',
      titleEn: 'Tasbih & Praise',
      titleMl: 'തസ്ബീഹും സ്തുതിയും',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      translationEn: 'Glory be to Allah and praise be to Him.',
      translationMl: 'അല്ലാഹു എത്രയോ പരിശുദ്ധൻ! അവന് സർവ്വസ്തുതിയും.',
      reference: 'Sahih Muslim 2692',
      targetCount: 100,
    ),

    // --- EVENING DHIKRS ---
    AdhkarEntry(
      id: 'q_amanar_rasul',
      kind: 'dhikr',
      source: 'quran',
      category: 'evening',
      titleEn: 'Amanar-Rasul (Al-Baqarah 2:285–286)',
      titleMl: 'ആമന റസൂൽ (അൽ-ബഖറ 2:285–286)',
      arabic:
          'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِّن رُّسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِن قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنتَ مَوْلَانَا فَانصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
      translationEn:
          'The Messenger has believed in what was revealed to him from his Lord, and so have the believers. Allah does not charge a soul except with that within its capacity. "Our Lord, do not impose blame upon us if we forget or make a mistake... And pardon us, and forgive us, and have mercy upon us."',
      translationMl:
          'റസൂലും സത്യവിശ്വാസികളും തങ്ങളുടെ രക്ഷിതാവിങ്കൽ നിന്ന് അവതരിപ്പിക്കപ്പെട്ടതിൽ വിശ്വസിച്ചിരിക്കുന്നു. അല്ലാഹു ഒരാളോടും അയാളുടെ കഴിവിനപ്പുറം ഭാരം ചുമത്തുകയില്ല. ഞങ്ങളുടെ രക്ഷിതാവേ, ഞങ്ങൾ മറന്നുപോകുകയോ തെറ്റുപറ്റുകയോ ചെയ്താൽ ഞങ്ങളെ പിടികൂടരുതേ... ഞങ്ങൾക്ക് മാപ്പ് നൽകുകയും പൊറുത്തുതരികയും കരുണ ചെയ്യുകയും വേണമേ.',
      reference: 'Al-Baqarah 2:285–286 · Bukhari 5009',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'pm_amsayna',
      kind: 'dhikr',
      source: 'hadith',
      category: 'evening',
      titleEn: 'Evening Praise & Sovereignty',
      titleMl: 'സായാഹ്ന സ്തുതിയും തവക്കുലും',
      arabic:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translationEn:
          'We have reached the evening and all sovereignty belongs to Allah. Praise be to Allah. None has the right to be worshipped except Allah alone; He has power over all things.',
      translationMl:
          'ഞങ്ങളും സർവ്വാധിപത്യവും അല്ലാഹുവിന്റേതായ സായാഹ്നത്തിലേക്ക് പ്രവേശിച്ചിരിക്കുന്നു. സർവ്വസ്തുതിയും അല്ലാഹുവിന്.',
      reference: 'Sahih Muslim 2723',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'pm_audhu_bikalimat',
      kind: 'dhikr',
      source: 'hadith',
      category: 'evening',
      titleEn: 'Protection From Evil Creation',
      titleMl: 'സൃഷ്ടികളുടെ ദോഷത്തിൽ നിന്നും അഭയം',
      arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      translationEn:
          'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      translationMl:
          'അല്ലാഹു സൃഷ്ടിച്ചവയുടെ ഉപദ്രവങ്ങളിൽ നിന്നും അവന്റെ പരിപൂർണ്ണമായ വചനങ്ങൾ കൊണ്ട് ഞാൻ അഭയം തേടുന്നു.',
      reference: 'Sahih Muslim 2708',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'pm_ya_hayyu',
      kind: 'dhikr',
      source: 'hadith',
      category: 'evening',
      titleEn: 'Seeking Rectification of Affairs',
      titleMl: 'കാര്യങ്ങളെല്ലാം നന്നാക്കിത്തരാൻ പ്രാർത്ഥന',
      arabic:
          'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَىٰ نَفْسِي طَرْفَةَ عَيْنٍ',
      translationEn:
          'O Ever-Living, O Sustainer, in Your mercy I seek relief; rectify all my affairs and do not leave me to myself even for the blink of an eye.',
      translationMl:
          'എന്നെന്നും ജീവിച്ചിരിക്കുന്നവനും സർവ്വനിയന്താവുമായ അല്ലാഹുവേ, നിന്റെ കാരുണ്യത്താൽ ഞാൻ സഹായം തേടുന്നു. എന്റെ എല്ലാ കാര്യങ്ങളും നന്നാക്കിത്തരേണമേ; കണ്ണിമവെട്ടുന്ന നേരം പോലും എന്നെ എന്റെ സ്വന്തം ഇഷ്ടത്തിന് വിട്ടേക്കരുതേ.',
      reference: "An-Nasa'i · Al-Hakim",
      targetCount: 1,
    ),

    // --- AFTER-SALAH DHIKRS (സലാം വീട്ടിയ ഉടനെ ചൊല്ലേണ്ടവ - PDF പേജ് 8) ---
    AdhkarEntry(
      id: 'salah_istighfar',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Istighfar Right After Salam',
      titleMl: 'സലാം വീട്ടിയ ഉടനെയുള്ള ഇസ്തിഗ്ഫാർ (3 തവണ)',
      arabic:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ (٣) الْقَدِيمَ الْكَرِيمَ الرَّحِيمَ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ * مِنْ كُلِّ ذَنْبٍ وَخَطِيئَةٍ وَأَتُوبُ إِلَيْهِ وَأَسْأَلُهُ التَّوْبَةَ',
      translationEn:
          'I seek the forgiveness of Allah the Almighty (3 times), the Eternal, the Generous, the Merciful, besides whom there is no deity, the Ever-Living, the Sustainer — from every sin and error, and I repent to Him and ask Him for repentance.',
      translationMl:
          'മഹാനും അനാദിയും ഔദാര്യവാനും കാരുണ്യവാനും എന്നെന്നും ജീവിച്ചിരിക്കുന്നവനും സർവ്വനിയന്താവുമായ അല്ലാഹുവിനോട് (അവനല്ലാതെ ആരാധ്യനില്ല) എല്ലാ പാപങ്ങളിൽ നിന്നും തെറ്റുകളിൽ നിന്നും ഞാൻ പാപമോചനം തേടുകയും അവനിലേക്ക് തൗബ ചെയ്തു മടങ്ങുകയും തൗബയെ ചോദിക്കുകയും ചെയ്യുന്നു.',
      reference: 'Sahih Muslim 591 · Traditional Kerala Wird',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'salah_salam',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Allahumma Antas-Salam (Complete)',
      titleMl: 'അല്ലാഹുമ്മ അൻതസ്സലാം (സലാം വീട്ടിയ ശേഷം)',
      arabic:
          'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ وَإِلَيْكَ يَرْجِعُ السَّلَامُ * حَيِّنَا رَبَّنَا بِالسَّلَامِ * وَأَدْخِلْنَا بِرَحْمَتِكَ دَارَ السَّلَامِ * تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ * اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ * وَلَا مُعْطِيَ لِمَا مَنَعْتَ وَلَا رَادَّ لِمَا قَضَيْتَ * وَلَا مُبَدِّلَ لِمَا حَكَمْتَ * وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ',
      translationEn:
          'O Allah, You are Peace and from You comes peace, and to You returns peace. Greet us our Lord with peace and admit us by Your mercy into the Abode of Peace. Blessed and Exalted are You, O Possessor of Majesty and Honor. O Allah, none can withhold what You give, none can give what You withhold, none can repel what You decree, and no wealth or status benefits its possessor against You.',
      translationMl:
          'അല്ലാഹുവേ, നീയാണ് സമാധാനം; നിന്നിൽ നിന്നാണ് സമാധാനം, നിന്നിലേക്കാണ് സമാധാനം മടങ്ങുന്നത്. ഞങ്ങളുടെ രക്ഷിതാവേ, സമാധാനത്തോടെ ഞങ്ങളെ ജീവിപ്പിക്കുകയും നിന്റെ കാരുണ്യത്താൽ സമാധാനത്തിന്റെ ഭവനമായ സ്വർഗ്ഗത്തിൽ ഞങ്ങളെ പ്രവേശിപ്പിക്കുകയും ചെയ്യേണമേ. നീ നൽകിയതിനെ തടയാൻ ആരുമില്ല; നീ തടഞ്ഞതിനെ നൽകാൻ ആരുമില്ല.',
      reference: 'Sahih Muslim 591 · Bukhari 844',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'salah_help_worship',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Allahumma A\'inni (Gratitude & Worship)',
      titleMl: 'ദിക്റിലും ശുക്റിലും സഹായം തേടൽ (അല്ലാഹുമ്മ അഇന്നീ)',
      arabic:
          'اللَّهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ وَإِيمَانِكَ يَا اللَّهُ',
      translationEn:
          'O Allah, help me to remember You, to give thanks to You, and to worship You in the best of manners and steadfast faith, O Allah.',
      translationMl:
          'അല്ലാഹുവേ, നിന്നെ സ്മരിക്കാനും നിനക്ക് നന്ദി കാണിക്കാനും നിന്നെ ഏറ്റവും നന്നായി ആരാധിക്കാനും ഈമാനിലും എന്നെ സഹായിക്കേണമേ.',
      reference: 'Abu Dawud 1522',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'salah_subhanallah',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Tasbih — SubhanAllah (33x)',
      titleMl: 'സുബ്ഹാനല്ലാഹ് (33 തവണ)',
      arabic: 'سُبْحَانَ اللَّهِ',
      translationEn: 'Glory be to Allah.',
      translationMl: 'അല്ലാഹു എത്രയോ പരിശുദ്ധൻ.',
      reference: 'Sahih Muslim 597',
      targetCount: 33,
    ),
    AdhkarEntry(
      id: 'salah_alhamdulillah',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Tahmid — Alhamdulillah (33x)',
      titleMl: 'അൽഹംദുലില്ലാഹ് (33 തവണ)',
      arabic: 'الْحَمْدُ لِلَّهِ',
      translationEn: 'All praise is due to Allah.',
      translationMl: 'സർവ്വസ്തുതിയും അല്ലാഹുവിന്.',
      reference: 'Sahih Muslim 597',
      targetCount: 33,
    ),
    AdhkarEntry(
      id: 'salah_allahuakbar',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Takbir — Allahu Akbar (33x)',
      titleMl: 'അല്ലാഹു അക്ബർ (33 തവണ)',
      arabic: 'اللَّهُ أَكْبَرُ',
      translationEn: 'Allah is the Greatest.',
      translationMl: 'അല്ലാഹു ഏറ്റവും മഹാനാണ്.',
      reference: 'Sahih Muslim 597',
      targetCount: 33,
    ),
    AdhkarEntry(
      id: 'salah_complete_100',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Tahlil After Salah (100th · 10x After Maghrib & Subh)',
      titleMl: 'തഹ്‌ലീൽ (നിസ്കാര ശേഷം 100-ാമത് · മഗ്‌രിബ്, സുബ്ഹ് ശേഷം 10 തവണ)',
      arabic:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِي وَيُمِيتُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      translationEn:
          'None has the right to be worshipped except Allah alone, without partner; to Him belongs all sovereignty and praise; He gives life and causes death, and He is Omnipotent. Recite once to complete 100 after Fard Salah, and 10 times immediately after Maghrib & Fajr (Subh).',
      translationMl:
          'ഏകനായ അല്ലാഹു അല്ലാതെ ആരാധ്യനില്ല. അവന് പങ്കുകാരില്ല. അധികാരവും സ്തുതിയും അവനാണ്; അവൻ ജീവിപ്പിക്കുകയും മരിപ്പിക്കുകയും ചെയ്യുന്നു, അവൻ സർവ്വശക്തനാണ്. ഫർള് നിസ്കാര ശേഷം 100-ാമത്തേതായി 1 തവണയും, മഗ്‌രിബ്-സുബ്ഹ് നിസ്കാരങ്ങൾക്ക് ശേഷം 10 തവണയും ചൊല്ലുക.',
      reference: 'Sahih Muslim 597 · At-Tirmidhi 3474',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'salah_la_ilaha_10',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'La ilaha illallah (10x After Salah)',
      titleMl: 'ലാ ഇലാഹ ഇല്ലല്ലാഹു (10 തവണ)',
      arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ',
      translationEn: 'There is no deity worthy of worship except Allah.',
      translationMl: 'അല്ലാഹുവല്ലാതെ മറ്റൊരു ആരാധ്യനില്ല.',
      reference: 'After Salah Dhikr',
      targetCount: 10,
    ),
    AdhkarEntry(
      id: 'salah_ajirni_minannar',
      kind: 'dhikr',
      source: 'hadith',
      category: 'after_salah',
      titleEn: 'Protection From Hellfire (After Maghrib & Subh)',
      titleMl: 'നരകമോചന പ്രാർത്ഥന (മഗ്‌രിബ്, സുബ്ഹ് ശേഷം 7 തവണ)',
      arabic: 'اللَّهُمَّ أَجِرْنِي مِنَ النَّارِ',
      translationEn: 'O Allah, protect me from the Hellfire. (Recite 7 times after Maghrib and Subh.)',
      translationMl: 'അല്ലാഹുവേ, നരകാഗ്നിയിൽ നിന്ന് എന്നെ രക്ഷിക്കേണമേ. (മഗ്‌രിബ്, സുബ്ഹ് നിസ്കാര ശേഷം 7 തവണ)',
      reference: 'Abu Dawud 5079',
      targetCount: 7,
    ),

    // --- INSIDE SALAH DHIKRS (നിസ്കാരത്തിനുള്ളിൽ ചൊല്ലുന്നവ - PDF പേജ് 6, 7, 9) ---
    AdhkarEntry(
      id: 'inside_wajjahathu',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Opening Dua (Wajjahathu / Istiftah)',
      titleMl: 'വജ്ജഹ്തു (ഇഫ്തിതാഹ്)',
      arabic:
          'وَجَّهْتُ وَجْهِيَ لِلَّذِي فَطَرَ السَّمَاوَاتِ وَالْأَرْضَ حَنِيفًا مُسْلِمًا وَمَا أَنَا مِنَ الْمُشْرِكِينَ * إِنَّ صَلَاتِي وَنُسُكِي وَمَحْيَايَ وَمَمَاتِي لِلَّهِ رَبِّ الْعَالَمِينَ * لَا شَرِيكَ لَهُ وَبِذَٰلِكَ أُمِرْتُ وَأَنَا مِنَ الْمُسْلِمِينَ',
      translationEn:
          'I have turned my face toward He who created the heavens and the earth, inclining toward truth and submitting, and I am not of the polytheists. Indeed, my prayer, my rites of sacrifice, my living and my dying are for Allah, Lord of the worlds. No partner has He. And this I have been commanded, and I am of the Muslims.',
      translationMl:
          'ആകാശഭൂമികളെ സൃഷ്ടിച്ച അല്ലാഹുവിലേക്ക് നേർമാർഗ്ഗത്തിലായിക്കൊണ്ട് ഞാൻ എന്റെ മുഖം തിരിച്ചിരിക്കുന്നു; ഞാൻ ബഹുദൈവ വിശ്വാസികളിൽ പെട്ടവനല്ല. തീർച്ചയായും എന്റെ നിസ്കാരവും ആരാധനകളും ജീവിതവും മരണവും ലോകരക്ഷിതാവായ അല്ലാഹുവിനാണ്. അവന് പങ്കുകാരില്ല; ഇപ്രകാരം ഞാൻ കൽപ്പിക്കപ്പെട്ടിരിക്കുന്നു, ഞാൻ മുസ്‌ലിംകളിൽ പെട്ടവനാണ്.',
      reference: 'Sahih Muslim 771',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'inside_ruku',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Tasbih in Ruku (Bowing)',
      titleMl: 'റുകൂഇൽ ചൊല്ലുന്നത്',
      arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ وَبِحَمْدِهِ',
      translationEn: 'Glory be to my Lord, the Supreme, and praise be to Him. (3 times)',
      translationMl: 'മഹാനായ എന്റെ രക്ഷിതാവ് എത്രയോ പരിശുദ്ധൻ! അവന് സർവ്വസ്തുതിയും. (3 തവണ)',
      reference: 'Abu Dawud 870 · Ahmad',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'inside_itidal_rise',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Rising Into I\'tidal',
      titleMl: 'ഇഅ്തിദാലിലേക്ക് ഉയരുമ്പോൾ',
      arabic: 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ',
      translationEn: 'Allah hears whoever praises Him.',
      translationMl: 'തന്നെ സ്തുതിക്കുന്നവന്റെ സ്തുതി അല്ലാഹു കേൾക്കുന്നു.',
      reference: 'Sahih al-Bukhari 795',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'inside_itidal',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Recitation in I\'tidal (Standing After Ruku)',
      titleMl: 'ഇഅ്തിദാലിൽ ചൊല്ലുന്നത്',
      arabic:
          'رَبَّنَا لَكَ الْحَمْدُ مِلْءَ السَّمَاوَاتِ وَمِلْءَ الْأَرْضِ وَمِلْءَ مَا شِئْتَ مِنْ شَيْءٍ بَعْدُ',
      translationEn:
          'Our Lord, to You is all praise, filling the heavens, filling the earth, and filling whatever else You will.',
      translationMl:
          'ഞങ്ങളുടെ രക്ഷിതാവേ, ആകാശങ്ങളും ഭൂമിയും നിറയെ, അതിനുശേഷം നീ ഉദ്ദേശിക്കുന്ന വസ്തുക്കളെല്ലാം നിറയെ നിനക്കാണ് സർവ്വസ്തുതിയും.',
      reference: 'Sahih Muslim 476',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'inside_sujud',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Tasbih in Sujud (Prostration)',
      titleMl: 'സുജൂദിൽ ചൊല്ലുന്നത്',
      arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَى وَبِحَمْدِهِ',
      translationEn: 'Glory be to my Lord, the Most High, and praise be to Him. (3 times)',
      translationMl: 'അത്യുന്നതനായ എന്റെ രക്ഷിതാവ് എത്രയോ പരിശുദ്ധൻ! അവന് സർവ്വസ്തുതിയും. (3 തവണ)',
      reference: 'Abu Dawud 870 · Sahih',
      targetCount: 3,
    ),
    AdhkarEntry(
      id: 'inside_jalsah',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Sitting Between Two Sujuds (Jalsah)',
      titleMl: 'രണ്ട് സുജൂദുകളുടെ ഇടയിലുള്ള ഇരുത്തത്തിൽ',
      arabic: 'رَبِّ اغْفِرْ لِي وَارْحَمْنِي وَاجْبُرْنِي وَارْفَعْنِي وَارْزُقْنِي وَاهْدِنِي وَعَافِنِي',
      translationEn:
          'My Lord, forgive me, have mercy on me, mend my shortcomings, raise my rank, grant me sustenance, guide me, and grant me well-being.',
      translationMl:
          'എന്റെ രക്ഷിതാവേ, എനിക്ക് പൊറുത്തുതരികയും കരുണ ചെയ്യുകയും എന്റെ കുറവുകൾ പരിഹരിക്കുകയും എന്നെ ഉയർത്തുകയും എനിക്ക് ഉപജീവനം നൽകുകയും നേർവഴി കാണിക്കുകയും സൗഖ്യം നൽകുകയും ചെയ്യേണമേ.',
      reference: 'Abu Dawud 850 · Al-Bayhaqi',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'inside_tashahhud',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Attahiyyat (Tashahhud)',
      titleMl: 'അത്തഹിയ്യാത്ത്',
      arabic:
          'التَّحِيَّاتُ الْمُبَارَكَاتُ الصَّلَوَاتُ الطَّيِّبَاتُ لِلَّهِ * السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ * السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ * أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ',
      translationEn:
          'All blessed greetings, prayers, and pure words belong to Allah. Peace be upon you, O Prophet, and the mercy of Allah and His blessings. Peace be upon us and upon the righteous servants of Allah. I bear witness that there is no deity worthy of worship except Allah, and I bear witness that Muhammad is the Messenger of Allah.',
      translationMl:
          'അനുഗ്രഹീതമായ എല്ലാ അഭിവാദ്യങ്ങളും പ്രാർത്ഥനകളും വിശിഷ്ടമായ വചനങ്ങളും അല്ലാഹുവിനാണ്. പ്രവാചകരേ, അങ്ങയുടെ മേൽ അല്ലാഹുവിന്റെ സമാധാനവും കാരുണ്യവും അനുഗ്രഹങ്ങളും ഉണ്ടാകട്ടെ. ഞങ്ങളുടെ മേലും അല്ലാഹുവിന്റെ സദ്‌വൃത്തരായ അടിമകളുടെ മേലും സമാധാനം ഉണ്ടാകട്ടെ. അല്ലാഹുവല്ലാതെ ആരാധ്യനില്ലെന്നും മുഹമ്മദ് നബി(സ) അല്ലാഹുവിന്റെ ദൂതനാണെന്നും ഞാൻ സാക്ഷ്യം വഹിക്കുന്നു.',
      reference: 'Sahih Muslim 403 (Shafi\'i wording)',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'inside_salawat_ibrahimi',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Salawat Ibrahimi (In Final Tashahhud)',
      titleMl: 'ഇബ്റാഹീമിയ്യ സ്വലാത്ത്',
      arabic:
          'اللَّهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِ سَيِّدِنَا مُحَمَّدٍ * كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ * وَبَارِكْ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِ سَيِّدِنَا مُحَمَّدٍ * كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ فِي الْعَالَمِينَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
      translationEn:
          'O Allah, bestow peace and blessings upon our master Muhammad and upon the family of our master Muhammad, as You bestowed peace upon Ibrahim and upon the family of Ibrahim; and bless Muhammad and the family of Muhammad as You blessed Ibrahim and the family of Ibrahim throughout the worlds. Indeed, You are Praiseworthy and Glorious.',
      translationMl:
          'അല്ലാഹുവേ, ഇബ്‌റാഹീം നബി(അ)ക്കും കുടുംബത്തിനും നീ അനുഗ്രഹം ചൊരിഞ്ഞത് പോലെ ഞങ്ങളുടെ നേതാവ് മുഹമ്മദ് നബി(സ)ക്കും അവിടുത്തെ കുടുംബത്തിനും നീ അനുഗ്രഹം ചൊരിയേണമേ. ലോകരിൽ ഇബ്‌റാഹീം നബി(അ)ക്കും കുടുംബത്തിനും ബറക്കത്ത് നൽകിയത് പോലെ മുഹമ്മദ് നബി(സ)ക്കും കുടുംബത്തിനും നീ ബറക്കത്ത് നൽകേണമേ. തീർച്ചയായും നീ സ്തുത്യർഹനും മഹത്വമുള്ളവനുമാണ്.',
      reference: 'Sahih al-Bukhari 3370 · Muslim 405',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'salah_sujud_sahw',
      kind: 'dhikr',
      source: 'hadith',
      category: 'inside_salah',
      titleEn: 'Dhikr in Sujud al-Sahw (Forgetfulness)',
      titleMl: 'സഹ്‌വിന്റെ സുജൂദിൽ ചൊല്ലുന്നത്',
      arabic: 'سُبْحَانَ مَنْ لَا يَنَامُ وَلَا يَسْهُو',
      translationEn: 'Glory be to the One who neither sleeps nor forgets.',
      translationMl: 'ഉറങ്ങാത്തവനും മറക്കാത്തവനുമായ അല്ലാഹു എത്രയോ പരിശുദ്ധൻ.',
      reference: 'Fiqh Manual Recommendation (Sujud al-Sahw)',
      targetCount: 3,
    ),

    // --- ADHAN & IQAMAH DHIKRS (ബാങ്കും ഇഖാമത്തും - PDF പേജ് 4) ---
    AdhkarEntry(
      id: 'dhikr_adhan',
      kind: 'dhikr',
      source: 'hadith',
      category: 'adhan_iqamah',
      titleEn: 'Adhan (Call to Prayer)',
      titleMl: 'ബാങ്ക് (അദാൻ)',
      arabic:
          'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ ، اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ\n'
          'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ (٢)\n'
          'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ (٢)\n'
          'حَيَّ عَلَى الصَّلَاةِ (٢)\n'
          'حَيَّ عَلَى الْفَلَاحِ (٢)\n'
          '[ഫജ്ർ ബാങ്കിൽ മാത്രം:] الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ (٢)\n'
          'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ\n'
          'لَا إِلَٰهَ إِلَّا اللَّهُ',
      translationEn:
          'Allahu Akbar (4x). Ash-hadu an la ilaha illallah (2x). Ash-hadu anna Muhammadar-Rasulullah (2x). Hayya \'alas-Salah (2x). Hayya \'alal-Falah (2x). [At Fajr:] As-Salatu khayrum minan-nawm (2x). Allahu Akbar (2x). La ilaha illallah (1x).',
      translationMl:
          'അല്ലാഹു ഏറ്റവും മഹാനാണ്. അല്ലാഹുവല്ലാതെ ആരാധ്യനില്ലെന്നും മുഹമ്മദ് നബി(സ) അല്ലാഹുവിന്റെ ദൂതനാണെന്നും ഞാൻ സാക്ഷ്യം വഹിക്കുന്നു. നിസ്കാരത്തിലേക്ക് വരൂ, വിജയത്തിലേക്ക് വരൂ. (ഫജ്റിൽ: ഉറക്കത്തേക്കാൾ ഉത്തമം നിസ്കാരമാണ്.) ബാങ്ക് കേൾക്കുന്നവൻ അതെല്ലാം ഏറ്റുചൊല്ലുകയും "ഹയ്യ അല..." കേൾക്കുമ്പോൾ "ലാ ഹൗല വലാ ഖുവ്വത്ത ഇല്ലാ ബില്ലാഹ്" എന്ന് പറയുകയും വേണം.',
      reference: 'Sahih Muslim 384 · Abu Dawud 500',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dhikr_iqamah',
      kind: 'dhikr',
      source: 'hadith',
      category: 'adhan_iqamah',
      titleEn: 'Iqamah (Second Call Before Salah)',
      titleMl: 'ഇഖാമത്ത്',
      arabic:
          'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ\n'
          'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ\n'
          'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ\n'
          'حَيَّ عَلَى الصَّلَاةِ\n'
          'حَيَّ عَلَى الْفَلَاحِ\n'
          'قَدْ قَامَتِ الصَّلَاةُ ، قَدْ قَامَتِ الصَّلَاةُ\n'
          'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ\n'
          'لَا إِلَٰهَ إِلَّا اللَّهُ',
      translationEn:
          'Allahu Akbar (2x), Shahadatayn (1x each), Hayya \'alas-Salah, Hayya \'alal-Falah, Qad qamatis-Salah (2x), Allahu Akbar (2x), La ilaha illallah.',
      translationMl:
          'ഇഖാമത്ത് കേൾക്കുന്നവനും ബാങ്ക് പോലെത്തന്നെ ഏറ്റുചൊല്ലുകയും "ഖദ് ഖാമത്തിസ്സ്വലാത്ത്" കേൾക്കുമ്പോൾ "അഖാമഹല്ലാഹു വ അദാമഹാ" എന്ന് പറയലും സുന്നത്താണ്.',
      reference: 'Sahih al-Bukhari 605 · Abu Dawud 528',
      targetCount: 1,
    ),

    // =========================================================================
    // PART B: DUAS (ദുആകൾ)
    // =========================================================================

    // --- AFTER 5 PRAYERS DUA (അഞ്ച് നേരത്തെ നിസ്കാര ശേഷമുള്ള ദുആ - PDF പേജ് 9) ---
    AdhkarEntry(
      id: 'dua_after_five_prayers_full',
      kind: 'dua',
      source: 'hadith',
      category: 'after_five_prayers',
      titleEn: 'Complete Dua After Every Fard Prayer',
      titleMl: 'നിസ്കാര ശേഷമുള്ള പൂർണ്ണമായ ദുആ',
      arabic:
          'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ * اللَّهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِ سَيِّدِنَا مُحَمَّدٍ * اللَّهُمَّ اغْفِرْ لِي ذُنُوبِي وَخَطَايَايَ كُلَّهَا * اللَّهُمَّ انْعِشْنِي وَاجْبُرْنِي وَاهْدِنِي لِصَالِحِ الْأَعْمَالِ وَالْأَخْلَاقِ * إِنَّهُ لَا يَهْدِي لِصَالِحِهَا وَلَا يَصْرِفُ سَيِّئَهَا إِلَّا أَنْتَ تَوَفَّنِي مُسْلِمًا وَأَلْحِقْنِي بِالصَّالِحِينَ * رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ * اللَّهُمَّ اغْفِرْ لِي وَلِوَالِدَيَّ رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا * آمِينَ بِرَحْمَتِكَ يَا أَرْحَمَ الرَّاحِمِينَ * وَصَلَّى اللَّهُ وَسَلَّمَ عَلَى خَيْرِ خَلْقِهِ سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِهِ وَصَحْبِهِ أَجْمَعِينَ * وَالْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      translationEn:
          'All praise is due to Allah, Lord of the worlds. O Allah, send blessings upon our master Muhammad and his family. O Allah, forgive all my sins and mistakes. O Allah, uplift me, mend my brokenness, and guide me to righteous deeds and noble character; none guides to what is righteous nor turns away what is evil except You. Cause me to die as a Muslim and join me with the righteous. Our Lord, grant us good in this world and the Hereafter, and protect us from the Fire. Forgive me and my parents and have mercy upon them as they raised me when I was small. Ameen, by Your mercy, O Most Merciful.',
      translationMl:
          'ലോകരക്ഷിതാവായ അല്ലാഹുവിനാണ് സർവ്വസ്തുതിയും. അല്ലാഹുവേ, മുഹമ്മദ് നബി(സ)ക്കും കുടുംബത്തിനും നീ സ്വലാത്ത് വർഷിക്കേണമേ. എന്റെ എല്ലാ പാപങ്ങളും തെറ്റുകളും നീ പൊറുത്തുതരേണമേ. എന്നെ ഉണർത്തുകയും കുറവുകൾ പരിഹരിക്കുകയും സൽകർമ്മങ്ങളിലേക്കും ഉത്തമ സ്വഭാവങ്ങളിലേക്കും എന്നെ നയിക്കുകയും ചെയ്യേണമേ. എന്നെ മുസ്‌ലിമായി മരിപ്പിക്കുകയും സജ്ജനങ്ങളോടൊപ്പം ചേർക്കുകയും ചെയ്യേണമേ. ഇഹത്തിലും പരത്തിലും ഞങ്ങൾക്ക് നന്മ നൽകുകയും നരകത്തിൽ നിന്ന് കാക്കുകയും ചെയ്യേണമേ. എനിക്കും എന്റെ മാതാപിതാക്കൾക്കും പൊറുത്തുതരികയും ചെറുപ്പത്തിൽ അവർ എന്നെ വളർത്തിയത് പോലെ അവർക്ക് കരുണ ചെയ്യുകയും ചെയ്യേണമേ. ആമീൻ.',
      reference: 'After Five Daily Prayers · Traditional Shafi\'i Litany',
      targetCount: 1,
    ),

    // --- AFTER ADHAN DUA (ബാങ്കിന് ശേഷമുള്ള ദുആ - PDF പേജ് 4) ---
    AdhkarEntry(
      id: 'dua_after_adhan',
      kind: 'dua',
      source: 'hadith',
      category: 'after_adhan',
      titleEn: 'Dua After Adhan (Call to Prayer)',
      titleMl: 'ബാങ്കിന് ശേഷമുള്ള ദുആ',
      arabic:
          'اللَّهُمَّ رَبَّ هَٰذِهِ الدَّعْوَةِ التَّامَّةِ * وَالصَّلَاةِ الْقَائِمَةِ * آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ وَالدَّرَجَةَ الرَّفِيعَةَ * وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ * وَارْزُقْنَا شَفَاعَتَهُ يَوْمَ الْقِيَامَةِ * إِنَّكَ لَا تُخْلِفُ الْمِيعَادَ',
      translationEn:
          'O Allah, Lord of this perfect call and established prayer, grant Muhammad the Wasilah (highest station), excellence, and elevated rank, and raise him to the praised station that You have promised him, and grant us his intercession on the Day of Resurrection. Indeed, You do not fail in Your promise.',
      translationMl:
          'പരിപൂർണ്ണമായ ഈ വിളിയുടെയും നിലനിൽക്കുന്ന ഈ നിസ്കാരത്തിന്റെയും നാഥനായ അല്ലാഹുവേ, മുഹമ്മദ് നബി(സ)ക്ക് വസീല എന്ന ഉന്നത പദവിയും ശ്രേഷ്ഠതയും ഉയർന്ന സ്ഥാനവും നൽകേണമേ. നീ വാഗ്ദാനം ചെയ്ത "മഖാമൻ മഹ്മൂദ്" എന്ന പ്രശംസനീയ സ്ഥാനത്ത് അവിടുത്തെ നീ നിയോഗിക്കേണമേ. അന്ത്യനാളിൽ നബി(സ)യുടെ ശഫാഅത്ത് ഞങ്ങൾക്ക് നൽകേണമേ. തീർച്ചയായും നീ വാഗ്ദാനം ലംഘിക്കുകയില്ല.',
      reference: 'Sahih al-Bukhari 614 · Al-Bayhaqi',
      targetCount: 1,
    ),

    // --- WUDU & AFTER WUDU DUAS (വുളൂഇൽ മുൻകൈ കഴുകുമ്പോഴും ശേഷവും - PDF പേജ് 5) ---
    AdhkarEntry(
      id: 'dua_wudu_hands',
      kind: 'dua',
      source: 'hadith',
      category: 'after_wudu',
      titleEn: 'Washing Hands at Start of Wudu',
      titleMl: 'വുളൂഇൽ മുൻകൈ കഴുകുമ്പോൾ',
      arabic:
          'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ * بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ * أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ * وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ * الْحَمْدُ لِلَّهِ الَّذِي جَعَلَ الْمَاءَ طَهُورًا',
      translationEn:
          'I seek refuge in Allah from the accursed Satan. In the name of Allah, the Entirely Merciful, the Especially Merciful. I bear witness that there is no deity except Allah alone without partner, and Muhammad is His servant and Messenger. All praise is for Allah who made water purifying.',
      translationMl:
          'ശപിക്കപ്പെട്ട പിശാചിൽ നിന്ന് ഞാൻ അല്ലാഹുവിനോട് അഭയം തേടുന്നു. പരമകാരുണികനും കരുണാനിധിയുമായ അല്ലാഹുവിന്റെ നാമത്തിൽ. ഏകനായ അല്ലാഹു അല്ലാതെ ആരാധ്യനില്ലെന്നും മുഹമ്മദ് നബി(സ) അല്ലാഹുവിന്റെ അടിമയും ദൂതനുമാണെന്നും ഞാൻ സാക്ഷ്യം വഹിക്കുന്നു. വെള്ളത്തെ ശുദ്ധീകരണ ഉപാധിയാക്കിയ അല്ലാഹുവിനാണ് സർവ്വസ്തുതിയും.',
      reference: 'Wudu Opening Sunnah · Shafi\'i Fiqh',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_after_wudu',
      kind: 'dua',
      source: 'hadith',
      category: 'after_wudu',
      titleEn: 'Dua After Completing Wudu',
      titleMl: 'വുളൂഇന് ശേഷമുള്ള ദുആ',
      arabic:
          'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ * وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ * اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ * وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ * وَاجْعَلْنِي مِنْ عِبَادِكَ الصَّالِحِينَ * سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا أَنْتَ أَسْتَغْفِرُكَ وَأَتُوبُ إِلَيْكَ',
      translationEn:
          'I bear witness that there is no deity except Allah alone, without partner, and I bear witness that Muhammad is His servant and Messenger. O Allah, make me among those who constantly repent, among those who purify themselves, and among Your righteous servants. Glory be to You, O Allah, and praise; I bear witness there is no deity except You, I seek Your forgiveness and repent to You.',
      translationMl:
          'ഏകനായ അല്ലാഹു അല്ലാതെ ആരാധ്യനില്ലെന്നും മുഹമ്മദ് നബി(സ) അവന്റെ അടിമയും ദൂതനുമാണെന്നും ഞാൻ സാക്ഷ്യം വഹിക്കുന്നു. അല്ലാഹുവേ, എന്നെ പശ്ചാത്തപിക്കുന്നവരിലും ശുദ്ധി പാലിക്കുന്നവരിലും നിന്റെ സജ്ജനങ്ങളായ അടിമകളിലും ഉൾപ്പെടുത്തേണമേ. അല്ലാഹുവേ, നിന്റെ പരിശുദ്ധിയെ വാഴ്ത്തുകയും നിന്നെ സ്തുതിക്കുകയും ചെയ്യുന്നു; നിന്നോട് ഞാൻ പാപമോചനം തേടുകയും തൗബ ചെയ്യുകയും ചെയ്യുന്നു.',
      reference: 'Sahih Muslim 234 · At-Tirmidhi 55 · An-Nasa\'i',
      targetCount: 1,
    ),

    // --- GENERAL & DAILY DUAS (പൊതുവായ / ദൈനംദിന ദുആകൾ - PDF പേജുകൾ 3, 5, 6, 7, 9, 10, 12 + ഖുർആൻ & ഹദീസ്) ---
    AdhkarEntry(
      id: 'dua_wake',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Upon Waking Up',
      titleMl: 'ഉറക്കിൽ നിന്ന് ഉണരുമ്പോൾ',
      arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      translationEn:
          'All praise is for Allah who gave us life after having taken it from us, and unto Him is the resurrection.',
      translationMl:
          'നമ്മെ മരിപ്പിച്ചതിനുശേഷം (ഉറക്കിയതിനുശേഷം) വീണ്ടും ജീവിപ്പിച്ച അല്ലാഹുവിനാണ് സർവ്വസ്തുതിയും. അവനിലേക്കാണ് പുനരുത്ഥാനം.',
      reference: 'Sahih al-Bukhari 6312',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_before_meal',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Before Starting a Meal',
      titleMl: 'ഭക്ഷണം കഴിക്കാൻ തുടങ്ങുമ്പോൾ',
      arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      translationEn: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
      translationMl: 'പരമകാരുണികനും കരുണാനിധിയുമായ അല്ലാഹുവിന്റെ നാമത്തിൽ.',
      reference: 'Sahih al-Bukhari 5376 · PDF p.3',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_forgot_bismillah',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'If You Forget Bismillah Before Eating',
      titleMl: 'ബിസ്മി ചൊല്ലാൻ മറന്നാൽ',
      arabic: 'بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
      translationEn: 'In the name of Allah at its beginning and at its end.',
      translationMl: 'ഇതിന്റെ തുടക്കത്തിലും ഒടുക്കത്തിലും അല്ലാഹുവിന്റെ നാമത്തിൽ.',
      reference: 'Abu Dawud 3767 · At-Tirmidhi 1858',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_after_meal',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'After Finishing a Meal',
      titleMl: 'ഭക്ഷണം കഴിച്ചു കഴിഞ്ഞാൽ',
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَٰذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
      translationEn:
          'Praise be to Allah who has fed me this and provided it for me without any might or power on my part.',
      translationMl:
          'എന്റെ യാതൊരു ശക്തിയോ കഴിവോ കൂടാതെ എനിക്ക് ഈ ആഹാരം നൽകുകയും ഉപജീവനമാക്കുകയും ചെയ്ത അല്ലാഹുവിനാണ് സർവ്വസ്തുതിയും.',
      reference: 'Abu Dawud · At-Tirmidhi',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_enter_bathroom',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Entering the Bathroom / Washroom',
      titleMl: 'ബാത്ത്‌റൂമിൽ കയറുമ്പോൾ',
      arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
      translationEn: 'O Allah, I seek refuge in You from male and female devils (impurity and evil).',
      translationMl: 'അല്ലാഹുവേ, ആൺ-പെൺ പിശാചുക്കളിൽ നിന്നും എല്ലാ മ്ലേച്ഛതകളിൽ നിന്നും നിന്നോട് ഞാൻ അഭയം തേടുന്നു.',
      reference: 'Sahih al-Bukhari 142 · Muslim 375',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_purification_bathroom',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'After Istinja (Purification)',
      titleMl: 'ശുചീകരണ ശേഷം',
      arabic: 'اللَّهُمَّ طَهِّرْ قَلْبِي مِنَ النِّفَاقِ وَحَصِّنْ فَرْجِي مِنَ الْفَوَاحِشِ',
      translationEn: 'O Allah, purify my heart from hypocrisy and safeguard my chastity from indecencies.',
      translationMl: 'അല്ലാഹുവേ, എന്റെ ഹൃദയത്തെ കാപട്യത്തിൽ നിന്നും എന്റെ ഗുഹ്യസ്ഥാനത്തെ മ്ലേച്ഛവൃത്തികളിൽ നിന്നും നീ ശുദ്ധീകരിക്കുകയും കാക്കുകയും ചെയ്യേണമേ.',
      reference: 'Adab al-Istinja · PDF p.3',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_exit_bathroom',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Exiting the Bathroom',
      titleMl: 'ബാത്ത്‌റൂമിൽ നിന്നും പുറത്തിറങ്ങിയാൽ',
      arabic: 'غُفْرَانَكَ الْحَمْدُ لِلَّهِ الَّذِي أَذْهَبَ عَنِّي الْأَذَى وَعَافَانِي',
      translationEn: 'I seek Your forgiveness. All praise is to Allah who removed harm from me and granted me wellness.',
      translationMl: 'അല്ലാഹുവേ, നിന്റെ പാപമോചനം തേടുന്നു. എന്നിൽ നിന്ന് ഉപദ്രവം നീക്കുകയും എനിക്ക് സൗഖ്യം നൽകുകയും ചെയ്ത അല്ലാഹുവിനാണ് സർവ്വസ്തുതിയും.',
      reference: 'Abu Dawud 30 · Ibn Majah 301',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_leave_home',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Leaving the Home (Complete)',
      titleMl: 'വീട്ടിൽ നിന്ന് പുറത്തിറങ്ങുമ്പോൾ',
      arabic:
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ * وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ * اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أَضِلَّ أَوْ أُضَلَّ أَوْ أَزِلَّ أَوْ أُزَلَّ أَوْ أَظْلِمَ أَوْ أُظْلَمَ أَوْ أَجْهَلَ أَوْ يُجْهَلَ عَلَيَّ',
      translationEn:
          'In the name of Allah, I trust in Allah; there is no might nor power except by Allah. O Allah, I seek refuge in You lest I stray or be led astray, slip or be made to slip, oppress or be oppressed, act foolishly or have folly committed against me.',
      translationMl:
          'അല്ലാഹുവിന്റെ നാമത്തിൽ, ഞാൻ അല്ലാഹുവിൽ ഭരമേൽപ്പിക്കുന്നു; അല്ലാഹുവിനെക്കൊണ്ടല്ലാതെ കഴിവോ ശക്തിയോ ഇല്ല. അല്ലാഹുവേ, ഞാൻ വഴിതെറ്റുകയോ മറ്റുള്ളവരാൽ വഴിതെറ്റിക്കപ്പെടുകയോ, വഴുതിപ്പോകുകയോ, അതിക്രമം കാണിക്കുകയോ അതിക്രമത്തിന് ഇരയാകുകയോ, വിവരക്കേട് പ്രവർത്തിക്കുകയോ ചെയ്യുന്നതിൽ നിന്ന് നിന്നോട് ഞാൻ അഭയം തേടുന്നു.',
      reference: 'Abu Dawud 5094 · At-Tirmidhi 3427',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_enter_home',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Entering the Home',
      titleMl: 'വീട്ടിലേക്ക് കയറുമ്പോൾ',
      arabic: 'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
      translationEn:
          'In the name of Allah we enter, and in the name of Allah we leave, and upon Allah our Lord we place our trust.',
      translationMl:
          'അല്ലാഹുവിന്റെ നാമത്തിൽ നാം പ്രവേശിക്കുന്നു; അല്ലാഹുവിന്റെ നാമത്തിൽ നാം പുറപ്പെട്ടു; ഞങ്ങളുടെ രക്ഷിതാവായ അല്ലാഹുവിൽ നാം ഭരമേൽപ്പിച്ചിരിക്കുന്നു.',
      reference: 'Abu Dawud 5096',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_enter_mosque',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Entering the Mosque',
      titleMl: 'പള്ളിയിൽ കയറുമ്പോൾ',
      arabic:
          'بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللَّهِ اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      translationEn:
          'In the name of Allah, and blessings and peace be upon the Messenger of Allah. O Allah, open the gates of Your mercy for me.',
      translationMl:
          'അല്ലാഹുവിന്റെ നാമത്തിൽ, അല്ലാഹുവിന്റെ ദൂതന്റെ മേൽ സ്വലാത്തും സലാമും ഉണ്ടാകട്ടെ. അല്ലാഹുവേ, നിന്റെ കാരുണ്യത്തിന്റെ കവാടങ്ങൾ എനിക്കായി തുറന്നുതരേണമേ.',
      reference: 'Sahih Muslim 713 · Ibn Majah 771',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_leave_mosque',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Leaving the Mosque',
      titleMl: 'പള്ളിയിൽ നിന്ന് പുറത്തിറങ്ങുമ്പോൾ',
      arabic:
          'بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللَّهِ اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
      translationEn:
          'In the name of Allah, and blessings and peace be upon the Messenger of Allah. O Allah, I ask You from Your bounty.',
      translationMl:
          'അല്ലാഹുവിന്റെ നാമത്തിൽ, അല്ലാഹുവിന്റെ ദൂതന്റെ മേൽ സ്വലാത്തും സലാമും ഉണ്ടാകട്ടെ. അല്ലാഹുവേ, നിന്റെ അനുഗ്രഹത്തിൽ നിന്ന് ഞാൻ ചോദിക്കുന്നു.',
      reference: 'Sahih Muslim 713 · Ibn Majah 771',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_sleep',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Before Sleeping (Bismika Allahumma)',
      titleMl: 'ഉറങ്ങാൻ കിടക്കുമ്പോൾ (ബിസ്മിക അല്ലാഹുമ്മ)',
      arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      translationEn: 'In Your name, O Allah, I die and I live.',
      translationMl: 'അല്ലാഹുവേ, നിന്റെ നാമത്തിൽ ഞാൻ മരിക്കുകയും ജീവിക്കുകയും ചെയ്യുന്നു.',
      reference: 'Sahih al-Bukhari 6324',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_sleep_bismika_rabbi',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Before Sleeping — Resting on One\'s Side',
      titleMl: 'ഉറങ്ങാൻ കിടന്നാൽ (ബിസ്മിക റബ്ബീ വളഅ്തു...)',
      arabic:
          'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي وَبِكَ أَرْفَعُهُ * إِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ',
      translationEn:
          'In Your name my Lord I lie down on my side and in Your name I raise it. If You withhold my soul, have mercy on it; and if You send it back, protect it as You protect Your righteous servants.',
      translationMl:
          'എന്റെ രക്ഷിതാവേ, നിന്റെ നാമത്തിൽ ഞാൻ എന്റെ പാർശ്വം വെക്കുന്നു; നിന്റെ സഹായത്താൽ തന്നെ ഞാൻ അത് ഉയർത്തുന്നു. നീ എന്റെ ആത്മാവിനെ പിടിച്ചെടുക്കുകയാണെങ്കിൽ അതിനോട് കരുണ കാണിക്കേണമേ; നീ അതിനെ വിട്ടയക്കുകയാണെങ്കിൽ നിന്റെ സജ്ജനങ്ങളായ അടിമകളെ സംരക്ഷിക്കുന്നത് പോലെ അതിനെ സംരക്ഷിക്കേണമേ.',
      reference: 'Sahih al-Bukhari 6320 · Muslim 2714',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_qunut',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Dua al-Qunut (Subh & Ramadan Witr)',
      titleMl: 'ഖുനൂത്ത്',
      arabic:
          'اللَّهُمَّ اهْدِنِي فِيمَنْ هَدَيْتَ * وَعَافِنِي فِيمَنْ عَافَيْتَ * وَتَوَلَّنِي فِيمَنْ تَوَلَّيْتَ * وَبَارِكْ لِي فِيمَا أَعْطَيْتَ * وَقِنِي شَرَّ مَا قَضَيْتَ * فَإِنَّكَ تَقْضِي وَلَا يُقْضَى عَلَيْكَ وَإِنَّهُ لَا يَذِلُّ مَنْ وَالَيْتَ * وَلَا يَعِزُّ مَنْ عَادَيْتَ * تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ * فَلَكَ الْحَمْدُ عَلَى مَا قَضَيْتَ * أَسْتَغْفِرُكَ وَأَتُوبُ إِلَيْكَ * وَصَلَّى اللَّهُ عَلَى خَيْرِ خَلْقِهِ سَيِّدِنَا مُحَمَّدٍ النَّبِيِّ الْأُمِّيِّ وَعَلَى آلِهِ وَصَحْبِهِ وَسَلَّمَ * رَبِّ اغْفِرْ وَارْحَمْ وَأَنْتَ خَيْرُ الرَّاحِمِينَ',
      translationEn:
          'O Allah, guide me among those You have guided, grant me well-being among those You have granted well-being, take me into Your care among those You have cared for, bless me in what You have given, and protect me from the evil of what You have decreed. Surely You decree and none can decree over You. None whom You befriend is humiliated, and none whom You oppose is honored. Blessed and Exalted are You, our Lord. To You belongs praise for what You have decreed. I seek Your forgiveness and repent to You. And may Allah bless our master Muhammad, his family, and his companions.',
      translationMl:
          'അല്ലാഹുവേ, നീ നേർവഴി കാണിച്ചവരുടെ കൂട്ടത്തിൽ എന്നെയും നേർവഴിയിലാക്കേണമേ. നീ സൗഖ്യം നൽകിയവരുടെ കൂട്ടത്തിൽ എനിക്കും സൗഖ്യം നൽകേണമേ. നീ സംരക്ഷിച്ചവരിൽ എന്നെയും സംരക്ഷിക്കേണമേ. നീ നൽകിയതിൽ എനിക്ക് ബറക്കത്ത് ചൊരിയേണമേ. നീ വിധിച്ച കാര്യങ്ങളുടെ കെടുതിയിൽ നിന്ന് എന്നെ കാക്കേണമേ. നീ വിധിക്കുന്നു, നിനക്ക് മേൽ ആരും വിധിക്കുകയില്ല. നീ സഹായിച്ചവൻ നിന്ദിതനാവുകയില്ല; നീ ശത്രുത വെച്ചവൻ പ്രതാപശാലിയാവുകയില്ല. ഞങ്ങളുടെ രക്ഷിതാവേ, നീ അനുഗ്രഹപൂർണ്ണനും ഉന്നതനുമാണ്; നിനക്കാണ് സർവ്വസ്തുതിയും. നിന്നോട് ഞാൻ പൊറുക്കലിനെ തേടുകയും പശ്ചാത്തപിക്കുകയും ചെയ്യുന്നു.',
      reference: 'Abu Dawud 1425 · Shafi\'i Subh Qunoot',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_after_salawat',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Dua After Salawat (Before Salam)',
      titleMl: 'സ്വലാത്തിന് ശേഷമുള്ള ദുആ (സലാമിന് മുമ്പ്)',
      arabic:
          'اللَّهُمَّ اغْفِرْ لِي مَا قَدَّمْتُ وَمَا أَخَّرْتُ وَمَا أَسْرَرْتُ وَمَا أَعْلَنْتُ وَمَا أَسْرَفْتُ وَمَا أَنْتَ أَعْلَمُ بِهِ مِنِّي * إِنَّكَ أَنْتَ الْمُقَدِّمُ وَأَنْتَ الْمُؤَخِّرُ لَا إِلَٰهَ إِلَّا أَنْتَ * اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ وَمِنْ عَذَابِ النَّارِ * وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ وَمِنْ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ',
      translationEn:
          'O Allah, forgive me for what I have sent ahead and what I have left behind, what I have concealed and what I have declared, what I have transgressed, and what You know better than me. You are the Advancer and the Delayer; there is no deity except You. O Allah, I seek refuge in You from the punishment of the grave, from the punishment of the Fire, from the trials of life and death, and from the trial of al-Masih ad-Dajjal.',
      translationMl:
          'അല്ലാഹുവേ, ഞാൻ മുൻകൂട്ടി ചെയ്തതും പിൻകാലത്ത് ചെയ്തതും രഹസ്യമാക്കിയതും പരസ്യമാക്കിയതും അതിര് കടന്നതും എന്നെക്കാൾ നിനക്ക് നന്നായി അറിയാവുന്നതുമായ എന്റെ എല്ലാ പാപങ്ങളും എനിക്ക് പൊറുത്തുതരേണമേ. അല്ലാഹുവേ, ഖബറിലെ ശിക്ഷയിൽ നിന്നും നരകശിക്ഷയിൽ നിന്നും ജീവിതത്തിലെയും മരണത്തിലെയും ഫിത്നകളിൽ നിന്നും മസീഹുദ്ദജ്ജാലിന്റെ ഫിത്നയിൽ നിന്നും നിന്നോട് ഞാൻ അഭയം തേടുന്നു.',
      reference: 'Sahih Muslim 771 & 588',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_tasbeeth',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Tasbeeth (Dua for Deceased at the Grave)',
      titleMl: 'തസ്ബീത്ത് (ഖബറിങ്കൽ ഉറപ്പിച്ച് നിർത്താനുള്ള ദുആ)',
      arabic:
          'اللَّهُمَّ ثَبِّتْهُ عِنْدَ السُّؤَالِ * اللَّهُمَّ أَلْهِمْهُ الْجَوَابَ * اللَّهُمَّ جَافِ الْقَبْرَ عَنْ جَنْبَيْهِ * اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ * اللَّهُمَّ آمِنْهُ مِنْ كُلِّ الْفَزَعِ',
      translationEn:
          'O Allah, keep him firm at the time of questioning. O Allah, inspire him with the right answer. O Allah, widen the grave from his two sides. O Allah, forgive him and have mercy on him. O Allah, grant him security from every terror.',
      translationMl:
          'അല്ലാഹുവേ, ചോദ്യവേളയിൽ ഇദ്ദേഹത്തെ നീ ഉറപ്പിച്ച് നിർത്തേണമേ. ശരിയായ ഉത്തരം നൽകാൻ നീ ബോധനം നൽകേണമേ. ഖബർ ഇദ്ദേഹത്തിന് വിശാലമാക്കി കൊടുക്കേണമേ. പൊറുത്തുതരികയും കരുണ ചെയ്യുകയും എല്ലാ ഭയങ്ങളിൽ നിന്നും നിർഭയത്വം നൽകുകയും ചെയ്യേണമേ.',
      reference: 'Abu Dawud 3221 · Janazah Manual',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_taziyat',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Ta\'ziyat (Condolence Dua)',
      titleMl: 'തഹ്‌സിയത്ത് (അനുശോചന ദുആ)',
      arabic: 'أَعْظَمَ اللَّهُ أَجْرَكُمْ * وَأَحْسَنَ عَزَاءَكُمْ * وَغَفَرَ اللَّهُ لِمَيِّتِكُمْ',
      translationEn:
          'May Allah magnify your reward, make your consolation good, and forgive your deceased.',
      translationMl:
          'അല്ലാഹു നിങ്ങളുടെ പ്രതിഫലം മഹത്തരമാക്കുകയും നിങ്ങൾക്ക് നല്ല ആശ്വാസം നൽകുകയും നിങ്ങളുടെ മരണപ്പെട്ടയാൾക്ക് പൊറുത്തുകൊടുക്കുകയും ചെയ്യട്ടെ.',
      reference: 'Al-Adhkar an-Nawawi',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_mayyith_3rd_takbir',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Mayyith Prayer — 3rd Takbir Dua',
      titleMl: 'മയ്യിത്ത് നിസ്കാരത്തിലെ മൂന്നാം തക്ബീറിൽ',
      arabic:
          'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ * وَاعْفُ عَنْهُ وَعَافِهِ * وَأَكْرِمْ نُزُلَهُ * وَوَسِّعْ مُدْخَلَهُ * وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ * وَنَقِّهِ مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الْأَبْيَضُ مِنَ الدَّنَسِ * وَأَبْدِلْهُ دَارًا خَيْرًا مِنْ دَارِهِ * وَأَهْلًا خَيْرًا مِنْ أَهْلِهِ * وَزَوْجًا خَيْرًا مِنْ زَوْجِهِ * وَأَدْخِلْهُ الْجَنَّةَ * وَأَعِذْهُ مِنْ عَذَابِ الْقَبْرِ وَفِتْنَتِهِ وَمِنْ عَذَابِ النَّارِ',
      translationEn:
          'O Allah, forgive him and have mercy on him, pardon him and grant him well-being, honor his reception, widen his entrance, and cleanse him of sins as a white garment is cleansed of filth. Grant him a better home, a better family, admit him to Paradise, and protect him from the trial and punishment of the grave and the Fire.',
      translationMl:
          'അല്ലാഹുവേ, ഇദ്ദേഹത്തിന് നീ പൊറുത്തുതരികയും കരുണ ചെയ്യുകയും മാപ്പ് നൽകുകയും സൗഖ്യം നൽകുകയും ചെയ്യേണമേ. വിരുന്നു സൽക്കാരം ആദരണീയമാക്കുകയും പ്രവേശന സ്ഥാനം വിശാലമാക്കുകയും ചെയ്യേണമേ. അഴുക്കിൽ നിന്ന് വെളുത്ത വസ്ത്രം ശുദ്ധിയാക്കുന്നത് പോലെ പാപങ്ങളിൽ നിന്ന് ഇദ്ദേഹത്തെ ശുദ്ധീകരിക്കുകയും സ്വർഗ്ഗത്തിൽ പ്രവേശിപ്പിക്കുകയും ഖബറിലെയും നരകത്തിലെയും ശിക്ഷയിൽ നിന്ന് കാക്കുകയും ചെയ്യേണമേ.',
      reference: 'Sahih Muslim 963',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_mayyith_4th_takbir',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Mayyith Prayer — 4th Takbir Dua',
      titleMl: 'മയ്യിത്ത് നിസ്കാരത്തിലെ നാലാം തക്ബീറിൽ',
      arabic:
          'اللَّهُمَّ لَا تَحْرِمْنَا أَجْرَهُ * وَلَا تَفْتِنَّا بَعْدَهُ * وَاغْفِرْ لَنَا وَلَهُ رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      translationEn:
          'O Allah, do not deprive us of his reward, do not put us to trial after him, and forgive us and him. Our Lord, grant us good in this world and the Hereafter and save us from the Fire.',
      translationMl:
          'അല്ലാഹുവേ, ഇദ്ദേഹത്തിന്റെ പ്രതിഫലം ഞങ്ങൾക്ക് തടയരുതേ; ഇദ്ദേഹത്തിന് ശേഷം ഞങ്ങളെ ഫിത്നയിൽ ആക്കരുതേ; ഞങ്ങൾക്കും ഇദ്ദേഹത്തിനും പൊറുത്തുതരേണമേ. ഇഹത്തിലും പരത്തിലും ഞങ്ങൾക്ക് നന്മ നൽകേണമേ.',
      reference: 'Abu Dawud 3201 · Shafi\'i Janazah',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_hasanah',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Goodness in Both Worlds (Rabbana Atina)',
      titleMl: 'ഇഹത്തിലും പരത്തിലും നന്മയ്ക്കുള്ള പ്രാർത്ഥന',
      arabic:
          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      translationEn:
          'Our Lord, grant us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
      translationMl:
          'ഞങ്ങളുടെ രക്ഷിതാവേ, ഇഹലോകത്തും പരലോകത്തും ഞങ്ങൾക്ക് നീ നന്മ നൽകേണമേ; നരകശിക്ഷയിൽ നിന്ന് ഞങ്ങളെ കാക്കേണമേ.',
      reference: 'Al-Baqarah 2:201',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_rabbana_la_tuzigh',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Steadfastness on Guidance',
      titleMl: 'സന്മാർഗ്ഗത്തിൽ ഉറച്ചുനിൽക്കാൻ പ്രാർത്ഥന',
      arabic:
          'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً ۚ إِنَّكَ أَنتَ الْوَهَّابُ',
      translationEn:
          'Our Lord, let not our hearts deviate after You have guided us, and grant us from Yourself mercy. Indeed, You are the Bestower.',
      translationMl:
          'ഞങ്ങളുടെ രക്ഷിതാവേ, ഞങ്ങളെ നീ നേർവഴിയിലാക്കിയതിന് ശേഷം ഞങ്ങളുടെ ഹൃദയങ്ങളെ തെറ്റിക്കരുതേ; നിന്റെ പക്കൽ നിന്ന് ഞങ്ങൾക്ക് നീ കാരുണ്യം നൽകേണമേ.',
      reference: 'Ali Imran 3:8',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_hasbunallah',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Allah Is Sufficient for Us',
      titleMl: 'ഞങ്ങൾക്ക് അല്ലാഹു മതി (ഹസ്ബുനല്ലാഹു വ നിഅ്മൽ വകീൽ)',
      arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      translationEn:
          'Sufficient for us is Allah, and He is the best Disposer of affairs.',
      translationMl:
          'ഞങ്ങൾക്ക് അല്ലാഹു മതി; അവൻ എത്ര നല്ല ഭരമേൽപ്പിക്കപ്പെടുന്നവൻ!',
      reference: 'Ali Imran 3:173',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_rabbana_faghfir',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Forgiveness & Entry With the Righteous',
      titleMl: 'പാപമോചനത്തിനും സജ്ജനങ്ങൾക്കൊപ്പം മരിക്കാനും',
      arabic:
          'رَبَّنَا فَاغْفِرْ لَنَا ذُنُوبَنَا وَكَفِّرْ عَنَّا سَيِّئَاتِنَا وَتَوَفَّنَا مَعَ الْأَبْرَارِ',
      translationEn:
          'Our Lord, forgive us our sins, remove from us our misdeeds, and cause us to die among the righteous.',
      translationMl:
          'ഞങ്ങളുടെ രക്ഷിതാവേ, ഞങ്ങളുടെ പാപങ്ങൾ നീ പൊറുത്തുതരികയും ഞങ്ങളുടെ തിന്മകൾ മായ്ച്ചുകളയുകയും പുണ്യവാന്മാരോടൊപ്പം ഞങ്ങളെ മരിപ്പിക്കുകയും ചെയ്യേണമേ.',
      reference: 'Ali Imran 3:193',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_rabbana_zalamna',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Supplication of Prophet Adam (AS) for Repentance',
      titleMl: 'തൗബയും പാപമോചനവും തേടുന്ന പ്രാർത്ഥന',
      arabic:
          'رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
      translationEn:
          'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers.',
      translationMl:
          'ഞങ്ങളുടെ രക്ഷിതാവേ, ഞങ്ങൾ ഞങ്ങളോട് തന്നെ അക്രമം ചെയ്തിരിക്കുന്നു. നീ ഞങ്ങൾക്ക് പൊറുത്തുതരികയും കരുണ ചെയ്യുകയും ചെയ്തില്ലെങ്കിൽ തീർച്ചയായും ഞങ്ങൾ നഷ്ടക്കാരിൽ പെട്ടുപോകും.',
      reference: 'Al-Araf 7:23',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_parents',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Dua for Parents',
      titleMl: 'മാതാപിതാക്കൾക്ക് വേണ്ടിയുള്ള പ്രാർത്ഥന',
      arabic: 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      translationEn:
          'My Lord, have mercy upon them as they brought me up when I was small.',
      translationMl:
          'എന്റെ രക്ഷിതാവേ, ചെറുപ്പത്തിൽ അവർ എന്നെ വളർത്തിപ്പോറ്റിയത് പോലെ അവർ ഇരുവർക്കും നീ കരുണ ചെയ്യേണമേ.',
      reference: 'Al-Isra 17:24',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_rabbi_zidni_ilma',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Increase in Knowledge',
      titleMl: 'അറിവ് വർദ്ധിപ്പിക്കാനുള്ള പ്രാർത്ഥന',
      arabic: 'رَّبِّ زِدْنِي عِلْمًا',
      translationEn: 'My Lord, increase me in knowledge.',
      translationMl: 'എന്റെ രക്ഷിതാവേ, എനിക്ക് നീ അറിവ് വർദ്ധിപ്പിച്ചു തരേണമേ.',
      reference: 'Ta-Ha 20:114',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_la_ilaha_illa_anta',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Dua of Prophet Yunus (AS) in Distress',
      titleMl: 'വിഷമഘട്ടത്തിൽ യൂനുസ് നബി(അ)യുടെ പ്രാർത്ഥന',
      arabic:
          'لَّا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ',
      translationEn:
          'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.',
      translationMl:
          'നീയല്ലാതെ ആരാധ്യനില്ല; നീ എത്രയോ പരിശുദ്ധൻ! തീർച്ചയായും ഞാൻ അക്രമികളിൽ പെട്ടുപോയിരിക്കുന്നു.',
      reference: 'Al-Anbiya 21:87',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'q_rabbana_hab_lana',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'Comfort of Eyes in Family & Righteousness',
      titleMl: 'ഇണകളിലും സന്താനങ്ങളിലും കൺകുളിർമയ്ക്കുള്ള പ്രാർത്ഥന',
      arabic:
          'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
      translationEn:
          'Our Lord, grant us from among our spouses and offspring comfort to our eyes and make us an example for the righteous.',
      translationMl:
          'ഞങ്ങളുടെ രക്ഷിതാവേ, ഞങ്ങളുടെ ഇണകളിൽ നിന്നും സന്താനങ്ങളിൽ നിന്നും ഞങ്ങൾക്ക് കൺകുളിർമ നൽകുകയും ഭക്തന്മാർക്ക് ഞങ്ങളെ മാതൃകയാക്കുകയും ചെയ്യേണമേ.',
      reference: 'Al-Furqan 25:74',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_travel',
      kind: 'dua',
      source: 'quran',
      category: 'general_daily',
      titleEn: 'When Beginning Travel',
      titleMl: 'യാത്ര പുറപ്പെടുമ്പോഴുള്ള പ്രാർത്ഥന',
      arabic:
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ ۝ وَإِنَّا إِلَىٰ رَبِّنَا لَمُنقَلِبُونَ',
      translationEn:
          'Glory be to Him who has subjected this to us, and we could never have it by our efforts; surely to our Lord we shall return.',
      translationMl:
          'ഇതിനെ ഞങ്ങൾക്ക് കീഴ്പ്പെടുത്തിത്തന്ന അല്ലാഹു എത്ര പരിശുദ്ധൻ! ഞങ്ങൾക്ക് സ്വന്തമായി ഇതിന് കഴിയുമായിരുന്നില്ല. തീർച്ചയായും ഞങ്ങളുടെ റബ്ബിലേക്ക് തന്നെ ഞങ്ങൾ മടങ്ങുന്നവരാണ്.',
      reference: 'Az-Zukhruf 43:13–14',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_anxiety',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Relief From Anxiety & Debt',
      titleMl: 'ദുഃഖത്തിൽ നിന്നും കടബാധ്യതയിൽ നിന്നും മോചനം',
      arabic:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
      translationEn:
          'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts and oppression.',
      translationMl:
          'അല്ലാഹുവേ, ദുഃഖം, വ്യസനം, അശക്തി, അലസത, പിശുക്ക്, ഭീരുത്വം, കടഭാരം, ജനങ്ങളുടെ ആധിപത്യം എന്നിവയിൽ നിന്ന് നിന്നോട് ഞാൻ അഭയം തേടുന്നു.',
      reference: 'Sahih al-Bukhari 6369',
      targetCount: 1,
    ),
    AdhkarEntry(
      id: 'dua_knowledge',
      kind: 'dua',
      source: 'hadith',
      category: 'general_daily',
      titleEn: 'Beneficial Knowledge & Provision',
      titleMl: 'ഉപകാരപ്രദമായ അറിവിനും ഹലാലായ റിസ്ഖിനും',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
      translationEn:
          'O Allah, I ask You for beneficial knowledge, pure provision, and deeds that are accepted.',
      translationMl:
          'അല്ലാഹുവേ, പ്രയോജനപ്രദമായ അറിവും വിശിഷ്ടമായ ഉപജീവനവും സ്വീകരിക്കപ്പെടുന്ന സൽകർമ്മവും ഞാൻ നിന്നോട് ചോദിക്കുന്നു.',
      reference: 'Ibn Majah 925',
      targetCount: 1,
    ),
  ];

  static const List<TasbihPreset> defaultTasbihPresets = [
    TasbihPreset(
      id: 'tasbih_subhanallah',
      arabic: 'سُبْحَانَ اللَّهِ',
      titleEn: 'SubhanAllah',
      titleMl: 'സുബ്ഹാനല്ലാഹ്',
      defaultTarget: 33,
    ),
    TasbihPreset(
      id: 'tasbih_alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّهِ',
      titleEn: 'Alhamdulillah',
      titleMl: 'അൽഹംദുലില്ലാഹ്',
      defaultTarget: 33,
    ),
    TasbihPreset(
      id: 'tasbih_allahuakbar',
      arabic: 'اللَّهُ أَكْبَرُ',
      titleEn: 'Allahu Akbar',
      titleMl: 'അല്ലാഹു അക്ബർ',
      defaultTarget: 33,
    ),
  ];
}
