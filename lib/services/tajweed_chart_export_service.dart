import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/config/app_branding.dart';
import '../data/tajweed_chart_data.dart';
import 'export_service.dart';
import 'unified_card_export.dart';

/// Generates crisp, print-grade PNG pages (and multi-page PDF) for the
/// Arabi-Malayalam Tajweed Chart (Noon Sakinah, Meem Sakinah, and Waqf Signs)
/// identically on Website, PWA, and Android APK using bundled local fonts.
class TajweedChartExportService {
  const TajweedChartExportService._();

  static const double _cardWidth = 1080.0;
  static const double _outerPad = 40.0;
  static const double _tableWidth = _cardWidth - (_outerPad * 2);

  static const Color _bgColor = Color(0xFFF3F6F4);
  static const Color _paperColor = Colors.white;
  static const Color _headerEmerald = AppBranding.headerEmerald;
  static const Color _primaryEmerald = AppBranding.primaryEmerald;
  static const Color _softMint = Color(0xFFF1F7F4);
  static const Color _zebraMint = Color(0xFFF8FBFA);
  static const Color _borderColor = Color(0xFFD6E4DC);
  static const Color _inkPrimary = Color(0xFF181C1A);
  static const Color _inkMuted = Color(0xFF4B5E55);

  static const List<String> _uiFallback = [
    'NotoSansMalayalam',
    'NotoSansArabic',
    'Amiri',
    'sans-serif',
  ];

  static Future<List<RenderedExportPage>> renderAllPages({
    required String expLang,
  }) async {
    final pages = <RenderedExportPage>[];
    for (final table in TajweedChartData.ruleTables) {
      pages.add(await _renderRuleTablePage(table: table, expLang: expLang));
    }
    pages.add(await _renderWaqfTablePage(expLang: expLang));
    return pages;
  }

  static Future<bool> exportAndSavePng({required String expLang}) async {
    final pages = await renderAllPages(expLang: expLang);
    return ExportService.savePngPages(
      pages: pages.map((p) => p.bytes).toList(growable: false),
      baseName: 'ibadia_tajweed_chart',
    );
  }

  static Future<bool> exportAndSharePng({
    required String expLang,
    required String title,
  }) async {
    final pages = await renderAllPages(expLang: expLang);
    return ExportService.sharePngPages(
      pages: pages.map((p) => p.bytes).toList(growable: false),
      baseName: 'ibadia_tajweed_chart',
      title: title,
    );
  }

  static Future<bool> exportAndSavePdf({required String expLang}) async {
    final pages = await renderAllPages(expLang: expLang);
    final pdfBytes = await ExportService.buildPdfBytes(
      pagePngs: pages.map((p) => p.bytes).toList(growable: false),
      pageLogicalSizes:
          pages.map((p) => p.logicalSize).toList(growable: false),
    );
    return ExportService.savePdfBytes(
      bytes: pdfBytes,
      baseName: 'ibadia_tajweed_chart',
    );
  }

  static Future<bool> exportAndSharePdf({
    required String expLang,
    required String title,
  }) async {
    final pages = await renderAllPages(expLang: expLang);
    final pdfBytes = await ExportService.buildPdfBytes(
      pagePngs: pages.map((p) => p.bytes).toList(growable: false),
      pageLogicalSizes:
          pages.map((p) => p.logicalSize).toList(growable: false),
    );
    return ExportService.sharePdfBytes(
      bytes: pdfBytes,
      baseName: 'ibadia_tajweed_chart',
      title: title,
    );
  }

  static Future<bool> exportRuleTable({
    required TajweedRuleChartTable table,
    required String expLang,
    required bool asPdf,
    required bool share,
    required String title,
  }) async {
    final page = await _renderRuleTablePage(table: table, expLang: expLang);
    return _dispatchSinglePage(
      page: page,
      baseName: 'ibadia_${table.id}',
      title: title,
      asPdf: asPdf,
      share: share,
    );
  }

  static Future<bool> exportWaqfTable({
    required String expLang,
    required bool asPdf,
    required bool share,
    required String title,
  }) async {
    final page = await _renderWaqfTablePage(expLang: expLang);
    return _dispatchSinglePage(
      page: page,
      baseName: 'ibadia_waqf_signs',
      title: title,
      asPdf: asPdf,
      share: share,
    );
  }

  static Future<bool> _dispatchSinglePage({
    required RenderedExportPage page,
    required String baseName,
    required String title,
    required bool asPdf,
    required bool share,
  }) async {
    if (asPdf) {
      final pdfBytes = await ExportService.buildPdfBytes(
        pagePngs: [page.bytes],
        pageLogicalSizes: [page.logicalSize],
      );
      if (share) {
        return ExportService.sharePdfBytes(
          bytes: pdfBytes,
          baseName: baseName,
          title: title,
        );
      }
      return ExportService.savePdfBytes(
        bytes: pdfBytes,
        baseName: baseName,
      );
    }

    if (share) {
      return ExportService.sharePngPages(
        pages: [page.bytes],
        baseName: baseName,
        title: title,
      );
    }
    return ExportService.savePngPages(
      pages: [page.bytes],
      baseName: baseName,
    );
  }

  static TextPainter _makePainter(
    String text,
    TextStyle style, {
    required double maxWidth,
    TextDirection textDirection = TextDirection.rtl,
    TextAlign textAlign = TextAlign.center,
  }) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textAlign: textAlign,
      textScaler: TextScaler.noScaling,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
  }

  static TextStyle _amiriStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color color = _inkPrimary,
    double height = 1.45,
  }) {
    return TextStyle(
      fontFamily: 'Amiri',
      fontFamilyFallback: const ['NotoSansArabic', 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: TextDecoration.none,
    );
  }

  static TextStyle _arabiMlStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color color = _inkPrimary,
    double height = 1.55,
  }) {
    return TextStyle(
      fontFamily: 'IbadiaArabiMalayalam',
      fontFamilyFallback: const ['Amiri', 'NotoSansArabic', 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: TextDecoration.none,
    );
  }

  static TextStyle _uiStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w600,
    Color color = _inkMuted,
    double height = 1.35,
  }) {
    return TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _uiFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: TextDecoration.none,
    );
  }

  static Future<RenderedExportPage> _renderRuleTablePage({
    required TajweedRuleChartTable table,
    required String expLang,
  }) async {
    // RTL 4-column physical layout from left to right:
    // [Examples] | [Letters] | [Rule] | [#]
    const double colIdxW = 72.0;
    const double colRuleW = (_tableWidth - colIdxW) * 0.375;
    const double colLettersW = (_tableWidth - colIdxW) * 0.285;
    const double colExamplesW = _tableWidth - colIdxW - colRuleW - colLettersW;

    const double cellPadX = 16.0;
    const double cellPadY = 18.0;

    const double bannerArW = _tableWidth - 48.0;
    final bannerArTp = _makePainter(
      table.titleAr,
      _amiriStyle(fontSize: 38, color: Colors.white, height: 1.4),
      maxWidth: bannerArW,
    );
    final bannerArabiMlTp = _makePainter(
      table.titleArabiMl,
      _arabiMlStyle(
        fontSize: 31,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFD1FAE5),
        height: 1.55,
      ),
      maxWidth: bannerArW,
    );
    final bannerSubTp = _makePainter(
      expLang == 'ml' ? table.titleMl : table.titleEn,
      _uiStyle(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        color: Colors.white.withValues(alpha: 0.92),
      ),
      maxWidth: bannerArW,
      textDirection: TextDirection.ltr,
    );
    final double bannerH =
        26 + bannerArTp.height + 6 + bannerArabiMlTp.height + 6 + bannerSubTp.height + 24;

    final hdrIdxTp = _makePainter(
      '#',
      _uiStyle(fontSize: 21, fontWeight: FontWeight.w800, color: _primaryEmerald),
      maxWidth: colIdxW - 16,
      textDirection: TextDirection.ltr,
    );
    final hdrRuleTp = _makePainter(
      TajweedChartData.ruleColArabiMl,
      _arabiMlStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: _primaryEmerald,
      ),
      maxWidth: colRuleW - cellPadX * 2,
    );
    final hdrLettersTp = _makePainter(
      TajweedChartData.lettersColArabiMl,
      _arabiMlStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: _primaryEmerald,
      ),
      maxWidth: colLettersW - cellPadX * 2,
    );
    final hdrExamplesTp = _makePainter(
      TajweedChartData.examplesColArabiMl,
      _arabiMlStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: _primaryEmerald,
      ),
      maxWidth: colExamplesW - cellPadX * 2,
    );
    final double headerRowH = math.max(
          math.max(hdrIdxTp.height, hdrRuleTp.height),
          math.max(hdrLettersTp.height, hdrExamplesTp.height),
        ) +
        28.0;

    final preparedRows = <_PreparedRuleRow>[];
    double rowsTotalH = 0;

    for (final row in table.rows) {
      final idxTp = _makePainter(
        ApiConfig.toArabicNumber(row.index),
        _amiriStyle(fontSize: 28, color: _primaryEmerald),
        maxWidth: colIdxW - 16,
      );
      final ruleArTp = _makePainter(
        row.ruleAr,
        _amiriStyle(fontSize: 29, color: _primaryEmerald, height: 1.35),
        maxWidth: colRuleW - cellPadX * 2,
      );
      final ruleArabiMlTp = _makePainter(
        row.ruleArabiMl,
        _arabiMlStyle(fontSize: 26, color: _inkPrimary, height: 1.5),
        maxWidth: colRuleW - cellPadX * 2,
      );
      final ruleSubTp = _makePainter(
        expLang == 'ml' ? row.ruleMl : row.ruleEn,
        _uiStyle(fontSize: 18, color: _inkMuted, height: 1.3),
        maxWidth: colRuleW - cellPadX * 2,
        textDirection: TextDirection.ltr,
      );
      final double ruleColH =
          ruleArTp.height + 4 + ruleArabiMlTp.height + 6 + ruleSubTp.height;

      final lettersTp = _makePainter(
        row.letters,
        _amiriStyle(fontSize: 28, color: _inkPrimary, height: 1.55),
        maxWidth: colLettersW - cellPadX * 2,
      );
      final lettersNoteArabiMlTp = row.lettersNoteArabiMl == null
          ? null
          : _makePainter(
              row.lettersNoteArabiMl!,
              _arabiMlStyle(fontSize: 22, color: _inkMuted, height: 1.45),
              maxWidth: colLettersW - cellPadX * 2,
            );
      final lettersNoteSubTp = row.lettersNoteMl == null
          ? null
          : _makePainter(
              row.lettersNoteMl!,
              _uiStyle(fontSize: 16.5, color: _inkMuted, height: 1.25),
              maxWidth: colLettersW - cellPadX * 2,
              textDirection: TextDirection.ltr,
            );
      double lettersColH = lettersTp.height;
      if (lettersNoteArabiMlTp != null) {
        lettersColH += 6 + lettersNoteArabiMlTp.height;
      }
      if (lettersNoteSubTp != null) {
        lettersColH += 4 + lettersNoteSubTp.height;
      }

      final exampleTps = <TextPainter>[];
      double examplesColH = 0;
      for (int i = 0; i < row.examples.length; i++) {
        if (i > 0) examplesColH += 10;
        final tp = _makePainter(
          row.examples[i],
          _amiriStyle(fontSize: 28, color: _primaryEmerald, height: 1.5),
          maxWidth: colExamplesW - cellPadX * 2,
        );
        exampleTps.add(tp);
        examplesColH += tp.height;
      }

      final double rowH =
          math.max(
                math.max(idxTp.height, ruleColH),
                math.max(lettersColH, examplesColH),
              ) +
              cellPadY * 2;
      rowsTotalH += rowH;
      preparedRows.add(
        _PreparedRuleRow(
          rowH: rowH,
          idxTp: idxTp,
          ruleArTp: ruleArTp,
          ruleArabiMlTp: ruleArabiMlTp,
          ruleSubTp: ruleSubTp,
          ruleColH: ruleColH,
          lettersTp: lettersTp,
          lettersNoteArabiMlTp: lettersNoteArabiMlTp,
          lettersNoteSubTp: lettersNoteSubTp,
          lettersColH: lettersColH,
          exampleTps: exampleTps,
          examplesColH: examplesColH,
        ),
      );
    }

    const double footerH = 66.0;
    final double cardContentH = bannerH + headerRowH + rowsTotalH;
    final double totalHeight = _outerPad + cardContentH + footerH + 20.0;
    final double scale = UnifiedCardExport.computeScale(_cardWidth, totalHeight);
    final int pxW = (_cardWidth * scale).round();
    final int pxH = (totalHeight * scale).round();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale, scale);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, _cardWidth, totalHeight),
      Paint()..color = _bgColor,
    );

    final tableRect = Rect.fromLTWH(_outerPad, _outerPad, _tableWidth, cardContentH);
    final tableRRect = RRect.fromRectAndRadius(tableRect, const Radius.circular(24));
    canvas.save();
    canvas.clipRRect(tableRRect);

    // Card surface
    canvas.drawRect(tableRect, Paint()..color = _paperColor);

    // Banner
    double y = _outerPad;
    canvas.drawRect(
      Rect.fromLTWH(_outerPad, y, _tableWidth, bannerH),
      Paint()..color = _headerEmerald,
    );
    double by = y + 26;
    bannerArTp.paint(canvas, Offset(_outerPad + 24, by));
    by += bannerArTp.height + 6;
    bannerArabiMlTp.paint(canvas, Offset(_outerPad + 24, by));
    by += bannerArabiMlTp.height + 6;
    bannerSubTp.paint(canvas, Offset(_outerPad + 24, by));
    y += bannerH;

    // Header row
    canvas.drawRect(
      Rect.fromLTWH(_outerPad, y, _tableWidth, headerRowH),
      Paint()..color = _softMint,
    );
    const double xExamples = _outerPad;
    const double xLetters = xExamples + colExamplesW;
    const double xRule = xLetters + colLettersW;
    const double xIdx = xRule + colRuleW;

    hdrExamplesTp.paint(
      canvas,
      Offset(xExamples + cellPadX, y + (headerRowH - hdrExamplesTp.height) / 2),
    );
    hdrLettersTp.paint(
      canvas,
      Offset(xLetters + cellPadX, y + (headerRowH - hdrLettersTp.height) / 2),
    );
    hdrRuleTp.paint(
      canvas,
      Offset(xRule + cellPadX, y + (headerRowH - hdrRuleTp.height) / 2),
    );
    hdrIdxTp.paint(
      canvas,
      Offset(xIdx + 8, y + (headerRowH - hdrIdxTp.height) / 2),
    );
    y += headerRowH;

    final gridPaint = Paint()
      ..color = _borderColor
      ..strokeWidth = 1.4;

    canvas.drawLine(
      Offset(_outerPad, y),
      Offset(_outerPad + _tableWidth, y),
      gridPaint,
    );

    // Rows
    for (int i = 0; i < preparedRows.length; i++) {
      final r = preparedRows[i];
      if (i.isOdd) {
        canvas.drawRect(
          Rect.fromLTWH(_outerPad, y, _tableWidth, r.rowH),
          Paint()..color = _zebraMint,
        );
      }

      // Index
      r.idxTp.paint(canvas, Offset(xIdx + 8, y + (r.rowH - r.idxTp.height) / 2));

      // Rule
      double ry = y + (r.rowH - r.ruleColH) / 2;
      r.ruleArTp.paint(canvas, Offset(xRule + cellPadX, ry));
      ry += r.ruleArTp.height + 4;
      r.ruleArabiMlTp.paint(canvas, Offset(xRule + cellPadX, ry));
      ry += r.ruleArabiMlTp.height + 6;
      r.ruleSubTp.paint(canvas, Offset(xRule + cellPadX, ry));

      // Letters
      double ly = y + (r.rowH - r.lettersColH) / 2;
      r.lettersTp.paint(canvas, Offset(xLetters + cellPadX, ly));
      ly += r.lettersTp.height;
      if (r.lettersNoteArabiMlTp != null) {
        ly += 6;
        r.lettersNoteArabiMlTp!.paint(canvas, Offset(xLetters + cellPadX, ly));
        ly += r.lettersNoteArabiMlTp!.height;
      }
      if (r.lettersNoteSubTp != null) {
        ly += 4;
        r.lettersNoteSubTp!.paint(canvas, Offset(xLetters + cellPadX, ly));
      }

      // Examples
      double ey = y + (r.rowH - r.examplesColH) / 2;
      for (int j = 0; j < r.exampleTps.length; j++) {
        if (j > 0) ey += 10;
        r.exampleTps[j].paint(canvas, Offset(xExamples + cellPadX, ey));
        ey += r.exampleTps[j].height;
      }

      y += r.rowH;
      if (i < preparedRows.length - 1) {
        canvas.drawLine(
          Offset(_outerPad, y),
          Offset(_outerPad + _tableWidth, y),
          gridPaint,
        );
      }
    }

    // Vertical column dividers across header + rows
    final double gridTopY = _outerPad + bannerH;
    final double gridBottomY = _outerPad + cardContentH;
    for (final xLine in [xLetters, xRule, xIdx]) {
      canvas.drawLine(
        Offset(xLine, gridTopY),
        Offset(xLine, gridBottomY),
        gridPaint,
      );
    }

    canvas.restore();

    // Outer table border
    canvas.drawRRect(
      tableRRect,
      Paint()
        ..color = _borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Subtle branded footer
    _drawFooter(canvas, totalHeight - 46.0);

    // Dispose painters
    bannerArTp.dispose();
    bannerArabiMlTp.dispose();
    bannerSubTp.dispose();
    hdrIdxTp.dispose();
    hdrRuleTp.dispose();
    hdrLettersTp.dispose();
    hdrExamplesTp.dispose();
    for (final r in preparedRows) {
      r.dispose();
    }

    return _finalizeImage(recorder, pxW, pxH, _cardWidth, totalHeight);
  }

  static Future<RenderedExportPage> _renderWaqfTablePage({
    required String expLang,
  }) async {
    // RTL 3-column physical layout from left to right:
    // [Meaning] | [Sign Name] | [Symbol]
    const double colSignW = 112.0;
    const double colNameW = (_tableWidth - colSignW) * 0.39;
    const double colMeaningW = _tableWidth - colSignW - colNameW;
    const double cellPadX = 18.0;
    const double cellPadY = 16.0;

    const double bannerW = _tableWidth - 48.0;
    final bannerArTp = _makePainter(
      TajweedChartData.waqfTitleAr,
      _amiriStyle(fontSize: 38, color: Colors.white, height: 1.4),
      maxWidth: bannerW,
    );
    final bannerArabiMlTp = _makePainter(
      TajweedChartData.waqfTitleArabiMl,
      _arabiMlStyle(
        fontSize: 31,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFD1FAE5),
        height: 1.55,
      ),
      maxWidth: bannerW,
    );
    final bannerSubTp = _makePainter(
      expLang == 'ml'
          ? TajweedChartData.waqfTitleMl
          : TajweedChartData.waqfTitleEn,
      _uiStyle(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        color: Colors.white.withValues(alpha: 0.92),
      ),
      maxWidth: bannerW,
      textDirection: TextDirection.ltr,
    );
    final double bannerH =
        26 + bannerArTp.height + 6 + bannerArabiMlTp.height + 6 + bannerSubTp.height + 24;

    final hdrDotTp = _makePainter(
      '•',
      _uiStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _primaryEmerald),
      maxWidth: colSignW - 16,
      textDirection: TextDirection.ltr,
    );
    final hdrSignTp = _makePainter(
      TajweedChartData.waqfSignColArabiMl,
      _arabiMlStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: _primaryEmerald,
      ),
      maxWidth: colNameW - cellPadX * 2,
    );
    final hdrMeaningTp = _makePainter(
      TajweedChartData.waqfMeaningColArabiMl,
      _arabiMlStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: _primaryEmerald,
      ),
      maxWidth: colMeaningW - cellPadX * 2,
    );
    final double headerRowH = math.max(
          hdrDotTp.height,
          math.max(hdrSignTp.height, hdrMeaningTp.height),
        ) +
        28.0;

    final preparedRows = <_PreparedWaqfRow>[];
    double rowsTotalH = 0;

    for (final row in TajweedChartData.waqfRows) {
      final signTp = _makePainter(
        row.sign,
        _amiriStyle(fontSize: 32, color: _primaryEmerald, height: 1.3),
        maxWidth: colSignW - 16,
      );
      final nameTp = _makePainter(
        row.nameAr,
        _amiriStyle(fontSize: 27, color: _inkPrimary, height: 1.45),
        maxWidth: colNameW - cellPadX * 2,
      );
      final meaningArabiMlTp = _makePainter(
        row.meaningArabiMl,
        _arabiMlStyle(fontSize: 26, color: _inkPrimary, height: 1.5),
        maxWidth: colMeaningW - cellPadX * 2,
      );
      final meaningSubTp = _makePainter(
        expLang == 'ml' ? row.meaningMl : row.meaningEn,
        _uiStyle(fontSize: 18, color: _inkMuted, height: 1.3),
        maxWidth: colMeaningW - cellPadX * 2,
        textDirection: TextDirection.ltr,
      );
      final double meaningColH =
          meaningArabiMlTp.height + 4 + meaningSubTp.height;
      final double rowH = math.max(
            signTp.height,
            math.max(nameTp.height, meaningColH),
          ) +
          cellPadY * 2;
      rowsTotalH += rowH;
      preparedRows.add(
        _PreparedWaqfRow(
          rowH: rowH,
          signTp: signTp,
          nameTp: nameTp,
          meaningArabiMlTp: meaningArabiMlTp,
          meaningSubTp: meaningSubTp,
          meaningColH: meaningColH,
        ),
      );
    }

    const double footerH = 66.0;
    final double cardContentH = bannerH + headerRowH + rowsTotalH;
    final double totalHeight = _outerPad + cardContentH + footerH + 20.0;
    final double scale = UnifiedCardExport.computeScale(_cardWidth, totalHeight);
    final int pxW = (_cardWidth * scale).round();
    final int pxH = (totalHeight * scale).round();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale, scale);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, _cardWidth, totalHeight),
      Paint()..color = _bgColor,
    );

    final tableRect = Rect.fromLTWH(_outerPad, _outerPad, _tableWidth, cardContentH);
    final tableRRect = RRect.fromRectAndRadius(tableRect, const Radius.circular(24));
    canvas.save();
    canvas.clipRRect(tableRRect);

    canvas.drawRect(tableRect, Paint()..color = _paperColor);

    double y = _outerPad;
    canvas.drawRect(
      Rect.fromLTWH(_outerPad, y, _tableWidth, bannerH),
      Paint()..color = _headerEmerald,
    );
    double by = y + 26;
    bannerArTp.paint(canvas, Offset(_outerPad + 24, by));
    by += bannerArTp.height + 6;
    bannerArabiMlTp.paint(canvas, Offset(_outerPad + 24, by));
    by += bannerArabiMlTp.height + 6;
    bannerSubTp.paint(canvas, Offset(_outerPad + 24, by));
    y += bannerH;

    canvas.drawRect(
      Rect.fromLTWH(_outerPad, y, _tableWidth, headerRowH),
      Paint()..color = _softMint,
    );
    const double xMeaning = _outerPad;
    const double xName = xMeaning + colMeaningW;
    const double xSign = xName + colNameW;

    hdrMeaningTp.paint(
      canvas,
      Offset(xMeaning + cellPadX, y + (headerRowH - hdrMeaningTp.height) / 2),
    );
    hdrSignTp.paint(
      canvas,
      Offset(xName + cellPadX, y + (headerRowH - hdrSignTp.height) / 2),
    );
    hdrDotTp.paint(
      canvas,
      Offset(xSign + 8, y + (headerRowH - hdrDotTp.height) / 2),
    );
    y += headerRowH;

    final gridPaint = Paint()
      ..color = _borderColor
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(_outerPad, y),
      Offset(_outerPad + _tableWidth, y),
      gridPaint,
    );

    for (int i = 0; i < preparedRows.length; i++) {
      final r = preparedRows[i];
      if (i.isOdd) {
        canvas.drawRect(
          Rect.fromLTWH(_outerPad, y, _tableWidth, r.rowH),
          Paint()..color = _zebraMint,
        );
      }

      r.signTp.paint(canvas, Offset(xSign + 8, y + (r.rowH - r.signTp.height) / 2));
      r.nameTp.paint(
        canvas,
        Offset(xName + cellPadX, y + (r.rowH - r.nameTp.height) / 2),
      );
      double my = y + (r.rowH - r.meaningColH) / 2;
      r.meaningArabiMlTp.paint(canvas, Offset(xMeaning + cellPadX, my));
      my += r.meaningArabiMlTp.height + 4;
      r.meaningSubTp.paint(canvas, Offset(xMeaning + cellPadX, my));

      y += r.rowH;
      if (i < preparedRows.length - 1) {
        canvas.drawLine(
          Offset(_outerPad, y),
          Offset(_outerPad + _tableWidth, y),
          gridPaint,
        );
      }
    }

    final double gridTopY = _outerPad + bannerH;
    final double gridBottomY = _outerPad + cardContentH;
    for (final xLine in [xName, xSign]) {
      canvas.drawLine(
        Offset(xLine, gridTopY),
        Offset(xLine, gridBottomY),
        gridPaint,
      );
    }

    canvas.restore();

    canvas.drawRRect(
      tableRRect,
      Paint()
        ..color = _borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    _drawFooter(canvas, totalHeight - 46.0);

    bannerArTp.dispose();
    bannerArabiMlTp.dispose();
    bannerSubTp.dispose();
    hdrDotTp.dispose();
    hdrSignTp.dispose();
    hdrMeaningTp.dispose();
    for (final r in preparedRows) {
      r.dispose();
    }

    return _finalizeImage(recorder, pxW, pxH, _cardWidth, totalHeight);
  }

  static void _drawFooter(Canvas canvas, double centerY) {
    final brandTp = TextPainter(
      text: TextSpan(
        text: 'Ibadia • Thadreebu Thajweedul Quran',
        style: _uiStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: _headerEmerald,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final webTp = TextPainter(
      text: TextSpan(
        text: 'ibadia.app',
        style: _uiStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: _inkMuted,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    brandTp.paint(canvas, Offset(_outerPad + 6, centerY - brandTp.height / 2));
    webTp.paint(
      canvas,
      Offset(_cardWidth - _outerPad - 6 - webTp.width, centerY - webTp.height / 2),
    );
    brandTp.dispose();
    webTp.dispose();
  }

  static Future<RenderedExportPage> _finalizeImage(
    ui.PictureRecorder recorder,
    int pxW,
    int pxH,
    double logicalW,
    double logicalH,
  ) async {
    final picture = recorder.endRecording();
    final image = await picture.toImage(pxW, pxH);
    picture.dispose();
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to encode Tajweed chart PNG');
      }
      return RenderedExportPage(
        bytes: byteData.buffer.asUint8List(),
        logicalSize: Size(logicalW, logicalH),
      );
    } finally {
      image.dispose();
    }
  }
}

class _PreparedRuleRow {
  final double rowH;
  final TextPainter idxTp;
  final TextPainter ruleArTp;
  final TextPainter ruleArabiMlTp;
  final TextPainter ruleSubTp;
  final double ruleColH;
  final TextPainter lettersTp;
  final TextPainter? lettersNoteArabiMlTp;
  final TextPainter? lettersNoteSubTp;
  final double lettersColH;
  final List<TextPainter> exampleTps;
  final double examplesColH;

  const _PreparedRuleRow({
    required this.rowH,
    required this.idxTp,
    required this.ruleArTp,
    required this.ruleArabiMlTp,
    required this.ruleSubTp,
    required this.ruleColH,
    required this.lettersTp,
    required this.lettersNoteArabiMlTp,
    required this.lettersNoteSubTp,
    required this.lettersColH,
    required this.exampleTps,
    required this.examplesColH,
  });

  void dispose() {
    idxTp.dispose();
    ruleArTp.dispose();
    ruleArabiMlTp.dispose();
    ruleSubTp.dispose();
    lettersTp.dispose();
    lettersNoteArabiMlTp?.dispose();
    lettersNoteSubTp?.dispose();
    for (final tp in exampleTps) {
      tp.dispose();
    }
  }
}

class _PreparedWaqfRow {
  final double rowH;
  final TextPainter signTp;
  final TextPainter nameTp;
  final TextPainter meaningArabiMlTp;
  final TextPainter meaningSubTp;
  final double meaningColH;

  const _PreparedWaqfRow({
    required this.rowH,
    required this.signTp,
    required this.nameTp,
    required this.meaningArabiMlTp,
    required this.meaningSubTp,
    required this.meaningColH,
  });

  void dispose() {
    signTp.dispose();
    nameTp.dispose();
    meaningArabiMlTp.dispose();
    meaningSubTp.dispose();
  }
}
