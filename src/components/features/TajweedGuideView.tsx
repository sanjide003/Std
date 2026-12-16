'use client';

import React, { useMemo, useState } from 'react';
import Image from 'next/image';
import {
  ArrowLeft,
  BookOpen,
  BookOpenCheck,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  ChevronUp,
  Download,
  FileText,
  GraduationCap,
  Image as ImageIcon,
  Images,
  Loader2,
  Palette,
  Share2,
  Square,
  Table2,
  Volume2,
  X,
  ZoomIn,
} from 'lucide-react';
import { useIbadia } from '@/context/IbadiaProvider';
import { TajweedRuleModal, TajweedText } from '@/components/TajweedText';
import { TAJWEED_LEGEND, type TajweedRuleMeta } from '@/lib/tajweedEngine';
import {
  TAJWEED_CHART_COLUMNS,
  TAJWEED_RULE_CHART_TABLES,
  WAQF_CHART_ROWS,
} from '@/data/tajweedChart';
import {
  TAJWEED_BRIEF_GUIDE_CHAPTERS,
  type TajweedPrimerBlock,
  type TajweedPrimerText,
} from '@/data/tajweedBriefGuide';
import {
  TTQ_UNITS,
  type TtqBlock,
  type TtqLocalized,
  type TtqUnit,
} from '@/data/tajweedTtq';
import {
  exportTajweedChart,
  type TajweedChartExportFormat,
  type TajweedChartExportTarget,
} from '@/lib/tajweedChartExport';
import { MakharijAtlasView } from '@/components/features/MakharijAtlasView';
import { parseSurahAyahRef, useTtqAudio } from '@/lib/ttqAudio';

type TajweedHubCard =
  | 'hub'
  | 'palette'
  | 'brief_guide'
  | 'ttq'
  | 'chart'
  | 'makharij_atlas';

const ARABIC_INDIC_DIGITS = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

function toArabicIndic(n: number): string {
  return String(n)
    .split('')
    .map((ch) => {
      const code = ch.charCodeAt(0) - 48;
      return code >= 0 && code <= 9 ? ARABIC_INDIC_DIGITS[code] : ch;
    })
    .join('');
}

function pickLoc(
  item: TajweedPrimerText | TtqLocalized | undefined,
  lang: 'en' | 'ml' | 'ar'
): string {
  if (!item) return '';
  return lang === 'ml' ? item.ml : item.en;
}

export function TajweedGuideView() {
  const { settings, updateSettings, t, showToast } = useIbadia();
  const [activeCard, setActiveCard] = useState<TajweedHubCard>('hub');
  const [inspectedRule, setInspectedRule] = useState<TajweedRuleMeta | null>(null);
  const [exportingKey, setExportingKey] = useState<string | null>(null);

  // Brief Guide accordion state
  const [expandedChapters, setExpandedChapters] = useState<Record<string, boolean>>({
    intro: true,
  });

  // TTQ navigation state
  const [selectedUnitId, setSelectedUnitId] = useState<string | null>(null);
  const [selectedLessonId, setSelectedLessonId] = useState<string | null>(null);
  const [selectedLetters, setSelectedLetters] = useState<Record<string, number>>({});
  const [zoomDiagram, setZoomDiagram] = useState<{
    assetPath: string;
    title: string;
    caption: string;
  } | null>(null);
  const ttqAudio = useTtqAudio(settings.reciterId, showToast);

  const handleChartExport = async (
    target: TajweedChartExportTarget,
    format: TajweedChartExportFormat,
    share: boolean
  ) => {
    const key = `${target}-${format}-${share ? 'share' : 'dl'}`;
    if (exportingKey) return;
    setExportingKey(key);
    try {
      const outcome = await exportTajweedChart({ target, format, share });
      if (outcome === 'downloaded') {
        showToast(t.exportSuccess);
      }
    } catch {
      showToast(t.loadError);
    } finally {
      setExportingKey(null);
    }
  };

  const isDark = settings.themeMode === 'dark';
  const lang = settings.appLanguage;

  const flatLessons = useMemo(
    () =>
      TTQ_UNITS.flatMap((unit) =>
        unit.lessons.map((lesson) => ({ unit, lesson }))
      ),
    []
  );

  const activeUnit: TtqUnit | null = useMemo(
    () => TTQ_UNITS.find((u) => u.id === selectedUnitId) ?? null,
    [selectedUnitId]
  );

  const activeLessonEntry = useMemo(
    () =>
      selectedLessonId
        ? flatLessons.find((entry) => entry.lesson.id === selectedLessonId) ?? null
        : null,
    [flatLessons, selectedLessonId]
  );

  const activeLessonFlatIndex = useMemo(
    () =>
      selectedLessonId
        ? flatLessons.findIndex((entry) => entry.lesson.id === selectedLessonId)
        : -1,
    [flatLessons, selectedLessonId]
  );

  const handleBack = () => {
    ttqAudio.stop();
    if (activeCard === 'ttq') {
      if (selectedLessonId) {
        if (activeUnit && activeUnit.lessons.length > 1) {
          setSelectedLessonId(null);
          return;
        }
        setSelectedLessonId(null);
        setSelectedUnitId(null);
        return;
      }
      if (selectedUnitId) {
        setSelectedUnitId(null);
        return;
      }
    }
    setActiveCard('hub');
  };

  const openUnit = (unit: TtqUnit) => {
    ttqAudio.stop();
    setSelectedUnitId(unit.id);
    if (unit.lessons.length === 1) {
      setSelectedLessonId(unit.lessons[0].id);
    } else {
      setSelectedLessonId(null);
    }
  };

  const openFlatLesson = (index: number) => {
    const target = flatLessons[index];
    if (!target) return;
    ttqAudio.stop();
    setSelectedUnitId(target.unit.id);
    setSelectedLessonId(target.lesson.id);
    if (typeof window !== 'undefined') {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  };

  const toggleAllChapters = (expand: boolean) => {
    const next: Record<string, boolean> = {};
    for (const ch of TAJWEED_BRIEF_GUIDE_CHAPTERS) {
      next[ch.id] = expand;
    }
    setExpandedChapters(next);
  };

  const currentHeaderTitle = (() => {
    switch (activeCard) {
      case 'palette':
        return t.tajweedColorPaletteTab;
      case 'brief_guide':
        return t.tajweedBriefGuideTab;
      case 'ttq':
        if (activeLessonEntry) {
          return pickLoc(activeLessonEntry.lesson.title, lang);
        }
        if (activeUnit) {
          return pickLoc(activeUnit.title, lang);
        }
        return t.tajweedTtqTitle;
      case 'chart':
        return t.tajweedChartTab;
      case 'makharij_atlas':
        return t.tajweedMakharijAtlasTab;
      default:
        return t.tajweedGuideTitle;
    }
  })();

  const hubCards: {
    id: Exclude<TajweedHubCard, 'hub'>;
    numeral: string;
    arabicLabel: string;
    title: string;
    subtitle: string;
    icon: React.ReactNode;
    accentBg: string;
    accentText: string;
    showPaletteDots?: boolean;
  }[] = [
    {
      id: 'palette',
      numeral: '١',
      arabicLabel: 'دَلِيلُ الأَلْوَانِ',
      title: t.tajweedColorPaletteTab,
      subtitle: t.tajweedColorPaletteDesc,
      icon: <Palette className="w-5 h-5" />,
      accentBg: 'bg-emerald-700/10',
      accentText: 'text-emerald-700 dark:text-emerald-400',
      showPaletteDots: true,
    },
    {
      id: 'brief_guide',
      numeral: '٢',
      arabicLabel: 'الشَّرْحُ المُوجَزُ',
      title: t.tajweedBriefGuideTab,
      subtitle: t.tajweedBriefGuideSubtitle,
      icon: <BookOpen className="w-5 h-5" />,
      accentBg: 'bg-teal-700/10',
      accentText: 'text-teal-700 dark:text-teal-400',
    },
    {
      id: 'ttq',
      numeral: '٣',
      arabicLabel: 'تَدْرِيبُ تَجْوِيدِ القُرْآنِ',
      title: t.tajweedTtqTitle,
      subtitle: t.tajweedTtqShortSubtitle,
      icon: <GraduationCap className="w-5 h-5" />,
      accentBg: 'bg-sky-700/10',
      accentText: 'text-sky-700 dark:text-sky-400',
    },
    {
      id: 'chart',
      numeral: '٤',
      arabicLabel: 'جَدْوَلُ التَّجْوِيدِ وَالْوَقْفِ',
      title: t.tajweedChartTab,
      subtitle: t.tajweedChartSubtitle,
      icon: <Table2 className="w-5 h-5" />,
      accentBg: 'bg-amber-700/10',
      accentText: 'text-amber-700 dark:text-amber-400',
    },
    {
      id: 'makharij_atlas',
      numeral: '٥',
      arabicLabel: 'مَخَارِجُ الْحُرُوفِ وَالمُقَارَنَة',
      title: t.tajweedMakharijAtlasTab,
      subtitle: t.tajweedMakharijAtlasSubtitle,
      icon: <Images className="w-5 h-5" />,
      accentBg: 'bg-violet-700/10',
      accentText: 'text-violet-700 dark:text-violet-400',
    },
  ];

  return (
    <div className="mx-auto max-w-4xl px-3 sm:px-4 pb-28 space-y-4">
      {activeCard === 'hub' ? (
        <>
          {/* Tajweed Hub Header */}
          <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 shadow-sm">
            <div className="flex items-center gap-3 min-w-0">
              <div className="w-11 h-11 rounded-xl bg-[var(--emerald-soft)] text-[var(--emerald-primary)] flex items-center justify-center shrink-0">
                <BookOpenCheck className="w-5 h-5" />
              </div>
              <div className="min-w-0">
                <h2 className="text-base sm:text-lg font-extrabold text-[var(--text-primary)] truncate">
                  {t.tajweedGuideTitle}
                </h2>
                <p className="text-xs sm:text-sm text-[var(--text-muted)] leading-snug">
                  {t.tajweedHubSubtitle}
                </p>
              </div>
            </div>
          </div>

          {/* 4 Unified Hub Cards */}
          <div className="space-y-3">
            {hubCards.map((card) => (
              <button
                key={card.id}
                type="button"
                onClick={() => setActiveCard(card.id)}
                className="w-full min-h-[76px] rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-elevated)]/60 p-4 text-left transition flex items-center gap-3.5 shadow-sm"
              >
                <div
                  className={`w-12 h-12 rounded-xl ${card.accentBg} ${card.accentText} flex flex-col items-center justify-center shrink-0 border border-[var(--border-color)]`}
                >
                  <span className="font-arabic text-base font-bold leading-none">
                    {card.numeral}
                  </span>
                  <div className="mt-0.5 scale-75">{card.icon}</div>
                </div>

                <div className="flex-1 min-w-0 space-y-1">
                  <p
                    dir="rtl"
                    className={`font-arabic text-lg font-bold leading-snug text-right ${card.accentText}`}
                  >
                    {card.arabicLabel}
                  </p>
                  <h3 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)] leading-snug">
                    {card.title}
                  </h3>
                  <p className="text-xs text-[var(--text-secondary)] leading-relaxed">
                    {card.subtitle}
                  </p>
                  {card.showPaletteDots && (
                    <div className="flex items-center gap-1.5 pt-1">
                      {TAJWEED_LEGEND.slice(0, 6).map((item) => (
                        <span
                          key={item.rule}
                          className="w-2.5 h-2.5 rounded-full shrink-0"
                          style={{
                            backgroundColor: isDark
                              ? item.darkColor
                              : item.lightColor,
                          }}
                        />
                      ))}
                    </div>
                  )}
                </div>

                <ChevronRight className="w-5 h-5 text-[var(--text-muted)] shrink-0" />
              </button>
            ))}
          </div>
        </>
      ) : (
        <>
          {/* Sub-view Top Navigation Bar */}
          <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2.5 shadow-sm flex items-center justify-between gap-2">
            <button
              type="button"
              onClick={handleBack}
              className="min-h-[44px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/70 px-3 py-2 text-xs sm:text-sm font-bold text-[var(--text-primary)] hover:bg-[var(--bg-elevated)] shrink-0"
            >
              <ArrowLeft className="w-4 h-4 shrink-0" />
              <span>{t.backLabel}</span>
            </button>

            <h2 className="flex-1 min-w-0 text-center text-xs sm:text-sm font-extrabold text-[var(--text-primary)] truncate px-1">
              {currentHeaderTitle}
            </h2>

            {activeCard === 'palette' ? (
              <label className="min-h-[44px] inline-flex items-center gap-2 rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 px-2.5 cursor-pointer shrink-0">
                <span className="text-xs font-bold text-[var(--text-secondary)]">
                  {settings.tajweedEnabled ? 'ON' : 'OFF'}
                </span>
                <input
                  type="checkbox"
                  checked={settings.tajweedEnabled}
                  onChange={(e) =>
                    updateSettings({ tajweedEnabled: e.target.checked })
                  }
                  className="w-4 h-4 accent-emerald-700"
                />
              </label>
            ) : (
              <div className="w-10 shrink-0" aria-hidden="true" />
            )}
          </div>

          {/* Card 1: Color Palette */}
          {activeCard === 'palette' && (
            <div className="space-y-4">
              <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 text-center space-y-2">
                <p className="text-[11px] font-bold uppercase tracking-wider text-[var(--text-muted)]">
                  {t.tajweedColorCoding}
                </p>
                <div
                  dir="rtl"
                  className="font-arabic text-2xl sm:text-3xl leading-[2.1] text-[var(--text-primary)]"
                >
                  <TajweedText
                    text="بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ۝ إِنَّا أَعْطَيْنَاكَ ٱلْكَوْثَرَ ۝ قُلْ هُوَ ٱللَّهُ أَحَدٌ"
                    enabled={true}
                    onSelectRule={setInspectedRule}
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                {TAJWEED_LEGEND.map((item) => {
                  const color = isDark ? item.darkColor : item.lightColor;
                  const title =
                    lang === 'ml'
                      ? item.nameMl
                      : lang === 'ar'
                      ? item.nameAr
                      : item.nameEn;
                  const desc =
                    lang === 'ml'
                      ? item.descMl
                      : lang === 'ar'
                      ? item.descAr
                      : item.descEn;

                  return (
                    <div
                      key={item.rule}
                      className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-2"
                    >
                      <div className="flex items-center justify-between gap-2">
                        <div className="flex items-center gap-2.5 min-w-0">
                          <span
                            className="w-3.5 h-3.5 rounded-full shrink-0"
                            style={{ backgroundColor: color }}
                          />
                          <h3 className="text-sm font-bold text-[var(--text-primary)] truncate">
                            {title}
                          </h3>
                        </div>
                        <span
                          dir="rtl"
                          className="font-arabic text-lg font-bold shrink-0"
                          style={{ color }}
                        >
                          {item.sampleAr}
                        </span>
                      </div>
                      <p className="text-xs leading-relaxed text-[var(--text-secondary)]">
                        {desc}
                      </p>
                    </div>
                  );
                })}
              </div>
            </div>
          )}

          {/* Card 2: Brief Guide (Intro + Lessons 1-8) */}
          {activeCard === 'brief_guide' && (
            <div className="space-y-3">
              <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-3">
                <p className="text-xs text-[var(--text-secondary)] font-medium">
                  {t.tajweedBriefGuideSubtitle}
                </p>
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => toggleAllChapters(true)}
                    className="min-h-[44px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/70 px-3 py-1.5 text-xs font-bold text-[var(--emerald-primary)] hover:bg-[var(--bg-elevated)]"
                  >
                    {t.tajweedExpandAll}
                  </button>
                  <button
                    type="button"
                    onClick={() => toggleAllChapters(false)}
                    className="min-h-[44px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/70 px-3 py-1.5 text-xs font-bold text-[var(--text-secondary)] hover:bg-[var(--bg-elevated)]"
                  >
                    {t.tajweedCollapseAll}
                  </button>
                </div>
              </div>

              {TAJWEED_BRIEF_GUIDE_CHAPTERS.map((chapter) => {
                const isOpen = Boolean(expandedChapters[chapter.id]);
                const accent = isDark ? chapter.accentDark : chapter.accentLight;

                return (
                  <div
                    key={chapter.id}
                    className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] overflow-hidden shadow-sm"
                  >
                    <button
                      type="button"
                      onClick={() =>
                        setExpandedChapters((prev) => ({
                          ...prev,
                          [chapter.id]: !isOpen,
                        }))
                      }
                      className="w-full min-h-[60px] p-4 flex items-center justify-between gap-3 text-left hover:bg-[var(--bg-elevated)]/40 transition"
                    >
                      <div className="min-w-0 flex-1 space-y-1">
                        <div className="flex items-center justify-between gap-2">
                          <span
                            className="text-[11px] font-extrabold tracking-wide"
                            style={{ color: accent }}
                          >
                            {pickLoc(chapter.badge, lang)}
                          </span>
                          {chapter.arabicTitle && (
                            <span
                              dir="rtl"
                              className="font-arabic text-base font-bold"
                              style={{ color: accent }}
                            >
                              {chapter.arabicTitle}
                            </span>
                          )}
                        </div>
                        <h3 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)] leading-snug">
                          {pickLoc(chapter.title, lang)}
                        </h3>
                        <p className="text-xs text-[var(--text-muted)] leading-snug">
                          {pickLoc(chapter.subtitle, lang)}
                        </p>
                      </div>
                      {isOpen ? (
                        <ChevronUp className="w-5 h-5 text-[var(--text-muted)] shrink-0" />
                      ) : (
                        <ChevronDown className="w-5 h-5 text-[var(--text-muted)] shrink-0" />
                      )}
                    </button>

                    {isOpen && (
                      <div className="border-t border-[var(--border-color)] p-4 space-y-4">
                        {chapter.blocks.map((block, idx) => (
                          <BriefGuideBlockView
                            key={`${chapter.id}-${idx}`}
                            block={block}
                            lang={lang}
                            t={t}
                          />
                        ))}
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          )}

          {/* Card 3: Thadreebu Tajweedul Quran (TTQ) */}
          {activeCard === 'ttq' && (
            <div className="space-y-4">
              {!activeUnit && (
                <div className="space-y-2.5">
                  {TTQ_UNITS.map((unit) => {
                    const accent = isDark ? unit.accentDark : unit.accentLight;
                    return (
                      <button
                        key={unit.id}
                        type="button"
                        onClick={() => openUnit(unit)}
                        className="w-full min-h-[68px] rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-elevated)]/60 p-4 text-left flex items-center gap-3.5 transition shadow-sm"
                      >
                        <div
                          className="w-11 h-11 rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/70 flex items-center justify-center font-arabic text-xl font-bold shrink-0"
                          style={{ color: accent }}
                        >
                          {toArabicIndic(unit.unitNumber)}
                        </div>
                        <div className="flex-1 min-w-0 space-y-0.5">
                          <div className="flex items-center justify-between gap-2">
                            <span className="text-[11px] font-bold text-[var(--text-muted)]">
                              pp. {unit.pagesRange} · {unit.lessons.length}{' '}
                              {unit.lessons.length === 1 ? 'Lesson' : 'Lessons'}
                            </span>
                            <span
                              dir="rtl"
                              className="font-arabic text-base font-bold truncate"
                              style={{ color: accent }}
                            >
                              {unit.arabicTitle}
                            </span>
                          </div>
                          <h3 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)] leading-snug">
                            {pickLoc(unit.title, lang)}
                          </h3>
                          <p className="text-xs text-[var(--text-secondary)] leading-snug">
                            {pickLoc(unit.subtitle, lang)}
                          </p>
                        </div>
                        <ChevronRight className="w-5 h-5 text-[var(--text-muted)] shrink-0" />
                      </button>
                    );
                  })}
                </div>
              )}

              {activeUnit && !activeLessonEntry && (
                <div className="space-y-3">
                  <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-1">
                    <p
                      dir="rtl"
                      className="font-arabic text-xl font-bold text-[var(--emerald-primary)] text-right"
                    >
                      {activeUnit.arabicTitle}
                    </p>
                    <h3 className="text-base font-extrabold text-[var(--text-primary)]">
                      {pickLoc(activeUnit.title, lang)}
                    </h3>
                    <p className="text-xs text-[var(--text-secondary)]">
                      {pickLoc(activeUnit.subtitle, lang)}
                    </p>
                  </div>

                  <div className="space-y-2.5">
                    {activeUnit.lessons.map((lesson) => (
                      <button
                        key={lesson.id}
                        type="button"
                        onClick={() => setSelectedLessonId(lesson.id)}
                        className="w-full min-h-[60px] rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-elevated)]/60 p-4 text-left flex items-center gap-3 transition"
                      >
                        <div className="w-10 h-10 rounded-xl bg-[var(--emerald-soft)] text-[var(--emerald-primary)] flex items-center justify-center font-arabic text-lg font-bold shrink-0">
                          {toArabicIndic(lesson.lessonNumber)}
                        </div>
                        <div className="flex-1 min-w-0 space-y-0.5">
                          <div className="flex items-center justify-between gap-2">
                            <span className="text-[11px] font-bold text-[var(--text-muted)]">
                              p. {lesson.pagesRef}
                            </span>
                            <span
                              dir="rtl"
                              className="font-arabic text-sm font-bold text-[var(--emerald-primary)] truncate"
                            >
                              {lesson.arabicTitle}
                            </span>
                          </div>
                          <h4 className="text-sm font-extrabold text-[var(--text-primary)]">
                            {pickLoc(lesson.title, lang)}
                          </h4>
                          <p className="text-xs text-[var(--text-secondary)]">
                            {pickLoc(lesson.subtitle, lang)}
                          </p>
                        </div>
                        <ChevronRight className="w-5 h-5 text-[var(--text-muted)] shrink-0" />
                      </button>
                    ))}
                  </div>
                </div>
              )}

              {activeLessonEntry && (
                <div className="space-y-4">
                  <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-1.5 shadow-sm">
                    <div className="flex items-center justify-between gap-2 text-xs font-bold text-[var(--text-muted)]">
                      <span>
                        Unit {activeLessonEntry.unit.unitNumber} · Lesson{' '}
                        {activeLessonEntry.lesson.lessonNumber} (p.{' '}
                        {activeLessonEntry.lesson.pagesRef})
                      </span>
                      <span>
                        {activeLessonFlatIndex + 1} / {flatLessons.length}
                      </span>
                    </div>
                    <p
                      dir="rtl"
                      className="font-arabic text-2xl font-bold text-[var(--emerald-primary)] text-right leading-snug"
                    >
                      {activeLessonEntry.lesson.arabicTitle}
                    </p>
                    <h3 className="text-base sm:text-lg font-extrabold text-[var(--text-primary)]">
                      {pickLoc(activeLessonEntry.lesson.title, lang)}
                    </h3>
                    <p className="text-xs sm:text-sm text-[var(--text-secondary)]">
                      {pickLoc(activeLessonEntry.lesson.subtitle, lang)}
                    </p>
                  </div>

                  {activeLessonEntry.lesson.blocks.map((block, idx) => (
                    <TtqBlockView
                      key={`${activeLessonEntry.lesson.id}-${idx}`}
                      blockKey={`${activeLessonEntry.lesson.id}-${idx}`}
                      block={block}
                      lang={lang}
                      tajweedEnabled={settings.tajweedEnabled}
                      selectedLetters={selectedLetters}
                      onSelectLetter={(key, letterIdx) =>
                        setSelectedLetters((prev) => ({
                          ...prev,
                          [key]: letterIdx,
                        }))
                      }
                      onZoomDiagram={(diagram) => setZoomDiagram(diagram)}
                      onSelectRule={setInspectedRule}
                      ttqAudio={ttqAudio}
                    />
                  ))}

                  {/* Previous / Next Lesson Navigation */}
                  <div className="flex items-center justify-between gap-3 pt-2">
                    <button
                      type="button"
                      disabled={activeLessonFlatIndex <= 0}
                      onClick={() => openFlatLesson(activeLessonFlatIndex - 1)}
                      className="min-h-[44px] flex-1 inline-flex items-center justify-center gap-2 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2.5 text-xs sm:text-sm font-bold text-[var(--text-primary)] disabled:opacity-40 hover:bg-[var(--bg-elevated)]"
                    >
                      <ChevronLeft className="w-4 h-4 shrink-0" />
                      <span className="truncate">
                        {activeLessonFlatIndex > 0
                          ? pickLoc(
                              flatLessons[activeLessonFlatIndex - 1].lesson.title,
                              lang
                            )
                          : t.backLabel}
                      </span>
                    </button>
                    <button
                      type="button"
                      disabled={activeLessonFlatIndex >= flatLessons.length - 1}
                      onClick={() => openFlatLesson(activeLessonFlatIndex + 1)}
                      className="min-h-[44px] flex-1 inline-flex items-center justify-center gap-2 rounded-xl bg-emerald-700 px-3 py-2.5 text-xs sm:text-sm font-bold text-white disabled:opacity-40 hover:bg-emerald-800"
                    >
                      <span className="truncate">
                        {activeLessonFlatIndex < flatLessons.length - 1
                          ? pickLoc(
                              flatLessons[activeLessonFlatIndex + 1].lesson.title,
                              lang
                            )
                          : t.done}
                      </span>
                      <ChevronRight className="w-4 h-4 shrink-0" />
                    </button>
                  </div>
                </div>
              )}
            </div>
          )}

          {/* Card 4: Bordered RTL Grid Tajweed & Waqf Chart (Arabic + Malayalam Only) */}
          {activeCard === 'chart' && (
            <div className="space-y-5">
              {/* Combined All-Charts Download & Share Bar */}
              <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 shadow-sm flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                <div className="space-y-0.5">
                  <h3 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)] font-malayalam">
                    എല്ലാ തജ്‌വീദ് &amp; വഖ്ഫ് ചാർട്ടുകളും ഒന്നിച്ച്
                  </h3>
                  <p className="text-xs text-[var(--text-secondary)] font-malayalam">
                    അറബിയും മലയാളവും മാത്രമുള്ള പൂർണ്ണ പട്ടിക PDF ആയോ ഇമേജ് (PNG) ആയോ ഡൗൺലോഡ് ചെയ്യാം, ഷെയർ ചെയ്യാം.
                  </p>
                </div>
                <ChartExportButtons
                  target="all"
                  exportingKey={exportingKey}
                  onAction={handleChartExport}
                  variant="solid"
                />
              </div>

              {/* Tables 1 & 2: Noon Sakinah & Meem Sakinah */}
              {TAJWEED_RULE_CHART_TABLES.map((table) => (
                <div
                  key={table.id}
                  className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] overflow-hidden shadow-sm"
                >
                  <div className="bg-emerald-800 text-white px-4 py-3.5 space-y-2.5">
                    <div className="text-center space-y-1">
                      <p
                        dir="rtl"
                        className="font-arabic text-xl sm:text-2xl font-bold leading-snug"
                      >
                        {table.titleAr}
                      </p>
                      <p
                        dir="rtl"
                        className="font-arabi-malayalam text-base sm:text-lg font-semibold text-emerald-100 leading-relaxed"
                      >
                        {table.titleArabiMl}
                      </p>
                      <p className="text-xs sm:text-sm font-semibold text-emerald-100/90 font-malayalam">
                        {table.titleMl}
                      </p>
                    </div>
                    <div className="flex justify-center pt-1 border-t border-white/15">
                      <ChartExportButtons
                        target={table.id}
                        exportingKey={exportingKey}
                        onAction={handleChartExport}
                        variant="banner"
                      />
                    </div>
                  </div>

                  <table
                    dir="rtl"
                    className="w-full border-collapse table-fixed text-center"
                  >
                    <colgroup>
                      <col className="w-9 sm:w-11" />
                      <col className="w-[33%]" />
                      <col className="w-[27%]" />
                      <col className="w-auto" />
                    </colgroup>
                    <thead>
                      <tr className="bg-[var(--bg-elevated)] text-[var(--emerald-primary)]">
                        <th className="border border-[var(--border-color)] py-2.5 px-1 text-xs font-extrabold tabular-nums">
                          #
                        </th>
                        <th className="border border-[var(--border-color)] py-2 px-1.5 space-y-0.5">
                          <span className="block font-arabi-malayalam text-sm sm:text-base font-bold">
                            {TAJWEED_CHART_COLUMNS.ruleColArabiMl}
                          </span>
                          <span className="block font-malayalam text-[11px] sm:text-xs font-bold text-[var(--text-secondary)]">
                            {TAJWEED_CHART_COLUMNS.ruleMl}
                          </span>
                        </th>
                        <th className="border border-[var(--border-color)] py-2 px-1.5 space-y-0.5">
                          <span className="block font-arabi-malayalam text-sm sm:text-base font-bold">
                            {TAJWEED_CHART_COLUMNS.lettersColArabiMl}
                          </span>
                          <span className="block font-malayalam text-[11px] sm:text-xs font-bold text-[var(--text-secondary)]">
                            {TAJWEED_CHART_COLUMNS.lettersMl}
                          </span>
                        </th>
                        <th className="border border-[var(--border-color)] py-2 px-1.5 space-y-0.5">
                          <span className="block font-arabi-malayalam text-sm sm:text-base font-bold">
                            {TAJWEED_CHART_COLUMNS.examplesColArabiMl}
                          </span>
                          <span className="block font-malayalam text-[11px] sm:text-xs font-bold text-[var(--text-secondary)]">
                            {TAJWEED_CHART_COLUMNS.examplesMl}
                          </span>
                        </th>
                      </tr>
                    </thead>
                    <tbody>
                      {table.rows.map((row, rowIdx) => (
                        <tr
                          key={`${table.id}-${row.index}`}
                          className={
                            rowIdx % 2 === 1
                              ? 'bg-[var(--bg-elevated)]/40'
                              : 'bg-[var(--bg-card)]'
                          }
                        >
                          <td className="border border-[var(--border-color)] py-3 px-1 align-middle font-arabic text-base sm:text-lg font-extrabold text-[var(--emerald-primary)] tabular-nums">
                            {toArabicIndic(row.index)}
                          </td>
                          <td className="border border-[var(--border-color)] py-3 px-2 align-middle space-y-1">
                            <p className="font-arabic text-lg sm:text-xl font-bold text-[var(--emerald-primary)] leading-snug break-words">
                              {row.ruleAr}
                            </p>
                            <p className="font-arabi-malayalam text-sm sm:text-base font-medium text-[var(--text-primary)] leading-relaxed break-words">
                              {row.ruleArabiMl}
                            </p>
                            <p className="text-[11px] sm:text-xs text-[var(--text-secondary)] font-malayalam font-medium leading-snug break-words">
                              {row.ruleMl}
                            </p>
                          </td>
                          <td className="border border-[var(--border-color)] py-3 px-1.5 align-middle space-y-1">
                            <p className="font-arabic text-base sm:text-xl font-bold text-[var(--text-primary)] leading-relaxed break-words">
                              {row.letters}
                            </p>
                            {row.lettersNoteArabiMl && (
                              <p className="font-arabi-malayalam text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed break-words">
                                {row.lettersNoteArabiMl}
                              </p>
                            )}
                            {row.lettersNoteMl && (
                              <p className="text-[11px] sm:text-xs text-[var(--text-secondary)] font-malayalam leading-snug">
                                {row.lettersNoteMl}
                              </p>
                            )}
                          </td>
                          <td className="border border-[var(--border-color)] py-3 px-1.5 align-middle space-y-1.5">
                            {row.examples.map((ex, i) => (
                              <p
                                key={i}
                                className="font-arabic text-base sm:text-xl font-bold text-[var(--emerald-primary)] leading-relaxed break-words"
                              >
                                {ex}
                              </p>
                            ))}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              ))}

              {/* Table 3: Waqf Signs */}
              <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] overflow-hidden shadow-sm">
                <div className="bg-emerald-800 text-white px-4 py-3.5 space-y-2.5">
                  <div className="text-center space-y-1">
                    <p
                      dir="rtl"
                      className="font-arabic text-xl sm:text-2xl font-bold leading-snug"
                    >
                      {TAJWEED_CHART_COLUMNS.waqfTitleAr}
                    </p>
                    <p
                      dir="rtl"
                      className="font-arabi-malayalam text-base sm:text-lg font-semibold text-emerald-100 leading-relaxed"
                    >
                      {TAJWEED_CHART_COLUMNS.waqfTitleArabiMl}
                    </p>
                    <p className="text-xs sm:text-sm font-semibold text-emerald-100/90 font-malayalam">
                      {TAJWEED_CHART_COLUMNS.waqfTitleMl}
                    </p>
                  </div>
                  <div className="flex justify-center pt-1 border-t border-white/15">
                    <ChartExportButtons
                      target="waqf"
                      exportingKey={exportingKey}
                      onAction={handleChartExport}
                      variant="banner"
                    />
                  </div>
                </div>

                <table
                  dir="rtl"
                  className="w-full border-collapse table-fixed text-center"
                >
                  <colgroup>
                    <col className="w-[62px] sm:w-[76px]" />
                    <col className="w-[33%]" />
                    <col className="w-auto" />
                  </colgroup>
                  <thead>
                    <tr className="bg-[var(--bg-elevated)] text-[var(--emerald-primary)]">
                      <th className="border border-[var(--border-color)] py-2 px-1 space-y-0.5">
                        <span className="block font-arabic text-sm sm:text-base font-bold">
                          •
                        </span>
                        <span className="block font-malayalam text-[11px] sm:text-xs font-bold text-[var(--text-secondary)]">
                          {TAJWEED_CHART_COLUMNS.waqfSignMl}
                        </span>
                      </th>
                      <th className="border border-[var(--border-color)] py-2 px-1.5 space-y-0.5">
                        <span className="block font-arabi-malayalam text-sm sm:text-base font-bold">
                          {TAJWEED_CHART_COLUMNS.waqfSignColArabiMl}
                        </span>
                        <span className="block font-malayalam text-[11px] sm:text-xs font-bold text-[var(--text-secondary)]">
                          {TAJWEED_CHART_COLUMNS.waqfNameMl}
                        </span>
                      </th>
                      <th className="border border-[var(--border-color)] py-2 px-1.5 space-y-0.5">
                        <span className="block font-arabi-malayalam text-sm sm:text-base font-bold">
                          {TAJWEED_CHART_COLUMNS.waqfMeaningColArabiMl}
                        </span>
                        <span className="block font-malayalam text-[11px] sm:text-xs font-bold text-[var(--text-secondary)]">
                          {TAJWEED_CHART_COLUMNS.waqfMeaningMl}
                        </span>
                      </th>
                    </tr>
                  </thead>
                  <tbody>
                    {WAQF_CHART_ROWS.map((row, rowIdx) => (
                      <tr
                        key={row.sign}
                        className={
                          rowIdx % 2 === 1
                            ? 'bg-[var(--bg-elevated)]/40'
                            : 'bg-[var(--bg-card)]'
                        }
                      >
                        <td className="border border-[var(--border-color)] py-3 px-1 align-middle font-arabic text-xl sm:text-2xl font-bold text-[var(--emerald-primary)]">
                          {row.sign}
                        </td>
                        <td className="border border-[var(--border-color)] py-3 px-2 align-middle">
                          <p className="font-arabic text-base sm:text-lg font-bold text-[var(--emerald-primary)] leading-snug break-words">
                            {row.nameAr}
                          </p>
                        </td>
                        <td className="border border-[var(--border-color)] py-3 px-2 align-middle space-y-1">
                          <p className="font-arabi-malayalam text-sm sm:text-base font-medium text-[var(--text-primary)] leading-relaxed break-words">
                            {row.meaningArabiMl}
                          </p>
                          <p className="text-[11px] sm:text-xs text-[var(--text-secondary)] font-malayalam font-medium leading-snug break-words">
                            {row.meaningMl}
                          </p>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* Card 5: Makharij Photo Atlas & Comparison */}
          {activeCard === 'makharij_atlas' && (
            <MakharijAtlasView
              lang={lang}
              onZoomDiagram={(diagram) => setZoomDiagram(diagram)}
            />
          )}
        </>
      )}

      <TajweedRuleModal
        ruleMeta={inspectedRule}
        onClose={() => setInspectedRule(null)}
      />

      {/* Diagram Zoom Lightbox Modal */}
      {zoomDiagram && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4"
          onClick={() => setZoomDiagram(null)}
        >
          <div
            className="w-full max-w-2xl rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3 shadow-2xl"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between gap-3">
              <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
                {zoomDiagram.title}
              </h4>
              <button
                type="button"
                onClick={() => setZoomDiagram(null)}
                className="min-h-[44px] min-w-[44px] rounded-xl flex items-center justify-center hover:bg-[var(--bg-elevated)]"
                aria-label="Close"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
            <div className="rounded-xl bg-white p-2 overflow-auto max-h-[70vh]">
              <Image
                src={zoomDiagram.assetPath}
                alt={zoomDiagram.title}
                width={1000}
                height={700}
                referrerPolicy="no-referrer"
                className="w-full h-auto rounded-lg object-contain"
              />
            </div>
            <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
              {zoomDiagram.caption}
            </p>
          </div>
        </div>
      )}
    </div>
  );
}

function BriefGuideBlockView({
  block,
  lang,
  t,
}: {
  block: TajweedPrimerBlock;
  lang: 'en' | 'ml' | 'ar';
  t: ReturnType<typeof useIbadia>['t'];
}) {
  switch (block.kind) {
    case 'paragraph':
      return (
        <div className="space-y-1.5">
          {block.heading && (
            <h4 className="text-sm font-extrabold text-[var(--emerald-primary)]">
              {pickLoc(block.heading, lang)}
            </h4>
          )}
          <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed whitespace-pre-line">
            {pickLoc(block.body, lang)}
          </p>
        </div>
      );

    case 'callout':
      return (
        <div
          className={`rounded-xl border p-3.5 space-y-2 ${
            block.isWarning
              ? 'border-amber-500/40 bg-amber-500/5'
              : 'border-[var(--border-color)] bg-[var(--bg-elevated)]/60'
          }`}
        >
          <h4 className="text-xs sm:text-sm font-extrabold text-[var(--text-primary)]">
            {pickLoc(block.title, lang)}
          </h4>
          <ul className="space-y-1.5">
            {block.points.map((pt, i) => (
              <li
                key={i}
                className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed flex items-start gap-2"
              >
                <span className="text-[var(--emerald-primary)] font-bold">•</span>
                <span>{pickLoc(pt, lang)}</span>
              </li>
            ))}
          </ul>
        </div>
      );

    case 'ruleGroup':
      return (
        <div className="space-y-2.5">
          <h4 className="text-sm font-extrabold text-[var(--emerald-primary)]">
            {pickLoc(block.title, lang)}
          </h4>
          <div className="space-y-2">
            {block.items.map((item, i) => (
              <div
                key={i}
                className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/45 p-3 space-y-1.5"
              >
                <div className="flex items-center justify-between gap-2 flex-wrap">
                  {item.label && (
                    <span className="text-xs sm:text-sm font-bold text-[var(--text-primary)]">
                      {pickLoc(item.label, lang)}
                    </span>
                  )}
                  {item.badgeAr && (
                    <span
                      dir="rtl"
                      className="font-arabic text-base sm:text-lg font-bold text-[var(--emerald-primary)]"
                    >
                      {item.badgeAr}
                    </span>
                  )}
                </div>
                <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
                  {pickLoc(item.description, lang)}
                </p>
                {item.examplesAr && item.examplesAr.length > 0 && (
                  <p
                    dir="rtl"
                    className="font-arabic text-base sm:text-lg font-bold text-[var(--emerald-primary)] leading-relaxed pt-1"
                  >
                    {item.examplesAr.join('   ·   ')}
                  </p>
                )}
              </div>
            ))}
          </div>
        </div>
      );

    case 'makharijTable':
      return (
        <div className="space-y-2">
          {block.caption && (
            <p className="text-xs font-bold text-[var(--text-muted)]">
              {pickLoc(block.caption, lang)}
            </p>
          )}
          <div className="rounded-xl border border-[var(--border-color)] overflow-hidden">
            <table className="w-full border-collapse table-fixed">
              <colgroup>
                <col className="w-14" />
                <col className="w-auto" />
                <col className="w-24 sm:w-28" />
              </colgroup>
              <thead>
                <tr className="bg-[var(--bg-elevated)] text-[var(--emerald-primary)] text-xs font-extrabold">
                  <th className="border border-[var(--border-color)] py-2 px-1.5 text-center">
                    {t.tajweedLetterCol}
                  </th>
                  <th className="border border-[var(--border-color)] py-2 px-2 text-left">
                    {t.tajweedArticulationCol}
                  </th>
                  <th className="border border-[var(--border-color)] py-2 px-1.5 text-center">
                    {t.tajweedExampleCol}
                  </th>
                </tr>
              </thead>
              <tbody>
                {block.rows.map((row, i) => (
                  <tr
                    key={`${row.letterAr}-${i}`}
                    className={
                      i % 2 === 1
                        ? 'bg-[var(--bg-elevated)]/35'
                        : 'bg-[var(--bg-card)]'
                    }
                  >
                    <td
                      dir="rtl"
                      className="border border-[var(--border-color)] py-2 px-1.5 text-center font-arabic text-lg font-bold text-[var(--emerald-primary)]"
                    >
                      {row.letterAr}
                    </td>
                    <td className="border border-[var(--border-color)] py-2 px-2 text-xs text-[var(--text-secondary)] leading-snug">
                      {pickLoc(row.articulation, lang)}
                    </td>
                    <td
                      dir="rtl"
                      className="border border-[var(--border-color)] py-2 px-1.5 text-center font-arabic text-sm sm:text-base font-bold text-[var(--text-primary)]"
                    >
                      {row.exampleAr}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      );

    case 'waqfTable':
      return (
        <div className="space-y-2">
          {block.caption && (
            <p className="text-xs font-bold text-[var(--text-muted)]">
              {pickLoc(block.caption, lang)}
            </p>
          )}
          <div className="rounded-xl border border-[var(--border-color)] overflow-hidden">
            <table className="w-full border-collapse table-fixed">
              <colgroup>
                <col className="w-16" />
                <col className="w-auto" />
              </colgroup>
              <thead>
                <tr className="bg-[var(--bg-elevated)] text-[var(--emerald-primary)] text-xs font-extrabold">
                  <th className="border border-[var(--border-color)] py-2 px-1.5 text-center">
                    {t.tajweedSignCol}
                  </th>
                  <th className="border border-[var(--border-color)] py-2 px-2 text-left">
                    {t.tajweedMeaningCol}
                  </th>
                </tr>
              </thead>
              <tbody>
                {block.rows.map((row, i) => (
                  <tr
                    key={`${row.symbolAr}-${i}`}
                    className={
                      i % 2 === 1
                        ? 'bg-[var(--bg-elevated)]/35'
                        : 'bg-[var(--bg-card)]'
                    }
                  >
                    <td
                      dir="rtl"
                      className="border border-[var(--border-color)] py-2 px-1.5 text-center font-arabic text-lg font-bold text-[var(--emerald-primary)]"
                    >
                      {row.symbolAr}
                    </td>
                    <td className="border border-[var(--border-color)] py-2 px-2 space-y-0.5">
                      <p className="text-xs font-bold text-[var(--text-primary)]">
                        {pickLoc(row.label, lang)}
                      </p>
                      <p className="text-xs text-[var(--text-secondary)] leading-snug">
                        {pickLoc(row.meaning, lang)}
                      </p>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      );
  }
}

function TtqAudioButton({
  audioKey,
  activeKey,
  isLoading,
  label,
  onClick,
}: {
  audioKey: string;
  activeKey: string | null;
  isLoading: boolean;
  label?: string;
  onClick: () => void;
}) {
  const isThis = activeKey === audioKey;
  const isBusy = isThis && isLoading;
  return (
    <button
      type="button"
      onClick={onClick}
      aria-label={label ?? 'Listen'}
      className={`min-h-[40px] min-w-[40px] inline-flex items-center justify-center gap-1.5 rounded-xl border px-2.5 py-1.5 text-xs font-bold transition shrink-0 ${
        isThis
          ? 'bg-emerald-700 text-white border-emerald-700'
          : 'border-[var(--border-color)] bg-[var(--bg-card)] text-[var(--emerald-primary)] hover:bg-[var(--bg-elevated)]'
      }`}
    >
      {isBusy ? (
        <Loader2 className="w-3.5 h-3.5 animate-spin shrink-0" />
      ) : isThis ? (
        <Square className="w-3 h-3 fill-current shrink-0" />
      ) : (
        <Volume2 className="w-3.5 h-3.5 shrink-0" />
      )}
      {label && <span>{label}</span>}
    </button>
  );
}

function TtqBlockView({
  blockKey,
  block,
  lang,
  tajweedEnabled,
  selectedLetters,
  onSelectLetter,
  onZoomDiagram,
  onSelectRule,
  ttqAudio,
}: {
  blockKey: string;
  block: TtqBlock;
  lang: 'en' | 'ml' | 'ar';
  tajweedEnabled: boolean;
  selectedLetters: Record<string, number>;
  onSelectLetter: (key: string, idx: number) => void;
  onZoomDiagram: (diagram: {
    assetPath: string;
    title: string;
    caption: string;
  }) => void;
  onSelectRule: (meta: TajweedRuleMeta) => void;
  ttqAudio: ReturnType<typeof useTtqAudio>;
}) {
  switch (block.kind) {
    case 'intro':
      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-2.5">
          <h4 className="text-sm sm:text-base font-extrabold text-[var(--emerald-primary)]">
            {pickLoc(block.heading, lang)}
          </h4>
          <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed whitespace-pre-line">
            {pickLoc(block.body, lang)}
          </p>
          {block.highlightAr && (
            <div className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 p-3 flex items-center justify-between gap-3">
              <div
                dir="rtl"
                className="flex-1 text-center font-arabic text-lg sm:text-xl font-bold text-[var(--emerald-primary)] leading-loose"
              >
                {block.highlightAr}
              </div>
              <TtqAudioButton
                audioKey={`${blockKey}-intro`}
                activeKey={ttqAudio.activeKey}
                isLoading={ttqAudio.isLoading}
                onClick={() =>
                  ttqAudio.playArabicText(`${blockKey}-intro`, block.highlightAr!)
                }
              />
            </div>
          )}
        </div>
      );

    case 'diagram': {
      const title = pickLoc(block.title, lang);
      const caption = pickLoc(block.caption, lang);
      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
              {title}
            </h4>
            <button
              type="button"
              onClick={() =>
                onZoomDiagram({
                  assetPath: block.assetPath,
                  title,
                  caption,
                })
              }
              className="min-h-[44px] min-w-[44px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/70 flex items-center justify-center text-[var(--emerald-primary)] shrink-0"
              aria-label="Zoom diagram"
            >
              <ZoomIn className="w-4 h-4" />
            </button>
          </div>

          <button
            type="button"
            onClick={() =>
              onZoomDiagram({
                assetPath: block.assetPath,
                title,
                caption,
              })
            }
            className="w-full rounded-xl border border-[var(--border-color)] bg-white p-2 overflow-hidden block"
          >
            <Image
              src={block.assetPath}
              alt={title}
              width={900}
              height={600}
              referrerPolicy="no-referrer"
              className="w-full h-auto max-h-72 object-contain mx-auto"
            />
          </button>

          <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
            {caption}
          </p>

          {block.labels && block.labels.length > 0 && (
            <ul className="space-y-1 border-t border-[var(--border-color)] pt-2.5">
              {block.labels.map((lbl, i) => (
                <li
                  key={i}
                  className="text-xs text-[var(--text-secondary)] flex items-start gap-2"
                >
                  <span className="text-[var(--emerald-primary)] font-bold">
                    •
                  </span>
                  <span>{pickLoc(lbl, lang)}</span>
                </li>
              ))}
            </ul>
          )}
        </div>
      );
    }

    case 'letterGrid': {
      const activeIdx = selectedLetters[blockKey] ?? 0;
      const activeLetter = block.letters[activeIdx] ?? block.letters[0];

      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3">
          <div className="space-y-0.5">
            <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
              {pickLoc(block.title, lang)}
            </h4>
            {block.subtitle && (
              <p className="text-xs text-[var(--text-muted)]">
                {pickLoc(block.subtitle, lang)}
              </p>
            )}
          </div>

          <div dir="rtl" className="grid grid-cols-5 sm:grid-cols-7 gap-2">
            {block.letters.map((entry, idx) => {
              const isSelected = idx === activeIdx;
              const toneClass =
                entry.tone === 'heavy'
                  ? 'border-amber-600/40'
                  : entry.tone === 'conditional'
                  ? 'border-sky-600/40'
                  : 'border-[var(--border-color)]';

              return (
                <button
                  key={`${entry.letterAr}-${idx}`}
                  type="button"
                  onClick={() => onSelectLetter(blockKey, idx)}
                  className={`min-h-[46px] rounded-xl border px-1.5 py-1 flex flex-col items-center justify-center transition ${
                    isSelected
                      ? 'bg-emerald-700 text-white border-emerald-700 shadow-sm'
                      : `bg-[var(--bg-elevated)]/60 text-[var(--text-primary)] ${toneClass} hover:bg-[var(--bg-elevated)]`
                  }`}
                >
                  <span className="font-arabic text-xl font-bold leading-none">
                    {entry.letterAr}
                  </span>
                  <span
                    className={`font-arabic text-[10px] leading-tight mt-0.5 ${
                      isSelected ? 'text-emerald-100' : 'text-[var(--text-muted)]'
                    }`}
                  >
                    {entry.nameAr}
                  </span>
                </button>
              );
            })}
          </div>

          {activeLetter && (
            <div className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 p-3 space-y-2">
              <div className="flex items-center justify-between gap-2 flex-wrap">
                <span className="text-xs font-extrabold text-[var(--emerald-primary)]">
                  {pickLoc(activeLetter.category, lang)} ·{' '}
                  {activeLetter.tone.toUpperCase()}
                </span>
                <div className="flex items-center gap-2">
                  <span
                    dir="rtl"
                    className="font-arabic text-xl font-bold text-[var(--emerald-primary)]"
                  >
                    {activeLetter.letterAr} — {activeLetter.nameAr}
                  </span>
                  <TtqAudioButton
                    audioKey={`${blockKey}-letter-${activeIdx}`}
                    activeKey={ttqAudio.activeKey}
                    isLoading={ttqAudio.isLoading}
                    label={lang === 'ml' ? 'കേൾക്കുക' : 'Listen'}
                    onClick={() =>
                      ttqAudio.playArabicText(
                        `${blockKey}-letter-${activeIdx}`,
                        `${activeLetter.nameAr}، ${activeLetter.exampleAr}`
                      )
                    }
                  />
                </div>
              </div>
              <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
                {pickLoc(activeLetter.note, lang)}
              </p>
              <div className="flex items-center justify-between gap-2 pt-1">
                <TtqAudioButton
                  audioKey={`${blockKey}-letter-ex-${activeIdx}`}
                  activeKey={ttqAudio.activeKey}
                  isLoading={ttqAudio.isLoading}
                  onClick={() =>
                    ttqAudio.playArabicText(
                      `${blockKey}-letter-ex-${activeIdx}`,
                      activeLetter.exampleAr
                    )
                  }
                />
                <p
                  dir="rtl"
                  className="font-arabic text-lg font-bold text-[var(--text-primary)] text-right flex-1"
                >
                  {activeLetter.exampleAr}
                </p>
              </div>
            </div>
          )}
        </div>
      );
    }

    case 'comparison':
      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] overflow-hidden">
          <div className="px-4 py-3 border-b border-[var(--border-color)] bg-[var(--bg-elevated)]/50">
            <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
              {pickLoc(block.title, lang)}
            </h4>
          </div>
          <table className="w-full border-collapse table-fixed">
            <colgroup>
              <col className="w-[28%]" />
              <col className="w-[36%]" />
              <col className="w-[36%]" />
            </colgroup>
            <thead>
              <tr className="bg-[var(--bg-elevated)] text-xs font-extrabold text-[var(--emerald-primary)]">
                <th className="border border-[var(--border-color)] py-2 px-2 text-left">
                  #
                </th>
                <th className="border border-[var(--border-color)] py-2 px-2 text-left">
                  {pickLoc(block.leftTitle, lang)}
                </th>
                <th className="border border-[var(--border-color)] py-2 px-2 text-left">
                  {pickLoc(block.rightTitle, lang)}
                </th>
              </tr>
            </thead>
            <tbody>
              {block.rows.map((row, idx) => (
                <tr
                  key={idx}
                  className={
                    idx % 2 === 1
                      ? 'bg-[var(--bg-elevated)]/35'
                      : 'bg-[var(--bg-card)]'
                  }
                >
                  <td className="border border-[var(--border-color)] py-2.5 px-2 text-xs font-bold text-[var(--text-primary)] align-top">
                    {pickLoc(row.aspect, lang)}
                  </td>
                  <td className="border border-[var(--border-color)] py-2.5 px-2 text-xs text-[var(--text-secondary)] align-top space-y-1">
                    {row.leftAr && (
                      <p
                        dir="rtl"
                        className="font-arabic text-base font-bold text-[var(--emerald-primary)] text-right"
                      >
                        {row.leftAr}
                      </p>
                    )}
                    <p className="leading-snug">{pickLoc(row.leftValue, lang)}</p>
                  </td>
                  <td className="border border-[var(--border-color)] py-2.5 px-2 text-xs text-[var(--text-secondary)] align-top space-y-1">
                    {row.rightAr && (
                      <p
                        dir="rtl"
                        className="font-arabic text-base font-bold text-[var(--emerald-primary)] text-right"
                      >
                        {row.rightAr}
                      </p>
                    )}
                    <p className="leading-snug">
                      {pickLoc(row.rightValue, lang)}
                    </p>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      );

    case 'ruleList':
      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3">
          <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
            {pickLoc(block.title, lang)}
          </h4>
          <div className="space-y-2.5">
            {block.items.map((item, idx) => (
              <div
                key={idx}
                className={`rounded-xl border p-3 space-y-1.5 ${
                  item.isWarning
                    ? 'border-amber-500/40 bg-amber-500/5'
                    : 'border-[var(--border-color)] bg-[var(--bg-elevated)]/45'
                }`}
              >
                <div className="flex items-center justify-between gap-2 flex-wrap">
                  <span className="text-xs sm:text-sm font-extrabold text-[var(--text-primary)]">
                    {pickLoc(item.title, lang)}
                  </span>
                  {item.badgeAr && (
                    <span
                      dir="rtl"
                      className="font-arabic text-base sm:text-lg font-bold text-[var(--emerald-primary)]"
                    >
                      {item.badgeAr}
                    </span>
                  )}
                </div>
                <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
                  {pickLoc(item.detail, lang)}
                </p>
                {item.examplesAr && item.examplesAr.length > 0 && (
                  <div className="flex items-center justify-between gap-2 pt-1">
                    <TtqAudioButton
                      audioKey={`${blockKey}-rule-${idx}`}
                      activeKey={ttqAudio.activeKey}
                      isLoading={ttqAudio.isLoading}
                      onClick={() =>
                        ttqAudio.playArabicText(
                          `${blockKey}-rule-${idx}`,
                          item.examplesAr!.join(' ، ')
                        )
                      }
                    />
                    <p
                      dir="rtl"
                      className="font-arabic text-base sm:text-lg font-bold text-[var(--emerald-primary)] leading-relaxed text-right flex-1"
                    >
                      {item.examplesAr.join('   ·   ')}
                    </p>
                  </div>
                )}
              </div>
            ))}
          </div>
        </div>
      );

    case 'poem':
      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h4 className="text-sm sm:text-base font-extrabold text-[var(--emerald-primary)]">
              {pickLoc(block.title, lang)}
            </h4>
            <TtqAudioButton
              audioKey={`${blockKey}-poem`}
              activeKey={ttqAudio.activeKey}
              isLoading={ttqAudio.isLoading}
              label={lang === 'ml' ? 'കേൾക്കുക' : 'Listen'}
              onClick={() =>
                ttqAudio.playArabicText(`${blockKey}-poem`, block.linesAr.join(' '))
              }
            />
          </div>
          <div
            dir="rtl"
            className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 p-3.5 text-center space-y-1.5"
          >
            {block.linesAr.map((line, idx) => (
              <p
                key={idx}
                className="font-arabic text-lg sm:text-xl font-bold text-[var(--text-primary)] leading-loose"
              >
                {line}
              </p>
            ))}
          </div>
          <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
            {pickLoc(block.meaning, lang)}
          </p>
        </div>
      );

    case 'ayahExamples':
      return (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3">
          <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
            {pickLoc(block.title, lang)}
          </h4>
          <div className="space-y-2.5">
            {block.examples.map((ex, idx) => {
              const ref = parseSurahAyahRef(ex.surahRef.en);
              const exKey = `${blockKey}-ayah-${idx}`;
              return (
                <div
                  key={idx}
                  className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/45 p-3.5 space-y-2"
                >
                  <div className="flex items-center justify-between gap-2">
                    <p className="text-[11px] font-bold text-[var(--emerald-primary)]">
                      {pickLoc(ex.surahRef, lang)}
                    </p>
                    <TtqAudioButton
                      audioKey={exKey}
                      activeKey={ttqAudio.activeKey}
                      isLoading={ttqAudio.isLoading}
                      label={lang === 'ml' ? 'പാരായണം കേൾക്കുക' : 'Recite'}
                      onClick={() => {
                        if (ref) {
                          void ttqAudio.playAyah(exKey, ref.surah, ref.ayah);
                        } else {
                          ttqAudio.playArabicText(exKey, ex.arabicText);
                        }
                      }}
                    />
                  </div>
                  <div
                    dir="rtl"
                    className="font-arabic text-xl sm:text-2xl leading-[2.0] text-right text-[var(--text-primary)]"
                  >
                    <TajweedText
                      text={ex.arabicText}
                      enabled={tajweedEnabled}
                      onSelectRule={onSelectRule}
                    />
                  </div>
                  <p className="text-xs text-[var(--text-secondary)] leading-relaxed">
                    {pickLoc(ex.ruleNote, lang)}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      );
  }
}

function ChartExportButtons({
  target,
  exportingKey,
  onAction,
  variant,
}: {
  target: TajweedChartExportTarget;
  exportingKey: string | null;
  onAction: (
    target: TajweedChartExportTarget,
    format: TajweedChartExportFormat,
    share: boolean
  ) => void;
  variant: 'solid' | 'banner';
}) {
  const isBusy = exportingKey !== null;
  const btnClass =
    variant === 'banner'
      ? 'min-h-[40px] inline-flex items-center gap-1.5 rounded-lg border border-white/25 bg-white/10 hover:bg-white/20 px-2.5 py-1.5 text-xs font-bold text-white transition disabled:opacity-50 whitespace-nowrap shrink-0'
      : 'min-h-[40px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/80 hover:bg-emerald-700 hover:text-white hover:border-emerald-700 px-3 py-1.5 text-xs font-bold text-[var(--text-primary)] transition disabled:opacity-50 whitespace-nowrap shrink-0';

  const isActive = (format: TajweedChartExportFormat, share: boolean) =>
    exportingKey === `${target}-${format}-${share ? 'share' : 'dl'}`;

  return (
    <div className="flex flex-wrap items-center gap-2">
      <button
        type="button"
        disabled={isBusy}
        onClick={() => onAction(target, 'png', false)}
        className={btnClass}
      >
        {isActive('png', false) ? (
          <Loader2 className="w-3.5 h-3.5 animate-spin shrink-0" />
        ) : (
          <ImageIcon className="w-3.5 h-3.5 shrink-0" />
        )}
        <Download className="w-3 h-3 shrink-0" />
        <span>PNG</span>
      </button>

      <button
        type="button"
        disabled={isBusy}
        onClick={() => onAction(target, 'pdf', false)}
        className={btnClass}
      >
        {isActive('pdf', false) ? (
          <Loader2 className="w-3.5 h-3.5 animate-spin shrink-0" />
        ) : (
          <FileText className="w-3.5 h-3.5 shrink-0" />
        )}
        <Download className="w-3 h-3 shrink-0" />
        <span>PDF</span>
      </button>

      <button
        type="button"
        disabled={isBusy}
        onClick={() => onAction(target, 'png', true)}
        className={btnClass}
      >
        {isActive('png', true) ? (
          <Loader2 className="w-3.5 h-3.5 animate-spin shrink-0" />
        ) : (
          <Share2 className="w-3.5 h-3.5 shrink-0" />
        )}
        <span>Share PNG</span>
      </button>

      <button
        type="button"
        disabled={isBusy}
        onClick={() => onAction(target, 'pdf', true)}
        className={btnClass}
      >
        {isActive('pdf', true) ? (
          <Loader2 className="w-3.5 h-3.5 animate-spin shrink-0" />
        ) : (
          <Share2 className="w-3.5 h-3.5 shrink-0" />
        )}
        <span>Share PDF</span>
      </button>
    </div>
  );
}

