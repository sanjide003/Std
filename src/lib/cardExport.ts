export const CARD_LOGICAL_WIDTH = 1080;
export const CARD_HIDPI_SCALE = 2; // 2160px output width for crisp HiDPI clarity
export const CARD_SIDE_PAD = 72;
export const CARD_TOP_PAD = 74;
export const CARD_BOTTOM_FOOTER_RESERVE = 96;

/**
 * Produces an identical, clean multi-line text representation across
 * Arabi-Malayalam Studio and Whiteboard for Copy and Share Text actions.
 */
export function formatUnifiedExportText(rawLines: string[]): string {
  const normalized = rawLines.map((line) => line.replace(/\s+$/g, ''));
  while (normalized.length > 0 && normalized[0].trim() === '') {
    normalized.shift();
  }
  while (
    normalized.length > 0 &&
    normalized[normalized.length - 1].trim() === ''
  ) {
    normalized.pop();
  }
  return normalized.join('\n').trim();
}

/**
 * Ensures the custom IbadiaArabiMalayalam font (including custom 'എ' and 'ഒ'
 * vowel glyphs) is loaded before rendering offscreen high-resolution PNGs.
 */
export async function ensureExportFontsReady(): Promise<void> {
  if (typeof document === 'undefined' || !document.fonts) return;
  try {
    await Promise.all([
      document.fonts.load('400 48px "IbadiaArabiMalayalam"'),
      document.fonts.load('700 54px "IbadiaArabiMalayalam"'),
    ]);
  } catch {
    // Ignore browser font load fallback issues
  }
  if (document.fonts.ready) {
    await document.fonts.ready;
  }
}

/**
 * Draws the shared dot-free card shell:
 * - Soft mat backdrop
 * - Clean solid paper surface (zero dots / zero grid lines)
 * - Deep-emerald outer border + fine inner inset double border
 * - Subtle bottom hairline divider + small quiet 'Ibadia' system footer
 */
export function drawUnifiedCardShell(
  ctx: CanvasRenderingContext2D,
  width: number,
  height: number,
  footerLabel: string,
  darkMode = false
): void {
  const matColor = darkMode ? '#090F0D' : '#f3f8f5';
  const paperColor = darkMode ? '#0f1714' : '#ffffff';
  const outerBorderColor = darkMode ? '#10b981' : '#065f46';
  const innerBorderColor = darkMode
    ? 'rgba(52, 211, 153, 0.38)'
    : 'rgba(16, 185, 129, 0.45)';
  const dividerColor = darkMode
    ? 'rgba(52, 211, 153, 0.20)'
    : '#d8ebe1';
  const brandColor = darkMode ? '#a7f3d0' : '#065f46';
  const metaColor = darkMode ? '#94a3b8' : '#64748b';

  // Outer mat
  ctx.fillStyle = matColor;
  ctx.fillRect(0, 0, width, height);

  // Clean paper surface + deep emerald outer border
  ctx.fillStyle = paperColor;
  ctx.strokeStyle = outerBorderColor;
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.roundRect(28, 28, width - 56, height - 56, 26);
  ctx.fill();
  ctx.stroke();

  // Fine inner inset double border
  ctx.strokeStyle = innerBorderColor;
  ctx.lineWidth = 1.3;
  ctx.beginPath();
  ctx.roundRect(38, 38, width - 76, height - 76, 18);
  ctx.stroke();

  // Bottom hairline divider + small system branding strictly at bottom
  const dividerY = height - 86;
  ctx.strokeStyle = dividerColor;
  ctx.lineWidth = 1.2;
  ctx.beginPath();
  ctx.moveTo(CARD_SIDE_PAD, dividerY);
  ctx.lineTo(width - CARD_SIDE_PAD, dividerY);
  ctx.stroke();

  const footerY = height - 55;
  ctx.direction = 'ltr';
  ctx.textBaseline = 'middle';

  ctx.fillStyle = brandColor;
  ctx.font = '700 18px "Plus Jakarta Sans", system-ui, sans-serif';
  ctx.textAlign = 'left';
  ctx.fillText('Ibadia', CARD_SIDE_PAD, footerY);

  ctx.fillStyle = metaColor;
  ctx.font = '600 16px "Plus Jakarta Sans", system-ui, sans-serif';
  ctx.textAlign = 'right';
  ctx.fillText(footerLabel, width - CARD_SIDE_PAD, footerY);

  ctx.textBaseline = 'alphabetic';
}

export async function exportPngBlobAction(params: {
  blob: Blob;
  filename: string;
  title: string;
  share: boolean;
}): Promise<'shared' | 'downloaded'> {
  const { blob, filename, title, share } = params;
  if (
    share &&
    typeof navigator !== 'undefined' &&
    navigator.share &&
    typeof File !== 'undefined'
  ) {
    const file = new File([blob], filename, { type: 'image/png' });
    if (!navigator.canShare || navigator.canShare({ files: [file] })) {
      try {
        await navigator.share({ title, files: [file] });
        return 'shared';
      } catch {
        // Fall through to download
      }
    }
  }

  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
  return 'downloaded';
}
