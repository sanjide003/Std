import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/api_config.dart';
import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_typography.dart';
import '../data/tajweed_chart_data.dart';
import '../data/tajweed_primer_data.dart';
import '../data/ttq_curriculum_data.dart';
import '../providers/quran_providers.dart';
import '../services/tajweed_chart_export_service.dart';
import '../services/ttq_audio_service.dart';
import '../widgets/tajweed_widgets.dart';
import '../widgets/ttq_audio_button.dart';
import '../widgets/tv_mode_widgets.dart';
import '../widgets/web_pwa_widgets.dart';
import 'makharij_atlas_screen.dart';

Future<void> openTajweedHub(
  BuildContext context, {
  AppStrings? strings,
}) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const TajweedHubScreen(),
    ),
  );
}

({Color headerBg, Color canvasBg, Color cardBg, Color cardBorder})
    _tajweedPalette(BuildContext context, String themeMode) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isSepia = themeMode == 'sepia';
  return (
    headerBg: isDark ? AppBranding.darkEmerald : AppBranding.headerEmerald,
    canvasBg: isDark
        ? const Color(0xFF0A0D0C)
        : (isSepia ? const Color(0xFFFBF6E9) : const Color(0xFFF3F6F4)),
    cardBg: isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white),
    cardBorder: isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6)),
  );
}

class TajweedHubScreen extends ConsumerWidget {
  const TajweedHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final pal = _tajweedPalette(context, settings.themeMode);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );
    final expLang = t.explanationLang;
    final double scale = AppTypography.unifiedScale(settings);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        t.tajweedGuideTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Text(
                  t.tajweedGuideTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize:
                        MediaQuery.sizeOf(context).width < 380 ? 16.5 : 19,
                  ),
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: NoTextScaling(
          child: ListView(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
            children: [
              Text(
                t.tajweedHubSubtitle,
                style: TextStyle(
                  fontSize: AppTypography.scaled(13.5, scale),
                  color: cs.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              _TajweedHubListCard(
                arabicIndex: ApiConfig.toArabicNumber(1),
                title: t.tajweedColorPaletteTab,
                subtitle: t.tajweedColorPaletteDesc,
                arabicCalligraphy: 'دَلِيلُ الأَلْوَانِ',
                trailingDots: TajweedEngine.legend
                    .take(5)
                    .map((m) => m.colorFor(isDark))
                    .toList(),
                accent: cs.primary,
                cardBg: pal.cardBg,
                cardBorder: pal.cardBorder,
                scale: scale,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TajweedColorPaletteScreen(),
                  ),
                ),
              ),
              _TajweedHubListCard(
                arabicIndex: ApiConfig.toArabicNumber(2),
                title: t.tajweedBriefGuideTab,
                subtitle: expLang == 'ml'
                    ? 'ആമുഖം · 8 അധ്യായങ്ങൾ · മഖ്‌റജ് & വഖ്ഫ് പട്ടികകൾ'
                    : 'Introduction · 8 Topics · Makharij & Waqf Tables',
                arabicCalligraphy: 'الشَّرْحُ المُوجَزُ',
                accent: const Color(0xFF0277BD),
                cardBg: pal.cardBg,
                cardBorder: pal.cardBorder,
                scale: scale,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TajweedBriefGuideScreen(),
                  ),
                ),
              ),
              _TajweedHubListCard(
                arabicIndex: ApiConfig.toArabicNumber(3),
                title: t.tajweedTtqTitle,
                subtitle: t.tajweedTtqShortSubtitle,
                arabicCalligraphy: 'تَدْرِيبُ تَجْوِيدِ القُرْآنِ',
                accent: const Color(0xFF6A1B9A),
                cardBg: pal.cardBg,
                cardBorder: pal.cardBorder,
                scale: scale,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TtqCourseScreen(),
                  ),
                ),
              ),
              _TajweedHubListCard(
                arabicIndex: ApiConfig.toArabicNumber(4),
                title: t.tajweedChartTab,
                subtitle: t.tajweedChartSubtitle,
                arabicCalligraphy: 'جَدْوَلُ التَّجْوِيدِ وَالْوَقْفِ',
                accent: isDark
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFFB45309),
                cardBg: pal.cardBg,
                cardBorder: pal.cardBorder,
                scale: scale,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TajweedChartScreen(),
                  ),
                ),
              ),
              _TajweedHubListCard(
                arabicIndex: ApiConfig.toArabicNumber(5),
                title: t.tajweedMakharijAtlasTab,
                subtitle: t.tajweedMakharijAtlasSubtitle,
                arabicCalligraphy: 'مَخَارِجُ الْحُرُوفِ وَالمُقَارَنَة',
                accent: isDark
                    ? const Color(0xFF5EEAD4)
                    : const Color(0xFF0F766E),
                cardBg: pal.cardBg,
                cardBorder: pal.cardBorder,
                scale: scale,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MakharijPhotoAtlasScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TajweedChartScreen extends ConsumerWidget {
  const TajweedChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final pal = _tajweedPalette(context, settings.themeMode);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );
    final expLang = t.explanationLang;
    final double scale = AppTypography.unifiedScale(settings);

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        t.tajweedChartTab,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Text(
                  t.tajweedChartTab,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize:
                        MediaQuery.sizeOf(context).width < 380 ? 16.5 : 19,
                  ),
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: NoTextScaling(
          child: _TajweedArabiMalayalamChartBody(
            hPad: hPad,
            scale: scale,
            expLang: expLang,
            pal: pal,
            strings: t,
          ),
        ),
      ),
    );
  }
}

class _TajweedArabiMalayalamChartBody extends StatefulWidget {
  final double hPad;
  final double scale;
  final String expLang;
  final ({Color headerBg, Color canvasBg, Color cardBg, Color cardBorder}) pal;
  final AppStrings strings;

  const _TajweedArabiMalayalamChartBody({
    required this.hPad,
    required this.scale,
    required this.expLang,
    required this.pal,
    required this.strings,
  });

  @override
  State<_TajweedArabiMalayalamChartBody> createState() =>
      _TajweedArabiMalayalamChartBodyState();
}

class _TajweedArabiMalayalamChartBodyState
    extends State<_TajweedArabiMalayalamChartBody> {
  String? _busyKey;

  Future<void> _openFormatPicker({
    required String cardKey,
    required String cardTitle,
    required bool isShare,
    TajweedRuleChartTable? ruleTable,
  }) async {
    if (_busyKey != null) return;
    final t = widget.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppBranding.accentGold : Theme.of(context).colorScheme.primary;

    final String? chosenFormat = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: widget.pal.cardBg,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return Directionality(
          textDirection: t.textDirection,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${isShare ? t.share : t.download} · ${t.chooseFormatSheetTitle}',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    cardTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Material(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(ctx).pop('png'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: widget.pal.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                Icons.image_outlined,
                                color: accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.imagePngOptionTitle,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    t.imagePngOptionSubtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: cs.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Material(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(ctx).pop('pdf'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: widget.pal.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                Icons.picture_as_pdf_outlined,
                                color: accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.pdfDocumentOptionTitle,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    t.pdfDocumentOptionSubtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: cs.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (chosenFormat == null || !mounted) return;
    final bool asPdf = chosenFormat == 'pdf';
    final String actionToken = '$cardKey:${isShare ? 'share' : 'save'}';
    setState(() => _busyKey = actionToken);

    try {
      final bool result;
      if (ruleTable != null) {
        result = await TajweedChartExportService.exportRuleTable(
          table: ruleTable,
          expLang: widget.expLang,
          asPdf: asPdf,
          share: isShare,
          title: cardTitle,
        );
      } else {
        result = await TajweedChartExportService.exportWaqfTable(
          expLang: widget.expLang,
          asPdf: asPdf,
          share: isShare,
          title: cardTitle,
        );
      }

      if (!mounted) return;
      if (!isShare && (!asPdf || result)) {
        showTopForegroundNotice(
          context,
          message: asPdf
              ? t.tajweedSingleChartPdfSaved
              : t.tajweedSingleChartPngSaved,
          textDirection: t.textDirection,
        );
      }
    } catch (_) {
      if (mounted) {
        showTopForegroundNotice(
          context,
          message: t.exportError,
          textDirection: t.textDirection,
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyKey = null);
      }
    }
  }

  Widget _buildCardActionStrip({
    required String cardKey,
    required String cardTitle,
    required Color softBoxBg,
    required Color gridBorderColor,
    required Color accent,
    TajweedRuleChartTable? ruleTable,
  }) {
    final t = widget.strings;
    final bool anyBusy = _busyKey != null;
    final bool saveBusy = _busyKey == '$cardKey:save';
    final bool shareBusy = _busyKey == '$cardKey:share';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: softBoxBg,
        border: Border(
          top: BorderSide(color: gridBorderColor, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: anyBusy
                  ? null
                  : () => _openFormatPicker(
                        cardKey: cardKey,
                        cardTitle: cardTitle,
                        isShare: false,
                        ruleTable: ruleTable,
                      ),
              icon: saveBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(t.download),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: AppBranding.primaryEmerald,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: anyBusy
                  ? null
                  : () => _openFormatPicker(
                        cardKey: cardKey,
                        cardTitle: cardTitle,
                        isShare: true,
                        ruleTable: ruleTable,
                      ),
              icon: shareBusy
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accent,
                      ),
                    )
                  : Icon(Icons.share_rounded, size: 18, color: accent),
              label: Text(t.share),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
                foregroundColor: accent,
                side: BorderSide(color: accent.withValues(alpha: 0.45)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = widget.pal.canvasBg == const Color(0xFFFBF6E9);
    final Color softBoxBg = isDark
        ? const Color(0xFF101915)
        : (isSepia ? const Color(0xFFF4ECDA) : const Color(0xFFF1F7F4));
    final Color zebraBg = isDark
        ? const Color(0xFF17211D)
        : (isSepia ? const Color(0xFFFAF3E3) : const Color(0xFFF8FBFA));
    final Color headStripBg =
        isDark ? const Color(0xFF132A21) : AppBranding.headerEmerald;
    final Color gridBorderColor =
        isDark ? const Color(0xFF2B3D35) : widget.pal.cardBorder;
    final Color actionAccent = isDark ? AppBranding.accentGold : cs.primary;
    final scale = widget.scale;
    final expLang = widget.expLang;
    final waqfCardTitle = expLang == 'ml'
        ? TajweedChartData.waqfTitleMl
        : TajweedChartData.waqfTitleEn;

    return ListView(
      padding: EdgeInsets.fromLTRB(widget.hPad, 16, widget.hPad, 32),
      children: [
        Text(
          widget.strings.tajweedChartSubtitle,
          style: TextStyle(
            fontSize: AppTypography.scaled(13.5, scale),
            color: cs.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        for (final table in TajweedChartData.ruleTables) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: widget.pal.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gridBorderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Dark emerald header banner matching PDF
                Container(
                  color: headStripBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          table.titleAr,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.scaled(21, scale),
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          table.titleArabiMl,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'IbadiaArabiMalayalam',
                            fontSize: AppTypography.scaled(18, scale),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFD1FAE5),
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        expLang == 'ml' ? table.titleMl : table.titleEn,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppTypography.scaled(12.2, scale),
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bordered RTL 4-column grid matching PDF: [# | Rule | Letters | Examples]
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Table(
                    border: TableBorder.all(
                      color: gridBorderColor,
                      width: 1.0,
                    ),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: const {
                      0: FixedColumnWidth(30),
                      1: FlexColumnWidth(1.38),
                      2: FlexColumnWidth(1.05),
                      3: FlexColumnWidth(1.25),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: softBoxBg),
                        children: [
                          _chartHeaderCell(
                            '#',
                            cs.primary,
                            scale,
                            isArabic: false,
                          ),
                          _chartHeaderCell(
                            TajweedChartData.ruleColArabiMl,
                            cs.primary,
                            scale,
                          ),
                          _chartHeaderCell(
                            TajweedChartData.lettersColArabiMl,
                            cs.primary,
                            scale,
                          ),
                          _chartHeaderCell(
                            TajweedChartData.examplesColArabiMl,
                            cs.primary,
                            scale,
                          ),
                        ],
                      ),
                      for (int i = 0; i < table.rows.length; i++)
                        _buildRuleTableRow(
                          row: table.rows[i],
                          striped: i.isOdd,
                          zebraBg: zebraBg,
                          cs: cs,
                          scale: scale,
                          expLang: expLang,
                        ),
                    ],
                  ),
                ),

                _buildCardActionStrip(
                  cardKey: table.id,
                  cardTitle: expLang == 'ml' ? table.titleMl : table.titleEn,
                  softBoxBg: softBoxBg,
                  gridBorderColor: gridBorderColor,
                  accent: actionAccent,
                  ruleTable: table,
                ),
              ],
            ),
          ),
        ],

        // Table 3: Waqf Signs & Meanings (3-column RTL bordered table)
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: widget.pal.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gridBorderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: headStripBg,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        TajweedChartData.waqfTitleAr,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.scaled(21, scale),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        TajweedChartData.waqfTitleArabiMl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'IbadiaArabiMalayalam',
                          fontSize: AppTypography.scaled(18, scale),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD1FAE5),
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      waqfCardTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppTypography.scaled(12.2, scale),
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Table(
                  border: TableBorder.all(
                    color: gridBorderColor,
                    width: 1.0,
                  ),
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  columnWidths: const {
                    0: FixedColumnWidth(52),
                    1: FlexColumnWidth(1.0),
                    2: FlexColumnWidth(1.55),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: softBoxBg),
                      children: [
                        _chartHeaderCell(
                          '•',
                          cs.primary,
                          scale,
                          isArabic: false,
                        ),
                        _chartHeaderCell(
                          TajweedChartData.waqfSignColArabiMl,
                          cs.primary,
                          scale,
                        ),
                        _chartHeaderCell(
                          TajweedChartData.waqfMeaningColArabiMl,
                          cs.primary,
                          scale,
                        ),
                      ],
                    ),
                    for (int i = 0; i < TajweedChartData.waqfRows.length; i++)
                      _buildWaqfTableRow(
                        row: TajweedChartData.waqfRows[i],
                        striped: i.isOdd,
                        zebraBg: zebraBg,
                        cs: cs,
                        scale: scale,
                        expLang: expLang,
                      ),
                  ],
                ),
              ),
              _buildCardActionStrip(
                cardKey: 'waqf_signs',
                cardTitle: waqfCardTitle,
                softBoxBg: softBoxBg,
                gridBorderColor: gridBorderColor,
                accent: actionAccent,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chartHeaderCell(
    String text,
    Color color,
    double scale, {
    bool isArabic = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: isArabic
            ? TextStyle(
                fontFamily: 'IbadiaArabiMalayalam',
                fontSize: AppTypography.scaled(15, scale),
                fontWeight: FontWeight.w700,
                color: color,
              )
            : TextStyle(
                fontSize: AppTypography.scaled(12.5, scale),
                fontWeight: FontWeight.w800,
                color: color,
              ),
      ),
    );
  }

  TableRow _buildRuleTableRow({
    required TajweedRuleChartRow row,
    required bool striped,
    required Color zebraBg,
    required ColorScheme cs,
    required double scale,
    required String expLang,
  }) {
    return TableRow(
      decoration: striped ? BoxDecoration(color: zebraBg) : null,
      children: [
        // Col 0: Arabic numeral index
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Text(
            ApiConfig.toArabicNumber(row.index),
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: AppTypography.scaled(16, scale),
              fontWeight: FontWeight.w700,
              color: cs.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        // Col 1: Rule name + Arabi-Malayalam explanation + concise ml/en
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                row.ruleAr,
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  fontSize: AppTypography.scaled(16.5, scale),
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                row.ruleArabiMl,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'IbadiaArabiMalayalam',
                  fontSize: AppTypography.scaled(15.5, scale),
                  height: 1.5,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                expLang == 'ml' ? row.ruleMl : row.ruleEn,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppTypography.scaled(10.5, scale),
                  height: 1.3,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        // Col 2: Letters
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                row.letters,
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  fontSize: AppTypography.scaled(16.5, scale),
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                  height: 1.55,
                ),
              ),
              if (row.lettersNoteArabiMl != null) ...[
                const SizedBox(height: 3),
                Text(
                  row.lettersNoteArabiMl!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'IbadiaArabiMalayalam',
                    fontSize: AppTypography.scaled(13.5, scale),
                    color: cs.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
              if (row.lettersNoteMl != null) ...[
                const SizedBox(height: 2),
                Text(
                  row.lettersNoteMl!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppTypography.scaled(10, scale),
                    color: cs.onSurfaceVariant,
                    height: 1.25,
                  ),
                ),
              ],
            ],
          ),
        ),
        // Col 3: Examples stacked cleanly
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < row.examples.length; i++) ...[
                if (i > 0) const SizedBox(height: 5),
                Text(
                  row.examples[i],
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(
                    fontSize: AppTypography.scaled(16, scale),
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  TableRow _buildWaqfTableRow({
    required WaqfChartRow row,
    required bool striped,
    required Color zebraBg,
    required ColorScheme cs,
    required double scale,
    required String expLang,
  }) {
    return TableRow(
      decoration: striped ? BoxDecoration(color: zebraBg) : null,
      children: [
        // Col 0: Symbol
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Text(
            row.sign,
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: AppTypography.scaled(19, scale),
              fontWeight: FontWeight.w700,
              color: cs.primary,
              height: 1.3,
            ),
          ),
        ),
        // Col 1: Sign Name (Arabic)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Text(
            row.nameAr,
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: AppTypography.scaled(16, scale),
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              height: 1.45,
            ),
          ),
        ),
        // Col 2: Explanation (Arabi-Malayalam + ml/en)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                row.meaningArabiMl,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'IbadiaArabiMalayalam',
                  fontSize: AppTypography.scaled(16, scale),
                  height: 1.5,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                expLang == 'ml' ? row.meaningMl : row.meaningEn,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppTypography.scaled(10.8, scale),
                  color: cs.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TajweedHubListCard extends StatelessWidget {
  final String arabicIndex;
  final String title;
  final String subtitle;
  final String arabicCalligraphy;
  final List<Color>? trailingDots;
  final Color accent;
  final Color cardBg;
  final Color cardBorder;
  final double scale;
  final VoidCallback onTap;

  const _TajweedHubListCard({
    required this.arabicIndex,
    required this.title,
    required this.subtitle,
    required this.arabicCalligraphy,
    this.trailingDots,
    required this.accent,
    required this.cardBg,
    required this.cardBorder,
    this.scale = 1.0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final double titlePx = AppTypography.scaled(16.0, scale);
    final double subtitlePx = AppTypography.scaled(12.0, scale);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _TajweedStarBadge(
                  numberText: arabicIndex,
                  color: accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          arabicCalligraphy,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.scaled(
                              AppTypography.baselineArabicFontSize,
                              scale,
                            ),
                            fontWeight: FontWeight.w700,
                            color: accent,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: titlePx,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: subtitlePx,
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                      if (trailingDots != null && trailingDots!.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            for (int i = 0; i < trailingDots!.length; i++) ...[
                              if (i > 0) const SizedBox(width: 5),
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: trailingDots![i],
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TajweedColorPaletteScreen extends ConsumerWidget {
  const TajweedColorPaletteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final pal = _tajweedPalette(context, settings.themeMode);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        t.tajweedColorPaletteTab,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Text(
                  t.tajweedColorPaletteTab,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize:
                        MediaQuery.sizeOf(context).width < 380 ? 16.5 : 19,
                  ),
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: TajweedColorPaletteBody(
          strings: t,
          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 32),
        ),
      ),
    );
  }
}

class TajweedBriefGuideScreen extends ConsumerWidget {
  const TajweedBriefGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final pal = _tajweedPalette(context, settings.themeMode);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        t.tajweedBriefGuideTab,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Text(
                  t.tajweedBriefGuideTab,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize:
                        MediaQuery.sizeOf(context).width < 380 ? 16.5 : 19,
                  ),
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: TajweedBriefGuideBody(
          strings: t,
          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 32),
        ),
      ),
    );
  }
}

class TajweedBriefGuideChapterScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const TajweedBriefGuideChapterScreen({
    super.key,
    required this.initialIndex,
  });

  @override
  ConsumerState<TajweedBriefGuideChapterScreen> createState() =>
      _TajweedBriefGuideChapterScreenState();
}

class _TajweedBriefGuideChapterScreenState
    extends ConsumerState<TajweedBriefGuideChapterScreen> {
  late int _currentIndex;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    final maxIdx = TajweedPrimerData.chapters.length - 1;
    _currentIndex = widget.initialIndex.clamp(0, maxIdx < 0 ? 0 : maxIdx);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _stepTo(int nextIndex) {
    final total = TajweedPrimerData.chapters.length;
    if (nextIndex < 0 || nextIndex >= total || nextIndex == _currentIndex) {
      return;
    }
    setState(() => _currentIndex = nextIndex);
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final pal = _tajweedPalette(context, settings.themeMode);
    final expLang = t.explanationLang;
    const chapters = TajweedPrimerData.chapters;
    final chapter = chapters[_currentIndex];
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );
    final bool hasPrev = _currentIndex > 0;
    final bool hasNext = _currentIndex + 1 < chapters.length;
    final String titleText = chapter.title.forLang(expLang);

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        titleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(
                          pager: chapters.length > 1
                              ? TvHeaderPagerControls(
                                  pageLabel:
                                      '${_currentIndex + 1}/${chapters.length}',
                                  onPrevious: hasPrev
                                      ? () => _stepTo(_currentIndex - 1)
                                      : null,
                                  onNext: hasNext
                                      ? () => _stepTo(_currentIndex + 1)
                                      : null,
                                  previousTooltip: t.previousLabel,
                                  nextTooltip: t.nextLabel,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.5,
                      ),
                    ),
                    Text(
                      chapter.arabicTitle != null &&
                              chapter.arabicTitle!.isNotEmpty
                          ? '${chapter.arabicTitle} · ${_currentIndex + 1}/${chapters.length}'
                          : '${_currentIndex + 1}/${chapters.length}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: ListView(
          controller: _scrollCtrl,
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(
                key: ValueKey(chapter.id),
                child: TajweedPrimerChapterContent(
                  chapter: chapter,
                  cardBg: pal.cardBg,
                  cardBorder: pal.cardBorder,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: settings.tvModeEnabled
            ? null
            : Material(
                color: pal.cardBg,
                child: SafeArea(
                  top: false,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: pal.cardBg,
                      border: Border(top: BorderSide(color: pal.cardBorder)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: !hasPrev
                              ? OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.list_rounded, size: 18),
                                  label: Text(
                                    t.previousLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              : OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => _stepTo(_currentIndex - 1),
                                  icon: const Icon(
                                    Icons.chevron_left_rounded,
                                    size: 19,
                                  ),
                                  label: Text(
                                    t.previousLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${_currentIndex + 1}/${chapters.length}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: !hasNext
                              ? FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon:
                                      const Icon(Icons.check_rounded, size: 18),
                                  label: Text(
                                    t.nextLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              : FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => _stepTo(_currentIndex + 1),
                                  icon: const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19,
                                  ),
                                  label: Text(
                                    t.nextLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class TtqCourseScreen extends ConsumerWidget {
  const TtqCourseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pal = _tajweedPalette(context, settings.themeMode);
    final expLang = t.explanationLang;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );

    final double scale = AppTypography.unifiedScale(settings);

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        t.tajweedTtqTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Text(
                  t.tajweedTtqTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize:
                        MediaQuery.sizeOf(context).width < 380 ? 16.5 : 18.5,
                  ),
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: NoTextScaling(
          child: ListView(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
            children: [
              for (final unit in TtqCurriculumData.allUnits)
                _TtqUnitIndexCard(
                  unit: unit,
                  expLang: expLang,
                  isDark: isDark,
                  cardBg: pal.cardBg,
                  cardBorder: pal.cardBorder,
                  scale: scale,
                  onTap: () {
                    if (unit.lessons.length == 1) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TtqLessonScreen(
                            lessonId: unit.lessons.first.id,
                          ),
                        ),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TtqUnitLessonsScreen(unit: unit),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TtqUnitIndexCard extends StatelessWidget {
  final TtqUnit unit;
  final String expLang;
  final bool isDark;
  final Color cardBg;
  final Color cardBorder;
  final double scale;
  final VoidCallback onTap;

  const _TtqUnitIndexCard({
    required this.unit,
    required this.expLang,
    required this.isDark,
    required this.cardBg,
    required this.cardBorder,
    this.scale = 1.0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = unit.accentFor(isDark);
    final double titlePx = AppTypography.scaled(15.5, scale);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _TajweedStarBadge(
                  numberText: ApiConfig.toArabicNumber(unit.unitNumber),
                  color: accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          unit.arabicTitle,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.scaled(
                              AppTypography.baselineArabicFontSize,
                              scale,
                            ),
                            fontWeight: FontWeight.w700,
                            color: accent,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      TajweedMixedText(
                        unit.title.forLang(expLang),
                        style: TextStyle(
                          fontSize: titlePx,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                          height: 1.25,
                        ),
                        arabicColor: accent,
                      ),
                      const SizedBox(height: 2),
                      TajweedMixedText(
                        unit.subtitle.forLang(expLang),
                        style: TextStyle(
                          fontSize: AppTypography.scaled(12.0, scale),
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                        arabicColor: accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TtqUnitLessonsScreen extends ConsumerWidget {
  final TtqUnit unit;

  const TtqUnitLessonsScreen({
    super.key,
    required this.unit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pal = _tajweedPalette(context, settings.themeMode);
    final expLang = t.explanationLang;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );
    final double scale = AppTypography.unifiedScale(settings);
    final accent = unit.accentFor(isDark);
    final unitTitle = unit.title.forLang(expLang);

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        unitTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unitTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      unit.arabicTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: NoTextScaling(
          child: ListView(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TajweedMixedText(
                  unit.subtitle.forLang(expLang),
                  style: TextStyle(
                    fontSize: AppTypography.scaled(13.0, scale),
                    color: cs.onSurfaceVariant,
                    height: 1.45,
                  ),
                  arabicColor: accent,
                ),
              ),
              for (int i = 0; i < unit.lessons.length; i++)
                _TtqLessonIndexCard(
                  lesson: unit.lessons[i],
                  displayNumber: i + 1,
                  expLang: expLang,
                  isDark: isDark,
                  cardBg: pal.cardBg,
                  cardBorder: pal.cardBorder,
                  scale: scale,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          TtqLessonScreen(lessonId: unit.lessons[i].id),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TtqLessonIndexCard extends StatelessWidget {
  final TtqLesson lesson;
  final int? displayNumber;
  final String expLang;
  final bool isDark;
  final Color cardBg;
  final Color cardBorder;
  final double scale;
  final VoidCallback onTap;

  const _TtqLessonIndexCard({
    required this.lesson,
    this.displayNumber,
    required this.expLang,
    required this.isDark,
    required this.cardBg,
    required this.cardBorder,
    this.scale = 1.0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = lesson.accentFor(isDark);
    final double titlePx = AppTypography.scaled(15.0, scale);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _TajweedStarBadge(
                  numberText: ApiConfig.toArabicNumber(
                    displayNumber ?? lesson.lessonNumber,
                  ),
                  color: accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          lesson.arabicTitle,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.scaled(
                              AppTypography.baselineArabicFontSize,
                              scale,
                            ),
                            fontWeight: FontWeight.w700,
                            color: accent,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lesson.title.forLang(expLang),
                        style: TextStyle(
                          fontSize: titlePx,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      TajweedMixedText(
                        lesson.subtitle.forLang(expLang),
                        style: TextStyle(
                          fontSize: AppTypography.scaled(11.8, scale),
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                        arabicColor: accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TtqLessonScreen extends ConsumerStatefulWidget {
  final String lessonId;

  const TtqLessonScreen({
    super.key,
    required this.lessonId,
  });

  @override
  ConsumerState<TtqLessonScreen> createState() => _TtqLessonScreenState();
}

class _TtqLessonScreenState extends ConsumerState<TtqLessonScreen> {
  late final TtqAudioController _audioCtrl;

  @override
  void initState() {
    super.initState();
    _audioCtrl = ref.read(ttqAudioProvider.notifier);
  }

  @override
  void dispose() {
    _audioCtrl.stopOnDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TtqAudioState>(ttqAudioProvider, (prev, next) {
      if (next.errorTick != (prev?.errorTick ?? 0) && next.lastError != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.lastError!)));
      }
    });

    final lessonId = widget.lessonId;
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pal = _tajweedPalette(context, settings.themeMode);
    final expLang = t.explanationLang;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );

    TtqUnit? owningUnit;
    for (final u in TtqCurriculumData.allUnits) {
      if (u.lessons.any((l) => l.id == lessonId)) {
        owningUnit = u;
        break;
      }
    }
    final lessons = owningUnit?.lessons ?? TtqCurriculumData.allLessons;
    final idx = lessons.indexWhere((l) => l.id == lessonId);
    final safeIdx = idx < 0 ? 0 : idx;
    final lesson = lessons[safeIdx];
    final unitPos = safeIdx + 1;
    final prevLesson = safeIdx > 0 ? lessons[safeIdx - 1] : null;
    final nextLesson =
        safeIdx + 1 < lessons.length ? lessons[safeIdx + 1] : null;
    final accent = lesson.accentFor(isDark);

    void openSibling(TtqLesson target) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => TtqLessonScreen(lessonId: target.id),
        ),
      );
    }

    final double scale = AppTypography.unifiedScale(settings);

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: pal.canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: pal.headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        lesson.title.forLang(expLang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(
                          pager: lessons.length > 1
                              ? TvHeaderPagerControls(
                                  pageLabel: '$unitPos/${lessons.length}',
                                  onPrevious: prevLesson == null
                                      ? null
                                      : () => openSibling(prevLesson),
                                  onNext: nextLesson == null
                                      ? null
                                      : () => openSibling(nextLesson),
                                  previousTooltip: t.ttqPreviousLesson,
                                  nextTooltip: t.ttqNextLesson,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title.forLang(expLang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16.5),
                    ),
                    Text(
                      lessons.length > 1
                          ? '${lesson.arabicTitle} · $unitPos/${lessons.length}'
                          : lesson.arabicTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: NoTextScaling(
          child: ListView(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
            children: [
              for (int i = 0; i < lesson.blocks.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                _TtqBlockRenderer(
                  blockKey: '$lessonId-$i',
                  block: lesson.blocks[i],
                  accent: accent,
                  expLang: expLang,
                  reciterId: settings.reciterId,
                  strings: t,
                  isDark: isDark,
                  cardBg: pal.cardBg,
                  cardBorder: pal.cardBorder,
                  scale: scale,
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: settings.tvModeEnabled
            ? null
            : Material(
                color: pal.cardBg,
                child: SafeArea(
                  top: false,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: pal.cardBg,
                      border: Border(top: BorderSide(color: pal.cardBorder)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: prevLesson == null
                              ? OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.list_rounded, size: 18),
                                  label: Text(
                                    t.ttqBackToCourse,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              : OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => openSibling(prevLesson),
                                  icon: const Icon(
                                      Icons.chevron_left_rounded,
                                      size: 19),
                                  label: Text(
                                    t.ttqPreviousLesson,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$unitPos/${lessons.length}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: nextLesson == null
                              ? FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon:
                                      const Icon(Icons.check_rounded, size: 18),
                                  label: Text(
                                    t.ttqBackToCourse,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              : FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () => openSibling(nextLesson),
                                  icon: const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 19),
                                  label: Text(
                                    t.ttqNextLesson,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _TtqBlockRenderer extends ConsumerWidget {
  final String blockKey;
  final TtqBlock block;
  final Color accent;
  final String expLang;
  final String reciterId;
  final AppStrings strings;
  final bool isDark;
  final Color cardBg;
  final Color cardBorder;
  final double scale;

  const _TtqBlockRenderer({
    required this.blockKey,
    required this.block,
    required this.accent,
    required this.expLang,
    required this.reciterId,
    required this.strings,
    required this.isDark,
    required this.cardBg,
    required this.cardBorder,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final b = block;

    if (b is TtqIntroBlock) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TajweedMixedText(
              b.heading.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(15.0, scale),
                fontWeight: FontWeight.w800,
                color: accent,
              ),
              arabicColor: accent,
            ),
            const SizedBox(height: 8),
            TajweedMixedText(
              b.body.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(13.8, scale),
                height: 1.58,
                color: cs.onSurface,
              ),
              arabicColor: accent,
            ),
            if (b.highlightAr != null) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    TtqAudioButton(
                      audioKey: '$blockKey-intro',
                      accent: accent,
                      onPressed: () =>
                          ref.read(ttqAudioProvider.notifier).playArabicText(
                                key: '$blockKey-intro',
                                arabicText: b.highlightAr!,
                              ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        b.highlightAr!,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.scaled(
                            AppTypography.baselineArabicFontSize,
                            scale,
                          ),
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

    if (b is TtqDiagramBlock) {
      return _TtqDiagramCard(
        block: b,
        accent: accent,
        expLang: expLang,
        strings: strings,
        cardBg: cardBg,
        cardBorder: cardBorder,
        scale: scale,
      );
    }

    if (b is TtqLetterGridBlock) {
      return _TtqInteractiveLetterGrid(
        blockKey: blockKey,
        block: b,
        accent: accent,
        expLang: expLang,
        strings: strings,
        isDark: isDark,
        cardBg: cardBg,
        cardBorder: cardBorder,
        scale: scale,
      );
    }

    if (b is TtqComparisonBlock) {
      final gridLineColor =
          cs.outlineVariant.withValues(alpha: isDark ? 0.72 : 0.88);
      final double cellValuePx = AppTypography.scaled(12.6, scale);
      return Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: TajweedMixedText(
                b.title.forLang(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(15.0, scale),
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
                arabicColor: accent,
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: gridLineColor, width: 1.0),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Container(
                            color: accent.withValues(alpha: isDark ? 0.22 : 0.11),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            child: TajweedMixedText(
                              b.leftTitle.forLang(expLang),
                              style: TextStyle(
                                fontSize: AppTypography.scaled(12.4, scale),
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                              arabicColor: accent,
                            ),
                          ),
                        ),
                        Container(width: 1.0, color: gridLineColor),
                        Expanded(
                          child: Container(
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: isDark ? 0.55 : 0.45),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            child: TajweedMixedText(
                              b.rightTitle.forLang(expLang),
                              style: TextStyle(
                                fontSize: AppTypography.scaled(12.4, scale),
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                              arabicColor: cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (int i = 0; i < b.rows.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest
                            .withValues(alpha: isDark ? 0.36 : 0.28),
                        border: Border(
                          top: BorderSide(color: gridLineColor, width: 1.0),
                        ),
                      ),
                      child: TajweedMixedText(
                        b.rows[i].aspect.forLang(expLang),
                        style: TextStyle(
                          fontSize: AppTypography.scaled(12.2, scale),
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                        arabicColor: accent,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: i.isOdd
                            ? cs.surfaceContainerHighest
                                .withValues(alpha: isDark ? 0.14 : 0.12)
                            : Colors.transparent,
                        border: Border(
                          top: BorderSide(color: gridLineColor, width: 0.8),
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: TajweedMixedText(
                                  b.rows[i].leftValue.forLang(expLang),
                                  style: TextStyle(
                                    fontSize: cellValuePx,
                                    height: 1.46,
                                    color: cs.onSurface,
                                  ),
                                  arabicColor: accent,
                                ),
                              ),
                            ),
                            Container(width: 1.0, color: gridLineColor),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: TajweedMixedText(
                                  b.rows[i].rightValue.forLang(expLang),
                                  style: TextStyle(
                                    fontSize: cellValuePx,
                                    height: 1.46,
                                    color: cs.onSurface,
                                  ),
                                  arabicColor: cs.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (b.rows[i].leftAr != null || b.rows[i].rightAr != null)
                      Container(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.09 : 0.045),
                          border: Border(
                            top: BorderSide(color: gridLineColor, width: 0.8),
                          ),
                        ),
                        child: (b.rows[i].leftAr != null &&
                                b.rows[i].rightAr != null)
                            ? IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        child: Directionality(
                                          textDirection: TextDirection.rtl,
                                          child: Text(
                                            b.rows[i].leftAr!,
                                            textAlign: TextAlign.right,
                                            style: GoogleFonts.amiri(
                                              fontSize: AppTypography.scaled(
                                                AppTypography
                                                    .baselineArabicFontSize,
                                                scale,
                                              ),
                                              fontWeight: FontWeight.w700,
                                              color: accent,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 1.0,
                                      color: gridLineColor,
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        child: Directionality(
                                          textDirection: TextDirection.rtl,
                                          child: Text(
                                            b.rows[i].rightAr!,
                                            textAlign: TextAlign.right,
                                            style: GoogleFonts.amiri(
                                              fontSize: AppTypography.scaled(
                                                AppTypography
                                                    .baselineArabicFontSize,
                                                scale,
                                              ),
                                              fontWeight: FontWeight.w700,
                                              color: cs.primary,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Text(
                                    b.rows[i].leftAr ?? b.rows[i].rightAr!,
                                    textAlign: TextAlign.right,
                                    style: GoogleFonts.amiri(
                                      fontSize: AppTypography.scaled(
                                        AppTypography.baselineArabicFontSize,
                                        scale,
                                      ),
                                      fontWeight: FontWeight.w700,
                                      color: b.rows[i].leftAr != null
                                          ? accent
                                          : cs.primary,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (b is TtqRuleListBlock) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TajweedMixedText(
              b.title.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(15.0, scale),
                fontWeight: FontWeight.w800,
                color: accent,
              ),
              arabicColor: accent,
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < b.items.length; i++) ...[
              if (i > 0) Divider(height: 22, color: cardBorder),
              _TtqRuleItemTile(
                itemKey: '$blockKey-rule-$i',
                item: b.items[i],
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

    if (b is TtqPoemBlock) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TajweedMixedText(
                    b.title.forLang(expLang),
                    style: TextStyle(
                      fontSize: AppTypography.scaled(14.0, scale),
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                    arabicColor: accent,
                  ),
                ),
                const SizedBox(width: 8),
                TtqAudioButton(
                  audioKey: '$blockKey-poem',
                  label: strings.ttqListenLabel,
                  accent: accent,
                  onPressed: () =>
                      ref.read(ttqAudioProvider.notifier).playArabicText(
                            key: '$blockKey-poem',
                            arabicText: b.linesAr.join(' '),
                          ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final line in b.linesAr)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  line,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(
                    fontSize: AppTypography.scaled(
                      AppTypography.baselineArabicFontSize,
                      scale,
                    ),
                    fontWeight: FontWeight.w700,
                    height: 1.7,
                    color: cs.onSurface,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            TajweedMixedText(
              b.meaning.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(12.8, scale),
                height: 1.5,
                color: cs.onSurfaceVariant,
              ),
              arabicColor: accent,
            ),
          ],
        ),
      );
    }

    if (b is TtqAyahExamplesBlock) {
      final baseStyle = GoogleFonts.amiri(
        fontSize: AppTypography.scaled(
          AppTypography.baselineArabicFontSize,
          scale,
        ),
        height: 1.9,
        color: cs.onSurface,
      );
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TajweedMixedText(
              b.title.forLang(expLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(15.0, scale),
                fontWeight: FontWeight.w800,
                color: accent,
              ),
              arabicColor: accent,
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < b.examples.length; i++) ...[
              if (i > 0) Divider(height: 22, color: cardBorder),
              Builder(
                builder: (ctx) {
                  final ex = b.examples[i];
                  final ayahRef = parseTtqSurahAyahRef(ex.surahRef.en);
                  final exKey = '$blockKey-ayah-$i';
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          ex.surahRef.forLang(expLang),
                          style: TextStyle(
                            fontSize: AppTypography.scaled(12.2, scale),
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                      TtqAudioButton(
                        audioKey: exKey,
                        label: strings.ttqReciteLabel,
                        accent: accent,
                        onPressed: () {
                          final notifier = ref.read(ttqAudioProvider.notifier);
                          if (ayahRef != null) {
                            notifier.playAyah(
                              key: exKey,
                              reciterId: reciterId,
                              surah: ayahRef.surah,
                              ayah: ayahRef.ayah,
                            );
                          } else {
                            notifier.playArabicText(
                              key: exKey,
                              arabicText: ex.arabicText,
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text.rich(
                  TextSpan(
                    style: baseStyle,
                    children: buildStaticTajweedSpans(
                      arabicText: b.examples[i].arabicText,
                      baseStyle: baseStyle,
                      isDark: isDark,
                    ),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(height: 4),
              TajweedMixedText(
                b.examples[i].ruleNote.forLang(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(12.8, scale),
                  height: 1.48,
                  color: cs.onSurfaceVariant,
                ),
                arabicColor: accent,
              ),
            ],
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _TtqDiagramCard extends StatelessWidget {
  final TtqDiagramBlock block;
  final Color accent;
  final String expLang;
  final AppStrings strings;
  final Color cardBg;
  final Color cardBorder;
  final double scale;

  const _TtqDiagramCard({
    required this.block,
    required this.accent,
    required this.expLang,
    required this.strings,
    required this.cardBg,
    required this.cardBorder,
    this.scale = 1.0,
  });

  void _openZoom(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => _TtqDiagramZoomDialog(
        title: block.title.forLang(expLang),
        assetPath: block.assetPath,
        resetTooltip: strings.ttqResetZoom,
        zoomHint: strings.ttqZoomHint,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TajweedMixedText(
                  block.title.forLang(expLang),
                  style: TextStyle(
                    fontSize: AppTypography.scaled(15.0, scale),
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                  arabicColor: accent,
                ),
              ),
              IconButton(
                tooltip: strings.ttqTapDiagramHint,
                onPressed: () => _openZoom(context),
                icon: Icon(Icons.zoom_in_rounded, color: accent, size: 22),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openZoom(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: Image.asset(
                  block.assetPath,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.ttqTapDiagramHint,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: AppTypography.scaled(11.5, scale),
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          TajweedMixedText(
            block.caption.forLang(expLang),
            style: TextStyle(
              fontSize: AppTypography.scaled(13.4, scale),
              height: 1.52,
              color: cs.onSurface,
            ),
            arabicColor: accent,
          ),
          if (block.labels.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              strings.ttqDiagramLabelsTitle,
              style: TextStyle(
                fontSize: AppTypography.scaled(12.5, scale),
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 6),
            for (final label in block.labels)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        fontSize: AppTypography.scaled(13.0, scale),
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                    Expanded(
                      child: TajweedMixedText(
                        label.forLang(expLang),
                        style: TextStyle(
                          fontSize: AppTypography.scaled(13.0, scale),
                          height: 1.48,
                          color: cs.onSurface,
                        ),
                        arabicColor: accent,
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

class _TtqInteractiveLetterGrid extends ConsumerStatefulWidget {
  final String blockKey;
  final TtqLetterGridBlock block;
  final Color accent;
  final String expLang;
  final AppStrings strings;
  final bool isDark;
  final Color cardBg;
  final Color cardBorder;
  final double scale;

  const _TtqInteractiveLetterGrid({
    required this.blockKey,
    required this.block,
    required this.accent,
    required this.expLang,
    required this.strings,
    required this.isDark,
    required this.cardBg,
    required this.cardBorder,
    this.scale = 1.0,
  });

  @override
  ConsumerState<_TtqInteractiveLetterGrid> createState() =>
      _TtqInteractiveLetterGridState();
}

class _TtqInteractiveLetterGridState
    extends ConsumerState<_TtqInteractiveLetterGrid> {
  int _selectedIndex = 6; // Default highlight on خ (first always-heavy letter)

  Color _toneColor(TtqLetterTone tone, ColorScheme cs) {
    switch (tone) {
      case TtqLetterTone.heavy:
        return widget.isDark
            ? const Color(0xFFFF7A7A)
            : const Color(0xFFC62828);
      case TtqLetterTone.conditional:
        return widget.isDark
            ? const Color(0xFFFFCA62)
            : const Color(0xFFB45309);
      case TtqLetterTone.light:
        return widget.isDark
            ? const Color(0xFF4CD994)
            : const Color(0xFF0B7A43);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final letters = widget.block.letters;
    final safeIndex = _selectedIndex.clamp(0, letters.length - 1);
    final selected = letters[safeIndex];
    final selectedColor = _toneColor(selected.tone, cs);
    final s = widget.scale;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TajweedMixedText(
            widget.block.title.forLang(widget.expLang),
            style: TextStyle(
              fontSize: AppTypography.scaled(15.0, s),
              fontWeight: FontWeight.w800,
              color: widget.accent,
            ),
            arabicColor: widget.accent,
          ),
          const SizedBox(height: 4),
          TajweedMixedText(
            widget.block.subtitle?.forLang(widget.expLang) ??
                widget.strings.ttqTapLetterHint,
            style: TextStyle(
              fontSize: AppTypography.scaled(12.2, s),
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
            arabicColor: widget.accent,
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.rtl,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: letters.length,
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 56.0 * s.clamp(1.0, 1.85),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemBuilder: (ctx, index) {
                final entry = letters[index];
                final isSelected = index == safeIndex;
                final toneColor = _toneColor(entry.tone, cs);
                return Material(
                  color: isSelected
                      ? toneColor.withValues(alpha: widget.isDark ? 0.28 : 0.16)
                      : cs.surfaceContainerHighest.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedIndex = index),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? toneColor
                              : toneColor.withValues(alpha: 0.35),
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            entry.letterAr,
                            style: GoogleFonts.amiri(
                              fontSize: AppTypography.opticalArabic(
                                AppTypography.scaled(18.0, s),
                              ),
                              fontWeight: FontWeight.w700,
                              color: toneColor,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selectedColor.withValues(alpha: widget.isDark ? 0.14 : 0.07),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: selectedColor.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        selected.letterAr,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.opticalArabic(
                            AppTypography.scaled(22.0, s),
                          ),
                          fontWeight: FontWeight.w700,
                          color: selectedColor,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          selected.nameAr,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.scaled(
                              AppTypography.baselineArabicFontSize,
                              s,
                            ),
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                TajweedMixedText(
                  selected.category.forLang(widget.expLang),
                  style: TextStyle(
                    fontSize: AppTypography.scaled(12.8, s),
                    fontWeight: FontWeight.w700,
                    color: selectedColor,
                  ),
                  arabicColor: selectedColor,
                ),
                const SizedBox(height: 8),
                TajweedMixedText(
                  selected.note.forLang(widget.expLang),
                  style: TextStyle(
                    fontSize: AppTypography.scaled(13.2, s),
                    height: 1.5,
                    color: cs.onSurface,
                  ),
                  arabicColor: selectedColor,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TtqAudioButton(
                      audioKey: '${widget.blockKey}-letter-$safeIndex',
                      label: widget.strings.ttqListenLabel,
                      accent: selectedColor,
                      onPressed: () =>
                          ref.read(ttqAudioProvider.notifier).playArabicText(
                                key: '${widget.blockKey}-letter-$safeIndex',
                                arabicText:
                                    '${selected.nameAr}، ${selected.exampleAr}',
                              ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          selected.exampleAr,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: AppTypography.scaled(
                              AppTypography.baselineArabicFontSize,
                              s,
                            ),
                            fontWeight: FontWeight.w700,
                            color: selectedColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TtqRuleItemTile extends ConsumerWidget {
  final String itemKey;
  final TtqRuleItem item;
  final Color accent;
  final String expLang;
  final bool isDark;
  final double scale;

  const _TtqRuleItemTile({
    required this.itemKey,
    required this.item,
    required this.accent,
    required this.expLang,
    required this.isDark,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final titleColor = item.isWarning
        ? (isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828))
        : cs.onSurface;
    final double titlePx = AppTypography.scaled(14.2, scale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.badgeAr != null && item.badgeAr!.trim().isNotEmpty) ...[
          Directionality(
            textDirection: TextDirection.rtl,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                item.badgeAr!,
                textAlign: TextAlign.right,
                style: GoogleFonts.amiri(
                  fontSize: AppTypography.scaled(
                    AppTypography.baselineArabicFontSize,
                    scale,
                  ),
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
        TajweedMixedText(
          item.title.forLang(expLang),
          style: TextStyle(
            fontSize: titlePx,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
          arabicColor: accent,
        ),
        const SizedBox(height: 6),
        TajweedMixedText(
          item.detail.forLang(expLang),
          style: TextStyle(
            fontSize: AppTypography.scaled(13.3, scale),
            height: 1.55,
            color: cs.onSurface,
          ),
          arabicColor: accent,
        ),
        if (item.examplesAr.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TtqAudioButton(
                audioKey: itemKey,
                accent: accent,
                onPressed: () =>
                    ref.read(ttqAudioProvider.notifier).playArabicText(
                          key: itemKey,
                          arabicText: item.examplesAr.join(' ، '),
                        ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Wrap(
                    alignment: WrapAlignment.start,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final ex in item.examplesAr)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: isDark ? 0.14 : 0.07),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            ex,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiri(
                              fontSize: AppTypography.scaled(
                                AppTypography.baselineArabicFontSize,
                                scale,
                              ),
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TajweedStarBadge extends StatelessWidget {
  final String numberText;
  final Color color;

  const _TajweedStarBadge({
    required this.numberText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: CustomPaint(
        painter: _TajweedRubElHizbPainter(color: color),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              numberText,
              style: GoogleFonts.amiri(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TajweedRubElHizbPainter extends CustomPainter {
  final Color color;

  const _TajweedRubElHizbPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final side = size.width * 0.62;
    final half = side / 2;

    final stroke = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final rect = Rect.fromCenter(center: Offset.zero, width: side, height: side);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawRect(rect, stroke);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(rect, stroke);
    canvas.restore();

    canvas.drawCircle(
      center,
      half * 0.88,
      Paint()
        ..color = color.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _TajweedRubElHizbPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _TtqDiagramZoomDialog extends StatefulWidget {
  final String title;
  final String assetPath;
  final String resetTooltip;
  final String zoomHint;

  const _TtqDiagramZoomDialog({
    required this.title,
    required this.assetPath,
    required this.resetTooltip,
    required this.zoomHint,
  });

  @override
  State<_TtqDiagramZoomDialog> createState() => _TtqDiagramZoomDialogState();
}

class _TtqDiagramZoomDialogState extends State<_TtqDiagramZoomDialog>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformCtrl = TransformationController();
  late final AnimationController _animCtrl;
  Animation<Matrix4>? _anim;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_anim != null) {
          _transformCtrl.value = _anim!.value;
        }
      });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _transformCtrl.dispose();
    super.dispose();
  }

  void _animateTo(Matrix4 target) {
    _anim = Matrix4Tween(
      begin: _transformCtrl.value,
      end: target,
    ).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _animCtrl.forward(from: 0);
  }

  void _handleDoubleTap() {
    final currentScale = _transformCtrl.value.getMaxScaleOnAxis();
    if (currentScale > 1.2) {
      _animateTo(Matrix4.identity());
      return;
    }
    final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
    const double zoomScale = 2.8;
    final target = Matrix4.identity()
      ..translateByDouble(
        -pos.dx * (zoomScale - 1),
        -pos.dy * (zoomScale - 1),
        0,
        1,
      )
      ..scaleByDouble(zoomScale, zoomScale, 1, 1);
    _animateTo(target);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black.withValues(alpha: 0.96),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.zoomHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.68),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: widget.resetTooltip,
                    onPressed: () => _animateTo(Matrix4.identity()),
                    icon: const Icon(
                      Icons.restart_alt_rounded,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  return GestureDetector(
                    onDoubleTapDown: (details) => _doubleTapDetails = details,
                    onDoubleTap: _handleDoubleTap,
                    child: InteractiveViewer(
                      transformationController: _transformCtrl,
                      clipBehavior: Clip.none,
                      minScale: 1.0,
                      maxScale: 6.0,
                      boundaryMargin: const EdgeInsets.all(80),
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(
                              widget.assetPath,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
