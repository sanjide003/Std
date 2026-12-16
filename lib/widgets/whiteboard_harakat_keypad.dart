import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../services/arabi_malayalam_engine.dart';
import '../services/arabic_harakat_helper.dart';
import '../services/digital_ink_types.dart';
import 'arabi_malayalam_keyboard.dart';

typedef _KeyDef = ({String label, String value});

/// Compact top-docked Harakat editor strip used exclusively for pure Arabic
/// mode on the Whiteboard.
class WhiteboardHarakatKeypad extends StatelessWidget {
  final AppStrings strings;
  final WhiteboardLanguage language;
  final bool isDarkUi;
  final String activeLineText;
  final int cursorClusterIndex;
  final ValueChanged<int> onSelectCluster;
  final ValueChanged<String> onTapHarakat;
  final ValueChanged<String> onTapLetter;
  final VoidCallback onClearClusterHarakat;
  final VoidCallback onMovePrevCluster;
  final VoidCallback onMoveNextCluster;
  final VoidCallback onBackspace;
  final VoidCallback onClose;
  final TextStyle Function(double fontSize, Color color) arabicStyle;

  const WhiteboardHarakatKeypad({
    super.key,
    required this.strings,
    required this.language,
    required this.isDarkUi,
    required this.activeLineText,
    required this.cursorClusterIndex,
    required this.onSelectCluster,
    required this.onTapHarakat,
    required this.onTapLetter,
    required this.onClearClusterHarakat,
    required this.onMovePrevCluster,
    required this.onMoveNextCluster,
    required this.onBackspace,
    required this.onClose,
    required this.arabicStyle,
  });

  static const List<_KeyDef> _arabicHarakatKeys = [
    (label: 'ـَ', value: ArabicHarakatHelper.fatha),
    (label: 'ـِ', value: ArabicHarakatHelper.kasra),
    (label: 'ـُ', value: ArabicHarakatHelper.damma),
    (label: 'ـْ', value: ArabicHarakatHelper.sukun),
    (label: 'ـّ', value: ArabicHarakatHelper.shadda),
    (label: 'ـً', value: ArabicHarakatHelper.fathatan),
    (label: 'ـٍ', value: ArabicHarakatHelper.kasratan),
    (label: 'ـٌ', value: ArabicHarakatHelper.dammatan),
    (label: 'ـۡ', value: ArabicHarakatHelper.quranSukun),
    (label: 'ـٰ', value: ArabicHarakatHelper.superscriptAlif),
    (label: 'ـٓ', value: ArabicHarakatHelper.maddah),
    (label: 'ـٔ', value: ArabicHarakatHelper.hamzaAbove),
    (label: 'ـٕ', value: ArabicHarakatHelper.hamzaBelow),
  ];

  @override
  Widget build(BuildContext context) {
    if (language != WhiteboardLanguage.arabic) {
      return const SizedBox.shrink();
    }

    final cs = Theme.of(context).colorScheme;
    final Color panelBg =
        isDarkUi ? const Color(0xFF151C19) : const Color(0xFFF6FBF8);
    final Color borderColor = cs.outlineVariant.withValues(alpha: 0.65);

    final clusters = ArabicHarakatHelper.splitIntoClusters(activeLineText);
    final int safeCursor = clusters.isEmpty
        ? 0
        : cursorClusterIndex.clamp(0, clusters.length - 1);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: panelBg,
        border: Border(bottom: BorderSide(color: borderColor, width: 1.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.spellcheck_rounded, size: 15, color: cs.primary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    strings.whiteboardHarakatPadLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                if (clusters.isNotEmpty) ...[
                  _MiniToolButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: '<',
                    color: cs.onSurface,
                    onTap: onMoveNextCluster,
                  ),
                  _MiniToolButton(
                    icon: Icons.chevron_right_rounded,
                    tooltip: '>',
                    color: cs.onSurface,
                    onTap: onMovePrevCluster,
                  ),
                  _MiniToolButton(
                    icon: Icons.format_clear_rounded,
                    tooltip: strings.whiteboardClearHarakatLabel,
                    color: cs.primary,
                    onTap: onClearClusterHarakat,
                  ),
                ],
                _MiniToolButton(
                  icon: Icons.space_bar_rounded,
                  tooltip: 'Space',
                  color: cs.onSurface,
                  onTap: () => onTapLetter(' '),
                ),
                _MiniToolButton(
                  icon: Icons.backspace_outlined,
                  tooltip: strings.whiteboardBackspaceLabel,
                  color: const Color(0xFFDC2626),
                  onTap: onBackspace,
                ),
                _MiniToolButton(
                  icon: Icons.close_rounded,
                  tooltip: strings.closeLabel,
                  color: cs.onSurfaceVariant,
                  onTap: onClose,
                ),
              ],
            ),
            if (clusters.isNotEmpty) ...[
              const SizedBox(height: 4),
              _WordClusterStrip(
                clusters: clusters,
                safeCursor: safeCursor,
                isDarkUi: isDarkUi,
                hint: strings.whiteboardWordHarakatHint,
                glyphStyle: arabicStyle,
                onSelectCluster: onSelectCluster,
              ),
            ],
            const SizedBox(height: 5),
            Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final k in _arabicHarakatKeys)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.5),
                        child: _TactileKey(
                          label: k.label,
                          isDarkUi: isDarkUi,
                          style: arabicStyle(20, cs.onSurface),
                          onTap: () => onTapHarakat(k.value),
                        ),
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

/// Movable, resizable, minimizable floating RTL keyboard for both
/// Arabi-Malayalam (7x10) and Full Arabic + Harakat (5x10) + ?123 layer.
class WhiteboardArabiMalayalamFloatingKeyboard extends StatelessWidget {
  final AppStrings strings;
  final WhiteboardLanguage language;
  final bool isDarkUi;
  final String activeLineText;
  final int cursorClusterIndex;
  final Size boardSize;
  final Offset? offset;
  final int sizeLevel; // 0 = S, 1 = M, 2 = L
  final double customWidthDelta;
  final bool isMinimized;
  final ValueChanged<Offset> onOffsetChanged;
  final ValueChanged<int> onSizeLevelChanged;
  final ValueChanged<double> onWidthDeltaChanged;
  final VoidCallback onToggleMinimize;
  final ValueChanged<int> onSelectCluster;
  final ValueChanged<String> onTapHarakat;
  final ValueChanged<String> onTapLetter;
  final VoidCallback onClearClusterHarakat;
  final VoidCallback? onAutoHarakat;
  final VoidCallback onMovePrevCluster;
  final VoidCallback onMoveNextCluster;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;
  final VoidCallback onClose;
  final TextStyle Function(double fontSize, Color color) arabiMalayalamStyle;

  const WhiteboardArabiMalayalamFloatingKeyboard({
    super.key,
    required this.strings,
    this.language = WhiteboardLanguage.arabiMalayalam,
    required this.isDarkUi,
    required this.activeLineText,
    required this.cursorClusterIndex,
    required this.boardSize,
    required this.offset,
    required this.sizeLevel,
    required this.customWidthDelta,
    required this.isMinimized,
    required this.onOffsetChanged,
    required this.onSizeLevelChanged,
    required this.onWidthDeltaChanged,
    required this.onToggleMinimize,
    required this.onSelectCluster,
    required this.onTapHarakat,
    required this.onTapLetter,
    required this.onClearClusterHarakat,
    this.onAutoHarakat,
    required this.onMovePrevCluster,
    required this.onMoveNextCluster,
    required this.onBackspace,
    required this.onEnter,
    required this.onClose,
    required this.arabiMalayalamStyle,
  });

  bool get _isArabicOnly => language == WhiteboardLanguage.arabic;

  double _presetWidth() {
    switch (sizeLevel) {
      case 0:
        return 350.0;
      case 2:
        return 580.0;
      case 1:
      default:
        return 450.0;
    }
  }

  double _presetKeyHeight() {
    switch (sizeLevel) {
      case 0:
        return 29.0;
      case 2:
        return 40.0;
      case 1:
      default:
        return 34.0;
    }
  }

  double _presetGlyphSize() {
    switch (sizeLevel) {
      case 0:
        return 14.5;
      case 2:
        return 19.0;
      case 1:
      default:
        return 16.5;
    }
  }

  double _presetHintSize() {
    switch (sizeLevel) {
      case 0:
        return 7.5;
      case 2:
        return 9.5;
      case 1:
      default:
        return 8.5;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final double boardW = math.max(320.0, boardSize.width);
    final double boardH = math.max(220.0, boardSize.height);
    const double margin = 8.0;

    final Color panelBg =
        isDarkUi ? const Color(0xF0151C19) : const Color(0xF7FFFFFF);
    final Color borderColor =
        const Color(0xFFD9B26F).withValues(alpha: isDarkUi ? 0.52 : 0.85);
    final String badgeTitle = _isArabicOnly ? 'عربي' : 'عربي-مل';

    if (isMinimized) {
      final double pillW = math.min(238.0, boardW - margin * 2);
      const double pillH = 44.0;
      final double maxX = math.max(margin, boardW - pillW - margin);
      final double maxY = math.max(margin, boardH - pillH - margin);
      final Offset pos = Offset(
        (offset?.dx ?? (boardW - pillW - 14.0)).clamp(margin, maxX),
        (offset?.dy ?? (boardH - pillH - 14.0)).clamp(margin, maxY),
      );

      return Positioned(
        left: pos.dx,
        top: pos.dy,
        width: pillW,
        height: pillH,
        child: Material(
          color: panelBg,
          elevation: 8,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanUpdate: (d) {
                      onOffsetChanged(
                        Offset(
                          (pos.dx + d.delta.dx).clamp(margin, maxX),
                          (pos.dy + d.delta.dy).clamp(margin, maxY),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.drag_indicator_rounded,
                            size: 17,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            badgeTitle,
                            style: arabiMalayalamStyle(14.5, cs.primary),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Keyboard',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _MiniToolButton(
                  icon: Icons.open_in_full_rounded,
                  tooltip: strings.whiteboardExpandPadLabel,
                  color: cs.primary,
                  onTap: onToggleMinimize,
                ),
                _MiniToolButton(
                  icon: Icons.close_rounded,
                  tooltip: strings.closeLabel,
                  color: cs.onSurfaceVariant,
                  onTap: onClose,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      );
    }

    final clusters = ArabicHarakatHelper.splitIntoClusters(activeLineText);
    final int safeCursor = clusters.isEmpty
        ? 0
        : cursorClusterIndex.clamp(0, clusters.length - 1);

    final double minPanelW = math.min(316.0, boardW - margin * 2);
    final double maxPanelW = math.max(minPanelW, boardW - margin * 2);
    final double panelW =
        (_presetWidth() + customWidthDelta).clamp(minPanelW, maxPanelW);

    final double keyHeight = _presetKeyHeight();
    final double glyphSize = _presetGlyphSize();
    final double hintSize = _presetHintSize();
    final int rowCount = _isArabicOnly ? 5 : 7;

    final double maxPanelH = math.max(170.0, boardH - margin * 2);
    final double estContentH = (clusters.isNotEmpty ? 92.0 : 48.0) +
        (keyHeight * rowCount) +
        (keyHeight < 38 ? 64.0 : 76.0);
    final double estPanelH = math.min(maxPanelH, estContentH);

    final double maxX = math.max(margin, boardW - panelW - margin);
    final double maxY = math.max(margin, boardH - estPanelH - margin);
    final Offset pos = Offset(
      (offset?.dx ?? ((boardW - panelW) / 2)).clamp(margin, maxX),
      (offset?.dy ?? (boardH - estPanelH - 10.0)).clamp(margin, maxY),
    );

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      width: panelW,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxPanelH),
        child: Material(
          color: panelBg,
          elevation: 10,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 1.25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Draggable Header Bar (Move + Auto-Harakat + S/M/L + Minimize + Close)
                Container(
                  padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: isDarkUi ? 0.16 : 0.08),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: borderColor.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanUpdate: (d) {
                            onOffsetChanged(
                              Offset(
                                (pos.dx + d.delta.dx).clamp(margin, maxX),
                                (pos.dy + d.delta.dy).clamp(margin, maxY),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Icon(
                                Icons.drag_indicator_rounded,
                                size: 17,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  badgeTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: arabiMalayalamStyle(14, cs.primary),
                                ),
                              ),
                              if (panelW >= 400) ...[
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'Drag',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (onAutoHarakat != null) ...[
                        InkWell(
                          borderRadius: BorderRadius.circular(7),
                          onTap: onAutoHarakat,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: panelW < 380 ? 5 : 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppBranding.accentGold.withValues(
                                alpha: isDarkUi ? 0.25 : 0.22,
                              ),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: AppBranding.accentGold.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_fix_high_rounded,
                                  size: 12,
                                  color: cs.onSurface,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  strings.whiteboardAutoHarakatLabel,
                                  style: TextStyle(
                                    fontSize: panelW < 380 ? 9 : 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      for (final (lvl, label) in const [
                        (0, 'S'),
                        (1, 'M'),
                        (2, 'L'),
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => onSizeLevelChanged(lvl),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: panelW < 380 ? 5 : 6,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: sizeLevel == lvl
                                    ? cs.primary
                                    : cs.surfaceContainerHighest
                                        .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: sizeLevel == lvl
                                      ? cs.onPrimary
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 2),
                      _MiniToolButton(
                        icon: Icons.minimize_rounded,
                        tooltip: strings.whiteboardCollapsePadLabel,
                        color: cs.onSurface,
                        onTap: onToggleMinimize,
                      ),
                      _MiniToolButton(
                        icon: Icons.close_rounded,
                        tooltip: strings.closeLabel,
                        color: cs.onSurfaceVariant,
                        onTap: onClose,
                      ),
                    ],
                  ),
                ),

                // Scrollable Body inside maxHeight bound
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(5, 4, 5, 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Cluster tools + Backspace (always accessible)
                        Row(
                          children: [
                            if (clusters.isNotEmpty) ...[
                              _MiniToolButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: '<',
                                color: cs.onSurface,
                                onTap: onMoveNextCluster,
                              ),
                              _MiniToolButton(
                                icon: Icons.chevron_right_rounded,
                                tooltip: '>',
                                color: cs.onSurface,
                                onTap: onMovePrevCluster,
                              ),
                              _MiniToolButton(
                                icon: Icons.format_clear_rounded,
                                tooltip: strings.whiteboardClearHarakatLabel,
                                color: cs.primary,
                                onTap: onClearClusterHarakat,
                              ),
                              Expanded(
                                child: _WordClusterStrip(
                                  clusters: clusters,
                                  safeCursor: safeCursor,
                                  isDarkUi: isDarkUi,
                                  hint: strings.whiteboardWordHarakatHint,
                                  glyphStyle: arabiMalayalamStyle,
                                  onSelectCluster: onSelectCluster,
                                ),
                              ),
                            ] else
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Text(
                                    _isArabicOnly
                                        ? 'Arabic Alphabet + Harakat · ?123'
                                        : '10-key genuine Arabi-Malayalam · ?123',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: onBackspace,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.error.withValues(
                                    alpha: isDarkUi ? 0.22 : 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: cs.error.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Icon(
                                  Icons.backspace_outlined,
                                  size: 16,
                                  color: cs.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),

                        // RTL Arabi-Malayalam (7x10) OR Full Arabic+Harakat (5x10) + ?123
                        ArabiKeyboard(
                          isDarkUi: isDarkUi,
                          isArabicOnly: _isArabicOnly,
                          keyHeight: keyHeight,
                          glyphFontSize: glyphSize,
                          hintFontSize: hintSize,
                          showHeader: false,
                          onKey: (value) {
                            if (ArabiMalayalamEngine.isCombiningString(value)) {
                              onTapHarakat(value);
                            } else {
                              onTapLetter(value);
                            }
                          },
                          onBackspace: onBackspace,
                          onSpace: () => onTapLetter(' '),
                          onReturn: onEnter,
                        ),

                        // Bottom Corner Drag-Resize Handle
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanUpdate: (d) {
                              final double nextDelta =
                                  (panelW + d.delta.dx - _presetWidth())
                                      .clamp(
                                        minPanelW - _presetWidth(),
                                        maxPanelW - _presetWidth(),
                                      );
                              onWidthDeltaChanged(nextDelta);
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 2, 2, 0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Resize',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurfaceVariant
                                          .withValues(alpha: 0.75),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.open_in_full_rounded,
                                    size: 12,
                                    color: cs.onSurfaceVariant
                                        .withValues(alpha: 0.8),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WordClusterStrip extends StatelessWidget {
  final List<ArabicGraphemeCluster> clusters;
  final int safeCursor;
  final bool isDarkUi;
  final String hint;
  final TextStyle Function(double fontSize, Color color) glyphStyle;
  final ValueChanged<int> onSelectCluster;

  const _WordClusterStrip({
    required this.clusters,
    required this.safeCursor,
    required this.isDarkUi,
    required this.hint,
    required this.glyphStyle,
    required this.onSelectCluster,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: isDarkUi
            ? Colors.black.withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Tooltip(
            message: hint,
            child: Icon(Icons.touch_app_rounded, size: 13, color: cs.primary),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < clusters.length; i++)
                      _ClusterTile(
                        cluster: clusters[i],
                        selected: i == safeCursor,
                        glyphStyle: glyphStyle,
                        cs: cs,
                        onTap: () => onSelectCluster(clusters[i].index),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClusterTile extends StatelessWidget {
  final ArabicGraphemeCluster cluster;
  final bool selected;
  final TextStyle Function(double fontSize, Color color) glyphStyle;
  final ColorScheme cs;
  final VoidCallback onTap;

  const _ClusterTile({
    required this.cluster,
    required this.selected,
    required this.glyphStyle,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSpace = cluster.baseText == ' ';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          constraints: BoxConstraints(minWidth: isSpace ? 20 : 30, minHeight: 32),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: selected
                ? AppBranding.accentGold.withValues(alpha: 0.26)
                : (cluster.marks.isNotEmpty
                    ? cs.primary.withValues(alpha: 0.08)
                    : cs.surfaceContainerHighest.withValues(alpha: 0.35)),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: selected
                  ? AppBranding.accentGold
                  : cs.outlineVariant.withValues(alpha: 0.45),
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Text(
            isSpace ? '␣' : cluster.combined,
            textDirection: TextDirection.rtl,
            style: isSpace
                ? TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurfaceVariant,
                  )
                : glyphStyle(18, cs.onSurface),
          ),
        ),
      ),
    );
  }
}

class _TactileKey extends StatelessWidget {
  final String label;
  final TextStyle style;
  final bool isDarkUi;
  final VoidCallback onTap;

  const _TactileKey({
    required this.label,
    required this.style,
    required this.isDarkUi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color keyBg =
        isDarkUi ? const Color(0xFF232C28) : const Color(0xFFDADCD9);
    return Material(
      color: keyBg,
      borderRadius: BorderRadius.circular(7),
      elevation: 0.8,
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          child: Text(label, style: style),
        ),
      ),
    );
  }
}

class _MiniToolButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _MiniToolButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4.5),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
