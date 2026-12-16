import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/api_config.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_typography.dart';
import '../core/theme/quran_fonts.dart';
import '../data/tajweed_primer_data.dart';
import '../models/surah_model.dart';
import '../providers/quran_providers.dart';
import '../screens/tajweed_screens.dart';
import '../services/tajweed_engine.dart';
import 'tv_mode_widgets.dart';

export '../services/tajweed_engine.dart';

List<InlineSpan> buildStaticTajweedSpans({
  required String arabicText,
  bool? isTaggedSource,
  required TextStyle baseStyle,
  required bool isDark,
  Color? backgroundColor,
  String? quranFontId,
}) {
  final tokens = TajweedEngine.tokenize(
    arabicText,
    isTaggedSource: isTaggedSource,
  );
  if (tokens.isEmpty) {
    return [
      TextSpan(
        text: QuranFonts.shapeForFont(arabicText, quranFontId),
        style: backgroundColor != null
            ? baseStyle.copyWith(backgroundColor: backgroundColor)
            : baseStyle,
      ),
    ];
  }

  final spans = <InlineSpan>[];
  for (final tok in tokens) {
    final displayText = QuranFonts.shapeForFont(tok.text, quranFontId);
    if (tok.rule == TajweedRule.none) {
      spans.add(
        TextSpan(
          text: displayText,
          style: backgroundColor != null
              ? baseStyle.copyWith(backgroundColor: backgroundColor)
              : baseStyle,
        ),
      );
      continue;
    }

    final meta = TajweedEngine.metaForRule(tok.rule);
    if (meta == null) {
      spans.add(
        TextSpan(
          text: displayText,
          style: backgroundColor != null
              ? baseStyle.copyWith(backgroundColor: backgroundColor)
              : baseStyle,
        ),
      );
      continue;
    }

    spans.add(
      TextSpan(
        text: displayText,
        style: baseStyle.copyWith(
          color: meta.colorFor(isDark),
          backgroundColor: backgroundColor,
        ),
      ),
    );
  }
  return spans;
}

/// Renders mixed Malayalam/English prose alongside Arabic letters, words, and
/// standalone Harakat marks (`ـَ`, `ـِ`, `ـُ`, `ـً`, `ـٍ`, `ـٌ`, `ـْ`, `ـّ`, `ـٰ`).
/// Inline Arabic runs and diacritics are isolated from BiDi scrambling and scaled
/// generously with Amiri so every Harakah remains clearly legible.
class TajweedMixedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double? arabicFontSize;
  final Color? arabicColor;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;

  const TajweedMixedText(
    this.text, {
    super.key,
    required this.style,
    this.arabicFontSize,
    this.arabicColor,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  static final RegExp _arabicRunPattern = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]+(?:[\s·]+[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]+)*',
  );

  static final RegExp _harakatOnlyPattern = RegExp(
    r'^[\u0640\u064B-\u065F\u0670\u06D6-\u06ED\s·/]+$',
  );

  @override
  Widget build(BuildContext context) {
    final matches = _arabicRunPattern.allMatches(text);
    if (matches.isEmpty) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final baseSize = style.fontSize ?? 14.0;
    final defaultArabicSize =
        arabicFontSize ?? AppTypography.opticalArabic(baseSize);
    final harakatSize = (defaultArabicSize / AppTypography.amiriOpticalRatio) *
        AppTypography.amiriHarakatRatio;
    final effectiveArabicColor =
        arabicColor ?? style.color ?? Theme.of(context).colorScheme.onSurface;
    final arabicWeight = style.fontWeight ?? FontWeight.w600;

    final spans = <InlineSpan>[];
    int cursor = 0;
    for (final m in matches) {
      if (m.start > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, m.start),
            style: style,
          ),
        );
      }

      final arToken = text.substring(m.start, m.end);
      final isHarakatOnly = _harakatOnlyPattern.hasMatch(arToken);
      final arStyle = GoogleFonts.amiri(
        fontSize: isHarakatOnly ? harakatSize : defaultArabicSize,
        fontWeight: isHarakatOnly ? FontWeight.w700 : arabicWeight,
        color: effectiveArabicColor,
        height: 1.25,
      );

      if (arToken.length <= 24) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  arToken,
                  textDirection: TextDirection.rtl,
                  style: arStyle,
                ),
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: '\u2067$arToken\u2069',
            style: arStyle,
          ),
        );
      }
      cursor = m.end;
    }

    if (cursor < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(cursor),
          style: style,
        ),
      );
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

mixin TajweedRecognizerPool<T extends StatefulWidget> on State<T> {
  final List<TapGestureRecognizer> _recognizers = [];

  void resetRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  List<InlineSpan> buildTajweedSpans({
    required String arabicText,
    bool? isTaggedSource,
    required TextStyle baseStyle,
    required bool isDark,
    Color? backgroundColor,
    String? quranFontId,
    required void Function(TajweedRuleMeta meta, String sample) onRuleTap,
  }) {
    final tokens = TajweedEngine.tokenize(
      arabicText,
      isTaggedSource: isTaggedSource,
    );
    if (tokens.isEmpty) {
      return [
        TextSpan(
          text: QuranFonts.shapeForFont(arabicText, quranFontId),
          style: backgroundColor != null
              ? baseStyle.copyWith(backgroundColor: backgroundColor)
              : baseStyle,
        ),
      ];
    }

    final spans = <InlineSpan>[];
    for (final tok in tokens) {
      final displayText = QuranFonts.shapeForFont(tok.text, quranFontId);
      if (tok.rule == TajweedRule.none) {
        spans.add(
          TextSpan(
            text: displayText,
            style: backgroundColor != null
                ? baseStyle.copyWith(backgroundColor: backgroundColor)
                : baseStyle,
          ),
        );
        continue;
      }

      final meta = TajweedEngine.metaForRule(tok.rule);
      if (meta == null) {
        spans.add(
          TextSpan(
            text: displayText,
            style: backgroundColor != null
                ? baseStyle.copyWith(backgroundColor: backgroundColor)
                : baseStyle,
          ),
        );
        continue;
      }

      final rec = TapGestureRecognizer()
        ..onTap = () => onRuleTap(meta, tok.text);
      _recognizers.add(rec);

      spans.add(
        TextSpan(
          text: displayText,
          recognizer: rec,
          style: baseStyle.copyWith(
            color: meta.colorFor(isDark),
            backgroundColor: backgroundColor,
          ),
        ),
      );
    }
    return spans;
  }

  @override
  void dispose() {
    resetRecognizers();
    super.dispose();
  }
}

class TajweedAyahRichText extends StatefulWidget {
  final String arabicText;
  final bool? isTaggedSource;
  final String endMarker;
  final TextStyle baseStyle;
  final TextStyle markerStyle;
  final AppStrings strings;
  final Color? backgroundColor;
  final SurahDetail? surahContext;
  final String? quranFontId;

  const TajweedAyahRichText({
    super.key,
    required this.arabicText,
    this.isTaggedSource,
    required this.endMarker,
    required this.baseStyle,
    required this.markerStyle,
    required this.strings,
    this.backgroundColor,
    this.surahContext,
    this.quranFontId,
  });

  @override
  State<TajweedAyahRichText> createState() => _TajweedAyahRichTextState();
}

class _TajweedAyahRichTextState extends State<TajweedAyahRichText>
    with TajweedRecognizerPool<TajweedAyahRichText> {
  @override
  Widget build(BuildContext context) {
    resetRecognizers();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = widget.strings;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text.rich(
        TextSpan(
          style: widget.baseStyle,
          children: [
            ...buildTajweedSpans(
              arabicText: widget.arabicText,
              isTaggedSource: widget.isTaggedSource,
              baseStyle: widget.baseStyle,
              isDark: isDark,
              backgroundColor: widget.backgroundColor,
              quranFontId: widget.quranFontId,
              onRuleTap: (meta, sample) => showTajweedRuleInspectorSheet(
                context,
                meta: meta,
                tappedArabic: sample,
                surahContext: widget.surahContext,
                strings: t,
                onOpenFullGuide: () => showTajweedLegendSheet(
                  context,
                  strings: t,
                ),
              ),
            ),
            TextSpan(
              text: widget.endMarker,
              style: widget.backgroundColor != null
                  ? widget.markerStyle.copyWith(
                      backgroundColor: widget.backgroundColor,
                    )
                  : widget.markerStyle,
            ),
          ],
        ),
        textAlign: TextAlign.right,
      ),
    );
  }
}

/// Compact floating corner badge showing only Tajweed color dots + palette mark.
/// Tapping opens the full Tajweed Rules & Explanations sheet.
class TajweedCornerColorButton extends StatelessWidget {
  final AppStrings strings;

  const TajweedCornerColorButton({
    super.key,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final previewRules = TajweedEngine.legend.take(5).toList();

    return Tooltip(
      message: strings.tajweedGuideTitle,
      child: Material(
        color: (isDark ? const Color(0xFF161F1B) : Colors.white)
            .withValues(alpha: 0.92),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => showTajweedLegendSheet(context, strings: strings),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.palette_outlined, size: 14, color: cs.primary),
                const SizedBox(width: 5),
                for (int i = 0; i < previewRules.length; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Container(
                    width: 7.5,
                    height: 7.5,
                    decoration: BoxDecoration(
                      color: previewRules[i].colorFor(isDark),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TajweedLegendMiniBar extends StatelessWidget {
  final AppStrings strings;
  final ColorScheme cs;
  final Color cardBg;
  final Color cardBorder;
  final SurahDetail? surahContext;

  const TajweedLegendMiniBar({
    super.key,
    required this.strings,
    required this.cs,
    required this.cardBg,
    required this.cardBorder,
    this.surahContext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expLang = strings.explanationLang;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorder),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.palette_outlined, size: 15, color: cs.primary),
            const SizedBox(width: 6),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: TajweedEngine.legend.map((meta) {
                    final color = meta.colorFor(isDark);
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => showTajweedRuleInspectorSheet(
                          context,
                          meta: meta,
                          surahContext: surahContext,
                          strings: strings,
                          onOpenFullGuide: () =>
                              showTajweedLegendSheet(context, strings: strings),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.11),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: color.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                meta.titleFor(expLang).split('(').first.trim(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => showTajweedLegendSheet(context, strings: strings),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  strings.tajweedLegendShort,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showTajweedRuleInspectorSheet(
  BuildContext context, {
  required TajweedRuleMeta meta,
  String? tappedArabic,
  SurahDetail? surahContext,
  required AppStrings strings,
  VoidCallback? onOpenFullGuide,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: false,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _TajweedRuleInspectorSheet(
      meta: meta,
      tappedArabic: tappedArabic,
      surahContext: surahContext,
      strings: strings,
      onOpenFullGuide: onOpenFullGuide,
      onCloseSheet: () => Navigator.of(ctx).pop(),
    ),
  );
}

class _TajweedRuleInspectorSheet extends ConsumerStatefulWidget {
  final TajweedRuleMeta meta;
  final String? tappedArabic;
  final SurahDetail? surahContext;
  final AppStrings strings;
  final VoidCallback? onOpenFullGuide;
  final VoidCallback onCloseSheet;

  const _TajweedRuleInspectorSheet({
    required this.meta,
    this.tappedArabic,
    this.surahContext,
    required this.strings,
    this.onOpenFullGuide,
    required this.onCloseSheet,
  });

  @override
  ConsumerState<_TajweedRuleInspectorSheet> createState() =>
      _TajweedRuleInspectorSheetState();
}

class _TajweedRuleInspectorSheetState
    extends ConsumerState<_TajweedRuleInspectorSheet> {
  static const double _collapsedSize = 0.48;
  static const double _expandedSize = 0.94;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  bool _isExpanded = false;

  late final List<AyahItem> _surahMatches;
  late final List<TajweedReferenceAyah> _curatedExamples;

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_onSheetMetricsChanged);

    final surah = widget.surahContext;
    if (surah != null) {
      _surahMatches = surah.ayahs
          .where(
            (a) => TajweedEngine.containsRule(
              a.tajweedSourceText,
              widget.meta.rule,
              isTaggedSource: a.tajweedTaggedText != null,
            ),
          )
          .toList();
    } else {
      _surahMatches = const [];
    }

    final matchedNums = _surahMatches.map((a) => a.numberInSurah).toSet();
    _curatedExamples = TajweedEngine.curatedExamplesFor(widget.meta.rule)
        .where(
          (ex) =>
              surah == null ||
              ex.surahNumber != surah.summary.number ||
              !matchedNums.contains(ex.ayahNumber),
        )
        .toList();
  }

  void _onSheetMetricsChanged() {
    if (!_sheetController.isAttached) return;
    final expandedNow = _sheetController.size >= 0.72;
    if (expandedNow != _isExpanded && mounted) {
      setState(() => _isExpanded = expandedNow);
    }
  }

  void _toggleExpand() {
    if (!_sheetController.isAttached) return;
    final target = _isExpanded ? _collapsedSize : _expandedSize;
    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _sheetController.removeListener(_onSheetMetricsChanged);
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final double scale = AppTypography.unifiedScale(settings);
    final meta = widget.meta;
    final t = widget.strings;
    final color = meta.colorFor(isDark);
    final cleanTapped =
        (widget.tappedArabic ?? '').replaceAll('\u200D', '').trim();
    final surah = widget.surahContext;
    final surahDisplayName = surah == null
        ? ''
        : (t.lang == 'ar'
            ? surah.summary.nameArabic
            : surah.summary.englishName);

    final double sheetTitlePx = AppTypography.scaled(17.0, scale);
    final double sheetBodyPx = AppTypography.scaled(14.0, scale);
    final double sheetMetaPx = AppTypography.scaled(12.0, scale);

    final arabicRefStyle = GoogleFonts.amiri(
      fontSize: AppTypography.opticalArabic(sheetBodyPx),
      height: 1.85,
      color: cs.onSurface,
    );
    final arabicMarkerStyle = GoogleFonts.amiri(
      fontSize: AppTypography.opticalArabic(sheetMetaPx),
      height: 1.85,
      fontWeight: FontWeight.w700,
      color: cs.primary,
    );

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Directionality(
      textDirection: t.textDirection,
      child: NoTextScaling(
        child: DraggableScrollableSheet(
          controller: _sheetController,
          expand: false,
          initialChildSize: _collapsedSize,
          minChildSize: 0.34,
          maxChildSize: _expandedSize,
          snap: true,
          snapSizes: const [_collapsedSize, _expandedSize],
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: EdgeInsets.fromLTRB(18, 10, 18, 28 + bottomInset),
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        meta.titleFor(t.explanationLang),
                        style: TextStyle(
                          fontSize: sheetTitlePx,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                if (cleanTapped.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: color.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        cleanTapped,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.opticalArabic(sheetTitlePx),
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            meta.sampleAr,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.amiri(
                              fontSize: AppTypography.opticalArabic(sheetTitlePx),
                              fontWeight: FontWeight.w700,
                              color: color,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t.tajweedExamplesLabel,
                        style: TextStyle(
                          fontSize: sheetMetaPx,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TajweedMixedText(
                        meta.descriptionFor(t.explanationLang),
                        style: TextStyle(
                          fontSize: sheetBodyPx,
                          height: 1.55,
                          color: cs.onSurface,
                        ),
                        arabicColor: color,
                      ),
                    ],
                  ),
                ),
                if (widget.onOpenFullGuide != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      widget.onCloseSheet();
                      widget.onOpenFullGuide!();
                    },
                    icon: const Icon(Icons.palette_outlined, size: 18),
                    label: Text(
                      t.tajweedFullGuideBtn,
                      style: TextStyle(fontSize: AppTypography.scaled(13.5, scale)),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _toggleExpand,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: color.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.keyboard_arrow_up_rounded,
                          size: 20,
                          color: color,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.tajweedPullUpHint,
                            style: TextStyle(
                              fontSize: AppTypography.scaled(12.5, scale),
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.menu_book_rounded,
                          size: 16,
                          color: color.withValues(alpha: 0.85),
                        ),
                      ],
                    ),
                  ),
                ),
                if (surah != null) ...[
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  _ReferenceSectionHeader(
                    icon: Icons.auto_stories_rounded,
                    title: t.tajweedCurrentSurahMatchesTitle(
                      surahDisplayName,
                      _surahMatches.length,
                    ),
                    accent: color,
                    fontSize: AppTypography.scaled(13.5, scale),
                  ),
                  const SizedBox(height: 10),
                  if (_surahMatches.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        t.tajweedNoSurahMatches,
                        style: TextStyle(
                          fontSize: AppTypography.scaled(13.0, scale),
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    for (final ayah in _surahMatches)
                      _ReferenceAyahCard(
                        badgeLabel: '${surah.summary.number}:${ayah.numberInSurah}',
                        surahLabel: surahDisplayName,
                        arabicText: ayah.tajweedSourceText,
                        isTaggedSource: ayah.tajweedTaggedText != null,
                        endMarker: ApiConfig.ayahEndMarker(ayah.numberInSurah),
                        accent: color,
                        isDark: isDark,
                        arabicStyle: arabicRefStyle,
                        markerStyle: arabicMarkerStyle,
                        metaFontSize: sheetMetaPx,
                      ),
                ],
                if (_curatedExamples.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  if (surah == null) ...[
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                  ],
                  _ReferenceSectionHeader(
                    icon: Icons.library_books_rounded,
                    title: t.tajweedMoreQuranExamplesTitle,
                    accent: color,
                    fontSize: AppTypography.scaled(13.5, scale),
                  ),
                  const SizedBox(height: 10),
                  for (final ex in _curatedExamples)
                    _ReferenceAyahCard(
                      badgeLabel: '${ex.surahNumber}:${ex.ayahNumber}',
                      surahLabel: t.lang == 'ar'
                          ? ex.surahNameAr
                          : '${ex.surahNameEn} · ${ex.surahNameAr}',
                      arabicText: ex.taggedText,
                      isTaggedSource: ex.isTaggedSource,
                      endMarker: ApiConfig.ayahEndMarker(ex.ayahNumber),
                      accent: color,
                      isDark: isDark,
                      arabicStyle: arabicRefStyle,
                      markerStyle: arabicMarkerStyle,
                      metaFontSize: sheetMetaPx,
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReferenceSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accent;
  final double fontSize;

  const _ReferenceSectionHeader({
    required this.icon,
    required this.title,
    required this.accent,
    this.fontSize = 13.5,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReferenceAyahCard extends StatelessWidget {
  final String badgeLabel;
  final String surahLabel;
  final String arabicText;
  final bool? isTaggedSource;
  final String endMarker;
  final Color accent;
  final bool isDark;
  final TextStyle arabicStyle;
  final TextStyle markerStyle;
  final double metaFontSize;

  const _ReferenceAyahCard({
    required this.badgeLabel,
    required this.surahLabel,
    required this.arabicText,
    required this.isTaggedSource,
    required this.endMarker,
    required this.accent,
    required this.isDark,
    required this.arabicStyle,
    required this.markerStyle,
    this.metaFontSize = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: metaFontSize * 0.95,
                    fontWeight: FontWeight.w800,
                    color: accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TajweedMixedText(
                  surahLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: metaFontSize,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                  arabicColor: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text.rich(
              TextSpan(
                style: arabicStyle,
                children: [
                  ...buildStaticTajweedSpans(
                    arabicText: arabicText,
                    isTaggedSource: isTaggedSource,
                    baseStyle: arabicStyle,
                    isDark: isDark,
                  ),
                  TextSpan(
                    text: endMarker,
                    style: markerStyle,
                  ),
                ],
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showTajweedLegendSheet(
  BuildContext context, {
  required AppStrings strings,
  int initialTab = 0,
}) async {
  await openTajweedHub(context, strings: strings);
}

class TajweedColorPaletteBody extends ConsumerWidget {
  final AppStrings strings;
  final EdgeInsetsGeometry padding;

  const TajweedColorPaletteBody({
    super.key,
    required this.strings,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 28),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final expLang = strings.explanationLang;
    final settings = ref.watch(settingsProvider);
    final double scale = AppTypography.unifiedScale(settings);
    final double hintPx = AppTypography.scaled(12.8, scale);
    final double titlePx = AppTypography.scaled(14.5, scale);
    final double descPx = AppTypography.scaled(13.0, scale);

    return NoTextScaling(
      child: ListView.separated(
        padding: padding,
        itemCount: TajweedEngine.legend.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, idx) {
          if (idx == 0) {
            return Text(
              strings.tajweedTapHint,
              style: TextStyle(
                fontSize: hintPx,
                color: cs.onSurfaceVariant,
              ),
            );
          }

          final meta = TajweedEngine.legend[idx - 1];
          final color = meta.colorFor(isDark);
          return Material(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => showTajweedRuleInspectorSheet(
                ctx,
                meta: meta,
                strings: strings,
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: color.withValues(alpha: 0.32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          meta.sampleAr,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.opticalArabic(titlePx),
                            fontWeight: FontWeight.w700,
                            color: color,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            meta.titleFor(expLang),
                            style: TextStyle(
                              fontSize: titlePx,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: color.withValues(alpha: 0.75),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    TajweedMixedText(
                      meta.descriptionFor(expLang),
                      style: TextStyle(
                        fontSize: descPx,
                        height: 1.5,
                        color: cs.onSurface,
                      ),
                      arabicColor: color,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Clickable list of Brief Guide chapters; each opens a full dedicated reader page.
class TajweedBriefGuideBody extends ConsumerWidget {
  final AppStrings strings;
  final EdgeInsetsGeometry padding;

  const TajweedBriefGuideBody({
    super.key,
    required this.strings,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 32),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final isSepia = settings.themeMode == 'sepia';
    final expLang = strings.explanationLang;
    const chapters = TajweedPrimerData.chapters;
    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));

    final double scale = AppTypography.unifiedScale(settings);
    final double headerSubPx = AppTypography.scaled(13.0, scale);
    final double titlePx = AppTypography.scaled(14.8, scale);
    final double subPx = AppTypography.scaled(12.2, scale);
    final double circleSize = (40.0 * scale.clamp(0.9, 1.85));

    return NoTextScaling(
      child: ListView.separated(
        padding: padding,
        itemCount: chapters.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, idx) {
          if (idx == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                strings.tajweedBriefGuideSubtitle,
                style: TextStyle(
                  fontSize: headerSubPx,
                  height: 1.45,
                  color: cs.onSurfaceVariant,
                ),
              ),
            );
          }

          final chIndex = idx - 1;
          final chapter = chapters[chIndex];
          final accent = chapter.accentFor(isDark);
          final numText = ApiConfig.toArabicNumber(idx);

          return Material(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(ctx).push(
                MaterialPageRoute<void>(
                  builder: (_) => TajweedBriefGuideChapterScreen(
                    initialIndex: chIndex,
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: circleSize,
                      height: circleSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          numText,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.opticalArabic(titlePx),
                            fontWeight: FontWeight.w700,
                            color: accent,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (chapter.arabicTitle != null &&
                              chapter.arabicTitle!.isNotEmpty) ...[
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                chapter.arabicTitle!,
                                textAlign: TextAlign.right,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.amiri(
                                  fontSize: AppTypography.opticalArabic(titlePx),
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                          ],
                          TajweedMixedText(
                            chapter.badge.forLang(expLang).trim().isNotEmpty
                                ? '${chapter.badge.forLang(expLang)} · ${chapter.title.forLang(expLang)}'
                                : chapter.title.forLang(expLang),
                            style: TextStyle(
                              fontSize: titlePx,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                              height: 1.3,
                            ),
                            arabicColor: accent,
                          ),
                          const SizedBox(height: 3),
                          TajweedMixedText(
                            chapter.subtitle.forLang(expLang),
                            style: TextStyle(
                              fontSize: subPx,
                              color: cs.onSurfaceVariant,
                              height: 1.38,
                            ),
                            arabicColor: accent,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Renders a single Brief Guide chapter cleanly inside its dedicated full page.
class TajweedPrimerChapterContent extends ConsumerWidget {
  final TajweedPrimerChapter chapter;
  final Color cardBg;
  final Color cardBorder;

  const TajweedPrimerChapterContent({
    super.key,
    required this.chapter,
    required this.cardBg,
    required this.cardBorder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final strings = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = strings.explanationLang;
    final accent = chapter.accentFor(isDark);

    final double scale = AppTypography.unifiedScale(settings);
    final double headerTitlePx = AppTypography.scaled(15.8, scale);
    final double headerSubPx = AppTypography.scaled(12.8, scale);

    return NoTextScaling(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (chapter.arabicTitle != null &&
                    chapter.arabicTitle!.isNotEmpty) ...[
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      chapter.arabicTitle!,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.amiri(
                        fontSize: AppTypography.opticalArabic(headerTitlePx),
                        fontWeight: FontWeight.w700,
                        color: accent,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                TajweedMixedText(
                  chapter.badge.forLang(expLang).trim().isNotEmpty
                      ? '${chapter.badge.forLang(expLang)} · ${chapter.title.forLang(expLang)}'
                      : chapter.title.forLang(expLang),
                  style: TextStyle(
                    fontSize: headerTitlePx,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                    height: 1.3,
                  ),
                  arabicColor: accent,
                ),
                const SizedBox(height: 4),
                TajweedMixedText(
                  chapter.subtitle.forLang(expLang),
                  style: TextStyle(
                    fontSize: headerSubPx,
                    color: cs.onSurfaceVariant,
                    height: 1.4,
                  ),
                  arabicColor: accent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < chapter.blocks.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _buildBlock(
              context,
              chapter.blocks[i],
              accent,
              expLang,
              strings,
              isDark,
              cs,
              scale,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBlock(
    BuildContext context,
    TajweedPrimerBlock block,
    Color accent,
    String expLang,
    AppStrings strings,
    bool isDark,
    ColorScheme cs,
    double scale,
  ) {
    if (block is TajweedParagraphBlock) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (block.heading != null) ...[
              TajweedMixedText(
                block.heading!.forLang(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(14.2, scale),
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
                arabicColor: accent,
              ),
              const SizedBox(height: 6),
            ],
            TajweedMixedText(
              block.body.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(13.6, scale),
                height: 1.62,
                color: cs.onSurface,
              ),
              arabicColor: accent,
            ),
          ],
        ),
      );
    }

    if (block is TajweedCalloutBlock) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.32)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, size: 18, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: TajweedMixedText(
                    block.title.forLang(expLang),
                    style: TextStyle(
                      fontSize: AppTypography.scaled(14.0, scale),
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                    arabicColor: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < block.points.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              TajweedMixedText(
                block.points[i].forLang(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(13.2, scale),
                  height: 1.54,
                  color: cs.onSurface,
                ),
                arabicColor: accent,
              ),
            ],
          ],
        ),
      );
    }

    if (block is TajweedRuleGroupBlock) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TajweedMixedText(
              block.title.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(14.4, scale),
                fontWeight: FontWeight.w800,
                color: accent,
              ),
              arabicColor: accent,
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < block.items.length; i++) ...[
              if (i > 0) const SizedBox(height: 9),
              _PrimerRuleItemCard(
                item: block.items[i],
                accent: accent,
                expLang: expLang,
                isDark: isDark,
                scale: scale,
              ),
            ],
          ],
        ),
      );
    }

    if (block is TajweedMakharijTableBlock) {
      final gridLineColor =
          cs.outlineVariant.withValues(alpha: isDark ? 0.72 : 0.85);
      final double leadColW = (72.0 * scale.clamp(0.95, 1.85));
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (block.caption != null) ...[
              TajweedMixedText(
                block.caption!.forLang(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(14.2, scale),
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
                arabicColor: accent,
              ),
              const SizedBox(height: 10),
            ],
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: gridLineColor, width: 1.0),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: accent.withValues(alpha: isDark ? 0.22 : 0.11),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: leadColW,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 9,
                              ),
                              child: Center(
                                child: Text(
                                  expLang == 'ml' ? 'അക്ഷരം' : 'Letter',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: AppTypography.scaled(12.0, scale),
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(width: 1.0, color: gridLineColor),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                              child: Text(
                                expLang == 'ml'
                                    ? 'ഉച്ചാരണസ്ഥാനവും ഉദാഹരണവും'
                                    : 'Articulation Point & Example',
                                style: TextStyle(
                                  fontSize: AppTypography.scaled(12.0, scale),
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (int i = 0; i < block.rows.length; i++)
                    _buildMakharijRow(
                      block.rows[i],
                      i.isOdd,
                      isDark,
                      accent,
                      expLang,
                      gridLineColor,
                      cs,
                      scale,
                      leadColW,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (block is TajweedWaqfTableBlock) {
      final gridLineColor =
          cs.outlineVariant.withValues(alpha: isDark ? 0.72 : 0.85);
      final double leadColW = (72.0 * scale.clamp(0.95, 1.85));
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (block.caption != null) ...[
              TajweedMixedText(
                block.caption!.forLang(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(14.2, scale),
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
                arabicColor: accent,
              ),
              const SizedBox(height: 10),
            ],
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: gridLineColor, width: 1.0),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: accent.withValues(alpha: isDark ? 0.22 : 0.11),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: leadColW,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 9,
                              ),
                              child: Center(
                                child: Text(
                                  expLang == 'ml' ? 'ചിഹ്നം' : 'Sign',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: AppTypography.scaled(12.0, scale),
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(width: 1.0, color: gridLineColor),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                              child: Text(
                                expLang == 'ml'
                                    ? 'പേരും നിർത്തൽ നിയമവും'
                                    : 'Rule & Pause Guidance',
                                style: TextStyle(
                                  fontSize: AppTypography.scaled(12.0, scale),
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (int i = 0; i < block.rows.length; i++)
                    _buildWaqfRow(
                      block.rows[i],
                      i.isOdd,
                      isDark,
                      accent,
                      expLang,
                      gridLineColor,
                      cs,
                      scale,
                      leadColW,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildMakharijRow(
    TajweedMakharijRow row,
    bool striped,
    bool isDark,
    Color accent,
    String expLang,
    Color gridLineColor,
    ColorScheme cs,
    double scale,
    double leadColW,
  ) {
    final double bodyPx = AppTypography.scaled(13.0, scale);
    return Container(
      decoration: BoxDecoration(
        color: striped
            ? cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.24 : 0.22)
            : Colors.transparent,
        border: Border(
          top: BorderSide(color: gridLineColor, width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: leadColW,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  color: accent.withValues(alpha: isDark ? 0.12 : 0.06),
                  alignment: Alignment.center,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        row.letterAr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.opticalArabic(bodyPx),
                          fontWeight: FontWeight.w700,
                          color: accent,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(width: 1.0, color: gridLineColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: TajweedMixedText(
                      row.articulation.forLang(expLang),
                      style: TextStyle(
                        fontSize: bodyPx,
                        height: 1.48,
                        color: cs.onSurface,
                      ),
                      arabicColor: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.09 : 0.045),
              border: Border(
                top: BorderSide(color: gridLineColor, width: 0.8),
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  row.exampleAr,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.amiri(
                    fontSize: AppTypography.opticalArabic(bodyPx),
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                    height: 1.35,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaqfRow(
    TajweedWaqfRow row,
    bool striped,
    bool isDark,
    Color accent,
    String expLang,
    Color gridLineColor,
    ColorScheme cs,
    double scale,
    double leadColW,
  ) {
    final double labelPx = AppTypography.scaled(13.4, scale);
    final double meaningPx = AppTypography.scaled(12.8, scale);
    return Container(
      decoration: BoxDecoration(
        color: striped
            ? cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.24 : 0.22)
            : Colors.transparent,
        border: Border(
          top: BorderSide(color: gridLineColor, width: 1.0),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: leadColW,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              color: accent.withValues(alpha: isDark ? 0.12 : 0.06),
              alignment: Alignment.center,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    row.symbolAr,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      fontSize: AppTypography.opticalArabic(labelPx),
                      fontWeight: FontWeight.w700,
                      color: accent,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
            ),
            Container(width: 1.0, color: gridLineColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TajweedMixedText(
                      row.label.forLang(expLang),
                      style: TextStyle(
                        fontSize: labelPx,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                      arabicColor: accent,
                    ),
                    const SizedBox(height: 3),
                    TajweedMixedText(
                      row.meaning.forLang(expLang),
                      style: TextStyle(
                        fontSize: meaningPx,
                        height: 1.48,
                        color: cs.onSurfaceVariant,
                      ),
                      arabicColor: accent,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimerRuleItemCard extends StatelessWidget {
  final TajweedRulePoint item;
  final Color accent;
  final String expLang;
  final bool isDark;
  final double scale;

  const _PrimerRuleItemCard({
    required this.item,
    required this.accent,
    required this.expLang,
    required this.isDark,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final double labelPx = AppTypography.scaled(13.6, scale);
    final double descPx = AppTypography.scaled(13.1, scale);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (item.badgeAr != null && item.badgeAr!.trim().isNotEmpty) ...[
            Directionality(
              textDirection: TextDirection.rtl,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.18 : 0.11),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.badgeAr!,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.amiri(
                      fontSize: AppTypography.opticalArabic(descPx),
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
          ],
          if (item.label != null) ...[
            TajweedMixedText(
              item.label!.forLang(expLang),
              style: TextStyle(
                fontSize: labelPx,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
              arabicColor: accent,
            ),
            const SizedBox(height: 4),
          ],
          TajweedMixedText(
            item.description.forLang(expLang),
            style: TextStyle(
              fontSize: descPx,
              height: 1.54,
              color: cs.onSurface,
            ),
            arabicColor: accent,
          ),
          if (item.examplesAr.isNotEmpty) ...[
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final ex in item.examplesAr)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Text(
                        ex,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.opticalArabic(descPx),
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
