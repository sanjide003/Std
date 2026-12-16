import 'dart:math' as math;
import 'dart:ui';

class ArabicGraphemeCluster {
  final int index;
  final String baseText;
  final String marks;
  final bool isArabicBase;

  const ArabicGraphemeCluster({
    required this.index,
    required this.baseText,
    required this.marks,
    required this.isArabicBase,
  });

  String get combined => '$baseText$marks';
}

class ArabicWordEditResult {
  final String text;
  final int cursorClusterIndex;

  const ArabicWordEditResult({
    required this.text,
    required this.cursorClusterIndex,
  });
}

class ArabicHarakatHelper {
  ArabicHarakatHelper._();

  static const String fatha = '\u064E';
  static const String kasra = '\u0650';
  static const String damma = '\u064F';
  static const String sukun = '\u0652';
  static const String shadda = '\u0651';
  static const String fathatan = '\u064B';
  static const String kasratan = '\u064D';
  static const String dammatan = '\u064C';
  static const String quranSukun = '\u06E1';
  static const String superscriptAlif = '\u0670';
  static const String maddah = '\u0653';
  static const String hamzaAbove = '\u0654';
  static const String hamzaBelow = '\u0655';
  static const String invertedDamma = '\u0657';
  static const String noonGhunnaMark = '\u0658';
  static const String smallVAbove = '\u065A';
  static const String invertedSmallVAbove = '\u065B';
  static const String subscriptAlifArabiMal = '\u08E3';

  static bool isCombiningArabicMark(int codeUnit) {
    return (codeUnit >= 0x0610 && codeUnit <= 0x061A) ||
        (codeUnit >= 0x064B && codeUnit <= 0x065F) ||
        codeUnit == 0x0670 ||
        (codeUnit >= 0x06D6 && codeUnit <= 0x06ED) ||
        (codeUnit >= 0x08D3 && codeUnit <= 0x08FF);
  }

  static bool isCombiningString(String value) {
    if (value.isEmpty) return false;
    return value.runes.every(isCombiningArabicMark);
  }

  static bool isArabicBaseRune(int rune) {
    return (rune >= 0x0620 && rune <= 0x064A) ||
        (rune >= 0x066E && rune <= 0x06D5 && rune != 0x0670) ||
        (rune >= 0x06EE && rune <= 0x06FF) ||
        (rune >= 0x0750 && rune <= 0x077F) ||
        (rune >= 0x08A0 && rune <= 0x08CF);
  }

  static List<ArabicGraphemeCluster> splitIntoClusters(String text) {
    final clusters = <ArabicGraphemeCluster>[];
    final runes = text.runes.toList();
    int i = 0;
    while (i < runes.length) {
      final int baseRune = runes[i];
      final String baseStr = String.fromCharCode(baseRune);
      final markBuf = StringBuffer();
      i++;
      while (i < runes.length && isCombiningArabicMark(runes[i])) {
        markBuf.writeCharCode(runes[i]);
        i++;
      }
      clusters.add(
        ArabicGraphemeCluster(
          index: clusters.length,
          baseText: baseStr,
          marks: markBuf.toString(),
          isArabicBase: isArabicBaseRune(baseRune),
        ),
      );
    }
    return clusters;
  }

  static const Set<String> aspiratedBaseLetters = {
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
  };

  /// Smart Harakat attachment onto a specific [clusterIndex].
  /// Keeps Shadda (`ّ`) compatible with any short vowel (`َ ِ ُ ً ٍ ٌ ْ ...`),
  /// replaces mutually exclusive vowel signs cleanly instead of stacking
  /// conflicting vowels, and toggles off if tapping the exact same mark.
  /// If [clusterIndex] points to `ھ` (`\u06BE`) preceded by an aspirated base
  /// consonant, redirects the mark onto the preceding base consonant.
  static ArabicWordEditResult applyHarakatAtCluster(
    String text,
    int clusterIndex,
    String mark,
  ) {
    final clusters = splitIntoClusters(text);
    if (clusters.isEmpty) {
      return ArabicWordEditResult(text: text, cursorClusterIndex: 0);
    }
    final int safeIdx = clusterIndex.clamp(0, clusters.length - 1);
    int targetIdx = safeIdx;
    if (clusters[safeIdx].baseText == '\u06BE' &&
        safeIdx > 0 &&
        aspiratedBaseLetters.contains(clusters[safeIdx - 1].baseText)) {
      targetIdx = safeIdx - 1;
    }
    final target = clusters[targetIdx];
    if (!target.isArabicBase) {
      return ArabicWordEditResult(text: text, cursorClusterIndex: safeIdx);
    }

    final existingRunes = target.marks.runes.toList();
    final int markRune = mark.runes.first;
    final bool hasShadda = existingRunes.contains(0x0651);
    final List<int> nonShaddaMarks =
        existingRunes.where((r) => r != 0x0651).toList();

    final String nextMarks;
    if (markRune == 0x0651) {
      // Toggle Shadda while preserving any existing vowel mark
      final buf = StringBuffer();
      if (!hasShadda) buf.write(shadda);
      for (final r in nonShaddaMarks) {
        buf.writeCharCode(r);
      }
      nextMarks = buf.toString();
    } else if (nonShaddaMarks.length == 1 && nonShaddaMarks.first == markRune) {
      // Tapping the same vowel again removes that vowel
      nextMarks = hasShadda ? shadda : '';
    } else {
      // Replace short vowel cleanly (keeping Shadda first if present)
      nextMarks = '${hasShadda ? shadda : ''}$mark';
    }

    final out = StringBuffer();
    for (int i = 0; i < clusters.length; i++) {
      if (i == targetIdx) {
        out.write(target.baseText);
        out.write(nextMarks);
      } else {
        out.write(clusters[i].combined);
      }
    }
    return ArabicWordEditResult(
      text: out.toString(),
      cursorClusterIndex: safeIdx,
    );
  }

  static ArabicWordEditResult clearHarakatAtCluster(
    String text,
    int clusterIndex,
  ) {
    final clusters = splitIntoClusters(text);
    if (clusters.isEmpty) {
      return ArabicWordEditResult(text: text, cursorClusterIndex: 0);
    }
    final int safeIdx = clusterIndex.clamp(0, clusters.length - 1);
    int targetIdx = safeIdx;
    if (clusters[safeIdx].baseText == '\u06BE' &&
        clusters[safeIdx].marks.isEmpty &&
        safeIdx > 0 &&
        aspiratedBaseLetters.contains(clusters[safeIdx - 1].baseText)) {
      targetIdx = safeIdx - 1;
    }
    final out = StringBuffer();
    for (int i = 0; i < clusters.length; i++) {
      if (i == targetIdx) {
        out.write(clusters[i].baseText);
      } else {
        out.write(clusters[i].combined);
      }
    }
    return ArabicWordEditResult(
      text: out.toString(),
      cursorClusterIndex: safeIdx,
    );
  }

  static ArabicWordEditResult insertBaseTextAtCluster(
    String text,
    int clusterIndex,
    String insertion,
  ) {
    final clusters = splitIntoClusters(text);
    if (clusters.isEmpty) {
      final newClusters = splitIntoClusters(insertion);
      return ArabicWordEditResult(
        text: insertion,
        cursorClusterIndex: math.max(0, newClusters.length - 1),
      );
    }
    final int safeIdx = clusterIndex.clamp(0, clusters.length - 1);
    final out = StringBuffer();
    for (int i = 0; i < clusters.length; i++) {
      out.write(clusters[i].combined);
      if (i == safeIdx) {
        out.write(insertion);
      }
    }
    final insertedClusters = splitIntoClusters(insertion).length;
    return ArabicWordEditResult(
      text: out.toString(),
      cursorClusterIndex: safeIdx + math.max(1, insertedClusters),
    );
  }

  static ArabicWordEditResult backspaceAtCluster(
    String text,
    int clusterIndex,
  ) {
    final clusters = splitIntoClusters(text);
    if (clusters.isEmpty) {
      return const ArabicWordEditResult(text: '', cursorClusterIndex: 0);
    }
    final int safeIdx = clusterIndex.clamp(0, clusters.length - 1);
    final target = clusters[safeIdx];

    if (target.marks.isNotEmpty) {
      final markRunes = target.marks.runes.toList()..removeLast();
      final out = StringBuffer();
      for (int i = 0; i < clusters.length; i++) {
        if (i == safeIdx) {
          out.write(target.baseText);
          out.write(String.fromCharCodes(markRunes));
        } else {
          out.write(clusters[i].combined);
        }
      }
      return ArabicWordEditResult(
        text: out.toString(),
        cursorClusterIndex: safeIdx,
      );
    }

    final out = StringBuffer();
    for (int i = 0; i < clusters.length; i++) {
      if (i != safeIdx) {
        out.write(clusters[i].combined);
      }
    }
    final nextLen = clusters.length - 1;
    final nextCursor = nextLen <= 0 ? 0 : (safeIdx - 1).clamp(0, nextLen - 1);
    return ArabicWordEditResult(
      text: out.toString(),
      cursorClusterIndex: nextCursor,
    );
  }

  /// Analyzes handwritten strokes drawn in Arabic or Arabi-Malayalam mode.
  /// - Supports standalone harakat/tick strokes (`ـَ`, `ـُ`, `ـْ`, `ـّ`, `ـٚ`, `ـٛ`, `ـً`).
  /// - Uses local per-column baseline bands (tolerant to slanted writing or tall ascenders).
  /// - Never discards single-tap `nuqta` dot strokes: counts 1/2/3-dot clusters above
  ///   and below each letter column to restore dropped Arabic & Arabi-Malayalam
  ///   consonant dots (`پ چ ڊ ڔ ژ ۺ ب ت ث ج خ ذ ز ش ض ط ظ ع غ`).
  /// - Detects & stacks Shadda (`ـّ`) with Fatha/Kasra/Damma/Sukun/`ـٚ`/`ـٛ` cleanly.
  static String attachHandwrittenHarakat({
    required String recognizedText,
    required List<List<Offset>> strokes,
    bool enableArabiMalayalamNuqta = false,
  }) {
    if (strokes.isEmpty) return recognizedText;

    // 1. Handle diacritic-only gesture (e.g. user wrote ONLY a Fatha/Damma/Shadda/V-tick)
    final trimmed = recognizedText.trim();
    if (strokes.length <= 2 &&
        (trimmed.isEmpty ||
            trimmed == '-' ||
            trimmed == '_' ||
            trimmed == '/' ||
            trimmed == '\\' ||
            trimmed == ',' ||
            trimmed == '.' ||
            trimmed == '\'' ||
            trimmed == '`' ||
            trimmed == '^' ||
            trimmed == 'v' ||
            trimmed == 'V' ||
            trimmed == 'w' ||
            trimmed == 'W')) {
      final soloMark = _classifySoloDiacriticStrokes(strokes);
      if (soloMark != null) {
        return soloMark;
      }
    }

    final clusters = splitIntoClusters(recognizedText);
    // Group aspirated consonant + دوچشمی ه (`ھ`) into the same visual RTL slot
    final visualSlotIndices = <int>[];
    for (int i = 0; i < clusters.length; i++) {
      if (!clusters[i].isArabicBase) continue;
      if (clusters[i].baseText == '\u06BE' &&
          i > 0 &&
          aspiratedBaseLetters.contains(clusters[i - 1].baseText)) {
        continue;
      }
      visualSlotIndices.add(i);
    }
    if (visualSlotIndices.isEmpty) return recognizedText;

    // Compute per-stroke metrics
    final stats = <_StrokeBox>[];
    for (final pts in strokes) {
      if (pts.isEmpty) continue;
      stats.add(_StrokeBox.fromPoints(pts));
    }
    if (stats.length < 2) return recognizedText;

    double maxSpan = 0.0;
    double maxHeight = 0.0;
    double maxPathLen = 0.0;
    for (final s in stats) {
      maxSpan = math.max(maxSpan, math.max(s.width, s.height));
      if (s.height > maxHeight) maxHeight = s.height;
      if (s.pathLength > maxPathLen) maxPathLen = s.pathLength;
    }
    if (maxSpan < 18.0) return recognizedText;

    // Primary strokes: main letter bodies (exclude dots & compact harakat/shadda/ticks)
    final primaryStrokes = stats.where((s) {
      final double span = math.max(s.width, s.height);
      if (s.isNuqtaCandidate(maxSpan)) return false;
      final bool looksLikeCompactMark =
          (s.isShaddaShape || s.isUprightVTick || s.isInvertedVTick || s.isSlantedDash) &&
              s.height <= math.max(22.0, maxHeight * 0.42) &&
              s.pathLength < maxPathLen * 0.62;
      if (looksLikeCompactMark) return false;
      return span >= maxSpan * 0.28 || s.pathLength >= maxPathLen * 0.35;
    }).toList();
    if (primaryStrokes.isEmpty) return recognizedText;

    double bodyMinX = double.infinity;
    double bodyMaxX = -double.infinity;
    double bodyMinY = double.infinity;
    double bodyMaxY = -double.infinity;
    for (final s in primaryStrokes) {
      if (s.minX < bodyMinX) bodyMinX = s.minX;
      if (s.maxX > bodyMaxX) bodyMaxX = s.maxX;
      if (s.minY < bodyMinY) bodyMinY = s.minY;
      if (s.maxY > bodyMaxY) bodyMaxY = s.maxY;
    }

    final double bodyHeight = math.max(24.0, bodyMaxY - bodyMinY);
    final double bodyWidth = math.max(24.0, bodyMaxX - bodyMinX);
    final sortedPrimaryH = primaryStrokes.map((s) => s.height).toList()..sort();
    final sortedPrimaryW = primaryStrokes.map((s) => s.width).toList()..sort();
    final double medianPrimaryH = sortedPrimaryH[sortedPrimaryH.length ~/ 2];
    final double medianPrimaryW = sortedPrimaryW[sortedPrimaryW.length ~/ 2];

    final aboveHarakat = <_StrokeBox>[];
    final belowHarakat = <_StrokeBox>[];
    final aboveDots = <_StrokeBox>[];
    final belowDots = <_StrokeBox>[];

    final double neighborhoodPad = math.max(22.0, medianPrimaryW * 0.45);

    for (final s in stats) {
      if (primaryStrokes.contains(s)) continue;

      // Local baseline band for s.centerX (avoids tall Alif/Lam masking short letters)
      final localNeighbors = primaryStrokes
          .where(
            (p) =>
                s.centerX >= p.minX - neighborhoodPad &&
                s.centerX <= p.maxX + neighborhoodPad,
          )
          .toList();
      if (localNeighbors.isEmpty) {
        final byDist = List<_StrokeBox>.from(primaryStrokes)
          ..sort(
            (a, b) => (a.centerX - s.centerX)
                .abs()
                .compareTo((b.centerX - s.centerX).abs()),
          );
        localNeighbors.addAll(byDist.take(2));
      }

      double lMinY = double.infinity;
      double lMaxY = -double.infinity;
      for (final p in localNeighbors) {
        if (p.minY < lMinY) lMinY = p.minY;
        if (p.maxY > lMaxY) lMaxY = p.maxY;
      }
      final double lH = math.max(22.0, lMaxY - lMinY);
      final double lMidY = (lMinY + lMaxY) / 2;

      final bool isAbove = s.centerY <= lMinY + lH * 0.24 &&
          s.maxY <= lMidY + lH * 0.06;
      final bool isBelow = s.centerY >= lMaxY - lH * 0.24 &&
          s.minY >= lMidY - lH * 0.06;

      if (!isAbove && !isBelow) continue;

      if (s.isNuqtaCandidate(math.max(bodyHeight, lH))) {
        if (isAbove) {
          aboveDots.add(s);
        } else {
          belowDots.add(s);
        }
        continue;
      }

      // Non-dot haraka candidate must stay reasonably compact vs local letter body
      if (s.height > math.max(bodyHeight * 0.50, medianPrimaryH * 1.45) ||
          s.width > math.max(bodyWidth * 0.42, medianPrimaryW * 2.2)) {
        continue;
      }

      if (isAbove) {
        aboveHarakat.add(s);
      } else {
        belowHarakat.add(s);
      }
    }

    final int slotCount = visualSlotIndices.length;
    int slotForX(double x) {
      final double rtlFraction =
          ((bodyMaxX - x) / bodyWidth).clamp(0.0, 0.9999);
      return (rtlFraction * slotCount).floor().clamp(0, slotCount - 1);
    }

    String current = recognizedText;

    // 2. Nuqta dot cluster resolution per RTL letter slot
    if (aboveDots.isNotEmpty || belowDots.isNotEmpty) {
      final dotCountsAbove = List<int>.filled(slotCount, 0);
      final dotCountsBelow = List<int>.filled(slotCount, 0);

      // Cluster tightly grouped dots to match one letter column cleanly
      for (final cluster in _clusterDots(aboveDots, bodyHeight)) {
        final slot = slotForX(cluster.centerX);
        dotCountsAbove[slot] += cluster.count;
      }
      for (final cluster in _clusterDots(belowDots, bodyHeight)) {
        final slot = slotForX(cluster.centerX);
        dotCountsBelow[slot] += cluster.count;
      }

      final updatedClusters = splitIntoClusters(current);
      bool changedBase = false;
      for (int sIdx = 0; sIdx < visualSlotIndices.length; sIdx++) {
        final int clusterIdx = visualSlotIndices[sIdx];
        if (clusterIdx >= updatedClusters.length) continue;
        final int up = dotCountsAbove[sIdx];
        final int down = dotCountsBelow[sIdx];
        if (up == 0 && down == 0) continue;

        final String curBase = updatedClusters[clusterIdx].baseText;
        final String? mappedBase = _disambiguateBaseByNuqta(
          curBase,
          aboveDots: up,
          belowDots: down,
          arabiMalayalam: enableArabiMalayalamNuqta,
        );
        if (mappedBase != null && mappedBase != curBase) {
          updatedClusters[clusterIdx] = ArabicGraphemeCluster(
            index: clusterIdx,
            baseText: mappedBase,
            marks: updatedClusters[clusterIdx].marks,
            isArabicBase: true,
          );
          changedBase = true;
        }
      }
      if (changedBase) {
        current = updatedClusters.map((c) => c.combined).join();
      }
    }

    if (aboveHarakat.isEmpty && belowHarakat.isEmpty) {
      return current;
    }

    // 3. Classify above & below Harakat strokes (including Shadda+Vowel & Tanwin pairs)
    final detections = <_DetectedDiacritic>[];
    final usedAbove = <int>{};
    for (int i = 0; i < aboveHarakat.length; i++) {
      if (usedAbove.contains(i)) continue;
      final a = aboveHarakat[i];
      int? pairIdx;
      for (int j = i + 1; j < aboveHarakat.length; j++) {
        if (usedAbove.contains(j)) continue;
        final b = aboveHarakat[j];
        if ((a.centerX - b.centerX).abs() <= math.max(20.0, a.width * 0.95) &&
            (a.centerY - b.centerY).abs() <= math.max(26.0, bodyHeight * 0.42)) {
          pairIdx = j;
          break;
        }
      }
      if (pairIdx != null) {
        final b = aboveHarakat[pairIdx];
        if (a.isSlantedDash && b.isSlantedDash) {
          usedAbove.add(i);
          usedAbove.add(pairIdx);
          detections.add(
            _DetectedDiacritic(
              centerX: (a.centerX + b.centerX) / 2,
              mark: fathatan,
            ),
          );
          continue;
        }
      }
      usedAbove.add(i);
      final mark = _classifyAboveStroke(a, bodyHeight);
      if (mark != null) {
        detections.add(_DetectedDiacritic(centerX: a.centerX, mark: mark));
      }
    }

    final usedBelow = <int>{};
    for (int i = 0; i < belowHarakat.length; i++) {
      if (usedBelow.contains(i)) continue;
      final a = belowHarakat[i];
      int? pairIdx;
      for (int j = i + 1; j < belowHarakat.length; j++) {
        if (usedBelow.contains(j)) continue;
        final b = belowHarakat[j];
        if ((a.centerX - b.centerX).abs() <= math.max(20.0, a.width * 0.95) &&
            (a.centerY - b.centerY).abs() <= math.max(26.0, bodyHeight * 0.42)) {
          pairIdx = j;
          break;
        }
      }
      if (pairIdx != null &&
          a.isSlantedDash &&
          belowHarakat[pairIdx].isSlantedDash) {
        usedBelow.add(i);
        usedBelow.add(pairIdx);
        detections.add(
          _DetectedDiacritic(
            centerX: (a.centerX + belowHarakat[pairIdx].centerX) / 2,
            mark: kasratan,
          ),
        );
      } else if (a.isSlantedDash ||
          a.width >= math.max(13.0, bodyHeight * 0.14)) {
        usedBelow.add(i);
        detections.add(_DetectedDiacritic(centerX: a.centerX, mark: kasra));
      }
    }

    if (detections.isEmpty) return current;

    // Apply Shadda marks first so vowel marks stack cleanly above Shadda
    detections.sort((a, b) {
      if (a.mark == shadda && b.mark != shadda) return -1;
      if (b.mark == shadda && a.mark != shadda) return 1;
      return 0;
    });

    for (final det in detections) {
      final int slot = slotForX(det.centerX);
      final int clusterIdx = visualSlotIndices[slot];
      final latestClusters = splitIntoClusters(current);
      if (clusterIdx >= latestClusters.length) continue;

      final existingMarks = latestClusters[clusterIdx].marks;
      final bool canApply = existingMarks.isEmpty ||
          (det.mark == shadda && !existingMarks.contains(shadda)) ||
          (existingMarks == shadda && det.mark != shadda);
      if (canApply) {
        current = applyHarakatAtCluster(current, clusterIdx, det.mark).text;
      }
    }
    return current;
  }

  static List<_DotCluster> _clusterDots(
    List<_StrokeBox> dots,
    double bodyHeight,
  ) {
    if (dots.isEmpty) return const [];
    final double radius = math.max(22.0, bodyHeight * 0.34);
    final used = List<bool>.filled(dots.length, false);
    final out = <_DotCluster>[];

    for (int i = 0; i < dots.length; i++) {
      if (used[i]) continue;
      used[i] = true;
      double sumX = dots[i].centerX;
      int count = 1;
      for (int j = i + 1; j < dots.length; j++) {
        if (used[j]) continue;
        final dx = (dots[j].centerX - dots[i].centerX).abs();
        final dy = (dots[j].centerY - dots[i].centerY).abs();
        if (dx <= radius && dy <= radius) {
          used[j] = true;
          sumX += dots[j].centerX;
          count++;
        }
      }
      out.add(_DotCluster(centerX: sumX / count, count: count));
    }
    return out;
  }

  static String? _disambiguateBaseByNuqta(
    String base, {
    required int aboveDots,
    required int belowDots,
    required bool arabiMalayalam,
  }) {
    // Beh/Teh/Theh/Peh/Yeh family
    if (base == '\u0628' ||
        base == '\u062A' ||
        base == '\u062B' ||
        base == '\u0646' ||
        base == '\u064A' ||
        base == '\u067E' ||
        base == '\u066E') {
      if (arabiMalayalam && belowDots >= 3) return '\u067E'; // پ
      if (belowDots == 2) return '\u064A'; // ي
      if (belowDots == 1) return '\u0628'; // ب
      if (aboveDots >= 3) {
        return arabiMalayalam && base == '\u0646' ? '\u06B9' : '\u062B'; // ڹ / ث
      }
      if (aboveDots == 2) return '\u062A'; // ت
      if (aboveDots == 1) return '\u0646'; // ن
    }

    // Jeem/Hah/Khah/Cheh family
    if (base == '\u062D' ||
        base == '\u062C' ||
        base == '\u062E' ||
        base == '\u0686') {
      if (arabiMalayalam && belowDots >= 3) return '\u0686'; // چ
      if (belowDots >= 1) return '\u062C'; // ج
      if (aboveDots >= 1) return '\u062E'; // خ
    }

    // Dal/Thal/Arabi-Malayalam Tta (ڊ)
    if (base == '\u062F' || base == '\u0630' || base == '\u068A') {
      if (arabiMalayalam && belowDots >= 1) return '\u068A'; // ڊ
      if (aboveDots >= 1) return '\u0630'; // ذ
    }

    // Reh/Zain/Arabi-Malayalam Rra (ڔ)/Zha (ژ)
    if (base == '\u0631' ||
        base == '\u0632' ||
        base == '\u0694' ||
        base == '\u0698') {
      if (arabiMalayalam && aboveDots >= 3) return '\u0698'; // ژ
      if (arabiMalayalam && belowDots >= 1) return '\u0694'; // ڔ
      if (aboveDots == 1) return '\u0632'; // ز
    }

    // Seen/Sheen/Ponnani Sha (ۺ)
    if (base == '\u0633' || base == '\u0634' || base == '\u06FA') {
      if (arabiMalayalam && aboveDots >= 1 && belowDots >= 1) {
        return '\u06FA'; // ۺ
      }
      if (aboveDots >= 3 && belowDots == 0) return '\u0634'; // ش
    }

    // Sad/Dad
    if ((base == '\u0635' || base == '\u0636') && aboveDots >= 1) {
      return '\u0636'; // ض
    }

    // Tah/Zah
    if ((base == '\u0637' || base == '\u0638') && aboveDots >= 1) {
      return '\u0638'; // ظ
    }

    // Ain/Ghain
    if ((base == '\u0639' || base == '\u063A') && aboveDots >= 1) {
      return '\u063A'; // غ
    }

    // Feh/Qaf
    if ((base == '\u0641' || base == '\u0642') && aboveDots >= 2) {
      return '\u0642'; // ق
    }

    return null;
  }

  static String? _classifyAboveStroke(_StrokeBox s, double bodyHeight) {
    if (s.isShaddaShape) {
      return shadda;
    }
    if (s.isUprightVTick) {
      return smallVAbove; // ـٚ (എ)
    }
    if (s.isInvertedVTick) {
      return invertedSmallVAbove; // ـٛ (ഒ)
    }
    if (s.isClosedLoop && s.width <= math.max(24.0, bodyHeight * 0.28)) {
      return s.pathLength > (s.width + s.height) * 1.45 ? damma : sukun;
    }
    if (s.hasDownTail ||
        (s.height > s.width * 0.85 && s.horizontalReversals == 1)) {
      return damma;
    }
    if (s.isSlantedDash || s.width >= math.max(13.0, bodyHeight * 0.16)) {
      return fatha;
    }
    return null;
  }

  static String? _classifySoloDiacriticStrokes(List<List<Offset>> strokes) {
    if (strokes.isEmpty) return null;
    if (strokes.length == 2) {
      final a = _StrokeBox.fromPoints(strokes[0]);
      final b = _StrokeBox.fromPoints(strokes[1]);
      if (a.isSlantedDash &&
          b.isSlantedDash &&
          (a.centerX - b.centerX).abs() <= math.max(26.0, a.width)) {
        return fathatan;
      }
      return null;
    }
    final s = _StrokeBox.fromPoints(strokes.first);
    if (s.width > 95.0 || s.height > 95.0) return null;
    if (s.isShaddaShape) return shadda;
    if (s.isUprightVTick) return smallVAbove;
    if (s.isInvertedVTick) return invertedSmallVAbove;
    if (s.isClosedLoop && s.pathLength <= 115.0) {
      return s.hasDownTail ? damma : sukun;
    }
    if (s.hasDownTail && s.width >= 10.0) {
      return damma;
    }
    if (s.isSlantedDash && s.width >= 13.0) {
      return fatha;
    }
    return null;
  }
}

class _DotCluster {
  final double centerX;
  final int count;

  const _DotCluster({
    required this.centerX,
    required this.count,
  });
}

class _DetectedDiacritic {
  final double centerX;
  final String mark;

  const _DetectedDiacritic({
    required this.centerX,
    required this.mark,
  });
}

class _StrokeBox {
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final double pathLength;
  final int horizontalReversals;
  final int verticalPeaks;
  final bool isClosedLoop;
  final bool hasDownTail;
  final bool isSlantedDash;
  final bool isUprightVTick;
  final bool isInvertedVTick;

  const _StrokeBox({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.pathLength,
    required this.horizontalReversals,
    required this.verticalPeaks,
    required this.isClosedLoop,
    required this.hasDownTail,
    required this.isSlantedDash,
    required this.isUprightVTick,
    required this.isInvertedVTick,
  });

  double get width => maxX - minX;
  double get height => maxY - minY;
  double get centerX => (minX + maxX) / 2;
  double get centerY => (minY + maxY) / 2;

  bool get isShaddaShape =>
      horizontalReversals >= 2 ||
      ((verticalPeaks >= 4 || (verticalPeaks >= 3 && horizontalReversals >= 1)) &&
          width >= height * 0.8);

  bool isNuqtaCandidate(double referenceSpan) {
    final double span = math.max(width, height);
    final double ceil = math.max(13.5, math.min(22.0, referenceSpan * 0.145));
    if (span > ceil || pathLength > ceil * 2.15) return false;
    if (isShaddaShape || isUprightVTick || isInvertedVTick) return false;
    // Allow micro single-tap dots and compact round dots
    return !isSlantedDash || span <= 11.5;
  }

  factory _StrokeBox.fromPoints(List<Offset> pts) {
    double minX = double.infinity;
    double maxX = -double.infinity;
    double minY = double.infinity;
    double maxY = -double.infinity;
    double len = 0.0;
    int hReversals = 0;
    int vReversals = 0;
    int prevDxSign = 0;
    int prevDySign = 0;

    for (int i = 0; i < pts.length; i++) {
      final p = pts[i];
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
      if (i > 0) {
        final prev = pts[i - 1];
        len += (p - prev).distance;
        final dx = p.dx - prev.dx;
        if (dx.abs() > 1.5) {
          final sign = dx > 0 ? 1 : -1;
          if (prevDxSign != 0 && sign != prevDxSign) {
            hReversals++;
          }
          prevDxSign = sign;
        }
        final dy = p.dy - prev.dy;
        if (dy.abs() > 1.5) {
          final sign = dy > 0 ? 1 : -1;
          if (prevDySign != 0 && sign != prevDySign) {
            vReversals++;
          }
          prevDySign = sign;
        }
      }
    }

    final double w = math.max(1.0, maxX - minX);
    final double h = math.max(1.0, maxY - minY);
    final double startEndDist =
        pts.length >= 2 ? (pts.first - pts.last).distance : 0.0;
    final bool closedLoop = pts.length >= 5 &&
        startEndDist <= math.max(w, h) * 0.45 &&
        len >= (w + h) * 1.1;
    final bool downTail = pts.length >= 4 &&
        (pts.last.dy - minY) >= h * 0.72 &&
        len >= (w + h) * 1.2;

    // Upright V tick (`ٚ`) & Inverted V tick (`ٛ`) classification
    bool uprightV = false;
    bool invertedV = false;
    if (pts.length >= 3 &&
        !closedLoop &&
        hReversals <= 1 &&
        vReversals >= 1 &&
        vReversals <= 2 &&
        w >= 9.0 &&
        h >= 6.0 &&
        w <= h * 3.2 &&
        h <= w * 2.8) {
      final double startY = pts.first.dy;
      final double endY = pts.last.dy;
      final double avgEndY = (startY + endY) / 2;
      final double maxEndY = math.max(startY, endY);
      final double minEndY = math.min(startY, endY);
      final int sliceStart = math.max(1, (pts.length * 0.20).floor());
      final int sliceEnd = math.min(pts.length - 1, (pts.length * 0.80).ceil());
      if (sliceEnd > sliceStart) {
        double midMinY = double.infinity;
        double midMaxY = -double.infinity;
        for (int i = sliceStart; i < sliceEnd; i++) {
          if (pts[i].dy < midMinY) midMinY = pts[i].dy;
          if (pts[i].dy > midMaxY) midMaxY = pts[i].dy;
        }
        if ((midMaxY - maxEndY) >= h * 0.35 &&
            (midMaxY - avgEndY) >= h * 0.48) {
          uprightV = true;
        } else if ((minEndY - midMinY) >= h * 0.35 &&
            (avgEndY - midMinY) >= h * 0.48) {
          invertedV = true;
        }
      }
    }

    final bool slantedDash = hReversals == 0 &&
        !uprightV &&
        !invertedV &&
        !closedLoop &&
        w >= 11.0 &&
        w >= h * 1.05 &&
        len <= math.sqrt(w * w + h * h) * 1.55;

    return _StrokeBox(
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      pathLength: len,
      horizontalReversals: hReversals,
      verticalPeaks: vReversals + 1,
      isClosedLoop: closedLoop,
      hasDownTail: downTail,
      isSlantedDash: slantedDash,
      isUprightVTick: uprightV,
      isInvertedVTick: invertedV,
    );
  }
}
