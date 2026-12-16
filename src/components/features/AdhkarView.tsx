'use client';

import React, { useEffect, useMemo, useState } from 'react';
import {
  ChevronDown,
  ChevronUp,
  Copy,
  Hourglass,
  Search,
  Share2,
  Star,
  X,
} from 'lucide-react';
import { useIbadia } from '@/context/IbadiaProvider';
import {
  ADHKAR_ENTRIES,
  COMING_SOON_DUA_CATEGORIES,
  DHIKR_CATEGORY_KEYS,
  DUA_CATEGORY_KEYS,
} from '@/data/adhkar';
import {
  loadAdhkarFavorites,
  saveAdhkarFavoritesNow,
} from '@/lib/storage';
import type { AdhkarCategory, AdhkarKind } from '@/types';

type AdhkarFilter = 'all' | AdhkarCategory | 'favorites';

export function AdhkarView({ kind = 'dhikr' }: { kind?: AdhkarKind }) {
  const { settings, t, showToast } = useIbadia();

  const [filter, setFilter] = useState<AdhkarFilter>('all');
  const [query, setQuery] = useState('');
  const [favorites, setFavorites] = useState<string[]>([]);
  const [expandedMeaningIds, setExpandedMeaningIds] = useState<
    Record<string, boolean>
  >({});

  useEffect(() => {
    let active = true;
    void Promise.resolve().then(() => {
      if (!active) return;
      setFavorites(loadAdhkarFavorites());
    });
    return () => {
      active = false;
    };
  }, []);

  const categoryLabel = (cat: AdhkarCategory): string => {
    switch (cat) {
      case 'morning':
        return t.morningAdhkar;
      case 'evening':
        return t.eveningAdhkar;
      case 'after_salah':
        return t.afterSalahAdhkar;
      case 'inside_salah':
        return t.insideSalahCategory;
      case 'adhan_iqamah':
        return t.adhanIqamahCategory;
      case 'general_daily':
        return t.generalDailyDuasCategory;
      case 'after_five_prayers':
        return t.afterFivePrayersDuaCategory;
      case 'after_adhan':
        return t.afterAdhanDuaCategory;
      case 'after_wudu':
        return t.afterWuduDuaCategory;
      case 'tarawih':
        return t.tarawihDuasCategory;
      case 'sunnah_prayers':
        return t.sunnahPrayerDuasCategory;
      default:
        return t.dailyDuasCategory;
    }
  };

  const isComingSoon =
    kind === 'dua' &&
    COMING_SOON_DUA_CATEGORIES.includes(filter as AdhkarCategory);

  const kindEntries = useMemo(
    () => ADHKAR_ENTRIES.filter((e) => e.kind === kind),
    [kind]
  );

  const filtered = useMemo(() => {
    if (isComingSoon) return [];
    const q = query.trim().toLowerCase();
    return kindEntries.filter((e) => {
      const catMatch =
        filter === 'all'
          ? true
          : filter === 'favorites'
          ? favorites.includes(e.id)
          : e.category === filter;
      if (!catMatch) return false;
      if (!q) return true;
      return (
        e.titleEn.toLowerCase().includes(q) ||
        e.titleMl.toLowerCase().includes(q) ||
        e.reference.toLowerCase().includes(q) ||
        categoryLabel(e.category).toLowerCase().includes(q) ||
        e.arabic.includes(query.trim())
      );
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [kindEntries, filter, favorites, query, isComingSoon, settings.appLanguage]);

  const toggleFavorite = (id: string) => {
    setFavorites((prev) => {
      const next = prev.includes(id)
        ? prev.filter((x) => x !== id)
        : [...prev, id];
      saveAdhkarFavoritesNow(next);
      return next;
    });
  };

  const toggleMeaning = (id: string) => {
    setExpandedMeaningIds((prev) => ({
      ...prev,
      [id]: !prev[id],
    }));
  };

  const categoryKeys =
    kind === 'dhikr' ? DHIKR_CATEGORY_KEYS : DUA_CATEGORY_KEYS;

  const tabs: Array<{ id: AdhkarFilter; label: string }> = [
    { id: 'all', label: t.allAdhkarLabel },
    ...categoryKeys.map((key) => ({ id: key, label: categoryLabel(key) })),
    { id: 'favorites', label: t.favoritesOnlyLabel },
  ];

  return (
    <div className="mx-auto max-w-4xl px-4 pb-28 space-y-4">
      {/* Search & Category Filter Card */}
      <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 shadow-sm space-y-3">
        <p className="text-xs text-[var(--text-secondary)]">
          {t.hisnulMuslimNote}
        </p>

        {/* Search Bar */}
        <div className="relative">
          <Search className="w-4 h-4 text-[var(--text-muted)] absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t.dashboardSearchHint}
            className="w-full min-h-[44px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/40 pl-9 pr-11 py-2 text-xs sm:text-sm text-[var(--text-primary)] placeholder:text-[var(--text-muted)] focus:outline-none focus:ring-2 focus:ring-emerald-600/30"
          />
          {query && (
            <button
              type="button"
              onClick={() => setQuery('')}
              className="absolute right-1.5 top-1/2 -translate-y-1/2 min-w-[44px] min-h-[44px] flex items-center justify-center rounded-lg text-[var(--text-muted)] hover:bg-[var(--bg-elevated)]"
              aria-label="Clear search"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>

        {/* Category Filter Tabs */}
        <div className="flex gap-2 overflow-x-auto pb-1">
          {tabs.map((tab) => (
            <button
              key={tab.id}
              type="button"
              onClick={() => setFilter(tab.id)}
              className={`shrink-0 min-h-[44px] rounded-xl px-3.5 py-2 text-xs font-bold border transition duration-150 ${
                filter === tab.id
                  ? 'bg-emerald-700 text-white border-emerald-700'
                  : 'border-[var(--border-color)] bg-[var(--bg-elevated)]/50 text-[var(--text-secondary)] hover:border-emerald-600/40'
              }`}
            >
              {tab.label}
            </button>
          ))}
        </div>
      </div>

      {/* Coming Soon Panel for Tarawih & Sunnah Prayer Duas */}
      {isComingSoon ? (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] px-6 py-10 text-center space-y-3 shadow-sm">
          <div className="mx-auto w-14 h-14 rounded-2xl bg-[var(--emerald-soft)] text-[var(--emerald-primary)] flex items-center justify-center">
            <Hourglass className="w-7 h-7" />
          </div>
          <h3 className="text-base sm:text-lg font-extrabold text-[var(--text-primary)]">
            {categoryLabel(filter as AdhkarCategory)}
          </h3>
          <p className="text-xs font-extrabold uppercase tracking-wider text-[var(--emerald-primary)]">
            {t.comingSoonLabel}
          </p>
          <p className="mx-auto max-w-md text-xs sm:text-sm leading-relaxed text-[var(--text-secondary)]">
            {t.comingSoonUpdatingDesc}
          </p>
        </div>
      ) : filtered.length === 0 ? (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-8 text-center text-sm text-[var(--text-muted)]">
          {t.noSearchResults}
        </div>
      ) : (
        /* Distraction-Free Reading Cards (No Counters) */
        <div className="space-y-3">
          {filtered.map((entry) => {
            const isFav = favorites.includes(entry.id);
            const isMeaningOpen = Boolean(expandedMeaningIds[entry.id]);
            const titleText =
              settings.appLanguage === 'ml' ? entry.titleMl : entry.titleEn;
            const translationText =
              settings.appLanguage === 'ml'
                ? entry.translationMl
                : entry.translationEn;

            return (
              <article
                key={entry.id}
                className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 sm:p-5 shadow-sm"
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0 flex-1">
                    <h3 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)] leading-snug">
                      {titleText}
                    </h3>
                    <p className="text-xs text-[var(--text-muted)] mt-1">
                      {categoryLabel(entry.category)} · {entry.reference}
                    </p>
                  </div>

                  <div className="flex items-center gap-1 shrink-0">
                    <button
                      type="button"
                      onClick={() => toggleFavorite(entry.id)}
                      aria-label={t.favoritesOnlyLabel}
                      className={`min-w-[44px] min-h-[44px] flex items-center justify-center rounded-xl hover:bg-[var(--bg-elevated)] transition duration-150 ${
                        isFav
                          ? 'text-[var(--gold-accent)]'
                          : 'text-[var(--text-muted)]'
                      }`}
                    >
                      <Star
                        className="w-4 h-4"
                        fill={isFav ? 'currentColor' : 'none'}
                      />
                    </button>
                    <button
                      type="button"
                      aria-label={t.copyLabel}
                      onClick={async () => {
                        await navigator.clipboard
                          .writeText(
                            `${entry.arabic}\n\n${translationText}\n— ${entry.reference}`
                          )
                          .catch(() => {});
                        showToast(t.copiedNameNotice);
                      }}
                      className="min-w-[44px] min-h-[44px] flex items-center justify-center rounded-xl hover:bg-[var(--bg-elevated)] text-[var(--text-muted)] transition duration-150"
                    >
                      <Copy className="w-4 h-4" />
                    </button>
                    <button
                      type="button"
                      aria-label={t.share}
                      onClick={async () => {
                        const textBody = `${titleText}\n\n${entry.arabic}\n\n${translationText}\n— ${entry.reference}`;
                        if (typeof navigator !== 'undefined' && navigator.share) {
                          try {
                            await navigator.share({
                              title: titleText,
                              text: textBody,
                            });
                            return;
                          } catch {
                            // fallback to clipboard
                          }
                        }
                        await navigator.clipboard
                          .writeText(textBody)
                          .catch(() => {});
                        showToast(t.copiedNameNotice);
                      }}
                      className="min-w-[44px] min-h-[44px] flex items-center justify-center rounded-xl hover:bg-[var(--bg-elevated)] text-[var(--text-muted)] transition duration-150"
                    >
                      <Share2 className="w-4 h-4" />
                    </button>
                  </div>
                </div>

                {/* Primary RTL Arabic Recitation Block */}
                <div className="mt-3 rounded-xl bg-[var(--bg-elevated)]/65 p-4">
                  <p
                    dir="rtl"
                    className="font-arabic text-2xl sm:text-[26px] leading-[2.05] text-right text-[var(--text-primary)]"
                  >
                    {entry.arabic}
                  </p>
                </div>

                {/* Expandable Meaning Toggle */}
                <div className="mt-3">
                  <button
                    type="button"
                    aria-expanded={isMeaningOpen}
                    onClick={() => toggleMeaning(entry.id)}
                    className="w-full min-h-[44px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/40 px-3.5 py-2 flex items-center justify-between gap-2 text-xs sm:text-sm font-bold text-[var(--emerald-primary)] hover:bg-[var(--bg-elevated)] transition duration-150"
                  >
                    <span>
                      {isMeaningOpen ? t.hideMeaningLabel : t.showMeaningLabel}
                    </span>
                    {isMeaningOpen ? (
                      <ChevronUp className="w-4 h-4 shrink-0" />
                    ) : (
                      <ChevronDown className="w-4 h-4 shrink-0" />
                    )}
                  </button>

                  {isMeaningOpen && (
                    <p
                      className={`mt-3 text-sm leading-relaxed text-[var(--text-secondary)] ${
                        settings.appLanguage === 'ml' ? 'font-malayalam' : ''
                      }`}
                    >
                      {translationText}
                    </p>
                  )}
                </div>
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
}
