import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared high-resolution card layout, text normalization, and visual frame
/// used across both Arabi-Malayalam Studio and Whiteboard exports.
class UnifiedCardExport {
  static const double logicalWidth = 1080.0;
  static const double sidePad = 72.0;
  static const double topContentPad = 74.0;
  static const double bottomFooterReserve = 96.0;

  /// Normalizes line breaks and whitespace identically for Copy and Share Text
  /// across both Arabi-Malayalam Studio and Whiteboard.
  static String formatText(Iterable<String> rawLines) {
    final lines = rawLines
        .map((line) => line.replaceFirst(RegExp(r'\s+$'), ''))
        .toList();
    while (lines.isNotEmpty && lines.first.trim().isEmpty) {
      lines.removeAt(0);
    }
    while (lines.isNotEmpty && lines.last.trim().isEmpty) {
      lines.removeLast();
    }
    return lines.join('\n').trim();
  }

  /// Computes a crisp HiDPI bitmap scale factor (default 2.5x -> 2700px wide)
  /// safely clamped within GPU texture limits.
  static double computeScale(double width, double height) {
    double scale = 2.5;
    final maxDim = math.max(width, height);
    if (maxDim * scale > 4096.0 && maxDim > 0) {
      scale = (4096.0 / maxDim).clamp(1.0, 2.5);
    }
    return scale;
  }

  /// Draws the unified dot-free paper surface with a deep-emerald outer border
  /// and fine inner inset double border.
  static void drawCardShell(
    Canvas canvas,
    double width,
    double height, {
    bool darkMode = false,
  }) {
    final Color matColor =
        darkMode ? const Color(0xFF090F0D) : const Color(0xFFF3F8F5);
    final Color paperColor =
        darkMode ? const Color(0xFF0F1714) : Colors.white;
    final Color outerBorderColor =
        darkMode ? const Color(0xFF10B981) : const Color(0xFF065F46);
    final Color innerBorderColor = darkMode
        ? const Color(0xFF34D399).withValues(alpha: 0.38)
        : const Color(0xFF10B981).withValues(alpha: 0.45);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = matColor,
    );

    final outerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(28, 28, width - 56, height - 56),
      const Radius.circular(26),
    );
    canvas.drawRRect(outerRRect, Paint()..color = paperColor);
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..color = outerBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    final innerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(38, 38, width - 76, height - 76),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      innerRRect,
      Paint()
        ..color = innerBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  /// Draws the quiet bottom hairline divider and small system branding footer.
  static void drawBottomFooter(
    Canvas canvas,
    double width,
    double height, {
    required String contextLabel,
    bool darkMode = false,
  }) {
    final Color dividerColor = darkMode
        ? const Color(0xFF34D399).withValues(alpha: 0.20)
        : const Color(0xFFD8EBE1);
    final Color brandColor =
        darkMode ? const Color(0xFFA7F3D0) : const Color(0xFF065F46);
    final Color metaColor =
        darkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final double dividerY = height - 86.0;
    canvas.drawLine(
      Offset(sidePad, dividerY),
      Offset(width - sidePad, dividerY),
      Paint()
        ..color = dividerColor
        ..strokeWidth = 1.2,
    );

    final brandPainter = TextPainter(
      text: TextSpan(
        text: 'Ibadia',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: brandColor,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    final metaPainter = TextPainter(
      text: TextSpan(
        text: contextLabel,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: metaColor,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    final double brandY = height - 55.0 - (brandPainter.height / 2);
    final double metaY = height - 55.0 - (metaPainter.height / 2);
    brandPainter.paint(canvas, Offset(sidePad, brandY));
    metaPainter.paint(
      canvas,
      Offset(width - sidePad - metaPainter.width, metaY),
    );
    brandPainter.dispose();
    metaPainter.dispose();
  }
}
