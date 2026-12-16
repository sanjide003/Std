'use client';

import React, { useState } from 'react';
import { CornerDownLeft, Delete, Space } from 'lucide-react';
import {
  isCombiningString,
  NUMERIC_SYMBOL_ROWS,
  STUDIO_KEYBOARD_ROWS,
} from '@/lib/arabiMalayalamEngine';

import {
  ARABIC_STUDIO_KEYBOARD_ROWS,
} from '@/lib/whiteboardIntelligence';

interface ArabiMalayalamKeyboardProps {
  mode?: 'arabiMalayalam' | 'arabic';
  onKey?: (value: string) => void;
  onTapDiacritic?: (mark: string) => void;
  onTapText?: (text: string) => void;
  onBackspace: () => void;
  onSpace: () => void;
  onReturn?: () => void;
  onEnter?: () => void;
  compact?: boolean;
  hideHeader?: boolean;
}

export function ArabiMalayalamKeyboard({
  mode = 'arabiMalayalam',
  onKey,
  onTapDiacritic,
  onTapText,
  onBackspace,
  onSpace,
  onReturn,
  onEnter,
  compact = false,
  hideHeader = false,
}: ArabiMalayalamKeyboardProps) {
  const [symbolsLayer, setSymbolsLayer] = useState(false);

  const handlePressValue = (value: string) => {
    if (onKey) {
      onKey(value);
      return;
    }
    if (isCombiningString(value)) {
      onTapDiacritic?.(value);
    } else {
      onTapText?.(value);
    }
  };

  const handleReturn = () => {
    if (onReturn) {
      onReturn();
    } else {
      onEnter?.();
    }
  };

  const baseRows =
    mode === 'arabic' ? ARABIC_STUDIO_KEYBOARD_ROWS : STUDIO_KEYBOARD_ROWS;
  const rows = symbolsLayer ? NUMERIC_SYMBOL_ROWS : baseRows;

  return (
    <div
      className={
        hideHeader
          ? 'space-y-1.5'
          : 'rounded-2xl border border-[var(--border-color)] bg-[var(--bg-elevated)] p-2 sm:p-2.5 space-y-2 shadow-sm'
      }
    >
      {/* Top Header & Dedicated Top-Right Backspace */}
      {!hideHeader && (
        <div className="flex items-center justify-between gap-2 px-1">
          <span className="text-[11px] font-bold tracking-wide text-[var(--text-muted)]">
            {symbolsLayer
              ? '١٢٣ / Symbols'
              : mode === 'arabic'
              ? 'عربي · حركات'
              : 'عربي-مل · 70 Keys'}
          </span>
          <button
            type="button"
            onClick={onBackspace}
            className="h-9 inline-flex items-center gap-1.5 rounded-xl border border-rose-500/30 bg-rose-500/10 hover:bg-rose-500/20 px-3 text-xs font-bold text-rose-700 dark:text-rose-300 active:scale-[0.97] transition cursor-pointer select-none"
            aria-label="Backspace"
          >
            <Delete className="w-4 h-4" />
            <span>Backspace</span>
          </button>
        </div>
      )}

      {/* Strictly 10 Keys/Row Grid (RTL for Letters, LTR for ?123 Symbols) */}
      <div
        dir={symbolsLayer ? 'ltr' : 'rtl'}
        className={compact ? 'space-y-1' : 'space-y-1.5'}
      >
        {rows.map((row, rIdx) => (
          <div
            key={rIdx}
            className={`grid grid-cols-10 ${compact ? 'gap-0.5' : 'gap-1'}`}
          >
            {row.map((keyDef) => {
              const isAccent = Boolean(keyDef.isDiacritic);
              return (
                <button
                  key={`${rIdx}-${keyDef.label}-${keyDef.value}`}
                  type="button"
                  onClick={() => handlePressValue(keyDef.value)}
                  className={`${
                    compact ? 'min-h-[34px] rounded-lg' : 'min-h-[46px] rounded-xl'
                  } border px-0.5 py-0.5 flex flex-col items-center justify-center shadow-xs active:scale-[0.96] transition select-none cursor-pointer ${
                    isAccent
                      ? 'border-emerald-600/35 bg-emerald-500/12 hover:bg-emerald-500/22 text-[var(--emerald-primary)]'
                      : 'border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-subtle)] text-[var(--text-primary)]'
                  }`}
                >
                  <span
                    dir={symbolsLayer ? 'ltr' : 'rtl'}
                    className={`font-arabi-malayalam font-bold leading-tight ${
                      compact ? 'text-sm sm:text-base' : 'text-lg sm:text-xl'
                    }`}
                  >
                    {keyDef.label}
                  </span>
                  {keyDef.hint && (
                    <span
                      className={`font-malayalam font-semibold leading-none text-[var(--text-muted)] truncate max-w-full ${
                        compact ? 'text-[7.5px] sm:text-[8.5px]' : 'text-[9px] sm:text-[10px]'
                      }`}
                    >
                      {keyDef.hint}
                    </span>
                  )}
                </button>
              );
            })}
          </div>
        ))}
      </div>

      {/* Bottom Utility Row */}
      <div dir="ltr" className="flex items-center gap-1 pt-0.5">
        <button
          type="button"
          onClick={() => setSymbolsLayer((v) => !v)}
          className={`${
            compact ? 'min-w-[44px] h-9 text-[11px] rounded-lg px-1.5' : 'min-w-[58px] h-11 text-xs rounded-xl px-2.5'
          } border font-extrabold transition active:scale-[0.97] cursor-pointer select-none ${
            symbolsLayer
              ? 'border-[var(--emerald-primary)] bg-[var(--emerald-primary)] text-white'
              : 'border-[var(--border-color)] bg-[var(--bg-card)] text-[var(--emerald-primary)] hover:bg-[var(--bg-subtle)]'
          }`}
        >
          {symbolsLayer ? 'അ/ع' : '?123'}
        </button>

        <button
          type="button"
          onClick={() => handlePressValue('،')}
          className={`${
            compact ? 'w-8 h-9 text-base rounded-lg' : 'w-10 h-11 text-lg rounded-xl'
          } border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-subtle)] font-arabi-malayalam font-bold text-[var(--text-primary)] active:scale-[0.97] transition cursor-pointer select-none`}
          aria-label="Arabic Comma"
        >
          ،
        </button>

        <button
          type="button"
          onClick={onSpace}
          className={`flex-1 ${
            compact ? 'h-9 rounded-lg text-[11px]' : 'h-11 rounded-xl text-xs'
          } border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-subtle)] flex items-center justify-center gap-1 font-malayalam font-bold text-[var(--text-primary)] active:scale-[0.98] transition cursor-pointer select-none`}
          aria-label="Space"
        >
          <Space className={`${compact ? 'w-3.5 h-3.5' : 'w-4 h-4'} text-[var(--text-muted)]`} />
          <span>സ്പേസ്</span>
        </button>

        <button
          type="button"
          onClick={() => handlePressValue('.')}
          className={`${
            compact ? 'w-8 h-9 text-base rounded-lg' : 'w-10 h-11 text-lg rounded-xl'
          } border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-subtle)] font-bold text-[var(--text-primary)] active:scale-[0.97] transition cursor-pointer select-none`}
          aria-label="Period"
        >
          .
        </button>

        <button
          type="button"
          onClick={() => handlePressValue('؟')}
          className={`${
            compact ? 'w-8 h-9 text-base rounded-lg' : 'w-10 h-11 text-lg rounded-xl'
          } border border-[var(--border-color)] bg-[var(--bg-card)] hover:bg-[var(--bg-subtle)] font-arabi-malayalam font-bold text-[var(--text-primary)] active:scale-[0.97] transition cursor-pointer select-none`}
          aria-label="Arabic Question Mark"
        >
          ؟
        </button>

        <button
          type="button"
          onClick={handleReturn}
          className={`${
            compact ? 'min-w-[44px] h-9 rounded-lg px-2' : 'min-w-[76px] h-11 rounded-xl px-2.5'
          } border border-emerald-600/40 bg-[var(--emerald-primary)] text-white hover:brightness-105 flex items-center justify-center gap-1 text-xs font-bold active:scale-[0.97] transition cursor-pointer select-none`}
          aria-label="Return"
        >
          <CornerDownLeft className="w-4 h-4" />
          {!compact && <span>Return</span>}
        </button>
      </div>
    </div>
  );
}
