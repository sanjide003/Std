'use client';

import React, { useMemo, useState } from 'react';
import Image from 'next/image';
import {
  AlertTriangle,
  ArrowDownRight,
  ArrowLeftRight,
  ArrowUpRight,
  Loader2,
  SlidersHorizontal,
  Square,
  Volume2,
  ZoomIn,
} from 'lucide-react';
import {
  MAKHARIJ_ATLAS_ENTRIES,
  MAKHARIJ_COMPARISON_GROUPS,
  MAKHRAJ_ZONES_META,
  type MakharijAtlasEntry,
  type MakharijComparisonGroup,
  type MakhrajWeight,
  type MakhrajZone,
} from '@/data/makharijAtlas';
import { useIbadia } from '@/context/IbadiaProvider';
import { useTtqAudio } from '@/lib/ttqAudio';

type AtlasMode = 'letters' | 'compare';
type OrderMode = 'makhraj' | 'alphabetical';

interface MakharijAtlasViewProps {
  lang: 'en' | 'ml' | 'ar';
  onZoomDiagram: (diagram: {
    assetPath: string;
    title: string;
    caption: string;
  }) => void;
}

function pickText(loc: { ml: string; en: string }, lang: 'en' | 'ml' | 'ar'): string {
  return lang === 'ml' || lang === 'ar' ? loc.ml : loc.en;
}

function WeightBadge({
  weight,
  lang,
}: {
  weight: MakhrajWeight;
  lang: 'en' | 'ml' | 'ar';
}) {
  const isMl = lang === 'ml' || lang === 'ar';
  if (weight === 'heavy') {
    return (
      <span className="inline-flex items-center gap-1 text-xs font-bold text-rose-700 dark:text-rose-300 whitespace-nowrap">
        <ArrowUpRight className="w-3.5 h-3.5 shrink-0" />
        <span>{isMl ? 'എപ്പോഴും കനം (തഫ്ഖീം)' : 'Always Heavy'}</span>
      </span>
    );
  }
  if (weight === 'conditional') {
    return (
      <span className="inline-flex items-center gap-1 text-xs font-bold text-amber-700 dark:text-amber-300 whitespace-nowrap">
        <SlidersHorizontal className="w-3.5 h-3.5 shrink-0" />
        <span>{isMl ? 'സന്ദർഭാനുസൃതം' : 'Conditional Weight'}</span>
      </span>
    );
  }
  return (
    <span className="inline-flex items-center gap-1 text-xs font-bold text-emerald-700 dark:text-emerald-300 whitespace-nowrap">
      <ArrowDownRight className="w-3.5 h-3.5 shrink-0" />
      <span>{isMl ? 'എപ്പോഴും നേർമ (തർഖീഖ്)' : 'Always Light'}</span>
    </span>
  );
}

function DiagramFrame({
  src,
  alt,
  fallbackLetter,
  onClick,
}: {
  src: string;
  alt: string;
  fallbackLetter: string;
  onClick: () => void;
}) {
  const [failed, setFailed] = useState(false);

  if (failed) {
    return (
      <div className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 p-6 flex flex-col items-center justify-center text-center min-h-[200px] gap-2">
        <span dir="rtl" className="font-arabic text-5xl font-bold text-[var(--emerald-primary)]">
          {fallbackLetter}
        </span>
        <span className="text-xs font-medium text-[var(--text-muted)]">{alt}</span>
      </div>
    );
  }

  return (
    <button
      type="button"
      onClick={onClick}
      className="group relative w-full rounded-xl border border-[var(--border-color)] bg-white p-2 overflow-hidden block text-left transition hover:border-emerald-600/50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-emerald-600"
    >
      <Image
        src={src}
        alt={alt}
        width={960}
        height={640}
        referrerPolicy="no-referrer"
        onError={() => setFailed(true)}
        className="w-full h-auto max-h-[300px] object-contain mx-auto rounded-lg"
      />
      <span className="absolute bottom-2.5 right-2.5 inline-flex items-center gap-1 rounded-lg bg-slate-900/80 text-white px-2.5 py-1 text-[11px] font-semibold shadow-sm whitespace-nowrap">
        <ZoomIn className="w-3.5 h-3.5 shrink-0" />
        <span>Zoom</span>
      </span>
    </button>
  );
}

export function MakharijAtlasView({ lang, onZoomDiagram }: MakharijAtlasViewProps) {
  const { settings, showToast } = useIbadia();
  const ttqAudio = useTtqAudio(settings.reciterId, showToast);
  const [mode, setMode] = useState<AtlasMode>('letters');
  const [orderMode, setOrderMode] = useState<OrderMode>('makhraj');
  const [zoneFilter, setZoneFilter] = useState<MakhrajZone | 'all'>('all');

  const isMl = lang === 'ml' || lang === 'ar';

  const orderedEntries = useMemo(() => {
    const base =
      zoneFilter === 'all'
        ? MAKHARIJ_ATLAS_ENTRIES
        : MAKHARIJ_ATLAS_ENTRIES.filter((e) => e.zone === zoneFilter);
    return [...base].sort((a, b) =>
      orderMode === 'makhraj'
        ? a.makhrajOrder - b.makhrajOrder
        : a.alphaOrder - b.alphaOrder
    );
  }, [orderMode, zoneFilter]);

  const filteredComparisons = useMemo(() => {
    if (zoneFilter === 'all') return MAKHARIJ_COMPARISON_GROUPS;
    return MAKHARIJ_COMPARISON_GROUPS.filter((g) => g.zone === zoneFilter);
  }, [zoneFilter]);

  const jumpToLetterCard = (entryId: string) => {
    if (typeof document === 'undefined') return;
    const el = document.getElementById(`makhraj-card-${entryId}`);
    if (el) {
      el.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  };

  const jumpToComparisonGroup = (groupId: string) => {
    setZoneFilter('all');
    setMode('compare');
    setTimeout(() => {
      if (typeof document === 'undefined') return;
      const el = document.getElementById(`cmp-group-${groupId}`);
      if (el) {
        el.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }, 60);
  };

  return (
    <div className="space-y-4">
      {/* Control Deck: Mode Switcher, Order Toggle & Zone Filters */}
      <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 space-y-3 shadow-sm">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
          {/* Mode Tabs */}
          <div className="grid grid-cols-2 gap-1 p-1 rounded-xl bg-[var(--bg-elevated)] border border-[var(--border-color)]">
            <button
              type="button"
              onClick={() => setMode('letters')}
              className={`min-h-[44px] px-3 py-2 rounded-lg text-xs sm:text-sm font-bold transition whitespace-nowrap shrink-0 ${
                mode === 'letters'
                  ? 'bg-emerald-700 text-white shadow-sm'
                  : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
              }`}
            >
              {isMl ? 'എല്ലാ അക്ഷരങ്ങളും (ഓർഡറിൽ)' : 'All Letters (Ordered)'}
            </button>
            <button
              type="button"
              onClick={() => setMode('compare')}
              className={`min-h-[44px] px-3 py-2 rounded-lg text-xs sm:text-sm font-bold transition whitespace-nowrap shrink-0 ${
                mode === 'compare'
                  ? 'bg-emerald-700 text-white shadow-sm'
                  : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
              }`}
            >
              {isMl ? 'താരതമ്യം (Compare)' : 'Compare Similar Letters'}
            </button>
          </div>

          {/* Sort Order Toggle in Letters Mode */}
          {mode === 'letters' && (
            <div className="flex items-center gap-1 p-1 rounded-xl bg-[var(--bg-elevated)] border border-[var(--border-color)] self-start sm:self-auto">
              <button
                type="button"
                onClick={() => setOrderMode('makhraj')}
                className={`min-h-[40px] px-3 py-1.5 rounded-lg text-xs font-bold transition whitespace-nowrap shrink-0 ${
                  orderMode === 'makhraj'
                    ? 'bg-[var(--bg-card)] text-[var(--emerald-primary)] shadow-sm'
                    : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                }`}
              >
                {isMl ? 'ഉച്ചാരണ ക്രമം' : 'Makhraj Order'}
              </button>
              <button
                type="button"
                onClick={() => setOrderMode('alphabetical')}
                className={`min-h-[40px] px-3 py-1.5 rounded-lg text-xs font-bold transition whitespace-nowrap shrink-0 ${
                  orderMode === 'alphabetical'
                    ? 'bg-[var(--bg-card)] text-[var(--emerald-primary)] shadow-sm'
                    : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                }`}
              >
                {isMl ? 'അക്ഷരമാലാ ക്രമം (أ–ي)' : 'Alphabetical (أ–ي)'}
              </button>
            </div>
          )}
        </div>

        {/* Zone Filter Buttons */}
        <div className="flex items-center gap-1.5 overflow-x-auto pb-1">
          {MAKHRAJ_ZONES_META.map((z) => {
            const active = zoneFilter === z.id;
            return (
              <button
                key={z.id}
                type="button"
                onClick={() => setZoneFilter(z.id)}
                className={`min-h-[40px] px-3 py-1.5 rounded-lg border text-xs font-bold transition whitespace-nowrap shrink-0 ${
                  active
                    ? 'border-emerald-700 bg-emerald-700/10 text-[var(--emerald-primary)]'
                    : 'border-[var(--border-color)] bg-[var(--bg-elevated)]/45 text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                }`}
              >
                {isMl ? z.label.ml : z.label.en}
              </button>
            );
          })}
        </div>

        {/* Quick Letter Jump Bar */}
        {mode === 'letters' && orderedEntries.length > 0 && (
          <div className="border-t border-[var(--border-color)] pt-2.5 space-y-1.5">
            <p className="text-[11px] font-semibold text-[var(--text-muted)]">
              {isMl
                ? 'നേരിട്ട് കാണാൻ അക്ഷരത്തിൽ തൊടുക (അല്ലെങ്കിൽ താഴോട്ട് സ്ക്രോൾ ചെയ്യുക):'
                : 'Tap any letter to jump directly, or scroll down sequentially:'}
            </p>
            <div dir="rtl" className="flex flex-wrap gap-1.5">
              {orderedEntries.map((entry) => (
                <button
                  key={entry.id}
                  type="button"
                  onClick={() => jumpToLetterCard(entry.id)}
                  title={isMl ? entry.nameMl : entry.nameEn}
                  className="min-h-[40px] min-w-[40px] px-2 rounded-lg border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 hover:bg-emerald-700 hover:text-white hover:border-emerald-700 font-arabic text-base font-bold text-[var(--text-primary)] transition whitespace-nowrap shrink-0"
                >
                  {entry.letterAr}
                </button>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* Mode 1: Sequential Scrollable 28-Letter + Jawf + Khayshoom Atlas */}
      {mode === 'letters' && (
        <div className="space-y-4">
          {orderedEntries.map((entry, idx) => (
            <LetterAtlasCard
              key={entry.id}
              entry={entry}
              displayIndex={idx + 1}
              lang={lang}
              onZoomDiagram={onZoomDiagram}
              onCompare={() => jumpToComparisonGroup(entry.compareGroupId)}
              ttqAudio={ttqAudio}
            />
          ))}
        </div>
      )}

      {/* Mode 2: Side-by-Side Comparison Groups */}
      {mode === 'compare' && (
        <div className="space-y-4">
          {filteredComparisons.length === 0 ? (
            <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-6 text-center space-y-2">
              <p className="text-sm font-semibold text-[var(--text-secondary)]">
                {isMl
                  ? 'ഈ വിഭാഗത്തിൽ പ്രത്യേക താരതമ്യ കാർഡുകൾ ഇല്ല.'
                  : 'No comparison cards in this zone filter.'}
              </p>
              <button
                type="button"
                onClick={() => setZoneFilter('all')}
                className="min-h-[44px] px-4 py-2 rounded-xl bg-emerald-700 text-white text-xs font-bold whitespace-nowrap"
              >
                {isMl ? 'എല്ലാ താരതമ്യങ്ങളും കാണിക്കുക' : 'Show All Comparisons'}
              </button>
            </div>
          ) : (
            filteredComparisons.map((group) => (
              <ComparisonGroupCard
                key={group.id}
                group={group}
                lang={lang}
                onZoomDiagram={onZoomDiagram}
                ttqAudio={ttqAudio}
              />
            ))
          )}
        </div>
      )}
    </div>
  );
}

function AtlasAudioButton({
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
          : 'border-[var(--border-color)] bg-[var(--bg-elevated)]/70 text-[var(--emerald-primary)] hover:bg-[var(--bg-elevated)]'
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

function LetterAtlasCard({
  entry,
  displayIndex,
  lang,
  onZoomDiagram,
  onCompare,
  ttqAudio,
}: {
  entry: MakharijAtlasEntry;
  displayIndex: number;
  lang: 'en' | 'ml' | 'ar';
  onZoomDiagram: MakharijAtlasViewProps['onZoomDiagram'];
  onCompare: () => void;
  ttqAudio: ReturnType<typeof useTtqAudio>;
}) {
  const isMl = lang === 'ml' || lang === 'ar';

  return (
    <article
      id={`makhraj-card-${entry.id}`}
      className="scroll-mt-24 rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 sm:p-5 space-y-4 shadow-sm"
    >
      {/* Card Header */}
      <div className="flex flex-wrap items-start justify-between gap-3 border-b border-[var(--border-color)] pb-3">
        <div className="flex items-center gap-3 min-w-0">
          <div className="w-14 h-14 rounded-xl border border-[var(--border-color)] bg-[var(--emerald-soft)] flex items-center justify-center shrink-0">
            <span
              dir="rtl"
              className="font-arabic text-3xl font-bold text-[var(--emerald-primary)] leading-none"
            >
              {entry.letterAr}
            </span>
          </div>
          <div className="min-w-0 space-y-0.5">
            <div className="flex items-center gap-2 text-xs text-[var(--text-muted)]">
              <span className="font-mono font-bold tabular-nums">
                {String(displayIndex).padStart(2, '0')}
              </span>
              <span aria-hidden="true">·</span>
              <span dir="rtl" className="font-arabic font-bold text-[var(--emerald-primary)]">
                {entry.subZoneAr}
              </span>
            </div>
            <h3 className="text-base sm:text-lg font-extrabold text-[var(--text-primary)] leading-snug">
              <span dir="rtl" className="font-arabic text-lg sm:text-xl mr-2">
                {entry.nameAr}
              </span>
              <span className="font-malayalam text-sm sm:text-base font-bold text-[var(--text-secondary)]">
                · {isMl ? entry.nameMl : entry.nameEn}
              </span>
            </h3>
            <p className="text-xs text-[var(--text-secondary)]">
              {pickText(entry.subZone, lang)}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-3 self-center">
          <WeightBadge weight={entry.weight} lang={lang} />
          <button
            type="button"
            onClick={onCompare}
            className="min-h-[40px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/70 hover:bg-emerald-700 hover:text-white hover:border-emerald-700 px-3 py-1.5 text-xs font-bold text-[var(--text-primary)] transition whitespace-nowrap shrink-0"
          >
            <ArrowLeftRight className="w-3.5 h-3.5 shrink-0" />
            <span>{isMl ? 'താരതമ്യം' : 'Compare'}</span>
          </button>
        </div>
      </div>

      {/* Two-Zone Anatomical Stage + Articulation Guidance */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 items-start">
        <div className="lg:col-span-6 space-y-2.5">
          <DiagramFrame
            src={entry.imagePath}
            alt={`${entry.nameAr} (${entry.nameEn})`}
            fallbackLetter={entry.letterAr}
            onClick={() =>
              onZoomDiagram({
                assetPath: entry.imagePath,
                title: `${entry.nameAr} · ${isMl ? entry.nameMl : entry.nameEn}`,
                caption: pickText(entry.articulation, lang),
              })
            }
          />
          {entry.secondaryImagePath && (
            <button
              type="button"
              onClick={() =>
                onZoomDiagram({
                  assetPath: entry.secondaryImagePath!,
                  title: `${entry.nameAr} · ${isMl ? 'താരതമ്യ ചിത്രം' : 'Comparison Diagram'}`,
                  caption: pickText(entry.subZone, lang),
                })
              }
              className="w-full min-h-[44px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/50 hover:bg-[var(--bg-elevated)] px-3 py-2 text-xs font-bold text-[var(--emerald-primary)] flex items-center justify-center gap-2 transition whitespace-nowrap"
            >
              <ZoomIn className="w-4 h-4 shrink-0" />
              <span>
                {isMl
                  ? 'വിശദമായ താരതമ്യ / ദന്ത ചിത്രം കാണുക'
                  : 'Open Full Comparison / Dental Map'}
              </span>
            </button>
          )}
        </div>

        <div className="lg:col-span-6 space-y-3">
          <div className="space-y-1">
            <h4 className="text-xs font-extrabold text-[var(--emerald-primary)]">
              {isMl ? 'ഉച്ചാരണ രീതി' : 'How to Articulate'}
            </h4>
            <p className="text-xs sm:text-sm text-[var(--text-primary)] leading-relaxed">
              {pickText(entry.articulation, lang)}
            </p>
          </div>

          <div className="border-t border-[var(--border-color)] pt-2.5 space-y-1">
            <h4 className="inline-flex items-center gap-1.5 text-xs font-extrabold text-amber-700 dark:text-amber-300">
              <AlertTriangle className="w-3.5 h-3.5 shrink-0" />
              <span>{isMl ? 'ശ്രദ്ധിക്കേണ്ട പിഴവ്' : 'Avoid This Mistake'}</span>
            </h4>
            <p className="text-xs sm:text-sm text-[var(--text-secondary)] leading-relaxed">
              {pickText(entry.mistakeToAvoid, lang)}
            </p>
          </div>

          <div className="border-t border-[var(--border-color)] pt-2.5 space-y-1.5">
            <div className="flex items-center justify-between gap-2">
              <h4 className="text-xs font-extrabold text-[var(--text-muted)]">
                {isMl ? 'ഖുർആനിലെ ഉദാഹരണങ്ങൾ' : 'Quranic Examples'}
              </h4>
              <AtlasAudioButton
                audioKey={`atlas-${entry.id}`}
                activeKey={ttqAudio.activeKey}
                isLoading={ttqAudio.isLoading}
                label={isMl ? 'കേൾക്കുക' : 'Listen'}
                onClick={() =>
                  ttqAudio.playArabicText(
                    `atlas-${entry.id}`,
                    `${entry.nameAr}، ${entry.examplesAr.join(' ، ')}`
                  )
                }
              />
            </div>
            <p
              dir="rtl"
              className="font-arabic text-xl sm:text-2xl font-bold text-[var(--emerald-primary)] leading-relaxed text-right"
            >
              {entry.examplesAr.join('   ·   ')}
            </p>
          </div>
        </div>
      </div>
    </article>
  );
}

function ComparisonGroupCard({
  group,
  lang,
  onZoomDiagram,
  ttqAudio,
}: {
  group: MakharijComparisonGroup;
  lang: 'en' | 'ml' | 'ar';
  onZoomDiagram: MakharijAtlasViewProps['onZoomDiagram'];
  ttqAudio: ReturnType<typeof useTtqAudio>;
}) {
  const isMl = lang === 'ml' || lang === 'ar';

  return (
    <section
      id={`cmp-group-${group.id}`}
      className="scroll-mt-24 rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 sm:p-5 space-y-4 shadow-sm"
    >
      {/* Header */}
      <div className="space-y-1 border-b border-[var(--border-color)] pb-3">
        <p
          dir="rtl"
          className="font-arabic text-lg sm:text-xl font-bold text-[var(--emerald-primary)] text-right"
        >
          {group.titleAr}
        </p>
        <h3 className="text-base sm:text-lg font-extrabold text-[var(--text-primary)] leading-snug">
          {pickText(group.title, lang)}
        </h3>
        <p className="text-xs sm:text-sm text-[var(--text-secondary)]">
          {pickText(group.subtitle, lang)}
        </p>
      </div>

      {/* Visual Side-by-Side Anatomical Diagram(s) */}
      <div
        className={`grid gap-3 ${
          group.secondaryDiagramPath ? 'grid-cols-1 md:grid-cols-2' : 'grid-cols-1'
        }`}
      >
        <DiagramFrame
          src={group.diagramPath}
          alt={pickText(group.title, lang)}
          fallbackLetter={group.items.map((i) => i.lettersAr).join(' · ')}
          onClick={() =>
            onZoomDiagram({
              assetPath: group.diagramPath,
              title: pickText(group.title, lang),
              caption: pickText(group.subtitle, lang),
            })
          }
        />
        {group.secondaryDiagramPath && (
          <DiagramFrame
            src={group.secondaryDiagramPath}
            alt={`${pickText(group.title, lang)} (2)`}
            fallbackLetter={group.items.map((i) => i.lettersAr).join(' · ')}
            onClick={() =>
              onZoomDiagram({
                assetPath: group.secondaryDiagramPath!,
                title: pickText(group.title, lang),
                caption: pickText(group.tip, lang),
              })
            }
          />
        )}
      </div>

      {/* Side-by-Side Comparison Columns */}
      <div
        className={`grid gap-3 ${
          group.items.length >= 3
            ? 'grid-cols-1 md:grid-cols-3'
            : 'grid-cols-1 md:grid-cols-2'
        }`}
      >
        {group.items.map((item) => (
          <div
            key={item.lettersAr}
            className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/45 p-3.5 space-y-2"
          >
            <div className="flex items-center justify-between gap-2 border-b border-[var(--border-color)] pb-2">
              <div className="flex items-center gap-2">
                <span
                  dir="rtl"
                  className="font-arabic text-2xl font-bold text-[var(--emerald-primary)]"
                >
                  {item.lettersAr}
                </span>
                <span
                  dir="rtl"
                  className="font-arabic text-sm font-bold text-[var(--text-secondary)]"
                >
                  {item.nameAr}
                </span>
              </div>
              <WeightBadge weight={item.weight} lang={lang} />
            </div>

            <p className="text-xs sm:text-sm text-[var(--text-primary)] leading-relaxed">
              {pickText(item.posture, lang)}
            </p>

            <p className="text-xs font-semibold text-[var(--emerald-primary)] leading-snug">
              {pickText(item.keyCue, lang)}
            </p>

            <div className="flex items-center justify-between gap-2 pt-1">
              <AtlasAudioButton
                audioKey={`cmp-${group.id}-${item.lettersAr}`}
                activeKey={ttqAudio.activeKey}
                isLoading={ttqAudio.isLoading}
                onClick={() =>
                  ttqAudio.playArabicText(
                    `cmp-${group.id}-${item.lettersAr}`,
                    `${item.nameAr}، ${item.exampleAr}`
                  )
                }
              />
              <p
                dir="rtl"
                className="font-arabic text-lg font-bold text-[var(--text-primary)] text-right flex-1"
              >
                {item.exampleAr}
              </p>
            </div>
          </div>
        ))}
      </div>

      {/* Practical Tip */}
      <p className="text-xs sm:text-sm text-[var(--text-secondary)] border-t border-[var(--border-color)] pt-2.5 leading-relaxed">
        <span className="font-bold text-[var(--emerald-primary)] mr-1.5">
          {isMl ? 'ശ്രദ്ധിക്കുക:' : 'Practice Tip:'}
        </span>
        {pickText(group.tip, lang)}
      </p>
    </section>
  );
}
