import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_strings.dart';
import '../providers/quran_providers.dart';
import '../services/digital_ink_types.dart';
import '../services/export_service.dart';
import '../services/unified_card_export.dart';
import '../widgets/arabi_malayalam_studio_tab.dart';
import '../widgets/tv_mode_widgets.dart';
import 'whiteboard_screen.dart';

class ArabiMalayalamScreen extends ConsumerStatefulWidget {
  const ArabiMalayalamScreen({super.key});

  @override
  ConsumerState<ArabiMalayalamScreen> createState() =>
      _ArabiMalayalamScreenState();
}

class _ArabiMalayalamScreenState extends ConsumerState<ArabiMalayalamScreen> {
  final TextEditingController _studioCtrl = TextEditingController();

  bool _isExportingPng = false;
  String _currentOutput = '';

  @override
  void dispose() {
    _studioCtrl.dispose();
    super.dispose();
  }

  TextStyle _arabiMalayalamPngStyle(double fontSize, Color color) {
    return TextStyle(
      fontFamily: 'IbadiaArabiMalayalam',
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.82,
      color: color,
      fontFamilyFallback: const [
        'Scheherazade New',
        'Noto Naskh Arabic',
        'Amiri',
        'Noto Sans Arabic',
      ],
    );
  }

  Future<void> _shareText(AppStrings t) async {
    final am = UnifiedCardExport.formatText([_studioCtrl.text]);
    if (am.isEmpty) return;
    await ExportService.shareText(am, subject: t.actionArabiMalayalam);
  }

  void _sendToWhiteboard() {
    final am = UnifiedCardExport.formatText([_studioCtrl.text]);
    if (am.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WhiteboardScreen(
          initialText: am,
          initialLanguage: WhiteboardLanguage.arabiMalayalam,
        ),
      ),
    );
  }

  Future<Uint8List> _renderCardPngBytes() async {
    const double width = UnifiedCardExport.logicalWidth;
    const double padX = UnifiedCardExport.sidePad;
    const double maxW = width - padX * 2;
    final amText = UnifiedCardExport.formatText([_studioCtrl.text]);

    final amPainter = TextPainter(
      text: TextSpan(
        text: amText,
        style: _arabiMalayalamPngStyle(54, const Color(0xFF064E3B)),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    )..layout(maxWidth: maxW);

    final double contentHeight = UnifiedCardExport.topContentPad +
        24 +
        amPainter.height +
        UnifiedCardExport.bottomFooterReserve;
    final double height = contentHeight.clamp(520.0, 2400.0);
    final double scale = UnifiedCardExport.computeScale(width, height);
    final int pxW = (width * scale).round().clamp(1, 4096);
    final int pxH = (height * scale).round().clamp(1, 4096);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, pxW.toDouble(), pxH.toDouble()));
    canvas.scale(scale, scale);

    UnifiedCardExport.drawCardShell(canvas, width, height);

    amPainter.paint(
      canvas,
      Offset(width - padX - amPainter.width, UnifiedCardExport.topContentPad + 12),
    );
    amPainter.dispose();

    UnifiedCardExport.drawBottomFooter(
      canvas,
      width,
      height,
      contextLabel: 'Arabi-Malayalam Studio',
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(pxW, pxH);
    picture.dispose();
    try {
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      return byteData!.buffer.asUint8List();
    } finally {
      img.dispose();
    }
  }

  Future<void> _exportPng(AppStrings t, {required bool share}) async {
    if (_studioCtrl.text.trim().isEmpty || _isExportingPng) return;
    setState(() => _isExportingPng = true);
    try {
      final bytes = await _renderCardPngBytes();
      if (share) {
        await ExportService.sharePngPages(
          pages: [bytes],
          baseName: 'ibadia_arabi_malayalam',
          title: t.actionArabiMalayalam,
        );
      } else {
        await ExportService.savePngPages(
          pages: [bytes],
          baseName: 'ibadia_arabi_malayalam',
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            kIsWeb || share ? t.arabiMalayalamPngReady : t.arabiMalayalamPngSaved,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isExportingPng = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = settings.themeMode == 'sepia';
    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFDDE8E1));

    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 1120,
    );

    final bool hasOutput = _currentOutput.trim().isNotEmpty;

    return NoTextScaling(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _CompactTopActionIcon(
                  icon: Icons.draw_rounded,
                  tooltip: t.arabiMalayalamSendWhiteboard,
                  enabled: hasOutput,
                  highlighted: true,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  cs: cs,
                  onTap: _sendToWhiteboard,
                ),
                const SizedBox(width: 6),
                _CompactTopActionIcon(
                  icon: Icons.image_rounded,
                  tooltip: t.whiteboardSavePng,
                  enabled: hasOutput && !_isExportingPng,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  cs: cs,
                  onTap: () => _exportPng(t, share: false),
                ),
                const SizedBox(width: 6),
                _CompactTopActionIcon(
                  icon: Icons.share_rounded,
                  tooltip: t.whiteboardSharePng,
                  enabled: hasOutput && !_isExportingPng,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  cs: cs,
                  onTap: () => _exportPng(t, share: true),
                ),
                const SizedBox(width: 6),
                _CompactTopActionIcon(
                  icon: Icons.ios_share_rounded,
                  tooltip: t.share,
                  enabled: hasOutput,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  cs: cs,
                  onTap: () => _shareText(t),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: (hPad - 12).clamp(0.0, 24.0),
              ),
              child: ArabiMalayalamStudioTab(
                externalController: _studioCtrl,
                useFa: false,
                arabicDigits: true,
                outputFontSize: 24.0,
                onTextChanged: (value) {
                  final bool hadOutput = _currentOutput.trim().isNotEmpty;
                  final bool nowHasOutput = value.trim().isNotEmpty;
                  _currentOutput = value;
                  if (hadOutput != nowHasOutput) {
                    setState(() {});
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactTopActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final bool highlighted;
  final Color cardBg;
  final Color cardBorder;
  final ColorScheme cs;
  final VoidCallback onTap;

  const _CompactTopActionIcon({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    this.highlighted = false,
    required this.cardBg,
    required this.cardBorder,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = highlighted && enabled
        ? cs.primary.withValues(alpha: 0.14)
        : cardBg;
    final Color border = highlighted && enabled
        ? cs.primary.withValues(alpha: 0.45)
        : cardBorder;
    final Color fg = enabled
        ? (highlighted ? cs.primary : cs.onSurface)
        : cs.onSurfaceVariant.withValues(alpha: 0.35);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: enabled ? onTap : null,
          child: Container(
            width: 38,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }
}
