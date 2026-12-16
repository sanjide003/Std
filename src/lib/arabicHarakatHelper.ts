export interface StrokePoint {
  x: number;
  y: number;
}

export interface ArabicGraphemeCluster {
  index: number;
  baseText: string;
  marks: string;
  isArabicBase: boolean;
}

export const HARAKAT_MARKS = {
  FATHA: '\u064E',
  KASRA: '\u0650',
  DAMMA: '\u064F',
  SUKUN: '\u0652',
  SHADDA: '\u0651',
  FATHATAN: '\u064B',
  KASRATAN: '\u064D',
  DAMMATAN: '\u064C',
  SMALL_V_ABOVE: '\u065A',
  INVERTED_SMALL_V_ABOVE: '\u065B',
} as const;

const ASPIRATED_BASES = new Set([
  '\u06A9', // ک
  '\u06AF', // گ
  '\u0686', // چ
  '\u062C', // ج
  '\u068A', // ڊ
  '\u0697', // ڗ
  '\u062A', // ت
  '\u062F', // د
  '\u067E', // پ
  '\u0628', // ب
]);

export function isCombiningArabicMarkCode(code: number): boolean {
  return (
    (code >= 0x0610 && code <= 0x061a) ||
    (code >= 0x064b && code <= 0x065f) ||
    code === 0x0670 ||
    (code >= 0x06d6 && code <= 0x06ed) ||
    (code >= 0x08d3 && code <= 0x08ff)
  );
}

export function isCombiningArabicString(value: string): boolean {
  if (!value) return false;
  for (const ch of Array.from(value)) {
    const code = ch.codePointAt(0) ?? 0;
    if (!isCombiningArabicMarkCode(code)) return false;
  }
  return true;
}

function isArabicBaseRune(code: number): boolean {
  return (
    (code >= 0x0620 && code <= 0x064a) ||
    (code >= 0x066e && code <= 0x06d5 && code !== 0x0670) ||
    (code >= 0x06ee && code <= 0x06ff) ||
    (code >= 0x0750 && code <= 0x077f) ||
    (code >= 0x08a0 && code <= 0x08cf)
  );
}

export function splitIntoClusters(text: string): ArabicGraphemeCluster[] {
  const clusters: ArabicGraphemeCluster[] = [];
  const chars = Array.from(text);
  let i = 0;
  while (i < chars.length) {
    const baseText = chars[i];
    const baseCode = baseText.codePointAt(0) ?? 0;
    let marks = '';
    i++;
    while (i < chars.length && isCombiningArabicMarkCode(chars[i].codePointAt(0) ?? 0)) {
      marks += chars[i];
      i++;
    }
    clusters.push({
      index: clusters.length,
      baseText,
      marks,
      isArabicBase: isArabicBaseRune(baseCode),
    });
  }
  return clusters;
}

export function applyHarakatAtCluster(
  text: string,
  clusterIndex: number,
  mark: string
): string {
  const clusters = splitIntoClusters(text);
  if (clusters.length === 0) return text;

  const safeIdx = Math.max(0, Math.min(clusterIndex, clusters.length - 1));
  let targetIdx = safeIdx;
  if (
    clusters[safeIdx].baseText === '\u06BE' &&
    safeIdx > 0 &&
    ASPIRATED_BASES.has(clusters[safeIdx - 1].baseText)
  ) {
    targetIdx = safeIdx - 1;
  }

  const target = clusters[targetIdx];
  if (!target.isArabicBase) return text;

  const existing = Array.from(target.marks);
  const hasShadda = existing.includes(HARAKAT_MARKS.SHADDA);
  const nonShadda = existing.filter((m) => m !== HARAKAT_MARKS.SHADDA);

  let nextMarks: string;
  if (mark === HARAKAT_MARKS.SHADDA) {
    nextMarks = `${hasShadda ? '' : HARAKAT_MARKS.SHADDA}${nonShadda.join('')}`;
  } else if (nonShadda.length === 1 && nonShadda[0] === mark) {
    nextMarks = hasShadda ? HARAKAT_MARKS.SHADDA : '';
  } else {
    nextMarks = `${hasShadda ? HARAKAT_MARKS.SHADDA : ''}${mark}`;
  }

  return clusters
    .map((c, idx) => (idx === targetIdx ? `${c.baseText}${nextMarks}` : `${c.baseText}${c.marks}`))
    .join('');
}

interface StrokeBox {
  minX: number;
  maxX: number;
  minY: number;
  maxY: number;
  width: number;
  height: number;
  centerX: number;
  centerY: number;
  pathLength: number;
  horizontalReversals: number;
  verticalPeaks: number;
  isClosedLoop: boolean;
  hasDownTail: boolean;
  isSlantedDash: boolean;
  isUprightVTick: boolean;
  isInvertedVTick: boolean;
  isShaddaShape: boolean;
}

function buildStrokeBox(pts: StrokePoint[]): StrokeBox {
  let minX = Infinity;
  let maxX = -Infinity;
  let minY = Infinity;
  let maxY = -Infinity;
  let len = 0;
  let hReversals = 0;
  let vReversals = 0;
  let prevDxSign = 0;
  let prevDySign = 0;

  for (let i = 0; i < pts.length; i++) {
    const p = pts[i];
    if (p.x < minX) minX = p.x;
    if (p.x > maxX) maxX = p.x;
    if (p.y < minY) minY = p.y;
    if (p.y > maxY) maxY = p.y;
    if (i > 0) {
      const prev = pts[i - 1];
      len += Math.hypot(p.x - prev.x, p.y - prev.y);
      const dx = p.x - prev.x;
      if (Math.abs(dx) > 1.5) {
        const sign = dx > 0 ? 1 : -1;
        if (prevDxSign !== 0 && sign !== prevDxSign) hReversals++;
        prevDxSign = sign;
      }
      const dy = p.y - prev.y;
      if (Math.abs(dy) > 1.5) {
        const sign = dy > 0 ? 1 : -1;
        if (prevDySign !== 0 && sign !== prevDySign) vReversals++;
        prevDySign = sign;
      }
    }
  }

  const width = maxX - minX;
  const height = maxY - minY;
  const w = Math.max(1, width);
  const h = Math.max(1, height);
  const startEndDist =
    pts.length >= 2
      ? Math.hypot(pts[0].x - pts[pts.length - 1].x, pts[0].y - pts[pts.length - 1].y)
      : 0;

  const isClosedLoop =
    pts.length >= 5 && startEndDist <= Math.max(w, h) * 0.45 && len >= (w + h) * 1.1;
  const hasDownTail =
    pts.length >= 4 && pts[pts.length - 1].y - minY >= h * 0.72 && len >= (w + h) * 1.2;

  let isUprightVTick = false;
  let isInvertedVTick = false;
  if (
    pts.length >= 3 &&
    !isClosedLoop &&
    hReversals <= 1 &&
    vReversals >= 1 &&
    vReversals <= 2 &&
    w >= 9 &&
    h >= 6 &&
    w <= h * 3.2 &&
    h <= w * 2.8
  ) {
    const startY = pts[0].y;
    const endY = pts[pts.length - 1].y;
    const avgEndY = (startY + endY) / 2;
    const maxEndY = Math.max(startY, endY);
    const minEndY = Math.min(startY, endY);
    const sliceStart = Math.max(1, Math.floor(pts.length * 0.2));
    const sliceEnd = Math.min(pts.length - 1, Math.ceil(pts.length * 0.8));
    if (sliceEnd > sliceStart) {
      let midMinY = Infinity;
      let midMaxY = -Infinity;
      for (let i = sliceStart; i < sliceEnd; i++) {
        if (pts[i].y < midMinY) midMinY = pts[i].y;
        if (pts[i].y > midMaxY) midMaxY = pts[i].y;
      }
      if (midMaxY - maxEndY >= h * 0.35 && midMaxY - avgEndY >= h * 0.48) {
        isUprightVTick = true;
      } else if (minEndY - midMinY >= h * 0.35 && avgEndY - midMinY >= h * 0.48) {
        isInvertedVTick = true;
      }
    }
  }

  const isSlantedDash =
    hReversals === 0 &&
    !isUprightVTick &&
    !isInvertedVTick &&
    !isClosedLoop &&
    w >= 11 &&
    w >= h * 1.05 &&
    len <= Math.hypot(w, h) * 1.55;

  const verticalPeaks = vReversals + 1;
  const isShaddaShape =
    hReversals >= 2 ||
    ((verticalPeaks >= 4 || (verticalPeaks >= 3 && hReversals >= 1)) &&
      width >= height * 0.8);

  return {
    minX,
    maxX,
    minY,
    maxY,
    width,
    height,
    centerX: (minX + maxX) / 2,
    centerY: (minY + maxY) / 2,
    pathLength: len,
    horizontalReversals: hReversals,
    verticalPeaks,
    isClosedLoop,
    hasDownTail,
    isSlantedDash,
    isUprightVTick,
    isInvertedVTick,
    isShaddaShape,
  };
}

function isNuqtaCandidate(s: StrokeBox, referenceSpan: number): boolean {
  const span = Math.max(s.width, s.height);
  const ceil = Math.max(13.5, Math.min(22, referenceSpan * 0.145));
  if (span > ceil || s.pathLength > ceil * 2.15) return false;
  if (s.isShaddaShape || s.isUprightVTick || s.isInvertedVTick) return false;
  return !s.isSlantedDash || span <= 11.5;
}

function clusterDots(dots: StrokeBox[], bodyHeight: number): Array<{ centerX: number; count: number }> {
  if (dots.length === 0) return [];
  const radius = Math.max(22, bodyHeight * 0.34);
  const used = new Array<boolean>(dots.length).fill(false);
  const out: Array<{ centerX: number; count: number }> = [];

  for (let i = 0; i < dots.length; i++) {
    if (used[i]) continue;
    used[i] = true;
    let sumX = dots[i].centerX;
    let count = 1;
    for (let j = i + 1; j < dots.length; j++) {
      if (used[j]) continue;
      if (
        Math.abs(dots[j].centerX - dots[i].centerX) <= radius &&
        Math.abs(dots[j].centerY - dots[i].centerY) <= radius
      ) {
        used[j] = true;
        sumX += dots[j].centerX;
        count++;
      }
    }
    out.push({ centerX: sumX / count, count });
  }
  return out;
}

function disambiguateBaseByNuqta(
  base: string,
  aboveDots: number,
  belowDots: number,
  arabiMalayalam: boolean
): string | null {
  if (
    base === '\u0628' ||
    base === '\u062A' ||
    base === '\u062B' ||
    base === '\u0646' ||
    base === '\u064A' ||
    base === '\u067E' ||
    base === '\u066E'
  ) {
    if (arabiMalayalam && belowDots >= 3) return '\u067E'; // پ
    if (belowDots === 2) return '\u064A'; // ي
    if (belowDots === 1) return '\u0628'; // ب
    if (aboveDots >= 3) {
      return arabiMalayalam && base === '\u0646' ? '\u06B9' : '\u062B'; // ڹ / ث
    }
    if (aboveDots === 2) return '\u062A'; // ت
    if (aboveDots === 1) return '\u0646'; // ن
  }

  if (base === '\u062D' || base === '\u062C' || base === '\u062E' || base === '\u0686') {
    if (arabiMalayalam && belowDots >= 3) return '\u0686'; // چ
    if (belowDots >= 1) return '\u062C'; // ج
    if (aboveDots >= 1) return '\u062E'; // خ
  }

  if (base === '\u062F' || base === '\u0630' || base === '\u068A') {
    if (arabiMalayalam && belowDots >= 1) return '\u068A'; // ڊ
    if (aboveDots >= 1) return '\u0630'; // ذ
  }

  if (base === '\u0631' || base === '\u0632' || base === '\u0694' || base === '\u0698') {
    if (arabiMalayalam && aboveDots >= 3) return '\u0698'; // ژ
    if (arabiMalayalam && belowDots >= 1) return '\u0694'; // ڔ
    if (aboveDots === 1) return '\u0632'; // ز
  }

  if (base === '\u0633' || base === '\u0634' || base === '\u06FA') {
    if (arabiMalayalam && aboveDots >= 1 && belowDots >= 1) return '\u06FA'; // ۺ
    if (aboveDots >= 3 && belowDots === 0) return '\u0634'; // ش
  }

  if ((base === '\u0635' || base === '\u0636') && aboveDots >= 1) return '\u0636';
  if ((base === '\u0637' || base === '\u0638') && aboveDots >= 1) return '\u0638';
  if ((base === '\u0639' || base === '\u063A') && aboveDots >= 1) return '\u063A';
  if ((base === '\u0641' || base === '\u0642') && aboveDots >= 2) return '\u0642';

  return null;
}

function classifyAboveStroke(s: StrokeBox, bodyHeight: number): string | null {
  if (s.isShaddaShape) return HARAKAT_MARKS.SHADDA;
  if (s.isUprightVTick) return HARAKAT_MARKS.SMALL_V_ABOVE;
  if (s.isInvertedVTick) return HARAKAT_MARKS.INVERTED_SMALL_V_ABOVE;
  if (s.isClosedLoop && s.width <= Math.max(24, bodyHeight * 0.28)) {
    return s.pathLength > (s.width + s.height) * 1.45
      ? HARAKAT_MARKS.DAMMA
      : HARAKAT_MARKS.SUKUN;
  }
  if (s.hasDownTail || (s.height > s.width * 0.85 && s.horizontalReversals === 1)) {
    return HARAKAT_MARKS.DAMMA;
  }
  if (s.isSlantedDash || s.width >= Math.max(13, bodyHeight * 0.16)) {
    return HARAKAT_MARKS.FATHA;
  }
  return null;
}

function classifySoloDiacriticStrokes(strokes: StrokePoint[][]): string | null {
  if (strokes.length === 0) return null;
  if (strokes.length === 2) {
    const a = buildStrokeBox(strokes[0]);
    const b = buildStrokeBox(strokes[1]);
    if (
      a.isSlantedDash &&
      b.isSlantedDash &&
      Math.abs(a.centerX - b.centerX) <= Math.max(26, a.width)
    ) {
      return HARAKAT_MARKS.FATHATAN;
    }
    return null;
  }
  const s = buildStrokeBox(strokes[0]);
  if (s.width > 95 || s.height > 95) return null;
  if (s.isShaddaShape) return HARAKAT_MARKS.SHADDA;
  if (s.isUprightVTick) return HARAKAT_MARKS.SMALL_V_ABOVE;
  if (s.isInvertedVTick) return HARAKAT_MARKS.INVERTED_SMALL_V_ABOVE;
  if (s.isClosedLoop && s.pathLength <= 115) {
    return s.hasDownTail ? HARAKAT_MARKS.DAMMA : HARAKAT_MARKS.SUKUN;
  }
  if (s.hasDownTail && s.width >= 10) return HARAKAT_MARKS.DAMMA;
  if (s.isSlantedDash && s.width >= 13) return HARAKAT_MARKS.FATHA;
  return null;
}

export function attachHandwrittenHarakat(params: {
  recognizedText: string;
  strokes: StrokePoint[][];
  enableArabiMalayalamNuqta?: boolean;
}): string {
  const { recognizedText, strokes, enableArabiMalayalamNuqta = false } = params;
  if (strokes.length === 0) return recognizedText;

  const trimmed = recognizedText.trim();
  if (
    strokes.length <= 2 &&
    (trimmed === '' ||
      trimmed === '-' ||
      trimmed === '_' ||
      trimmed === '/' ||
      trimmed === '\\' ||
      trimmed === ',' ||
      trimmed === '.' ||
      trimmed === "'" ||
      trimmed === '`' ||
      trimmed === '^' ||
      trimmed === 'v' ||
      trimmed === 'V' ||
      trimmed === 'w' ||
      trimmed === 'W')
  ) {
    const soloMark = classifySoloDiacriticStrokes(strokes);
    if (soloMark) return soloMark;
  }

  const clusters = splitIntoClusters(recognizedText);
  const visualSlotIndices: number[] = [];
  for (let i = 0; i < clusters.length; i++) {
    if (!clusters[i].isArabicBase) continue;
    if (
      clusters[i].baseText === '\u06BE' &&
      i > 0 &&
      ASPIRATED_BASES.has(clusters[i - 1].baseText)
    ) {
      continue;
    }
    visualSlotIndices.push(i);
  }
  if (visualSlotIndices.length === 0) return recognizedText;

  const stats = strokes.filter((s) => s.length > 0).map(buildStrokeBox);
  if (stats.length < 2) return recognizedText;

  let maxSpan = 0;
  let maxHeight = 0;
  let maxPathLen = 0;
  for (const s of stats) {
    maxSpan = Math.max(maxSpan, s.width, s.height);
    if (s.height > maxHeight) maxHeight = s.height;
    if (s.pathLength > maxPathLen) maxPathLen = s.pathLength;
  }
  if (maxSpan < 18) return recognizedText;

  const primarySet = new Set<StrokeBox>();
  const primaryStrokes: StrokeBox[] = [];
  for (const s of stats) {
    if (isNuqtaCandidate(s, maxSpan)) continue;
    const looksLikeCompactMark =
      (s.isShaddaShape || s.isUprightVTick || s.isInvertedVTick || s.isSlantedDash) &&
      s.height <= Math.max(22, maxHeight * 0.42) &&
      s.pathLength < maxPathLen * 0.62;
    if (looksLikeCompactMark) continue;
    const span = Math.max(s.width, s.height);
    if (span >= maxSpan * 0.28 || s.pathLength >= maxPathLen * 0.35) {
      primarySet.add(s);
      primaryStrokes.push(s);
    }
  }
  if (primaryStrokes.length === 0) return recognizedText;

  let bodyMinX = Infinity;
  let bodyMaxX = -Infinity;
  let bodyMinY = Infinity;
  let bodyMaxY = -Infinity;
  for (const s of primaryStrokes) {
    if (s.minX < bodyMinX) bodyMinX = s.minX;
    if (s.maxX > bodyMaxX) bodyMaxX = s.maxX;
    if (s.minY < bodyMinY) bodyMinY = s.minY;
    if (s.maxY > bodyMaxY) bodyMaxY = s.maxY;
  }

  const bodyHeight = Math.max(24, bodyMaxY - bodyMinY);
  const bodyWidth = Math.max(24, bodyMaxX - bodyMinX);
  const sortedPrimaryH = primaryStrokes.map((s) => s.height).sort((a, b) => a - b);
  const sortedPrimaryW = primaryStrokes.map((s) => s.width).sort((a, b) => a - b);
  const medianPrimaryH = sortedPrimaryH[Math.floor(sortedPrimaryH.length / 2)];
  const medianPrimaryW = sortedPrimaryW[Math.floor(sortedPrimaryW.length / 2)];

  const aboveHarakat: StrokeBox[] = [];
  const belowHarakat: StrokeBox[] = [];
  const aboveDots: StrokeBox[] = [];
  const belowDots: StrokeBox[] = [];
  const neighborhoodPad = Math.max(22, medianPrimaryW * 0.45);

  for (const s of stats) {
    if (primarySet.has(s)) continue;

    let localNeighbors = primaryStrokes.filter(
      (p) => s.centerX >= p.minX - neighborhoodPad && s.centerX <= p.maxX + neighborhoodPad
    );
    if (localNeighbors.length === 0) {
      localNeighbors = [...primaryStrokes]
        .sort((a, b) => Math.abs(a.centerX - s.centerX) - Math.abs(b.centerX - s.centerX))
        .slice(0, 2);
    }

    let lMinY = Infinity;
    let lMaxY = -Infinity;
    for (const p of localNeighbors) {
      if (p.minY < lMinY) lMinY = p.minY;
      if (p.maxY > lMaxY) lMaxY = p.maxY;
    }
    const lH = Math.max(22, lMaxY - lMinY);
    const lMidY = (lMinY + lMaxY) / 2;

    const isAbove = s.centerY <= lMinY + lH * 0.24 && s.maxY <= lMidY + lH * 0.06;
    const isBelow = s.centerY >= lMaxY - lH * 0.24 && s.minY >= lMidY - lH * 0.06;
    if (!isAbove && !isBelow) continue;

    if (isNuqtaCandidate(s, Math.max(bodyHeight, lH))) {
      if (isAbove) aboveDots.push(s);
      else belowDots.push(s);
      continue;
    }

    if (
      s.height > Math.max(bodyHeight * 0.5, medianPrimaryH * 1.45) ||
      s.width > Math.max(bodyWidth * 0.42, medianPrimaryW * 2.2)
    ) {
      continue;
    }

    if (isAbove) aboveHarakat.push(s);
    else belowHarakat.push(s);
  }

  const slotCount = visualSlotIndices.length;
  const slotForX = (x: number) => {
    const rtlFraction = Math.max(0, Math.min(0.9999, (bodyMaxX - x) / bodyWidth));
    return Math.max(0, Math.min(slotCount - 1, Math.floor(rtlFraction * slotCount)));
  };

  let current = recognizedText;

  if (aboveDots.length > 0 || belowDots.length > 0) {
    const dotCountsAbove = new Array<number>(slotCount).fill(0);
    const dotCountsBelow = new Array<number>(slotCount).fill(0);

    for (const cl of clusterDots(aboveDots, bodyHeight)) {
      dotCountsAbove[slotForX(cl.centerX)] += cl.count;
    }
    for (const cl of clusterDots(belowDots, bodyHeight)) {
      dotCountsBelow[slotForX(cl.centerX)] += cl.count;
    }

    const updatedClusters = splitIntoClusters(current);
    let changedBase = false;
    for (let sIdx = 0; sIdx < visualSlotIndices.length; sIdx++) {
      const clusterIdx = visualSlotIndices[sIdx];
      if (clusterIdx >= updatedClusters.length) continue;
      const up = dotCountsAbove[sIdx];
      const down = dotCountsBelow[sIdx];
      if (up === 0 && down === 0) continue;

      const curBase = updatedClusters[clusterIdx].baseText;
      const mapped = disambiguateBaseByNuqta(curBase, up, down, enableArabiMalayalamNuqta);
      if (mapped && mapped !== curBase) {
        updatedClusters[clusterIdx] = {
          ...updatedClusters[clusterIdx],
          baseText: mapped,
          isArabicBase: true,
        };
        changedBase = true;
      }
    }
    if (changedBase) {
      current = updatedClusters.map((c) => `${c.baseText}${c.marks}`).join('');
    }
  }

  if (aboveHarakat.length === 0 && belowHarakat.length === 0) {
    return current;
  }

  const detections: Array<{ centerX: number; mark: string }> = [];
  const usedAbove = new Set<number>();
  for (let i = 0; i < aboveHarakat.length; i++) {
    if (usedAbove.has(i)) continue;
    const a = aboveHarakat[i];
    let pairIdx = -1;
    for (let j = i + 1; j < aboveHarakat.length; j++) {
      if (usedAbove.has(j)) continue;
      const b = aboveHarakat[j];
      if (
        Math.abs(a.centerX - b.centerX) <= Math.max(20, a.width * 0.95) &&
        Math.abs(a.centerY - b.centerY) <= Math.max(26, bodyHeight * 0.42)
      ) {
        pairIdx = j;
        break;
      }
    }
    if (pairIdx !== -1 && a.isSlantedDash && aboveHarakat[pairIdx].isSlantedDash) {
      usedAbove.add(i);
      usedAbove.add(pairIdx);
      detections.push({
        centerX: (a.centerX + aboveHarakat[pairIdx].centerX) / 2,
        mark: HARAKAT_MARKS.FATHATAN,
      });
    } else {
      usedAbove.add(i);
      const mark = classifyAboveStroke(a, bodyHeight);
      if (mark) detections.push({ centerX: a.centerX, mark });
    }
  }

  const usedBelow = new Set<number>();
  for (let i = 0; i < belowHarakat.length; i++) {
    if (usedBelow.has(i)) continue;
    const a = belowHarakat[i];
    let pairIdx = -1;
    for (let j = i + 1; j < belowHarakat.length; j++) {
      if (usedBelow.has(j)) continue;
      const b = belowHarakat[j];
      if (
        Math.abs(a.centerX - b.centerX) <= Math.max(20, a.width * 0.95) &&
        Math.abs(a.centerY - b.centerY) <= Math.max(26, bodyHeight * 0.42)
      ) {
        pairIdx = j;
        break;
      }
    }
    if (pairIdx !== -1 && a.isSlantedDash && belowHarakat[pairIdx].isSlantedDash) {
      usedBelow.add(i);
      usedBelow.add(pairIdx);
      detections.push({
        centerX: (a.centerX + belowHarakat[pairIdx].centerX) / 2,
        mark: HARAKAT_MARKS.KASRATAN,
      });
    } else if (a.isSlantedDash || a.width >= Math.max(13, bodyHeight * 0.14)) {
      usedBelow.add(i);
      detections.push({ centerX: a.centerX, mark: HARAKAT_MARKS.KASRA });
    }
  }

  if (detections.length === 0) return current;

  detections.sort((a, b) => {
    if (a.mark === HARAKAT_MARKS.SHADDA && b.mark !== HARAKAT_MARKS.SHADDA) return -1;
    if (b.mark === HARAKAT_MARKS.SHADDA && a.mark !== HARAKAT_MARKS.SHADDA) return 1;
    return 0;
  });

  for (const det of detections) {
    const slot = slotForX(det.centerX);
    const clusterIdx = visualSlotIndices[slot];
    const latestClusters = splitIntoClusters(current);
    if (clusterIdx >= latestClusters.length) continue;

    const existingMarks = latestClusters[clusterIdx].marks;
    const canApply =
      existingMarks === '' ||
      (det.mark === HARAKAT_MARKS.SHADDA &&
        !existingMarks.includes(HARAKAT_MARKS.SHADDA)) ||
      (existingMarks === HARAKAT_MARKS.SHADDA && det.mark !== HARAKAT_MARKS.SHADDA);

    if (canApply) {
      current = applyHarakatAtCluster(current, clusterIdx, det.mark);
    }
  }

  return current;
}
