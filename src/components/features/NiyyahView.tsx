'use client';

import React, { useMemo, useState } from 'react';
import { Copy, ScrollText, Search, X } from 'lucide-react';
import { useIbadia } from '@/context/IbadiaProvider';
import {
  FARD_NIYYAH_PRAYERS,
  OTHER_NIYYAH_ITEMS,
  SUNNAH_NIYYAH_ITEMS,
  type FardNiyyahPrayer,
  type GeneralNiyyahItem,
  type NiyyahRole,
} from '@/data/niyyah';

type NiyyahCategoryFilter = 'all' | 'fard' | 'sunnah' | 'other';

export function NiyyahView() {
  const { settings, t, showToast } = useIbadia();
  const [filter, setFilter] = useState<NiyyahCategoryFilter>('all');
  const [query, setQuery] = useState('');
  const [rolesByPrayer, setRolesByPrayer] = useState<Record<string, NiyyahRole>>({
    jumuah: 'mamoom',
  });

  const isMl = settings.appLanguage !== 'en' && settings.appLanguage !== 'ar';

  const titleOf = (item: { titleEn: string; titleMl: string; titleAr: string }) => {
    if (settings.appLanguage === 'ar') return item.titleAr || item.titleEn;
    if (settings.appLanguage === 'en') return item.titleEn;
    return item.titleMl;
  };

  const meaningOf = (item: { meaningMl: string; meaningEn: string }) =>
    settings.appLanguage === 'en' ? item.meaningEn : item.meaningMl;

  const noteOf = (item: { noteMl: string; noteEn: string }) =>
    settings.appLanguage === 'en' ? item.noteEn : item.noteMl;

  const q = query.trim().toLowerCase();

  const matches = (item: {
    titleEn: string;
    titleMl: string;
    titleAr: string;
    arabic?: string;
  }) => {
    if (!q) return true;
    return (
      item.titleEn.toLowerCase().includes(q) ||
      item.titleMl.toLowerCase().includes(q) ||
      item.titleAr.includes(query.trim()) ||
      (item.arabic ? item.arabic.includes(query.trim()) : false)
    );
  };

  const fardList = useMemo(
    () =>
      filter === 'all' || filter === 'fard'
        ? FARD_NIYYAH_PRAYERS.filter((p) => matches(p))
        : [],
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [filter, query]
  );

  const sunnahList = useMemo(
    () =>
      filter === 'all' || filter === 'sunnah'
        ? SUNNAH_NIYYAH_ITEMS.filter((s) => matches(s))
        : [],
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [filter, query]
  );

  const otherList = useMemo(
    () =>
      filter === 'all' || filter === 'other'
        ? OTHER_NIYYAH_ITEMS.filter((o) => matches(o))
        : [],
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [filter, query]
  );

  const copyNiyyah = async (
    title: string,
    arabic: string,
    transliterationMl: string,
    meaning: string
  ) => {
    const text = `${title}\n\n${arabic}\n\n${transliterationMl}\n${meaning}`;
    await navigator.clipboard.writeText(text).catch(() => {});
    showToast(t.copiedNameNotice);
  };

  const filterTabs: Array<{ id: NiyyahCategoryFilter; label: string }> = [
    { id: 'all', label: t.allAdhkarLabel },
    { id: 'fard', label: t.fardPrayersSection },
    { id: 'sunnah', label: t.sunnahPrayersSection },
    { id: 'other', label: t.otherNiyyahsBadgeLabel },
  ];

  const isEmpty =
    fardList.length === 0 && sunnahList.length === 0 && otherList.length === 0;

  return (
    <div className="mx-auto max-w-4xl px-4 pb-28 space-y-4">
      {/* Header & Filters */}
      <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 shadow-sm space-y-3">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-[var(--emerald-soft)] text-[var(--emerald-primary)] flex items-center justify-center shrink-0">
            <ScrollText className="w-5 h-5" />
          </div>
          <div className="min-w-0">
            <h2 className="text-sm sm:text-base font-bold text-[var(--text-primary)] truncate">
              {t.actionNiyyah}
            </h2>
            <p className="text-xs text-[var(--text-muted)] truncate">
              {t.niyyahSubtitle}
            </p>
          </div>
        </div>

        {/* Search Input */}
        <div className="relative">
          <Search className="w-4 h-4 text-[var(--text-muted)] absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t.dashboardSearchHint}
            className="w-full rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/40 pl-9 pr-9 py-2 text-xs sm:text-sm text-[var(--text-primary)] placeholder:text-[var(--text-muted)] focus:outline-none focus:ring-2 focus:ring-emerald-600/30"
          />
          {query && (
            <button
              type="button"
              onClick={() => setQuery('')}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1 rounded-lg text-[var(--text-muted)] hover:bg-[var(--bg-elevated)]"
              aria-label="Clear"
            >
              <X className="w-3.5 h-3.5" />
            </button>
          )}
        </div>

        {/* Filter Chips */}
        <div className="flex gap-1.5 overflow-x-auto pb-1">
          {filterTabs.map((tab) => (
            <button
              key={tab.id}
              type="button"
              onClick={() => setFilter(tab.id)}
              className={`shrink-0 rounded-xl px-3 py-1.5 text-xs font-bold border transition ${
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

      {isEmpty ? (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-8 text-center text-sm text-[var(--text-muted)]">
          {t.noSearchResults}
        </div>
      ) : (
        <div className="space-y-6">
          {/* Fard Prayers */}
          {fardList.length > 0 && (
            <section className="space-y-3">
              <h3 className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)] px-1">
                {t.fardPrayersSection}
              </h3>
              <div className="space-y-3">
                {fardList.map((prayer) => (
                  <FardNiyyahCard
                    key={prayer.id}
                    prayer={prayer}
                    selectedRole={rolesByPrayer[prayer.id] ?? 'munfarid'}
                    onSelectRole={(role) =>
                      setRolesByPrayer((prev) => ({ ...prev, [prayer.id]: role }))
                    }
                    title={titleOf(prayer)}
                    badgeLabel={`${t.fardBadgeLabel} · ${prayer.rakaat} ${t.rakaatUnitLabel}`}
                    isMl={isMl}
                    lang={settings.appLanguage}
                    transliterationLabel={t.transliterationLabel}
                    meaningLabel={t.meaningLabel}
                    onCopy={(variant) =>
                      copyNiyyah(
                        `${titleOf(prayer)} (${
                          settings.appLanguage === 'en'
                            ? variant.labelEn
                            : variant.labelMl
                        })`,
                        variant.arabic,
                        variant.transliterationMl,
                        meaningOf(variant)
                      )
                    }
                  />
                ))}
              </div>
            </section>
          )}

          {/* Sunnah Prayers */}
          {sunnahList.length > 0 && (
            <section className="space-y-3">
              <h3 className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)] px-1">
                {t.sunnahPrayersSection}
              </h3>
              <div className="space-y-3">
                {sunnahList.map((item) => (
                  <GeneralNiyyahCard
                    key={item.id}
                    item={item}
                    title={titleOf(item)}
                    badge={t.sunnahBadgeLabel}
                    badgeAccent="gold"
                    meaning={meaningOf(item)}
                    note={noteOf(item)}
                    points={
                      settings.appLanguage === 'en'
                        ? item.pointsEn
                        : item.pointsMl
                    }
                    transliterationLabel={t.transliterationLabel}
                    meaningLabel={t.meaningLabel}
                    onCopy={() =>
                      copyNiyyah(
                        titleOf(item),
                        item.arabic,
                        item.transliterationMl,
                        meaningOf(item)
                      )
                    }
                  />
                ))}
              </div>
            </section>
          )}

          {/* Other Niyyahs (Mayyith, Fasting, I'tikaf, Wudu, Ghusl, Tayammum) */}
          {otherList.length > 0 && (
            <section className="space-y-3">
              <h3 className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)] px-1">
                {t.otherNiyyahsBadgeLabel}
              </h3>
              <div className="space-y-3">
                {otherList.map((item) => (
                  <GeneralNiyyahCard
                    key={item.id}
                    item={item}
                    title={titleOf(item)}
                    badge={t.otherNiyyahsBadgeLabel}
                    badgeAccent="emerald"
                    meaning={meaningOf(item)}
                    note={noteOf(item)}
                    points={
                      settings.appLanguage === 'en'
                        ? item.pointsEn
                        : item.pointsMl
                    }
                    transliterationLabel={t.transliterationLabel}
                    meaningLabel={t.meaningLabel}
                    onCopy={() =>
                      copyNiyyah(
                        titleOf(item),
                        item.arabic,
                        item.transliterationMl,
                        meaningOf(item)
                      )
                    }
                  />
                ))}
              </div>
            </section>
          )}
        </div>
      )}
    </div>
  );
}

function FardNiyyahCard({
  prayer,
  selectedRole,
  onSelectRole,
  title,
  badgeLabel,
  lang,
  transliterationLabel,
  meaningLabel,
  onCopy,
}: {
  prayer: FardNiyyahPrayer;
  selectedRole: NiyyahRole;
  onSelectRole: (r: NiyyahRole) => void;
  title: string;
  badgeLabel: string;
  isMl: boolean;
  lang: string;
  transliterationLabel: string;
  meaningLabel: string;
  onCopy: (variant: FardNiyyahPrayer['variants'][number]) => void;
}) {
  const variant =
    prayer.variants.find((v) => v.role === selectedRole) ?? prayer.variants[0];

  return (
    <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 sm:p-5 space-y-3 shadow-sm">
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <span className="inline-block rounded-md bg-[var(--emerald-soft)] px-2 py-0.5 text-[11px] font-bold text-[var(--emerald-primary)] mb-1">
            {badgeLabel}
          </span>
          <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
            {title}
          </h4>
        </div>
        <div className="flex items-center gap-1.5 shrink-0">
          <span dir="rtl" className="font-arabic text-lg font-bold text-[var(--emerald-primary)]">
            {prayer.titleAr}
          </span>
          <button
            type="button"
            onClick={() => onCopy(variant)}
            className="p-2 rounded-xl hover:bg-[var(--bg-elevated)] text-[var(--text-muted)]"
            aria-label="Copy"
          >
            <Copy className="w-4 h-4" />
          </button>
        </div>
      </div>

      {/* Role Switcher */}
      <div className="grid grid-cols-3 gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/60 p-1">
        {prayer.variants.map((v) => {
          const active = v.role === variant.role;
          const label =
            lang === 'ar' ? v.labelAr : lang === 'en' ? v.labelEn : v.labelMl;
          return (
            <button
              key={v.role}
              type="button"
              onClick={() => onSelectRole(v.role)}
              className={`min-h-[38px] rounded-lg px-2 py-1.5 text-[11px] sm:text-xs font-bold transition truncate ${
                active
                  ? 'bg-emerald-700 text-white shadow-sm'
                  : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
              }`}
            >
              {label}
            </button>
          );
        })}
      </div>

      <div className="rounded-xl bg-[var(--bg-elevated)]/65 p-3.5">
        <p
          dir="rtl"
          className="font-arabic text-2xl leading-[2.05] text-right text-[var(--text-primary)]"
        >
          {variant.arabic}
        </p>
      </div>

      <div className="space-y-1.5 text-xs sm:text-sm leading-relaxed">
        <p className="text-[var(--text-primary)] font-malayalam">
          <span className="font-bold text-[var(--emerald-primary)]">
            {transliterationLabel}:{' '}
          </span>
          {variant.transliterationMl}
        </p>
        <p className="text-[var(--text-secondary)] font-malayalam">
          <span className="font-bold text-[var(--text-primary)]">
            {meaningLabel}:{' '}
          </span>
          {lang === 'en' ? variant.meaningEn : variant.meaningMl}
        </p>
      </div>
    </div>
  );
}

function GeneralNiyyahCard({
  item,
  title,
  badge,
  badgeAccent,
  meaning,
  note,
  points,
  transliterationLabel,
  meaningLabel,
  onCopy,
}: {
  item: GeneralNiyyahItem;
  title: string;
  badge: string;
  badgeAccent: 'emerald' | 'gold';
  meaning: string;
  note: string;
  points?: string[];
  transliterationLabel: string;
  meaningLabel: string;
  onCopy: () => void;
}) {
  return (
    <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-4 sm:p-5 space-y-3 shadow-sm">
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <span
            className={`inline-block rounded-md px-2 py-0.5 text-[11px] font-bold mb-1 ${
              badgeAccent === 'gold'
                ? 'bg-amber-500/15 text-amber-700 dark:text-amber-300'
                : 'bg-[var(--emerald-soft)] text-[var(--emerald-primary)]'
            }`}
          >
            {badge}
          </span>
          <h4 className="text-sm sm:text-base font-extrabold text-[var(--text-primary)]">
            {title}
          </h4>
        </div>
        <div className="flex items-center gap-1.5 shrink-0">
          <span dir="rtl" className="font-arabic text-lg font-bold text-[var(--emerald-primary)]">
            {item.titleAr}
          </span>
          <button
            type="button"
            onClick={onCopy}
            className="p-2 rounded-xl hover:bg-[var(--bg-elevated)] text-[var(--text-muted)]"
            aria-label="Copy"
          >
            <Copy className="w-4 h-4" />
          </button>
        </div>
      </div>

      <div className="rounded-xl bg-[var(--bg-elevated)]/65 p-3.5">
        <p
          dir="rtl"
          className="font-arabic text-2xl leading-[2.05] text-right text-[var(--text-primary)]"
        >
          {item.arabic}
        </p>
      </div>

      <div className="space-y-1.5 text-xs sm:text-sm leading-relaxed">
        <p className="text-[var(--text-primary)] font-malayalam">
          <span className="font-bold text-[var(--emerald-primary)]">
            {transliterationLabel}:{' '}
          </span>
          {item.transliterationMl}
        </p>
        <p className="text-[var(--text-secondary)] font-malayalam">
          <span className="font-bold text-[var(--text-primary)]">
            {meaningLabel}:{' '}
          </span>
          {meaning}
        </p>
      </div>

      {points && points.length > 0 && (
        <div className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-elevated)]/40 p-3 space-y-1">
          {points.map((pt) => (
            <p
              key={pt}
              className="text-xs sm:text-sm font-semibold text-[var(--text-primary)] font-malayalam"
            >
              {pt}
            </p>
          ))}
        </div>
      )}

      {note && (
        <p className="text-xs text-[var(--text-muted)] leading-relaxed font-malayalam">
          {note}
        </p>
      )}
    </div>
  );
}
