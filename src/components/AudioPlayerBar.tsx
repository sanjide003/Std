'use client';

import React, { useRef, useState } from 'react';
import {
  ChevronLeft,
  ChevronRight,
  Loader2,
  Pause,
  Play,
  Repeat,
  Repeat1,
  RotateCw,
  X,
} from 'lucide-react';
import { useIbadia } from '@/context/IbadiaProvider';
import { reciterById, reciterDisplayName } from '@/lib/apiConfig';
import type { AudioRepeatMode } from '@/types';

function formatSeconds(sec: number): string {
  const safe = Number.isFinite(sec) && sec > 0 ? Math.floor(sec) : 0;
  const mins = Math.floor(safe / 60);
  const rem = safe % 60;
  return `${mins}:${String(rem).padStart(2, '0')}`;
}

export function AudioPlayerBar({
  elevatedAboveBottomNav = true,
}: {
  elevatedAboveBottomNav?: boolean;
}) {
  const {
    audio,
    settings,
    t,
    toggleAudioPlayPause,
    nextAudioAyah,
    prevAudioAyah,
    cycleRepeatMode,
    seekAudio,
    stopAudio,
    playAyahAudio,
  } = useIbadia();

  const [dragSec, setDragSec] = useState<number | null>(null);
  const isDraggingRef = useRef(false);

  if (!audio.active) return null;

  const reciter = reciterById(settings.reciterId);
  const durationSec = audio.durationSec > 0 ? audio.durationSec : 0;
  const canSeek = durationSec > 0 && !audio.isLoading;
  const rawSec = dragSec !== null ? dragSec : audio.currentTimeSec;
  const clampedSec = durationSec > 0 ? Math.max(0, Math.min(rawSec, durationSec)) : 0;

  const repeatLabel = (mode: AudioRepeatMode): string => {
    if (mode === 'repeatAyah') return t.repeatModeRepeatAyah;
    if (mode === 'repeatSurah') return t.repeatModeRepeatSurah;
    return t.repeatModeNextAyah;
  };

  const activeRepeatLabel = repeatLabel(audio.repeatMode);
  const isRepeatHighlighted = audio.repeatMode !== 'nextAyah';

  const commitDrag = (targetVal?: number) => {
    if (!isDraggingRef.current && dragSec === null) return;
    isDraggingRef.current = false;
    const finalSec = targetVal !== undefined ? targetVal : dragSec;
    setDragSec(null);
    if (finalSec !== null && canSeek) {
      seekAudio(finalSec);
    }
  };

  return (
    <div
      className={`fixed left-0 right-0 z-40 px-3 pointer-events-none ${
        elevatedAboveBottomNav ? 'bottom-20' : 'bottom-4'
      }`}
    >
      <div className="pointer-events-auto mx-auto max-w-2xl rounded-2xl border border-emerald-700/25 bg-[var(--bg-card)]/95 backdrop-blur-md shadow-xl px-3 sm:px-3.5 pt-2.5 pb-2 space-y-2">
        {/* Top Row: Info & Transport Controls */}
        <div className="flex items-center gap-2 sm:gap-2.5">
          <div className="min-w-0 flex-1">
            <div className="flex items-center gap-1.5 sm:gap-2">
              <span className="truncate text-[13px] sm:text-sm font-bold text-[var(--text-primary)]">
                {audio.surahName}
              </span>
              <span className="text-[11px] sm:text-xs font-bold text-[var(--emerald-primary)] tabular-nums shrink-0">
                {t.ayahLabel} {audio.ayahNumber}/{audio.totalAyahs}
              </span>
            </div>
            <p className="truncate text-[11px] text-[var(--text-muted)] mt-0.5">
              {audio.error ? (
                <span className="text-rose-500 font-medium">{audio.error}</span>
              ) : (
                reciterDisplayName(reciter, settings.appLanguage)
              )}
            </p>
          </div>

          <div className="flex items-center gap-0.5 sm:gap-1 shrink-0">
            <button
              type="button"
              onClick={prevAudioAyah}
              title={t.previousAyah}
              className="p-1.5 sm:p-2 rounded-xl hover:bg-[var(--bg-elevated)] text-[var(--text-secondary)]"
            >
              <ChevronLeft className="w-4 h-4" />
            </button>

            {audio.error ? (
              <button
                type="button"
                onClick={() => playAyahAudio(audio.surahNumber, audio.ayahNumber)}
                className="w-9 h-9 sm:w-10 sm:h-10 rounded-full bg-amber-600 text-white flex items-center justify-center shadow"
                title={t.retry}
              >
                <RotateCw className="w-4 h-4" />
              </button>
            ) : (
              <button
                type="button"
                onClick={toggleAudioPlayPause}
                title={audio.isPlaying ? t.pauseAyah : t.resumeAyah}
                className="w-9 h-9 sm:w-10 sm:h-10 rounded-full bg-emerald-700 text-white flex items-center justify-center shadow hover:bg-emerald-800 transition"
              >
                {audio.isLoading ? (
                  <Loader2 className="w-4 h-4 animate-spin" />
                ) : audio.isPlaying ? (
                  <Pause className="w-4 h-4" />
                ) : (
                  <Play className="w-4 h-4 ml-0.5" />
                )}
              </button>
            )}

            <button
              type="button"
              onClick={nextAudioAyah}
              title={t.nextAyah}
              className="p-1.5 sm:p-2 rounded-xl hover:bg-[var(--bg-elevated)] text-[var(--text-secondary)]"
            >
              <ChevronRight className="w-4 h-4" />
            </button>

            <button
              type="button"
              onClick={cycleRepeatMode}
              title={activeRepeatLabel}
              aria-label={activeRepeatLabel}
              className={`relative p-1.5 sm:p-2 rounded-xl transition ${
                isRepeatHighlighted
                  ? 'bg-emerald-700/15 text-[var(--emerald-primary)]'
                  : 'text-[var(--text-muted)] hover:bg-[var(--bg-elevated)]'
              }`}
            >
              {audio.repeatMode === 'repeatAyah' ? (
                <Repeat1 className="w-4 h-4" />
              ) : (
                <Repeat className="w-4 h-4" />
              )}
              {audio.repeatMode === 'repeatSurah' && (
                <span className="absolute -top-0.5 -right-0.5 rounded bg-emerald-700 px-1 text-[8px] font-extrabold leading-tight text-white">
                  S
                </span>
              )}
            </button>

            <button
              type="button"
              onClick={stopAudio}
              title={t.closePlayer}
              className="p-1.5 sm:p-2 rounded-xl text-[var(--text-muted)] hover:bg-rose-500/10 hover:text-rose-500"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </div>

        {/* Bottom Row: Scrubbable Seek Slider + Elapsed/Total + Active Repeat Mode Pill */}
        <div dir="ltr" className="space-y-1">
          <input
            type="range"
            aria-label={t.seekAudio}
            min={0}
            max={durationSec > 0 ? durationSec : 1}
            step={0.05}
            disabled={!canSeek}
            value={clampedSec}
            onPointerDown={() => {
              if (!canSeek) return;
              isDraggingRef.current = true;
            }}
            onChange={(e) => {
              if (!canSeek) return;
              const nextVal = Number(e.target.value);
              if (isDraggingRef.current) {
                setDragSec(nextVal);
              } else {
                seekAudio(nextVal);
              }
            }}
            onPointerUp={(e) => {
              commitDrag(Number((e.target as HTMLInputElement).value));
            }}
            onPointerCancel={() => {
              isDraggingRef.current = false;
              setDragSec(null);
            }}
            onTouchEnd={(e) => {
              commitDrag(Number((e.target as HTMLInputElement).value));
            }}
            onMouseUp={(e) => {
              commitDrag(Number((e.target as HTMLInputElement).value));
            }}
            onKeyUp={(e) => {
              if (!canSeek) return;
              seekAudio(Number((e.target as HTMLInputElement).value));
            }}
            className="w-full h-2 accent-emerald-700 cursor-pointer disabled:opacity-45 disabled:cursor-not-allowed"
          />

          <div className="flex items-center justify-between text-[10.5px] font-semibold tabular-nums">
            <span
              className={
                dragSec !== null
                  ? 'text-[var(--emerald-primary)] font-bold'
                  : 'text-[var(--text-muted)]'
              }
            >
              {durationSec > 0 ? formatSeconds(clampedSec) : '0:00'}
            </span>

            <button
              type="button"
              onClick={cycleRepeatMode}
              className={`rounded-full px-2 py-0.5 text-[10px] font-bold transition ${
                isRepeatHighlighted
                  ? 'bg-emerald-700/15 text-[var(--emerald-primary)]'
                  : 'bg-[var(--bg-elevated)] text-[var(--text-muted)] hover:text-[var(--text-primary)]'
              }`}
            >
              {activeRepeatLabel}
            </button>

            <span className="text-[var(--text-muted)]">
              {durationSec > 0 ? formatSeconds(durationSec) : '--:--'}
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}
