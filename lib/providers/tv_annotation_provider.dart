import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TvAnnotationTool { highlighter, pen, eraser }

class TvAnnotationStroke {
  final List<Offset> points;
  final TvAnnotationTool tool;
  final Color color;
  final double strokeWidth;

  const TvAnnotationStroke({
    required this.points,
    required this.tool,
    required this.color,
    required this.strokeWidth,
  });

  TvAnnotationStroke copyWith({
    List<Offset>? points,
    TvAnnotationTool? tool,
    Color? color,
    double? strokeWidth,
  }) {
    return TvAnnotationStroke(
      points: points ?? this.points,
      tool: tool ?? this.tool,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }
}

class TvAnnotationState {
  final bool isToolbarOpen;
  final bool isDrawingActive;
  final TvAnnotationTool activeTool;
  final Color highlighterColor;
  final Color penColor;
  final double highlighterWidth;
  final double penWidth;
  final List<TvAnnotationStroke> strokes;
  final TvAnnotationStroke? activeStroke;

  const TvAnnotationState({
    this.isToolbarOpen = false,
    this.isDrawingActive = false,
    this.activeTool = TvAnnotationTool.highlighter,
    this.highlighterColor = const Color(0xFFFACC15),
    this.penColor = const Color(0xFFEF4444),
    this.highlighterWidth = 22.0,
    this.penWidth = 3.8,
    this.strokes = const [],
    this.activeStroke,
  });

  static const List<Color> highlighterPalette = [
    Color(0xFFFACC15), // Golden Yellow
    Color(0xFF34D399), // Mint Emerald
    Color(0xFFFB7185), // Coral Rose
    Color(0xFF38BDF8), // Sky Blue
    Color(0xFFC084FC), // Soft Violet
  ];

  static const List<Color> penPalette = [
    Color(0xFFEF4444), // Crimson
    Color(0xFF10B981), // Emerald
    Color(0xFF2563EB), // Royal Blue
    Color(0xFFF59E0B), // Gold Amber
    Color(0xFF111827), // Deep Ink
    Color(0xFFFFFFFF), // White
  ];

  Color get activeColor =>
      activeTool == TvAnnotationTool.highlighter ? highlighterColor : penColor;

  double get activeStrokeWidth =>
      activeTool == TvAnnotationTool.highlighter ? highlighterWidth : penWidth;

  bool get hasAnyInk => strokes.isNotEmpty || activeStroke != null;

  TvAnnotationState copyWith({
    bool? isToolbarOpen,
    bool? isDrawingActive,
    TvAnnotationTool? activeTool,
    Color? highlighterColor,
    Color? penColor,
    double? highlighterWidth,
    double? penWidth,
    List<TvAnnotationStroke>? strokes,
    TvAnnotationStroke? activeStroke,
    bool clearActiveStroke = false,
  }) {
    return TvAnnotationState(
      isToolbarOpen: isToolbarOpen ?? this.isToolbarOpen,
      isDrawingActive: isDrawingActive ?? this.isDrawingActive,
      activeTool: activeTool ?? this.activeTool,
      highlighterColor: highlighterColor ?? this.highlighterColor,
      penColor: penColor ?? this.penColor,
      highlighterWidth: highlighterWidth ?? this.highlighterWidth,
      penWidth: penWidth ?? this.penWidth,
      strokes: strokes ?? this.strokes,
      activeStroke:
          clearActiveStroke ? null : (activeStroke ?? this.activeStroke),
    );
  }
}

class TvAnnotationNotifier extends StateNotifier<TvAnnotationState> {
  TvAnnotationNotifier() : super(const TvAnnotationState());

  void toggleToolbar() {
    if (state.isToolbarOpen) {
      state = state.copyWith(
        isToolbarOpen: false,
        isDrawingActive: false,
        clearActiveStroke: true,
      );
    } else {
      state = state.copyWith(
        isToolbarOpen: true,
        isDrawingActive: true,
      );
    }
  }

  void closeToolbar() {
    state = state.copyWith(
      isToolbarOpen: false,
      isDrawingActive: false,
      clearActiveStroke: true,
    );
  }

  void setDrawingActive(bool active) {
    state = state.copyWith(
      isDrawingActive: active,
      clearActiveStroke: !active,
    );
  }

  void selectTool(TvAnnotationTool tool) {
    state = state.copyWith(
      activeTool: tool,
      isDrawingActive: true,
      clearActiveStroke: true,
    );
  }

  void selectColor(Color color) {
    if (state.activeTool == TvAnnotationTool.highlighter) {
      state = state.copyWith(
        highlighterColor: color,
        isDrawingActive: true,
      );
    } else {
      state = state.copyWith(
        activeTool: TvAnnotationTool.pen,
        penColor: color,
        isDrawingActive: true,
      );
    }
  }

  void cycleStrokeWidth() {
    if (state.activeTool == TvAnnotationTool.highlighter) {
      final double next;
      if (state.highlighterWidth < 18) {
        next = 22.0;
      } else if (state.highlighterWidth < 26) {
        next = 30.0;
      } else {
        next = 14.0;
      }
      state = state.copyWith(highlighterWidth: next);
    } else {
      final double next;
      if (state.penWidth < 3.0) {
        next = 3.8;
      } else if (state.penWidth < 5.0) {
        next = 6.5;
      } else {
        next = 2.4;
      }
      state = state.copyWith(penWidth: next);
    }
  }

  void startInteraction(Offset localPoint) {
    if (!state.isDrawingActive) return;
    if (state.activeTool == TvAnnotationTool.eraser) {
      eraseNear(localPoint);
      return;
    }
    state = state.copyWith(
      activeStroke: TvAnnotationStroke(
        points: [localPoint],
        tool: state.activeTool,
        color: state.activeColor,
        strokeWidth: state.activeStrokeWidth,
      ),
    );
  }

  void updateInteraction(Offset localPoint) {
    if (!state.isDrawingActive) return;
    if (state.activeTool == TvAnnotationTool.eraser) {
      eraseNear(localPoint);
      return;
    }
    final active = state.activeStroke;
    if (active == null) {
      startInteraction(localPoint);
      return;
    }
    if (active.points.isNotEmpty &&
        (active.points.last - localPoint).distanceSquared < 2.25) {
      return;
    }
    state = state.copyWith(
      activeStroke: active.copyWith(points: [...active.points, localPoint]),
    );
  }

  void endInteraction() {
    final active = state.activeStroke;
    if (active == null) return;
    final List<Offset> finalPoints = active.points.length == 1
        ? [active.points.first, active.points.first + const Offset(0.5, 0.5)]
        : active.points;
    state = state.copyWith(
      strokes: [...state.strokes, active.copyWith(points: finalPoints)],
      clearActiveStroke: true,
    );
  }

  void eraseNear(Offset point) {
    if (state.strokes.isEmpty) return;
    bool removedAny = false;
    final remaining = <TvAnnotationStroke>[];
    for (final s in state.strokes) {
      final threshold = (s.strokeWidth * 0.65).clamp(16.0, 28.0);
      final thresholdSq = threshold * threshold;
      bool hit = false;
      for (final p in s.points) {
        if ((p - point).distanceSquared <= thresholdSq) {
          hit = true;
          break;
        }
      }
      if (hit) {
        removedAny = true;
      } else {
        remaining.add(s);
      }
    }
    if (removedAny) {
      state = state.copyWith(strokes: remaining);
    }
  }

  void undo() {
    if (state.activeStroke != null) {
      state = state.copyWith(clearActiveStroke: true);
      return;
    }
    if (state.strokes.isEmpty) return;
    state = state.copyWith(
      strokes: state.strokes.sublist(0, state.strokes.length - 1),
    );
  }

  void clearStrokes() {
    state = state.copyWith(
      strokes: const [],
      clearActiveStroke: true,
    );
  }

  void resetAll() {
    state = const TvAnnotationState();
  }
}

final tvAnnotationProvider =
    StateNotifierProvider<TvAnnotationNotifier, TvAnnotationState>(
  (ref) => TvAnnotationNotifier(),
);
