import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/arabi_malayalam_engine.dart';
import '../services/whiteboard_intelligence.dart';

/// 7-row (10 keys/row RTL) Arabi-Malayalam phonetic keyboard + full Arabic
/// alphabet + Harakat layout + LTR ?123 layer.
class ArabiKeyboard extends StatefulWidget {
  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;
  final VoidCallback onSpace;
  final VoidCallback onReturn;
  final bool? isDarkUi;
  final bool isArabicOnly;
  final double keyHeight;
  final double glyphFontSize;
  final double hintFontSize;
  final bool showHeader;

  const ArabiKeyboard({
    super.key,
    required this.onKey,
    required this.onBackspace,
    required this.onSpace,
    required this.onReturn,
    this.isDarkUi,
    this.isArabicOnly = false,
    this.keyHeight = 45.0,
    this.glyphFontSize = 19.0,
    this.hintFontSize = 9.5,
    this.showHeader = true,
  });

  @override
  State<ArabiKeyboard> createState() => _ArabiKeyboardState();
}

class _ArabiKeyboardState extends State<ArabiKeyboard> {
  bool _symbolsLayer = false;

  TextStyle _arabicKeyStyle(
    double fontSize,
    Color color, {
    FontWeight weight = FontWeight.w700,
  }) {
    return TextStyle(
      fontFamily: 'IbadiaArabiMalayalam',
      fontSize: fontSize,
      fontWeight: weight,
      height: 1.38,
      color: color,
      fontFamilyFallback: const [
        'Scheherazade New',
        'Noto Naskh Arabic',
        'Amiri',
        'Noto Sans Arabic',
      ],
    );
  }

  TextStyle _hintStyle(Color color) {
    return GoogleFonts.notoSansMalayalam(
      fontSize: widget.hintFontSize,
      fontWeight: FontWeight.w600,
      height: 1.1,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bool isDark = widget.isDarkUi ?? (theme.brightness == Brightness.dark);

    final Color panelBg = isDark
        ? cs.surfaceContainerLow
        : const Color(0xFFF3F7F4);
    final Color panelBorder = isDark
        ? cs.outlineVariant.withValues(alpha: 0.45)
        : const Color(0xFFD5E3DA);

    final rows = _symbolsLayer
        ? ArabiMalayalamEngine.numericSymbolRows
        : (widget.isArabicOnly
            ? ArabicStudioKeyboardLayout.rows
            : ArabiMalayalamEngine.studioKeyboardRows);

    final double utilityHeight =
        widget.keyHeight < 38 ? 36.0 : 44.0;
    final double rowGap = widget.keyHeight < 38 ? 3.0 : 4.0;

    return Container(
      width: double.infinity,
      decoration: widget.showHeader
          ? BoxDecoration(
              color: panelBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: panelBorder, width: 1),
            )
          : null,
      padding: widget.showHeader
          ? const EdgeInsets.fromLTRB(6, 8, 6, 8)
          : const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showHeader) ...[
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    _symbolsLayer
                        ? '١٢٣ / Symbols'
                        : (widget.isArabicOnly
                            ? 'عربي · حركات'
                            : 'عربي-مل · 70 Keys'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const Spacer(),
                _buildUtilityKey(
                  icon: Icons.backspace_outlined,
                  label: 'Backspace',
                  tooltip: 'Backspace',
                  bgColor: cs.error.withValues(alpha: isDark ? 0.18 : 0.10),
                  fgColor: cs.error,
                  borderColor: cs.error.withValues(alpha: 0.25),
                  height: 36,
                  horizontalPadding: 12,
                  onTap: widget.onBackspace,
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Directionality(
            textDirection: _symbolsLayer ? TextDirection.ltr : TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int r = 0; r < rows.length; r++) ...[
                  Row(
                    children: [
                      for (int c = 0; c < rows[r].length; c++) ...[
                        if (c > 0) const SizedBox(width: 2.5),
                        Expanded(
                          child: _buildKeycap(
                            keyDef: rows[r][c],
                            cs: cs,
                            isDark: isDark,
                            isSymbolLayer: _symbolsLayer,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (r < rows.length - 1) SizedBox(height: rowGap),
                ],
              ],
            ),
          ),
          SizedBox(height: widget.keyHeight < 38 ? 5 : 7),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                _buildUtilityKey(
                  label: _symbolsLayer ? 'അ/ع' : '?123',
                  tooltip: _symbolsLayer ? 'Letters' : 'Numbers & Symbols',
                  bgColor: _symbolsLayer
                      ? cs.primary
                      : (isDark ? cs.surfaceContainerHighest : Colors.white),
                  fgColor: _symbolsLayer ? cs.onPrimary : cs.primary,
                  borderColor: _symbolsLayer ? cs.primary : panelBorder,
                  minWidth: widget.keyHeight < 38 ? 46 : 56,
                  height: utilityHeight,
                  horizontalPadding: widget.keyHeight < 38 ? 6 : 10,
                  onTap: () => setState(() => _symbolsLayer = !_symbolsLayer),
                ),
                const SizedBox(width: 4),
                _buildPunctuationKey(
                  label: '،',
                  cs: cs,
                  isDark: isDark,
                  height: utilityHeight,
                  width: widget.keyHeight < 38 ? 32 : 40,
                  onTap: () => widget.onKey('،'),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildUtilityKey(
                    icon: Icons.space_bar_rounded,
                    label: 'സ്പേസ്',
                    tooltip: 'Space',
                    bgColor: isDark ? cs.surfaceContainerHigh : Colors.white,
                    fgColor: cs.onSurface,
                    borderColor: panelBorder,
                    height: utilityHeight,
                    horizontalPadding: 6,
                    onTap: widget.onSpace,
                  ),
                ),
                const SizedBox(width: 4),
                _buildPunctuationKey(
                  label: '.',
                  cs: cs,
                  isDark: isDark,
                  height: utilityHeight,
                  width: widget.keyHeight < 38 ? 32 : 40,
                  onTap: () => widget.onKey('.'),
                ),
                const SizedBox(width: 4),
                _buildPunctuationKey(
                  label: '؟',
                  cs: cs,
                  isDark: isDark,
                  height: utilityHeight,
                  width: widget.keyHeight < 38 ? 32 : 40,
                  onTap: () => widget.onKey('؟'),
                ),
                const SizedBox(width: 4),
                _buildUtilityKey(
                  icon: Icons.keyboard_return_rounded,
                  label: widget.keyHeight < 38 ? null : 'Return',
                  tooltip: 'New Line',
                  bgColor: cs.primary,
                  fgColor: cs.onPrimary,
                  borderColor: cs.primary,
                  minWidth: widget.keyHeight < 38 ? 42 : 72,
                  height: utilityHeight,
                  horizontalPadding: widget.keyHeight < 38 ? 8 : 10,
                  onTap: widget.onReturn,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeycap({
    required ArabiMalayalamKeyDef keyDef,
    required ColorScheme cs,
    required bool isDark,
    required bool isSymbolLayer,
  }) {
    final bool accent = keyDef.isDiacritic;
    final Color bg = isDark
        ? (accent
            ? cs.primaryContainer.withValues(alpha: 0.35)
            : cs.surfaceContainerHigh)
        : (accent ? const Color(0xFFE6F4ED) : Colors.white);
    final Color border = isDark
        ? (accent
            ? cs.primary.withValues(alpha: 0.45)
            : cs.outlineVariant.withValues(alpha: 0.4))
        : (accent ? const Color(0xFFB7DEC8) : const Color(0xFFDCE5DF));
    final Color fg = accent ? cs.primary : cs.onSurface;
    final Color subFg = cs.onSurfaceVariant.withValues(alpha: 0.85);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => widget.onKey(keyDef.value),
        child: Container(
          height: widget.keyHeight,
          padding: const EdgeInsets.symmetric(horizontal: 1.5, vertical: 1.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: 0.9),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    keyDef.label,
                    textDirection:
                        isSymbolLayer ? TextDirection.ltr : TextDirection.rtl,
                    style: _arabicKeyStyle(widget.glyphFontSize, fg),
                  ),
                ),
              ),
              if (keyDef.hint.isNotEmpty)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    keyDef.hint,
                    maxLines: 1,
                    style: _hintStyle(subFg),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPunctuationKey({
    required String label,
    required ColorScheme cs,
    required bool isDark,
    required double height,
    required double width,
    required VoidCallback onTap,
  }) {
    final Color bg = isDark ? cs.surfaceContainerHigh : Colors.white;
    final Color border = isDark
        ? cs.outlineVariant.withValues(alpha: 0.4)
        : const Color(0xFFDCE5DF);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: 1),
          ),
          child: Text(
            label,
            style: _arabicKeyStyle(height < 38 ? 16 : 18, cs.onSurface),
          ),
        ),
      ),
    );
  }

  Widget _buildUtilityKey({
    IconData? icon,
    String? label,
    String? tooltip,
    required Color bgColor,
    required Color fgColor,
    required Color borderColor,
    required VoidCallback onTap,
    double minWidth = 44,
    double height = 44,
    double horizontalPadding = 10,
  }) {
    final child = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minWidth: minWidth, minHeight: height),
          height: height,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: 1),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) Icon(icon, size: 17, color: fgColor),
              if (icon != null && label != null) const SizedBox(width: 4),
              if (label != null)
                Text(
                  label,
                  maxLines: 1,
                  style: GoogleFonts.notoSansMalayalam(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip, child: child) : child;
  }
}

class ArabiMalayalamKeyboard extends StatelessWidget {
  final bool isDarkUi;
  final ValueChanged<String> onTapDiacritic;
  final ValueChanged<String> onTapText;
  final VoidCallback onBackspace;
  final VoidCallback onSpace;
  final VoidCallback onEnter;

  const ArabiMalayalamKeyboard({
    super.key,
    required this.isDarkUi,
    required this.onTapDiacritic,
    required this.onTapText,
    required this.onBackspace,
    required this.onSpace,
    required this.onEnter,
  });

  @override
  Widget build(BuildContext context) {
    return ArabiKeyboard(
      isDarkUi: isDarkUi,
      onKey: (value) {
        if (ArabiMalayalamEngine.isCombiningString(value)) {
          onTapDiacritic(value);
        } else {
          onTapText(value);
        }
      },
      onBackspace: onBackspace,
      onSpace: onSpace,
      onReturn: onEnter,
    );
  }
}
