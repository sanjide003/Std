import { NextRequest, NextResponse } from 'next/server';

interface InkPointPayload {
  x: number;
  y: number;
  t: number;
}

interface HandwritingRequestBody {
  strokes?: InkPointPayload[][];
  writingWidth?: number;
  writingHeight?: number;
  language?: string;
}

const ALLOWED_LANGUAGES = new Set(['ar', 'ml', 'en']);

export async function POST(req: NextRequest) {
  try {
    const body = (await req.json()) as HandwritingRequestBody;
    const rawStrokes = Array.isArray(body?.strokes) ? body.strokes : [];
    const language = ALLOWED_LANGUAGES.has(body?.language ?? '')
      ? (body.language as string)
      : 'ar';
    const writingWidth = Math.max(
      120,
      Math.min(4000, Math.round(Number(body?.writingWidth) || 800))
    );
    const writingHeight = Math.max(
      120,
      Math.min(4000, Math.round(Number(body?.writingHeight) || 600))
    );

    if (rawStrokes.length === 0 || rawStrokes.length > 250) {
      return NextResponse.json({ candidates: [] });
    }

    let baseTime: number | null = null;
    const inkPayload: [number[], number[], number[]][] = [];

    for (const stroke of rawStrokes) {
      if (!Array.isArray(stroke) || stroke.length === 0) continue;
      const xs: number[] = [];
      const ys: number[] = [];
      const ts: number[] = [];
      for (const pt of stroke.slice(0, 2000)) {
        const x = Number(pt?.x);
        const y = Number(pt?.y);
        const t = Number(pt?.t);
        if (!Number.isFinite(x) || !Number.isFinite(y)) continue;
        const safeT = Number.isFinite(t) ? t : Date.now();
        if (baseTime === null) baseTime = safeT;
        xs.push(Math.round(x));
        ys.push(Math.round(y));
        ts.push(Math.max(0, Math.round(safeT - baseTime)));
      }
      if (xs.length > 0) {
        inkPayload.push([xs, ys, ts]);
      }
    }

    if (inkPayload.length === 0) {
      return NextResponse.json({ candidates: [] });
    }

    const upstreamRes = await fetch(
      'https://inputtools.google.com/request?ime=handwriting&app=translate',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          options: 'enable_pre_space',
          requests: [
            {
              writing_guide: {
                writing_area_width: writingWidth,
                writing_area_height: writingHeight,
              },
              ink: inkPayload,
              language,
            },
          ],
        }),
      }
    );

    if (!upstreamRes.ok) {
      return NextResponse.json({ candidates: [] }, { status: 200 });
    }

    const json = await upstreamRes.json();
    const candidates: string[] = [];
    const seen = new Set<string>();

    if (Array.isArray(json) && json[0] === 'SUCCESS' && Array.isArray(json[1])) {
      const firstGroup = json[1][0];
      if (Array.isArray(firstGroup) && Array.isArray(firstGroup[1])) {
        for (const item of firstGroup[1]) {
          if (typeof item !== 'string') continue;
          const trimmed = item.trim();
          if (trimmed && !seen.has(trimmed)) {
            seen.add(trimmed);
            candidates.push(trimmed);
            if (candidates.length >= 6) break;
          }
        }
      }
    }

    return NextResponse.json({ candidates });
  } catch {
    return NextResponse.json({ candidates: [] }, { status: 200 });
  }
}
