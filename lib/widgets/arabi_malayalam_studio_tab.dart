import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/arabi_malayalam_engine.dart';
import '../services/unified_card_export.dart';
import 'arabi_malayalam_keyboard.dart';

/// Self-contained, reusable 3-mode Arabi-Malayalam Studio tab widget.
/// Works standalone inside any host TabBarView / IndexedStack without
/// creating its own MaterialApp, Scaffold, or AppBar.
class ArabiMalayalamStudioTab extends StatefulWidget {
  final String initialText;
  final TextEditingController? externalController;
  final bool useFa;
  final bool arabicDigits;
  final double outputFontSize;
  final ValueChanged<String>? onTextChanged;

  const ArabiMalayalamStudioTab({
    super.key,
    this.initialText = '',
    this.externalController,
    this.useFa = false,
    this.arabicDigits = true,
    this.outputFontSize = 22.0,
    this.onTextChanged,
  });

  @override
  State<ArabiMalayalamStudioTab> createState() =>
      _ArabiMalayalamStudioTabState();
}

class _ArabiMalayalamStudioTabState extends State<ArabiMalayalamStudioTab>
    with
        AutomaticKeepAliveClientMixin<ArabiMalayalamStudioTab>,
        SingleTickerProviderStateMixin {
  late TextEditingController _outputCtrl;
  bool _ownsOutputCtrl = false;

  final TextEditingController _manglishCtrl = TextEditingController();
  final TextEditingController _mlCtrl = TextEditingController();

  final FocusNode _arabiFocusNode = FocusNode();
  final FocusNode _manglishFocus = FocusNode();
  final FocusNode _mlFocus = FocusNode();

  final ScrollController _outputScrollCtrl = ScrollController();
  final GlobalKey _outputKey = GlobalKey();
  final GlobalKey _outputFieldKey = GlobalKey();
  final GlobalKey _manglishFieldKey = GlobalKey();
  final GlobalKey _mlFieldKey = GlobalKey();

  late final AnimationController _caretAnim;

  int _tabIndex = 0; // 0: Manglish, 1: Malayalam, 2: Keyboard
  String _anchorBefore = '';
  String _anchorAfter = '';
  String _malayalamPreview = '';
  String _activeConvertedInsert = '';
  bool _showTypingGuide = false;
  List<SuggestionItem> _suggestions = const [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (widget.externalController != null) {
      _outputCtrl = widget.externalController!;
      _ownsOutputCtrl = false;
      if (widget.initialText.isNotEmpty && _outputCtrl.text.isEmpty) {
        _outputCtrl.text = widget.initialText;
      }
    } else {
      _outputCtrl = TextEditingController(text: widget.initialText);
      _ownsOutputCtrl = true;
    }

    _anchorBefore = _outputCtrl.text;
    _anchorAfter = '';

    _caretAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);

    _refreshSuggestions();
  }

  @override
  void didUpdateWidget(covariant ArabiMalayalamStudioTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.externalController != oldWidget.externalController) {
      if (_ownsOutputCtrl) {
        _outputCtrl.dispose();
      }
      if (widget.externalController != null) {
        _outputCtrl = widget.externalController!;
        _ownsOutputCtrl = false;
      } else {
        _outputCtrl = TextEditingController(text: _outputCtrl.text);
        _ownsOutputCtrl = true;
      }
    }

    if (widget.useFa != oldWidget.useFa ||
        widget.arabicDigits != oldWidget.arabicDigits) {
      if (_tabIndex == 0 && _manglishCtrl.text.isNotEmpty) {
        _handleManglishChanged(_manglishCtrl.text);
      } else if (_tabIndex == 1 && _mlCtrl.text.isNotEmpty) {
        _handleMalayalamChanged(_mlCtrl.text);
      } else {
        _refreshSuggestions();
      }
    }
  }

  @override
  void dispose() {
    _caretAnim.dispose();
    if (_ownsOutputCtrl) {
      _outputCtrl.dispose();
    }
    _manglishCtrl.dispose();
    _mlCtrl.dispose();
    _arabiFocusNode.dispose();
    _manglishFocus.dispose();
    _mlFocus.dispose();
    _outputScrollCtrl.dispose();
    super.dispose();
  }

  TextStyle _arabiStyle(
    double fontSize,
    Color color, {
    FontWeight weight = FontWeight.w700,
    double height = 1.82,
  }) {
    return TextStyle(
      fontFamily: 'IbadiaArabiMalayalam',
      fontSize: fontSize,
      fontWeight: weight,
      height: height,
      color: color,
      fontFamilyFallback: const [
        'Scheherazade New',
        'Noto Naskh Arabic',
        'Amiri',
        'Noto Sans Arabic',
      ],
    );
  }

  TextStyle _mlStyle(
    double fontSize,
    Color color, {
    FontWeight weight = FontWeight.w500,
    double height = 1.45,
  }) {
    return GoogleFonts.notoSansMalayalam(
      fontSize: fontSize,
      fontWeight: weight,
      height: height,
      color: color,
    );
  }

  int _safeCaretOffset() {
    final text = _outputCtrl.text;
    final sel = _outputCtrl.selection;
    if (!sel.isValid || sel.baseOffset < 0) return text.length;
    return sel.extentOffset.clamp(0, text.length);
  }

  ({String text, int caret}) _joinSplitDraft(
    String before,
    String insert,
    String after,
  ) {
    if (insert.isEmpty) {
      final combined = '$before$after';
      return (text: combined, caret: before.length);
    }

    final bool needLeftSpace = before.isNotEmpty &&
        !RegExp(r'\s$').hasMatch(before) &&
        !RegExp(r'^[\s،؟.!؛,\n]').hasMatch(insert);
    final String leftJoined = needLeftSpace ? '$before ' : before;

    final bool needRightSpace = after.isNotEmpty &&
        !RegExp(r'\s$').hasMatch(insert) &&
        !RegExp(r'^[\s،؟.!؛,\n]').hasMatch(after);
    final String rightJoined = needRightSpace ? ' $after' : after;

    return (
      text: '$leftJoined$insert$rightJoined',
      caret: leftJoined.length + insert.length,
    );
  }

  void _setOutputValue(String text, int caret) {
    final clamped = caret.clamp(0, text.length);
    _outputCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: clamped),
    );
    widget.onTextChanged?.call(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollOutputToCaret();
    });
  }

  void _handleManglishChanged(String value) {
    final ml = ManglishEngine.toMalayalam(value);
    final arabi = ArabiMalayalamEngine.malayalamToArabi(
      ml,
      useFa: widget.useFa,
      arabicDigits: widget.arabicDigits,
    );
    final joined = _joinSplitDraft(_anchorBefore, arabi, _anchorAfter);

    setState(() {
      _malayalamPreview = ml;
      _activeConvertedInsert = arabi;
      _setOutputValue(joined.text, joined.caret);
      _refreshSuggestions();
    });
  }

  void _handleMalayalamChanged(String value) {
    final arabi = ArabiMalayalamEngine.malayalamToArabi(
      value,
      useFa: widget.useFa,
      arabicDigits: widget.arabicDigits,
    );
    final joined = _joinSplitDraft(_anchorBefore, arabi, _anchorAfter);

    setState(() {
      _malayalamPreview = '';
      _activeConvertedInsert = arabi;
      _setOutputValue(joined.text, joined.caret);
      _refreshSuggestions();
    });
  }

  void _refreshSuggestions() {
    String basis;
    if (_tabIndex == 0) {
      basis = _manglishCtrl.text.isNotEmpty
          ? _manglishCtrl.text
          : _anchorBefore;
      if (_manglishCtrl.text.isEmpty && _anchorBefore.trim().isNotEmpty) {
        basis = '${_anchorBefore.trimRight()} ';
      }
    } else if (_tabIndex == 1) {
      basis = _mlCtrl.text.isNotEmpty ? _mlCtrl.text : _anchorBefore;
      if (_mlCtrl.text.isEmpty && _anchorBefore.trim().isNotEmpty) {
        basis = '${_anchorBefore.trimRight()} ';
      }
    } else {
      final pos = _safeCaretOffset();
      basis = _outputCtrl.text.substring(0, pos);
    }

    _suggestions = SuggestionEngine.suggest(
      inputText: basis,
      modeIndex: _tabIndex,
      useFa: widget.useFa,
      arabicDigits: widget.arabicDigits,
    );
  }

  void _onTapOutput() {
    if (_tabIndex == 2) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _refreshSuggestions());
      });
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final text = _outputCtrl.text;
      final pos = _safeCaretOffset();

      setState(() {
        _anchorBefore = text.substring(0, pos);
        _anchorAfter = text.substring(pos);
        _activeConvertedInsert = '';
        _malayalamPreview = '';
        _manglishCtrl.clear();
        _mlCtrl.clear();
        _refreshSuggestions();
      });

      if (_tabIndex == 0) {
        _manglishFocus.requestFocus();
      } else {
        _mlFocus.requestFocus();
      }
    });
  }

  void _onModeChanged(int nextTab) {
    if (_tabIndex == nextTab) return;
    final text = _outputCtrl.text;
    final pos = _safeCaretOffset();

    setState(() {
      _tabIndex = nextTab;
      if (nextTab != 2) {
        _anchorBefore = text.substring(0, pos);
        _anchorAfter = text.substring(pos);
        _activeConvertedInsert = '';
        _malayalamPreview = '';
        _manglishCtrl.clear();
        _mlCtrl.clear();
      }
      _refreshSuggestions();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (nextTab == 0) {
        _manglishFocus.requestFocus();
      } else if (nextTab == 1) {
        _mlFocus.requestFocus();
      } else {
        _arabiFocusNode.requestFocus();
      }
    });
  }

  void _onSelectSuggestion(SuggestionItem item) {
    if (_tabIndex == 0) {
      final cur = _manglishCtrl.text;
      String next;
      if (cur.trim().isEmpty || RegExp(r'\s$').hasMatch(cur)) {
        next = '$cur${item.manglish} ';
      } else {
        final match = RegExp(r'^(.*\s)\S+$', dotAll: true).firstMatch(cur);
        next = match != null
            ? '${match.group(1)}${item.manglish} '
            : '${item.manglish} ';
      }
      _manglishCtrl.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
      _handleManglishChanged(next);
      _manglishFocus.requestFocus();
      return;
    }

    if (_tabIndex == 1) {
      final cur = _mlCtrl.text;
      String next;
      if (cur.trim().isEmpty || RegExp(r'\s$').hasMatch(cur)) {
        next = '$cur${item.malayalam} ';
      } else {
        final match = RegExp(r'^(.*\s)\S+$', dotAll: true).firstMatch(cur);
        next = match != null
            ? '${match.group(1)}${item.malayalam} '
            : '${item.malayalam} ';
      }
      _mlCtrl.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
      _handleMalayalamChanged(next);
      _mlFocus.requestFocus();
      return;
    }

    final text = _outputCtrl.text;
    final pos = _safeCaretOffset();
    final before = text.substring(0, pos);
    final after = text.substring(pos);

    int wordStart = before.length;
    if (before.isNotEmpty && !RegExp(r'\s$').hasMatch(before)) {
      while (wordStart > 0 && !RegExp(r'\s').hasMatch(before[wordStart - 1])) {
        wordStart--;
      }
    }
    final prefix = before.substring(0, wordStart);
    final insertion = '${item.arabi} ';
    final updated = '$prefix$insertion$after';
    final nextCaret = prefix.length + insertion.length;

    setState(() {
      _setOutputValue(updated, nextCaret);
      _refreshSuggestions();
    });
  }

  void _handleKeyboardKey(String value) {
    final text = _outputCtrl.text;
    final sel = _outputCtrl.selection;
    final int start = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final int end = sel.isValid ? sel.end.clamp(0, text.length) : text.length;

    final res = ArabiMalayalamEngine.smartInsert(text, start, end, value);
    setState(() {
      _setOutputValue(res.text, res.cursorOffset);
      _refreshSuggestions();
    });
  }

  void _handleKeyboardBackspace() {
    final text = _outputCtrl.text;
    final sel = _outputCtrl.selection;
    final int start = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final int end = sel.isValid ? sel.end.clamp(0, text.length) : text.length;

    if (start != end) {
      final updated = '${text.substring(0, start)}${text.substring(end)}';
      setState(() {
        _setOutputValue(updated, start);
        _refreshSuggestions();
      });
      return;
    }

    final res = ArabiMalayalamEngine.backspaceAtCursor(text, start);
    setState(() {
      _setOutputValue(res.text, res.cursorOffset);
      _refreshSuggestions();
    });
  }

  void _moveCursor(int deltaX, int deltaY) {
    final text = _outputCtrl.text;
    int pos = _safeCaretOffset();

    if (deltaX != 0) {
      pos = (pos + deltaX).clamp(0, text.length);
    } else if (deltaY != 0) {
      final lineStarts = <int>[0];
      for (int i = 0; i < text.length; i++) {
        if (text.codeUnitAt(i) == 0x0A) {
          lineStarts.add(i + 1);
        }
      }
      int curLine = 0;
      for (int i = 0; i < lineStarts.length; i++) {
        if (lineStarts[i] <= pos) {
          curLine = i;
        }
      }
      final int col = pos - lineStarts[curLine];
      final int targetLine = (curLine + deltaY).clamp(0, lineStarts.length - 1);
      final int targetStart = lineStarts[targetLine];
      final int targetEnd = targetLine + 1 < lineStarts.length
          ? lineStarts[targetLine + 1] - 1
          : text.length;
      final int targetLen = math.max(0, targetEnd - targetStart);
      pos = targetStart + math.min(col, targetLen);
    }

    setState(() {
      if (_tabIndex != 2) {
        _anchorBefore = text.substring(0, pos);
        _anchorAfter = text.substring(pos);
        _activeConvertedInsert = '';
        _malayalamPreview = '';
        _manglishCtrl.clear();
        _mlCtrl.clear();
      }
      _setOutputValue(text, pos);
      _refreshSuggestions();
    });

    if (_tabIndex == 0) {
      _manglishFocus.requestFocus();
    } else if (_tabIndex == 1) {
      _mlFocus.requestFocus();
    } else {
      _arabiFocusNode.requestFocus();
    }
  }

  void _scrollOutputToCaret() {
    if (!_outputScrollCtrl.hasClients) return;
    final box = _outputKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final double contentWidth = math.max(1.0, box.size.width - 24.0);
    final int pos = _safeCaretOffset();

    final painter = TextPainter(
      text: TextSpan(
        text: _outputCtrl.text,
        style: _arabiStyle(widget.outputFontSize, Colors.black, height: 1.5),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    )..layout(minWidth: contentWidth, maxWidth: contentWidth);

    final Offset caretOffset =
        painter.getOffsetForCaret(TextPosition(offset: pos), Rect.zero);
    final double lineHeight = painter.preferredLineHeight;
    final double viewportHeight = _outputScrollCtrl.position.viewportDimension;
    final double curScroll = _outputScrollCtrl.offset;

    double? target;
    if (caretOffset.dy < curScroll) {
      target = caretOffset.dy;
    } else if (caretOffset.dy + lineHeight > curScroll + viewportHeight) {
      target = caretOffset.dy + lineHeight - viewportHeight + 4;
    }

    if (target != null) {
      final double clamped = target.clamp(
        _outputScrollCtrl.position.minScrollExtent,
        _outputScrollCtrl.position.maxScrollExtent,
      );
      _outputScrollCtrl.animateTo(
        clamped,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _copyText(String value, String label) async {
    final trimmed = UnifiedCardExport.formatText([value]);
    if (trimmed.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: trimmed));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(label),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _anchorBefore = '';
      _anchorAfter = '';
      _activeConvertedInsert = '';
      _malayalamPreview = '';
      _manglishCtrl.clear();
      _mlCtrl.clear();
      _setOutputValue('', 0);
      _refreshSuggestions();
    });
  }

  ({int start, int end}) _activeWordRange(String text, int caret) {
    if (text.isEmpty) return (start: 0, end: 0);
    final int c = caret.clamp(0, text.length);
    final ws = RegExp(r'\s');
    int s = c;
    int e = c;
    if (s == text.length || (s > 0 && ws.hasMatch(text[s]))) {
      if (s > 0 && !ws.hasMatch(text[s - 1])) {
        s--;
        e = c;
      }
    }
    if (s < text.length && ws.hasMatch(text[s])) {
      return (start: c, end: c);
    }
    while (s > 0 && !ws.hasMatch(text[s - 1])) {
      s--;
    }
    while (e < text.length && !ws.hasMatch(text[e])) {
      e++;
    }
    return (start: s, end: e);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 900;

            final outputCard = _buildOutputCard(cs, isDark);
            final suggestionsBar = _buildSuggestionsBar(cs, isDark);
            final modeSegment = _buildModeSegment(cs);
            final activePanel = _buildActivePanel(cs, isDark);

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.manual,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          outputCard,
                          const SizedBox(height: 10),
                          suggestionsBar,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        modeSegment,
                        const SizedBox(height: 10),
                        Expanded(
                          child: SingleChildScrollView(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.manual,
                            child: activePanel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  outputCard,
                  const SizedBox(height: 8),
                  suggestionsBar,
                  const SizedBox(height: 8),
                  modeSegment,
                  const SizedBox(height: 8),
                  activePanel,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOutputCard(ColorScheme cs, bool isDark) {
    final Color cardBg = isDark ? cs.surfaceContainer : Colors.white;
    final Color borderColor = cs.primary.withValues(alpha: isDark ? 0.35 : 0.25);
    final Color subtleBorder = isDark
        ? cs.outlineVariant.withValues(alpha: 0.45)
        : const Color(0xFFDDE8E1);

    final String text = _outputCtrl.text;
    final int pos = _safeCaretOffset();
    final TextStyle outStyle =
        _arabiStyle(widget.outputFontSize, cs.onSurface, height: 1.5);
    final bool showSpotReview = _tabIndex != 2 && text.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.auto_fix_high_rounded, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Arabi-Malayalam Output (RTL)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: const Size(0, 36),
                ),
                onPressed: text.trim().isNotEmpty
                    ? () => _copyText(text, 'Arabi-Malayalam copied')
                    : null,
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 2),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: const Size(0, 36),
                  foregroundColor: cs.error,
                ),
                onPressed: (text.isNotEmpty ||
                        _manglishCtrl.text.isNotEmpty ||
                        _mlCtrl.text.isNotEmpty)
                    ? _clearAll
                    : null,
                icon: const Icon(Icons.clear_all_rounded, size: 16),
                label: const Text('Clear', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            key: _outputKey,
            decoration: BoxDecoration(
              color: isDark ? cs.surfaceContainerLowest : const Color(0xFFF9FCFA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subtleBorder),
            ),
            child: Stack(
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextField(
                    key: _outputFieldKey,
                    controller: _outputCtrl,
                    focusNode: _arabiFocusNode,
                    scrollController: _outputScrollCtrl,
                    keyboardType: TextInputType.none,
                    readOnly: _tabIndex != 2,
                    showCursor: _tabIndex == 2,
                    minLines: 1,
                    maxLines: 2,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: outStyle,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      hintText: 'അറബി-മലയാളം ഇവിടെ കാണാം...',
                      hintTextDirection: TextDirection.rtl,
                      hintStyle: _arabiStyle(
                        18,
                        cs.onSurfaceVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    onTap: _onTapOutput,
                    onChanged: (v) {
                      setState(() {
                        widget.onTextChanged?.call(v);
                        _refreshSuggestions();
                      });
                    },
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRect(
                      child: CustomPaint(
                        painter: _OutputCaretAndHighlightPainter(
                          repaint: Listenable.merge([
                            _outputCtrl,
                            _outputScrollCtrl,
                            _caretAnim,
                            _arabiFocusNode,
                          ]),
                          text: _outputCtrl.text,
                          caretOffsetIndex: pos,
                          style: outStyle,
                          scrollController: _outputScrollCtrl,
                          showCustomCaret: !_arabiFocusNode.hasFocus,
                          caretAnim: _caretAnim,
                          highlightColor: cs.primary.withValues(alpha: 0.13),
                          caretColor: cs.primary,
                          wordRangeResolver: _activeWordRange,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showSpotReview) ...[
            const SizedBox(height: 6),
            _buildSpotReviewStrip(cs, isDark, subtleBorder),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Cursor $pos/${text.length}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildArrowButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Forward (RTL ←)',
                    cs: cs,
                    isDark: isDark,
                    onTap: () => _moveCursor(1, 0),
                  ),
                  const SizedBox(width: 4),
                  _buildArrowButton(
                    icon: Icons.arrow_upward_rounded,
                    tooltip: 'Previous line',
                    cs: cs,
                    isDark: isDark,
                    onTap: () => _moveCursor(0, -1),
                  ),
                  const SizedBox(width: 4),
                  _buildArrowButton(
                    icon: Icons.arrow_downward_rounded,
                    tooltip: 'Next line',
                    cs: cs,
                    isDark: isDark,
                    onTap: () => _moveCursor(0, 1),
                  ),
                  const SizedBox(width: 4),
                  _buildArrowButton(
                    icon: Icons.arrow_forward_rounded,
                    tooltip: 'Back (RTL →)',
                    cs: cs,
                    isDark: isDark,
                    onTap: () => _moveCursor(-1, 0),
                  ),
                ],
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpotReviewStrip(
    ColorScheme cs,
    bool isDark,
    Color subtleBorder,
  ) {
    final String beforeTail = _anchorBefore.length > 18
        ? '…${_anchorBefore.substring(_anchorBefore.length - 18)}'
        : _anchorBefore;
    final String afterHead = _anchorAfter.length > 18
        ? '${_anchorAfter.substring(0, 18)}…'
        : _anchorAfter;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? cs.surfaceContainerHigh.withValues(alpha: 0.7)
            : cs.primaryContainer.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: subtleBorder, width: 0.9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.center_focus_strong_rounded,
                  size: 12, color: cs.primary),
              const SizedBox(width: 4),
              Text(
                'OUTPUT SPOT REVIEW',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.rtl,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (beforeTail.isNotEmpty)
                    Text(
                      beforeTail,
                      style: _arabiStyle(
                        16,
                        cs.onSurface.withValues(alpha: 0.65),
                        weight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: cs.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      _activeConvertedInsert.isNotEmpty
                          ? _activeConvertedInsert
                          : '|',
                      style: _arabiStyle(
                        16,
                        cs.primary,
                        weight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (afterHead.isNotEmpty)
                    Text(
                      afterHead,
                      style: _arabiStyle(
                        16,
                        cs.onSurface.withValues(alpha: 0.65),
                        weight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton({
    required IconData icon,
    required String tooltip,
    required ColorScheme cs,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark ? cs.surfaceContainerHigh : const Color(0xFFF2F6F3),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            width: 34,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(icon, size: 17, color: cs.onSurface),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsBar(ColorScheme cs, bool isDark) {
    return SizedBox(
      height: 44,
      child: _suggestions.isEmpty
          ? const SizedBox.shrink()
          : ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final item = _suggestions[index];
                final bool isLive = item.isLiveWord;
                final Color bg = isLive
                    ? cs.primary.withValues(alpha: isDark ? 0.24 : 0.12)
                    : (isDark ? cs.surfaceContainerHigh : Colors.white);
                final Color border = isLive
                    ? cs.primary.withValues(alpha: 0.5)
                    : cs.outlineVariant.withValues(alpha: 0.45);

                return Material(
                  color: bg,
                  borderRadius: BorderRadius.circular(11),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: () => _onSelectSuggestion(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.arabi,
                            textDirection: TextDirection.rtl,
                            style: _arabiStyle(
                              16.5,
                              isLive ? cs.primary : cs.onSurface,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.malayalam,
                            style: _mlStyle(
                              11,
                              cs.onSurfaceVariant,
                              weight: FontWeight.w600,
                              height: 1.2,
                            ),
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

  Widget _buildModeSegment(ColorScheme cs) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final bool compact = constraints.maxWidth < 380;
        final labelStyle = TextStyle(fontSize: compact ? 12 : 13);
        return SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<int>(
              value: 0,
              icon: compact
                  ? null
                  : const Icon(Icons.translate_rounded, size: 16),
              label: Text(
                'Manglish',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
            ButtonSegment<int>(
              value: 1,
              icon: compact
                  ? null
                  : const Icon(Icons.edit_note_rounded, size: 16),
              label: Text(
                'Malayalam',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
            ButtonSegment<int>(
              value: 2,
              icon: compact
                  ? null
                  : const Icon(Icons.keyboard_alt_outlined, size: 16),
              label: Text(
                'Keyboard',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
          ],
          selected: {_tabIndex},
          onSelectionChanged: (s) {
            if (s.isNotEmpty) _onModeChanged(s.first);
          },
        );
      },
    );
  }

  Widget _buildActivePanel(ColorScheme cs, bool isDark) {
    if (_tabIndex == 0) {
      return _buildManglishPanel(cs, isDark);
    }
    if (_tabIndex == 1) {
      return _buildMalayalamPanel(cs, isDark);
    }
    return ArabiKeyboard(
      isDarkUi: isDark,
      onKey: _handleKeyboardKey,
      onBackspace: _handleKeyboardBackspace,
      onSpace: () => _handleKeyboardKey(' '),
      onReturn: () => _handleKeyboardKey('\n'),
    );
  }

  Widget _buildManglishPanel(ColorScheme cs, bool isDark) {
    final Color cardBg = isDark ? cs.surfaceContainer : Colors.white;
    final Color border = isDark
        ? cs.outlineVariant.withValues(alpha: 0.45)
        : const Color(0xFFDDE8E1);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: _manglishFieldKey,
            controller: _manglishCtrl,
            focusNode: _manglishFocus,
            minLines: 2,
            maxLines: 5,
            textDirection: TextDirection.ltr,
            style: TextStyle(fontSize: 15.5, color: cs.onSurface, height: 1.45),
            decoration: InputDecoration(
              hintText: 'Type Manglish (e.g. assalamu alaikum, ente keralam)...',
              hintStyle: TextStyle(
                fontSize: 13.5,
                color: cs.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: border),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
            onChanged: _handleManglishChanged,
          ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                color: isDark
                    ? cs.surfaceContainerHigh
                    : const Color(0xFFF2F8F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MALAYALAM PREVIEW',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _malayalamPreview.isNotEmpty
                              ? _malayalamPreview
                              : 'മലയാളം പ്രിവ്യൂ ഇവിടെ കാണാം...',
                          style: _mlStyle(
                            15.5,
                            _malayalamPreview.isNotEmpty
                                ? cs.onSurface
                                : cs.onSurfaceVariant.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy Malayalam Preview',
                    onPressed: _malayalamPreview.trim().isNotEmpty
                        ? () => _copyText(
                              _malayalamPreview,
                              'Malayalam preview copied',
                            )
                        : null,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: isDark ? cs.surfaceContainerLow : const Color(0xFFFAFCFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () =>
                        setState(() => _showTypingGuide = !_showTypingGuide),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: 16,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Typing Guide (Manglish Phonetics)',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          Icon(
                            _showTypingGuide
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 20,
                            color: cs.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showTypingGuide)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Text(
                        'Vowels: a അ · aa/A ആ · i ഇ · ee/ii/I ഈ · u ഉ · oo/uu/U ഊ · e എ · ae/E ഏ · ai ഐ · o ഒ · O ഓ · au/ou ഔ\n'
                        'Aspirates: kh ഖ · gh ഘ · ch ച · chh ഛ · jh ഝ · Th ഠ · Dh ഢ · th ത · dh ധ · ph ഫ · bh ഭ\n'
                        'Retroflex & Specials: T ട · D ഡ · N ണ · L ള · R റ · zh ഴ · nj ഞ · ng ങ · ntr ന്റ · ksh ക്ഷ · H ഃ\n'
                        'Tip: Double consonants for shadda (kk, pp, mm, ll, tt → റ്റ).',
                        style: _mlStyle(12, cs.onSurfaceVariant, height: 1.55),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildMalayalamPanel(ColorScheme cs, bool isDark) {
    final Color cardBg = isDark ? cs.surfaceContainer : Colors.white;
    final Color border = isDark
        ? cs.outlineVariant.withValues(alpha: 0.45)
        : const Color(0xFFDDE8E1);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Direct Malayalam Input',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: _mlFieldKey,
            controller: _mlCtrl,
            focusNode: _mlFocus,
            minLines: 4,
            maxLines: 8,
            textDirection: TextDirection.ltr,
            style: _mlStyle(16, cs.onSurface),
            decoration: InputDecoration(
              hintText: 'മലയാളം നേരിട്ട് ടൈപ്പ് ചെയ്യുകയോ പേസ്റ്റ് ചെയ്യുകയോ ചെയ്യുക...',
              hintStyle: _mlStyle(
                14,
                cs.onSurfaceVariant.withValues(alpha: 0.65),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: border),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
            onChanged: _handleMalayalamChanged,
          ),
        ],
      ),
    );
  }
}

class _OutputCaretAndHighlightPainter extends CustomPainter {
  final String text;
  final int caretOffsetIndex;
  final TextStyle style;
  final ScrollController scrollController;
  final bool showCustomCaret;
  final Animation<double> caretAnim;
  final Color highlightColor;
  final Color caretColor;
  final ({int start, int end}) Function(String text, int caret)
      wordRangeResolver;

  _OutputCaretAndHighlightPainter({
    required super.repaint,
    required this.text,
    required this.caretOffsetIndex,
    required this.style,
    required this.scrollController,
    required this.showCustomCaret,
    required this.caretAnim,
    required this.highlightColor,
    required this.caretColor,
    required this.wordRangeResolver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double hPad = 12.0;
    const double vPad = 10.0;
    final double contentWidth = math.max(1.0, size.width - hPad * 2);
    final double scrollY =
        scrollController.hasClients ? scrollController.offset : 0.0;

    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    )..layout(minWidth: contentWidth, maxWidth: contentWidth);

    final int clampedCaret = caretOffsetIndex.clamp(0, text.length);

    if (text.isNotEmpty) {
      final range = wordRangeResolver(text, clampedCaret);
      if (range.end > range.start) {
        final boxes = painter.getBoxesForSelection(
          TextSelection(baseOffset: range.start, extentOffset: range.end),
        );
        final Paint hlPaint = Paint()..color = highlightColor;
        for (final box in boxes) {
          final rect = Rect.fromLTRB(
            box.left + hPad - 2,
            box.top + vPad - scrollY,
            box.right + hPad + 2,
            box.bottom + vPad - scrollY,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(5)),
            hlPaint,
          );
        }
      }
    }

    final double caretOpacity = caretAnim.value;
    if (showCustomCaret && caretOpacity > 0.25) {
      final Offset caretOffset = painter.getOffsetForCaret(
        TextPosition(offset: clampedCaret),
        Rect.zero,
      );
      final double lineH = painter.preferredLineHeight;
      final double x = (caretOffset.dx + hPad).clamp(hPad, size.width - hPad);
      final double yTop = caretOffset.dy + vPad - scrollY + 2;
      final double yBottom = yTop + math.max(14.0, lineH - 4);

      final Paint caretPaint = Paint()
        ..color = caretColor.withValues(alpha: caretOpacity)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(x, yTop), Offset(x, yBottom), caretPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OutputCaretAndHighlightPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.caretOffsetIndex != caretOffsetIndex ||
        oldDelegate.style != style ||
        oldDelegate.showCustomCaret != showCustomCaret ||
        oldDelegate.caretAnim != caretAnim ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.caretColor != caretColor;
  }
}
