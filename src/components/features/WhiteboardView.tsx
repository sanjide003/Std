'use client';

import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  AlignCenter,
  AlignLeft,
  AlignRight,
  ArrowLeft,
  Bold,
  Check,
  Copy,
  Delete,
  Download,
  Eraser,
  Grid,
  GripHorizontal,
  Image as ImageIcon,
  Keyboard,
  Loader2,
  Maximize2,
  Minimize2,
  Minus,
  PenTool,
  Pencil,
  PencilLine,
  Plus,
  Save,
  Share2,
  Sparkles,
  Trash2,
  Undo2,
  Wand2,
  X,
  Zap,
} from 'lucide-react';
import { ArabiMalayalamKeyboard } from '@/components/ArabiMalayalamKeyboard';
import { useIbadia } from '@/context/IbadiaProvider';
import {
  backspaceAtCursor,
  insertSmartDiacriticAtCursor,
  insertTextAtCursor,
} from '@/lib/arabiMalayalamEngine';
import {
  HARAKAT_MARKS,
  applyHarakatAtCluster,
  attachHandwrittenHarakat,
  isCombiningArabicString,
  splitIntoClusters,
} from '@/lib/arabicHarakatHelper';
import {
  BoardLang,
  QUICK_PHRASES,
  autoVocalizeHarakat,
  convertPhoneticToArabiMalayalam,
  getSmartSuggestionsForLanguage,
} from '@/lib/whiteboardIntelligence';
import {
  SavedWebWhiteboardNote,
  deleteSavedWhiteboardNote,
  loadSavedWhiteboards,
  nextUntitledBoardTitle,
  renameSavedWhiteboardNote,
  saveNewWhiteboardNote,
  updateSavedWhiteboardNote,
} from '@/lib/whiteboardStorage';
import {
  CARD_BOTTOM_FOOTER_RESERVE,
  CARD_HIDPI_SCALE,
  CARD_LOGICAL_WIDTH,
  CARD_SIDE_PAD,
  CARD_TOP_PAD,
  drawUnifiedCardShell,
  ensureExportFontsReady,
  exportPngBlobAction,
  formatUnifiedExportText,
} from '@/lib/cardExport';

type ToolMode = 'type' | 'draw' | 'handwrite';
type LineAlign = 'right' | 'center' | 'left';

interface BoardLine {
  id: string;
  text: string;
  language: BoardLang;
  fontSize: number;
  color: string;
  isBold: boolean;
  align: LineAlign;
}

interface StrokePointTimed {
  x: number;
  y: number;
  t: number;
}

interface DrawStroke {
  points: StrokePointTimed[];
  color: string;
  width: number;
}

const INK_COLORS = [
  '#0f172a',
  '#047857',
  '#dc2626',
  '#1d4ed8',
  '#b45309',
];

const QUICK_HARAKAT_STRIP: Array<{ label: string; mark: string; title: string }> = [
  { label: 'ـَ', mark: HARAKAT_MARKS.FATHA, title: 'Fatha' },
  { label: 'ـِ', mark: HARAKAT_MARKS.KASRA, title: 'Kasra' },
  { label: 'ـُ', mark: HARAKAT_MARKS.DAMMA, title: 'Damma' },
  { label: 'ـْ', mark: HARAKAT_MARKS.SUKUN, title: 'Sukun' },
  { label: 'ـّ', mark: HARAKAT_MARKS.SHADDA, title: 'Shadda' },
  { label: 'ـً', mark: HARAKAT_MARKS.FATHATAN, title: 'Fathatan' },
  { label: 'ـٍ', mark: HARAKAT_MARKS.KASRATAN, title: 'Kasratan' },
  { label: 'ـٌ', mark: HARAKAT_MARKS.DAMMATAN, title: 'Dammatan' },
];

let lineIdSeq = 1;
function makeLineId(): string {
  lineIdSeq += 1;
  return `wb-line-${lineIdSeq}-${Date.now()}`;
}

function defaultAlignForLang(lang: BoardLang): LineAlign {
  return lang === 'arabiMalayalam' || lang === 'arabic' ? 'right' : 'left';
}

function isRtlLang(lang: BoardLang): boolean {
  return lang === 'arabiMalayalam' || lang === 'arabic';
}

function fontClassForLang(lang: BoardLang): string {
  if (lang === 'arabiMalayalam') return 'font-arabi-malayalam';
  if (lang === 'arabic') return 'font-arabic';
  if (lang === 'malayalam') return 'font-malayalam';
  return 'font-sans';
}

function drawStrokeOnCanvas(
  ctx: CanvasRenderingContext2D,
  s: DrawStroke,
  alpha = 1
) {
  if (s.points.length === 0) return;
  ctx.save();
  ctx.globalAlpha = alpha;
  const first = s.points[0];
  const last = s.points[s.points.length - 1];
  const span = Math.hypot(last.x - first.x, last.y - first.y);
  if (s.points.length === 1 || (s.points.length <= 2 && span < 2.5)) {
    ctx.fillStyle = s.color;
    ctx.beginPath();
    ctx.arc(first.x, first.y, Math.max(2.6, s.width * 0.65), 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
    return;
  }

  ctx.strokeStyle = s.color;
  ctx.lineWidth = s.width;
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
  ctx.beginPath();
  ctx.moveTo(first.x, first.y);
  for (let i = 1; i < s.points.length; i++) {
    ctx.lineTo(s.points[i].x, s.points[i].y);
  }
  ctx.stroke();
  ctx.restore();
}

function buildInitialLines(seed: string): BoardLine[] {
  const parts = seed ? seed.split('\n') : [''];
  return parts.map((text) => ({
    id: makeLineId(),
    text,
    language: 'arabiMalayalam',
    fontSize: 34,
    color: INK_COLORS[0],
    isBold: false,
    align: 'right',
  }));
}

export function WhiteboardView() {
  const { t, whiteboardSeedText, consumeWhiteboardSeed, showToast } = useIbadia();

  const [language, setLanguage] = useState<BoardLang>('arabiMalayalam');
  const [lines, setLines] = useState<BoardLine[]>(() =>
    buildInitialLines(whiteboardSeedText)
  );
  const [activeLineId, setActiveLineId] = useState<string>(
    () => lines[0]?.id ?? makeLineId()
  );
  const [undoStack, setUndoStack] = useState<BoardLine[][]>([]);

  const [fontSize, setFontSize] = useState(34);
  const [inkColor, setInkColor] = useState(INK_COLORS[0]);
  const [isBold, setIsBold] = useState(false);
  const [textAlign, setTextAlign] = useState<LineAlign>('right');
  const [toolMode, setToolMode] = useState<ToolMode>('type');

  // Floating keyboard starts closed until tapped open by user
  const [showKeyboard, setShowKeyboard] = useState(false);
  const [kbMinimized, setKbMinimized] = useState(false);
  const [kbSize, setKbSize] = useState<'S' | 'M' | 'L'>('M');
  const [kbWidthOverride, setKbWidthOverride] = useState<number | null>(null);
  const [kbPos, setKbPos] = useState<{ x: number; y: number } | null>(null);

  // Handwriting + Auto-Convert
  const [autoConvert, setAutoConvert] = useState(true);
  const [strokes, setStrokes] = useState<DrawStroke[]>([]);
  const [pendingStrokes, setPendingStrokes] = useState<DrawStroke[]>([]);
  const [isRecognizing, setIsRecognizing] = useState(false);
  const [candidates, setCandidates] = useState<string[]>([]);
  const [lastInsertMeta, setLastInsertMeta] = useState<{
    lineId: string;
    start: number;
    end: number;
  } | null>(null);

  // 4-Language Phonetic + Smart Assist
  const [showSmartBar, setShowSmartBar] = useState(false);
  const [showGrid, setShowGrid] = useState(true);
  const [phoneticInput, setPhoneticInput] = useState('');
  const [selectedClusterIdx, setSelectedClusterIdx] = useState<number | null>(null);
  const [copied, setCopied] = useState(false);
  const [exportingPng, setExportingPng] = useState(false);

  // Start Gallery vs Active Editor ('gallery' unless opened with Converter seed)
  const [viewMode, setViewMode] = useState<'gallery' | 'editor'>(() =>
    whiteboardSeedText ? 'editor' : 'gallery'
  );

  // Local Saved Whiteboards (localStorage only)
  const [savedNotes, setSavedNotes] = useState<SavedWebWhiteboardNote[]>([]);
  const [currentNoteId, setCurrentNoteId] = useState<string | null>(null);
  const [currentNoteTitle, setCurrentNoteTitle] = useState<string | null>(null);
  const [showSaveModal, setShowSaveModal] = useState(false);
  const [saveTitleInput, setSaveTitleInput] = useState('');
  const [renamingNoteId, setRenamingNoteId] = useState<string | null>(null);
  const [renameTitleInput, setRenameTitleInput] = useState('');

  const boardContainerRef = useRef<HTMLDivElement | null>(null);
  const floatingKbRef = useRef<HTMLDivElement | null>(null);
  const dragStateRef = useRef<{
    mode: 'move' | 'resize';
    startClientX: number;
    startClientY: number;
    origX: number;
    origY: number;
    origW: number;
  } | null>(null);

  const lineInputRefs = useRef<Record<string, HTMLInputElement | null>>({});
  const cursorMapRef = useRef<Record<string, number>>({});
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const activeStrokeRef = useRef<DrawStroke | null>(null);
  const convertHandwritingRef = useRef<() => Promise<void>>(async () => {});

  useEffect(() => {
    const raf = requestAnimationFrame(() => {
      setSavedNotes(loadSavedWhiteboards());
    });
    return () => cancelAnimationFrame(raf);
  }, []);

  useEffect(() => {
    if (whiteboardSeedText) {
      consumeWhiteboardSeed();
    }
  }, [whiteboardSeedText, consumeWhiteboardSeed]);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    ctx.clearRect(0, 0, canvas.width, canvas.height);
    for (const s of strokes) {
      drawStrokeOnCanvas(ctx, s, 1);
    }
    for (const p of pendingStrokes) {
      drawStrokeOnCanvas(ctx, p, 0.78);
    }
  }, [strokes, pendingStrokes]);

  const activeLine = useMemo(
    () => lines.find((l) => l.id === activeLineId) ?? lines[0],
    [lines, activeLineId]
  );

  const isRtl = isRtlLang(language);
  const supportsArabicKeyboard =
    language === 'arabiMalayalam' || language === 'arabic';
  const hasAnyBoardText = lines.some((l) => l.text.trim().length > 0);
  const fullBoardText = useMemo(
    () => formatUnifiedExportText(lines.map((l) => l.text)),
    [lines]
  );

  const activeClusters = useMemo(() => {
    if (!activeLine || !supportsArabicKeyboard) return [];
    return splitIntoClusters(activeLine.text);
  }, [activeLine, supportsArabicKeyboard]);

  const effectiveClusterIdx = useMemo(() => {
    if (activeClusters.length === 0) return null;
    if (
      selectedClusterIdx !== null &&
      selectedClusterIdx >= 0 &&
      selectedClusterIdx < activeClusters.length &&
      activeClusters[selectedClusterIdx].isArabicBase
    ) {
      return selectedClusterIdx;
    }
    for (let i = activeClusters.length - 1; i >= 0; i--) {
      if (activeClusters[i].isArabicBase) return i;
    }
    return null;
  }, [activeClusters, selectedClusterIdx]);

  const phoneticConverted = useMemo(
    () => convertPhoneticToArabiMalayalam(phoneticInput),
    [phoneticInput]
  );

  const smartSuggestions = useMemo(
    () =>
      getSmartSuggestionsForLanguage(
        language,
        activeLine?.text ?? '',
        phoneticInput
      ),
    [language, activeLine?.text, phoneticInput]
  );

  const quickPhrases = QUICK_PHRASES[language];

  const pushUndo = (snapshot: BoardLine[]) => {
    setUndoStack((prev) => [...prev.slice(-24), snapshot.map((l) => ({ ...l }))]);
  };

  const handleUndoText = () => {
    setUndoStack((prev) => {
      if (prev.length === 0) return prev;
      const previous = prev[prev.length - 1];
      setLines(previous);
      if (previous.length > 0) {
        setActiveLineId(previous[previous.length - 1].id);
      }
      return prev.slice(0, -1);
    });
  };

  const getLineCursorPos = (line: BoardLine): number => {
    const el = lineInputRefs.current[line.id];
    if (el && typeof el.selectionStart === 'number') {
      return el.selectionEnd ?? el.selectionStart;
    }
    const saved = cursorMapRef.current[line.id];
    if (typeof saved === 'number') {
      return Math.max(0, Math.min(saved, line.text.length));
    }
    return line.text.length;
  };

  const focusLineAt = (lineId: string, cursorPos: number) => {
    cursorMapRef.current[lineId] = cursorPos;
    requestAnimationFrame(() => {
      const el = lineInputRefs.current[lineId];
      if (el) {
        el.focus();
        el.setSelectionRange(cursorPos, cursorPos);
      }
    });
  };

  const commitActiveLineEdit = (
    lineId: string,
    nextText: string,
    nextCursorPos: number,
    recordUndo = true
  ) => {
    if (recordUndo) {
      pushUndo(lines);
    }
    setLines((prev) =>
      prev.map((l) => (l.id === lineId ? { ...l, text: nextText } : l))
    );
    focusLineAt(lineId, nextCursorPos);
  };

  const updateActiveLineStyle = (patch: Partial<BoardLine>) => {
    if (!activeLine) return;
    setLines((prev) =>
      prev.map((l) => (l.id === activeLine.id ? { ...l, ...patch } : l))
    );
  };

  const handleSelectLanguage = (nextLang: BoardLang) => {
    const nextAlign = defaultAlignForLang(nextLang);
    setLanguage(nextLang);
    setTextAlign(nextAlign);
    setSelectedClusterIdx(null);
    if (nextLang !== 'arabiMalayalam' && nextLang !== 'arabic') {
      setShowKeyboard(false);
      setKbMinimized(false);
    }
    if (activeLine && !activeLine.text.trim()) {
      updateActiveLineStyle({ language: nextLang, align: nextAlign });
    }
  };

  const handleAddLineBelow = (
    afterLineId: string,
    splitAtCursor?: number
  ) => {
    pushUndo(lines);
    const idx = lines.findIndex((l) => l.id === afterLineId);
    const source = idx >= 0 ? lines[idx] : activeLine;
    const newId = makeLineId();

    let updatedSourceText = source?.text ?? '';
    let newLineText = '';
    if (typeof splitAtCursor === 'number' && source) {
      updatedSourceText = source.text.slice(0, splitAtCursor);
      newLineText = source.text.slice(splitAtCursor);
    }

    const newLine: BoardLine = {
      id: newId,
      text: newLineText,
      language,
      fontSize,
      color: inkColor,
      isBold,
      align: textAlign,
    };

    const nextLines = [...lines];
    if (idx >= 0) {
      nextLines[idx] = { ...nextLines[idx], text: updatedSourceText };
      nextLines.splice(idx + 1, 0, newLine);
    } else {
      nextLines.push(newLine);
    }
    setLines(nextLines);
    setActiveLineId(newId);
    focusLineAt(newId, 0);
  };

  const handleKeyDiacritic = (mark: string) => {
    if (!activeLine) return;
    const res = insertSmartDiacriticAtCursor(
      activeLine.text,
      getLineCursorPos(activeLine),
      mark
    );
    commitActiveLineEdit(activeLine.id, res.text, res.cursorPos);
  };

  const handleKeyText = (txt: string) => {
    if (!activeLine) return;
    if (txt === '\n') {
      handleAddLineBelow(activeLine.id, getLineCursorPos(activeLine));
      return;
    }
    const res = insertTextAtCursor(
      activeLine.text,
      getLineCursorPos(activeLine),
      txt
    );
    commitActiveLineEdit(activeLine.id, res.text, res.cursorPos);
  };

  const handleBackspace = () => {
    if (!activeLine) return;
    const cursor = getLineCursorPos(activeLine);
    if (cursor === 0 && lines.length > 1) {
      const idx = lines.findIndex((l) => l.id === activeLine.id);
      if (idx > 0) {
        pushUndo(lines);
        const prevLine = lines[idx - 1];
        const mergeCursor = prevLine.text.length;
        const merged = prevLine.text + activeLine.text;
        const nextLines = lines
          .map((l, i) => (i === idx - 1 ? { ...l, text: merged } : l))
          .filter((_, i) => i !== idx);
        setLines(nextLines);
        setActiveLineId(prevLine.id);
        focusLineAt(prevLine.id, mergeCursor);
        return;
      }
    }
    const res = backspaceAtCursor(activeLine.text, cursor);
    commitActiveLineEdit(activeLine.id, res.text, res.cursorPos);
  };

  const handleApplyClusterHarakat = (mark: string) => {
    if (!activeLine || effectiveClusterIdx === null) return;
    const updated = applyHarakatAtCluster(
      activeLine.text,
      effectiveClusterIdx,
      mark
    );
    commitActiveLineEdit(activeLine.id, updated, updated.length);
  };

  const handleClearClusterHarakat = () => {
    if (!activeLine || effectiveClusterIdx === null) return;
    const updated = activeClusters
      .map((c, idx) =>
        idx === effectiveClusterIdx ? c.baseText : `${c.baseText}${c.marks}`
      )
      .join('');
    commitActiveLineEdit(activeLine.id, updated, updated.length);
  };

  const handleAutoHarakat = () => {
    if (!supportsArabicKeyboard) return;
    const isAM = language === 'arabiMalayalam';

    if (activeLine && activeLine.text.trim()) {
      const vocalized = autoVocalizeHarakat(activeLine.text, isAM);
      commitActiveLineEdit(activeLine.id, vocalized, vocalized.length);
      showToast(t.whiteboardAutoHarakatApplied);
      return;
    }

    let changed = false;
    const nextLines = lines.map((line) => {
      if (!line.text.trim()) return line;
      const v = autoVocalizeHarakat(line.text, line.language === 'arabiMalayalam');
      if (v !== line.text) changed = true;
      return { ...line, text: v };
    });
    if (changed) {
      pushUndo(lines);
      setLines(nextLines);
      showToast(t.whiteboardAutoHarakatApplied);
    }
  };

  const insertPhraseOrWord = (value: string) => {
    if (!activeLine || !value.trim()) return;
    const cursor = getLineCursorPos(activeLine);
    const before = activeLine.text.slice(0, cursor);
    const after = activeLine.text.slice(cursor);
    const needsLeadingSpace = before.length > 0 && !/[\s\n]$/.test(before);
    const needsTrailingSpace = after.length > 0 && !/^[\s\n]/.test(after);
    const insertion = `${needsLeadingSpace ? ' ' : ''}${value}${
      needsTrailingSpace ? ' ' : ''
    }`;
    const nextText = `${before}${insertion}${after}`;
    const nextCursor =
      before.length + (needsLeadingSpace ? 1 : 0) + value.length;
    commitActiveLineEdit(activeLine.id, nextText, nextCursor);
  };

  const handleInsertPhonetic = () => {
    const target =
      language === 'arabiMalayalam'
        ? phoneticConverted.arabiMalayalam
        : language === 'malayalam'
        ? phoneticConverted.malayalam
        : phoneticInput.trim();
    if (!target) return;
    insertPhraseOrWord(target);
    setPhoneticInput('');
  };

  const pointerPos = (
    e: React.PointerEvent<HTMLCanvasElement>
  ): StrokePointTimed => {
    const rect = e.currentTarget.getBoundingClientRect();
    const scaleX = e.currentTarget.width / Math.max(1, rect.width);
    const scaleY = e.currentTarget.height / Math.max(1, rect.height);
    return {
      x: (e.clientX - rect.left) * scaleX,
      y: (e.clientY - rect.top) * scaleY,
      t: Date.now(),
    };
  };

  const isCanvasActive = toolMode === 'draw' || toolMode === 'handwrite';

  const handlePointerDown = (e: React.PointerEvent<HTMLCanvasElement>) => {
    if (!isCanvasActive) return;
    e.currentTarget.setPointerCapture(e.pointerId);
    const pt = pointerPos(e);
    const stroke: DrawStroke = {
      points: [pt],
      color: toolMode === 'handwrite' ? '#047857' : inkColor,
      width: toolMode === 'handwrite' ? 4.4 : 4,
    };
    activeStrokeRef.current = stroke;

    const canvas = canvasRef.current;
    const ctx = canvas?.getContext('2d');
    if (ctx) {
      drawStrokeOnCanvas(ctx, stroke, toolMode === 'handwrite' ? 0.85 : 1);
    }
  };

  const handlePointerMove = (e: React.PointerEvent<HTMLCanvasElement>) => {
    if (!isCanvasActive || !activeStrokeRef.current) return;
    const pt = pointerPos(e);
    activeStrokeRef.current.points.push(pt);

    const canvas = canvasRef.current;
    const ctx = canvas?.getContext('2d');
    if (ctx && activeStrokeRef.current.points.length >= 2) {
      const pts = activeStrokeRef.current.points;
      const a = pts[pts.length - 2];
      const b = pts[pts.length - 1];
      ctx.strokeStyle = activeStrokeRef.current.color;
      ctx.lineWidth = activeStrokeRef.current.width;
      ctx.lineCap = 'round';
      ctx.beginPath();
      ctx.moveTo(a.x, a.y);
      ctx.lineTo(b.x, b.y);
      ctx.stroke();
    }
  };

  const handlePointerUp = () => {
    const finished = activeStrokeRef.current;
    activeStrokeRef.current = null;
    if (!finished || finished.points.length === 0) return;

    const pts = finished.points;
    const isSingleDot =
      pts.length === 1 ||
      Math.hypot(
        pts[pts.length - 1].x - pts[0].x,
        pts[pts.length - 1].y - pts[0].y
      ) < 2.2;
    const normalized: DrawStroke = isSingleDot
      ? {
          ...finished,
          points: [
            pts[0],
            { x: pts[0].x + 1.5, y: pts[0].y + 0.3, t: pts[0].t + 15 },
          ],
        }
      : finished;

    if (toolMode === 'handwrite') {
      setPendingStrokes((prev) => [...prev, normalized]);
    } else {
      setStrokes((prev) => [...prev, normalized]);
    }
  };

  const handleConvertHandwriting = async () => {
    if (pendingStrokes.length === 0 || isRecognizing || !activeLine) return;
    setIsRecognizing(true);
    try {
      let minX = Infinity;
      let minY = Infinity;
      let maxX = 0;
      let maxY = 0;
      for (const s of pendingStrokes) {
        for (const p of s.points) {
          if (p.x < minX) minX = p.x;
          if (p.y < minY) minY = p.y;
          if (p.x > maxX) maxX = p.x;
          if (p.y > maxY) maxY = p.y;
        }
      }
      if (!Number.isFinite(minX)) minX = 0;
      if (!Number.isFinite(minY)) minY = 0;

      const offsetX = Math.max(0, minX - 24);
      const offsetY = Math.max(0, minY - 24);
      const boxW = Math.max(240, maxX - offsetX + 48);
      const boxH = Math.max(180, maxY - offsetY + 48);

      const apiLang =
        language === 'malayalam' ? 'ml' : language === 'english' ? 'en' : 'ar';

      const res = await fetch('/api/handwriting', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          language: apiLang,
          writingWidth: boxW,
          writingHeight: boxH,
          strokes: pendingStrokes.map((s) =>
            s.points.map((p) => ({
              x: p.x - offsetX,
              y: p.y - offsetY,
              t: p.t,
            }))
          ),
        }),
      });

      const data = (await res.json()) as { candidates?: string[] };
      const rawCandidates = Array.isArray(data?.candidates) ? data.candidates : [];
      const rawOffsetStrokes = pendingStrokes.map((s) =>
        s.points.map((p) => ({ x: p.x, y: p.y }))
      );

      if (rawCandidates.length === 0) {
        if (isRtl) {
          const soloMark = attachHandwrittenHarakat({
            recognizedText: '',
            strokes: rawOffsetStrokes,
            enableArabiMalayalamNuqta: language === 'arabiMalayalam',
          });
          if (isCombiningArabicString(soloMark)) {
            handleKeyDiacritic(soloMark);
            setPendingStrokes([]);
            return;
          }
        }
        setPendingStrokes([]);
        showToast('No matching text recognized');
        return;
      }

      let bestMatch = rawCandidates[0];
      if (isRtl) {
        const enhanced = attachHandwrittenHarakat({
          recognizedText: bestMatch,
          strokes: rawOffsetStrokes,
          enableArabiMalayalamNuqta: language === 'arabiMalayalam',
        });
        if (isCombiningArabicString(enhanced)) {
          handleKeyDiacritic(enhanced);
          setPendingStrokes([]);
          return;
        }
        bestMatch = enhanced;
      }

      const mergedCandidates = [
        bestMatch,
        ...rawCandidates.filter((c) => c !== bestMatch),
      ];
      setCandidates(mergedCandidates);

      const cursor = getLineCursorPos(activeLine);
      const before = activeLine.text.slice(0, cursor);
      const after = activeLine.text.slice(cursor);
      const needsSpace = before.length > 0 && !/[\s\n]$/.test(before);
      const insertion = `${needsSpace ? ' ' : ''}${bestMatch}`;
      const nextText = `${before}${insertion}${after}`;
      const startIdx = before.length + (needsSpace ? 1 : 0);
      const endIdx = startIdx + bestMatch.length;
      setLastInsertMeta({ lineId: activeLine.id, start: startIdx, end: endIdx });
      commitActiveLineEdit(activeLine.id, nextText, endIdx);
      setPendingStrokes([]);
    } catch {
      showToast('No matching text recognized');
    } finally {
      setIsRecognizing(false);
    }
  };

  useEffect(() => {
    convertHandwritingRef.current = handleConvertHandwriting;
  });

  // Auto-convert handwriting ~1.4s after last pen lift when Auto-Convert is enabled
  useEffect(() => {
    if (
      toolMode !== 'handwrite' ||
      !autoConvert ||
      pendingStrokes.length === 0 ||
      isRecognizing
    ) {
      return;
    }
    const timer = window.setTimeout(() => {
      void convertHandwritingRef.current();
    }, 1400);
    return () => window.clearTimeout(timer);
  }, [pendingStrokes, toolMode, autoConvert, isRecognizing]);

  const handlePickCandidate = (candidate: string) => {
    if (!lastInsertMeta) return;
    const target = lines.find((l) => l.id === lastInsertMeta.lineId);
    if (!target) return;
    const { start, end } = lastInsertMeta;
    if (start < 0 || end > target.text.length || start > end) return;
    const nextText = `${target.text.slice(0, start)}${candidate}${target.text.slice(
      end
    )}`;
    const nextEnd = start + candidate.length;
    setLastInsertMeta({ lineId: target.id, start, end: nextEnd });
    commitActiveLineEdit(target.id, nextText, nextEnd);
  };

  const presetWidthPx = kbSize === 'S' ? 350 : kbSize === 'L' ? 580 : 460;

  const startKbDrag = (
    e: React.PointerEvent<HTMLElement>,
    mode: 'move' | 'resize'
  ) => {
    e.stopPropagation();
    e.currentTarget.setPointerCapture(e.pointerId);
    const board = boardContainerRef.current;
    const kb = floatingKbRef.current;
    if (!board || !kb) return;
    const boardRect = board.getBoundingClientRect();
    const kbRect = kb.getBoundingClientRect();
    dragStateRef.current = {
      mode,
      startClientX: e.clientX,
      startClientY: e.clientY,
      origX: kbRect.left - boardRect.left,
      origY: kbRect.top - boardRect.top,
      origW: kbRect.width,
    };
  };

  const moveKbDrag = (e: React.PointerEvent<HTMLElement>) => {
    const st = dragStateRef.current;
    const board = boardContainerRef.current;
    const kb = floatingKbRef.current;
    if (!st || !board || !kb) return;
    const boardW = board.clientWidth;
    const boardH = board.clientHeight;
    const margin = 8;

    if (st.mode === 'move') {
      const kbW = kb.offsetWidth;
      const kbH = kb.offsetHeight;
      const maxX = Math.max(margin, boardW - kbW - margin);
      const maxY = Math.max(margin, boardH - kbH - margin);
      const nextX = Math.max(
        margin,
        Math.min(maxX, st.origX + (e.clientX - st.startClientX))
      );
      const nextY = Math.max(
        margin,
        Math.min(maxY, st.origY + (e.clientY - st.startClientY))
      );
      setKbPos({ x: nextX, y: nextY });
    } else {
      const minW = Math.min(316, boardW - margin * 2);
      const maxW = Math.max(minW, boardW - margin * 2);
      const nextW = Math.max(
        minW,
        Math.min(maxW, st.origW + (e.clientX - st.startClientX))
      );
      setKbWidthOverride(nextW);
    }
  };

  const endKbDrag = () => {
    dragStateRef.current = null;
  };

  const openSaveModal = () => {
    setSavedNotes(loadSavedWhiteboards());
    setSaveTitleInput(currentNoteTitle ?? '');
    setShowSaveModal(true);
  };

  const handleOpenNewBoard = () => {
    const fresh = buildInitialLines('');
    setLanguage('arabiMalayalam');
    setLines(fresh);
    setActiveLineId(fresh[0].id);
    setFontSize(34);
    setInkColor(INK_COLORS[0]);
    setIsBold(false);
    setTextAlign('right');
    setToolMode('type');
    setStrokes([]);
    setPendingStrokes([]);
    setUndoStack([]);
    setCandidates([]);
    setLastInsertMeta(null);
    setSelectedClusterIdx(null);
    setShowKeyboard(false);
    setKbMinimized(false);
    setCurrentNoteId(null);
    setCurrentNoteTitle(null);
    setRenamingNoteId(null);
    setViewMode('editor');
  };

  const handleReturnToGallery = () => {
    setSavedNotes(loadSavedWhiteboards());
    setRenamingNoteId(null);
    setShowKeyboard(false);
    setKbMinimized(false);
    setViewMode('gallery');
  };

  const handleSaveBoard = (asNew: boolean) => {
    const combinedStrokes =
      pendingStrokes.length > 0 ? [...strokes, ...pendingStrokes] : strokes;
    if (!asNew && currentNoteId) {
      const res = updateSavedWhiteboardNote({
        id: currentNoteId,
        rawTitle: saveTitleInput,
        activeLanguage: language,
        lines,
        strokes: combinedStrokes,
      });
      setCurrentNoteId(res.note.id);
      setCurrentNoteTitle(res.note.title);
      setSavedNotes(res.all);
      setShowSaveModal(false);
      showToast(t.whiteboardUpdatedSuccess);
    } else {
      const res = saveNewWhiteboardNote({
        rawTitle: saveTitleInput,
        activeLanguage: language,
        lines,
        strokes: combinedStrokes,
      });
      setCurrentNoteId(res.note.id);
      setCurrentNoteTitle(res.note.title);
      setSavedNotes(res.all);
      setShowSaveModal(false);
      showToast(t.whiteboardSavedSuccess);
    }
  };

  const handleOpenSavedNote = (note: SavedWebWhiteboardNote) => {
    const nextLines: BoardLine[] =
      note.lines.length > 0
        ? note.lines.map((l) => ({ ...l }))
        : buildInitialLines('');
    const first = nextLines[0];
    setLanguage(note.activeLanguage);
    setLines(nextLines);
    setActiveLineId(first.id);
    setFontSize(first.fontSize);
    setInkColor(first.color);
    setIsBold(first.isBold);
    setTextAlign(first.align);
    setToolMode('type');
    setStrokes(
      note.strokes.map((s) => ({
        ...s,
        points: s.points.map((p) => ({ ...p })),
      }))
    );
    setPendingStrokes([]);
    setUndoStack([]);
    setCandidates([]);
    setLastInsertMeta(null);
    setSelectedClusterIdx(null);
    setShowKeyboard(false);
    setKbMinimized(false);
    setCurrentNoteId(note.id);
    setCurrentNoteTitle(note.title);
    setRenamingNoteId(null);
    setViewMode('editor');
    showToast(t.whiteboardLoadedSuccess);
  };

  const handleCommitRename = (noteId: string) => {
    const clean = renameTitleInput.trim();
    if (!clean) {
      setRenamingNoteId(null);
      return;
    }
    const updated = renameSavedWhiteboardNote(noteId, clean);
    setSavedNotes(updated);
    if (currentNoteId === noteId) {
      setCurrentNoteTitle(clean);
    }
    setRenamingNoteId(null);
  };

  const handleDeleteSavedNote = (noteId: string) => {
    const updated = deleteSavedWhiteboardNote(noteId);
    setSavedNotes(updated);
    if (currentNoteId === noteId) {
      setCurrentNoteId(null);
      setCurrentNoteTitle(null);
    }
    showToast(t.whiteboardDeletedSuccess);
  };

  const handleCopy = async () => {
    if (!fullBoardText) return;
    try {
      await navigator.clipboard.writeText(fullBoardText);
      setCopied(true);
      showToast(t.arabiMalayalamCopied);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      // ignore
    }
  };

  const handleShareText = async () => {
    if (!fullBoardText) return;
    if (typeof navigator !== 'undefined' && navigator.share) {
      try {
        await navigator.share({
          title: t.whiteboardTitle,
          text: fullBoardText,
        });
        return;
      } catch {
        // Fall through to copy
      }
    }
    await handleCopy();
  };

  const handleExportPng = async (share: boolean) => {
    if ((!hasAnyBoardText && strokes.length === 0 && pendingStrokes.length === 0) || exportingPng) {
      return;
    }
    setExportingPng(true);
    try {
      await ensureExportFontsReady();

      const width = CARD_LOGICAL_WIDTH;
      const padX = CARD_SIDE_PAD;
      const maxW = width - padX * 2;
      const measureCanvas = document.createElement('canvas');
      const mCtx = measureCanvas.getContext('2d');
      if (!mCtx) return;

      const fontFamilyForLine = (lang: BoardLang) =>
        lang === 'arabiMalayalam'
          ? '"IbadiaArabiMalayalam", "Scheherazade New", "Noto Naskh Arabic", "Amiri", serif'
          : lang === 'arabic'
          ? '"Amiri", "Noto Naskh Arabic", serif'
          : '"Noto Sans Malayalam", system-ui, sans-serif';

      const wrappedEntries: Array<{
        text: string;
        line: BoardLine;
        fontSpec: string;
        stepY: number;
      }> = [];

      for (const line of lines) {
        const fontPx = Math.round(line.fontSize * 1.4);
        const stepY = Math.round(line.fontSize * 2.1);
        const fontSpec = `${line.isBold ? 700 : 400} ${fontPx}px ${fontFamilyForLine(
          line.language
        )}`;
        if (!line.text.trim()) {
          wrappedEntries.push({ text: '', line, fontSpec, stepY: Math.round(stepY * 0.55) });
          continue;
        }
        mCtx.font = fontSpec;
        const words = line.text.split(/\s+/);
        let cur = '';
        for (const w of words) {
          const cand = cur ? `${cur} ${w}` : w;
          if (mCtx.measureText(cand).width <= maxW || !cur) {
            cur = cand;
          } else {
            wrappedEntries.push({ text: cur, line, fontSpec, stepY });
            cur = w;
          }
        }
        if (cur) {
          wrappedEntries.push({ text: cur, line, fontSpec, stepY });
        }
      }

      const textTotalH = wrappedEntries.reduce((acc, item) => acc + item.stepY, 0);
      const combinedStrokes =
        pendingStrokes.length > 0 ? [...strokes, ...pendingStrokes] : strokes;
      const inkMinHeight = combinedStrokes.length > 0 ? 520 : 0;
      const bodyHeight = Math.max(textTotalH + 24, inkMinHeight);
      const height = Math.max(
        580,
        CARD_TOP_PAD + bodyHeight + CARD_BOTTOM_FOOTER_RESERVE
      );

      const out = document.createElement('canvas');
      out.width = width * CARD_HIDPI_SCALE;
      out.height = height * CARD_HIDPI_SCALE;
      const ctx = out.getContext('2d');
      if (!ctx) return;

      ctx.scale(CARD_HIDPI_SCALE, CARD_HIDPI_SCALE);
      drawUnifiedCardShell(ctx, width, height, 'Whiteboard');

      let y = CARD_TOP_PAD + 48;
      for (const item of wrappedEntries) {
        if (item.text.trim()) {
          const lineRtl = isRtlLang(item.line.language);
          ctx.fillStyle = item.line.color;
          ctx.font = item.fontSpec;
          ctx.direction = lineRtl ? 'rtl' : 'ltr';
          ctx.textAlign = item.line.align;
          const x =
            item.line.align === 'center'
              ? width / 2
              : item.line.align === 'right'
              ? width - padX
              : padX;
          ctx.fillText(item.text, x, y);
        }
        y += item.stepY;
      }

      // Render crisp vector ink strokes inside content bounds
      if (combinedStrokes.length > 0) {
        const innerW = width - padX * 2;
        const innerH = height - CARD_TOP_PAD - CARD_BOTTOM_FOOTER_RESERVE;
        const scaleX = innerW / 1080;
        const scaleY = innerH / 680;
        const strokeScale = Math.min(scaleX, scaleY);
        const offsetX = padX + (innerW - 1080 * strokeScale) / 2;
        const offsetY = CARD_TOP_PAD;
        for (const s of combinedStrokes) {
          drawStrokeOnCanvas(
            ctx,
            {
              color: s.color,
              width: s.width * strokeScale,
              points: s.points.map((p) => ({
                x: offsetX + p.x * strokeScale,
                y: offsetY + p.y * strokeScale,
                t: p.t,
              })),
            },
            1
          );
        }
      }

      const blob = await new Promise<Blob | null>((resolve) =>
        out.toBlob(resolve, 'image/png')
      );
      if (!blob) return;

      await exportPngBlobAction({
        blob,
        filename: 'ibadia_whiteboard.png',
        title: t.whiteboardTitle,
        share,
      });
      showToast(t.arabiMalayalamPngReady);
    } finally {
      setExportingPng(false);
    }
  };

  const activeColor = activeLine?.color ?? inkColor;
  const activeFontSize = activeLine?.fontSize ?? fontSize;
  const activeIsBold = activeLine?.isBold ?? isBold;
  const activeAlign = activeLine?.align ?? textAlign;

  if (viewMode === 'gallery') {
    return (
      <div className="mx-auto max-w-4xl px-4 pb-28 space-y-4">
        <div className="flex flex-wrap items-baseline justify-between gap-2 pt-1">
          <div>
            <h2 className="text-lg font-extrabold text-[var(--text-primary)]">
              {t.whiteboardTitle}
            </h2>
            <p className="text-xs font-medium text-[var(--text-muted)]">
              {t.whiteboardGallerySubtitle}
            </p>
          </div>
          {savedNotes.length > 0 && (
            <span className="text-xs font-bold tabular-nums text-[var(--text-muted)]">
              {savedNotes.length}
            </span>
          )}
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3.5">
          {/* Card 0: Photoshop-style + New Creator Tile */}
          <button
            type="button"
            onClick={handleOpenNewBoard}
            className="group flex flex-col items-center justify-center gap-3 rounded-2xl border-2 border-dashed border-emerald-600/45 bg-emerald-500/[0.04] hover:bg-emerald-500/[0.09] hover:border-emerald-600/75 p-4 min-h-[192px] transition cursor-pointer"
          >
            <span className="w-12 h-12 rounded-2xl bg-emerald-600/15 group-hover:bg-emerald-600 group-hover:text-white text-[var(--emerald-primary)] flex items-center justify-center transition">
              <Plus className="w-6 h-6" />
            </span>
            <span className="text-sm font-extrabold text-[var(--emerald-primary)]">
              {t.whiteboardNewBoardBtn}
            </span>
          </button>

          {/* Cards 1..N: Saved Whiteboards */}
          {savedNotes.map((note) => {
            const langDisplay =
              note.activeLanguage === 'arabiMalayalam'
                ? 'عربي-مل'
                : note.activeLanguage === 'arabic'
                ? 'العربية'
                : note.activeLanguage === 'malayalam'
                ? 'മലയാളം'
                : 'English';
            const updatedStr = new Date(note.updatedAtMs).toLocaleDateString(
              undefined,
              {
                month: 'short',
                day: 'numeric',
              }
            );
            const isRenaming = renamingNoteId === note.id;
            const visibleLines = note.lines.slice(0, 5);

            return (
              <div
                key={note.id}
                onClick={() => {
                  if (!isRenaming) {
                    handleOpenSavedNote(note);
                  }
                }}
                className={`group flex flex-col rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] overflow-hidden shadow-sm transition ${
                  isRenaming
                    ? ''
                    : 'hover:border-emerald-600/50 hover:shadow-md cursor-pointer'
                }`}
              >
                {/* Live Miniature Canvas Preview */}
                <div
                  className="relative aspect-[16/10] w-full bg-white dark:bg-[#111815] border-b border-[var(--border-color)] overflow-hidden p-2.5 flex flex-col justify-start gap-0.5"
                  style={{
                    backgroundImage:
                      'repeating-linear-gradient(to bottom, transparent, transparent 15px, rgba(16, 185, 129, 0.12) 16px)',
                  }}
                >
                  {visibleLines.map((line) =>
                    line.text.trim() ? (
                      <div
                        key={line.id}
                        dir={isRtlLang(line.language) ? 'rtl' : 'ltr'}
                        style={{
                          color: line.color,
                          fontWeight: line.isBold ? 700 : 500,
                          textAlign: line.align,
                        }}
                        className={`truncate text-[10px] sm:text-[11px] leading-[1.35] ${fontClassForLang(
                          line.language
                        )}`}
                      >
                        {line.text}
                      </div>
                    ) : null
                  )}

                  {note.strokes.length > 0 && (
                    <svg
                      viewBox="0 0 1080 680"
                      preserveAspectRatio="none"
                      className="absolute inset-0 w-full h-full pointer-events-none"
                    >
                      {note.strokes.map((s, sIdx) => {
                        if (s.points.length === 0) return null;
                        if (s.points.length === 1) {
                          return (
                            <circle
                              key={sIdx}
                              cx={s.points[0].x}
                              cy={s.points[0].y}
                              r={Math.max(4, s.width)}
                              fill={s.color}
                            />
                          );
                        }
                        const d = s.points
                          .map(
                            (p, pIdx) =>
                              `${pIdx === 0 ? 'M' : 'L'}${p.x.toFixed(1)},${p.y.toFixed(1)}`
                          )
                          .join(' ');
                        return (
                          <path
                            key={sIdx}
                            d={d}
                            fill="none"
                            stroke={s.color}
                            strokeWidth={Math.max(4, s.width * 1.4)}
                            strokeLinecap="round"
                            strokeLinejoin="round"
                          />
                        );
                      })}
                    </svg>
                  )}

                  {note.strokes.length === 0 &&
                    !note.lines.some((l) => l.text.trim()) && (
                      <div className="flex-1 flex items-center justify-center text-[11px] font-medium text-[var(--text-muted)]/60">
                        {langDisplay}
                      </div>
                    )}
                </div>

                {/* Card Footer: Title + Metadata + Rename/Delete */}
                <div className="p-2.5 flex flex-col gap-1.5 flex-1 justify-between">
                  {isRenaming ? (
                    <div
                      className="flex items-center gap-1"
                      onClick={(e) => e.stopPropagation()}
                    >
                      <input
                        type="text"
                        autoFocus
                        value={renameTitleInput}
                        onChange={(e) => setRenameTitleInput(e.target.value)}
                        onKeyDown={(e) => {
                          if (e.key === 'Enter') {
                            e.preventDefault();
                            handleCommitRename(note.id);
                          } else if (e.key === 'Escape') {
                            setRenamingNoteId(null);
                          }
                        }}
                        className="flex-1 min-w-0 rounded-lg border border-emerald-600 bg-[var(--bg-page)] px-2 py-1 text-xs font-bold text-[var(--text-primary)] focus:outline-none"
                      />
                      <button
                        type="button"
                        onClick={() => handleCommitRename(note.id)}
                        className="w-6 h-6 rounded-md bg-emerald-600 text-white flex items-center justify-center shrink-0 cursor-pointer"
                        aria-label="Save name"
                      >
                        <Check className="w-3 h-3" />
                      </button>
                      <button
                        type="button"
                        onClick={() => setRenamingNoteId(null)}
                        className="w-6 h-6 rounded-md border border-[var(--border-color)] text-[var(--text-muted)] flex items-center justify-center shrink-0 cursor-pointer"
                        aria-label="Cancel rename"
                      >
                        <X className="w-3 h-3" />
                      </button>
                    </div>
                  ) : (
                    <>
                      <div className="truncate text-xs sm:text-sm font-extrabold text-[var(--text-primary)]">
                        {note.title}
                      </div>
                      <div className="flex items-center justify-between gap-1">
                        <span className="truncate text-[10px] font-medium text-[var(--text-muted)]">
                          {langDisplay} · {updatedStr}
                        </span>
                        <div
                          className="flex items-center gap-0.5 shrink-0"
                          onClick={(e) => e.stopPropagation()}
                        >
                          <button
                            type="button"
                            onClick={() => {
                              setRenamingNoteId(note.id);
                              setRenameTitleInput(note.title);
                            }}
                            title={t.whiteboardRenameLabel}
                            aria-label={t.whiteboardRenameLabel}
                            className="w-6 h-6 rounded-md hover:bg-[var(--bg-elevated)] flex items-center justify-center text-[var(--text-muted)] hover:text-[var(--text-primary)] cursor-pointer"
                          >
                            <Pencil className="w-3 h-3" />
                          </button>
                          <button
                            type="button"
                            onClick={() => handleDeleteSavedNote(note.id)}
                            title={t.whiteboardDeleteLabel}
                            aria-label={t.whiteboardDeleteLabel}
                            className="w-6 h-6 rounded-md hover:bg-rose-500/15 flex items-center justify-center text-[var(--text-muted)] hover:text-rose-600 cursor-pointer"
                          >
                            <Trash2 className="w-3 h-3" />
                          </button>
                        </div>
                      </div>
                    </>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-4xl px-4 pb-28 space-y-3">
      {/* Editor Top Navigation Bar: Back to Gallery + Current Title + Save Only */}
      <div className="flex items-center justify-between gap-2 rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 shadow-sm">
        <button
          type="button"
          onClick={handleReturnToGallery}
          className="min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-page)] hover:bg-[var(--bg-elevated)] px-3 py-1.5 text-xs font-bold text-[var(--text-primary)] cursor-pointer transition"
        >
          <ArrowLeft className="w-3.5 h-3.5" />
          <span>{t.whiteboardTitle}</span>
        </button>

        {currentNoteTitle && (
          <span className="truncate text-xs sm:text-sm font-extrabold text-[var(--emerald-primary)] px-2">
            {currentNoteTitle}
          </span>
        )}

        <button
          type="button"
          onClick={openSaveModal}
          className="min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border border-emerald-600/40 bg-emerald-500/12 hover:bg-emerald-500/20 px-3.5 py-1.5 text-xs font-bold text-[var(--emerald-primary)] cursor-pointer transition"
        >
          <Save className="w-3.5 h-3.5" />
          <span>{t.whiteboardSaveBtn}</span>
        </button>
      </div>

      {/* Toolbar: 4 Languages, Multi-Color, Size, Bold, Alignment, Auto-Harakat, Smart Assist, Handwrite & Auto-Convert */}
      <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-2.5 shadow-sm space-y-2">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex flex-wrap items-center gap-1.5">
            {(
              [
                ['arabiMalayalam', 'عربي-مل'],
                ['arabic', 'العربية'],
                ['malayalam', 'മലയാളം'],
                ['english', 'English'],
              ] as Array<[BoardLang, string]>
            ).map(([id, label]) => (
              <button
                key={id}
                type="button"
                onClick={() => handleSelectLanguage(id)}
                className={`min-h-[36px] rounded-xl px-3 py-1.5 text-xs font-bold border transition cursor-pointer ${
                  language === id
                    ? 'border-emerald-600 bg-emerald-600 text-white'
                    : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-primary)] hover:bg-[var(--bg-elevated)]'
                }`}
              >
                {label}
              </button>
            ))}
          </div>

          <div className="flex flex-wrap items-center gap-1.5">
            {/* Multi-Color Per-Line Swatches */}
            <div className="flex items-center gap-1.5 px-1">
              {INK_COLORS.map((c) => (
                <button
                  key={c}
                  type="button"
                  onClick={() => {
                    setInkColor(c);
                    updateActiveLineStyle({ color: c });
                  }}
                  style={{ backgroundColor: c }}
                  className={`w-6 h-6 rounded-full border-2 transition cursor-pointer ${
                    activeColor === c
                      ? 'border-emerald-500 scale-110'
                      : 'border-white/70 dark:border-slate-700'
                  }`}
                  aria-label={`Select color ${c}`}
                />
              ))}
            </div>

            {/* Per-Line Font Size */}
            <div className="inline-flex items-center rounded-xl border border-[var(--border-color)] bg-[var(--bg-page)] px-1">
              <button
                type="button"
                onClick={() => {
                  const next = Math.max(20, activeFontSize - 4);
                  setFontSize(next);
                  updateActiveLineStyle({ fontSize: next });
                }}
                className="w-7 h-8 flex items-center justify-center cursor-pointer"
                aria-label="Smaller"
              >
                <Minus className="w-3.5 h-3.5" />
              </button>
              <span className="px-1 text-xs font-bold tabular-nums">
                {activeFontSize}
              </span>
              <button
                type="button"
                onClick={() => {
                  const next = Math.min(56, activeFontSize + 4);
                  setFontSize(next);
                  updateActiveLineStyle({ fontSize: next });
                }}
                className="w-7 h-8 flex items-center justify-center cursor-pointer"
                aria-label="Larger"
              >
                <Plus className="w-3.5 h-3.5" />
              </button>
            </div>

            {/* Bold Toggle */}
            <button
              type="button"
              onClick={() => {
                const next = !activeIsBold;
                setIsBold(next);
                updateActiveLineStyle({ isBold: next });
              }}
              title={t.whiteboardBold}
              aria-label={t.whiteboardBold}
              className={`min-h-[36px] w-9 inline-flex items-center justify-center rounded-xl border cursor-pointer transition ${
                activeIsBold
                  ? 'border-emerald-600 bg-emerald-600 text-white'
                  : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-primary)] hover:bg-[var(--bg-elevated)]'
              }`}
            >
              <Bold className="w-3.5 h-3.5" />
            </button>

            {/* Text Alignment Group */}
            <div className="inline-flex items-center rounded-xl border border-[var(--border-color)] bg-[var(--bg-page)] p-0.5">
              {(
                [
                  ['left', AlignLeft],
                  ['center', AlignCenter],
                  ['right', AlignRight],
                ] as const
              ).map(([al, Icon]) => (
                <button
                  key={al}
                  type="button"
                  onClick={() => {
                    setTextAlign(al);
                    updateActiveLineStyle({ align: al });
                  }}
                  aria-label={`Align ${al}`}
                  className={`w-7 h-7 rounded-lg flex items-center justify-center cursor-pointer transition ${
                    activeAlign === al
                      ? 'bg-emerald-600 text-white'
                      : 'text-[var(--text-muted)] hover:text-[var(--text-primary)]'
                  }`}
                >
                  <Icon className="w-3.5 h-3.5" />
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Second Toolbar Row: Auto-Harakat, Phonetic & Phrases, Handwrite, Auto-Convert, Draw */}
        <div className="flex flex-wrap items-center gap-1.5 border-t border-[var(--border-color)]/60 pt-2">
          {supportsArabicKeyboard && (
            <button
              type="button"
              onClick={handleAutoHarakat}
              disabled={!hasAnyBoardText}
              className="min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border border-amber-500/40 bg-amber-500/12 hover:bg-amber-500/20 px-3 py-1.5 text-xs font-bold text-amber-800 dark:text-amber-300 disabled:opacity-40 cursor-pointer transition"
            >
              <Wand2 className="w-3.5 h-3.5" />
              <span>{t.whiteboardAutoHarakat}</span>
            </button>
          )}

          <button
            type="button"
            onClick={() => setShowSmartBar((v) => !v)}
            className={`min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold cursor-pointer transition ${
              showSmartBar
                ? 'border-emerald-600 bg-emerald-600 text-white'
                : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-primary)] hover:bg-[var(--bg-elevated)]'
            }`}
          >
            <Sparkles className="w-3.5 h-3.5" />
            <span>{t.whiteboardPhoneticToggle}</span>
          </button>

          <button
            type="button"
            onClick={() =>
              setToolMode((m) => (m === 'handwrite' ? 'type' : 'handwrite'))
            }
            className={`min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold cursor-pointer transition ${
              toolMode === 'handwrite'
                ? 'border-emerald-600 bg-emerald-600 text-white'
                : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-primary)] hover:bg-[var(--bg-elevated)]'
            }`}
          >
            <PencilLine className="w-3.5 h-3.5" />
            <span>Handwrite</span>
          </button>

          <button
            type="button"
            onClick={() => setAutoConvert((v) => !v)}
            className={`min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border px-2.5 py-1.5 text-xs font-bold cursor-pointer transition ${
              autoConvert
                ? 'border-emerald-600/45 bg-emerald-500/12 text-[var(--emerald-primary)]'
                : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-muted)]'
            }`}
            title={t.whiteboardAutoConvert}
          >
            <Zap className="w-3.5 h-3.5" />
            <span>{t.whiteboardAutoConvert}</span>
          </button>

          <button
            type="button"
            onClick={() => setToolMode((m) => (m === 'draw' ? 'type' : 'draw'))}
            className={`min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold cursor-pointer transition ${
              toolMode === 'draw'
                ? 'border-amber-500 bg-amber-500/15 text-amber-800 dark:text-amber-300'
                : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-primary)] hover:bg-[var(--bg-elevated)]'
            }`}
          >
            <PenTool className="w-3.5 h-3.5" />
            <span>{toolMode === 'draw' ? 'Draw ON' : 'Draw'}</span>
          </button>

          <button
            type="button"
            onClick={() => setShowGrid((v) => !v)}
            className={`min-h-[36px] inline-flex items-center gap-1.5 rounded-xl border px-2.5 py-1.5 text-xs font-bold cursor-pointer transition ${
              showGrid
                ? 'border-emerald-600/45 bg-emerald-500/12 text-[var(--emerald-primary)]'
                : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-muted)]'
            }`}
            title="Toggle background grid"
          >
            <Grid className="w-3.5 h-3.5" />
            <span>Grid</span>
          </button>

          {pendingStrokes.length > 0 && (
            <button
              type="button"
              onClick={handleConvertHandwriting}
              disabled={isRecognizing}
              className="min-h-[36px] inline-flex items-center gap-1.5 rounded-xl bg-emerald-600 px-3 py-1.5 text-xs font-bold text-white shadow-sm cursor-pointer disabled:opacity-60"
            >
              {isRecognizing ? (
                <Loader2 className="w-3.5 h-3.5 animate-spin" />
              ) : (
                <Check className="w-3.5 h-3.5" />
              )}
              <span>Convert</span>
            </button>
          )}
        </div>
      </div>

      {/* Collapsible 4-Language Phonetic Converter, Smart Words & Quick Phrases */}
      {showSmartBar && (
        <div className="rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-3 shadow-sm space-y-2.5">
          {(language === 'arabiMalayalam' || language === 'malayalam') && (
            <div className="flex flex-wrap items-center gap-2">
              <input
                type="text"
                value={phoneticInput}
                onChange={(e) => setPhoneticInput(e.target.value)}
                onKeyDown={(e) => {
                  if (e.key === 'Enter') {
                    e.preventDefault();
                    handleInsertPhonetic();
                  }
                }}
                placeholder={t.whiteboardPhoneticHint}
                className="flex-1 min-w-[180px] rounded-xl border border-[var(--border-color)] bg-[var(--bg-page)] px-3 py-2 text-xs font-medium text-[var(--text-primary)] focus:border-emerald-600 focus:outline-none"
              />
              {phoneticInput.trim() && (
                <div
                  dir={language === 'arabiMalayalam' ? 'rtl' : 'ltr'}
                  className={`rounded-xl border border-emerald-600/30 bg-emerald-500/10 px-3 py-1.5 text-sm font-bold text-[var(--emerald-primary)] ${
                    language === 'arabiMalayalam'
                      ? 'font-arabi-malayalam'
                      : 'font-malayalam'
                  }`}
                >
                  {language === 'arabiMalayalam'
                    ? phoneticConverted.arabiMalayalam
                    : phoneticConverted.malayalam}
                </div>
              )}
              <button
                type="button"
                onClick={handleInsertPhonetic}
                disabled={!phoneticInput.trim()}
                className="min-h-[36px] rounded-xl bg-emerald-600 px-3 py-1.5 text-xs font-bold text-white disabled:opacity-40 cursor-pointer"
              >
                {t.whiteboardInsert}
              </button>
            </div>
          )}

          {/* Smart Words */}
          {smartSuggestions.length > 0 && (
            <div className="flex items-center gap-1.5 overflow-x-auto pb-0.5">
              <span className="text-[11px] font-bold text-[var(--text-muted)] shrink-0">
                {t.whiteboardSmartWords}:
              </span>
              {smartSuggestions.map((word) => (
                <button
                  key={word}
                  type="button"
                  dir={isRtl ? 'rtl' : 'ltr'}
                  onClick={() => insertPhraseOrWord(word)}
                  className={`shrink-0 rounded-lg border border-emerald-600/30 bg-emerald-500/10 hover:bg-emerald-500/20 px-2.5 py-1 text-xs font-bold text-[var(--text-primary)] cursor-pointer transition ${fontClassForLang(
                    language
                  )}`}
                >
                  {word}
                </button>
              ))}
            </div>
          )}

          {/* Quick Phrases */}
          <div className="flex items-center gap-1.5 overflow-x-auto pb-0.5">
            <span className="text-[11px] font-bold text-[var(--text-muted)] shrink-0">
              {t.whiteboardQuickPhrases}:
            </span>
            {quickPhrases.map((phrase) => (
              <button
                key={phrase.label}
                type="button"
                onClick={() => insertPhraseOrWord(phrase.text)}
                className="shrink-0 rounded-lg border border-[var(--border-color)] bg-[var(--bg-page)] hover:bg-[var(--bg-elevated)] px-2.5 py-1 text-xs font-semibold text-[var(--text-primary)] cursor-pointer transition"
              >
                {phrase.label}
              </button>
            ))}
          </div>
        </div>
      )}

      {/* Candidate Suggestions Strip After Handwriting Conversion */}
      {candidates.length > 0 && lastInsertMeta && (
        <div className="flex flex-wrap items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-1.5">
          {candidates.map((cand) => (
            <button
              key={cand}
              type="button"
              onClick={() => handlePickCandidate(cand)}
              className={`min-h-[34px] rounded-lg border border-[var(--border-color)] bg-[var(--bg-page)] hover:bg-[var(--bg-elevated)] px-2.5 py-1 text-sm font-bold text-[var(--text-primary)] cursor-pointer ${fontClassForLang(
                language
              )}`}
              dir={isRtl ? 'rtl' : 'ltr'}
            >
              {cand}
            </button>
          ))}
          <button
            type="button"
            onClick={() => setCandidates([])}
            className="ml-auto w-7 h-7 rounded-lg hover:bg-[var(--bg-elevated)] flex items-center justify-center text-[var(--text-muted)] cursor-pointer"
            aria-label="Close candidates"
          >
            <X className="w-3.5 h-3.5" />
          </button>
        </div>
      )}

      {/* Interactive Multi-Line Styled Notebook + Drawing Canvas + Floating Arabi-Malayalam / Arabic Keyboard */}
      <div
        ref={boardContainerRef}
        className="relative rounded-2xl border border-[var(--border-color)] bg-white dark:bg-[#111815] shadow-sm overflow-hidden min-h-[440px] sm:min-h-[500px] flex flex-col"
      >
        <div
          className="flex-1 px-4 py-4 space-y-1.5 overflow-y-auto"
          style={
            showGrid
              ? {
                  backgroundImage:
                    'radial-gradient(rgba(16, 185, 129, 0.22) 1.2px, transparent 1.2px)',
                  backgroundSize: '26px 26px',
                }
              : undefined
          }
        >
          {lines.map((line, index) => {
            const isActive = line.id === activeLine?.id;
            const lineRtl = isRtlLang(line.language);
            return (
              <div
                key={line.id}
                onClick={() => {
                  setActiveLineId(line.id);
                  setFontSize(line.fontSize);
                  setInkColor(line.color);
                  setIsBold(line.isBold);
                  setTextAlign(line.align);
                }}
                className={`group flex items-center gap-2 rounded-xl px-2 py-1 transition ${
                  isActive && lines.length > 1
                    ? 'bg-emerald-500/[0.04] ring-1 ring-emerald-500/25'
                    : ''
                }`}
              >
                <input
                  ref={(el) => {
                    lineInputRefs.current[line.id] = el;
                  }}
                  type="text"
                  dir={lineRtl ? 'rtl' : 'ltr'}
                  value={line.text}
                  onFocus={() => {
                    setActiveLineId(line.id);
                    setFontSize(line.fontSize);
                    setInkColor(line.color);
                    setIsBold(line.isBold);
                    setTextAlign(line.align);
                  }}
                  onSelect={(e) => {
                    cursorMapRef.current[line.id] =
                      e.currentTarget.selectionStart ?? line.text.length;
                  }}
                  onChange={(e) => {
                    cursorMapRef.current[line.id] =
                      e.currentTarget.selectionStart ?? e.target.value.length;
                    const val = e.target.value;
                    setLines((prev) =>
                      prev.map((item) =>
                        item.id === line.id ? { ...item, text: val } : item
                      )
                    );
                  }}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter') {
                      e.preventDefault();
                      const pos =
                        e.currentTarget.selectionStart ?? line.text.length;
                      handleAddLineBelow(line.id, pos);
                    } else if (
                      e.key === 'Backspace' &&
                      (e.currentTarget.selectionStart ?? 0) === 0 &&
                      (e.currentTarget.selectionEnd ?? 0) === 0 &&
                      index > 0
                    ) {
                      e.preventDefault();
                      handleBackspace();
                    }
                  }}
                  placeholder={
                    index === 0
                      ? language === 'arabiMalayalam'
                        ? t.arabiMalayalamOutputHint
                        : t.whiteboardTitle
                      : ''
                  }
                  style={{
                    fontSize: `${line.fontSize}px`,
                    color: line.color,
                    fontWeight: line.isBold ? 700 : 400,
                    textAlign: line.align,
                  }}
                  className={`w-full bg-transparent leading-[1.7] ${fontClassForLang(
                    line.language
                  )} focus:outline-none`}
                />
                {lines.length > 1 && (
                  <button
                    type="button"
                    onClick={(e) => {
                      e.stopPropagation();
                      pushUndo(lines);
                      const next = lines.filter((item) => item.id !== line.id);
                      setLines(next);
                      if (isActive && next.length > 0) {
                        setActiveLineId(next[Math.max(0, index - 1)].id);
                      }
                    }}
                    className="opacity-0 group-hover:opacity-100 focus:opacity-100 w-6 h-6 rounded-md hover:bg-rose-500/15 text-[var(--text-muted)] hover:text-rose-600 flex items-center justify-center shrink-0 cursor-pointer transition"
                    aria-label="Remove line"
                  >
                    <X className="w-3.5 h-3.5" />
                  </button>
                )}
              </div>
            );
          })}

          <div className="pt-1 flex justify-end">
            <button
              type="button"
              onClick={() =>
                handleAddLineBelow(activeLine?.id ?? lines[lines.length - 1].id)
              }
              className="inline-flex items-center gap-1 rounded-lg border border-dashed border-[var(--border-color)] px-2.5 py-1 text-[11px] font-semibold text-[var(--text-muted)] hover:text-[var(--text-primary)] hover:border-emerald-500/40 cursor-pointer transition"
            >
              <Plus className="w-3 h-3" />
              <span>New Line</span>
            </button>
          </div>
        </div>

        <canvas
          ref={canvasRef}
          width={1080}
          height={680}
          onPointerDown={handlePointerDown}
          onPointerMove={handlePointerMove}
          onPointerUp={handlePointerUp}
          onPointerCancel={handlePointerUp}
          className={`absolute inset-0 w-full h-full touch-none ${
            isCanvasActive
              ? 'pointer-events-auto cursor-crosshair'
              : 'pointer-events-none'
          }`}
        />

        {/* Floating Movable / Resizable / Minimizable Arabi-Malayalam & Arabic+Harakat Keyboard Overlay */}
        {supportsArabicKeyboard && showKeyboard && (
          <div
            ref={floatingKbRef}
            style={
              kbPos
                ? {
                    left: `${kbPos.x}px`,
                    top: `${kbPos.y}px`,
                    width: kbMinimized
                      ? '240px'
                      : `${kbWidthOverride ?? presetWidthPx}px`,
                    maxWidth: 'calc(100% - 16px)',
                  }
                : {
                    left: '50%',
                    bottom: '10px',
                    transform: 'translateX(-50%)',
                    width: kbMinimized
                      ? '240px'
                      : `${kbWidthOverride ?? presetWidthPx}px`,
                    maxWidth: 'calc(100% - 16px)',
                  }
            }
            className="absolute z-20 rounded-2xl border border-amber-500/45 bg-[var(--bg-elevated)]/95 backdrop-blur-md shadow-xl overflow-hidden max-h-[calc(100%-16px)] flex flex-col"
          >
            {/* Draggable Header Bar */}
            <div className="flex items-center justify-between gap-1.5 border-b border-[var(--border-color)] bg-emerald-600/10 px-2 py-1">
              <div
                onPointerDown={(e) => startKbDrag(e, 'move')}
                onPointerMove={moveKbDrag}
                onPointerUp={endKbDrag}
                onPointerCancel={endKbDrag}
                className="flex-1 min-w-0 flex items-center gap-1.5 cursor-grab active:cursor-grabbing select-none touch-none py-0.5"
                title="Drag to move keyboard"
              >
                <GripHorizontal className="w-4 h-4 text-[var(--text-muted)] shrink-0" />
                <span className="font-arabi-malayalam text-sm font-bold text-[var(--emerald-primary)] shrink-0">
                  {language === 'arabic' ? 'عربي · حركات' : 'عربي-مل'}
                </span>
              </div>

              {!kbMinimized && (
                <>
                  <button
                    type="button"
                    onClick={handleAutoHarakat}
                    disabled={!hasAnyBoardText}
                    title={t.whiteboardAutoHarakat}
                    className="h-7 inline-flex items-center gap-1 rounded-lg border border-amber-500/40 bg-amber-500/15 hover:bg-amber-500/25 px-2 text-[10px] font-extrabold text-amber-800 dark:text-amber-300 disabled:opacity-40 cursor-pointer"
                  >
                    <Wand2 className="w-3 h-3" />
                    <span className="hidden sm:inline">{t.whiteboardAutoHarakat}</span>
                  </button>

                  <div className="flex items-center gap-0.5">
                    {(['S', 'M', 'L'] as const).map((sz) => (
                      <button
                        key={sz}
                        type="button"
                        onClick={() => {
                          setKbSize(sz);
                          setKbWidthOverride(null);
                        }}
                        className={`px-1.5 py-0.5 rounded text-[10px] font-extrabold cursor-pointer transition ${
                          kbSize === sz && kbWidthOverride === null
                            ? 'bg-[var(--emerald-primary)] text-white'
                            : 'bg-[var(--bg-card)] text-[var(--text-muted)] hover:text-[var(--text-primary)]'
                        }`}
                      >
                        {sz}
                      </button>
                    ))}
                  </div>

                  <button
                    type="button"
                    onClick={handleBackspace}
                    title="Backspace"
                    aria-label="Backspace"
                    className="w-7 h-7 rounded-lg border border-rose-500/30 bg-rose-500/10 hover:bg-rose-500/20 flex items-center justify-center text-rose-700 dark:text-rose-300 cursor-pointer"
                  >
                    <Delete className="w-3.5 h-3.5" />
                  </button>
                </>
              )}

              <button
                type="button"
                onClick={() => setKbMinimized((v) => !v)}
                title={kbMinimized ? 'Expand keyboard' : 'Minimize keyboard'}
                aria-label={kbMinimized ? 'Expand keyboard' : 'Minimize keyboard'}
                className="w-7 h-7 rounded-lg hover:bg-[var(--bg-card)] flex items-center justify-center text-[var(--text-primary)] cursor-pointer"
              >
                {kbMinimized ? (
                  <Maximize2 className="w-3.5 h-3.5" />
                ) : (
                  <Minimize2 className="w-3.5 h-3.5" />
                )}
              </button>

              <button
                type="button"
                onClick={() => {
                  setShowKeyboard(false);
                  setKbMinimized(false);
                }}
                title={t.arabiMalayalamHideKeyboard}
                aria-label={t.arabiMalayalamHideKeyboard}
                className="w-7 h-7 rounded-lg hover:bg-[var(--bg-card)] flex items-center justify-center text-[var(--text-muted)] cursor-pointer"
              >
                <X className="w-3.5 h-3.5" />
              </button>
            </div>

            {!kbMinimized && (
              <div className="overflow-y-auto p-1.5 space-y-1.5">
                {/* Per-Letter Harakat Cluster Strip when active line contains Arabic letters */}
                {activeClusters.some((c) => c.isArabicBase) && (
                  <div className="rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-2 py-1.5 space-y-1">
                    <div
                      dir="rtl"
                      className="flex items-center gap-1 overflow-x-auto pb-0.5"
                    >
                      {activeClusters.map((cl) => {
                        if (!cl.isArabicBase) return null;
                        const selected = cl.index === effectiveClusterIdx;
                        return (
                          <button
                            key={cl.index}
                            type="button"
                            onClick={() => setSelectedClusterIdx(cl.index)}
                            className={`min-w-[28px] h-7 px-1.5 rounded-lg border text-sm font-bold font-arabi-malayalam cursor-pointer transition shrink-0 ${
                              selected
                                ? 'border-emerald-600 bg-emerald-600 text-white'
                                : 'border-[var(--border-color)] bg-[var(--bg-page)] text-[var(--text-primary)]'
                            }`}
                          >
                            {`${cl.baseText}${cl.marks}`}
                          </button>
                        );
                      })}
                    </div>
                    <div dir="rtl" className="flex items-center gap-1 overflow-x-auto">
                      {QUICK_HARAKAT_STRIP.map((h) => (
                        <button
                          key={h.title}
                          type="button"
                          title={h.title}
                          onClick={() => handleApplyClusterHarakat(h.mark)}
                          className="min-w-[30px] h-6 px-1.5 rounded-md border border-emerald-600/30 bg-emerald-500/10 hover:bg-emerald-500/20 text-xs font-bold font-arabi-malayalam text-[var(--emerald-primary)] cursor-pointer shrink-0"
                        >
                          {h.label}
                        </button>
                      ))}
                      <button
                        type="button"
                        onClick={handleClearClusterHarakat}
                        title="Clear Harakat"
                        className="h-6 px-2 rounded-md border border-[var(--border-color)] bg-[var(--bg-page)] text-[10px] font-bold text-[var(--text-muted)] hover:text-rose-600 cursor-pointer shrink-0"
                      >
                        ✕
                      </button>
                    </div>
                  </div>
                )}

                <ArabiMalayalamKeyboard
                  mode={language === 'arabic' ? 'arabic' : 'arabiMalayalam'}
                  compact={kbSize !== 'L'}
                  hideHeader
                  onTapDiacritic={handleKeyDiacritic}
                  onTapText={handleKeyText}
                  onBackspace={handleBackspace}
                  onSpace={() => handleKeyText(' ')}
                  onEnter={() => handleKeyText('\n')}
                />
                <div className="flex justify-end">
                  <button
                    type="button"
                    onPointerDown={(e) => startKbDrag(e, 'resize')}
                    onPointerMove={moveKbDrag}
                    onPointerUp={endKbDrag}
                    onPointerCancel={endKbDrag}
                    className="inline-flex items-center gap-1 px-1.5 py-0.5 text-[9px] font-bold text-[var(--text-muted)] hover:text-[var(--text-primary)] cursor-ew-resize select-none touch-none"
                    title="Drag to resize width"
                  >
                    <span>Resize</span>
                    <Maximize2 className="w-2.5 h-2.5" />
                  </button>
                </div>
              </div>
            )}
          </div>
        )}
      </div>

      {/* Board Actions */}
      <div className="flex flex-wrap items-center gap-2">
        <button
          type="button"
          onClick={handleCopy}
          disabled={!hasAnyBoardText}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl bg-[var(--emerald-primary)] px-3.5 py-2 text-xs font-bold text-white disabled:opacity-40 cursor-pointer"
        >
          {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
          <span>{t.arabiMalayalamCopyBtn}</span>
        </button>

        <button
          type="button"
          onClick={handleShareText}
          disabled={!hasAnyBoardText}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 text-xs font-bold text-[var(--text-primary)] disabled:opacity-40 cursor-pointer"
        >
          <Share2 className="w-4 h-4" />
          <span>{t.arabiMalayalamShareText}</span>
        </button>

        <button
          type="button"
          onClick={() => handleExportPng(false)}
          disabled={(!hasAnyBoardText && strokes.length === 0 && pendingStrokes.length === 0) || exportingPng}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 text-xs font-bold text-[var(--text-primary)] disabled:opacity-40 cursor-pointer"
        >
          <Download className="w-4 h-4" />
          <span>{t.arabiMalayalamSavePng}</span>
        </button>

        <button
          type="button"
          onClick={() => handleExportPng(true)}
          disabled={(!hasAnyBoardText && strokes.length === 0 && pendingStrokes.length === 0) || exportingPng}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 text-xs font-bold text-[var(--text-primary)] disabled:opacity-40 cursor-pointer"
        >
          <ImageIcon className="w-4 h-4" />
          <span>{t.arabiMalayalamSharePng}</span>
        </button>

        <button
          type="button"
          onClick={handleUndoText}
          disabled={undoStack.length === 0}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 text-xs font-bold text-[var(--text-primary)] disabled:opacity-40 cursor-pointer"
        >
          <Undo2 className="w-4 h-4" />
          <span>Undo</span>
        </button>

        <button
          type="button"
          onClick={() => {
            if (pendingStrokes.length > 0) {
              setPendingStrokes((prev) => prev.slice(0, -1));
            } else {
              setStrokes((prev) => prev.slice(0, -1));
            }
          }}
          disabled={strokes.length === 0 && pendingStrokes.length === 0}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 text-xs font-bold text-[var(--text-primary)] disabled:opacity-40 cursor-pointer"
        >
          <Undo2 className="w-4 h-4" />
          <span>Undo Stroke</span>
        </button>

        <button
          type="button"
          onClick={() => {
            setStrokes([]);
            setPendingStrokes([]);
          }}
          disabled={strokes.length === 0 && pendingStrokes.length === 0}
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-[var(--border-color)] bg-[var(--bg-card)] px-3 py-2 text-xs font-bold text-[var(--text-primary)] disabled:opacity-40 cursor-pointer"
        >
          <Eraser className="w-4 h-4" />
          <span>Clear Ink</span>
        </button>

        <button
          type="button"
          onClick={() => {
            pushUndo(lines);
            const resetLine: BoardLine = {
              id: makeLineId(),
              text: '',
              language,
              fontSize,
              color: inkColor,
              isBold,
              align: textAlign,
            };
            setLines([resetLine]);
            setActiveLineId(resetLine.id);
            setStrokes([]);
            setPendingStrokes([]);
            setCandidates([]);
            setLastInsertMeta(null);
            setSelectedClusterIdx(null);
            setCurrentNoteId(null);
            setCurrentNoteTitle(null);
          }}
          disabled={
            !hasAnyBoardText &&
            lines.length <= 1 &&
            strokes.length === 0 &&
            pendingStrokes.length === 0
          }
          className="min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border border-rose-500/30 bg-rose-500/10 px-3 py-2 text-xs font-bold text-rose-700 dark:text-rose-300 disabled:opacity-40 cursor-pointer"
        >
          <Trash2 className="w-4 h-4" />
          <span>{t.arabiMalayalamClearBtn}</span>
        </button>

        {supportsArabicKeyboard && (
          <button
            type="button"
            onClick={() => {
              setShowKeyboard((v) => !v);
              setKbMinimized(false);
            }}
            className={`min-h-[42px] inline-flex items-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold cursor-pointer ${
              showKeyboard
                ? 'border-emerald-600/45 bg-emerald-500/12 text-[var(--emerald-primary)]'
                : 'border-[var(--border-color)] bg-[var(--bg-card)] text-[var(--text-primary)]'
            }`}
          >
            <Keyboard className="w-4 h-4" />
            <span>
              {showKeyboard
                ? t.arabiMalayalamHideKeyboard
                : t.arabiMalayalamShowKeyboard}
            </span>
          </button>
        )}
      </div>

      {/* Save Whiteboard Modal */}
      {showSaveModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4"
          onClick={() => setShowSaveModal(false)}
        >
          <div
            className="w-full max-w-md rounded-2xl border border-[var(--border-color)] bg-[var(--bg-card)] p-5 shadow-xl space-y-4"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <Save className="w-4 h-4 text-[var(--emerald-primary)]" />
                <h3 className="text-base font-bold text-[var(--text-primary)]">
                  {t.whiteboardSaveDialogTitle}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setShowSaveModal(false)}
                className="w-8 h-8 rounded-lg hover:bg-[var(--bg-elevated)] flex items-center justify-center text-[var(--text-muted)] cursor-pointer"
                aria-label="Close"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="space-y-1.5">
              <label className="block text-xs font-bold text-[var(--text-muted)]">
                {t.whiteboardNoteNameLabel}
              </label>
              <input
                type="text"
                autoFocus
                value={saveTitleInput}
                onChange={(e) => setSaveTitleInput(e.target.value)}
                onKeyDown={(e) => {
                  if (e.key === 'Enter') {
                    e.preventDefault();
                    handleSaveBoard(!currentNoteId);
                  }
                }}
                placeholder={`${t.whiteboardNoteNameHint} (${nextUntitledBoardTitle(savedNotes)})`}
                className="w-full rounded-xl border border-[var(--border-color)] bg-[var(--bg-page)] px-3 py-2.5 text-sm text-[var(--text-primary)] focus:border-emerald-600 focus:outline-none"
              />
            </div>

            <div className="flex flex-wrap items-center justify-end gap-2 pt-1">
              <button
                type="button"
                onClick={() => setShowSaveModal(false)}
                className="min-h-[38px] rounded-xl border border-[var(--border-color)] px-3.5 py-1.5 text-xs font-bold text-[var(--text-muted)] hover:text-[var(--text-primary)] cursor-pointer"
              >
                {t.cancelLabel}
              </button>
              {currentNoteId && (
                <button
                  type="button"
                  onClick={() => handleSaveBoard(false)}
                  className="min-h-[38px] rounded-xl border border-emerald-600/40 bg-emerald-500/12 px-3.5 py-1.5 text-xs font-bold text-[var(--emerald-primary)] hover:bg-emerald-500/20 cursor-pointer"
                >
                  {t.whiteboardUpdateCurrentBtn}
                </button>
              )}
              <button
                type="button"
                onClick={() => handleSaveBoard(true)}
                className="min-h-[38px] rounded-xl bg-emerald-600 px-4 py-1.5 text-xs font-bold text-white hover:bg-emerald-700 cursor-pointer"
              >
                {currentNoteId ? t.whiteboardSaveAsNewBtn : t.whiteboardSaveBtn}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
