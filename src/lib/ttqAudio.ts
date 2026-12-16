'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { everyAyahAudioUrl, reciterById } from '@/lib/apiConfig';

export interface SurahAyahRef {
  surah: number;
  ayah: number;
}

export function parseSurahAyahRef(refText: string): SurahAyahRef | null {
  const match = refText.match(/(\d{1,3})\s*:\s*(\d{1,3})/);
  if (!match) return null;
  const surah = Number(match[1]);
  const ayah = Number(match[2]);
  if (!Number.isFinite(surah) || !Number.isFinite(ayah) || surah < 1 || surah > 114 || ayah < 1) {
    return null;
  }
  return { surah, ayah };
}

const SINGLE_LETTER_SPOKEN: Record<string, string> = {
  أ: 'ألف',
  ا: 'ألف',
  ء: 'همزة',
  ب: 'باء',
  ت: 'تاء',
  ث: 'ثاء',
  ج: 'جيم',
  ح: 'حاء',
  خ: 'خاء',
  د: 'دال',
  ذ: 'ذال',
  ر: 'راء',
  ز: 'زاي',
  س: 'سين',
  ش: 'شين',
  ص: 'صاد',
  ض: 'ضاد',
  ط: 'طاء',
  ظ: 'ظاء',
  ع: 'عين',
  غ: 'غين',
  ف: 'فاء',
  ق: 'قاف',
  ك: 'كاف',
  ل: 'لام',
  م: 'ميم',
  ن: 'نون',
  ه: 'هاء',
  'هـ': 'هاء',
  و: 'واو',
  ي: 'ياء',
};

function sanitizeArabicForSpeech(raw: string): string {
  const trimmed = raw.trim();
  if (SINGLE_LETTER_SPOKEN[trimmed]) {
    return SINGLE_LETTER_SPOKEN[trimmed];
  }
  return trimmed
    .replace(/[۝﴿﴾٠-٩0-9]/g, ' ')
    .replace(/·/g, ' ، ')
    .replace(/ـ/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

export function useTtqAudio(
  reciterId: string,
  onError?: (message: string) => void
) {
  const [activeKey, setActiveKey] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const activeKeyRef = useRef<string | null>(null);

  const stop = useCallback(() => {
    if (audioRef.current) {
      try {
        audioRef.current.pause();
        audioRef.current.src = '';
      } catch {
        // ignore audio stop errors
      }
      audioRef.current = null;
    }
    if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
      try {
        window.speechSynthesis.cancel();
      } catch {
        // ignore speech cancel errors
      }
    }
    activeKeyRef.current = null;
    setActiveKey(null);
    setIsLoading(false);
  }, []);

  useEffect(() => stop, [stop]);

  const playAyah = useCallback(
    async (key: string, surah: number, ayah: number) => {
      if (activeKeyRef.current === key) {
        stop();
        return;
      }
      stop();
      if (typeof Audio === 'undefined') {
        onError?.('Audio playback is unavailable in this browser.');
        return;
      }

      const reciter = reciterById(reciterId);
      const url = everyAyahAudioUrl(reciter, surah, ayah);
      const audio = new Audio(url);
      audio.preload = 'auto';
      audioRef.current = audio;
      activeKeyRef.current = key;
      setActiveKey(key);
      setIsLoading(true);

      audio.onplaying = () => {
        if (activeKeyRef.current === key) {
          setIsLoading(false);
        }
      };
      audio.onended = () => {
        if (activeKeyRef.current === key) {
          activeKeyRef.current = null;
          setActiveKey(null);
          setIsLoading(false);
        }
      };
      audio.onerror = () => {
        if (activeKeyRef.current === key) {
          activeKeyRef.current = null;
          setActiveKey(null);
          setIsLoading(false);
          onError?.('Could not load ayah audio. Check your connection.');
        }
      };

      try {
        await audio.play();
      } catch {
        if (activeKeyRef.current === key) {
          activeKeyRef.current = null;
          setActiveKey(null);
          setIsLoading(false);
          onError?.('Could not start audio playback.');
        }
      }
    },
    [onError, reciterId, stop]
  );

  const playArabicText = useCallback(
    (key: string, arabicText: string) => {
      if (activeKeyRef.current === key) {
        stop();
        return;
      }
      stop();

      if (typeof window === 'undefined' || !('speechSynthesis' in window)) {
        onError?.('Arabic speech playback is not supported on this browser.');
        return;
      }

      const cleaned = sanitizeArabicForSpeech(arabicText);
      if (!cleaned) return;

      const synth = window.speechSynthesis;
      const utterance = new SpeechSynthesisUtterance(cleaned);
      utterance.lang = 'ar-SA';
      utterance.rate = 0.85;

      const voices = synth.getVoices();
      const arabicVoice =
        voices.find((v) => v.lang.toLowerCase().startsWith('ar-sa')) ??
        voices.find((v) => v.lang.toLowerCase().startsWith('ar'));
      if (arabicVoice) {
        utterance.voice = arabicVoice;
      }

      activeKeyRef.current = key;
      setActiveKey(key);
      setIsLoading(false);

      utterance.onend = () => {
        if (activeKeyRef.current === key) {
          activeKeyRef.current = null;
          setActiveKey(null);
        }
      };
      utterance.onerror = () => {
        if (activeKeyRef.current === key) {
          activeKeyRef.current = null;
          setActiveKey(null);
        }
      };

      try {
        synth.speak(utterance);
      } catch {
        activeKeyRef.current = null;
        setActiveKey(null);
        onError?.('Arabic speech playback failed.');
      }
    },
    [onError, stop]
  );

  return {
    activeKey,
    isLoading,
    playAyah,
    playArabicText,
    stop,
  };
}
