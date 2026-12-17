import 'package:flutter/material.dart' show TextDirection;

/// Returns `'ml'` for instructional/fiqh/tajweed/adhkar/list content
/// when the UI language is `'en'`, preserving `'ml'` and `'ar'`.
String contentLangFor(String appLanguage) =>
    appLanguage == 'en' ? 'ml' : appLanguage;

/// Alias for instructional/fiqh/tajweed/adhkar explanations.
String explanationLangFor(String appLanguage) => contentLangFor(appLanguage);

class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isRtl => lang == 'ar';
  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;
  String get contentLang => contentLangFor(lang);
  String get explanationLang => explanationLangFor(lang);

  String _p(String en, String ml, String ar) {
    if (lang == 'ml') return ml;
    if (lang == 'ar') return ar;
    return en;
  }

  // Brand
  String get appTitle => _p('Ibadia', 'ഇബാദിയ', 'عبادية');
  String get appTagline => _p(
        'Quran, Prayer & Daily Adhkar',
        'ഖുർആൻ, നമസ്കാരം, ദൈനംദിന ദിക്റുകൾ',
        'القرآن والصلاة والأذكار اليومية',
      );

  // 3 Primary Bottom Navigation Tabs
  String get homeTab => _p('Home', 'ഹോം', 'الرئيسية');
  String get dashboardTab => homeTab;
  String get quranTab => _p('Quran', 'ഖുർആൻ', 'القرآن');
  String get featuresTab => _p('Features', 'ഫീച്ചറുകൾ', 'الميزات');
  String get settingsTab => _p('Settings', 'സെറ്റിംഗ്സ്', 'الإعدادات');
  String get backToHome => homeTab;

  // Quran Sub-tabs & Standalone Tool Tab Labels
  String get surahTabLabel => _p('Surah', 'സൂറത്ത്', 'السور');
  String get juzTabLabel => _p('Juz', 'ജുസ്അ്', 'الأجزاء');
  String get bookmarksTab => _p('Bookmarks', 'ബുക്ക്‌മാർക്ക്', 'المحفوظات');
  String get exportTab => _p('Export', 'എക്സ്പോർട്ട്', 'تصدير');
  String get prayerShortTab => _p('Prayer', 'നിസ്കാരം', 'الصلاة');
  String get hijriCalendarTab => _p('Hijri', 'ഹിജ്‌രി', 'الهجري');
  String get adhkarTab => _p('Adhkar', 'ദിക്ർ', 'الأذكار');
  String get tasbihTab => _p('Tasbih', 'തസ്ബീഹ്', 'تسبيح');
  String get names99Tab => _p('99 Names', '99 നാമങ്ങൾ', '٩٩ اسماً');

  String get lastRead => _p('Last Read', 'അവസാനം വായിച്ചത്', 'آخر قراءة');
  String get continueReading => _p('Continue Reading', 'വായന തുടരുക', 'متابعة القراءة');
  String get searchHint => _p(
        'Search Surah (e.g. Yaseen, Kahf, 36)...',
        'സൂറത്ത് തിരയുക (ഉദാ: യാസീൻ, കഹ്ഫ്, 36)...',
        'ابحث عن سورة (مثال: يس، الكهف، 36)...',
      );
  String get ayahsLabel => _p('Ayahs', 'ആയത്തുകൾ', 'آيات');
  String get ayahLabel => _p('Ayah', 'ആയത്ത്', 'آية');
  String get surahLabel => _p('Surah', 'സൂറത്ത്', 'سورة');
  String get pageLabel => _p('Page', 'പേജ്', 'صفحة');
  String get pagesLabel => _p('Pages', 'പേജുകൾ', 'صفحات');
  String get juzLabel => _p('Juz', 'ജുസ്അ്', 'جزء');
  String get loadError => _p(
        'Could not load data. Please check your internet connection.',
        'ഡാറ്റ ലോഡ് ചെയ്യാനായില്ല. ഇന്റർനെറ്റ് കണക്ഷൻ പരിശോധിക്കുക.',
        'تعذر تحميل البيانات. يرجى التحقق من اتصال الإنترنت.',
      );
  String get retry => _p('Retry', 'വീണ്ടും ശ്രമിക്കുക', 'إعادة المحاولة');
  String get noBookmarks => _p(
        'No bookmarks saved yet. Tap the bookmark icon on any Ayah or Surah to save it here.',
        'ഇതുവരെ ബുക്ക്‌മാർക്കുകൾ ഒന്നും സേവ് ചെയ്തിട്ടില്ല. ഏതെങ്കിലും ആയത്തിലോ സൂറത്തിലോ ബുക്ക്‌മാർക്ക് അമർത്തുക.',
        'لا توجد إشارات مرجعية محفوظة بعد.',
      );
  String get copiedAyah => _p('Ayah copied', 'ആയത്ത് കോപ്പി ചെയ്തു', 'تم نسخ الآية');
  String get bookmarkSaved => _p('Bookmark saved', 'ബുക്ക്‌മാർക്ക് സേവ് ചെയ്തു', 'تم حفظ الإشارة');
  String get bookmarkRemoved => _p('Bookmark removed', 'ബുക്ക്‌മാർക്ക് നീക്കം ചെയ്തു', 'تمت إزالة الإشارة');
  String get loadingNextSurah => _p('Loading next Surah...', 'അടുത്ത സൂറത്ത് ലോഡ് ചെയ്യുന്നു...', 'جاري تحميل السورة التالية...');
  String get loadingPrevSurah => _p('Loading previous Surah...', 'മുമ്പത്തെ സൂറത്ത് ലോഡ് ചെയ്യുന്നു...', 'جاري تحميل السورة السابقة...');
  String get loadPrevSurahBtn => _p('Load Previous Surah', 'മുമ്പത്തെ സൂറത്ത് വായിക്കുക', 'تحميل السورة السابقة');
  String get loadNextSurahBtn => _p('Load Next Surah', 'അടുത്ത സൂറത്ത് വായിക്കുക', 'تحميل السورة التالية');
  String get commonlyRecited => _p('Commonly Recited', 'പതിവായി ഓതുന്നവ', 'سور مختارة');
  String get searchSurah => _p('Search Surah', 'സൂറത്ത് തിരയുക', 'ابحث عن سورة');

  // Settings
  String get settings => _p('Settings', 'സെറ്റിംഗ്സ്', 'الإعدادات');
  String get quranSettingsTitle => _p('Quran Reader Settings', 'ഖുർആൻ റീഡർ സെറ്റിംഗ്സ്', 'إعدادات قراءة القرآن');
  String get featuresSettingsTitle => _p('Prayer Times, Alarms & Hijri', 'നിസ്കാരം, അലാറം & ഹിജ്‌രി സെറ്റിംഗ്സ്', 'إعدادات الصلاة والمنبهات');
  String get appLanguage => _p('App Language', 'ആപ്പ് ഭാഷ', 'لغة التطبيق');
  String get readingMode => _p('Reading Mode', 'വായനാ രീതി', 'وضع القراءة');
  String get modeMushaf => _p('Mushaf Page', 'മുസ്ഹഫ് പേജ്', 'صفحة مصحف');
  String get modeVerse => _p('Verse List', 'ആയത്ത് ലിസ്റ്റ്', 'قائمة الآيات');
  String get readingTheme => _p('Reading Theme', 'വായനാ തീം', 'مظهر القراءة');
  String get themeLight => _p('Light', 'ലൈറ്റ്', 'فاتح');
  String get themeSepia => _p('Sepia', 'സെപിയ', 'ورقي');
  String get themeDark => _p('Dark', 'ഡാർക്ക്', 'داكن');
  String get showTranslation => _p('Show Translation', 'പരിഭാഷ കാണിക്കുക', 'إظهار الترجمة');
  String get showTranslationDesc => _p(
        'Toggle translations on or off (Quran Arabic always stays visible)',
        'പരിഭാഷ ഓൺ/ഓഫ് ചെയ്യാം (അറബിക് ടെക്സ്റ്റ് എപ്പോഴും ഉണ്ടാകും)',
        'تفعيل أو إيقاف الترجمة (النص العربي للقرآن يظهر دائماً)',
      );
  String get translationLanguages => _p('Translation Languages', 'പരിഭാഷാ ഭാഷകൾ', 'لغات الترجمة');
  String get langEnglish => _p('English', 'ഇംഗ്ലീഷ്', 'الإنجليزية');
  String get langMalayalam => _p('Malayalam', 'മലയാളം', 'المالايالامية');
  String get langArabicTafsir => _p('Arabic (Al-Muyassar)', 'അറബിക് (തഫ്സീർ അൽ-മുയസ്സർ)', 'العربية (التفسير الميسر)');
  String get arabicFontSize => _p('Arabic Font Size', 'അറബിക് ഫോണ്ട് സൈസ്', 'حجم الخط العربي');
  String get quranFontTitle => _p('Quran Font & Script', 'ഖുർആൻ ഫോണ്ടും സ്ക്രിപ്റ്റും', 'خط القرآن والرسم');
  String get uthmaniScriptGroup => _p('Uthmani (Madani)', 'ഉസ്മാനി (മദനി)', 'الرسم العثماني');
  String get indopakScriptGroup => _p('Indo-Pak', 'ഇന്തോ-പാക്', 'الخط الهندي والباكستاني');
  String get fontPreviewLabel => _p('Live Sample Preview', 'തത്സമയ മാതൃക', 'معاينة فورية');
  String get indopakTajweedNote => _p(
        'Indo-Pak script renders clean monochrome verses; Tajweed color coding applies to Uthmani script.',
        'ഇന്തോ-പാക് സ്ക്രിപ്റ്റിൽ തജ്‌വീദ് നിറങ്ങൾ ബാധകമല്ല (ഉസ്മാനി ഫോണ്ടുകളിൽ ലഭ്യമാണ്).',
        'تلوين التجويد متاح مع خطوط الرسم العثماني فقط.',
      );
  String get translationFontSize => _p('Translation Font Size', 'പരിഭാഷ ഫോണ്ട് സൈസ്', 'حجم خط الترجمة');
  String get fontSize => _p('Font Size', 'ഫോണ്ട് വലിപ്പം', 'حجم الخط');
  String get autoScrollSpeed => _p('Auto-Scroll Speed', 'ഓട്ടോ-സ്ക്രോൾ വേഗത', 'سرعة التمرير التلقائي');
  String get autoScrollHint => _p(
        'Tap to Play/Pause, Drag anywhere, Long-press to adjust speed.',
        'ടാപ്പ് ചെയ്താൽ പ്ലേ/പോസ്, ഡ്രാഗ് ചെയ്താൽ മാറ്റാം, ലോങ്ങ് പ്രസ്സ് ചെയ്താൽ സ്പീഡ് മാറ്റാം.',
        'اضغط للتشغيل/الإيقاف، اسحب لأي مكان، واضغط مطولاً لتغيير السرعة.',
      );
  String get floatingControlsTipTitle => _p(
        'Auto-Scroll & Quick Reader Controls',
        'ഓട്ടോ-സ്ക്രോൾ & ക്വിക്ക് കൺട്രോളുകൾ',
        'التمرير التلقائي وأدوات القراءة السريعة',
      );
  String get resetButtonPos => _p('Reset Floating Button Position', 'ഫ്ലോട്ടിംഗ് ബട്ടൺ പഴയ സ്ഥലത്തേക്ക് മാറ്റുക', 'إعادة زر التمرير للموقع الافتراضي');
  String get pause => _p('Pause', 'പോസ്', 'إيقاف مؤقت');
  String get play => _p('Start', 'തുടങ്ങുക', 'تشغيل');
  String get done => _p('Done', 'ശരി', 'تم');
  String get closeLabel => _p('Close', 'അടയ്ക്കുക', 'إغلاق');
  String get autoSavedHint => _p('All changes save automatically', 'എല്ലാ മാറ്റങ്ങളും തനിയെ സേവ് ആകുന്നു', 'تُحفظ جميع التغييرات تلقائياً');
  String get fullSurahBadge => _p('Full Surah', 'പൂർണ്ണ സൂറത്ത്', 'سورة كاملة');
  String get bookmarkSurah => _p('Bookmark Surah', 'സൂറത്ത് ബുക്ക്‌മാർക്ക് ചെയ്യുക', 'حفظ السورة');

  // Home Feature Grid & Actions
  String get dashboardSearchHint => _p(
        'Search Surah, Prayer, 99 Names, Adhkar, Export...',
        'സൂറത്ത്, നമസ്കാരം, 99 നാമങ്ങൾ, ദിക്ർ, എക്സ്പോർട്ട് തിരയുക...',
        'ابحث عن سورة أو ميزة أو اسم أو ذكر...',
      );
  String get recentActivityTitle => _p('Recent Activity', 'സമീപകാല പ്രവർത്തനങ്ങൾ', 'النشاطات الأخيرة');
  String get recentActivityEmpty => _p(
        'Your recently read Surahs appear here so you can resume right where you left off.',
        'നിങ്ങൾ അടുത്തിടെ ഓതിയ സൂറത്തുകൾ കൃത്യമായ സ്ഥലത്തുനിന്ന് തുടരാൻ ഇവിടെ കാണാം.',
        'ستظهر السور التي قرأتها مؤخراً هنا للمتابعة من موضع التوقف.',
      );
  String get clearHistoryLabel => _p('Clear', 'മായ്ക്കുക', 'مسح');
  String get quickActionsTitle => _p('Features & Tools', 'ഫീച്ചറുകളും ടൂളുകളും', 'الأدوات والميزات');
  String get categoriesTitle => _p('Other Features', 'മറ്റ് ഫീച്ചറുകൾ', 'ميزات أخرى');
  String get homeReadingSectionTitle => _p(
        'Reading & Learning',
        'പാരായണവും പഠനവും',
        'القراءة والتعلم',
      );
  String get homeToolsSectionTitle => _p(
        'Time, Calendar & Tools',
        'സമയം, കലണ്ടർ & ടൂളുകൾ',
        'الأوقات والأدوات',
      );
  String get noSearchResults => _p(
        'No matching Surah, tool, Name, or Dhikr found.',
        'യോജിച്ച സൂറത്തോ ഫീച്ചറോ നാമമോ കണ്ടെത്താനായില്ല.',
        'لم يتم العثور على نتائج مطابقة.',
      );
  String get actionReadQuran => _p('Read Quran', 'ഖുർആൻ വായന', 'قراءة القرآن');
  String get actionJuz => _p('Juz Index', 'ജുസ്അ്', 'الأجزاء');
  String get actionBookmarks => _p('Bookmarks', 'ബുക്ക്‌മാർക്ക്', 'المحفوظات');
  String get actionPrayer => _p('Prayer Times', 'നിസ്കാര സമയം', 'أوقات الصلاة');
  String get actionHijri => _p('Hijri Calendar', 'ഹിജ്‌രി കലണ്ടർ', 'التقويم الهجري');
  String get actionAutoSilent => _p('Prayer Sound Mode', 'പ്രെയർ സൗണ്ട് മോഡ്', 'وضع الصوت وقت الصلاة');
  String get actionAdhkar => _p('Adhkar & Duas', 'ദിക്ർ & ദുആ', 'الأذكار اليومية');
  String get actionDhikrs => _p('Dhikrs', 'ദിക്റുകൾ', 'الأذكار');
  String get actionDuas => _p('Duas', 'ദുആകൾ', 'الأدعية');
  String get actionCounter => _p('Tasbih Counter', 'തസ്ബീഹ് കൗണ്ടർ', 'العدّاد');
  String get actionNames99 => _p('99 Names', '99 നാമങ്ങൾ', 'أسماء الله');
  String get actionTajweed => _p('Tajweed Guide', 'തജ്‌വീദ് നിയമം', 'أحكام التجويد');
  String get actionExport => _p('Export PDF / PNG', 'എക്സ്പോർട്ട് PDF / PNG', 'تصدير PDF');
  String get actionIbadahGuide => _p('Ibadah & Salah', 'ഇബാദത്ത് & നിസ്കാരം', 'دليل الصلاة والعبادات');
  String get actionNiyyah => _p('Niyyah', 'നിയ്യത്ത്', 'النية');
  String get actionSalahGuide => _p('Salah Guide', 'സ്വലാത്ത് ഗൈഡ്', 'دليل الصلاة');
  String get actionRawatibSurahs => _p('Rawatib & Surahs', 'റവാതിബും സൂറത്തുകളും', 'الرواتب والسور');
  String get actionMayyithGuide => _p('Mayyith Guide', 'മയ്യിത്ത് ഗൈഡ്', 'دليل الجنازة');
  String get actionSettings => _p('Settings', 'സെറ്റിംഗ്സ്', 'الإعدادات');

  // Daily Spotlight Cards on Home
  String get dailyNameTitle => _p('Name of Allah', 'അല്ലാഹുവിന്റെ നാമം', 'من أسماء الله الحسنى');
  String get dailyTajweedTitle => _p('Tajweed Rule Highlight', 'ഇന്നത്തെ തജ്‌വീദ് നിയമം', 'قاعدة تجويد اليوم');
  String get viewMeaningBtn => _p('View Meaning', 'അർത്ഥം കാണുക', 'عرض المعنى');
  String get exploreRuleBtn => _p('Explore Rules', 'നിയമങ്ങൾ കാണുക', 'استعراض القواعد');

  // 99 Names Dual View
  String get names99Title => _p('99 Names of Allah', 'അല്ലാഹുവിന്റെ 99 നാമങ്ങൾ', 'أسماء الله الحسنى');
  String get names99Subtitle => _p('Asmaul Husna', 'അസ്മാഉൽ ഹുസ്ന', '٩٩ اسماً');
  String get names99GridMode => _p('Arabic Grid', 'അറബിക് ഗ്രിഡ്', 'جدول عربي');
  String get names99ListMode => _p('Detailed List', 'വിശദമായ ലിസ്റ്റ്', 'قائمة مع المعاني');
  String get names99SearchHint => _p(
        'Search number, Arabic, English, or Malayalam...',
        'നമ്പർ, അറബിക്, ഇംഗ്ലീഷ്, മലയാളം തിരയുക...',
        'ابحث بالرقم أو الاسم أو المعنى...',
      );
  String get names99Studied => _p('Studied', 'പഠിച്ചത്', 'تمت دراسته');
  String get names99MarkStudied => _p('Mark as Studied', 'പഠിച്ചതായി അടയാളപ്പെടുത്തുക', 'تحديد كمدروس');
  String get names99GridHint => _p(
        'Tap any Arabic name to view transliteration, meanings & reflection',
        'അർത്ഥവും വിശദീകരണവും കാണാൻ ഏതെങ്കിലും നാമത്തിൽ ടാപ്പ് ചെയ്യുക',
        'اضغط على أي اسم لعرض معانيه وتفاصيله',
      );
  String get meaningEnglishLabel => _p('English Meaning', 'ഇംഗ്ലീഷ് അർത്ഥം', 'المعنى بالإنجليزية');
  String get meaningMalayalamLabel => _p('Malayalam Meaning', 'മലയാളം അർത്ഥം', 'المعنى بالمالايالامية');
  String get meaningArabicLabel => _p('Arabic Explanation', 'അറബിക് വിശദീകരണം', 'الشرح بالعربية');
  String get reflectionLabel => _p('Reflection', 'ആശയം / വിവരണം', 'التدبر والتأمل');
  String get copiedNameNotice => _p('Copied to clipboard', 'കോപ്പി ചെയ്തു', 'تم النسخ');
  String get previousLabel => _p('Previous', 'മുമ്പത്തേത്', 'السابق');
  String get nextLabel => _p('Next', 'അടുത്തത്', 'التالي');

  // Tajweed Guide & Legends
  String get tajweedGuideTitle => _p('Tajweed Guide', 'തജ്‌വീദ് ഗൈഡ്', 'دليل التجويد');
  String get tajweedColorPaletteTab => _p('Color Palette', 'കളർ പാലറ്റ്', 'دليل الألوان');
  String get tajweedBriefGuideTab => _p('Brief Guide', 'ലഘു പരിചയം', 'الشرح الموجز');
  String get tajweedGuideLessonsTab => _p(
        'Lessons & Color Guide',
        'വർണ്ണ ഗൈഡ് & പാഠങ്ങൾ',
        'الألوان والدروس',
      );
  String get tajweedChartTab => _p(
        'Tajweed Chart',
        'തജ്‌വീദ് പട്ടിക',
        'جدول التجويد والوقف',
      );
  String get tajweedChartSubtitle => _p(
        'Noon Sakinah, Meem Sakinah & Waqf Signs (Arabic & Malayalam)',
        'നൂൻ സാകിൻ, മീം സാകിൻ & വഖ്ഫ് ചിഹ്നങ്ങൾ (അറബി & മലയാളം)',
        'أحكام النون الساكنة والميم الساكنة وعلامات الوقف',
      );
  String get tajweedBriefGuideSubtitle => _p(
        'Introduction & 8 essential lessons with verified Quranic examples',
        'ആമുഖവും തിരുത്തിയ 8 പ്രധാന പാഠങ്ങളും പട്ടികകളും',
        'مقدمة و٨ دروس أساسية مع أمثلة قرآنية محققة',
      );
  String get tajweedExpandAll => _p('Expand All', 'എല്ലാം തുറക്കുക', 'توسيع الكل');
  String get tajweedCollapseAll => _p('Collapse All', 'എല്ലാം ചുരുക്കുക', 'طي الكل');
  String get tajweedLetterCol => _p('Letter', 'അക്ഷരം', 'الحرف');
  String get tajweedArticulationCol => _p('Articulation Point', 'ഉച്ചാരണസ്ഥാനം', 'المخرج');
  String get tajweedExampleCol => _p('Example', 'ഉദാഹരണം', 'مثال');
  String get tajweedSignCol => _p('Sign', 'ചിഹ്നം', 'العلامة');
  String get tajweedMeaningCol => _p('Rule & Meaning', 'നിയമവും അർത്ഥവും', 'الحكم والمعنى');
  String get tajweedColorCoding => _p('Tajweed Color Coding', 'തജ്‌വീദ് കളർ കോഡിംഗ്', 'ألوان التجويد');
  String get tajweedRuleHeader => _p('Tajweed Rules', 'തജ്‌വീദ് നിയമങ്ങൾ', 'أحكام التجويد');
  String get tajweedExamplesLabel => _p('Examples from Quran', 'ഖുർആനിലെ ഉദാഹരണങ്ങൾ', 'أمثلة من القرآن');
  String get tajweedFullGuideBtn => _p('Open Full Tajweed Guide', 'പൂർണ്ണ തജ്‌വീദ് ഗൈഡ് തുറക്കുക', 'فتح دليل التجويد الكامل');
  String get tajweedLegendShort => _p('Tajweed Colors', 'തജ്‌വീദ് നിറങ്ങൾ', 'ألوان التجويد');
  String get tajweedTapHint => _p('Tap rule for details', 'വിവരങ്ങൾക്ക് ടാപ്പ് ചെയ്യുക', 'اضغط للتفاصيل');
  String get tajweedPullUpHint => _p(
        'Pull up to view full Quran reference Ayahs',
        'പൂർണ്ണ ആയത്ത് റഫറൻസുകൾ കാണാൻ മുകളിലേക്ക് വലിക്കുക',
        'اسحب للأعلى لعرض الآيات الكاملة كمرجع',
      );
  String tajweedCurrentSurahMatchesTitle(String surahName, int count) => _p(
        'In $surahName ($count)',
        '$surahName സൂറത്തിൽ ($count ആയത്തുകൾ)',
        'في $surahName ($count)',
      );
  String get tajweedNoSurahMatches => _p(
        'No verses with this rule in the current Surah.',
        'ഈ സൂറത്തിൽ ഈ നിയമം വരുന്ന ആയത്തുകൾ ഇല്ല.',
        'لا توجد آيات بهذا الحكم في هذه السورة.',
      );
  String get tajweedMoreQuranExamplesTitle => _p(
        'More Full-Ayah Examples from Quran',
        'ഖുർആനിൽ നിന്നുള്ള കൂടുതൽ പൂർണ്ണ ആയത്തുകൾ',
        'آيات كاملة أخرى من القرآن الكريم',
      );
  String get tajweedHubSubtitle => _p(
        'Select a guide section to open full lessons & rules',
        'പഠിക്കാൻ ആഗ്രഹിക്കുന്ന തജ്‌വീദ് വിഭാഗം തിരഞ്ഞെടുക്കുക',
        'اختر قسم التجويد لفتح الدروس والأحكام الكاملة',
      );
  String get tajweedColorPaletteDesc => _p(
        '10 color rules · Tap for Quranic verses',
        '10 കളർ നിയമങ്ങൾ · ആയത്ത് ഉദാഹരണങ്ങൾ സഹിതം',
        '١٠ أحكام ملونة · مع أمثلة قرآنية',
      );
  String get tajweedTtqTitle => _p(
        'Thadreebu Tajweedul Quran',
        'തദ്‌രീബു തജ്‌വീദിൽ ഖുർആൻ',
        'تدريب تجويد القرآن',
      );
  String get tajweedTtqShortSubtitle => _p(
        'Illustrated Tajweed Guide & Makharij Atlas',
        'ചിത്രസഹിത തജ്‌വീദ് & മഖ്‌റജ് പഠനസഹായി',
        'دليل التجويد المصور ومخارج الحروف',
      );
  String get ttqTapLetterHint => _p(
        'Tap any letter to inspect its rule & example',
        'നിയമവും ഉദാഹരണവും കാണാൻ അക്ഷരത്തിൽ തൊടുക',
        'اضغط على أي حرف لعرض الحكم والمثال',
      );
  String get ttqTapDiagramHint => _p(
        'Tap diagram to zoom',
        'ചിത്രം വലുതാക്കി കാണാൻ തൊടുക',
        'اضغط لتكبير الرسم التوضيحي',
      );
  String get ttqDiagramLabelsTitle => _p(
        'Key Parts in Diagram',
        'ചിത്രത്തിലെ പ്രധാന ഭാഗങ്ങൾ',
        'أهم الأجزاء في الرسم',
      );
  String get ttqResetZoom => _p('Reset zoom', 'സൂം പുനഃക്രമീകരിക്കുക', 'إعادة ضبط التكبير');
  String get ttqZoomHint => _p(
        'Pinch or double-tap to zoom',
        'സൂം ചെയ്യാൻ പിഞ്ച് ചെയ്യുക അല്ലെങ്കിൽ ഡബിൾ ടാപ്പ് ചെയ്യുക',
        'قرّب بإصبعيك أو انقر مرتين للتكبير',
      );
  String get ttqPreviousLesson => _p('Previous Lesson', 'മുമ്പത്തെ പാഠം', 'الدرس السابق');
  String get ttqNextLesson => _p('Next Lesson', 'അടുത്ത പാഠം', 'الدرس التالي');
  String get ttqBackToCourse => _p('Lesson Index', 'പാഠങ്ങളുടെ പട്ടിക', 'فهرس الدروس');
  String get tajweedMakharijAtlasTab => _p(
        'Makharij Photo Atlas & Comparison',
        'മഖ്‌റജ് ഫോട്ടോ അറ്റ്‌ലസും താരതമ്യവും',
        'أطلس مخارج الحروف والمقارنة',
      );
  String get tajweedMakharijAtlasSubtitle => _p(
        'Visual 28-letter diagrams & comparison cards',
        '28 അക്ഷരങ്ങളുടെ ചിത്രസഹിത ഉച്ചാരണ സ്ഥാനങ്ങളും താരതമ്യവും',
        'رسوم توضيحية لـ ٢٨ حرفًا ومقارنة المخارج',
      );
  String get ttqListenLabel => _p('Listen', 'കേൾക്കുക', 'استمع');
  String get ttqReciteLabel => _p('Recite', 'പാരായണം കേൾക്കുക', 'استمع للتلاوة');

  // Audio Recitation
  String get reciter => _p('Reciter', 'ഖാരിഅ്', 'القارئ');
  String get playAyah => _p('Play Ayah', 'ആയത്ത് കേൾക്കുക', 'تشغيل الآية');
  String get pauseAyah => _p('Pause recitation', 'പാരായണം നിർത്തുക', 'إيقاف مؤقت');
  String get resumeAyah => _p('Resume recitation', 'തുടർന്ന് കേൾക്കുക', 'استئناف التلاوة');
  String get previousAyah => _p('Previous Ayah', 'മുമ്പത്തെ ആയത്ത്', 'الآية السابقة');
  String get nextAyah => _p('Next Ayah', 'അടുത്ത ആയത്ത്', 'الآية التالية');
  String get closePlayer => _p('Close player', 'പ്ലെയർ അടയ്ക്കുക', 'إغلاق المشغل');
  String get repeatAyah => _p('Repeat Ayah', 'ആയത്ത് ആവർത്തിക്കുക', 'تكرار الآية');
  String get repeatModeNextAyah => _p(
        'Next Ayah (Continuous)',
        'അടുത്ത ആയത്ത് (തുടർച്ച)',
        'الآية التالية (مستمر)',
      );
  String get repeatModeRepeatAyah => _p(
        'Repeat Ayah',
        'ആയത്ത് ആവർത്തിക്കുക',
        'تكرار الآية',
      );
  String get repeatModeRepeatSurah => _p(
        'Repeat Surah',
        'സൂറത്ത് ആവർത്തിക്കുക',
        'تكرار السورة',
      );
  String get seekAudio => _p(
        'Seek audio position',
        'ഓഡിയോ സമയം നീക്കുക',
        'تقديم أو تأخير التلاوة',
      );
  String get audioLoadError => _p('Could not play audio. Try again.', 'ഓഡിയോ പ്ലേ ചെയ്യാനായില്ല.', 'تعذر تشغيل الصوت.');

  // Export
  String get exportTitle => _p('Export Quran (PDF & PNG)', 'ഖുർആൻ എക്സ്പോർട്ട് (PDF / PNG)', 'تصدير القرآن');
  String get exportScope => _p('What to Export', 'എന്താണ് എക്സ്പോർട്ട് ചെയ്യേണ്ടത്', 'نطاق التصدير');
  String get scopeRange => _p('Ayah Range', 'ആയത്ത് റേഞ്ച്', 'نطاق آيات');
  String get scopeSurah => _p('Full Surah', 'പൂർണ്ണ സൂറത്ത്', 'سورة كاملة');
  String get scopeJuz => _p('Full Juz', 'പൂർണ്ണ ജുസ്അ്', 'جزء كامل');
  String get selectSurah => _p('Select Surah', 'സൂറത്ത് തിരഞ്ഞെടുക്കുക', 'اختر السورة');
  String get selectJuz => _p('Select Juz', 'ജുസ്അ് തിരഞ്ഞെടുക്കുക', 'اختر الجزء');
  String get fromAyah => _p('From Ayah', 'തുടങ്ങുന്ന ആയത്ത്', 'من الآية');
  String get toAyah => _p('To Ayah', 'അവസാനിക്കുന്ന ആയത്ത്', 'إلى الآية');
  String get pageSize => _p('Page Size', 'പേജ് സൈസ്', 'حجم الصفحة');
  String get sizeAutomatic => _p('Mobile Card', 'മൊബൈൽ കാർഡ്', 'بطاقة جوال');
  String get sizeA4 => _p('A4 Print', 'എ4 പ്രിന്റ്', 'A4 للطباعة');
  String get exportFormat => _p('Format', 'ഫോർമാറ്റ്', 'الصيغة');
  String get formatPdf => _p('PDF Document', 'PDF ഡോക്യുമെന്റ്', 'ملف PDF');
  String get formatImage => _p('Image (PNG)', 'ഇമേജ് (PNG)', 'صورة PNG');
  String get includeTranslation => _p('Include Translation', 'പരിഭാഷ ഉൾപ്പെടുത്തുക', 'تضمين الترجمة');
  String get generatePreview => _p('Preview & Export', 'പ്രിവ്യൂ കാണുക', 'معاينة وتصدير');
  String get exportPreview => _p('Export Preview', 'എക്സ്പോർട്ട് പ്രിവ്യൂ', 'معاينة التصدير');
  String get preparingPages => _p('Preparing pages...', 'പേജുകൾ തയ്യാറാക്കുന്നു...', 'جاري تجهيز الصفحات...');
  String get download => _p('Download', 'ഡൗൺലോഡ്', 'تنزيل');
  String get share => _p('Share', 'ഷെയർ', 'مشاركة');
  String get copyLabel => _p('Copy', 'കോപ്പി', 'نسخ');
  String get exportSuccess => _p('Export ready and downloaded', 'വിജയകരമായി സേവ് ചെയ്തു', 'تم التصدير بنجاح');
  String get savedToGallery => _p('Saved to device gallery', 'ഗാലറിയിലേക്ക് സേവ് ചെയ്തു', 'تم الحفظ في المعرض');
  String get exportError => _p('Export failed. Please try again.', 'എക്സ്പോർട്ട് പരാജയപ്പെട്ടു. വീണ്ടും ശ്രമിക്കുക.', 'فشل التصدير. حاول مرة أخرى.');
  String get invalidAyahRange => _p('Enter a valid Ayah range', 'ശരിയായ ആയത്ത് നമ്പറുകൾ നൽകുക', 'أدخل نطاق آيات صحيح');

  // Prayer Times, Hijri & DND
  String get locationLabel => _p('Location', 'ലൊക്കേഷൻ', 'الموقع');
  String get useGps => _p('Use GPS', 'GPS ഉപയോഗിക്കുക', 'استخدام GPS');
  String get gpsFetching => _p('Fetching GPS location...', 'GPS എടുക്കുന്നു...', 'جاري تحديد الموقع...');
  String get gpsPermissionError => _p(
        'Location permission denied. Enable location access or select a city.',
        'ലൊക്കേഷൻ അനുമതി ലഭിച്ചില്ല. സിറ്റി തിരഞ്ഞെടുക്കുകയോ അനുമതി നൽകുകയോ ചെയ്യുക.',
        'تم رفض إذن الموقع. يرجى التفعيل أو اختيار المدينة.',
      );
  String get gpsServiceDisabled => _p(
        'Location service (GPS) is turned off on this device.',
        'ഫോണിൽ GPS / ലൊക്കേഷൻ ഓഫ് ആണ്.',
        'خدمة الموقع متوقفة في الجهاز.',
      );
  String get changeCity => _p('Change City', 'നഗരം മാറ്റുക', 'تغيير المدينة');
  String get cityFieldLabel => _p('City', 'നഗരം', 'المدينة');
  String get countryFieldLabel => _p('Country', 'രാജ്യം', 'الدولة');
  String get popularCities => _p('Quick Cities', 'പ്രധാന നഗരങ്ങൾ', 'مدن سريعة');
  String get applyLabel => _p('Apply', 'സെറ്റ് ചെയ്യുക', 'تطبيق');
  String get cancelLabel => _p('Cancel', 'റദ്ദാക്കുക', 'إلغاء');
  String get calculationMethod => _p('Calculation Method', 'കാൽക്കുലേഷൻ മെത്തേഡ്', 'طريقة الحساب');
  String get asrSchool => _p('Asr Juristic School', 'അസർ മദ്ഹബ്', 'مذهب العصر');
  String get schoolShafi => _p('Shafi / Standard', 'ശാഫിഈ (സാധാരണം)', 'الشافعي / الجمهور');
  String get schoolHanafi => _p('Hanafi', 'ഹനഫി', 'الحنفي');
  String get tuneMinutes => _p('Masjid Time Tune (Minutes)', 'പള്ളി സമയ ക്രമീകരണം (മിനിറ്റ്)', 'تعديل الدقائق حسب المسجد');
  String get resetTune => _p('Reset Tune', 'റീസെറ്റ്', 'إعادة ضبط');
  String get nextPrayerLabel => _p('Next Prayer', 'അടുത്ത നമസ്കാരം', 'الصلاة القادمة');
  String get remainingLabel => _p('in', 'ശേഷം', 'بعد');
  String get refreshLabel => _p('Refresh', 'അപ്ഡേറ്റ്', 'تحديث');
  String get todayLabel => _p('Today', 'ഇന്ന്', 'اليوم');
  String get offlineCachedNote => _p('Offline cached', 'ഓഫ്‌ലൈൻ ക്യാഷ്', 'محفوظ بدون إنترنت');
  String get fajrName => _p('Fajr', 'ഫജ്ർ', 'الفجر');
  String get sunriseName => _p('Sunrise', 'സൂര്യോദയം', 'الشروق');
  String get dhuhrName => _p('Dhuhr', 'ളുഹർ', 'الظهر');
  String get asrName => _p('Asr', 'അസർ', 'العصر');
  String get maghribName => _p('Maghrib', 'മഗ്‌രിബ്', 'المغرب');
  String get ishaName => _p('Isha', 'ഇശാഅ്', 'العشاء');
  String get adhanLabel => _p('Adhan', 'ബാങ്ക്', 'الأذان');
  String get iqamahLabel => _p('Iqamah', 'ഇഖാമത്ത്', 'الإقامة');
  String get alarmLabel => _p('Alarm', 'അലാറം', 'المنبه');
  String get alarmOffLabel => _p('Alarm Off', 'അലാറം ഓഫ്', 'المنبه متوقف');
  String get editScheduleLabel => _p('Edit Iqamah & Alarm', 'ഇഖാമത്തും അലാറവും ക്രമീകരിക്കുക', 'تعديل الإقامة والمنبه');
  String get prayerAlarmsTitle => _p('Prayer Alarms & Auto-Silent', 'നിസ്കാര അലാറവും ഓട്ടോ സൈലന്റും', 'منبهات الصلاة والصامت التلقائي');
  String get masterAlarmToggle => _p('Enable Prayer Alarms', 'നിസ്കാര അലാറം ഓൺ ആക്കുക', 'تفعيل منبهات الصلاة');
  String get masterAlarmDesc => _p(
        'Trigger Adhan or alert sound reliably even when phone is locked',
        'ഫോൺ ലോക്ക് ആയാലും ബാങ്കും അലാറവും കൃത്യസമയത്ത് പ്രവർത്തിക്കും',
        'تشغيل الأذان أو المنبه بدقة حتى عند قفل الهاتف',
      );
  String get prayerReminderRinging => _p('Prayer Time Reminder', 'നിസ്കാര സമയ ഓർമ്മപ്പെടുത്തൽ', 'تذكير وقت الصلاة');
  String get alarmSoundSettings => _p('Alarm Sound & Volume', 'അലാറം സൗണ്ട് ക്രമീകരണം', 'صوت المنبه ومستواه');
  String get alarmSoundTypeLabel => _p('Alarm Sound', 'അലാറം ശബ്ദം', 'نغمة المنبه');
  String get alarmVibrateLabel => _p('Vibrate with Alarm', 'അലാറത്തിനൊപ്പം വൈബ്രേഷൻ', 'الاهتزاز مع المنبه');
  String get alarmVolumeLabel => _p('Alarm Volume', 'ശബ്ദത്തിന്റെ അളവ്', 'مستوى الصوت');
  String get previewSoundLabel => _p('Test Sound', 'സൗണ്ട് കേൾക്കുക', 'تجربة الصوت');
  String get stopSoundLabel => _p('Stop', 'നിർത്തുക', 'إيقاف');
  String get iqamahGapLabel => _p('Iqamah Delay (min after Adhan)', 'ഇഖാമത്ത് സമയം (ബാങ്കിന് ശേഷം മിനിറ്റ്)', 'وقت الإقامة (دقائق بعد الأذان)');
  String get alarmRefLabel => _p('Alarm Timing', 'അലാറം എപ്പോൾ?', 'توقيت المنبه');
  String get beforeAdhanOption => _p('Before Adhan', 'ബാങ്കിന് മുമ്പ്', 'قبل الأذان');
  String get relativeToIqamahOption => _p('Before / After Iqamah', 'ഇഖാമത്തിന് മുമ്പ് / ശേഷം', 'قبل / بعد الإقامة');
  String get atIqamahTime => _p('Exactly at Iqamah', 'ഇഖാമത്ത് സമയത്ത് തന്നെ', 'عند وقت الإقامة تماماً');
  String get minutesBeforeLabel => _p('Minutes before Adhan', 'ബാങ്കിന് എത്ര മിനിറ്റ് മുമ്പ്', 'دقائق قبل الأذان');
  String get offsetFromIqamahLabel => _p('Offset from Iqamah (min)', 'ഇഖാമത്തിൽ നിന്നുള്ള വ്യത്യാസം (മിനിറ്റ്)', 'الفرق عن الإقامة (دقائق)');
  String get minutesUnitShort => _p('min', 'മിനിറ്റ്', 'د');
  String safetyBufferNote(String nextBoundary, String limitTime) => _p(
        'Clamped before $nextBoundary ($limitTime) to keep prayer windows clean.',
        'അടുത്ത സമയം ($nextBoundary - $limitTime) കവിയാത്ത രീതിയിൽ ക്രമീകരിച്ചിരിക്കുന്നു.',
        'مقيد قبل $nextBoundary ($limitTime) للحفاظ على أوقات الصلوات.',
      );
  String get dismissTodayAlarm => _p("Dismiss Today's Alarm", 'ഇന്നത്തെ അലാറം ഓഫ് ചെയ്യുക', 'إيقاف منبه اليوم');
  String get dismissedTodayLabel => _p('Off today', 'ഇന്ന് ഓഫ്', 'متوقف اليوم');
  String get dismissOnlyNote => _p(
        'Mutes today only — tomorrow’s schedule stays active automatically.',
        'ഇന്നത്തേക്ക് മാത്രം ഓഫ് ആകും — നാളെ തനിയെ പ്രവർത്തിക്കും.',
        'يتوقف لليوم فقط — ويعود تلقائياً غداً.',
      );
  String get autoSilentTitle => _p('Prayer Sound Mode', 'നിസ്കാര സമയത്തെ സൗണ്ട് മോഡ്', 'وضع الصوت وقت الصلاة');
  String get autoSilentDesc => _p(
        'Automatically applies only your chosen mode (Silent, Vibrate, Mute, or DND) during prayer and restores previous sound afterward.',
        'നിസ്കാര സമയത്ത് തിരഞ്ഞെടുത്ത മോഡ് (സൈലന്റ്, വൈബ്രേഷൻ, മ്യൂട്ട് അല്ലെങ്കിൽ DND) മാത്രം കൃത്യമായി ഓൺ ആക്കുകയും ശേഷം പഴയപടിയാക്കുകയും ചെയ്യും.',
        'يطبّق الوضع المختار فقط (صامت أو اهتزاز أو كتم أو DND) وقت الصلاة ثم يعيد الصوت السابق.',
      );
  String get autoSilentModeLabel => _p('Prayer Sound Mode', 'നിസ്കാര സമയത്തെ മോഡ്', 'وضع الصوت وقت الصلاة');
  String get autoSilentModeSilent => _p('Silent', 'സൈലന്റ്', 'صامت');
  String get autoSilentModeVibrate => _p('Vibrate', 'വൈബ്രേഷൻ', 'اهتزاز');
  String get autoSilentModeMute => _p('Mute', 'മ്യൂട്ട്', 'كتم كامل');
  String get autoSilentModeDnd => _p('DND', 'DND', 'عدم الإزعاج (DND)');
  String autoSilentModeHint(String mode) {
    switch (mode) {
      case 'vibrate':
        return _p(
          'Vibrate only — switches ringer to Vibrate without turning on DND.',
          'വൈബ്രേഷൻ മാത്രം — DND ഓൺ ആക്കാതെ ഫോൺ വൈബ്രേഷൻ മോഡിലേക്ക് മാറ്റും.',
          'اهتزاز فقط — يحوّل الرنين إلى الاهتزاز دون تفعيل عدم الإزعاج.',
        );
      case 'mute':
        return _p(
          'Mute only — silences calls, notifications, system sounds & Media (0) without turning on DND; alarms stay active.',
          'മ്യൂട്ട് മാത്രം — DND ഓൺ ആക്കാതെ കോളുകളും നോട്ടിഫിക്കേഷനുകളും മീഡിയ ശബ്ദവും (0) മ്യൂട്ട് ആക്കും; അലാറം പ്രവർത്തിക്കും.',
          'كتم فقط — يكتم المكالمات والإشعارات وصوت الوسائط (0) دون تفعيل DND مع بقاء المنبهات.',
        );
      case 'dnd':
        return _p(
          'DND only — enables Android Do Not Disturb (Alarms Only) during prayer and restores afterward.',
          'DND മാത്രം — നിസ്കാര സമയത്ത് Android DND (Alarms Only) ഓൺ ആക്കുകയും ശേഷം പഴയപടിയാക്കുകയും ചെയ്യും.',
          'عدم الإزعاج فقط — يفعّل وضع عدم الإزعاج (المنبهات فقط) وقت الصلاة ثم يعيد الوضع السابق.',
        );
      default:
        return _p(
          'Silent only — silences calls & notifications without turning on DND; alarms stay active.',
          'സൈലന്റ് മാത്രം — DND ഓൺ ആക്കാതെ കോളുകളും നോട്ടിഫിക്കേഷനുകളും മാത്രം സൈലന്റ് ആക്കും; അലാറം പ്രവർത്തിക്കും.',
          'صامت فقط — يصمت المكالمات والإشعارات دون تفعيل DND مع بقاء المنبهات.',
        );
    }
  }

  String dndActiveNowBannerForMode(String mode) {
    switch (mode) {
      case 'vibrate':
        return _p(
          'Prayer Vibrate Mode Active Now',
          'ഇപ്പോൾ നിസ്കാര വൈബ്രേഷൻ മോഡ് ഓൺ ആണ്',
          'وضع الاهتزاز للصلاة مفعّل الآن',
        );
      case 'mute':
        return _p(
          'Prayer Mute Mode Active Now',
          'ഇപ്പോൾ നിസ്കാര മ്യൂട്ട് മോഡ് ഓൺ ആണ്',
          'وضع الكتم للصلاة مفعّل الآن',
        );
      case 'dnd':
        return _p(
          'Prayer DND Mode Active Now',
          'ഇപ്പോൾ നിസ്കാര DND മോഡ് ഓൺ ആണ്',
          'وضع عدم الإزعاج للصلاة مفعّل الآن',
        );
      default:
        return _p(
          'Prayer Silent Mode Active Now',
          'ഇപ്പോൾ നിസ്കാര സൈലന്റ് മോഡ് ഓൺ ആണ്',
          'الوضع الصامت للصلاة مفعّل الآن',
        );
    }
  }

  String get autoSilentMuteMediaLabel => _p(
        'Also Mute Media Volume (0)',
        'മീഡിയ ശബ്ദവും (0) കൂടി മ്യൂട്ട് ആക്കുക',
        'كتم صوت الوسائط أيضاً (0)',
      );
  String get autoSilentMuteMediaHint => _p(
        'Mutes video, music & reels volume while active and restores afterward.',
        'നിസ്കാര സമയത്ത് വീഡിയോ/ഓഡിയോ ശബ്ദം 0 ആക്കി ശേഷം പഴയപടിയാക്കും.',
        'يكتم صوت الفيديو والوسائط أثناء الصلاة ويعيده بعدها.',
      );
  String get autoSilentMuteMediaIncludedHint => _p(
        'Always included automatically in Mute mode.',
        'മ്യൂട്ട് മോഡിൽ മീഡിയ മ്യൂട്ട് എപ്പോഴും ഉൾപ്പെടുത്തിയിട്ടുണ്ട്.',
        'مضمّن تلقائياً في وضع الكتم الكامل.',
      );
  String get autoSilentStartRefLabel => _p('Start Timing', 'എപ്പോൾ തുടങ്ങണം?', 'وقت البدء');
  String get autoSilentStartIqamah => _p('At Iqamah', 'ഇഖാമത്ത് സമയത്ത്', 'عند الإقامة');
  String get autoSilentStartAdhan => _p('At Adhan', 'ബാങ്ക് സമയത്ത്', 'عند الأذان');
  String get autoSilentDurationLabel => _p('Prayer Mode Duration', 'മോഡ് പ്രവർത്തിക്കേണ്ട സമയം', 'مدة التفعيل');
  String get autoSilentJumuahDurationLabel => _p(
        'Friday Jumu’ah Duration (Dhuhr)',
        'ജുമുഅ ദിവസത്തെ സമയം (വെള്ളി ളുഹർ)',
        'مدة صلاة الجمعة (الظهر)',
      );
  String get autoSilentJumuahSameLabel => _p('Same', 'സാധാരണ പോലെ', 'نفس المدة');
  String get autoSilentJumuahBadge => _p('Jumu’ah', 'ജുമുഅ', 'الجمعة');
  String get dndPermissionGranted => _p('Sound & DND Policy access granted', 'സൗണ്ട് / DND അനുമതി സജ്ജമാണ്', 'تم منح صلاحية التحكم بالصوت و DND');
  String get dndPermissionNeeded => _p('Allow DND Policy Access on Android', 'ഫോണിൽ DND അനുമതി നൽകുക', 'مطلوب صلاحية عدم الإزعاج');
  String get soundPolicyNeededForSilent => _p(
        'Allow Sound Policy Access (DND stays off for Silent/Mute)',
        'സൗണ്ട് പോളിസി അനുമതി നൽകുക (Silent/Mute-ൽ DND ഓണാകില്ല)',
        'امنح صلاحية الصوت (لن يُفعّل DND في الصامت/الكتم)',
      );
  String get vibrateNoPermissionNote => _p(
        'Vibrate mode works directly without DND Policy permission.',
        'വൈബ്രേഷൻ മോഡിന് DND അനുമതി ആവശ്യമില്ല — നേരിട്ട് പ്രവർത്തിക്കും.',
        'وضع الاهتزاز يعمل مباشرة دون الحاجة لصلاحية DND.',
      );
  String get exactAlarmNeeded => _p('Allow Exact Alarms on Android', 'കൃത്യ സമയ അലാറത്തിന് അനുമതി നൽകുക', 'مطلوب صلاحية المنبه الدقيق');
  String get grantDndPermissionBtn => _p('Allow Access', 'അനുമതി നൽകുക', 'منح الصلاحية');
  String get grantExactAlarmBtn => _p('Allow Exact Alarms', 'അനുമതി നൽകുക', 'تفعيل الدقة');
  String get restoreSoundNowBtn => _p('Restore Sound Now', 'സൗണ്ട് പഴയപടിയാക്കുക', 'إعادة الصوت الآن');
  String get dndActiveNowBanner => _p('Prayer Sound Mode Active Right Now', 'ഇപ്പോൾ പ്രെയർ സൗണ്ട് മോഡ് ഓൺ ആണ്', 'وضع صوت الصلاة مفعّل الآن');
  String get dndActiveBanner => dndActiveNowBanner;
  String get autoSilentWebNote => _p(
        'Prayer Sound Mode preferences sync automatically to Android APK native audio & alarm engine.',
        'ഈ സെറ്റിംഗ്സ് തനിയെ സേവ് ആകുകയും ആൻഡ്രോയിഡ് APK എഞ്ചിനിലേക്ക് സിങ്ക് ചെയ്യുകയും ചെയ്യുന്നു.',
        'تُحفظ الإعدادات تلقائياً وتُزامن مع محرك الصوت في تطبيق أندرويد.',
      );
  String get autoSilentPrayersLabel => _p('Prayers for Sound Mode', 'പ്രവർത്തിക്കേണ്ട നമസ്കാരങ്ങൾ', 'الصلوات المفعّلة');
  String get hijriCalendarTitle => _p('Hijri Calendar', 'ഹിജ്രി കലണ്ടർ', 'التقويم الهجري');
  String get hijriAdjustment => _p('Moon Adjustment (-1 / 0 / +1)', 'മാസപ്പിറവി മാറ്റം (-1 / 0 / +1)', 'تعديل الهلال');
  String get dayMinusOne => _p('-1 Day', '-1 ദിവസം', '-1 يوم');
  String get dayZero => _p('Default (0)', 'സാധാരണ (0)', 'افتراضي (0)');
  String get dayPlusOne => _p('+1 Day', '+1 ദിവസം', '+1 يوم');

  // Home Widget Promo Card
  String get homeWidgetTitle => _p('Android Home Screen Widget', 'ഹോം സ്ക്രീൻ വിജറ്റ്', 'أداة الشاشة الرئيسية');
  String get homeWidgetDesc => _p(
        'Add Ibadia Prayer Times & Hijri Date directly to your Android home screen.',
        'നിസ്കാര സമയവും ഹിജ്‌രി തീയതിയും ഫോണിന്റെ ഹോം സ്ക്രീനിൽ ചേർക്കാം.',
        'أضف أوقات الصلاة والتاريخ الهجري إلى شاشة هاتفك الرئيسية.',
      );

  // Adhkar & Tasbih
  String get dhikrTabLabel => _p('Dhikrs', 'ദിക്റുകൾ', 'الأذكار');
  String get duaTabLabel => _p('Duas', 'ദുആകൾ', 'الأدعية');
  String get quranAdhkarTab => _p('From Quran', 'ഖുർആനിൽ വന്നവ', 'من القرآن الكريم');
  String get hadithAdhkarTab => _p('From Hadith', 'ഹദീസിൽ വന്നവ', 'من السنة النبوية');
  String get morningAdhkar => _p('Morning', 'രാവിലെ', 'الصباح');
  String get eveningAdhkar => _p('Evening', 'വൈകിട്ട്', 'المساء');
  String get afterSalahAdhkar => _p('After Salah', 'നിസ്കാര ശേഷം', 'بعد الصلاة');
  String get insideSalahCategory => _p('Inside Salah', 'നിസ്കാരത്തിനുള്ളിൽ', 'داخل الصلاة');
  String get adhanIqamahCategory => _p('Adhan & Iqamah', 'ബാങ്കും ഇഖാമത്തും', 'الأذان والإقامة');
  String get dailyDuasCategory => _p('Daily Duas', 'നിത്യ ദുആകൾ', 'أدعية يومية');
  String get generalDailyDuasCategory => _p('General & Daily', 'പൊതുവായ / ദൈനംദിന ദുആകൾ', 'أدعية عامة ويومية');
  String get afterFivePrayersDuaCategory => _p('After 5 Prayers', 'അഞ്ച് നേരത്തെ നിസ്കാര ശേഷം', 'دعاء بعد الصلوات الخمس');
  String get afterAdhanDuaCategory => _p('After Adhan', 'ബാങ്കിന് ശേഷം', 'دعاء بعد الأذان');
  String get afterWuduDuaCategory => _p('Wudu & After Wudu', 'വുളൂഅ് & ശേഷം', 'دعاء الوضوء وبعده');
  String get tarawihDuasCategory => _p('Tarawih Duas', 'തറാവീഹ് ദുആകൾ', 'أدعية التراويح');
  String get sunnahPrayerDuasCategory => _p('Sunnah Prayer Duas', 'മറ്റു സുന്നത്ത് നിസ്കാര ദുആകൾ', 'أدعية النوافل');
  String get comingSoonLabel => _p('Coming Soon', 'ഉടൻ വരുന്നു', 'قريباً');
  String get comingSoonUpdatingDesc => _p(
        'Verified Duas for this section are currently being compiled and will be added in an upcoming update.',
        'ഈ വിഭാഗത്തിലെ ആധികാരികമായ ദുആകൾ ഉടൻ അപ്ഡേറ്റ് ചെയ്യുന്നതാണ്.',
        'يتم حالياً إعداد وتوثيق الأدعية الخاصة بهذا القسم وستُضاف قريباً.',
      );
  String get allAdhkarLabel => _p('All', 'എല്ലാം', 'الكل');
  String get favoritesOnlyLabel => _p('Favorites', 'പ്രിയപ്പെട്ടവ', 'المفضلة');
  String get resetTodayProgress => _p('Reset Progress', 'റീസെറ്റ്', 'إعادة التصفير');
  String get completedLabel => _p('Completed', 'പൂർത്തിയായി', 'مكتمل');
  String get showMeaningLabel => _p('Show Meaning', 'അർത്ഥം കാണിക്കുക', 'عرض المعنى');
  String get hideMeaningLabel => _p('Hide Meaning', 'അർത്ഥം മറയ്ക്കുക', 'إخفاء المعنى');
  String get hisnulMuslimNote => _p(
        'Offline Hisnul Muslim & Prophetic Adhkar',
        'ഓഫ്‌ലൈൻ ഹിസ്നുൽ മുസ്‌ലിം ദിക്റുകളും ദുആകളും',
        'حصن المسلم وأذكار يومية بدون إنترنت',
      );
  String get tasbihTitle => _p('Digital Tasbih Counter', 'തസ്ബീഹ് കൗണ്ടർ', 'المسبحة الرقمية');
  String get tapToCount => _p('Tap circle to count', 'എണ്ണാൻ ടാപ്പ് ചെയ്യുക', 'اضغط للعد');
  String get tapAnywhereLabel => _p('Tap Anywhere Zone', 'എവിടെയും ടാപ്പ് മോഡ്', 'منطقة الضغط الواسعة');
  String get tapAnywhereHint => _p(
        'Tap anywhere on the counter screen without looking',
        'സ്ക്രീനിൽ നോക്കാതെ എവിടെയും ടാപ്പ് ചെയ്ത് എണ്ണാം',
        'اضغط في أي مكان على الشاشة للعد',
      );
  String get targetLabel => _p('Target', 'ലക്ഷ്യം', 'الهدف');
  String get unlimitedLabel => _p('Free', 'അൺലിമിറ്റഡ്', 'مفتوح');
  String get todayTotalLabel => _p('Today', 'ഇന്ന്', 'اليوم');
  String get lifetimeTotalLabel => _p('Total', 'ആകെ', 'الإجمالي');
  String get addCustomDhikr => _p('Add Custom Dhikr', 'പുതിയ ദിക്ർ ചേർക്കുക', 'إضافة ذكر مخصص');
  String get selectDhikrLabel => _p('Select Dhikr', 'ദിക്ർ തിരഞ്ഞെടുക്കുക', 'اختر الذكر');
  String get customDhikrName => _p(
        'Dhikr / Text (Any Language)',
        'ദിക്ർ / വാചകം (ഏത് ഭാഷയിലും)',
        'الذكر (بأي لغة)',
      );
  String get customDhikrTargetLabel => _p(
        'Count (0 = Unlimited)',
        'എണ്ണം (0 = അൺലിമിറ്റഡ്)',
        'العدد (0 = مفتوح)',
      );
  String get deleteCustomLabel => _p('Delete', 'ഒഴിവാക്കുക', 'حذف');
  String get vibrateOnTapLabel => _p('Haptic Vibration', 'വൈബ്രേഷൻ', 'الاهتزاز');
  String get resetCycleLabel => _p('Reset Cycle', 'റീസെറ്റ്', 'تصفير');

  // Kahf & PWA/Updater
  String get kahfReminderTitle => _p('Surah Al-Kahf Weekly Reminder', 'സൂറത്തുൽ കഹ്ഫ് ഓർമ്മപ്പെടുത്തൽ', 'تذكير سورة الكهف');
  String get kahfReminderDesc => _p(
        'Weekly Thursday night & Friday morning gentle reminder to read Surah Al-Kahf.',
        'വ്യാഴാഴ്ച രാത്രിയും വെള്ളിയാഴ്ച രാവിലെയും സൂറത്തുൽ കഹ്ഫ് ഓർമ്മപ്പെടുത്തൽ.',
        'تذكير أسبوعي لقراءة سورة الكهف ليلة وصباح الجمعة.',
      );
  String get kahfThuLabel => _p('Thursday Evening', 'വ്യാഴാഴ്ച രാത്രി', 'مساء الخميس');
  String get kahfFriLabel => _p('Friday Morning', 'വെള്ളിയാഴ്ച രാവിലെ', 'صباح الجمعة');
  String get kahfBannerTitle => _p("Jumu'ah — Surah Al-Kahf", 'ജുമുഅ — സൂറത്തുൽ കഹ്ഫ്', 'تذكير الجمعة — سورة الكهف');
  String get kahfBannerDesc => _p(
        'Illuminate the space between two Fridays by reciting Surah Al-Kahf.',
        'രണ്ട് ജുമുഅകൾക്കിടയിൽ പ്രകാശം ലഭിക്കാൻ സൂറത്തുൽ കഹ്ഫ് പാരായണം ചെയ്യുക.',
        'اقرأ سورة الكهف ليضيء لك ما بين الجمعتين.',
      );
  String get kahfOpenSurahBtn => _p('Read Surah Al-Kahf', 'സൂറത്തുൽ കഹ്ഫ് ഓതുക', 'اقرأ سورة الكهف');
  String get testKahfReminder => _p('Test Reminder', 'ടെസ്റ്റ് നോട്ടിഫിക്കേഷൻ', 'تجربة التذكير');
  String get kahfTestWebFeedback => _p(
        'Surah Al-Kahf reminder preview is active.',
        'സൂറത്തുൽ കഹ്ഫ് ഓർമ്മപ്പെടുത്തൽ സജ്ജമാണ്.',
        'تذكير سورة الكهف جاهز.',
      );
  String get kahfNotifTitle => _p('Ibadia • Surah Al-Kahf', 'ഇബാദിയ • സൂറത്തുൽ കഹ്ഫ്', 'عبادية • سورة الكهف');
  String get kahfNotifBody => _p(
        "It's blessed Jumu'ah time — take a few minutes to recite Surah Al-Kahf.",
        'അനുഗ്രഹീതമായ ജുമുഅ സമയമാണ് — സൂറത്തുൽ കഹ്ഫ് പാരായണം ചെയ്യുക.',
        'وقت الجمعة المبارك — اقرأ سورة الكهف.',
      );

  // PWA & Android Update Dialog
  String get installApp => _p('Install Ibadia App', 'ഇബാദിയ ഇൻസ്റ്റാൾ ചെയ്യുക', 'تثبيت تطبيق عبادية');
  String get downloadAndroidApk => _p('Download Android APK', 'ആൻഡ്രോയിഡ് APK ഡൗൺലോഡ്', 'تحميل تطبيق أندرويد');
  String get checkForUpdates => _p('Check for App Updates', 'പുതിയ അപ്ഡേറ്റ് പരിശോധിക്കുക', 'التحقق من التحديثات');
  String get shareApp => _p('Share App', 'ആപ്പ് ഷെയർ ചെയ്യുക', 'مشاركة التطبيق');
  String get shareAppCopied => _p('App link copied to clipboard', 'ആപ്പ് ലിങ്ക് കോപ്പി ചെയ്തു', 'تم نسخ رابط التطبيق');
  String get offlineBanner => _p(
        'Offline Mode — Cached Surahs & Adhkar remain available',
        'ഓഫ്‌ലൈൻ മോഡ് — സേവ് ചെയ്തവ ഇപ്പോഴും ലഭ്യമാണ്',
        'وضع عدم الاتصال — المحتوى المحفوظ متاح',
      );
  String get updateAvailableTitle => _p('App Update Available', 'പുതിയ അപ്ഡേറ്റ് ലഭ്യമാണ്', 'يتوفر تحديث جديد');
  String updateAvailableDesc(String version, int build) => _p(
        'Ibadia v$version (Build #$build) is ready with improvements and fixes.',
        'ഇബാദിയ പതിപ്പ് $version (#$build) അപ്ഡേറ്റ് ഇപ്പോൾ ഡൗൺലോഡ് ചെയ്യാം.',
        'يتوفر تحديث عبادية v$version (البناء #$build).',
      );
  String get updateNow => _p('Update Now', 'അപ്ഡേറ്റ് ചെയ്യുക', 'تحديث الآن');
  String get updateLater => _p('Later', 'പിന്നീട്', 'لاحقاً');
  String get updateAvailableBadge => _p('Update Ready', 'പുതിയ അപ്ഡേറ്റ്', 'تحديث');
  String get checkingUpdates => _p('Checking for updates...', 'അപ്ഡേറ്റ് പരിശോധിക്കുന്നു...', 'جاري التحقق...');
  String get upToDateMessage => _p('You are using the latest Ibadia version.', 'ഏറ്റവും പുതിയ പതിപ്പാണ് ഉപയോഗിക്കുന്നത്.', 'أنت تستخدم أحدث إصدار من عبادية.');
  String get updateCheckUnavailable => _p(
        'Unable to reach update server right now.',
        'അപ്ഡേറ്റ് പരിശോധിക്കാനായില്ല. ഇന്റർനെറ്റ് പരിശോധിക്കുക.',
        'تعذر الوصول لخادم التحديثات.',
      );
  String get downloadingUpdate => _p('Downloading update...', 'ഡൗൺലോഡ് ചെയ്യുന്നു...', 'جاري التنزيل...');
  String get installingUpdate => _p('Opening installer...', 'ഇൻസ്റ്റാളർ തുറക്കുന്നു...', 'جاري فتح المثبّت...');
  String get downloadFailedMessage => _p(
        'Could not download the update APK. Try again or download via browser.',
        'അപ്ഡേറ്റ് ഫയൽ ഡൗൺലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുകയോ ബ്രൗസർ വഴി ഡൗൺലോഡ് ചെയ്യുകയോ ചെയ്യുക.',
        'تعذر تنزيل ملف التحديث. حاول مجدداً أو نزّله عبر المتصفح.',
      );
  String get installFailedMessage => _p(
        'Could not open the Android installer. You can retry or download via browser.',
        'ആൻഡ്രോയിഡ് ഇൻസ്റ്റാളർ തുറക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുകയോ ബ്രൗസർ വഴി ഡൗൺലോഡ് ചെയ്യുകയോ ചെയ്യുക.',
        'تعذر فتح مثبّت أندرويد. يمكنك إعادة المحاولة أو التنزيل عبر المتصفح.',
      );
  String get allowInstallPermissionTitle => _p('Allow App Installation', 'ഇൻസ്റ്റാൾ അനുമതി നൽകുക', 'السماح بتثبيت التطبيقات');
  String get allowInstallPermissionDesc => _p(
        'Allow Ibadia to install APK updates from unknown sources in Android Settings.',
        'അപ്ഡേറ്റ് ഇൻസ്റ്റാൾ ചെയ്യാൻ ആൻഡ്രോയിഡ് സെറ്റിംഗ്സിൽ അനുമതി നൽകുക.',
        'اسمح لتطبيق عبادية بتثبيت التحديثات من إعدادات أندرويد.',
      );
  String get installDownloadedApk => _p('Install Update Now', 'ഇൻസ്റ്റാൾ ചെയ്യുക', 'تثبيت الآن');
  String get downloadInBrowser => _p('Download via Browser', 'ബ്രൗസർ വഴി ഡൗൺലോഡ്', 'تنزيل عبر المتصفح');
  String get installOnIosTitle => _p('Install on iPhone / iPad', 'ഐഫോൺ / ഐപാഡിൽ ഇൻസ്റ്റാൾ ചെയ്യുക', 'التثبيت على iOS');
  String get installOnIosSteps => _p(
        'Tap the Share icon at the bottom of Safari, then select "Add to Home Screen".',
        'സഫാരി ബ്രൗസറിന്റെ താഴെയുള്ള ഷെയർ ബട്ടണിൽ അമർത്തി "ഹോം സ്ക്രീനിലേക്ക് ചേർക്കുക" തിരഞ്ഞെടുക്കുക.',
        'اضغط على زر المشاركة في Safari ثم اختر "إضافة إلى الشاشة الرئيسية".',
      );
  String get apkSetupTitle => _p('Android APK Download', 'ആൻഡ്രോയിഡ് APK ഡൗൺലോഡ്', 'تحميل ملف APK');
  String get apkSetupDesc => _p(
        'Download Ibadia APK directly for native Prayer Alarms & Auto-Silent DND.',
        'നിസ്കാര അലാറവും ഓട്ടോ-സൈലന്റും ലഭിക്കാൻ ഇബാദിയ APK ഡൗൺലോഡ് ചെയ്യുക.',
        'حمّل تطبيق عبادية APK للحصول على منبهات الصلاة والصامت التلقائي.',
      );
  String get appAndUpdatesTitle => _p('App & Updates', 'ആപ്പും അപ്ഡേറ്റുകളും', 'التطبيق والتحديثات');
  String get apkDownloadStarted => _p(
        'Starting Ibadia.apk download...',
        'ഇബാദിയ APK ഡൗൺലോഡ് തുടങ്ങുന്നു...',
        'بدأ تنزيل Ibadia.apk...',
      );
  String get copyApkLink => _p('Copy APK Link', 'APK ലിങ്ക് കോപ്പി ചെയ്യുക', 'نسخ رابط APK');
  String get apkLinkCopied => _p('APK download link copied', 'APK ലിങ്ക് കോപ്പി ചെയ്തു', 'تم نسخ رابط APK');
  String get browserInstallTitle => _p('Install Ibadia App', 'ഇബാദിയ ആപ്പ് ഇൻസ്റ്റാൾ ചെയ്യുക', 'تثبيت تطبيق عبادية');
  String get browserInstallSteps => _p(
        'Open your browser menu (⋮ or Share) and select "Install App" or "Add to Home Screen".',
        'ബ്രൗസർ മെനു (⋮) തുറന്ന് "ആപ്പ് ഇൻസ്റ്റാൾ ചെയ്യുക" അല്ലെങ്കിൽ "ഹോം സ്ക്രീനിലേക്ക് ചേർക്കുക" തിരഞ്ഞെടുക്കുക.',
        'افتح قائمة المتصفح واختر "تثبيت التطبيق" أو "إضافة إلى الشاشة الرئيسية".',
      );

  String prayerName(String key) {
    switch (key) {
      case 'fajr':
        return fajrName;
      case 'sunrise':
        return sunriseName;
      case 'dhuhr':
        return dhuhrName;
      case 'asr':
        return asrName;
      case 'maghrib':
        return maghribName;
      default:
        return ishaName;
    }
  }

  String revelationLabel(String raw) {
    final l = raw.toLowerCase();
    if (l.contains('mecc') || l.contains('makk')) {
      return _p('Meccan', 'മക്കി', 'مكية');
    }
    return _p('Medinan', 'മദനി', 'مدنية');
  }

  // Ibadah & Salah Complete Guide (Shafi'i Fiqh)
  String get ibadahGuideTitle => _p(
        'Ibadah & Salah Guide',
        'ഇബാദത്ത് & നിസ്കാര ഗൈഡ്',
        'دليل الصلاة والعبادات',
      );
  String get ibadahFiqhSubtitle => _p(
        'Shafi\'i Fiqh · Offline + Audio',
        'ശാഫിഈ മദ്ഹബ് · ഓഫ്‌ലൈൻ + ഓഡിയോ',
        'الفقه الشافعي · بدون إنترنت',
      );
  String get niyyahTabLabel => _p('Niyyah', 'നിയ്യത്ത്', 'النية');
  String get salahGuideTabLabel => _p('Salah', 'നിസ്കാരം', 'الصلاة');
  String get rawatibTabLabel => _p('Sunnah & Surahs', 'സുന്നത്ത് & സൂറത്തുകൾ', 'الرواتب والسور');
  String get mayyithTabLabel => _p('Mayyith', 'മയ്യിത്ത്', 'الجنازة');
  String get salahHubSubtitle => _p(
        'Select a prayer guide section',
        'നിസ്കാരവുമായി ബന്ധപ്പെട്ട വിഭാഗം തിരഞ്ഞെടുക്കുക',
        'اختر قسم دليل الصلاة',
      );
  String get salahHubCardTitle => _p(
        'Shart, Arkan & Steps',
        'ശർത്ത്, അർക്കാൻ & ക്രമം',
        'الشروط والأركان والصفة',
      );
  String get salahNiyyahDesc => _p(
        'Fard & Sunnah prayer intentions',
        'ഫർള് & സുന്നത്ത് നിസ്കാര നിയ്യത്തുകൾ',
        'نيات الفرائض والنوافل',
      );
  String get salahStepsDesc => _p(
        '7 Conditions, 14 Pillars & Step-by-Step',
        '7 ശർത്വുകൾ, 14 ഫർളുകൾ & പൂർണ്ണ ക്രമം',
        'الشروط والأركان وصفة الصلاة',
      );
  String get salahRawatibDesc => _p(
        'Sunnah Rawatib & recommended Surahs',
        'റവാതിബ് നിസ്കാരങ്ങളും ഉത്തമ സൂറത്തുകളും',
        'السنن الرواتب والسور المستحبة',
      );
  String get salahMayyithDesc => _p(
        'Ghusl, Kafan, 4 Takbirs & Talqeen',
        'മയ്യിത്ത് പരിപാലനം, നിസ്കാരം & തൽഖീൻ',
        'الغسل والتكفين وصلاة الجنازة',
      );

  String get fardPrayersSection => _p('Fard Prayers (5 Daily)', 'ഫർള് നിസ്കാരങ്ങൾ (5 നേരം)', 'الصلوات المفروضة');
  String get sunnahPrayersSection => _p('Major Sunnah Prayers', 'പ്രധാന സുന്നത്ത് നിസ്കാരങ്ങൾ', 'صلوات النوافل');
  String get otherNiyyahsBadgeLabel => _p('Wudu, Fasting & Others', 'വുളൂഅ്, നോമ്പ് & മറ്റുള്ളവ', 'الوضوء والصيام وغيرها');
  String get roleMunfarid => _p('Individual', 'ഒറ്റയ്ക്ക്', 'منفرداً');
  String get roleImam => _p('Imam', 'ഇമാം', 'إماماً');
  String get roleMamoom => _p('Ma\'moom', 'മഅ്മൂം', 'مأموماً');

  String get shartChecklistTitle => _p(
        'Conditions Before Salah (Shart)',
        'നിസ്കാരത്തിന്റെ ശർത്വുകൾ (നിബന്ധനകൾ)',
        'شروط صحة الصلاة',
      );
  String get arkanSectionTitle => _p(
        '14 Pillars of Salah (Fard / Arkan)',
        'നിസ്കാരത്തിലെ 14 ഫർളുകൾ (അർക്കാൻ)',
        'أركان الصلاة الأربعة عشر',
      );
  String get stepByStepSalahTitle => _p(
        'Step-by-Step Salah Order (Takbir to Salam)',
        'നിസ്കാരത്തിന്റെ പൂർണ്ണ ക്രമം (തക്ബീർ മുതൽ സലാം വരെ)',
        'صفة الصلاة خطوة بخطوة',
      );
  String get resetChecklistLabel => _p('Reset', 'റീസെറ്റ്', 'إعادة ضبط');
  String get filterAll => _p('All', 'എല്ലാം', 'الكل');
  String get fardBadgeLabel => _p('Fard Pillar', 'ഫർള്', 'ركن / فرض');
  String get sunnahBadgeLabel => _p('Sunnah', 'സുന്നത്ത്', 'سنة');
  String get qawliBadgeLabel => _p('Qawli · വാചികം', 'വാചികം (ഖൗലി)', 'قولي');
  String get filiBadgeLabel => _p('Fi\'li · കർമ്മം', 'കർമ്മം (ഫെഅ്‌ലി)', 'فعلي');
  String get qalbiBadgeLabel => _p('Qalbi · ഹൃദയം', 'ഹൃദയം (ഖൽബി)', 'قلبي');
  String get qawliSunnahRecitationsTitle => _p(
        'Qawli Sunnahs (Verbal Recitations)',
        'പ്രധാന വാചിക സുന്നത്തുകൾ (ഖൗലിയായ സുന്നത്തുകൾ)',
        'السنن القولية في الصلاة',
      );
  String get qawliSunnahRecitationsNote => _p(
        'Key verbal Sunnahs in Salah (distinct from the 14 Fard pillars). Tap to expand inline.',
        'നിസ്കാരത്തിലെ പ്രധാന വാചിക സുന്നത്തുകൾ (ഇവ 14 ഫർളുകളിൽ പെട്ടതല്ല). വായിക്കാൻ ടാപ്പ് ചെയ്യുക.',
        'هذه أذكار وأدعية مسنونة في الصلاة وليست من الأركان الأربعة عشر.',
      );
  String get tapToExpandRecitation => _p(
        'Tap to read recitation',
        'ഓതേണ്ടത് കാണാൻ ടാപ്പ് ചെയ്യുക',
        'اضغط لعرض الذكر',
      );
  String get openInStepOrderBtn => _p(
        'Open in Step Order',
        'നിസ്കാര ക്രമത്തിൽ കാണുക',
        'فتح في ترتيب الصلاة',
      );
  String shartCountSummary(int count) => _p(
        '$count Conditions · Mandatory',
        '$count ശർത്വുകൾ · നിർബന്ധം',
        '$count شروط واجبة',
      );
  String get muakkadahBadgeLabel => _p('Mu\'akkadah', 'മുഅക്കദ', 'مؤكدة');
  String get ghairMuakkadahBadgeLabel => _p('Ghair Mu\'akkadah', 'ഗൈർ മുഅക്കദ', 'غير مؤكدة');

  String get rawatibScheduleTitle => _p(
        'Rawatib Sunnah Schedule',
        'റവാതിബ് സുന്നത്ത് നിസ്കാരങ്ങൾ',
        'السنن الرواتب',
      );
  String get beforePrayerLabel => _p('Before Fard', 'മുമ്പ്', 'قبلية');
  String get afterPrayerLabel => _p('After Fard', 'ശേഷം', 'بعدية');
  String get recommendedSurahsTitle => _p(
        'Recommended Surahs in Salah',
        'നിസ്കാരങ്ങളിൽ ഓതാൻ ഉത്തമമായ സൂറത്തുകൾ',
        'السور المستحبة في الصلاة',
      );
  String get openInQuranReader => _p('Read in Quran', 'ഖുർആനിൽ വായിക്കുക', 'قراءة في المصحف');

  String get mayyithPrepTitle => _p(
        'Preparation, Ghusl & Kafan',
        'തയ്യാറെടുപ്പ്, കുളിപ്പിക്കൽ & കഫൻ',
        'التجهيز والغسل والتكفين',
      );
  String get mayyithNiyyahTitle => _p(
        'Janazah Prayer Niyyah',
        'മയ്യിത്ത് നിസ്കാര നിയ്യത്ത്',
        'نيات صلاة الجنازة',
      );
  String get mayyithTakbirsTitle => _p(
        '4 Takbirs Order & Duas',
        '4 തക്ബീറുകളുടെ ക്രമവും ദുആകളും',
        'التكبيرات الأربع والأدعية',
      );
  String get mayyithBurialTitle => _p(
        'Burial (Dafn) & Talqeen Duas',
        'ഖബറടക്കം & തൽഖീൻ ദുആകൾ',
        'الدفن والدعاء عند القبر',
      );

  String get transliterationLabel => _p('Transliteration', 'ഉച്ചാരണം (മലയാളം)', 'النطق');
  String get meaningLabel => _p('Meaning', 'അർത്ഥം', 'المعنى');
  String get copiedTextNotice => _p('Copied to clipboard', 'കോപ്പി ചെയ്തു', 'تم النسخ');
  String get audioNotFoundMessage => _p(
        'Audio file not found yet. Add the audio file under assets/audio/ibadah/ to enable playback.',
        'ഓഡിയോ ഫയൽ ഇതുവരെ ചേർത്തിട്ടില്ല. ആപ്പ് ഓഡിയോ ഫോൾഡറിൽ ഫയൽ ചേർക്കുക.',
        'ملف الصوت غير موجود بعد. أضف ملف الصوت في المجلد المخصص.',
      );

  // Ibadah Settings & Summary Navigation
  String get ibadahSettingsTitle => _p(
        'Ibadah Display Settings',
        'ഇബാദത്ത് ഡിസ്പ്ലേ സെറ്റിംഗ്സ്',
        'إعدادات عرض العبادات',
      );
  String get ibadahSettingsDesc => _p(
        'Headings & Arabic appear by default. Turn on study aids below whenever needed.',
        'തലക്കെട്ടും അറബിക്കും എപ്പോഴും കാണാം. ആവശ്യാനുസരണം മറ്റ് വിവരങ്ങൾ ഓൺ ആക്കാം.',
        'تظهر العناوين والنص العربي افتراضياً. فعّل المساعدات أدناه عند الحاجة.',
      );
  String get malayalamHeadingsSetting => _p(
        'Malayalam Headings Always',
        'തലക്കെട്ടുകളും ശർത്വുകളും അർക്കാനും മലയാളത്തിൽ',
        'إظهار العناوين بالمالايالامية دائماً',
      );
  String get malayalamHeadingsDesc => _p(
        'Keep section titles, Shart & 14 Arkan in Malayalam even when app language is English',
        'ആപ്പ് ഭാഷ ഇംഗ്ലീഷ് ആണെങ്കിലും ശർത്വുകളും 14 അർക്കാനും മലയാളത്തിൽ നിലനിർത്തും',
        'إبقاء العناوين والشروط والأركان بالمالايالامية حتى مع اللغة الإنجليزية',
      );
  String get showTransliterationSetting => _p(
        'Show Malayalam Transliteration',
        'മലയാളം ഉച്ചാരണം കാണിക്കുക',
        'إظهار النطق بالمالايالامية',
      );
  String get showMeaningSetting => _p(
        'Show Meaning',
        'അർത്ഥം കാണിക്കുക',
        'إظهار المعنى',
      );
  String get showNotesSetting => _p(
        'Show Fiqh Notes',
        'ഫിഖ്ഹ് കുറിപ്പുകൾ കാണിക്കുക',
        'إظهار الملاحظات الفقهية',
      );
  String get showAudioSetting => _p(
        'Show Offline Audio Player',
        'ഓഫ്‌ലൈൻ ഓഡിയോ പ്ലെയർ കാണിക്കുക',
        'إظهار مشغل الصوت',
      );
  String get summaryTableTitle => _p(
        'Overview & Counts (Tap row to jump)',
        'ചുരുക്കവിവരണം & എണ്ണം (കാണാൻ ടാപ്പ് ചെയ്യുക)',
        'ملخص الأقسام والعدد (اضغط للانتقال)',
      );
  String get orderedChainTitle => _p(
        'Step Sequence Chain',
        'ക്രമീകൃത ശൃംഖല (ഓർഡർ)',
        'تسلسل الخطوات',
      );
  String get ibadahDisplayTip => _p(
        'Tip: Tap ⚙ at top-right to show Transliteration, Meaning, Notes or Audio.',
        'ടിപ്പ്: ഉച്ചാരണം, അർത്ഥം, കുറിപ്പുകൾ, ഓഡിയോ എന്നിവയ്ക്ക് മുകളിലെ ⚙ അമർത്തുക.',
        'ملاحظة: اضغط ⚙ في الأعلى لإظهار النطق أو المعنى أو الصوت.',
      );

  // TV / Classroom Mode (Teachers & Screen Share)
  String get tvModeTitle => _p(
        'TV / Classroom Mode',
        'ടിവി / ക്ലാസ്സ്റൂം മോഡ്',
        'وضع التلفاز والفصل الدراسي',
      );
  String get tvModeShort => _p('TV Mode', 'ടിവി മോഡ്', 'وضع التلفاز');
  String get tvModeDesc => _p(
        'Auto-switch to 16:9 landscape with large text for classroom TV projection',
        'ക്ലാസ്സിലെ ടിവിയിൽ വ്യക്തമായി കാണാൻ ഓട്ടോ ലാൻഡ്സ്കേപ്പും വലിയ ഫോണ്ടും സജീവമാക്കുക',
        'التبديل التلقائي للوضع الأفقي 16:9 مع تكبير الخطوط للعرض على التلفاز',
      );
  String get tvModeEnabledNotice => _p(
        'TV Mode ON — Landscape & large display active',
        'ടിവി മോഡ് ഓൺ — ലാൻഡ്സ്കേപ്പും വലിയ അക്ഷരങ്ങളും സജീവമാണ്',
        'تم تفعيل وضع التلفاز — الوضع الأفقي وتكبير الخط',
      );
  String get tvModeOffNotice => _p(
        'TV Mode turned off',
        'ടിവി മോഡ് ഓഫ് ആക്കി',
        'تم إيقاف وضع التلفاز',
      );
  String get tvModeExitLabel => _p('Exit TV', 'ടിവി നിർത്തുക', 'إنهاء التلفاز');
  String get tvTextScaleLabel => _p(
        'Card / Text Scale',
        'കാർഡ് & ടെക്സ്റ്റ് വലിപ്പം',
        'حجم النصوص والبطاقات',
      );
  String get tvLandscapeBadge => _p('TV 16:9', 'TV 16:9', 'تلفاز 16:9');
  String get tvArabicShort => _p('Arabic', 'അറബിക്', 'عربي');
  String get tvTextShort => _p('Text', 'ടെക്സ്റ്റ്', 'النص');
  String get tvPenTooltip => _p('Pen & Highlighter', 'പെന്നും ഹൈലൈറ്ററും', 'القلم والتمييز');
  String get highlighterLabel => _p('Highlighter', 'ഹൈലൈറ്റർ', 'تمييز');
  String get penLabel => _p('Pen', 'പെൻ', 'قلم');
  String get eraserLabel => _p('Eraser', 'ഇറേസർ', 'ممحاة');
  String get drawModeLabel => _p('Draw', 'വരയ്ക്കുക', 'رسم');
  String get scrollModeLabel => _p('Scroll', 'സ്ക്രോൾ', 'تمرير');
  String get undoLabel => _p('Undo', 'തിരികെ', 'تراجع');
  String get redoLabel => _p('Redo', 'വീണ്ടും', 'إعادة');
  String get clearLabel => _p('Clear', 'മായ്ക്കുക', 'مسح');

  // Classroom Whiteboard
  String get actionWhiteboard => _p('Whiteboard', 'വൈറ്റ്‌ബോർഡ്', 'السبورة البيضاء');
  String get whiteboardSubtitle => _p('Draw & Convert Script', 'എഴുത്തും ബോർഡും', 'الكتابة والرسم');
  String get whiteboardTitle => _p('Classroom Whiteboard', 'ക്ലാസ്സ്റൂം വൈറ്റ്‌ബോർഡ്', 'السبورة التعليمية');
  String get whiteboardModeHandwrite => _p('Handwrite → Text', 'കൈയെഴുത്ത് → അക്ഷരം', 'خط اليد ← نص');
  String get whiteboardModeDraw => _p('Freehand Draw', 'ഫ്രീഹാൻഡ് വര', 'رسم حر');
  String get whiteboardModeType => _p('Type Text', 'ടൈപ്പ് ചെയ്യുക', 'كتابة نص');
  String get whiteboardConvertNow => _p('Convert', 'അക്ഷരമാക്കുക', 'تحويل');
  String get whiteboardAddText => _p('Add Text', 'ടെക്സ്റ്റ് ചേർക്കുക', 'إضافة نص');
  String get whiteboardSavePng => _p('Save PNG', 'PNG സേവ്', 'حفظ PNG');
  String get whiteboardSharePng => _p('Share PNG', 'PNG ഷെയർ', 'مشاركة PNG');
  String get whiteboardSavedNotice => _p('Whiteboard saved as PNG', 'വൈറ്റ്‌ബോർഡ് PNG ആയി സേവ് ചെയ്തു', 'تم حفظ السبورة كصورة PNG');
  String get whiteboardClearConfirm => _p('Clear the entire whiteboard?', 'വൈറ്റ്‌ബോർഡ് പൂർണ്ണമായി മായ്ക്കണോ?', 'هل تريد مسح السبورة بالكامل؟');
  String get whiteboardEmptyHint => _p('Write or draw on the board...', 'ബോർഡിൽ കൈകൊണ്ട് എഴുതുകയോ വരയ്ക്കുകയോ ചെയ്യുക...', 'اكتب أو ارسم على السبورة...');
  String get whiteboardWebFallbackNote => _p(
        'Web supports Freehand Drawing, Rich Formatting, and Online Handwriting Conversion.',
        'വെബിൽ വരയ്ക്കാനും ടൈപ്പ് ചെയ്യാനും ഓൺലൈൻ കൈയെഴുത്ത് കൺവെർട്ടറും ലഭ്യമാണ്.',
        'يدعم الويب الرسم والكتابة والتعرف المباشر على خط اليد.',
      );
  String get whiteboardGridLabel => _p('Grid', 'ഗ്രിഡ്', 'شبكة');
  String get whiteboardDarkBoardLabel => _p('Dark Board', 'ഡാർക്ക് ബോർഡ്', 'سبورة داكنة');
  String get whiteboardTextHint => _p(
        'Type text in selected language...',
        'തിരഞ്ഞെടുത്ത ഭാഷയിൽ എഴുതുക...',
        'اكتب النص باللغة المختارة...',
      );
  String get whiteboardNoRecognitionMatch => _p(
        'Could not recognize strokes. Try writing clearer.',
        'അക്ഷരം തിരിച്ചറിയാനായില്ല. അല്പം കൂടി വ്യക്തമായി എഴുതുക.',
        'تعذر التعرف على النص. حاول الكتابة بوضوح.',
      );
  String get whiteboardStyleLabel => _p('Style', 'സ്റ്റൈൽ', 'التنسيق');
  String get whiteboardPenColorLabel => _p('Pen Color', 'പേനയുടെ നിറം', 'لون القلم');
  String get whiteboardThicknessLabel => _p('Thickness', 'വരയുടെ കട്ടി', 'سمك الخط');
  String get whiteboardBoardStyleLabel => _p('Board Surface', 'ബോർഡ് പശ്ചാത്തലം', 'خلفية السبورة');
  String get whiteboardOnlineReady => _p('Online Recognition', 'ഓൺലൈൻ റെക്കഗ്നിഷൻ', 'متاح عبر الإنترنت');
  String get whiteboardEnterLabel => _p('Enter', 'എന്റർ', 'سطر جديد');
  String get whiteboardTabLabel => _p('Tab', 'ടാബ്', 'مسافة بادئة');
  String get whiteboardNumberListLabel => _p('Numbered List', 'നമ്പർ ലിസ്റ്റ്', 'قائمة مرقمة');
  String get whiteboardBulletListLabel => _p('Bullet List', 'ബുള്ളറ്റ് ലിസ്റ്റ്', 'قائمة نقطية');
  String get whiteboardHarakatPadLabel => _p('Arabic + Harakat', 'അറബി + ഹർക്കത്ത്', 'لوحة عربي والتشكيل');
  String get whiteboardArabiMalayalamPadLabel => _p(
        'Arabi-Malayalam Keyboard',
        'അറബി-മലയാളം കീബോർഡ്',
        'لوحة عربي مليالم',
      );
  String get whiteboardWordHarakatHint => _p(
        'Tap a letter to place Harakat:',
        'ഹർക്കത്ത് ചേർക്കാൻ അക്ഷരത്തിൽ തൊടുക:',
        'اختر حرفاً لوضع التشكيل:',
      );
  String get whiteboardExpandPadLabel => _p('Expand', 'വികസിപ്പിക്കുക', 'توسيع');
  String get whiteboardCollapsePadLabel => _p('Compact', 'ചുരുക്കുക', 'تصغير');
  String get whiteboardClearHarakatLabel => _p('Clear Mark', 'ഹർക്കത്ത് നീക്കുക', 'مسح الحركة');
  String get whiteboardScrollUpLabel => _p('Scroll Up', 'മുകളിലേക്ക്', 'أعلى');
  String get whiteboardScrollDownLabel => _p('Scroll Down', 'താഴേക്ക്', 'أسفل');
  String get whiteboardBackspaceLabel => _p('Backspace', 'ബാക്ക്‌സ്പേസ്', 'مسح حرف');
  String get whiteboardLayerArabicLabel => _p('Arabic [عربي]', 'അറബി [عربي]', 'عربي');
  String get whiteboardLayerArabiMalLabel =>
      _p('Arabi-Malayalam', 'അറബി-മലയാളം', 'عربي مليالم');
  String get whiteboardAutoHarakatLabel => _p('Auto-Harakat', 'ഓട്ടോ-ഹർക്കത്ത്', 'تشكيل تلقائي');
  String get whiteboardAutoHarakatApplied => _p('Harakat applied automatically', 'ഹർക്കത്ത് സ്വയം ചേർത്തു', 'تم تطبيق التشكيل تلقائياً');
  String get whiteboardAutoConvertLabel => _p('Auto-Convert', 'ഓട്ടോ-കൺവെർട്ട്', 'تحويل تلقائي');
  String get whiteboardBoldLabel => _p('Bold', 'ബോൾഡ്', 'عريض');
  String get whiteboardAlignLeftLabel => _p('Align Left', 'ഇടത്തോട്ട്', 'محاذاة لليسار');
  String get whiteboardAlignCenterLabel => _p('Center', 'മധ്യത്തിൽ', 'توسيط');
  String get whiteboardAlignRightLabel => _p('Align Right', 'വലത്തോട്ട്', 'محاذاة لليمين');
  String get whiteboardPhoneticLabel => _p('Phonetic / Phrases', 'ഫൊണറ്റിക് / വാചകങ്ങൾ', 'كتابة صوتية وعبارات');
  String get whiteboardPhoneticHint => _p(
        'Type Manglish or Malayalam to convert to Arabi-Malayalam...',
        'മംഗ്ലീഷ് / മലയാളം ടൈപ്പ് ചെയ്താൽ അറബി-മലയാളം ലഭിക്കും...',
        'اكتب لتظهر المقترحات والتحويل...',
      );
  String get whiteboardInsertLabel => _p('Insert', 'ചേർക്കുക', 'إدراج');
  String get whiteboardPhrasesLabel => _p('Quick Phrases', 'പ്രധാന വാചകങ്ങൾ', 'عبارات سريعة');
  String get whiteboardSuggestionsLabel => _p('Smart Words', 'സ്മാർട്ട് വാക്കുകൾ', 'اقتراحات ذكية');
  String get whiteboardSaveLabel => _p('Save', 'സേവ്', 'حفظ');
  String get whiteboardSavedNotesLabel => _p('Saved', 'സേവ് ചെയ്തവ', 'المحفوظات');
  String get whiteboardSaveDialogTitle => _p(
        'Save Whiteboard',
        'വൈറ്റ്ബോർഡ് സേവ് ചെയ്യുക',
        'حفظ السبورة',
      );
  String get whiteboardNoteNameLabel => _p('Board Name', 'പേര് നൽകുക', 'اسم اللوحة');
  String get whiteboardNoteNameHint => _p(
        'Leave blank for auto name (e.g. Untitled 1)',
        'പേര് നൽകിയില്ലെങ്കിൽ Untitled 1 എന്ന് സേവ് ആകും',
        'اتركه فارغاً للتسمية التلقائية',
      );
  String get whiteboardUpdateCurrentBtn => _p('Update', 'അപ്ഡേറ്റ്', 'تحديث');
  String get whiteboardSaveAsNewBtn => _p('Save as New', 'പുതിയതായി സേവ്', 'حفظ كجديد');
  String get whiteboardSavedSuccess => _p(
        'Whiteboard saved',
        'വൈറ്റ്ബോർഡ് സേവ് ചെയ്തു',
        'تم حفظ السبورة',
      );
  String get whiteboardUpdatedSuccess => _p(
        'Whiteboard updated',
        'വൈറ്റ്ബോർഡ് അപ്ഡേറ്റ് ചെയ്തു',
        'تم تحديث السبورة',
      );
  String get whiteboardLoadedSuccess => _p(
        'Whiteboard opened',
        'വൈറ്റ്ബോർഡ് തുറന്നു',
        'تم فتح السبورة',
      );
  String get whiteboardDeletedSuccess => _p(
        'Saved whiteboard deleted',
        'സേവ് ചെയ്ത വൈറ്റ്ബോർഡ് നീക്കം ചെയ്തു',
        'تم حذف السبورة المحفوظة',
      );
  String get whiteboardNoSavedNotes => _p(
        'No saved whiteboards yet. Tap Save to keep your notes and drawings on this device.',
        'സേവ് ചെയ്ത വൈറ്റ്ബോർഡുകൾ ഒന്നുമില്ല. സേവ് ബട്ടൺ വഴി എഴുത്തുകളും വരകളും സൂക്ഷിക്കാം.',
        'لا توجد ألواح محفوظة بعد. اضغط حفظ لحفظ ملاحظاتك ورسوماتك.',
      );
  String get whiteboardRenameLabel => _p('Rename', 'പേര് മാറ്റുക', 'إعادة تسمية');
  String get whiteboardDeleteLabel => _p('Delete', 'നീക്കം ചെയ്യുക', 'حذف');
  String get whiteboardNewBoardLabel => _p('New Board', 'പുതിയ ബോർഡ്', 'لوحة جديدة');
  String get whiteboardGallerySubtitle => _p(
        'Tap New Board or open a saved whiteboard',
        'പുതിയത് തുടങ്ങുക അല്ലെങ്കിൽ സേവ് ചെയ്തവയിൽ നിന്ന് തുറക്കുക',
        'ابدأ لوحة جديدة أو افتح لوحة محفوظة',
      );

  // Arabi-Malayalam Converter & Keyboard
  String get actionArabiMalayalam => _p(
        'Arabi-Malayalam',
        'അറബി-മലയാളം',
        'عربي مليالم',
      );
  String get arabiMalayalamSubtitle => _p(
        'Malayalam ↔ Arabi-Malayalam & Keyboard',
        'മലയാളം കൺവെർട്ടർ & കീബോർഡ്',
        'محول ولوحة عربي مليالم',
      );
  String get arabiMalayalamTitle => _p(
        'Arabi-Malayalam Converter',
        'അറബി-മലയാളം കൺവെർട്ടർ',
        'محول عربي مليالم',
      );
  String get arabiMalayalamInputLabel => _p(
        'Malayalam Input',
        'മലയാളം (ആദ്യം ഇവിടെ എഴുതുക)',
        'النص بالمليالم',
      );
  String get arabiMalayalamInputHint => _p(
        'Type Malayalam here (e.g. മലയാളം, ദുഃഖം, കേരളം)...',
        'മലയാളം ഇവിടെ ടൈപ്പ് ചെയ്യുക (ഉദാ: മലയാളം, ദുഃഖം, കേരളം)...',
        'اكتب بالمليالم هنا...',
      );
  String get arabiMalayalamOutputLabel => _p(
        'Arabi-Malayalam Output (RTL)',
        'അറബി-മലയാളം (RTL)',
        'مخرج عربي مليالم',
      );
  String get arabiMalayalamOutputHint => _p(
        'Arabi-Malayalam text appears here or type with keyboard below...',
        'അറബി-മലയാളം ഇവിടെ കാണാം, അല്ലെങ്കിൽ താഴത്തെ കീബോർഡ് ഉപയോഗിച്ച് എഴുതുക...',
        'يظهر النص هنا أو اكتب باستخدام لوحة المفاتيح أدناه...',
      );
  String get arabiMalayalamSmartHint => _p(
        'Aspirated consonants (کھ، گھ، تھ، دھ، پھ، بھ...) automatically place harakat on the base letter.',
        'മഹാപ്രാണ അക്ഷരങ്ങളിൽ (کھ، گھ، تھ، دھ، پھ، بھ...) ഹറക്കത്ത് അടിസ്ഥാന അക്ഷരത്തിൽ സ്വയം ചേരും.',
        'في الحروف المركبة مع (ھ) توضع الحركة تلقائياً على الحرف الأساسي.',
      );
  String get arabiMalayalamCopied => _p(
        'Arabi-Malayalam text copied',
        'അറബി-മലയാളം കോപ്പി ചെയ്തു',
        'تم نسخ النص',
      );
  String get arabiMalayalamPngReady => _p(
        'Arabi-Malayalam PNG card ready',
        'അറബി-മലയാളം PNG കാർഡ് തയ്യാറായി',
        'بطاقة PNG جاهزة',
      );
  String get arabiMalayalamPngSaved => _p(
        'Arabi-Malayalam PNG card saved',
        'അറബി-മലയാളം PNG കാർഡ് സേവ് ചെയ്തു',
        'تم حفظ بطاقة PNG',
      );
  String get arabiMalayalamDigitsToggle => _p(
        'Arabic Digits (٠–٩)',
        'അറബി അക്കങ്ങൾ (٠–٩)',
        'أرقام عربية (٠–٩)',
      );
  String get arabiMalayalamFaToggle => _p(
        'Loanword ഫ → ف',
        'ഫ → ف (അറബി ശൈലി)',
        'حرف ف للمقترض',
      );
  String get arabiMalayalamKeyboardTitle => _p(
        'Arabi-Malayalam Keyboard',
        'അറബി-മലയാളം കീബോർഡ്',
        'لوحة مفاتيح عربي مليالم',
      );
  String get arabiMalayalamShowKeyboard => _p(
        'Show Keyboard',
        'കീബോർഡ് തുറക്കുക',
        'إظهار اللوحة',
      );
  String get arabiMalayalamResync => _p(
        'Re-sync',
        'റീ-സിങ്ക്',
        'مزامنة',
      );
  String get arabiMalayalamCopyBtn => _p(
        'Copy Output',
        'കോപ്പി',
        'نسخ',
      );
  String get arabiMalayalamSendWhiteboard => _p(
        'Whiteboard',
        'വൈറ്റ്ബോർഡിലേക്ക്',
        'إلى السبورة',
      );

  // Ibadah Card & Ultra-HD Export
  String get exportCardTitle => _p(
        'Export Ibadah Card',
        'ഇബാദത്ത് കാർഡ് എക്സ്പോർട്ട്',
        'تصدير بطاقة العبادة',
      );
  String get exportCardSubtitle => _p(
        'Ultra-HD 4K PNG image or print-grade PDF',
        'ഹൈ-ക്വാളിറ്റി ഇമേജ് (PNG) അല്ലെങ്കിൽ പ്രിന്റ് PDF',
        'صورة PNG فائقة الدقة أو ملف PDF عالي الجودة',
      );
  String get saveUltraHdPng => _p(
        'Save Ultra-HD Image (PNG)',
        'ഹൈ-ക്വാളിറ്റി ഇമേജ് (PNG) ഡൗൺലോഡ്',
        'حفظ صورة فائقة الدقة (PNG)',
      );
  String get shareUltraHdPng => _p(
        'Share Ultra-HD Image (PNG)',
        'ഹൈ-ക്വാളിറ്റി ഇമേജ് (PNG) ഷെയർ ചെയ്യുക',
        'مشاركة صورة فائقة الدقة',
      );
  String get saveHighQualityPdf => _p(
        'Save High-Quality PDF',
        'ഹൈ-ക്വാളിറ്റി PDF ഡൗൺലോഡ്',
        'حفظ ملف PDF عالي الجودة',
      );
  String get shareHighQualityPdf => _p(
        'Share High-Quality PDF',
        'ഹൈ-ക്വാളിറ്റി PDF ഷെയർ ചെയ്യുക',
        'مشاركة ملف PDF عالي الجودة',
      );
  String get exportGuidePdfBtn => _p(
        'Export PDF',
        'PDF ഡൗൺലോഡ്',
        'تصدير PDF',
      );
  String get ultraHdQualityBadge => _p(
        'Ultra-HD 360 DPI',
        'ഹൈ-ക്വാളിറ്റി പതിപ്പ്',
        'جودة فائقة',
      );

  // Focused Index List & Single-Item Reader Navigation
  String get searchItemsHint => _p(
        'Search by title or topic...',
        'പേര് അല്ലെങ്കിൽ വിഷയം തിരയുക...',
        'ابحث بالعنوان أو الموضوع...',
      );
  String get noMatchingItems => _p(
        'No matching items found',
        'തിരഞ്ഞവയൊന്നും കണ്ടെത്താനായില്ല',
        'لا توجد نتائج مطابقة',
      );
  String get clearSearchLabel => _p('Clear search', 'തിരച്ചിൽ മായ്ക്കുക', 'مسح البحث');
  String get shareTextLabel => _p('Share Text', 'ടെക്സ്റ്റ് ഷെയർ ചെയ്യുക', 'مشاركة النص');
  String get rakaatUnitLabel => _p("Raka'at", 'റക്അത്ത്', 'ركعات');
  String get surahsCountUnitLabel => _p('Surahs', 'സൂറത്തുകൾ', 'سور');
  String get takbirLabel => _p('Takbir', 'തക്ബീർ', 'التكبيرة');
  String get shafiiBadgeLabel => _p("Shafi'i", 'ശാഫിഈ', 'شافعي');
  String pillarsCountSummary(int total, int qawliCount) => _p(
        '$total Pillars · $qawliCount Qawli',
        '$total ഫർളുകൾ · $qawliCount വാചികം (ഖൗലി)',
        '$total ركناً · $qawliCount قولية',
      );
  String get hijriEraShort => _p('AH', 'ഹി.', 'هـ');
  String get maxShortLabel => _p('max', 'പരമാവധി', 'حد');
  String get amLabel => _p('AM', 'രാവിലെ', 'ص');
  String get pmLabel => _p('PM', 'വൈകിട്ട്', 'م');

  String weekdayShort(int index) {
    const en = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const ml = ['ഞായ', 'തിങ്ക', 'ചൊവ്വ', 'ബുധ', 'വ്യാഴ', 'വെള്ളി', 'ശനി'];
    const ar = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    final i = index.clamp(0, 6);
    if (lang == 'ml') return ml[i];
    if (lang == 'ar') return ar[i];
    return en[i];
  }

  String weekdayFullFromEn(String raw) {
    final lower = raw.trim().toLowerCase();
    const map = <String, int>{
      'sunday': 0,
      'monday': 1,
      'tuesday': 2,
      'wednesday': 3,
      'thursday': 4,
      'friday': 5,
      'saturday': 6,
    };
    final idx = map[lower];
    if (idx == null) return raw;
    const en = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    const ml = [
      'ഞായറാഴ്ച',
      'തിങ്കളാഴ്ച',
      'ചൊവ്വാഴ്ച',
      'ബുധനാഴ്ച',
      'വ്യാഴാഴ്ച',
      'വെള്ളിയാഴ്ച',
      'ശനിയാഴ്ച',
    ];
    const ar = [
      'الأحد',
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
    ];
    if (lang == 'ml') return ml[idx];
    if (lang == 'ar') return ar[idx];
    return en[idx];
  }

  String gregMonthFull(int month) {
    const en = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const ml = [
      'ജനുവരി',
      'ഫെബ്രുവരി',
      'മാർച്ച്',
      'ഏപ്രിൽ',
      'മേയ്',
      'ജൂൺ',
      'ജൂലൈ',
      'ഓഗസ്റ്റ്',
      'സെപ്റ്റംബർ',
      'ഒക്ടോബർ',
      'നവംബർ',
      'ഡിസംബർ',
    ];
    const ar = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ml') return ml[idx];
    if (lang == 'ar') return ar[idx];
    return en[idx];
  }

  String gregMonthShort(int month) {
    const en = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const ml = [
      'ജനു',
      'ഫെബ്രു',
      'മാർ',
      'ഏപ്രി',
      'മേയ്',
      'ജൂൺ',
      'ജൂലൈ',
      'ഓഗ',
      'സെപ്',
      'ഒക്ടോ',
      'നവം',
      'ഡിസ',
    ];
    const ar = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ml') return ml[idx];
    if (lang == 'ar') return ar[idx];
    return en[idx];
  }

  String get exitAppTitle => _p(
        'Exit Ibadia?',
        'ആപ്പിൽ നിന്ന് പുറത്തുപോകണോ?',
        'هل تريد الخروج من التطبيق؟',
      );
  String get exitAppMessage => _p(
        'Are you sure you want to exit the app?',
        'ആപ്പിൽ നിന്നും പുറത്തുപോകാൻ നിങ്ങൾക്ക് ഉറപ്പാണോ?',
        'هل أنت متأكد أنك تريد الخروج من التطبيق؟',
      );
  String get exitConfirmBtn => _p('Exit', 'പുറത്തുപോകുക', 'خروج');
  String get stayInAppBtn => _p('Stay', 'തുടരുക', 'البقاء');

  // Tajweed Chart Export & Cross-Platform Parity
  String get tajweedChartExportTitle => _p(
        'Export & Share Tajweed Chart',
        'തജ്‌വീദ് പട്ടിക ഡൗൺലോഡ് & ഷെയർ',
        'تصدير ومشاركة جدول التجويد',
      );
  String get tajweedChartExportSubtitle => _p(
        'Includes Arabic rules, examples & Malayalam explanations across all 3 chart pages.',
        'അറബി നിയമങ്ങളും ഉദാഹരണങ്ങളും മലയാളം വിശദീകരണവും ഉൾപ്പെടെ 3 പേജുകളുള്ള പട്ടിക PNG ചിത്രങ്ങളായോ PDF ആയോ സേവ് ചെയ്യാം.',
        'يتضمن القواعد والأمثلة العربية والشرح في ٣ صفحات كاملة.',
      );
  String get downloadPngBtn => _p('Download PNG', 'PNG ഡൗൺലോഡ്', 'تحميل PNG');
  String get sharePngBtn => _p('Share PNG', 'PNG ഷെയർ', 'مشاركة PNG');
  String get downloadPdfBtn => _p('Download PDF', 'PDF ഡൗൺലോഡ്', 'تحميل PDF');
  String get sharePdfBtn => _p('Share PDF', 'PDF ഷെയർ', 'مشاركة PDF');
  String get tajweedChartPngSaved => _p(
        'Tajweed chart PNG images saved',
        'തജ്‌വീദ് പട്ടിക PNG ചിത്രങ്ങൾ സേവ് ചെയ്തു',
        'تم حفظ صور جدول التجويد بنجاح',
      );
  String get tajweedChartPdfSaved => _p(
        'Tajweed chart PDF saved',
        'തജ്‌വീദ് പട്ടിക PDF സേവ് ചെയ്തു',
        'تم حفظ ملف PDF لجدول التجويد بنجاح',
      );
  String get pwaInstalledBadge => _p(
        'PWA Installed',
        'PWA ഇൻസ്റ്റാൾ ചെയ്തു',
        'التطبيق مثبّت',
      );
  String get downloadApkAction => _p(
        'Download APK',
        'APK ഡൗൺലോഡ്',
        'تحميل APK',
      );
  String get chooseFormatSheetTitle => _p(
        'Choose Format',
        'ഫോർമാറ്റ് തിരഞ്ഞെടുക്കുക',
        'اختر التنسيق',
      );
  String get imagePngOptionTitle => _p(
        'Image (PNG)',
        'ഇമേജ് (PNG)',
        'صورة (PNG)',
      );
  String get imagePngOptionSubtitle => _p(
        'High-clarity single image card',
        'ഉയർന്ന വ്യക്തതയുള്ള ഒറ്റ ചിത്രം',
        'صورة بطاقة عالية الدقة',
      );
  String get pdfDocumentOptionTitle => _p(
        'PDF Document',
        'PDF ഫയൽ',
        'مستند PDF',
      );
  String get pdfDocumentOptionSubtitle => _p(
        'Print-ready single PDF page',
        'പ്രിന്റിംഗിന് അനുയോജ്യമായ PDF പേജ്',
        'صفحة PDF جاهزة للطباعة',
      );
  String get tajweedSingleChartPngSaved => _p(
        'Chart image (PNG) saved',
        'പട്ടിക ചിത്രം (PNG) സേവ് ചെയ്തു',
        'تم حفظ صورة الجدول',
      );
  String get tajweedSingleChartPdfSaved => _p(
        'Chart PDF saved',
        'പട്ടിക PDF സേവ് ചെയ്തു',
        'تم حفظ ملف PDF للجدول',
      );
  String adhkarItemsCountLabel(int count) => _p(
        '$count items',
        '$count എണ്ണം',
        '$count عنصراً',
      );
}
