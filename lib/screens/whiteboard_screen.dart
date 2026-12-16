import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../providers/quran_providers.dart';
import '../providers/tv_annotation_provider.dart';
import '../services/arabic_harakat_helper.dart';
import '../services/digital_ink_service.dart';
import '../services/export_service.dart';
import '../services/unified_card_export.dart';
import '../services/whiteboard_intelligence.dart';
import '../services/whiteboard_storage_service.dart';
import '../widgets/tv_mode_widgets.dart';
import '../widgets/web_pwa_widgets.dart';
import '../widgets/whiteboard_harakat_keypad.dart';

enum _WhiteboardMode { handwriteToText, freehandDraw, eraser }

enum _BoardExportAction { savePng, sharePng, copyText, shareText }

enum _NotebookListKind { none, numbered, bullet }

class _BoardStroke {
  final List<Offset> points;
  final Color color;
  final double width;

  const _BoardStroke({
    required this.points,
    required this.color,
    required this.width,
  });

  _BoardStroke copyWith({
    List<Offset>? points,
    Color? color,
    double? width,
  }) {
    return _BoardStroke(
      points: points ?? this.points,
      color: color ?? this.color,
      width: width ?? this.width,
    );
  }
}

class _NotebookSpan {
  final String text;
  final WhiteboardLanguage language;
  final double fontSize;
  final Color color;
  final bool isBold;

  const _NotebookSpan({
    required this.text,
    required this.language,
    required this.fontSize,
    required this.color,
    this.isBold = true,
  });

  _NotebookSpan copyWith({
    String? text,
    WhiteboardLanguage? language,
    double? fontSize,
    Color? color,
    bool? isBold,
  }) {
    return _NotebookSpan(
      text: text ?? this.text,
      language: language ?? this.language,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      isBold: isBold ?? this.isBold,
    );
  }
}

class _NotebookLine {
  final String id;
  final int indentLevel;
  final _NotebookListKind listKind;
  final int listNumber;
  final WhiteboardLanguage primaryLanguage;
  final TextAlign? textAlign;
  final List<_NotebookSpan> spans;

  const _NotebookLine({
    required this.id,
    this.indentLevel = 0,
    this.listKind = _NotebookListKind.none,
    this.listNumber = 1,
    required this.primaryLanguage,
    this.textAlign,
    this.spans = const [],
  });

  bool get isEmptyText => spans.every((s) => s.text.isEmpty);

  String get plainText => spans.map((s) => s.text).join();

  double get displayFontSize =>
      spans.isNotEmpty ? spans.last.fontSize : 38.0;

  bool get isBold => spans.isNotEmpty ? spans.last.isBold : true;

  TextAlign get effectiveTextAlign =>
      textAlign ?? (primaryLanguage.isRtl ? TextAlign.right : TextAlign.left);

  Color displayColor(Color fallback) =>
      spans.isNotEmpty ? spans.last.color : fallback;

  _NotebookLine copyWith({
    int? indentLevel,
    _NotebookListKind? listKind,
    int? listNumber,
    WhiteboardLanguage? primaryLanguage,
    TextAlign? textAlign,
    bool clearTextAlign = false,
    List<_NotebookSpan>? spans,
  }) {
    return _NotebookLine(
      id: id,
      indentLevel: indentLevel ?? this.indentLevel,
      listKind: listKind ?? this.listKind,
      listNumber: listNumber ?? this.listNumber,
      primaryLanguage: primaryLanguage ?? this.primaryLanguage,
      textAlign: clearTextAlign ? null : (textAlign ?? this.textAlign),
      spans: spans ?? this.spans,
    );
  }
}

class _MeasuredLineLayout {
  final int index;
  final double y;
  final double padLeft;
  final double padRight;
  final double maxWidth;
  final double height;
  final Rect tightRect;

  const _MeasuredLineLayout({
    required this.index,
    required this.y,
    required this.padLeft,
    required this.padRight,
    required this.maxWidth,
    required this.height,
    required this.tightRect,
  });
}

class _LastConversionTarget {
  final int lineIndex;
  final int spanIndex;
  final int startOffset;
  final int length;

  const _LastConversionTarget({
    required this.lineIndex,
    required this.spanIndex,
    required this.startOffset,
    required this.length,
  });
}

class _BoardSnapshot {
  final List<_BoardStroke> strokes;
  final List<_NotebookLine> lines;
  final int appendLineIndex;
  final List<_PendingStroke> pendingHandwriting;
  final int cursorClusterIndex;

  const _BoardSnapshot({
    required this.strokes,
    required this.lines,
    required this.appendLineIndex,
    this.pendingHandwriting = const [],
    this.cursorClusterIndex = 0,
  });
}

class _PendingStroke {
  final List<Offset> offsets;
  final List<InkPoint> inkPoints;

  const _PendingStroke({
    required this.offsets,
    required this.inkPoints,
  });

  _PendingStroke copyWith({
    List<Offset>? offsets,
    List<InkPoint>? inkPoints,
  }) {
    return _PendingStroke(
      offsets: offsets ?? this.offsets,
      inkPoints: inkPoints ?? this.inkPoints,
    );
  }
}

class WhiteboardScreen extends ConsumerStatefulWidget {
  final String? initialText;
  final WhiteboardLanguage? initialLanguage;

  const WhiteboardScreen({
    super.key,
    this.initialText,
    this.initialLanguage,
  });

  @override
  ConsumerState<WhiteboardScreen> createState() => _WhiteboardScreenState();
}

class _WhiteboardScreenState extends ConsumerState<WhiteboardScreen> {
  static const List<Color> _lightBoardColors = [
    Color(0xFF111827), // Deep Ink
    Color(0xFF047857), // Emerald
    Color(0xFFDC2626), // Crimson
    Color(0xFF1D4ED8), // Royal Blue
    Color(0xFFB45309), // Warm Amber
  ];

  static const List<Color> _darkBoardColors = [
    Color(0xFFF8FAFC), // Chalk White
    Color(0xFF34D399), // Mint Emerald
    Color(0xFFFACC15), // Gold Yellow
    Color(0xFFFB7185), // Coral Pink
    Color(0xFF38BDF8), // Sky Blue
  ];

  static const List<double> _fontSizePresets = [20, 26, 34, 42, 54, 68, 84];
  static const List<double> _strokeWidths = [2.2, 3.8, 6.8];

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int> _popoverRevision = ValueNotifier<int>(0);
  late final DigitalInkBridge _inkBridge;

  late _WhiteboardMode _mode;
  WhiteboardLanguage _language = WhiteboardLanguage.arabiMalayalam;
  double _selectedFontSize = 38.0;
  double _strokeWidth = 3.8;
  Color _inkColor = _lightBoardColors.first;
  bool _isBold = true;
  TextAlign? _activeTextAlign;
  bool _darkBoard = false;
  bool _showGrid = true;
  bool _showHarakatPad = false;
  bool _showSmartBar = false;
  bool _autoConvertEnabled = true;
  Timer? _autoConvertTimer;
  final TextEditingController _phoneticCtrl = TextEditingController();
  Offset? _floatingKbOffset;
  int _floatingKbSizeLevel = 1; // 0 = S, 1 = M, 2 = L
  double _floatingKbWidthDelta = 0.0;
  bool _floatingKbMinimized = false;
  int _cursorClusterIndex = 0;

  List<_BoardStroke> _strokes = const [];
  _BoardStroke? _activeStroke;

  List<_PendingStroke> _pendingHandwriting = const [];
  _PendingStroke? _activePendingStroke;
  bool _isRecognizing = false;

  int? _activePointerId;
  Offset? _pointerDownPos;
  double _pointerMaxTravelSq = 0.0;
  int? _pointerTapLineCandidateIdx;

  List<_NotebookLine> _lines = const [];
  // Tracks where sequential handwriting / text / Enter / Tab continues.
  int _appendLineIndex = 0;
  // Purely visual/edit selection when tapping an existing line cleanly.
  int? _selectedLineIndex;
  List<String> _lastCandidates = const [];
  _LastConversionTarget? _lastConversionTarget;

  final List<_BoardSnapshot> _undoStack = [];
  final List<_BoardSnapshot> _redoStack = [];

  Size _viewportSize = const Size(800, 500);
  double _extraBottomSpace = 0.0;
  bool _isSavingPng = false;
  int _lineIdCounter = 0;
  String? _currentSavedNoteId;
  String? _currentSavedNoteTitle;
  late bool _showGallery;
  List<SavedWhiteboardNote> _galleryNotes = const [];
  bool _isLoadingGallery = false;

  @override
  void initState() {
    super.initState();
    _inkBridge = createDigitalInkBridge();
    _mode = _inkBridge.isRecognitionSupported
        ? _WhiteboardMode.handwriteToText
        : _WhiteboardMode.freehandDraw;
    final initialSeed = (widget.initialText ?? '').trim();
    _showGallery = initialSeed.isEmpty;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final initialBoardLang =
          widget.initialLanguage ?? WhiteboardLanguage.arabiMalayalam;
      final seedText = (widget.initialText ?? '').trim();
      _bumpState(() {
        _language = initialBoardLang;
        _showHarakatPad = false;
      });
      if (seedText.isNotEmpty) {
        _appendTextToNotebook(
          seedText,
          initialBoardLang,
          joinWithSpace: false,
        );
      }
      unawaited(_refreshGalleryNotes());
    });
  }

  @override
  void dispose() {
    _autoConvertTimer?.cancel();
    _phoneticCtrl.dispose();
    _scrollController.dispose();
    _popoverRevision.dispose();
    unawaited(_inkBridge.dispose());
    super.dispose();
  }

  void _bumpState(VoidCallback fn) {
    setState(fn);
    _popoverRevision.value++;
  }

  List<Color> get _activePalette =>
      _darkBoard ? _darkBoardColors : _lightBoardColors;

  bool get _hasAnyContent =>
      _strokes.isNotEmpty ||
      _lines.isNotEmpty ||
      _pendingHandwriting.isNotEmpty ||
      _activeStroke != null ||
      _activePendingStroke != null;

  _NotebookLine? get _formattingTargetLine {
    final int idx = _selectedLineIndex ?? _appendLineIndex;
    if (idx >= 0 && idx < _lines.length) {
      return _lines[idx];
    }
    return null;
  }

  _BoardSnapshot _captureSnapshot() {
    return _BoardSnapshot(
      strokes: List<_BoardStroke>.from(_strokes),
      lines: _lines
          .map(
            (l) => l.copyWith(spans: List<_NotebookSpan>.from(l.spans)),
          )
          .toList(),
      appendLineIndex: _appendLineIndex,
      pendingHandwriting: List<_PendingStroke>.from(_pendingHandwriting),
      cursorClusterIndex: _cursorClusterIndex,
    );
  }

  void _pushUndoSnapshot({bool clearRedo = true}) {
    _undoStack.add(_captureSnapshot());
    if (_undoStack.length > 80) {
      _undoStack.removeAt(0);
    }
    if (clearRedo) {
      _redoStack.clear();
    }
  }

  void _restoreSnapshot(_BoardSnapshot snap) {
    _bumpState(() {
      _strokes = snap.strokes;
      _lines = snap.lines;
      _appendLineIndex = _lines.isEmpty
          ? 0
          : snap.appendLineIndex.clamp(0, _lines.length - 1);
      _pendingHandwriting = snap.pendingHandwriting;
      _cursorClusterIndex = snap.cursorClusterIndex;
      _selectedLineIndex = null;
      _activeStroke = null;
      _activePendingStroke = null;
      _lastCandidates = const [];
      _lastConversionTarget = null;
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_captureSnapshot());
    if (_redoStack.length > 80) {
      _redoStack.removeAt(0);
    }
    final prev = _undoStack.removeLast();
    _restoreSnapshot(prev);
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_captureSnapshot());
    if (_undoStack.length > 80) {
      _undoStack.removeAt(0);
    }
    final next = _redoStack.removeLast();
    _restoreSnapshot(next);
  }

  Future<void> _confirmClearBoard(AppStrings t) async {
    if (!_hasAnyContent) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.clearLabel),
        content: Text(t.whiteboardClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.closeLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.clearLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _pushUndoSnapshot();
    _bumpState(() {
      _strokes = const [];
      _lines = const [];
      _appendLineIndex = 0;
      _selectedLineIndex = null;
      _cursorClusterIndex = 0;
      _pendingHandwriting = const [];
      _activeStroke = null;
      _activePendingStroke = null;
      _lastCandidates = const [];
      _lastConversionTarget = null;
      _extraBottomSpace = 0.0;
      _currentSavedNoteId = null;
      _currentSavedNoteTitle = null;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0.0);
    }
  }

  List<SavedWhiteboardLine> _serializeLinesForStorage() {
    return _lines
        .map(
          (line) => SavedWhiteboardLine(
            id: line.id,
            indentLevel: line.indentLevel,
            listKind: line.listKind.name,
            listNumber: line.listNumber,
            primaryLanguage: line.primaryLanguage.name,
            textAlign: line.textAlign?.name,
            spans: line.spans
                .map(
                  (s) => SavedWhiteboardSpan(
                    text: s.text,
                    language: s.language.name,
                    fontSize: s.fontSize,
                    colorValue: s.color.toARGB32(),
                    isBold: s.isBold,
                  ),
                )
                .toList(),
          ),
        )
        .toList();
  }

  List<SavedWhiteboardStroke> _serializeStrokesForStorage() {
    return _strokes
        .map(
          (st) => SavedWhiteboardStroke(
            points: st.points.map((p) => [p.dx, p.dy]).toList(),
            colorValue: st.color.toARGB32(),
            width: st.width,
          ),
        )
        .toList();
  }

  _NotebookListKind _parseListKind(String raw) {
    for (final kind in _NotebookListKind.values) {
      if (kind.name == raw) return kind;
    }
    return _NotebookListKind.none;
  }

  TextAlign? _parseTextAlign(String? raw) {
    if (raw == null) return null;
    for (final a in TextAlign.values) {
      if (a.name == raw) return a;
    }
    return null;
  }

  void _hydrateFromSavedNote(SavedWhiteboardNote note, AppStrings t) {
    _pushUndoSnapshot();
    final nextLang = WhiteboardStorageService.parseLanguage(note.activeLanguage);
    final hydratedLines = note.lines.map((sl) {
      final lineLang = WhiteboardStorageService.parseLanguage(sl.primaryLanguage);
      return _NotebookLine(
        id: _nextLineId(),
        indentLevel: sl.indentLevel,
        listKind: _parseListKind(sl.listKind),
        listNumber: sl.listNumber,
        primaryLanguage: lineLang,
        textAlign: _parseTextAlign(sl.textAlign),
        spans: sl.spans
            .map(
              (sp) => _NotebookSpan(
                text: sp.text,
                language: WhiteboardStorageService.parseLanguage(sp.language),
                fontSize: sp.fontSize,
                color: Color(sp.colorValue),
                isBold: sp.isBold,
              ),
            )
            .toList(),
      );
    }).toList();

    final hydratedStrokes = note.strokes
        .where((st) => st.points.isNotEmpty)
        .map(
          (st) => _BoardStroke(
            points: st.points
                .map((p) => Offset(p[0], p[1]))
                .toList(),
            color: Color(st.colorValue),
            width: st.width,
          ),
        )
        .toList();

    _bumpState(() {
      _language = nextLang;
      _darkBoard = note.darkBoard;
      _showGrid = note.showGrid;
      _inkColor = note.darkBoard
          ? _darkBoardColors.first
          : _lightBoardColors.first;
      _lines = hydratedLines;
      _strokes = hydratedStrokes;
      _appendLineIndex =
          hydratedLines.isEmpty ? 0 : hydratedLines.length - 1;
      _selectedLineIndex = null;
      _cursorClusterIndex = 0;
      _pendingHandwriting = const [];
      _activeStroke = null;
      _activePendingStroke = null;
      _lastCandidates = const [];
      _lastConversionTarget = null;
      _floatingKbMinimized = false;
      if (!nextLang.isRtl) {
        _showHarakatPad = false;
      }
      _currentSavedNoteId = note.id;
      _currentSavedNoteTitle = note.title;
      _showGallery = false;
    });

    showTopForegroundNotice(
      context,
      message: '${t.whiteboardLoadedSuccess}: ${note.title}',
      textDirection: t.textDirection,
      icon: Icons.folder_open_rounded,
    );
  }

  Future<void> _openSaveNoteDialog(AppStrings t) async {
    final existing = await WhiteboardStorageService.loadNotes();
    if (!mounted) return;
    final nextUntitled = WhiteboardStorageService.nextUntitledTitle(existing);
    final bool hasLoadedNote = _currentSavedNoteId != null;
    final ctrl = TextEditingController(text: _currentSavedNoteTitle ?? '');

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.whiteboardSaveDialogTitle),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) =>
              Navigator.pop(ctx, hasLoadedNote ? 'update' : 'new'),
          decoration: InputDecoration(
            labelText: t.whiteboardNoteNameLabel,
            hintText: nextUntitled,
            helperText: t.whiteboardNoteNameHint,
            helperMaxLines: 2,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.closeLabel),
          ),
          if (hasLoadedNote)
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'new'),
              child: Text(t.whiteboardSaveAsNewBtn),
            ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, hasLoadedNote ? 'update' : 'new'),
            child: Text(
              hasLoadedNote
                  ? t.whiteboardUpdateCurrentBtn
                  : t.whiteboardSaveLabel,
            ),
          ),
        ],
      ),
    );
    final rawTitle = ctrl.text;
    ctrl.dispose();
    if (!mounted || action == null) return;

    final serializedLines = _serializeLinesForStorage();
    final serializedStrokes = _serializeStrokesForStorage();

    if (action == 'update' && _currentSavedNoteId != null) {
      final updated = await WhiteboardStorageService.updateNote(
        id: _currentSavedNoteId!,
        rawTitle: rawTitle,
        activeLanguage: _language,
        darkBoard: _darkBoard,
        showGrid: _showGrid,
        lines: serializedLines,
        strokes: serializedStrokes,
      );
      if (!mounted) return;
      _bumpState(() {
        _currentSavedNoteId = updated.id;
        _currentSavedNoteTitle = updated.title;
      });
      showTopForegroundNotice(
        context,
        message: '${t.whiteboardUpdatedSuccess}: ${updated.title}',
        textDirection: t.textDirection,
        icon: Icons.check_circle_rounded,
      );
    } else {
      final String titleForNew = (action == 'new' &&
              hasLoadedNote &&
              rawTitle.trim() == (_currentSavedNoteTitle ?? '').trim())
          ? ''
          : rawTitle;
      final saved = await WhiteboardStorageService.saveNewNote(
        rawTitle: titleForNew,
        activeLanguage: _language,
        darkBoard: _darkBoard,
        showGrid: _showGrid,
        lines: serializedLines,
        strokes: serializedStrokes,
      );
      if (!mounted) return;
      _bumpState(() {
        _currentSavedNoteId = saved.id;
        _currentSavedNoteTitle = saved.title;
      });
      showTopForegroundNotice(
        context,
        message: '${t.whiteboardSavedSuccess}: ${saved.title}',
        textDirection: t.textDirection,
        icon: Icons.save_rounded,
      );
    }
  }

  String _formatSavedTimestamp(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$mm-$dd $hh:$min';
  }

  Future<void> _refreshGalleryNotes() async {
    if (mounted) {
      setState(() => _isLoadingGallery = true);
    }
    final notes = await WhiteboardStorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _galleryNotes = notes;
      _isLoadingGallery = false;
    });
  }

  void _openNewBoard() {
    _autoConvertTimer?.cancel();
    _bumpState(() {
      _lines = const [];
      _strokes = const [];
      _pendingHandwriting = const [];
      _activeStroke = null;
      _activePendingStroke = null;
      _lastCandidates = const [];
      _lastConversionTarget = null;
      _undoStack.clear();
      _redoStack.clear();
      _appendLineIndex = 0;
      _selectedLineIndex = null;
      _cursorClusterIndex = 0;
      _darkBoard = false;
      _showGrid = true;
      _inkColor = _lightBoardColors.first;
      _language = WhiteboardLanguage.arabiMalayalam;
      _floatingKbMinimized = false;
      _showHarakatPad = false;
      _currentSavedNoteId = null;
      _currentSavedNoteTitle = null;
      _showGallery = false;
    });
  }

  void _returnToGallery() {
    _autoConvertTimer?.cancel();
    _bumpState(() {
      _showGallery = true;
    });
    unawaited(_refreshGalleryNotes());
  }

  Future<void> _promptRenameGalleryNote(
    SavedWhiteboardNote note,
    AppStrings t,
  ) async {
    final rCtrl = TextEditingController(text: note.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(t.whiteboardRenameLabel),
        content: TextField(
          controller: rCtrl,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => Navigator.pop(dCtx, rCtrl.text),
          decoration: InputDecoration(
            labelText: t.whiteboardNoteNameLabel,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: Text(t.closeLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dCtx, rCtrl.text),
            child: Text(t.done),
          ),
        ],
      ),
    );
    rCtrl.dispose();
    if (newTitle == null || newTitle.trim().isEmpty) return;
    final updatedList = await WhiteboardStorageService.renameNote(
      id: note.id,
      newTitle: newTitle,
    );
    if (!mounted) return;
    setState(() {
      _galleryNotes = updatedList;
      if (_currentSavedNoteId == note.id) {
        _currentSavedNoteTitle = newTitle.trim();
      }
    });
  }

  Future<void> _deleteGalleryNote(
    SavedWhiteboardNote note,
    AppStrings t,
  ) async {
    final updatedList = await WhiteboardStorageService.deleteNote(note.id);
    if (!mounted) return;
    setState(() {
      _galleryNotes = updatedList;
      if (_currentSavedNoteId == note.id) {
        _currentSavedNoteId = null;
        _currentSavedNoteTitle = null;
      }
    });
    showTopForegroundNotice(
      context,
      message: t.whiteboardDeletedSuccess,
      textDirection: t.textDirection,
      icon: Icons.delete_rounded,
    );
  }

  Widget _buildGalleryView(
    AppStrings t,
    ColorScheme cs,
    bool isDarkUi,
  ) {
    final Color pageBg =
        isDarkUi ? const Color(0xFF0A0D0C) : const Color(0xFFF7FAF8);
    final Color cardBg =
        isDarkUi ? const Color(0xFF141A17) : Colors.white;
    final Color cardBorder = cs.outlineVariant.withValues(alpha: 0.52);

    return Container(
      color: pageBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.whiteboardGallerySubtitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isLoadingGallery)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 255,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.84,
              ),
              itemCount: 1 + _galleryNotes.length,
              itemBuilder: (ctx, index) {
                if (index == 0) {
                  return Material(
                    color: cs.primaryContainer.withValues(
                      alpha: isDarkUi ? 0.20 : 0.34,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: cs.primary.withValues(alpha: 0.55),
                        width: 1.6,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: _openNewBoard,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: cs.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                size: 30,
                                color: cs.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              t.whiteboardNewBoardLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final note = _galleryNotes[index - 1];
                final lang = WhiteboardStorageService.parseLanguage(
                  note.activeLanguage,
                );
                return Material(
                  color: cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: cardBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _hydrateFromSavedNote(note, t),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: CustomPaint(
                                painter: _SavedNoteThumbnailPainter(
                                  note: note,
                                  textStyleResolver: (l, sz, col, bold) =>
                                      _textStyleFor(
                                    l,
                                    sz,
                                    col,
                                    isBold: bold,
                                  ),
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      note.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${lang.nativeLabel} · ${_formatSavedTimestamp(note.updatedAtMs)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: t.whiteboardRenameLabel,
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 17,
                                  color: cs.onSurfaceVariant,
                                ),
                                onPressed: () => unawaited(
                                  _promptRenameGalleryNote(note, t),
                                ),
                              ),
                              IconButton(
                                tooltip: t.whiteboardDeleteLabel,
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 17,
                                  color: cs.error,
                                ),
                                onPressed: () => unawaited(
                                  _deleteGalleryNote(note, t),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _stepFontSize(double delta) {
    final next = (_selectedFontSize + delta).clamp(18.0, 96.0);
    _setFontSize(next);
  }

  void _setFontSize(double next) {
    final clamped = next.clamp(18.0, 96.0);
    _bumpState(() {
      _selectedFontSize = clamped;
      final selIdx = _selectedLineIndex;
      if (selIdx != null && selIdx >= 0 && selIdx < _lines.length) {
        _pushUndoSnapshot();
        final updatedLines = List<_NotebookLine>.from(_lines);
        final line = updatedLines[selIdx];
        updatedLines[selIdx] = line.copyWith(
          spans: line.spans.map((s) => s.copyWith(fontSize: clamped)).toList(),
        );
        _lines = updatedLines;
      }
    });
  }

  void _selectInkColor(Color color) {
    _bumpState(() {
      _inkColor = color;
      if (_mode == _WhiteboardMode.eraser) {
        _mode = _inkBridge.isRecognitionSupported
            ? _WhiteboardMode.handwriteToText
            : _WhiteboardMode.freehandDraw;
      }
      final selIdx = _selectedLineIndex;
      if (selIdx != null && selIdx >= 0 && selIdx < _lines.length) {
        _pushUndoSnapshot();
        final updatedLines = List<_NotebookLine>.from(_lines);
        final line = updatedLines[selIdx];
        updatedLines[selIdx] = line.copyWith(
          spans: line.spans.map((s) => s.copyWith(color: color)).toList(),
        );
        _lines = updatedLines;
      }
    });
  }

  void _cycleStrokeWidth() {
    _bumpState(() {
      if (_strokeWidth < 3.0) {
        _strokeWidth = _strokeWidths[1];
      } else if (_strokeWidth < 5.2) {
        _strokeWidth = _strokeWidths[2];
      } else {
        _strokeWidth = _strokeWidths[0];
      }
    });
  }

  void _toggleDarkBoard(bool nextDark) {
    if (_darkBoard == nextDark) return;
    _bumpState(() {
      _darkBoard = nextDark;
      final oldDefault =
          nextDark ? _lightBoardColors.first : _darkBoardColors.first;
      final newDefault =
          nextDark ? _darkBoardColors.first : _lightBoardColors.first;
      if (_inkColor.toARGB32() == oldDefault.toARGB32()) {
        _inkColor = newDefault;
      }
      _lines = _lines.map((line) {
        return line.copyWith(
          spans: line.spans.map((s) {
            if (s.color.toARGB32() == oldDefault.toARGB32()) {
              return s.copyWith(color: newDefault);
            }
            return s;
          }).toList(),
        );
      }).toList();
      _strokes = _strokes.map((st) {
        if (st.color.toARGB32() == oldDefault.toARGB32()) {
          return st.copyWith(color: newDefault);
        }
        return st;
      }).toList();
    });
  }

  void _onLanguageSelected(WhiteboardLanguage lang) {
    _bumpState(() {
      _language = lang;
      _lastCandidates = const [];
      _lastConversionTarget = null;
      _floatingKbMinimized = false;
      if (!lang.isRtl) {
        _showHarakatPad = false;
      }
    });
  }

  void _toggleBold() {
    _bumpState(() {
      _isBold = !_isBold;
      final selIdx = _selectedLineIndex;
      if (selIdx != null && selIdx >= 0 && selIdx < _lines.length) {
        _pushUndoSnapshot();
        final updatedLines = List<_NotebookLine>.from(_lines);
        final line = updatedLines[selIdx];
        updatedLines[selIdx] = line.copyWith(
          spans: line.spans.map((s) => s.copyWith(isBold: _isBold)).toList(),
        );
        _lines = updatedLines;
      }
    });
  }

  void _setTextAlignment(TextAlign align) {
    _bumpState(() {
      _activeTextAlign = align;
      final selIdx = _selectedLineIndex;
      if (selIdx != null && selIdx >= 0 && selIdx < _lines.length) {
        _pushUndoSnapshot();
        final updatedLines = List<_NotebookLine>.from(_lines);
        updatedLines[selIdx] = updatedLines[selIdx].copyWith(textAlign: align);
        _lines = updatedLines;
      }
    });
  }

  void _applyAutoHarakat({int? targetLineIdx}) {
    final t = ref.read(stringsProvider);
    if (_lines.isEmpty) {
      showTopForegroundNotice(
        context,
        message: t.whiteboardEmptyHint,
        textDirection: t.textDirection,
        icon: Icons.auto_fix_high_rounded,
      );
      return;
    }
    final int idx =
        (targetLineIdx ?? _selectedLineIndex ?? _appendLineIndex)
            .clamp(0, _lines.length - 1);
    final line = _lines[idx];
    if (line.plainText.trim().isEmpty) return;

    _pushUndoSnapshot();
    final updatedLines = List<_NotebookLine>.from(_lines);
    final bool isAm = line.primaryLanguage == WhiteboardLanguage.arabiMalayalam ||
        _language == WhiteboardLanguage.arabiMalayalam;

    if (line.spans.length <= 1) {
      final vocalized = AutoHarakatEngine.vocalize(
        line.plainText,
        isArabiMalayalam: isAm,
      );
      final base = line.spans.isNotEmpty
          ? line.spans.first
          : _NotebookSpan(
              text: vocalized,
              language: line.primaryLanguage,
              fontSize: _selectedFontSize,
              color: _inkColor,
              isBold: _isBold,
            );
      updatedLines[idx] = line.copyWith(
        spans: [base.copyWith(text: vocalized)],
      );
    } else {
      updatedLines[idx] = line.copyWith(
        spans: line.spans
            .map(
              (s) => s.copyWith(
                text: AutoHarakatEngine.vocalize(
                  s.text,
                  isArabiMalayalam:
                      s.language == WhiteboardLanguage.arabiMalayalam || isAm,
                ),
              ),
            )
            .toList(),
      );
    }

    final clusters = ArabicHarakatHelper.splitIntoClusters(
      updatedLines[idx].plainText,
    );
    _bumpState(() {
      _lines = updatedLines;
      _cursorClusterIndex =
          clusters.isEmpty ? 0 : (clusters.length - 1);
    });
    showTopForegroundNotice(
      context,
      message: t.whiteboardAutoHarakatApplied,
      textDirection: t.textDirection,
      icon: Icons.auto_fix_high_rounded,
    );
  }

  void _insertPhoneticResult() {
    final raw = _phoneticCtrl.text.trim();
    if (raw.isEmpty) return;
    final res = WhiteboardIntelligence.convertPhonetic(raw);
    final toAdd = _language == WhiteboardLanguage.malayalam
        ? res.malayalam
        : res.arabiMalayalam;
    if (toAdd.isEmpty) return;
    _appendTextToNotebook(toAdd, _language, joinWithSpace: true);
    _phoneticCtrl.clear();
  }

  String _nextLineId() => 'nb_line_${++_lineIdCounter}';

  List<_NotebookLine> _renumberContiguousLists(List<_NotebookLine> input) {
    final out = List<_NotebookLine>.from(input);
    int counter = 0;
    int? activeIndent;
    for (int i = 0; i < out.length; i++) {
      final line = out[i];
      if (line.listKind == _NotebookListKind.numbered) {
        if (activeIndent != line.indentLevel) {
          counter = 1;
          activeIndent = line.indentLevel;
        } else {
          counter++;
        }
        if (line.listNumber != counter) {
          out[i] = line.copyWith(listNumber: counter);
        }
      } else {
        counter = 0;
        activeIndent = null;
      }
    }
    return out;
  }

  void _pressEnter() {
    _pushUndoSnapshot();
    final updated = List<_NotebookLine>.from(_lines);
    if (updated.isEmpty) {
      updated.add(
        _NotebookLine(id: _nextLineId(), primaryLanguage: _language),
      );
      updated.add(
        _NotebookLine(id: _nextLineId(), primaryLanguage: _language),
      );
      _bumpState(() {
        _lines = updated;
        _appendLineIndex = 1;
        _selectedLineIndex = null;
        _lastCandidates = const [];
        _lastConversionTarget = null;
      });
      _scrollToActiveBottom();
      return;
    }

    final idx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, updated.length - 1);
    final cur = updated[idx];

    if (cur.listKind != _NotebookListKind.none && cur.isEmptyText) {
      updated[idx] = cur.copyWith(
        listKind: _NotebookListKind.none,
        listNumber: 1,
      );
      _bumpState(() {
        _lines = _renumberContiguousLists(updated);
        _appendLineIndex = idx;
        _selectedLineIndex = null;
        _lastCandidates = const [];
        _lastConversionTarget = null;
      });
      return;
    }

    final _NotebookListKind nextKind = cur.listKind;
    final int nextNum = cur.listKind == _NotebookListKind.numbered
        ? cur.listNumber + 1
        : 1;
    final int nextIndent =
        cur.listKind == _NotebookListKind.none ? 0 : cur.indentLevel;

    final newLine = _NotebookLine(
      id: _nextLineId(),
      indentLevel: nextIndent,
      listKind: nextKind,
      listNumber: nextNum,
      primaryLanguage: _language,
    );
    updated.insert(idx + 1, newLine);

    _bumpState(() {
      _lines = _renumberContiguousLists(updated);
      _appendLineIndex = idx + 1;
      _selectedLineIndex = null;
      _lastCandidates = const [];
      _lastConversionTarget = null;
    });
    _scrollToActiveBottom();
  }

  void _pressTab() {
    _pushUndoSnapshot();
    final updated = List<_NotebookLine>.from(_lines);
    if (updated.isEmpty) {
      updated.add(
        _NotebookLine(
          id: _nextLineId(),
          indentLevel: 1,
          primaryLanguage: _language,
        ),
      );
      _bumpState(() {
        _lines = updated;
        _appendLineIndex = 0;
        _selectedLineIndex = null;
      });
      return;
    }
    final idx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, updated.length - 1);
    final cur = updated[idx];
    updated[idx] = cur.copyWith(indentLevel: (cur.indentLevel + 1) % 4);
    _bumpState(() {
      _lines = updated;
    });
  }

  void _toggleListKind(_NotebookListKind targetKind) {
    _pushUndoSnapshot();
    final updated = List<_NotebookLine>.from(_lines);
    if (updated.isEmpty) {
      updated.add(
        _NotebookLine(
          id: _nextLineId(),
          listKind: targetKind,
          listNumber: 1,
          primaryLanguage: _language,
        ),
      );
      _bumpState(() {
        _lines = updated;
        _appendLineIndex = 0;
        _selectedLineIndex = null;
      });
      return;
    }
    final idx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, updated.length - 1);
    final cur = updated[idx];
    final nextKind =
        cur.listKind == targetKind ? _NotebookListKind.none : targetKind;
    updated[idx] = cur.copyWith(listKind: nextKind);
    _bumpState(() {
      _lines = _renumberContiguousLists(updated);
    });
  }

  bool _isCombiningArabicMark(String ch) {
    if (ch.isEmpty) return false;
    final code = ch.runes.first;
    return (code >= 0x064B && code <= 0x065F) ||
        code == 0x0670 ||
        (code >= 0x06D6 && code <= 0x06ED) ||
        (code >= 0x08D3 && code <= 0x08FF);
  }

  void _appendTextToNotebook(
    String rawText,
    WhiteboardLanguage lang, {
    bool joinWithSpace = true,
    bool recordAsLastConversion = false,
  }) {
    final normalized = rawText.replaceAll('\r\n', '\n');
    if (normalized.isEmpty) return;

    _pushUndoSnapshot();
    final updated = List<_NotebookLine>.from(_lines);
    if (updated.isEmpty) {
      updated.add(
        _NotebookLine(id: _nextLineId(), primaryLanguage: lang),
      );
      _appendLineIndex = 0;
    }

    // Always continue sequentially at _appendLineIndex (where user stopped),
    // unaffected by browsing/tapping earlier text lines.
    int lineIdx = _appendLineIndex.clamp(0, updated.length - 1);
    final segments = normalized.split('\n');
    _LastConversionTarget? convTarget;

    for (int segIdx = 0; segIdx < segments.length; segIdx++) {
      if (segIdx > 0) {
        final prev = updated[lineIdx];
        final _NotebookListKind nextKind = prev.listKind;
        final int nextNum = prev.listKind == _NotebookListKind.numbered
            ? prev.listNumber + 1
            : 1;
        final int nextIndent =
            prev.listKind == _NotebookListKind.none ? 0 : prev.indentLevel;
        updated.insert(
          lineIdx + 1,
          _NotebookLine(
            id: _nextLineId(),
            indentLevel: nextIndent,
            listKind: nextKind,
            listNumber: nextNum,
            primaryLanguage: lang,
          ),
        );
        lineIdx++;
      }

      final segment = segments[segIdx];
      if (segment.isEmpty) continue;

      final line = updated[lineIdx];
      final spans = List<_NotebookSpan>.from(line.spans);
      final existingPlain = line.plainText;

      String toInsert = segment;
      if (joinWithSpace &&
          existingPlain.isNotEmpty &&
          !_isCombiningArabicMark(segment) &&
          segment != ' ' &&
          !existingPlain.endsWith(' ') &&
          !existingPlain.endsWith('\t')) {
        toInsert = ' $segment';
      }

      final bool canMergeLast = spans.isNotEmpty &&
          spans.last.language == lang &&
          (spans.last.fontSize - _selectedFontSize).abs() < 0.2 &&
          spans.last.color.toARGB32() == _inkColor.toARGB32() &&
          spans.last.isBold == _isBold;

      int targetSpanIdx;
      int startOffset;
      if (canMergeLast) {
        final last = spans.last;
        final spaceAdjustedOffset =
            toInsert.startsWith(' ') && toInsert.length > 1 ? 1 : 0;
        startOffset = last.text.length + spaceAdjustedOffset;
        spans[spans.length - 1] = last.copyWith(text: last.text + toInsert);
        targetSpanIdx = spans.length - 1;
      } else {
        final spaceAdjustedOffset =
            toInsert.startsWith(' ') && toInsert.length > 1 ? 1 : 0;
        startOffset = spaceAdjustedOffset;
        spans.add(
          _NotebookSpan(
            text: toInsert,
            language: lang,
            fontSize: _selectedFontSize,
            color: _inkColor,
            isBold: _isBold,
          ),
        );
        targetSpanIdx = spans.length - 1;
      }

      if (recordAsLastConversion && segIdx == segments.length - 1) {
        convTarget = _LastConversionTarget(
          lineIndex: lineIdx,
          spanIndex: targetSpanIdx,
          startOffset: startOffset,
          length: segment.length,
        );
      }

      final WhiteboardLanguage lineLang =
          line.isEmptyText ? lang : line.primaryLanguage;
      updated[lineIdx] = line.copyWith(
        primaryLanguage: lineLang,
        textAlign: line.textAlign ?? _activeTextAlign,
        spans: spans,
      );
    }

    _bumpState(() {
      _lines = _renumberContiguousLists(updated);
      _appendLineIndex = lineIdx;
      _selectedLineIndex = null;
      final editedClusters =
          ArabicHarakatHelper.splitIntoClusters(updated[lineIdx].plainText);
      if (editedClusters.isEmpty) {
        _cursorClusterIndex = 0;
      } else if (recordAsLastConversion) {
        // Place Word Harakat cursor on the first letter of the newly converted word
        final int addedCount =
            ArabicHarakatHelper.splitIntoClusters(normalized).length;
        _cursorClusterIndex =
            (editedClusters.length - addedCount).clamp(0, editedClusters.length - 1);
      } else {
        _cursorClusterIndex = editedClusters.length - 1;
      }
      if (recordAsLastConversion) {
        _lastConversionTarget = convTarget;
      }
    });
    _scrollToActiveBottom();
  }

  String get _activeKeypadLineText {
    if (_lines.isEmpty) return '';
    final int idx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, _lines.length - 1);
    return _lines[idx].plainText;
  }

  void _applyKeypadMutation(
    ArabicWordEditResult Function(String spanText, int localClusterIdx) mutator,
  ) {
    if (_lines.isEmpty) return;
    final int lineIdx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, _lines.length - 1);
    final line = _lines[lineIdx];
    final fullText = line.plainText;
    final totalClusters = ArabicHarakatHelper.splitIntoClusters(fullText);
    if (totalClusters.isEmpty) return;

    final int targetGlobalCluster =
        _cursorClusterIndex.clamp(0, totalClusters.length - 1);

    // Locate owning span for targetGlobalCluster
    int runningClusterOffset = 0;
    int owningSpanIdx = line.spans.length - 1;
    int localClusterIdx = 0;
    for (int sIdx = 0; sIdx < line.spans.length; sIdx++) {
      final spanClusters =
          ArabicHarakatHelper.splitIntoClusters(line.spans[sIdx].text);
      if (targetGlobalCluster < runningClusterOffset + spanClusters.length) {
        owningSpanIdx = sIdx;
        localClusterIdx = targetGlobalCluster - runningClusterOffset;
        break;
      }
      runningClusterOffset += spanClusters.length;
    }

    if (owningSpanIdx < 0 || owningSpanIdx >= line.spans.length) return;
    _pushUndoSnapshot();
    final updatedSpans = List<_NotebookSpan>.from(line.spans);
    final targetSpan = updatedSpans[owningSpanIdx];
    final res = mutator(targetSpan.text, localClusterIdx);
    if (res.text.isEmpty) {
      updatedSpans.removeAt(owningSpanIdx);
    } else {
      updatedSpans[owningSpanIdx] = targetSpan.copyWith(text: res.text);
    }

    final updatedLines = List<_NotebookLine>.from(_lines);
    updatedLines[lineIdx] = line.copyWith(spans: updatedSpans);
    final int nextGlobalClusters =
        ArabicHarakatHelper.splitIntoClusters(updatedLines[lineIdx].plainText)
            .length;
    final int nextCursor = nextGlobalClusters == 0
        ? 0
        : (runningClusterOffset + res.cursorClusterIndex)
            .clamp(0, nextGlobalClusters - 1);

    _bumpState(() {
      _lines = updatedLines;
      _cursorClusterIndex = nextCursor;
      _lastCandidates = const [];
      _lastConversionTarget = null;
    });
  }

  void _onKeypadTapHarakat(String mark) {
    if (_lines.isEmpty || _activeKeypadLineText.isEmpty) return;
    _applyKeypadMutation(
      (spanText, localIdx) =>
          ArabicHarakatHelper.applyHarakatAtCluster(spanText, localIdx, mark),
    );
  }

  void _onKeypadClearClusterHarakat() {
    if (_lines.isEmpty || _activeKeypadLineText.isEmpty) return;
    _applyKeypadMutation(
      (spanText, localIdx) =>
          ArabicHarakatHelper.clearHarakatAtCluster(spanText, localIdx),
    );
  }

  void _onKeypadTapLetter(String letter) {
    if (_lines.isEmpty || _activeKeypadLineText.isEmpty) {
      _appendTextToNotebook(letter, _language, joinWithSpace: false);
      return;
    }
    final int lineIdx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, _lines.length - 1);
    final clusters =
        ArabicHarakatHelper.splitIntoClusters(_lines[lineIdx].plainText);
    // If cursor is on the very last letter, append cleanly after it
    if (_cursorClusterIndex >= clusters.length - 1) {
      _appendTextToNotebook(letter, _language, joinWithSpace: false);
      return;
    }
    _applyKeypadMutation(
      (spanText, localIdx) => ArabicHarakatHelper.insertBaseTextAtCluster(
        spanText,
        localIdx,
        letter,
      ),
    );
  }

  void _onKeypadBackspace() {
    if (_lines.isEmpty) return;
    final int lineIdx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, _lines.length - 1);
    if (_lines[lineIdx].isEmptyText) {
      _backspaceActiveLine();
      return;
    }
    final clusters =
        ArabicHarakatHelper.splitIntoClusters(_lines[lineIdx].plainText);
    if (_cursorClusterIndex >= clusters.length - 1) {
      _backspaceActiveLine();
      return;
    }
    _applyKeypadMutation(
      (spanText, localIdx) =>
          ArabicHarakatHelper.backspaceAtCluster(spanText, localIdx),
    );
  }

  void _moveClusterCursor(int delta) {
    final clusters = ArabicHarakatHelper.splitIntoClusters(_activeKeypadLineText);
    if (clusters.isEmpty) return;
    setState(() {
      _cursorClusterIndex =
          (_cursorClusterIndex + delta).clamp(0, clusters.length - 1);
    });
  }

  void _backspaceActiveLine() {
    if (_lines.isEmpty) return;
    final idx =
        (_selectedLineIndex ?? _appendLineIndex).clamp(0, _lines.length - 1);
    final line = _lines[idx];

    _pushUndoSnapshot();
    final updated = List<_NotebookLine>.from(_lines);

    if (line.isEmptyText) {
      if (line.listKind != _NotebookListKind.none) {
        updated[idx] = line.copyWith(listKind: _NotebookListKind.none);
      } else if (line.indentLevel > 0) {
        updated[idx] = line.copyWith(indentLevel: line.indentLevel - 1);
      } else if (updated.length > 1) {
        updated.removeAt(idx);
      } else {
        updated.clear();
      }
      _bumpState(() {
        _lines = _renumberContiguousLists(updated);
        _appendLineIndex =
            _lines.isEmpty ? 0 : (idx - 1).clamp(0, _lines.length - 1);
        _selectedLineIndex = null;
        _cursorClusterIndex = _lines.isEmpty
            ? 0
            : math.max(
                0,
                ArabicHarakatHelper.splitIntoClusters(
                      _lines[_appendLineIndex].plainText,
                    ).length -
                    1,
              );
        _lastCandidates = const [];
        _lastConversionTarget = null;
      });
      return;
    }

    final spans = List<_NotebookSpan>.from(line.spans);
    while (spans.isNotEmpty && spans.last.text.isEmpty) {
      spans.removeLast();
    }
    if (spans.isNotEmpty) {
      final last = spans.last;
      final runes = last.text.runes.toList();
      if (runes.isNotEmpty) {
        runes.removeLast();
        final nextTxt = String.fromCharCodes(runes);
        if (nextTxt.isEmpty) {
          spans.removeLast();
        } else {
          spans[spans.length - 1] = last.copyWith(text: nextTxt);
        }
      }
    }

    updated[idx] = line.copyWith(spans: spans);
    final nextClustersLen =
        ArabicHarakatHelper.splitIntoClusters(updated[idx].plainText).length;
    _bumpState(() {
      _lines = updated;
      _cursorClusterIndex = math.max(0, nextClustersLen - 1);
      _lastCandidates = const [];
      _lastConversionTarget = null;
    });
  }

  void _scrollToActiveBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final double textHeight = _measureNotebookHeight(_viewportSize.width);
      final double visibleBottom =
          _scrollController.offset + _viewportSize.height - 64.0;
      if (textHeight > visibleBottom) {
        final double target =
            (textHeight - _viewportSize.height + 140.0).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        unawaited(
          _scrollController.animateTo(
            target,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
  }

  void _scrollByDelta(double delta, {bool expandIfAtBottom = false}) {
    if (!_scrollController.hasClients) return;
    final current = _scrollController.offset;
    final maxExtent = _scrollController.position.maxScrollExtent;

    if (expandIfAtBottom && current >= maxExtent - 40.0) {
      _bumpState(() {
        _extraBottomSpace += math.max(320.0, _viewportSize.height * 0.55);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final nextTarget = (current + delta).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        unawaited(
          _scrollController.animateTo(
            nextTarget,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          ),
        );
      });
      return;
    }

    final nextTarget = (current + delta).clamp(0.0, maxExtent);
    unawaited(
      _scrollController.animateTo(
        nextTarget,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _jumpToTop() {
    if (!_scrollController.hasClients) return;
    unawaited(
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _jumpToBottom() {
    if (!_scrollController.hasClients) return;
    unawaited(
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  int? _findHitLineIndex(
    Offset pos,
    List<_MeasuredLineLayout> layouts, {
    double inflate = 0.0,
    bool requireNonEmptyText = false,
  }) {
    for (int i = layouts.length - 1; i >= 0; i--) {
      final layout = layouts[i];
      if (requireNonEmptyText &&
          _lines[layout.index].plainText.trim().isEmpty) {
        continue;
      }
      final rect =
          inflate > 0 ? layout.tightRect.inflate(inflate) : layout.tightRect;
      if (rect.contains(pos)) {
        return layout.index;
      }
    }
    return null;
  }

  void _toggleLineSelectionAt(int tappedIdx) {
    final clusters =
        ArabicHarakatHelper.splitIntoClusters(_lines[tappedIdx].plainText);
    setState(() {
      if (_selectedLineIndex == tappedIdx) {
        _selectedLineIndex = null;
      } else {
        _selectedLineIndex = tappedIdx;
        _selectedFontSize = _lines[tappedIdx].displayFontSize;
        _cursorClusterIndex = math.max(0, clusters.length - 1);
      }
    });
  }

  void _onCanvasPointerDown(
    PointerDownEvent e,
    List<_MeasuredLineLayout> layouts,
  ) {
    if (_activePointerId != null) return;
    _autoConvertTimer?.cancel();
    final pos = e.localPosition;
    _activePointerId = e.pointer;
    _pointerDownPos = pos;
    _pointerMaxTravelSq = 0.0;
    _pointerTapLineCandidateIdx = null;

    if (_mode == _WhiteboardMode.eraser) {
      _pointerTapLineCandidateIdx =
          _findHitLineIndex(pos, layouts, inflate: 8.0);
      _eraseNear(pos);
      return;
    }

    if (_mode == _WhiteboardMode.handwriteToText &&
        _inkBridge.isRecognitionSupported) {
      // Only treat as a potential line-selection tap when not in the middle of
      // adding strokes/dots to an active handwritten word.
      if (_pendingHandwriting.isEmpty) {
        final hitIdx = _findHitLineIndex(
          pos,
          layouts,
          inflate: 0.0,
          requireNonEmptyText: true,
        );
        if (hitIdx != null) {
          _pointerTapLineCandidateIdx = hitIdx;
          return;
        }
      }

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      setState(() {
        _selectedLineIndex = null;
        _activePendingStroke = _PendingStroke(
          offsets: [pos],
          inkPoints: [InkPoint(pos.dx, pos.dy, nowMs)],
        );
      });
      return;
    }

    setState(() {
      _selectedLineIndex = null;
      _activeStroke = _BoardStroke(
        points: [pos],
        color: _inkColor,
        width: _strokeWidth,
      );
    });
  }

  void _onCanvasPointerMove(PointerMoveEvent e) {
    if (_activePointerId != e.pointer) return;
    final pos = e.localPosition;
    final down = _pointerDownPos;
    if (down != null) {
      final distSq = (pos - down).distanceSquared;
      if (distSq > _pointerMaxTravelSq) {
        _pointerMaxTravelSq = distSq;
      }
    }

    if (_mode == _WhiteboardMode.eraser) {
      _eraseNear(pos);
      return;
    }

    if (_mode == _WhiteboardMode.handwriteToText &&
        _inkBridge.isRecognitionSupported) {
      // If pointer started on an existing line's bounding box and dragged > 6px,
      // promote it to a handwriting stroke starting from downPos.
      if (_activePendingStroke == null &&
          _pointerTapLineCandidateIdx != null &&
          _pointerMaxTravelSq >= 36.0 &&
          down != null) {
        _pointerTapLineCandidateIdx = null;
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        setState(() {
          _selectedLineIndex = null;
          _activePendingStroke = _PendingStroke(
            offsets: [down, pos],
            inkPoints: [
              InkPoint(down.dx, down.dy, math.max(0, nowMs - 16)),
              InkPoint(pos.dx, pos.dy, nowMs),
            ],
          );
        });
        return;
      }

      final active = _activePendingStroke;
      if (active == null) return;
      if (active.offsets.isNotEmpty &&
          (active.offsets.last - pos).distanceSquared < 1.5) {
        return;
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      setState(() {
        _activePendingStroke = active.copyWith(
          offsets: [...active.offsets, pos],
          inkPoints: [...active.inkPoints, InkPoint(pos.dx, pos.dy, nowMs)],
        );
      });
      return;
    }

    final active = _activeStroke;
    if (active == null) return;
    if (active.points.isNotEmpty &&
        (active.points.last - pos).distanceSquared < 2.0) {
      return;
    }
    setState(() {
      _activeStroke = active.copyWith(points: [...active.points, pos]);
    });
  }

  void _onCanvasPointerUpOrCancel(
    int pointer, {
    required bool cancelled,
  }) {
    if (_activePointerId != pointer) return;
    final int? tapLineIdx = _pointerTapLineCandidateIdx;
    final double maxTravelSq = _pointerMaxTravelSq;

    _activePointerId = null;
    _pointerDownPos = null;
    _pointerMaxTravelSq = 0.0;
    _pointerTapLineCandidateIdx = null;

    if (cancelled) {
      if (_activePendingStroke != null || _activeStroke != null) {
        setState(() {
          _activePendingStroke = null;
          _activeStroke = null;
        });
      }
      return;
    }

    if (_mode == _WhiteboardMode.eraser) {
      if (tapLineIdx != null && maxTravelSq < 36.0) {
        _deleteLineAt(tapLineIdx);
      }
      return;
    }

    if (tapLineIdx != null &&
        maxTravelSq < 36.0 &&
        _activePendingStroke == null &&
        _mode == _WhiteboardMode.handwriteToText) {
      _toggleLineSelectionAt(tapLineIdx);
      return;
    }

    if (_mode == _WhiteboardMode.handwriteToText &&
        _inkBridge.isRecognitionSupported) {
      final active = _activePendingStroke;
      if (active == null) return;
      final bool isSingleDot = active.offsets.length == 1 ||
          (active.offsets.first - active.offsets.last).distanceSquared < 4.0;
      final offsets = isSingleDot
          ? [active.offsets.first, active.offsets.first + const Offset(1.5, 0.3)]
          : active.offsets;
      final points = isSingleDot
          ? [
              active.inkPoints.first,
              InkPoint(
                active.inkPoints.first.x + 1.5,
                active.inkPoints.first.y + 0.3,
                active.inkPoints.first.t + 15,
              ),
            ]
          : active.inkPoints;
      _pushUndoSnapshot();
      setState(() {
        _pendingHandwriting = [
          ..._pendingHandwriting,
          _PendingStroke(offsets: offsets, inkPoints: points),
        ];
        _activePendingStroke = null;
      });
      if (_autoConvertEnabled) {
        _autoConvertTimer?.cancel();
        _autoConvertTimer = Timer(const Duration(milliseconds: 1400), () {
          if (mounted &&
              _pendingHandwriting.isNotEmpty &&
              !_isRecognizing &&
              _activePendingStroke == null) {
            unawaited(_convertPendingStrokes());
          }
        });
      }
      return;
    }

    final active = _activeStroke;
    if (active == null) return;
    _pushUndoSnapshot();
    final finalPoints = active.points.length == 1
        ? [active.points.first]
        : active.points;
    setState(() {
      _strokes = [..._strokes, active.copyWith(points: finalPoints)];
      _activeStroke = null;
    });
  }

  void _eraseNear(Offset point) {
    bool erasedStroke = false;
    final remainingStrokes = <_BoardStroke>[];
    for (final s in _strokes) {
      final radius = (s.width * 0.8 + 14.0).clamp(16.0, 28.0);
      final radiusSq = radius * radius;
      bool hit = false;
      for (final p in s.points) {
        if ((p - point).distanceSquared <= radiusSq) {
          hit = true;
          break;
        }
      }
      if (hit) {
        erasedStroke = true;
      } else {
        remainingStrokes.add(s);
      }
    }

    if (erasedStroke) {
      _pushUndoSnapshot();
      setState(() {
        _strokes = remainingStrokes;
      });
    }
  }

  Future<void> _convertPendingStrokes() async {
    _autoConvertTimer?.cancel();
    if (_pendingHandwriting.isEmpty || _isRecognizing) return;

    final strokesSnapshot = List<_PendingStroke>.from(_pendingHandwriting);
    final lang = _language;
    final t = ref.read(stringsProvider);

    setState(() {
      _isRecognizing = true;
    });

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = 0;
    double maxY = 0;
    for (final stroke in strokesSnapshot) {
      for (final p in stroke.inkPoints) {
        if (p.x < minX) minX = p.x;
        if (p.y < minY) minY = p.y;
        if (p.x > maxX) maxX = p.x;
        if (p.y > maxY) maxY = p.y;
      }
    }
    if (!minX.isFinite) minX = 0;
    if (!minY.isFinite) minY = 0;

    final double offsetX = math.max(0.0, minX - 24.0);
    final double offsetY = math.max(0.0, minY - 24.0);
    final double boxW = math.max(240.0, (maxX - offsetX) + 48.0);
    final double boxH = math.max(180.0, (maxY - offsetY) + 48.0);

    final normalizedStrokes = strokesSnapshot
        .map(
          (s) => InkStrokeData(
            s.inkPoints
                .map((p) => InkPoint(p.x - offsetX, p.y - offsetY, p.t))
                .toList(),
          ),
        )
        .toList();

    final outcome = await _inkBridge.recognize(
      lang: lang,
      strokes: normalizedStrokes,
      writingWidth: boxW,
      writingHeight: boxH,
    );

    if (!mounted) return;

    final List<List<Offset>> rawOffsetStrokes =
        strokesSnapshot.map((s) => s.offsets).toList();

    if (outcome.candidates.isEmpty) {
      if (lang.isRtl) {
        final String soloMark = ArabicHarakatHelper.attachHandwrittenHarakat(
          recognizedText: '',
          strokes: rawOffsetStrokes,
          enableArabiMalayalamNuqta:
              lang == WhiteboardLanguage.arabiMalayalam,
        );
        if (ArabicHarakatHelper.isCombiningString(soloMark)) {
          _pushUndoSnapshot();
          setState(() {
            _isRecognizing = false;
            _pendingHandwriting = const [];
          });
          _onKeypadTapHarakat(soloMark);
          return;
        }
      }
      setState(() {
        _isRecognizing = false;
        _pendingHandwriting = const [];
      });
      showTopForegroundNotice(
        context,
        message: t.whiteboardNoRecognitionMatch,
        textDirection: t.textDirection,
        icon: Icons.info_outline_rounded,
      );
      return;
    }

    String bestMatch = outcome.candidates.first;
    if (lang.isRtl) {
      final enhanced = ArabicHarakatHelper.attachHandwrittenHarakat(
        recognizedText: bestMatch,
        strokes: rawOffsetStrokes,
        enableArabiMalayalamNuqta:
            lang == WhiteboardLanguage.arabiMalayalam,
      );
      if (ArabicHarakatHelper.isCombiningString(enhanced)) {
        _pushUndoSnapshot();
        setState(() {
          _isRecognizing = false;
          _pendingHandwriting = const [];
        });
        _onKeypadTapHarakat(enhanced);
        return;
      }
      bestMatch = enhanced;
    }

    final mergedCandidates = <String>[
      bestMatch,
      for (final c in outcome.candidates)
        if (c != bestMatch) c,
    ];

    _pushUndoSnapshot();
    setState(() {
      _isRecognizing = false;
      _pendingHandwriting = const [];
      _lastCandidates = mergedCandidates;
    });

    _appendTextToNotebook(
      bestMatch,
      lang,
      joinWithSpace: true,
      recordAsLastConversion: true,
    );
  }

  void _applyCandidateReplacement(String replacement) {
    final target = _lastConversionTarget;
    if (target == null) return;
    if (target.lineIndex < 0 || target.lineIndex >= _lines.length) return;
    final line = _lines[target.lineIndex];
    if (target.spanIndex < 0 || target.spanIndex >= line.spans.length) return;
    final span = line.spans[target.spanIndex];
    if (target.startOffset < 0 ||
        target.startOffset + target.length > span.text.length) {
      return;
    }

    _pushUndoSnapshot();
    final replacedText = span.text.replaceRange(
      target.startOffset,
      target.startOffset + target.length,
      replacement,
    );
    final updatedSpans = List<_NotebookSpan>.from(line.spans);
    updatedSpans[target.spanIndex] = span.copyWith(text: replacedText);
    final updatedLines = List<_NotebookLine>.from(_lines);
    updatedLines[target.lineIndex] = line.copyWith(spans: updatedSpans);

    _bumpState(() {
      _lines = updatedLines;
      _lastConversionTarget = _LastConversionTarget(
        lineIndex: target.lineIndex,
        spanIndex: target.spanIndex,
        startOffset: target.startOffset,
        length: replacement.length,
      );
    });
  }

  Future<void> _openTextInputDialog({int? editLineIndex}) async {
    final t = ref.read(stringsProvider);
    final _NotebookLine? existing =
        (editLineIndex != null &&
                editLineIndex >= 0 &&
                editLineIndex < _lines.length)
            ? _lines[editLineIndex]
            : null;
    final lang = existing?.primaryLanguage ?? _language;
    final ctrl = TextEditingController(text: existing?.plainText ?? '');

    final bool canAutoHarakat =
        lang == WhiteboardLanguage.arabic ||
        lang == WhiteboardLanguage.arabiMalayalam;
    final bool lineBold = existing?.isBold ?? _isBold;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text(t.whiteboardAddText)),
            if (canAutoHarakat)
              TextButton.icon(
                onPressed: () {
                  final vocalized = AutoHarakatEngine.vocalize(
                    ctrl.text,
                    isArabiMalayalam:
                        lang == WhiteboardLanguage.arabiMalayalam,
                  );
                  ctrl.value = TextEditingValue(
                    text: vocalized,
                    selection: TextSelection.collapsed(
                      offset: vocalized.length,
                    ),
                  );
                },
                icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                label: Text(
                  t.whiteboardAutoHarakatLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLines: 5,
          minLines: 1,
          textDirection: lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
          style: _textStyleFor(
            lang,
            20,
            Theme.of(ctx).colorScheme.onSurface,
            isBold: lineBold,
          ),
          decoration: InputDecoration(
            hintText: t.whiteboardTextHint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.closeLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(t.done),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (!mounted || result == null) return;
    final trimmed = result.trimRight();
    if (existing != null && editLineIndex != null) {
      if (trimmed.isEmpty) {
        _deleteLineAt(editLineIndex);
        return;
      }
      _pushUndoSnapshot();
      final parts = trimmed.replaceAll('\r\n', '\n').split('\n');
      final updated = List<_NotebookLine>.from(_lines);
      final double sz = existing.displayFontSize;
      final Color col = existing.displayColor(_inkColor);
      updated[editLineIndex] = existing.copyWith(
        spans: [
          _NotebookSpan(
            text: parts.first,
            language: lang,
            fontSize: sz,
            color: col,
            isBold: lineBold,
          ),
        ],
      );
      int insertAt = editLineIndex;
      for (int i = 1; i < parts.length; i++) {
        insertAt++;
        updated.insert(
          insertAt,
          _NotebookLine(
            id: _nextLineId(),
            indentLevel: existing.indentLevel,
            listKind: existing.listKind,
            primaryLanguage: lang,
            textAlign: existing.textAlign,
            spans: [
              _NotebookSpan(
                text: parts[i],
                language: lang,
                fontSize: sz,
                color: col,
                isBold: lineBold,
              ),
            ],
          ),
        );
      }
      _bumpState(() {
        _lines = _renumberContiguousLists(updated);
        _selectedLineIndex = null;
      });
      return;
    }

    if (trimmed.isEmpty) return;
    _appendTextToNotebook(
      trimmed,
      lang,
      joinWithSpace: true,
      recordAsLastConversion: false,
    );
  }

  void _deleteLineAt(int index) {
    if (index < 0 || index >= _lines.length) return;
    _pushUndoSnapshot();
    final updated = List<_NotebookLine>.from(_lines)..removeAt(index);
    _bumpState(() {
      _lines = _renumberContiguousLists(updated);
      if (updated.isEmpty) {
        _appendLineIndex = 0;
      } else if (_appendLineIndex >= updated.length) {
        _appendLineIndex = updated.length - 1;
      } else if (index < _appendLineIndex) {
        _appendLineIndex = math.max(0, _appendLineIndex - 1);
      }
      _selectedLineIndex = null;
      _lastCandidates = const [];
      _lastConversionTarget = null;
    });
  }

  Future<void> _openLanguagePopover() async {
    final t = ref.read(stringsProvider);
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black26,
      builder: (dialogCtx) => ValueListenableBuilder<int>(
        valueListenable: _popoverRevision,
        builder: (ctx, _, __) {
          final cs = Theme.of(ctx).colorScheme;
          final bool supportsRecognition = _inkBridge.isRecognitionSupported;

          return Align(
            alignment: AlignmentDirectional.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 60, 12, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Material(
                  color: cs.surface,
                  elevation: 10,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.translate_rounded,
                                size: 18,
                                color: cs.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  t.whiteboardModeHandwrite,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => Navigator.of(dialogCtx).pop(),
                                icon: const Icon(Icons.close_rounded, size: 19),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final lang in WhiteboardLanguage.values) ...[
                            Material(
                              color: _language == lang
                                  ? cs.primaryContainer.withValues(alpha: 0.5)
                                  : cs.surfaceContainerHighest
                                      .withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  _onLanguageSelected(lang);
                                  Navigator.of(dialogCtx).pop();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _language == lang
                                          ? cs.primary
                                          : cs.outlineVariant
                                              .withValues(alpha: 0.5),
                                      width: _language == lang ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _language == lang
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.radio_button_off_rounded,
                                        size: 18,
                                        color: _language == lang
                                            ? cs.primary
                                            : cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          lang.nativeLabel,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                      if (supportsRecognition)
                                        Text(
                                          t.whiteboardOnlineReady,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: cs.primary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          if (!supportsRecognition) ...[
                            const SizedBox(height: 4),
                            Text(
                              t.whiteboardWebFallbackNote,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openStylePopover() async {
    final t = ref.read(stringsProvider);
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black26,
      builder: (dialogCtx) => ValueListenableBuilder<int>(
        valueListenable: _popoverRevision,
        builder: (ctx, _, __) {
          final cs = Theme.of(ctx).colorScheme;
          return Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 60, 12, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Material(
                  color: cs.surface,
                  elevation: 10,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        Row(
                          children: [
                            Icon(
                              Icons.palette_rounded,
                              size: 18,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t.whiteboardStyleLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => Navigator.of(dialogCtx).pop(),
                              icon: const Icon(Icons.close_rounded, size: 19),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.whiteboardPenColorLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final color in _activePalette)
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _selectInkColor(color),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _darkBoard
                                        ? const Color(0xFF1E2924)
                                        : cs.surfaceContainerHighest
                                            .withValues(alpha: 0.45),
                                    border: Border.all(
                                      color: _inkColor.toARGB32() ==
                                              color.toARGB32()
                                          ? AppBranding.accentGold
                                          : cs.outlineVariant,
                                      width: _inkColor.toARGB32() ==
                                              color.toARGB32()
                                          ? 2.6
                                          : 1.0,
                                    ),
                                  ),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          t.whiteboardThicknessLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (int i = 0; i < _strokeWidths.length; i++) ...[
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => _bumpState(
                                    () => _strokeWidth = _strokeWidths[i],
                                  ),
                                  child: Container(
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: (_strokeWidth - _strokeWidths[i])
                                                  .abs() <
                                              0.2
                                          ? cs.primaryContainer
                                          : cs.surfaceContainerHighest
                                              .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: (_strokeWidth - _strokeWidths[i])
                                                    .abs() <
                                                0.2
                                            ? cs.primary
                                            : cs.outlineVariant
                                                .withValues(alpha: 0.5),
                                      ),
                                    ),
                                    child: Container(
                                      width: 24,
                                      height: _strokeWidths[i] * 1.4,
                                      decoration: BoxDecoration(
                                        color: _inkColor == Colors.white ||
                                                _inkColor ==
                                                    const Color(0xFFF8FAFC)
                                            ? cs.onSurface
                                            : _inkColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (i < _strokeWidths.length - 1)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          secondary:
                              const Icon(Icons.format_bold_rounded, size: 20),
                          title: Text(
                            t.whiteboardBoldLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          value: _formattingTargetLine?.isBold ?? _isBold,
                          onChanged: (_) => _toggleBold(),
                        ),
                        SwitchListTile.adaptive(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          secondary:
                              const Icon(Icons.auto_fix_high_rounded, size: 20),
                          title: Text(
                            t.whiteboardAutoConvertLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          value: _autoConvertEnabled,
                          onChanged: (v) =>
                              _bumpState(() => _autoConvertEnabled = v),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              for (final entry in [
                                (TextAlign.left, Icons.format_align_left_rounded, t.whiteboardAlignLeftLabel),
                                (TextAlign.center, Icons.format_align_center_rounded, t.whiteboardAlignCenterLabel),
                                (TextAlign.right, Icons.format_align_right_rounded, t.whiteboardAlignRightLabel),
                              ])
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () => _setTextAlignment(entry.$1),
                                      child: Container(
                                        height: 34,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: (_formattingTargetLine?.effectiveTextAlign ?? _activeTextAlign ?? (_language.isRtl ? TextAlign.right : TextAlign.left)) == entry.$1
                                              ? cs.primaryContainer
                                              : cs.surfaceContainerHighest.withValues(alpha: 0.45),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: (_formattingTargetLine?.effectiveTextAlign ?? _activeTextAlign ?? (_language.isRtl ? TextAlign.right : TextAlign.left)) == entry.$1
                                                ? cs.primary
                                                : cs.outlineVariant.withValues(alpha: 0.5),
                                          ),
                                        ),
                                        child: Icon(entry.$2, size: 17, color: cs.onSurface),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          secondary:
                              const Icon(Icons.grid_4x4_rounded, size: 20),
                          title: Text(
                            t.whiteboardGridLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          value: _showGrid,
                          onChanged: (v) => _bumpState(() => _showGrid = v),
                        ),
                        SwitchListTile.adaptive(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            _darkBoard
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            size: 20,
                          ),
                          title: Text(
                            t.whiteboardDarkBoardLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          value: _darkBoard,
                          onChanged: _toggleDarkBoard,
                        ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  TextStyle _textStyleFor(
    WhiteboardLanguage lang,
    double fontSize,
    Color color, {
    bool isBold = true,
  }) {
    final weight = isBold ? FontWeight.w700 : FontWeight.w400;
    switch (lang) {
      case WhiteboardLanguage.arabic:
        return GoogleFonts.amiri(
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.45,
          color: color,
          decoration: TextDecoration.none,
        ).copyWith(
          fontFamilyFallback: const ['Noto Sans Arabic', 'Noto Naskh Arabic'],
        );
      case WhiteboardLanguage.arabiMalayalam:
        return TextStyle(
          fontFamily: 'IbadiaArabiMalayalam',
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.82,
          color: color,
          decoration: TextDecoration.none,
          fontFamilyFallback: const [
            'Scheherazade New',
            'Noto Naskh Arabic',
            'Amiri',
            'Noto Sans Arabic',
          ],
        );
      case WhiteboardLanguage.malayalam:
        return GoogleFonts.notoSansMalayalam(
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.40,
          color: color,
          decoration: TextDecoration.none,
        );
      case WhiteboardLanguage.english:
        return GoogleFonts.plusJakartaSans(
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.32,
          color: color,
          decoration: TextDecoration.none,
        );
    }
  }

  String _linePrefixText(_NotebookLine line) {
    switch (line.listKind) {
      case _NotebookListKind.none:
        return '';
      case _NotebookListKind.numbered:
        return '${line.listNumber}. ';
      case _NotebookListKind.bullet:
        return '• ';
    }
  }

  TextSpan _buildLineTextSpan(_NotebookLine line) {
    final prefix = _linePrefixText(line);
    final double baseSize = line.displayFontSize;
    final Color baseColor = line.displayColor(_inkColor);
    final Color markerColor = _darkBoard
        ? AppBranding.accentGold
        : AppBranding.headerEmerald;

    final children = <InlineSpan>[];
    if (prefix.isNotEmpty) {
      children.add(
        TextSpan(
          text: prefix,
          style: _textStyleFor(
            line.primaryLanguage,
            baseSize,
            markerColor,
            isBold: line.isBold,
          ).copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      );
    }

    if (line.spans.isEmpty) {
      children.add(
        TextSpan(
          text: ' ',
          style: _textStyleFor(
            line.primaryLanguage,
            baseSize,
            baseColor,
            isBold: line.isBold,
          ),
        ),
      );
    } else {
      for (final s in line.spans) {
        children.add(
          TextSpan(
            text: s.text,
            style: _textStyleFor(
              s.language,
              s.fontSize,
              s.color,
              isBold: s.isBold,
            ),
          ),
        );
      }
    }

    return TextSpan(children: children);
  }

  ({double padLeft, double padRight, double maxWidth}) _lineGeometry(
    _NotebookLine line,
    double totalWidth,
  ) {
    const double baseLeft = 20.0;
    const double baseRight = 62.0;
    final double indentPx = (line.indentLevel * 30.0).clamp(0.0, 120.0);
    final double padLeft =
        line.primaryLanguage.isRtl ? baseLeft : (baseLeft + indentPx);
    final double padRight =
        line.primaryLanguage.isRtl ? (baseRight + indentPx) : baseRight;
    final double maxWidth = math.max(120.0, totalWidth - padLeft - padRight);
    return (padLeft: padLeft, padRight: padRight, maxWidth: maxWidth);
  }

  List<_MeasuredLineLayout> _measureLineLayouts(double totalWidth) {
    if (_lines.isEmpty) return const [];
    final layouts = <_MeasuredLineLayout>[];
    double y = 18.0;
    for (int i = 0; i < _lines.length; i++) {
      final line = _lines[i];
      final geom = _lineGeometry(line, totalWidth);
      final align = line.effectiveTextAlign;
      final tp = TextPainter(
        text: _buildLineTextSpan(line),
        textDirection: line.primaryLanguage.isRtl
            ? TextDirection.rtl
            : TextDirection.ltr,
        textAlign: align,
        textScaler: TextScaler.noScaling,
      )..layout(maxWidth: geom.maxWidth);
      final double h = tp.height;
      final double w = math.max(56.0, math.min(geom.maxWidth, tp.width));
      tp.dispose();

      final double tightLeft = switch (align) {
        TextAlign.center => geom.padLeft + (geom.maxWidth - w) / 2,
        TextAlign.right => geom.padLeft + (geom.maxWidth - w),
        _ => geom.padLeft,
      };
      final Rect tightRect = Rect.fromLTWH(
        tightLeft - 6.0,
        y - 2.0,
        w + 12.0,
        h + 4.0,
      );

      layouts.add(
        _MeasuredLineLayout(
          index: i,
          y: y,
          padLeft: geom.padLeft,
          padRight: geom.padRight,
          maxWidth: geom.maxWidth,
          height: h,
          tightRect: tightRect,
        ),
      );
      y += h + 10.0;
    }
    return layouts;
  }

  double _measureNotebookHeight(double totalWidth) {
    final layouts = _measureLineLayouts(totalWidth);
    if (layouts.isEmpty) return 0.0;
    final last = layouts.last;
    return last.y + last.height + 10.0;
  }

  double _maxStrokeY() {
    double maxY = 0.0;
    for (final s in _strokes) {
      for (final p in s.points) {
        if (p.dy + s.width > maxY) maxY = p.dy + s.width;
      }
    }
    if (_activeStroke != null) {
      for (final p in _activeStroke!.points) {
        if (p.dy + _activeStroke!.width > maxY) {
          maxY = p.dy + _activeStroke!.width;
        }
      }
    }
    for (final s in _pendingHandwriting) {
      for (final p in s.offsets) {
        if (p.dy > maxY) maxY = p.dy;
      }
    }
    return maxY;
  }

  double _computeSheetHeight(double textHeight) {
    final double minViewH = math.max(420.0, _viewportSize.height);
    final double strokeH = _maxStrokeY();
    final double contentH = math.max(textHeight + 160.0, strokeH + 220.0);
    return math.max(minViewH, contentH) + _extraBottomSpace;
  }

  /// Renders the ENTIRE scrollable notebook cleanly at HiDPI clarity using
  /// the unified dot-free double-border card layout and bottom Ibadia footer.
  Future<Uint8List?> _renderBoardPngBytes() async {
    _textStyleFor(WhiteboardLanguage.arabic, 28, Colors.black);
    _textStyleFor(WhiteboardLanguage.arabiMalayalam, 28, Colors.black);
    _textStyleFor(WhiteboardLanguage.malayalam, 28, Colors.black);
    _textStyleFor(WhiteboardLanguage.english, 28, Colors.black);
    await GoogleFonts.pendingFonts();
    if (!mounted) return null;

    const double cardWidth = UnifiedCardExport.logicalWidth;
    const double padX = UnifiedCardExport.sidePad;
    const double contentMaxWidth = cardWidth - padX * 2;
    final double boardWidth =
        _viewportSize.width > 120 ? _viewportSize.width : 800.0;
    final double boardToCardScale = contentMaxWidth / boardWidth;

    final layouts = _measureLineLayouts(boardWidth);
    final double textBottomY =
        layouts.isEmpty ? 0.0 : layouts.last.y + layouts.last.height + 10.0;
    final double strokeBottomY = _maxStrokeY();
    final double contentBottom = math.max(textBottomY, strokeBottomY);
    final double bodyHeight = math.max(
      (contentBottom > 0 ? contentBottom : 340.0) * boardToCardScale + 24.0,
      360.0,
    );
    final double exportHeight = math.max(
      580.0,
      UnifiedCardExport.topContentPad +
          bodyHeight +
          UnifiedCardExport.bottomFooterReserve,
    );

    final double pixelRatio =
        UnifiedCardExport.computeScale(cardWidth, exportHeight);
    final int pxW = (cardWidth * pixelRatio).round().clamp(1, 4096);
    final int pxH = (exportHeight * pixelRatio).round().clamp(1, 4096);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(pixelRatio, pixelRatio);

    UnifiedCardExport.drawCardShell(
      canvas,
      cardWidth,
      exportHeight,
      darkMode: _darkBoard,
    );

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(
        padX - 4,
        UnifiedCardExport.topContentPad - 4,
        contentMaxWidth + 8,
        exportHeight -
            UnifiedCardExport.topContentPad -
            UnifiedCardExport.bottomFooterReserve +
            8,
      ),
    );
    canvas.translate(padX, UnifiedCardExport.topContentPad);
    canvas.scale(boardToCardScale, boardToCardScale);

    for (final layout in layouts) {
      final line = _lines[layout.index];
      final tp = TextPainter(
        text: _buildLineTextSpan(line),
        textDirection: line.primaryLanguage.isRtl
            ? TextDirection.rtl
            : TextDirection.ltr,
        textAlign: line.effectiveTextAlign,
        textScaler: TextScaler.noScaling,
      )..layout(minWidth: layout.maxWidth, maxWidth: layout.maxWidth);
      tp.paint(canvas, Offset(layout.padLeft, layout.y));
      tp.dispose();
    }

    for (final s in _strokes) {
      _WhiteboardStrokesPainter.drawSmoothPath(
        canvas,
        s.points,
        s.color,
        s.width,
      );
    }
    canvas.restore();

    UnifiedCardExport.drawBottomFooter(
      canvas,
      cardWidth,
      exportHeight,
      contextLabel: 'Whiteboard',
      darkMode: _darkBoard,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(pxW, pxH);
    picture.dispose();
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _copyBoardText(AppStrings t) async {
    final text = UnifiedCardExport.formatText(_lines.map((l) => l.plainText));
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    showTopForegroundNotice(
      context,
      message: t.arabiMalayalamCopied,
      textDirection: t.textDirection,
      icon: Icons.copy_rounded,
    );
  }

  Future<void> _shareBoardText(AppStrings t) async {
    final text = UnifiedCardExport.formatText(_lines.map((l) => l.plainText));
    if (text.isEmpty) return;
    await ExportService.shareText(text, subject: t.whiteboardTitle);
  }

  Future<void> _saveAsPng({required bool share}) async {
    if (_isSavingPng) return;
    final t = ref.read(stringsProvider);
    setState(() => _isSavingPng = true);
    try {
      final bytes = await _renderBoardPngBytes();
      if (bytes == null || !mounted) return;
      final baseName =
          'ibadia_whiteboard_${DateTime.now().millisecondsSinceEpoch}';
      if (share) {
        await ExportService.sharePngPages(
          pages: [bytes],
          baseName: baseName,
          title: t.whiteboardTitle,
        );
      } else {
        await ExportService.savePngPages(
          pages: [bytes],
          baseName: baseName,
        );
        if (mounted) {
          showTopForegroundNotice(
            context,
            message: t.whiteboardSavedNotice,
            textDirection: t.textDirection,
            icon: Icons.check_circle_rounded,
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingPng = false);
      }
    }
  }

  Widget _buildPngPopupButton(AppStrings t) {
    return PopupMenuButton<_BoardExportAction>(
      tooltip: t.whiteboardSavePng,
      enabled: !_isSavingPng,
      onSelected: (action) {
        switch (action) {
          case _BoardExportAction.savePng:
            unawaited(_saveAsPng(share: false));
          case _BoardExportAction.sharePng:
            unawaited(_saveAsPng(share: true));
          case _BoardExportAction.copyText:
            unawaited(_copyBoardText(t));
          case _BoardExportAction.shareText:
            unawaited(_shareBoardText(t));
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _BoardExportAction.savePng,
          child: Row(
            children: [
              const Icon(Icons.download_rounded, size: 18),
              const SizedBox(width: 10),
              Text(
                t.whiteboardSavePng,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: _BoardExportAction.sharePng,
          child: Row(
            children: [
              const Icon(Icons.share_rounded, size: 18),
              const SizedBox(width: 10),
              Text(
                t.whiteboardSharePng,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: _BoardExportAction.copyText,
          child: Row(
            children: [
              const Icon(Icons.copy_rounded, size: 18),
              const SizedBox(width: 10),
              Text(
                t.copyLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: _BoardExportAction.shareText,
          child: Row(
            children: [
              const Icon(Icons.ios_share_rounded, size: 18),
              const SizedBox(width: 10),
              Text(
                t.share,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: AppBranding.accentGold,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isSavingPng)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF1A1400),
                ),
              )
            else
              const Icon(
                Icons.download_rounded,
                size: 15,
                color: Color(0xFF1A1400),
              ),
            const SizedBox(width: 3),
            const Text(
              'PNG',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguagePill({
    required AppStrings t,
    required bool onEmerald,
  }) {
    final Color bg = onEmerald
        ? Colors.white.withValues(alpha: 0.16)
        : AppBranding.headerEmerald.withValues(alpha: 0.10);
    final Color fg = onEmerald
        ? Colors.white
        : (Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : AppBranding.headerEmerald);

    return Tooltip(
      message: t.whiteboardModeHandwrite,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: _openLanguagePopover,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.translate_rounded, size: 14, color: fg),
                const SizedBox(width: 5),
                Text(
                  _language.nativeLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_drop_down_rounded, size: 16, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFontSizeStepper(AppStrings t, {required bool onEmerald}) {
    final Color bg = onEmerald
        ? Colors.white.withValues(alpha: 0.16)
        : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.6,
            );
    final Color fg =
        onEmerald ? Colors.white : Theme.of(context).colorScheme.onSurface;
    final Color disabledFg = onEmerald ? Colors.white38 : Colors.black26;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(9),
            ),
            onTap: _selectedFontSize > 18 ? () => _stepFontSize(-4) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              child: Icon(
                Icons.remove_rounded,
                size: 15,
                color: _selectedFontSize > 18 ? fg : disabledFg,
              ),
            ),
          ),
          PopupMenuButton<double>(
            tooltip: t.fontSize,
            initialValue: _selectedFontSize,
            onSelected: _setFontSize,
            itemBuilder: (_) => _fontSizePresets
                .map(
                  (sz) => PopupMenuItem<double>(
                    value: sz,
                    child: Text(
                      '${sz.round()} px',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                )
                .toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                '${_selectedFontSize.round()}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: fg,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          InkWell(
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(9),
            ),
            onTap: _selectedFontSize < 96 ? () => _stepFontSize(4) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              child: Icon(
                Icons.add_rounded,
                size: 15,
                color: _selectedFontSize < 96 ? fg : disabledFg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar({
    required AppStrings t,
    required Color headerBg,
    required bool tvModeEnabled,
    required bool penToolbarOpen,
    required bool supportsRecognition,
    required bool isNumberedActive,
    required bool isBulletActive,
    required bool isBoldActive,
    required TextAlign currentAlign,
  }) {
    if (_showGallery) {
      return AppBar(
        centerTitle: false,
        titleSpacing: 4,
        toolbarHeight: tvModeEnabled ? kToolbarHeight : 52,
        backgroundColor: headerBg,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          tooltip: t.backToHome,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          t.actionWhiteboard,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: Colors.white,
          ),
        ),
        actions: [
          if (tvModeEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: _HeaderActionChip(
                icon: Icons.close_fullscreen_rounded,
                label: t.tvModeExitLabel,
                selected: true,
                selectedBg: const Color(0xFFB91C1C),
                selectedFg: Colors.white,
                onTap: () => unawaited(
                  toggleTvMode(context, ref, forceValue: false),
                ),
              ),
            )
          else ...[
            const TvModeActionButton(compact: true),
            const SizedBox(width: 6),
          ],
        ],
      );
    }

    if (!tvModeEnabled) {
      // Mobile View Line 1: Clean Emerald Header (Back to gallery, Title, Undo, Clear, PNG, TV)
      return AppBar(
        centerTitle: false,
        titleSpacing: 4,
        toolbarHeight: 52,
        backgroundColor: headerBg,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          tooltip: t.backToHome,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _returnToGallery,
        ),
        title: Text(
          _currentSavedNoteTitle ?? t.actionWhiteboard,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: Colors.white,
          ),
        ),
        actions: [
          _HeaderIconBtn(
            icon: Icons.undo_rounded,
            tooltip: t.undoLabel,
            enabled: _undoStack.isNotEmpty,
            onTap: _undo,
          ),
          const SizedBox(width: 4),
          _HeaderIconBtn(
            icon: Icons.redo_rounded,
            tooltip: t.redoLabel,
            enabled: _redoStack.isNotEmpty,
            onTap: _redo,
          ),
          const SizedBox(width: 4),
          _HeaderIconBtn(
            icon: Icons.delete_sweep_rounded,
            tooltip: t.clearLabel,
            enabled: _hasAnyContent,
            onTap: () => _confirmClearBoard(t),
          ),
          const SizedBox(width: 4),
          _buildPngPopupButton(t),
          const SizedBox(width: 2),
          const TvModeActionButton(compact: true),
          const SizedBox(width: 6),
        ],
      );
    }

    // TV Mode: Single Emerald Header Bar containing ALL tools
    return AppBar(
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      toolbarHeight: kToolbarHeight,
      backgroundColor: headerBg,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      leading: IconButton(
        tooltip: t.backToHome,
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: _returnToGallery,
      ),
      title: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(end: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.actionWhiteboard,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const _HeaderBarDivider(),
            if (supportsRecognition) ...[
              _HeaderActionChip(
                icon: Icons.draw_rounded,
                label: t.whiteboardModeHandwrite,
                selected: _mode == _WhiteboardMode.handwriteToText,
                onTap: () =>
                    _bumpState(() => _mode = _WhiteboardMode.handwriteToText),
              ),
              const SizedBox(width: 5),
              if (_mode == _WhiteboardMode.handwriteToText) ...[
                _HeaderIconBtn(
                  icon: Icons.bolt_rounded,
                  tooltip: t.whiteboardAutoConvertLabel,
                  enabled: true,
                  selected: _autoConvertEnabled,
                  onTap: () => _bumpState(
                    () => _autoConvertEnabled = !_autoConvertEnabled,
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ],
            _HeaderActionChip(
              icon: Icons.gesture_rounded,
              label: t.drawModeLabel,
              selected: _mode == _WhiteboardMode.freehandDraw,
              onTap: () =>
                  _bumpState(() => _mode = _WhiteboardMode.freehandDraw),
            ),
            const SizedBox(width: 5),
            _HeaderActionChip(
              icon: Icons.keyboard_rounded,
              label: t.whiteboardAddText,
              selected: false,
              onTap: () => _openTextInputDialog(),
            ),
            const SizedBox(width: 5),
            _HeaderActionChip(
              icon: Icons.auto_awesome_rounded,
              label: t.whiteboardPhoneticLabel,
              selected: _showSmartBar,
              onTap: () => _bumpState(() => _showSmartBar = !_showSmartBar),
            ),
            const SizedBox(width: 5),
            _HeaderActionChip(
              icon: Icons.cleaning_services_rounded,
              label: t.eraserLabel,
              selected: _mode == _WhiteboardMode.eraser,
              selectedBg: const Color(0xFFFEE2E2),
              selectedFg: const Color(0xFF991B1B),
              onTap: () => _bumpState(() => _mode = _WhiteboardMode.eraser),
            ),
            const _HeaderBarDivider(),
            _HeaderActionChip(
              icon: Icons.keyboard_return_rounded,
              label: t.whiteboardEnterLabel,
              selected: false,
              onTap: _pressEnter,
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.keyboard_tab_rounded,
              tooltip: t.whiteboardTabLabel,
              enabled: true,
              onTap: _pressTab,
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.format_bold_rounded,
              tooltip: t.whiteboardBoldLabel,
              enabled: true,
              selected: isBoldActive,
              onTap: _toggleBold,
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.format_align_left_rounded,
              tooltip: t.whiteboardAlignLeftLabel,
              enabled: true,
              selected: currentAlign == TextAlign.left,
              onTap: () => _setTextAlignment(TextAlign.left),
            ),
            const SizedBox(width: 3),
            _HeaderIconBtn(
              icon: Icons.format_align_center_rounded,
              tooltip: t.whiteboardAlignCenterLabel,
              enabled: true,
              selected: currentAlign == TextAlign.center,
              onTap: () => _setTextAlignment(TextAlign.center),
            ),
            const SizedBox(width: 3),
            _HeaderIconBtn(
              icon: Icons.format_align_right_rounded,
              tooltip: t.whiteboardAlignRightLabel,
              enabled: true,
              selected: currentAlign == TextAlign.right,
              onTap: () => _setTextAlignment(TextAlign.right),
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.format_list_numbered_rounded,
              tooltip: t.whiteboardNumberListLabel,
              enabled: true,
              selected: isNumberedActive,
              onTap: () => _toggleListKind(_NotebookListKind.numbered),
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.format_list_bulleted_rounded,
              tooltip: t.whiteboardBulletListLabel,
              enabled: true,
              selected: isBulletActive,
              onTap: () => _toggleListKind(_NotebookListKind.bullet),
            ),
            if (_language.isRtl) ...[
              const SizedBox(width: 4),
              _HeaderActionChip(
                icon: Icons.auto_fix_high_rounded,
                label: t.whiteboardAutoHarakatLabel,
                selected: false,
                onTap: () => _applyAutoHarakat(),
              ),
              const SizedBox(width: 4),
              _HeaderActionChip(
                icon: Icons.keyboard_alt_rounded,
                label: _language == WhiteboardLanguage.arabiMalayalam
                    ? 'پ چ'
                    : 'عربي + َٰ',
                tooltip: _language == WhiteboardLanguage.arabiMalayalam
                    ? t.whiteboardArabiMalayalamPadLabel
                    : t.whiteboardHarakatPadLabel,
                selected: _showHarakatPad,
                onTap: () =>
                    _bumpState(() => _showHarakatPad = !_showHarakatPad),
              ),
            ],
            const _HeaderBarDivider(),
            _buildLanguagePill(
              t: t,
              onEmerald: true,
            ),
            const SizedBox(width: 5),
            _buildFontSizeStepper(t, onEmerald: true),
            const SizedBox(width: 5),
            Tooltip(
              message: t.whiteboardStyleLabel,
              child: Material(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: _openStylePopover,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: _inkColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.6),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.tune_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const _HeaderBarDivider(),
            _HeaderIconBtn(
              icon: Icons.undo_rounded,
              tooltip: t.undoLabel,
              enabled: _undoStack.isNotEmpty,
              onTap: _undo,
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.redo_rounded,
              tooltip: t.redoLabel,
              enabled: _redoStack.isNotEmpty,
              onTap: _redo,
            ),
            const SizedBox(width: 4),
            _HeaderIconBtn(
              icon: Icons.delete_sweep_rounded,
              tooltip: t.clearLabel,
              enabled: _hasAnyContent,
              onTap: () => _confirmClearBoard(t),
            ),
            const SizedBox(width: 4),
            _HeaderActionChip(
              icon: Icons.save_rounded,
              label: t.whiteboardSaveLabel,
              selected: false,
              onTap: () => unawaited(_openSaveNoteDialog(t)),
            ),
            const SizedBox(width: 4),
            _buildPngPopupButton(t),
            const SizedBox(width: 5),
            _HeaderActionChip(
              icon: Icons.edit_rounded,
              label: t.penLabel,
              selected: penToolbarOpen,
              onTap: () =>
                  ref.read(tvAnnotationProvider.notifier).toggleToolbar(),
            ),
            const SizedBox(width: 4),
            _HeaderActionChip(
              icon: Icons.close_fullscreen_rounded,
              label: t.tvModeExitLabel,
              selected: true,
              selectedBg: const Color(0xFFB91C1C),
              selectedFg: Colors.white,
              onTap: () => unawaited(
                toggleTvMode(context, ref, forceValue: false),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mobile View Lines 2 & 3 directly under Line 1 Emerald AppBar.
  Widget _buildMobileLinesTwoAndThree({
    required AppStrings t,
    required ColorScheme cs,
    required bool isDarkUi,
    required bool supportsRecognition,
    required bool isNumberedActive,
    required bool isBulletActive,
    required bool isBoldActive,
    required TextAlign currentAlign,
  }) {
    final Color barBg = isDarkUi ? const Color(0xFF141A17) : Colors.white;
    final Color borderColor = cs.outlineVariant.withValues(alpha: 0.48);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Mobile Line 2: Writing Modes + Notebook Formatting
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: barBg,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _MobileBarChip(
                  icon: Icons.save_rounded,
                  label: t.whiteboardSaveLabel,
                  selected: false,
                  accent: cs.primary,
                  onTap: () => unawaited(_openSaveNoteDialog(t)),
                ),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  color: borderColor,
                ),
                if (supportsRecognition) ...[
                  _MobileBarChip(
                    icon: Icons.draw_rounded,
                    label: t.whiteboardModeHandwrite,
                    selected: _mode == _WhiteboardMode.handwriteToText,
                    accent: cs.primary,
                    onTap: () => _bumpState(
                      () => _mode = _WhiteboardMode.handwriteToText,
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (_mode == _WhiteboardMode.handwriteToText) ...[
                    _MobileBarIconChip(
                      icon: Icons.bolt_rounded,
                      tooltip: t.whiteboardAutoConvertLabel,
                      selected: _autoConvertEnabled,
                      accent: cs.primary,
                      onTap: () => _bumpState(
                        () => _autoConvertEnabled = !_autoConvertEnabled,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                ],
                _MobileBarChip(
                  icon: Icons.gesture_rounded,
                  label: t.drawModeLabel,
                  selected: _mode == _WhiteboardMode.freehandDraw,
                  accent: cs.primary,
                  onTap: () =>
                      _bumpState(() => _mode = _WhiteboardMode.freehandDraw),
                ),
                const SizedBox(width: 5),
                _MobileBarChip(
                  icon: Icons.keyboard_rounded,
                  label: t.whiteboardAddText,
                  selected: false,
                  accent: cs.primary,
                  onTap: () => _openTextInputDialog(),
                ),
                const SizedBox(width: 5),
                _MobileBarChip(
                  icon: Icons.auto_awesome_rounded,
                  label: t.whiteboardPhoneticLabel,
                  selected: _showSmartBar,
                  accent: cs.primary,
                  onTap: () =>
                      _bumpState(() => _showSmartBar = !_showSmartBar),
                ),
                const SizedBox(width: 5),
                _MobileBarChip(
                  icon: Icons.cleaning_services_rounded,
                  label: t.eraserLabel,
                  selected: _mode == _WhiteboardMode.eraser,
                  accent: const Color(0xFFDC2626),
                  onTap: () => _bumpState(() => _mode = _WhiteboardMode.eraser),
                ),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  color: borderColor,
                ),
                _MobileBarChip(
                  icon: Icons.keyboard_return_rounded,
                  label: t.whiteboardEnterLabel,
                  selected: false,
                  accent: cs.primary,
                  onTap: _pressEnter,
                ),
                const SizedBox(width: 4),
                _MobileBarIconChip(
                  icon: Icons.keyboard_tab_rounded,
                  tooltip: t.whiteboardTabLabel,
                  selected: false,
                  accent: cs.primary,
                  onTap: _pressTab,
                ),
                const SizedBox(width: 4),
                _MobileBarIconChip(
                  icon: Icons.format_list_numbered_rounded,
                  tooltip: t.whiteboardNumberListLabel,
                  selected: isNumberedActive,
                  accent: cs.primary,
                  onTap: () => _toggleListKind(_NotebookListKind.numbered),
                ),
                const SizedBox(width: 4),
                _MobileBarIconChip(
                  icon: Icons.format_list_bulleted_rounded,
                  tooltip: t.whiteboardBulletListLabel,
                  selected: isBulletActive,
                  accent: cs.primary,
                  onTap: () => _toggleListKind(_NotebookListKind.bullet),
                ),
                if (_language.isRtl) ...[
                  const SizedBox(width: 4),
                  _MobileBarChip(
                    icon: Icons.auto_fix_high_rounded,
                    label: t.whiteboardAutoHarakatLabel,
                    selected: false,
                    accent: cs.primary,
                    onTap: () => _applyAutoHarakat(),
                  ),
                  const SizedBox(width: 4),
                  _MobileBarChip(
                    icon: Icons.keyboard_alt_rounded,
                    label: _language == WhiteboardLanguage.arabiMalayalam
                        ? 'پ چ'
                        : 'عربي + َٰ',
                    tooltip: _language == WhiteboardLanguage.arabiMalayalam
                        ? t.whiteboardArabiMalayalamPadLabel
                        : t.whiteboardHarakatPadLabel,
                    selected: _showHarakatPad,
                    accent: cs.primary,
                    onTap: () =>
                        _bumpState(() => _showHarakatPad = !_showHarakatPad),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Mobile Line 3: Language + Font Size + Bold + Align + Colors + Thickness + Grid + Dark Board
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: barBg,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLanguagePill(
                  t: t,
                  onEmerald: false,
                ),
                const SizedBox(width: 6),
                _buildFontSizeStepper(t, onEmerald: false),
                const SizedBox(width: 5),
                _MobileBarIconChip(
                  icon: Icons.format_bold_rounded,
                  tooltip: t.whiteboardBoldLabel,
                  selected: isBoldActive,
                  accent: cs.primary,
                  onTap: _toggleBold,
                ),
                const SizedBox(width: 4),
                _MobileBarIconChip(
                  icon: Icons.format_align_left_rounded,
                  tooltip: t.whiteboardAlignLeftLabel,
                  selected: currentAlign == TextAlign.left,
                  accent: cs.primary,
                  onTap: () => _setTextAlignment(TextAlign.left),
                ),
                const SizedBox(width: 3),
                _MobileBarIconChip(
                  icon: Icons.format_align_center_rounded,
                  tooltip: t.whiteboardAlignCenterLabel,
                  selected: currentAlign == TextAlign.center,
                  accent: cs.primary,
                  onTap: () => _setTextAlignment(TextAlign.center),
                ),
                const SizedBox(width: 3),
                _MobileBarIconChip(
                  icon: Icons.format_align_right_rounded,
                  tooltip: t.whiteboardAlignRightLabel,
                  selected: currentAlign == TextAlign.right,
                  accent: cs.primary,
                  onTap: () => _setTextAlignment(TextAlign.right),
                ),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  color: borderColor,
                ),
                for (final color in _activePalette)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.5),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _selectInkColor(color),
                      child: Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _darkBoard
                              ? const Color(0xFF1F2924)
                              : Colors.transparent,
                          border: Border.all(
                            color: _inkColor.toARGB32() == color.toARGB32()
                                ? AppBranding.accentGold
                                : cs.outlineVariant,
                            width: _inkColor.toARGB32() == color.toARGB32()
                                ? 2.2
                                : 1.0,
                          ),
                        ),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 5),
                Tooltip(
                  message: t.whiteboardThicknessLabel,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _cycleStrokeWidth,
                    child: Container(
                      width: 30,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Container(
                        width: _strokeWidth < 3.0
                            ? 6.0
                            : (_strokeWidth < 5.2 ? 9.5 : 13.0),
                        height: _strokeWidth < 3.0
                            ? 6.0
                            : (_strokeWidth < 5.2 ? 9.5 : 13.0),
                        decoration: BoxDecoration(
                          color: _inkColor == Colors.white ||
                                  _inkColor == const Color(0xFFF8FAFC)
                              ? cs.onSurface
                              : _inkColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                _MobileBarIconChip(
                  icon: Icons.grid_4x4_rounded,
                  tooltip: t.whiteboardGridLabel,
                  selected: _showGrid,
                  accent: cs.primary,
                  onTap: () => _bumpState(() => _showGrid = !_showGrid),
                ),
                const SizedBox(width: 4),
                _MobileBarIconChip(
                  icon: _darkBoard
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  tooltip: t.whiteboardDarkBoardLabel,
                  selected: _darkBoard,
                  accent: AppBranding.accentGold,
                  onTap: () => _toggleDarkBoard(!_darkBoard),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartAssistBar({
    required AppStrings t,
    required ColorScheme cs,
    required bool isDarkUi,
  }) {
    final Color barBg =
        isDarkUi ? const Color(0xFF151C19) : const Color(0xFFF6FBF8);
    final Color borderColor = cs.outlineVariant.withValues(alpha: 0.55);
    final phrases = WhiteboardIntelligence.quickPhrases(_language);
    final contextLine = _formattingTargetLine?.plainText ?? '';

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _phoneticCtrl,
      builder: (ctx, value, _) {
        final phoneticPreview =
            WhiteboardIntelligence.convertPhonetic(value.text);
        final previewOutput = _language == WhiteboardLanguage.malayalam
            ? phoneticPreview.malayalam
            : phoneticPreview.arabiMalayalam;
        final suggestions = WhiteboardIntelligence.suggestWords(
          _language,
          contextLine,
          prefixQuery: value.text,
        );

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          decoration: BoxDecoration(
            color: barBg,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_language == WhiteboardLanguage.arabiMalayalam ||
                  _language == WhiteboardLanguage.malayalam) ...[
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: TextField(
                          controller: _phoneticCtrl,
                          onSubmitted: (_) => _insertPhoneticResult(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            hintText: t.whiteboardPhoneticHint,
                            filled: true,
                            fillColor: isDarkUi
                                ? const Color(0xFF0F1714)
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide: BorderSide(color: borderColor),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (previewOutput.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            previewOutput,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: _language.isRtl
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: _textStyleFor(
                              _language,
                              15,
                              cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        onPressed: _insertPhoneticResult,
                        child: Text(
                          t.whiteboardInsertLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
              ],
              if (suggestions.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        '${t.whiteboardSuggestionsLabel}:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 6),
                      for (final word in suggestions)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 5),
                          child: ActionChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              word,
                              textDirection: _language.isRtl
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: _textStyleFor(
                                _language,
                                _language.isRtl ? 15 : 12.5,
                                cs.onSurface,
                              ),
                            ),
                            onPressed: () {
                              _appendTextToNotebook(
                                word,
                                _language,
                                joinWithSpace: true,
                              );
                              if (_phoneticCtrl.text.isNotEmpty) {
                                _phoneticCtrl.clear();
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              if (phrases.isNotEmpty) ...[
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        '${t.whiteboardPhrasesLabel}:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 6),
                      for (final ph in phrases)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 5),
                          child: ActionChip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor:
                                cs.primaryContainer.withValues(alpha: 0.38),
                            label: Text(
                              ph.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                            onPressed: () => _appendTextToNotebook(
                              ph.text,
                              _language,
                              joinWithSpace: true,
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final tvModeEnabled = ref.watch(
      settingsProvider.select((s) => s.tvModeEnabled),
    );
    final penToolbarOpen = ref.watch(
      tvAnnotationProvider.select((s) => s.isToolbarOpen),
    );
    final cs = Theme.of(context).colorScheme;
    final bool isDarkUi = Theme.of(context).brightness == Brightness.dark;
    final bool supportsRecognition = _inkBridge.isRecognitionSupported;

    final Color headerBg =
        isDarkUi ? AppBranding.darkEmerald : AppBranding.headerEmerald;
    final Color boardBg =
        _darkBoard ? const Color(0xFF0F1714) : const Color(0xFFFCFDFC);
    final Color boardBorder =
        _darkBoard ? const Color(0xFF23332C) : const Color(0xFFD7E2DC);
    final Color gridColor = _darkBoard
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF047857).withValues(alpha: 0.09);

    final _NotebookLine? targetLine = _formattingTargetLine;
    final bool isNumberedActive =
        targetLine?.listKind == _NotebookListKind.numbered;
    final bool isBulletActive =
        targetLine?.listKind == _NotebookListKind.bullet;
    final bool isBoldActive = targetLine?.isBold ?? _isBold;
    final TextAlign currentAlign = targetLine?.effectiveTextAlign ??
        _activeTextAlign ??
        (_language.isRtl ? TextAlign.right : TextAlign.left);

    return Directionality(
      textDirection: t.textDirection,
      child: NoTextScaling(
        child: PopScope(
          canPop: _showGallery,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !_showGallery) {
              _returnToGallery();
            }
          },
          child: Scaffold(
            backgroundColor: boardBg,
            appBar: _buildAppBar(
              t: t,
              headerBg: headerBg,
              tvModeEnabled: tvModeEnabled,
              penToolbarOpen: penToolbarOpen,
              supportsRecognition: supportsRecognition,
              isNumberedActive: isNumberedActive,
              isBulletActive: isBulletActive,
              isBoldActive: isBoldActive,
              currentAlign: currentAlign,
            ),
            body: SafeArea(
              top: false,
              child: _showGallery
                  ? _buildGalleryView(t, cs, isDarkUi)
                  : Column(
                      children: [
                if (!tvModeEnabled)
                  _buildMobileLinesTwoAndThree(
                    t: t,
                    cs: cs,
                    isDarkUi: isDarkUi,
                    supportsRecognition: supportsRecognition,
                    isNumberedActive: isNumberedActive,
                    isBulletActive: isBulletActive,
                    isBoldActive: isBoldActive,
                    currentAlign: currentAlign,
                  ),
                if (_showSmartBar)
                  _buildSmartAssistBar(
                    t: t,
                    cs: cs,
                    isDarkUi: isDarkUi,
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (ctx, constraints) {
                      _viewportSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      final layouts = _measureLineLayouts(_viewportSize.width);
                      final double textHeight = layouts.isEmpty
                          ? 0.0
                          : layouts.last.y + layouts.last.height + 10.0;
                      final double sheetHeight = _computeSheetHeight(textHeight);
                      final double scrollStep =
                          math.max(220.0, _viewportSize.height * 0.65);

                      final _MeasuredLineLayout? selectedLayout =
                          (_selectedLineIndex != null &&
                                  _selectedLineIndex! >= 0 &&
                                  _selectedLineIndex! < layouts.length)
                              ? layouts[_selectedLineIndex!]
                              : null;

                      return Stack(
                        children: [
                          // 1. Scroll-locked Notebook Sheet (scrolls ONLY via side arrow buttons)
                          SingleChildScrollView(
                            controller: _scrollController,
                            physics: const NeverScrollableScrollPhysics(),
                            child: Container(
                              width: _viewportSize.width,
                              height: sheetHeight,
                              color: boardBg,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  if (_showGrid)
                                    Positioned.fill(
                                      child: CustomPaint(
                                        painter: _BoardGridPainter(
                                          color: gridColor,
                                        ),
                                      ),
                                    ),

                                  if (!_hasAnyContent)
                                    SizedBox(
                                      width: _viewportSize.width,
                                      height: _viewportSize.height,
                                      child: IgnorePointer(
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.all(24),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.draw_outlined,
                                                  size: 42,
                                                  color: (_darkBoard
                                                          ? Colors.white
                                                          : cs.primary)
                                                      .withValues(alpha: 0.24),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  t.whiteboardEmptyHint,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: (_darkBoard
                                                            ? Colors.white
                                                            : cs.onSurfaceVariant)
                                                        .withValues(alpha: 0.48),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                  // Rendered Notebook Text Lines (non-blocking so strokes over text flow 0ms)
                                  Positioned(
                                    top: 18.0,
                                    left: 0,
                                    right: 0,
                                    child: IgnorePointer(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (int i = 0; i < _lines.length; i++)
                                            _buildNotebookLineVisual(
                                              i,
                                              _lines[i],
                                              layouts[i],
                                              cs,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Unified Canvas Pointer (Single-Tap Nuqta Dots + Drag Strokes + Line Tap Selection)
                                  Positioned.fill(
                                    child: Listener(
                                      behavior: HitTestBehavior.translucent,
                                      onPointerDown: (e) =>
                                          _onCanvasPointerDown(e, layouts),
                                      onPointerMove: _onCanvasPointerMove,
                                      onPointerUp: (e) =>
                                          _onCanvasPointerUpOrCancel(
                                        e.pointer,
                                        cancelled: false,
                                      ),
                                      onPointerCancel: (e) =>
                                          _onCanvasPointerUpOrCancel(
                                        e.pointer,
                                        cancelled: true,
                                      ),
                                      child: CustomPaint(
                                        painter: _WhiteboardStrokesPainter(
                                          strokes: _strokes,
                                          activeStroke: _activeStroke,
                                          pendingHandwriting:
                                              _pendingHandwriting,
                                          activePendingStroke:
                                              _activePendingStroke,
                                          pendingColor: _inkColor,
                                          pendingWidth: _strokeWidth,
                                        ),
                                        size: Size(
                                          _viewportSize.width,
                                          sheetHeight,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Selected Line Frame + Top Corner Edit + Bottom-Right Corner Close
                                  if (selectedLayout != null) ...[
                                    Positioned(
                                      left: selectedLayout.tightRect.left,
                                      top: selectedLayout.tightRect.top,
                                      width: selectedLayout.tightRect.width,
                                      height: selectedLayout.tightRect.height,
                                      child: IgnorePointer(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: cs.primary
                                                  .withValues(alpha: 0.78),
                                              width: 1.4,
                                            ),
                                            color: cs.primary
                                                .withValues(alpha: 0.05),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Top Corner: Edit Button
                                    Positioned(
                                      left: math.max(
                                        4.0,
                                        selectedLayout.tightRect.left - 8.0,
                                      ),
                                      top: math.max(
                                        2.0,
                                        selectedLayout.tightRect.top - 14.0,
                                      ),
                                      child: _CornerActionBadge(
                                        icon: Icons.edit_rounded,
                                        bgColor: AppBranding.headerEmerald,
                                        fgColor: Colors.white,
                                        tooltip: t.whiteboardAddText,
                                        onTap: () => _openTextInputDialog(
                                          editLineIndex: selectedLayout.index,
                                        ),
                                      ),
                                    ),
                                    // Bottom-Right Corner: Close / Delete Button
                                    Positioned(
                                      left:
                                          (selectedLayout.tightRect.right - 16.0)
                                              .clamp(
                                        4.0,
                                        math.max(
                                          4.0,
                                          _viewportSize.width - 36.0,
                                        ),
                                      ),
                                      top:
                                          selectedLayout.tightRect.bottom - 14.0,
                                      child: _CornerActionBadge(
                                        icon: Icons.close_rounded,
                                        bgColor: const Color(0xFFDC2626),
                                        fgColor: Colors.white,
                                        tooltip: t.clearLabel,
                                        onTap: () => _deleteLineAt(
                                          selectedLayout.index,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),

                          // 2. Right-Side Vertical Scroll Arrows (ONLY way to scroll page)
                          Positioned(
                            right: 10,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _SideScrollArrowButton(
                                    icon: Icons.keyboard_arrow_up_rounded,
                                    tooltip: t.whiteboardScrollUpLabel,
                                    darkBoard: _darkBoard,
                                    onTap: () => _scrollByDelta(-scrollStep),
                                    onLongPress: _jumpToTop,
                                  ),
                                  const SizedBox(height: 10),
                                  _SideScrollArrowButton(
                                    icon: Icons.keyboard_arrow_down_rounded,
                                    tooltip: t.whiteboardScrollDownLabel,
                                    darkBoard: _darkBoard,
                                    onTap: () => _scrollByDelta(
                                      scrollStep,
                                      expandIfAtBottom: true,
                                    ),
                                    onLongPress: _jumpToBottom,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 3. Manual Convert Pill
                          if (supportsRecognition &&
                              (_pendingHandwriting.isNotEmpty ||
                                  _isRecognizing))
                            Positioned(
                              bottom: 14,
                              left: 14,
                              right: 64,
                              child: Center(
                                child: Material(
                                  color: AppBranding.darkEmerald,
                                  elevation: 6,
                                  borderRadius: BorderRadius.circular(14),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_isRecognizing) ...[
                                          const SizedBox(
                                            width: 15,
                                            height: 15,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        FilledButton.tonalIcon(
                                          style: FilledButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                            backgroundColor:
                                                AppBranding.accentGold,
                                            foregroundColor:
                                                const Color(0xFF1A1400),
                                          ),
                                          onPressed: _isRecognizing
                                              ? null
                                              : _convertPendingStrokes,
                                          icon: const Icon(
                                            Icons.auto_fix_high_rounded,
                                            size: 16,
                                          ),
                                          label: Text(
                                            t.whiteboardConvertNow,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          tooltip: t.undoLabel,
                                          onPressed: _undo,
                                          icon: const Icon(
                                            Icons.undo_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          tooltip: t.clearLabel,
                                          onPressed: () {
                                            setState(() {
                                              _pendingHandwriting = const [];
                                              _activePendingStroke = null;
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                          // 5. Alternative Candidates Strip
                          else if (_lastCandidates.length > 1 &&
                              _lastConversionTarget != null)
                            Positioned(
                              bottom: 14,
                              left: 14,
                              right: 64,
                              child: Center(
                                child: Material(
                                  color: isDarkUi
                                      ? const Color(0xE6141A17)
                                      : Colors.white.withValues(alpha: 0.95),
                                  elevation: 5,
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: boardBorder),
                                    ),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (final cand in _lastCandidates)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 3,
                                              ),
                                              child: ActionChip(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                label: Text(
                                                  cand,
                                                  textDirection: _language.isRtl
                                                      ? TextDirection.rtl
                                                      : TextDirection.ltr,
                                                  style: _textStyleFor(
                                                    _language,
                                                    16,
                                                    cs.onSurface,
                                                  ),
                                                ),
                                                onPressed: () =>
                                                    _applyCandidateReplacement(
                                                  cand,
                                                ),
                                              ),
                                            ),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: () => setState(() {
                                              _lastCandidates = const [];
                                              _lastConversionTarget = null;
                                            }),
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 17,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // 6. Floating Movable/Resizable/Minimizable RTL Keyboard (Arabi-Malayalam + Full Arabic & Harakat)
                          if (_showHarakatPad && _language.isRtl)
                            WhiteboardArabiMalayalamFloatingKeyboard(
                              strings: t,
                              language: _language,
                              isDarkUi: isDarkUi,
                              activeLineText: _activeKeypadLineText,
                              cursorClusterIndex: _cursorClusterIndex,
                              boardSize: _viewportSize,
                              offset: _floatingKbOffset,
                              sizeLevel: _floatingKbSizeLevel,
                              customWidthDelta: _floatingKbWidthDelta,
                              isMinimized: _floatingKbMinimized,
                              onOffsetChanged: (next) =>
                                  setState(() => _floatingKbOffset = next),
                              onSizeLevelChanged: (lvl) => setState(() {
                                _floatingKbSizeLevel = lvl;
                                _floatingKbWidthDelta = 0.0;
                              }),
                              onWidthDeltaChanged: (delta) =>
                                  setState(() => _floatingKbWidthDelta = delta),
                              onToggleMinimize: () => setState(
                                () => _floatingKbMinimized =
                                    !_floatingKbMinimized,
                              ),
                              onSelectCluster: (idx) =>
                                  setState(() => _cursorClusterIndex = idx),
                              onTapHarakat: _onKeypadTapHarakat,
                              onTapLetter: _onKeypadTapLetter,
                              onClearClusterHarakat:
                                  _onKeypadClearClusterHarakat,
                              onAutoHarakat: () => _applyAutoHarakat(),
                              onMovePrevCluster: () => _moveClusterCursor(-1),
                              onMoveNextCluster: () => _moveClusterCursor(1),
                              onBackspace: _onKeypadBackspace,
                              onEnter: _pressEnter,
                              onClose: () => setState(() {
                                _showHarakatPad = false;
                                _floatingKbMinimized = false;
                              }),
                              arabiMalayalamStyle: (sz, col) => _textStyleFor(
                                _language,
                                sz,
                                col,
                              ),
                            ),
                        ],
                      );
                    },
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

  Widget _buildNotebookLineVisual(
    int index,
    _NotebookLine line,
    _MeasuredLineLayout layout,
    ColorScheme cs,
  ) {
    final bool isActiveAppend =
        _appendLineIndex == index && _selectedLineIndex == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        layout.padLeft,
        0,
        layout.padRight,
        10.0,
      ),
      child: Container(
        width: layout.maxWidth,
        decoration: (isActiveAppend && line.isEmptyText)
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: cs.primary.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
              )
            : null,
        child: Text.rich(
          _buildLineTextSpan(line),
          textDirection: line.primaryLanguage.isRtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          textAlign: line.effectiveTextAlign,
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

class _CornerActionBadge extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color fgColor;
  final String tooltip;
  final VoidCallback onTap;

  const _CornerActionBadge({
    required this.icon,
    required this.bgColor,
    required this.fgColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bgColor,
        elevation: 4,
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white, width: 1.5),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, size: 15, color: fgColor),
          ),
        ),
      ),
    );
  }
}

class _MobileBarChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? tooltip;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _MobileBarChip({
    required this.icon,
    required this.label,
    this.tooltip,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip ?? label,
      child: Material(
        color: selected
            ? accent.withValues(alpha: 0.16)
            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected
                    ? accent.withValues(alpha: 0.85)
                    : cs.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 14.5,
                  color: selected ? accent : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? accent : cs.onSurface,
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

class _MobileBarIconChip extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _MobileBarIconChip({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected
            ? accent.withValues(alpha: 0.18)
            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            width: 30,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected
                    ? accent.withValues(alpha: 0.85)
                    : cs.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Icon(
              icon,
              size: 16,
              color: selected ? accent : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SideScrollArrowButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool darkBoard;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _SideScrollArrowButton({
    required this.icon,
    required this.tooltip,
    required this.darkBoard,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = darkBoard
        ? const Color(0xCC1E2924)
        : Colors.white.withValues(alpha: 0.92);
    final Color fg =
        darkBoard ? AppBranding.accentGold : AppBranding.headerEmerald;
    final Color border = darkBoard
        ? Colors.white.withValues(alpha: 0.18)
        : AppBranding.headerEmerald.withValues(alpha: 0.28);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        elevation: 4,
        shape: CircleBorder(
          side: BorderSide(color: border, width: 1.2),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 26, color: fg),
          ),
        ),
      ),
    );
  }
}

class _HeaderBarDivider extends StatelessWidget {
  const _HeaderBarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 7),
      color: Colors.white.withValues(alpha: 0.24),
    );
  }
}

class _HeaderActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? tooltip;
  final bool selected;
  final Color? selectedBg;
  final Color? selectedFg;
  final VoidCallback onTap;

  const _HeaderActionChip({
    required this.icon,
    required this.label,
    this.tooltip,
    required this.selected,
    this.selectedBg,
    this.selectedFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = selected
        ? (selectedBg ?? AppBranding.accentGold)
        : Colors.white.withValues(alpha: 0.14);
    final Color fg =
        selected ? (selectedFg ?? const Color(0xFF1A1400)) : Colors.white;

    return Tooltip(
      message: tooltip ?? label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: fg,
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

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final bool selected;
  final VoidCallback onTap;

  const _HeaderIconBtn({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = selected
        ? AppBranding.accentGold
        : Colors.white.withValues(alpha: enabled ? 0.16 : 0.06);
    final Color fg = selected
        ? const Color(0xFF1A1400)
        : (enabled ? Colors.white : Colors.white38);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 17, color: fg),
          ),
        ),
      ),
    );
  }
}



class _BoardGridPainter extends CustomPainter {
  final Color color;

  const _BoardGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    const double step = 28.0;
    for (double y = step; y < size.height; y += step) {
      for (double x = step; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.15, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BoardGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _WhiteboardStrokesPainter extends CustomPainter {
  final List<_BoardStroke> strokes;
  final _BoardStroke? activeStroke;
  final List<_PendingStroke> pendingHandwriting;
  final _PendingStroke? activePendingStroke;
  final Color pendingColor;
  final double pendingWidth;

  const _WhiteboardStrokesPainter({
    required this.strokes,
    required this.activeStroke,
    required this.pendingHandwriting,
    required this.activePendingStroke,
    required this.pendingColor,
    required this.pendingWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      drawSmoothPath(canvas, s.points, s.color, s.width);
    }
    if (activeStroke != null) {
      drawSmoothPath(
        canvas,
        activeStroke!.points,
        activeStroke!.color,
        activeStroke!.width,
      );
    }
    for (final p in pendingHandwriting) {
      drawSmoothPath(
        canvas,
        p.offsets,
        pendingColor.withValues(alpha: 0.72),
        math.max(3.2, pendingWidth),
      );
    }
    if (activePendingStroke != null) {
      drawSmoothPath(
        canvas,
        activePendingStroke!.offsets,
        pendingColor.withValues(alpha: 0.82),
        math.max(3.2, pendingWidth),
      );
    }
  }

  static void drawSmoothPath(
    Canvas canvas,
    List<Offset> points,
    Color color,
    double width,
  ) {
    if (points.isEmpty) return;
    if (points.length == 1 ||
        (points.length == 2 && (points.first - points.last).distance < 2.2)) {
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawCircle(
        points.first,
        math.max(2.2, width * 0.62),
        dotPaint,
      );
      return;
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length - 1; i++) {
      final midX = (points[i].dx + points[i + 1].dx) / 2;
      final midY = (points[i].dy + points[i + 1].dy) / 2;
      path.quadraticBezierTo(points[i].dx, points[i].dy, midX, midY);
    }
    path.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WhiteboardStrokesPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.activeStroke != activeStroke ||
        oldDelegate.pendingHandwriting != pendingHandwriting ||
        oldDelegate.activePendingStroke != activePendingStroke ||
        oldDelegate.pendingColor != pendingColor ||
        oldDelegate.pendingWidth != pendingWidth;
  }
}

class _SavedNoteThumbnailPainter extends CustomPainter {
  final SavedWhiteboardNote note;
  final TextStyle Function(
    WhiteboardLanguage lang,
    double fontSize,
    Color color,
    bool isBold,
  ) textStyleResolver;

  const _SavedNoteThumbnailPainter({
    required this.note,
    required this.textStyleResolver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Color bg =
        note.darkBoard ? const Color(0xFF0F1714) : const Color(0xFFFCFDFC);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    if (note.showGrid) {
      final gridPaint = Paint()
        ..color = note.darkBoard
            ? Colors.white.withValues(alpha: 0.08)
            : const Color(0xFF047857).withValues(alpha: 0.10);
      const double step = 14.0;
      for (double y = step; y < size.height; y += step) {
        for (double x = step; x < size.width; x += step) {
          canvas.drawCircle(Offset(x, y), 0.75, gridPaint);
        }
      }
    }

    // Draw scaled text lines preview
    double yCursor = 8.0;
    int drawnLines = 0;
    for (final line in note.lines) {
      final hasText = line.spans.any((sp) => sp.text.trim().isNotEmpty);
      if (!hasText) continue;
      final lineLang = WhiteboardStorageService.parseLanguage(
        line.primaryLanguage,
      );
      final align = line.textAlign == 'center'
          ? TextAlign.center
          : line.textAlign == 'left'
              ? TextAlign.left
              : line.textAlign == 'right'
                  ? TextAlign.right
                  : (lineLang.isRtl ? TextAlign.right : TextAlign.left);

      final spanChildren = <InlineSpan>[];
      for (final sp in line.spans) {
        if (sp.text.isEmpty) continue;
        final spLang = WhiteboardStorageService.parseLanguage(sp.language);
        final scaledSz = (sp.fontSize * 0.28).clamp(8.5, 14.0);
        spanChildren.add(
          TextSpan(
            text: sp.text,
            style: textStyleResolver(
              spLang,
              scaledSz,
              Color(sp.colorValue),
              sp.isBold,
            ).copyWith(height: 1.35),
          ),
        );
      }

      if (spanChildren.isEmpty) continue;
      final tp = TextPainter(
        text: TextSpan(children: spanChildren),
        textDirection: lineLang.isRtl ? TextDirection.rtl : TextDirection.ltr,
        textAlign: align,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: math.max(20.0, size.width - 16.0));
      tp.paint(canvas, Offset(8.0, yCursor));
      yCursor += tp.height + 2.0;
      tp.dispose();
      drawnLines++;
      if (drawnLines >= 5 || yCursor >= size.height - 6.0) break;
    }

    // Draw scaled ink strokes
    if (note.strokes.isNotEmpty) {
      double maxX = 760.0;
      double maxY = 440.0;
      for (final st in note.strokes) {
        for (final pt in st.points) {
          if (pt.length >= 2) {
            if (pt[0] > maxX) maxX = pt[0];
            if (pt[1] > maxY) maxY = pt[1];
          }
        }
      }
      final double sx = size.width / maxX;
      final double sy = size.height / maxY;
      final double scale = math.min(sx, sy);

      for (final st in note.strokes) {
        final pts = st.points
            .where((p) => p.length >= 2)
            .map((p) => Offset(p[0] * scale, p[1] * scale))
            .toList();
        if (pts.isEmpty) continue;
        _WhiteboardStrokesPainter.drawSmoothPath(
          canvas,
          pts,
          Color(st.colorValue),
          math.max(1.1, st.width * scale),
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SavedNoteThumbnailPainter oldDelegate) =>
      oldDelegate.note != note;
}
