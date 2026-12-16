import { jsPDF } from 'jspdf';
import {
  CARD_BOTTOM_FOOTER_RESERVE,
  CARD_HIDPI_SCALE,
  CARD_LOGICAL_WIDTH,
  CARD_SIDE_PAD,
  CARD_TOP_PAD,
  drawUnifiedCardShell,
} from '@/lib/cardExport';
import {
  TAJWEED_CHART_COLUMNS,
  TAJWEED_RULE_CHART_TABLES,
  WAQF_CHART_ROWS,
  type TajweedRuleChartTable,
} from '@/data/tajweedChart';

export type TajweedChartExportTarget = 'noon_sakinah' | 'meem_sakinah' | 'waqf' | 'all';
export type TajweedChartExportFormat = 'png' | 'pdf';

const ARABIC_INDIC = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

function toArabicIndic(n: number): string {
  return String(n)
    .split('')
    .map((ch) => {
      const code = ch.charCodeAt(0) - 48;
      return code >= 0 && code <= 9 ? ARABIC_INDIC[code] : ch;
    })
    .join('');
}

async function ensureChartFontsReady(): Promise<void> {
  if (typeof document === 'undefined' || !document.fonts) return;
  try {
    await Promise.all([
      document.fonts.load('700 28px "Amiri"'),
      document.fonts.load('400 24px "Amiri"'),
      document.fonts.load('700 24px "IbadiaArabiMalayalam"'),
      document.fonts.load('400 20px "IbadiaArabiMalayalam"'),
      document.fonts.load('600 20px "Noto Sans Malayalam"'),
      document.fonts.load('700 22px "Noto Sans Malayalam"'),
      document.fonts.load('700 18px "Plus Jakarta Sans"'),
    ]);
  } catch {
    // Fallback gracefully to system fonts if custom webfont load rejects
  }
  if (document.fonts.ready) {
    await document.fonts.ready;
  }
}

function getResolvedFont(varName: string, fallback: string): string {
  if (typeof document === 'undefined') return fallback;
  const val = getComputedStyle(document.documentElement).getPropertyValue(varName).trim();
  return val ? `${val}, ${fallback}` : fallback;
}

function wrapTextLines(
  ctx: CanvasRenderingContext2D,
  text: string,
  maxWidth: number
): string[] {
  const words = text.trim().split(/\s+/).filter(Boolean);
  if (words.length === 0) return [];
  const lines: string[] = [];
  let current = words[0];
  for (let i = 1; i < words.length; i++) {
    const candidate = `${current} ${words[i]}`;
    if (ctx.measureText(candidate).width <= maxWidth) {
      current = candidate;
    } else {
      lines.push(current);
      current = words[i];
    }
  }
  lines.push(current);
  return lines;
}

function drawRoundedTopRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number
) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.lineTo(x + w - r, y);
  ctx.quadraticCurveTo(x + w, y, x + w, y + r);
  ctx.lineTo(x + w, y + h);
  ctx.lineTo(x, y + h);
  ctx.lineTo(x, y + r);
  ctx.quadraticCurveTo(x, y, x + r, y);
  ctx.closePath();
}

interface MeasuredRuleRow {
  indexText: string;
  ruleArLines: string[];
  ruleArabiMlLines: string[];
  ruleMlLines: string[];
  letterLines: string[];
  noteArabiMlLines: string[];
  noteMlLines: string[];
  exampleLines: string[];
  rowHeight: number;
}

function renderRuleChartCanvas(table: TajweedRuleChartTable): HTMLCanvasElement {
  const arabicFont = getResolvedFont('--font-amiri', '"Amiri", serif');
  const arabiMlFont = `"IbadiaArabiMalayalam", ${arabicFont}`;
  const mlFont = getResolvedFont('--font-malayalam', '"Noto Sans Malayalam", sans-serif');

  const contentW = CARD_LOGICAL_WIDTH - CARD_SIDE_PAD * 2; // 936px
  // RTL column widths: right-to-left => [# (56)] [Rule (278)] [Letters (236)] [Examples (366)]
  const colIndexW = 56;
  const colRuleW = 278;
  const colLettersW = 236;
  const colExamplesW = contentW - colIndexW - colRuleW - colLettersW;

  const measureCanvas = document.createElement('canvas');
  const mctx = measureCanvas.getContext('2d')!;

  const measuredRows: MeasuredRuleRow[] = table.rows.map((row) => {
    mctx.font = `700 23px ${arabicFont}`;
    const ruleArLines = wrapTextLines(mctx, row.ruleAr, colRuleW - 22);

    mctx.font = `600 19px ${arabiMlFont}`;
    const ruleArabiMlLines = wrapTextLines(mctx, row.ruleArabiMl, colRuleW - 22);

    mctx.font = `500 14px ${mlFont}`;
    const ruleMlLines = wrapTextLines(mctx, row.ruleMl, colRuleW - 22);

    mctx.font = `700 22px ${arabicFont}`;
    const letterLines = wrapTextLines(mctx, row.letters, colLettersW - 22);

    mctx.font = `600 16px ${arabiMlFont}`;
    const noteArabiMlLines = row.lettersNoteArabiMl
      ? wrapTextLines(mctx, row.lettersNoteArabiMl, colLettersW - 22)
      : [];

    mctx.font = `500 13px ${mlFont}`;
    const noteMlLines = row.lettersNoteMl
      ? wrapTextLines(mctx, row.lettersNoteMl, colLettersW - 22)
      : [];

    mctx.font = `700 22px ${arabicFont}`;
    const exampleLines = row.examples.flatMap((ex) =>
      wrapTextLines(mctx, ex, colExamplesW - 26)
    );

    const ruleHeight =
      ruleArLines.length * 30 +
      ruleArabiMlLines.length * 28 +
      ruleMlLines.length * 21 +
      8;
    const lettersHeight =
      letterLines.length * 32 +
      (noteArabiMlLines.length > 0 ? noteArabiMlLines.length * 24 + 4 : 0) +
      (noteMlLines.length > 0 ? noteMlLines.length * 20 + 4 : 0);
    const examplesHeight = exampleLines.length * 34;

    const rowHeight = Math.max(88, Math.max(ruleHeight, lettersHeight, examplesHeight) + 28);

    return {
      indexText: toArabicIndic(row.index),
      ruleArLines,
      ruleArabiMlLines,
      ruleMlLines,
      letterLines,
      noteArabiMlLines,
      noteMlLines,
      exampleLines,
      rowHeight,
    };
  });

  const bannerH = 128;
  const theadH = 66;
  const rowsTotalH = measuredRows.reduce((sum, r) => sum + r.rowHeight, 0);
  const logicalHeight =
    CARD_TOP_PAD + bannerH + theadH + rowsTotalH + CARD_BOTTOM_FOOTER_RESERVE + 24;

  const canvas = document.createElement('canvas');
  canvas.width = CARD_LOGICAL_WIDTH * CARD_HIDPI_SCALE;
  canvas.height = logicalHeight * CARD_HIDPI_SCALE;
  const ctx = canvas.getContext('2d')!;
  ctx.scale(CARD_HIDPI_SCALE, CARD_HIDPI_SCALE);

  drawUnifiedCardShell(
    ctx,
    CARD_LOGICAL_WIDTH,
    logicalHeight,
    'Tajweed Chart · Arabi-Malayalam & Malayalam'
  );

  const x0 = CARD_SIDE_PAD;
  let y = CARD_TOP_PAD;

  // Emerald Banner Header
  ctx.fillStyle = '#065f46';
  drawRoundedTopRect(ctx, x0, y, contentW, bannerH, 14);
  ctx.fill();

  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.direction = 'rtl';
  ctx.fillStyle = '#ffffff';
  ctx.font = `700 30px ${arabicFont}`;
  ctx.fillText(table.titleAr, x0 + contentW / 2, y + 32);

  ctx.direction = 'rtl';
  ctx.fillStyle = '#d1fae5';
  ctx.font = `600 22px ${arabiMlFont}`;
  ctx.fillText(table.titleArabiMl, x0 + contentW / 2, y + 70);

  ctx.direction = 'ltr';
  ctx.fillStyle = '#ecfdf5';
  ctx.font = `600 16px ${mlFont}`;
  ctx.fillText(table.titleMl, x0 + contentW / 2, y + 105);

  y += bannerH;

  // Column X boundaries (RTL right-to-left)
  const xIndexLeft = x0 + contentW - colIndexW;
  const xRuleLeft = xIndexLeft - colRuleW;
  const xLettersLeft = xRuleLeft - colLettersW;
  const xExamplesLeft = x0;

  // Table Head
  ctx.fillStyle = '#ecfdf5';
  ctx.fillRect(x0, y, contentW, theadH);

  const drawColHeader = (cx: number, cy: number, arabiMl: string, ml: string) => {
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.direction = 'rtl';
    ctx.fillStyle = '#065f46';
    ctx.font = `700 19px ${arabiMlFont}`;
    ctx.fillText(arabiMl, cx, cy + 22);
    ctx.direction = 'ltr';
    ctx.fillStyle = '#047857';
    ctx.font = `600 13px ${mlFont}`;
    ctx.fillText(ml, cx, cy + 47);
  };

  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillStyle = '#065f46';
  ctx.font = `700 18px "Plus Jakarta Sans", sans-serif`;
  ctx.fillText('#', xIndexLeft + colIndexW / 2, y + theadH / 2);

  drawColHeader(
    xRuleLeft + colRuleW / 2,
    y,
    TAJWEED_CHART_COLUMNS.ruleColArabiMl,
    TAJWEED_CHART_COLUMNS.ruleMl
  );
  drawColHeader(
    xLettersLeft + colLettersW / 2,
    y,
    TAJWEED_CHART_COLUMNS.lettersColArabiMl,
    TAJWEED_CHART_COLUMNS.lettersMl
  );
  drawColHeader(
    xExamplesLeft + colExamplesW / 2,
    y,
    TAJWEED_CHART_COLUMNS.examplesColArabiMl,
    TAJWEED_CHART_COLUMNS.examplesMl
  );

  // Header Borders
  ctx.strokeStyle = '#b7d7c8';
  ctx.lineWidth = 1.5;
  ctx.strokeRect(x0, y, contentW, theadH);
  [xIndexLeft, xRuleLeft, xLettersLeft].forEach((vx) => {
    ctx.beginPath();
    ctx.moveTo(vx, y);
    ctx.lineTo(vx, y + theadH);
    ctx.stroke();
  });

  y += theadH;

  // Body Rows
  measuredRows.forEach((row, idx) => {
    ctx.fillStyle = idx % 2 === 1 ? '#f5fbf8' : '#ffffff';
    ctx.fillRect(x0, y, contentW, row.rowHeight);

    ctx.strokeStyle = '#cde2d7';
    ctx.lineWidth = 1.2;
    ctx.strokeRect(x0, y, contentW, row.rowHeight);
    [xIndexLeft, xRuleLeft, xLettersLeft].forEach((vx) => {
      ctx.beginPath();
      ctx.moveTo(vx, y);
      ctx.lineTo(vx, y + row.rowHeight);
      ctx.stroke();
    });

    // Col 1: Index
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.direction = 'rtl';
    ctx.fillStyle = '#047857';
    ctx.font = `700 22px ${arabicFont}`;
    ctx.fillText(row.indexText, xIndexLeft + colIndexW / 2, y + row.rowHeight / 2);

    // Col 2: Rule (Arabic + Arabi-Malayalam + Malayalam)
    const ruleContentH =
      row.ruleArLines.length * 30 +
      row.ruleArabiMlLines.length * 28 +
      row.ruleMlLines.length * 21 +
      6;
    let ry = y + (row.rowHeight - ruleContentH) / 2 + 15;
    ctx.direction = 'rtl';
    ctx.fillStyle = '#065f46';
    ctx.font = `700 23px ${arabicFont}`;
    row.ruleArLines.forEach((line) => {
      ctx.fillText(line, xRuleLeft + colRuleW / 2, ry);
      ry += 30;
    });
    ctx.direction = 'rtl';
    ctx.fillStyle = '#0f172a';
    ctx.font = `600 19px ${arabiMlFont}`;
    row.ruleArabiMlLines.forEach((line) => {
      ctx.fillText(line, xRuleLeft + colRuleW / 2, ry);
      ry += 28;
    });
    ry += 2;
    ctx.direction = 'ltr';
    ctx.fillStyle = '#475569';
    ctx.font = `500 14px ${mlFont}`;
    row.ruleMlLines.forEach((line) => {
      ctx.fillText(line, xRuleLeft + colRuleW / 2, ry);
      ry += 21;
    });

    // Col 3: Letters
    const lettersContentH =
      row.letterLines.length * 32 +
      (row.noteArabiMlLines.length > 0 ? row.noteArabiMlLines.length * 24 + 4 : 0) +
      (row.noteMlLines.length > 0 ? row.noteMlLines.length * 20 + 4 : 0);
    let ly = y + (row.rowHeight - lettersContentH) / 2 + 16;
    ctx.direction = 'rtl';
    ctx.fillStyle = '#0f172a';
    ctx.font = `700 22px ${arabicFont}`;
    row.letterLines.forEach((line) => {
      ctx.fillText(line, xLettersLeft + colLettersW / 2, ly);
      ly += 32;
    });
    if (row.noteArabiMlLines.length > 0) {
      ly += 2;
      ctx.direction = 'rtl';
      ctx.fillStyle = '#334155';
      ctx.font = `600 16px ${arabiMlFont}`;
      row.noteArabiMlLines.forEach((line) => {
        ctx.fillText(line, xLettersLeft + colLettersW / 2, ly);
        ly += 24;
      });
    }
    if (row.noteMlLines.length > 0) {
      ly += 2;
      ctx.direction = 'ltr';
      ctx.fillStyle = '#475569';
      ctx.font = `500 13px ${mlFont}`;
      row.noteMlLines.forEach((line) => {
        ctx.fillText(line, xLettersLeft + colLettersW / 2, ly);
        ly += 20;
      });
    }

    // Col 4: Examples
    const examplesContentH = row.exampleLines.length * 34;
    let ey = y + (row.rowHeight - examplesContentH) / 2 + 17;
    ctx.direction = 'rtl';
    ctx.fillStyle = '#047857';
    ctx.font = `700 22px ${arabicFont}`;
    row.exampleLines.forEach((line) => {
      ctx.fillText(line, xExamplesLeft + colExamplesW / 2, ey);
      ey += 34;
    });

    y += row.rowHeight;
  });

  // Outer border around table
  ctx.strokeStyle = '#065f46';
  ctx.lineWidth = 2;
  ctx.strokeRect(x0, CARD_TOP_PAD + bannerH, contentW, theadH + rowsTotalH);

  return canvas;
}

interface MeasuredWaqfRow {
  sign: string;
  nameArLines: string[];
  meaningArabiMlLines: string[];
  meaningMlLines: string[];
  rowHeight: number;
}

function renderWaqfChartCanvas(): HTMLCanvasElement {
  const arabicFont = getResolvedFont('--font-amiri', '"Amiri", serif');
  const arabiMlFont = `"IbadiaArabiMalayalam", ${arabicFont}`;
  const mlFont = getResolvedFont('--font-malayalam', '"Noto Sans Malayalam", sans-serif');

  const contentW = CARD_LOGICAL_WIDTH - CARD_SIDE_PAD * 2; // 936px
  const colSignW = 112;
  const colNameW = 280;
  const colMeaningW = contentW - colSignW - colNameW;

  const measureCanvas = document.createElement('canvas');
  const mctx = measureCanvas.getContext('2d')!;

  const measuredRows: MeasuredWaqfRow[] = WAQF_CHART_ROWS.map((row) => {
    mctx.font = `700 21px ${arabicFont}`;
    const nameArLines = wrapTextLines(mctx, row.nameAr, colNameW - 22);
    mctx.font = `600 19px ${arabiMlFont}`;
    const meaningArabiMlLines = wrapTextLines(mctx, row.meaningArabiMl, colMeaningW - 26);
    mctx.font = `500 14px ${mlFont}`;
    const meaningMlLines = wrapTextLines(mctx, row.meaningMl, colMeaningW - 26);
    const meaningH = meaningArabiMlLines.length * 28 + meaningMlLines.length * 21 + 4;
    const contentH = Math.max(nameArLines.length * 30, meaningH);
    return {
      sign: row.sign,
      nameArLines,
      meaningArabiMlLines,
      meaningMlLines,
      rowHeight: Math.max(70, contentH + 26),
    };
  });

  const bannerH = 128;
  const theadH = 66;
  const rowsTotalH = measuredRows.reduce((sum, r) => sum + r.rowHeight, 0);
  const logicalHeight =
    CARD_TOP_PAD + bannerH + theadH + rowsTotalH + CARD_BOTTOM_FOOTER_RESERVE + 24;

  const canvas = document.createElement('canvas');
  canvas.width = CARD_LOGICAL_WIDTH * CARD_HIDPI_SCALE;
  canvas.height = logicalHeight * CARD_HIDPI_SCALE;
  const ctx = canvas.getContext('2d')!;
  ctx.scale(CARD_HIDPI_SCALE, CARD_HIDPI_SCALE);

  drawUnifiedCardShell(
    ctx,
    CARD_LOGICAL_WIDTH,
    logicalHeight,
    'Waqf Signs · Arabi-Malayalam & Malayalam'
  );

  const x0 = CARD_SIDE_PAD;
  let y = CARD_TOP_PAD;

  // Emerald Banner
  ctx.fillStyle = '#065f46';
  drawRoundedTopRect(ctx, x0, y, contentW, bannerH, 14);
  ctx.fill();

  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.direction = 'rtl';
  ctx.fillStyle = '#ffffff';
  ctx.font = `700 30px ${arabicFont}`;
  ctx.fillText(TAJWEED_CHART_COLUMNS.waqfTitleAr, x0 + contentW / 2, y + 32);

  ctx.direction = 'rtl';
  ctx.fillStyle = '#d1fae5';
  ctx.font = `600 22px ${arabiMlFont}`;
  ctx.fillText(TAJWEED_CHART_COLUMNS.waqfTitleArabiMl, x0 + contentW / 2, y + 70);

  ctx.direction = 'ltr';
  ctx.fillStyle = '#ecfdf5';
  ctx.font = `600 16px ${mlFont}`;
  ctx.fillText(TAJWEED_CHART_COLUMNS.waqfTitleMl, x0 + contentW / 2, y + 105);

  y += bannerH;

  const xSignLeft = x0 + contentW - colSignW;
  const xNameLeft = xSignLeft - colNameW;
  const xMeaningLeft = x0;

  ctx.fillStyle = '#ecfdf5';
  ctx.fillRect(x0, y, contentW, theadH);

  const drawColHeader = (cx: number, cy: number, arabiMl: string, ml: string) => {
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.direction = 'rtl';
    ctx.fillStyle = '#065f46';
    ctx.font = `700 19px ${arabiMlFont}`;
    ctx.fillText(arabiMl, cx, cy + 22);
    ctx.direction = 'ltr';
    ctx.fillStyle = '#047857';
    ctx.font = `600 13px ${mlFont}`;
    ctx.fillText(ml, cx, cy + 47);
  };

  drawColHeader(
    xSignLeft + colSignW / 2,
    y,
    '•',
    TAJWEED_CHART_COLUMNS.waqfSignMl
  );
  drawColHeader(
    xNameLeft + colNameW / 2,
    y,
    TAJWEED_CHART_COLUMNS.waqfSignColArabiMl,
    TAJWEED_CHART_COLUMNS.waqfNameMl
  );
  drawColHeader(
    xMeaningLeft + colMeaningW / 2,
    y,
    TAJWEED_CHART_COLUMNS.waqfMeaningColArabiMl,
    TAJWEED_CHART_COLUMNS.waqfMeaningMl
  );

  ctx.strokeStyle = '#b7d7c8';
  ctx.lineWidth = 1.5;
  ctx.strokeRect(x0, y, contentW, theadH);
  [xSignLeft, xNameLeft].forEach((vx) => {
    ctx.beginPath();
    ctx.moveTo(vx, y);
    ctx.lineTo(vx, y + theadH);
    ctx.stroke();
  });

  y += theadH;

  measuredRows.forEach((row, idx) => {
    ctx.fillStyle = idx % 2 === 1 ? '#f5fbf8' : '#ffffff';
    ctx.fillRect(x0, y, contentW, row.rowHeight);

    ctx.strokeStyle = '#cde2d7';
    ctx.lineWidth = 1.2;
    ctx.strokeRect(x0, y, contentW, row.rowHeight);
    [xSignLeft, xNameLeft].forEach((vx) => {
      ctx.beginPath();
      ctx.moveTo(vx, y);
      ctx.lineTo(vx, y + row.rowHeight);
      ctx.stroke();
    });

    // Sign
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.direction = 'rtl';
    ctx.fillStyle = '#047857';
    ctx.font = `700 28px ${arabicFont}`;
    ctx.fillText(row.sign, xSignLeft + colSignW / 2, y + row.rowHeight / 2);

    // Name (Arabic)
    const nameH = row.nameArLines.length * 30;
    let ny = y + (row.rowHeight - nameH) / 2 + 15;
    ctx.fillStyle = '#065f46';
    ctx.font = `700 21px ${arabicFont}`;
    row.nameArLines.forEach((line) => {
      ctx.fillText(line, xNameLeft + colNameW / 2, ny);
      ny += 30;
    });

    // Meaning (Arabi-Malayalam + Malayalam)
    const meanH = row.meaningArabiMlLines.length * 28 + row.meaningMlLines.length * 21 + 4;
    let my = y + (row.rowHeight - meanH) / 2 + 14;
    ctx.direction = 'rtl';
    ctx.fillStyle = '#0f172a';
    ctx.font = `600 19px ${arabiMlFont}`;
    row.meaningArabiMlLines.forEach((line) => {
      ctx.fillText(line, xMeaningLeft + colMeaningW / 2, my);
      my += 28;
    });
    my += 4;
    ctx.direction = 'ltr';
    ctx.fillStyle = '#475569';
    ctx.font = `500 14px ${mlFont}`;
    row.meaningMlLines.forEach((line) => {
      ctx.fillText(line, xMeaningLeft + colMeaningW / 2, my);
      my += 21;
    });

    y += row.rowHeight;
  });

  ctx.strokeStyle = '#065f46';
  ctx.lineWidth = 2;
  ctx.strokeRect(x0, CARD_TOP_PAD + bannerH, contentW, theadH + rowsTotalH);

  return canvas;
}

function stitchCanvasesVertically(canvases: HTMLCanvasElement[]): HTMLCanvasElement {
  const totalHeight = canvases.reduce((sum, c) => sum + c.height, 0);
  const width = Math.max(...canvases.map((c) => c.width));
  const merged = document.createElement('canvas');
  merged.width = width;
  merged.height = totalHeight;
  const ctx = merged.getContext('2d')!;
  let y = 0;
  for (const c of canvases) {
    ctx.drawImage(c, 0, y);
    y += c.height;
  }
  return merged;
}

async function canvasToPngBlob(canvas: HTMLCanvasElement): Promise<Blob> {
  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (b) => (b ? resolve(b) : reject(new Error('PNG export failed'))),
      'image/png'
    );
  });
}

function canvasesToPdfBlob(canvases: HTMLCanvasElement[]): Blob {
  const first = canvases[0];
  const pdf = new jsPDF({
    orientation: 'portrait',
    unit: 'pt',
    format: [first.width * 0.5, first.height * 0.5],
  });

  canvases.forEach((canvas, idx) => {
    const pw = canvas.width * 0.5;
    const ph = canvas.height * 0.5;
    if (idx > 0) {
      pdf.addPage([pw, ph], 'portrait');
    }
    const imgData = canvas.toDataURL('image/jpeg', 0.94);
    pdf.addImage(imgData, 'JPEG', 0, 0, pw, ph);
  });

  return pdf.output('blob');
}

async function deliverBlob(params: {
  blob: Blob;
  filename: string;
  mime: string;
  title: string;
  share: boolean;
}): Promise<'shared' | 'downloaded'> {
  const { blob, filename, mime, title, share } = params;

  if (
    share &&
    typeof navigator !== 'undefined' &&
    navigator.share &&
    typeof File !== 'undefined'
  ) {
    const file = new File([blob], filename, { type: mime });
    if (!navigator.canShare || navigator.canShare({ files: [file] })) {
      try {
        await navigator.share({ title, files: [file] });
        return 'shared';
      } catch {
        // Fall back to direct file download if Web Share is cancelled/unsupported
      }
    }
  }

  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 4000);
  return 'downloaded';
}

export async function exportTajweedChart(params: {
  target: TajweedChartExportTarget;
  format: TajweedChartExportFormat;
  share: boolean;
}): Promise<'shared' | 'downloaded'> {
  await ensureChartFontsReady();

  const canvases: HTMLCanvasElement[] = [];
  if (params.target === 'noon_sakinah' || params.target === 'all') {
    canvases.push(renderRuleChartCanvas(TAJWEED_RULE_CHART_TABLES[0]));
  }
  if (params.target === 'meem_sakinah' || params.target === 'all') {
    canvases.push(renderRuleChartCanvas(TAJWEED_RULE_CHART_TABLES[1]));
  }
  if (params.target === 'waqf' || params.target === 'all') {
    canvases.push(renderWaqfChartCanvas());
  }

  const fileSlugMap: Record<TajweedChartExportTarget, string> = {
    noon_sakinah: 'ibadia_tajweed_noon_sakinah',
    meem_sakinah: 'ibadia_tajweed_meem_sakinah',
    waqf: 'ibadia_tajweed_waqf_signs',
    all: 'ibadia_tajweed_complete_chart',
  };

  const titleMap: Record<TajweedChartExportTarget, string> = {
    noon_sakinah: 'Noon Sakinah & Tanween Chart',
    meem_sakinah: 'Meem Sakinah Chart',
    waqf: 'Waqf Pause Signs Chart',
    all: 'Complete Tajweed & Waqf Chart',
  };

  if (params.format === 'png') {
    const outputCanvas =
      canvases.length === 1 ? canvases[0] : stitchCanvasesVertically(canvases);
    const blob = await canvasToPngBlob(outputCanvas);
    return deliverBlob({
      blob,
      filename: `${fileSlugMap[params.target]}.png`,
      mime: 'image/png',
      title: titleMap[params.target],
      share: params.share,
    });
  }

  const pdfBlob = canvasesToPdfBlob(canvases);
  return deliverBlob({
    blob: pdfBlob,
    filename: `${fileSlugMap[params.target]}.pdf`,
    mime: 'application/pdf',
    title: titleMap[params.target],
    share: params.share,
  });
}
