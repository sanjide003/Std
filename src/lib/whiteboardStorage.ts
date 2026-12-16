import type { BoardLang } from './whiteboardIntelligence';

export type SavedLineAlign = 'right' | 'center' | 'left';

export interface SavedWebBoardLine {
  id: string;
  text: string;
  language: BoardLang;
  fontSize: number;
  color: string;
  isBold: boolean;
  align: SavedLineAlign;
}

export interface SavedWebBoardStroke {
  points: Array<{ x: number; y: number; t: number }>;
  color: string;
  width: number;
}

export interface SavedWebWhiteboardNote {
  id: string;
  title: string;
  activeLanguage: BoardLang;
  lines: SavedWebBoardLine[];
  strokes: SavedWebBoardStroke[];
  createdAtMs: number;
  updatedAtMs: number;
}

const STORAGE_KEY = 'ibadia_whiteboard_notes_v1';

export function nextUntitledBoardTitle(existing: SavedWebWhiteboardNote[]): string {
  const re = /^untitled\s+(\d+)$/i;
  let maxNum = 0;
  for (const note of existing) {
    const match = re.exec(note.title.trim());
    if (match) {
      const n = Number.parseInt(match[1], 10);
      if (Number.isFinite(n) && n > maxNum) {
        maxNum = n;
      }
    }
  }
  return `Untitled ${maxNum + 1}`;
}

export function loadSavedWhiteboards(): SavedWebWhiteboardNote[] {
  if (typeof window === 'undefined') return [];
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (!raw) return [];
    const parsed = JSON.parse(raw);
    if (!Array.isArray(parsed)) return [];
    return (parsed as SavedWebWhiteboardNote[])
      .filter((item) => item && typeof item.id === 'string' && Array.isArray(item.lines))
      .sort((a, b) => (b.updatedAtMs ?? 0) - (a.updatedAtMs ?? 0));
  } catch {
    return [];
  }
}

function persistSavedWhiteboards(notes: SavedWebWhiteboardNote[]): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(notes));
  } catch {
    // Ignore storage quota / private mode errors
  }
}

export function saveNewWhiteboardNote(params: {
  rawTitle: string;
  activeLanguage: BoardLang;
  lines: SavedWebBoardLine[];
  strokes: SavedWebBoardStroke[];
}): { note: SavedWebWhiteboardNote; all: SavedWebWhiteboardNote[] } {
  const current = loadSavedWhiteboards();
  const cleanTitle = params.rawTitle.trim() || nextUntitledBoardTitle(current);
  const now = Date.now();
  const note: SavedWebWhiteboardNote = {
    id: `wb-${now}-${current.length + 1}`,
    title: cleanTitle,
    activeLanguage: params.activeLanguage,
    lines: params.lines.map((l) => ({ ...l })),
    strokes: params.strokes.map((s) => ({
      ...s,
      points: s.points.map((p) => ({ ...p })),
    })),
    createdAtMs: now,
    updatedAtMs: now,
  };
  const next = [note, ...current];
  persistSavedWhiteboards(next);
  return { note, all: next };
}

export function updateSavedWhiteboardNote(params: {
  id: string;
  rawTitle: string;
  activeLanguage: BoardLang;
  lines: SavedWebBoardLine[];
  strokes: SavedWebBoardStroke[];
}): { note: SavedWebWhiteboardNote; all: SavedWebWhiteboardNote[] } {
  const current = loadSavedWhiteboards();
  const idx = current.findIndex((n) => n.id === params.id);
  if (idx < 0) {
    return saveNewWhiteboardNote(params);
  }
  const existing = current[idx];
  const cleanTitle = params.rawTitle.trim() || existing.title;
  const now = Date.now();
  const updated: SavedWebWhiteboardNote = {
    ...existing,
    title: cleanTitle,
    activeLanguage: params.activeLanguage,
    lines: params.lines.map((l) => ({ ...l })),
    strokes: params.strokes.map((s) => ({
      ...s,
      points: s.points.map((p) => ({ ...p })),
    })),
    updatedAtMs: now,
  };
  const remaining = current.filter((n) => n.id !== params.id);
  const next = [updated, ...remaining];
  persistSavedWhiteboards(next);
  return { note: updated, all: next };
}

export function renameSavedWhiteboardNote(
  id: string,
  newTitle: string
): SavedWebWhiteboardNote[] {
  const clean = newTitle.trim();
  const current = loadSavedWhiteboards();
  if (!clean) return current;
  const next = current
    .map((n) =>
      n.id === id ? { ...n, title: clean, updatedAtMs: Date.now() } : n
    )
    .sort((a, b) => b.updatedAtMs - a.updatedAtMs);
  persistSavedWhiteboards(next);
  return next;
}

export function deleteSavedWhiteboardNote(id: string): SavedWebWhiteboardNote[] {
  const next = loadSavedWhiteboards().filter((n) => n.id !== id);
  persistSavedWhiteboards(next);
  return next;
}

export function getWhiteboardPreviewText(note: SavedWebWhiteboardNote): string {
  for (const line of note.lines) {
    if (line.text && line.text.trim()) {
      return line.text.trim();
    }
  }
  return '';
}
