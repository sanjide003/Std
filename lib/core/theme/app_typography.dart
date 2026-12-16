import 'dart:math' as math;

import '../../services/storage_service.dart';

/// Centralized optical typography calibration and strictly locked proportional
/// font scaling across the entire application.
///
/// Design principles:
/// 1. Core-body visual parity (`Amiri` vs Malayalam/Latin):
///    In `Amiri`, tall ascenders (`ا ل ط ظ ك`) and diacritics occupy extra
///    vertical em-box headroom, making the core glyph body (`ب م س ن ح`)
///    visually shorter than Malayalam (`Noto Sans Malayalam`) at the same
///    nominal `fontSize`. Multiplying the paired Malayalam/body `fontSize` by
///    [amiriOpticalRatio] (`1.18`) aligns Arabic core letter body height 1:1
///    with Malayalam while keeping tall Alif/Lam and Harakat crisp & unclipped.
/// 2. Zero double-scaling:
///    Every explicit-sized screen/widget wraps its typography subtree in
///    `NoTextScaling` and computes sizes via [unifiedScale], so `tvFontScale`
///    and `translationFontSize` scale Arabic and Malayalam in exact lockstep.
/// 3. Unified Arabic Reading Scale (`A-` / `A+` & Settings sliders):
///    Every primary Arabic reading surface (Quran Reader, Adhkar & Duas, Salah
///    Guide / Niyyah / Mayyith, Tajweed verses & examples, Tasbih, and Asmaul
///    Husna) renders at the exact same unified size ([readingArabicPx],
///    [quranLockedRatio] = `1.50`, i.e. `22.5pt : 15pt`), and all sliders /
///    steppers move both values strictly at this locked ratio.
class AppTypography {
  AppTypography._();

  /// Optical multiplier so inline `Amiri` runs inside Malayalam/Latin prose
  /// match visual letter height cleanly.
  static const double amiriOpticalRatio = 1.18;

  /// Slightly higher multiplier for standalone inline Harakat marks
  /// (`ـَ`, `ـِ`, `ـُ`, `ـً`, `ـٍ`, `ـٌ`, `ـْ`, `ـّ`, `ـٰ`) so diacritics stay sharp.
  static const double amiriHarakatRatio = 1.26;

  /// Unified locked Arabic : Translation ratio (`22.5 / 15.0`) shared across
  /// Quran Reader and all other Arabic reading sections.
  static const double quranLockedRatio = 1.50;

  static const double baselineTranslationFontSize = 15.0;
  static const double baselineArabicFontSize =
      baselineTranslationFontSize * quranLockedRatio; // 22.5
  static const double minTranslationFontSize = 12.0;
  static const double maxTranslationFontSize = 40.0;

  static const double minArabicFontSize = 18.0; // 12.0 * 1.50
  static const double maxArabicFontSize = 60.0; // 40.0 * 1.50

  /// 7% multiplicative step per `A-` / `A+` press so growth is strictly
  /// proportional at every zoom level.
  static const double stepMultiplier = 1.07;

  /// Single unified scale factor combining user body font setting and TV scale.
  /// Must be paired with `NoTextScaling` on the widget subtree to avoid double
  /// scaling from root `MediaQuery.textScaler`.
  static double unifiedScale(AppSettings settings) {
    final safeTrans = settings.translationFontSize.clamp(
      minTranslationFontSize,
      maxTranslationFontSize,
    );
    final safeTv = settings.tvFontScale.clamp(0.85, 2.2);
    return ((safeTrans / baselineTranslationFontSize) * safeTv).clamp(0.68, 5.9);
  }

  /// Scaled pixel size for any body/heading/caption text.
  static double bodyPx(AppSettings settings, double basePx) =>
      basePx * unifiedScale(settings);

  /// Scaled pixel size using a precomputed [scale] (linear, zero floor clamps).
  static double scaled(double basePx, double scale) => basePx * scale;

  /// Unified Arabic reading pixel size shared 1:1 across Quran Reader and
  /// all Arabic reading cards (Adhkar, Salah Guide, Tajweed, Tasbih, Asma).
  static double readingArabicPx(AppSettings settings) =>
      scaled(baselineArabicFontSize, unifiedScale(settings));

  /// Calibrated `Amiri` font size for inline Arabic runs inside mixed prose
  /// whose core letter body aligns with [pairedMalayalamPx].
  static double opticalArabic(double pairedMalayalamPx) =>
      pairedMalayalamPx * amiriOpticalRatio;

  /// Calibrated `Amiri` font size for standalone Harakat marks paired with
  /// [pairedMalayalamPx].
  static double opticalHarakat(double pairedMalayalamPx) =>
      pairedMalayalamPx * amiriHarakatRatio;

  static bool canStepDown(AppSettings settings) =>
      settings.translationFontSize > minTranslationFontSize + 0.05;

  static bool canStepUp(AppSettings settings) =>
      settings.translationFontSize < maxTranslationFontSize - 0.05;

  /// Multiplicatively steps both `translationFontSize` and `arabicFontSize`
  /// in exact locked proportion (`1.80x` for Quran Reader, `1.00x` relative
  /// optical growth across all paired Arabic+Malayalam views).
  static AppSettings stepProportional(AppSettings current, int delta) {
    if (delta == 0) return current;
    final double factor = delta > 0
        ? math.pow(stepMultiplier, delta).toDouble()
        : (1.0 / math.pow(stepMultiplier, -delta).toDouble());
    final double nextTrans = (current.translationFontSize * factor).clamp(
      minTranslationFontSize,
      maxTranslationFontSize,
    );
    final double nextArabic = (nextTrans * quranLockedRatio).clamp(
      minArabicFontSize,
      maxArabicFontSize,
    );
    return current.copyWith(
      translationFontSize: nextTrans,
      arabicFontSize: nextArabic,
    );
  }

  /// Updates `translationFontSize` and adjusts `arabicFontSize` strictly at
  /// [quranLockedRatio].
  static AppSettings withLockedTranslationSize(
    AppSettings current,
    double nextTranslationSize,
  ) {
    final double clampedTrans = nextTranslationSize.clamp(
      minTranslationFontSize,
      maxTranslationFontSize,
    );
    final double lockedArabic = (clampedTrans * quranLockedRatio).clamp(
      minArabicFontSize,
      maxArabicFontSize,
    );
    return current.copyWith(
      translationFontSize: clampedTrans,
      arabicFontSize: lockedArabic,
    );
  }

  /// Updates `arabicFontSize` and adjusts `translationFontSize` strictly at
  /// `1 / quranLockedRatio`.
  static AppSettings withLockedArabicSize(
    AppSettings current,
    double nextArabicSize,
  ) {
    final double clampedArabic = nextArabicSize.clamp(
      minArabicFontSize,
      maxArabicFontSize,
    );
    final double lockedTrans = (clampedArabic / quranLockedRatio).clamp(
      minTranslationFontSize,
      maxTranslationFontSize,
    );
    return current.copyWith(
      arabicFontSize: clampedArabic,
      translationFontSize: lockedTrans,
    );
  }
}
