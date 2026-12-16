import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../providers/quran_providers.dart';
import '../providers/tv_annotation_provider.dart';
import 'tv_mode_widgets.dart';

/// Global TV Mode Highlighter, Pen & Eraser overlay mounted in MaterialApp.builder
/// so teachers can annotate live over any page (Quran, Tajweed, Salah, Home, Calendar, etc.).
class TvAnnotationOverlay extends ConsumerWidget {
  final Widget child;

  const TvAnnotationOverlay({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool tvModeEnabled = ref.watch(
      settingsProvider.select((s) => s.tvModeEnabled),
    );
    final TvAnnotationState state = ref.watch(tvAnnotationProvider);
    final t = ref.watch(stringsProvider);

    if (!tvModeEnabled) {
      return child;
    }

    final bool showCanvas = state.hasAnyInk ||
        (state.isToolbarOpen && state.isDrawingActive);
    final bool capturePointer = state.isToolbarOpen && state.isDrawingActive;

    return Stack(
      children: [
        child,

        if (showCanvas)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !capturePointer,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) {
                  final notifier = ref.read(tvAnnotationProvider.notifier);
                  if (state.activeTool == TvAnnotationTool.eraser) {
                    notifier.eraseNear(d.localPosition);
                  } else {
                    notifier.startInteraction(d.localPosition);
                    notifier.endInteraction();
                  }
                },
                onPanStart: (d) => ref
                    .read(tvAnnotationProvider.notifier)
                    .startInteraction(d.localPosition),
                onPanUpdate: (d) => ref
                    .read(tvAnnotationProvider.notifier)
                    .updateInteraction(d.localPosition),
                onPanEnd: (_) =>
                    ref.read(tvAnnotationProvider.notifier).endInteraction(),
                onPanCancel: () =>
                    ref.read(tvAnnotationProvider.notifier).endInteraction(),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _TvAnnotationPainter(
                      strokes: state.strokes,
                      activeStroke: state.activeStroke,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
          ),

        if (state.isToolbarOpen)
          Positioned(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
            left: 12,
            right: 12,
            child: Align(
              alignment: Alignment.topCenter,
              child: NoTextScaling(
                child: Directionality(
                  textDirection: t.textDirection,
                  child: _SlimTvAnnotationToolbar(
                    state: state,
                    strings: t,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SlimTvAnnotationToolbar extends ConsumerWidget {
  final TvAnnotationState state;
  final AppStrings strings;

  const _SlimTvAnnotationToolbar({
    required this.state,
    required this.strings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(tvAnnotationProvider.notifier);
    final List<Color> palette =
        state.activeTool == TvAnnotationTool.highlighter
            ? TvAnnotationState.highlighterPalette
            : TvAnnotationState.penPalette;
    final Color selectedColor = state.activeColor;
    final double widthDotDiameter = state.activeTool == TvAnnotationTool.highlighter
        ? (state.highlighterWidth < 18
            ? 8.0
            : (state.highlighterWidth < 26 ? 12.0 : 16.0))
        : (state.penWidth < 3.0 ? 5.0 : (state.penWidth < 5.0 ? 8.5 : 12.0));

    return Material(
      color: const Color(0xEB101915),
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 780),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Draw / Scroll Pass-through Switch
              _ToolbarModeChip(
                icon: state.isDrawingActive
                    ? Icons.touch_app_rounded
                    : Icons.pan_tool_alt_rounded,
                label: state.isDrawingActive
                    ? strings.drawModeLabel
                    : strings.scrollModeLabel,
                active: state.isDrawingActive,
                activeColor: AppBranding.accentGold,
                activeTextColor: const Color(0xFF1A1400),
                onTap: () => notifier.setDrawingActive(!state.isDrawingActive),
              ),

              const _ToolbarDivider(),

              // Highlighter Tool
              _ToolbarToolButton(
                icon: Icons.brush_rounded,
                tooltip: strings.highlighterLabel,
                label: strings.highlighterLabel,
                selected: state.isDrawingActive &&
                    state.activeTool == TvAnnotationTool.highlighter,
                accent: state.highlighterColor,
                onTap: () => notifier.selectTool(TvAnnotationTool.highlighter),
              ),
              const SizedBox(width: 4),

              // Pen Tool
              _ToolbarToolButton(
                icon: Icons.edit_rounded,
                tooltip: strings.penLabel,
                label: strings.penLabel,
                selected: state.isDrawingActive &&
                    state.activeTool == TvAnnotationTool.pen,
                accent: state.penColor,
                onTap: () => notifier.selectTool(TvAnnotationTool.pen),
              ),
              const SizedBox(width: 4),

              // Eraser Tool
              _ToolbarToolButton(
                icon: Icons.cleaning_services_rounded,
                tooltip: strings.eraserLabel,
                selected: state.isDrawingActive &&
                    state.activeTool == TvAnnotationTool.eraser,
                accent: const Color(0xFFFCA5A5),
                onTap: () => notifier.selectTool(TvAnnotationTool.eraser),
              ),

              const _ToolbarDivider(),

              // Color Swatches
              for (final color in palette)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => notifier.selectColor(color),
                    child: Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedColor.toARGB32() == color.toARGB32() &&
                                  state.activeTool != TvAnnotationTool.eraser
                              ? AppBranding.accentGold
                              : Colors.white.withValues(alpha: 0.25),
                          width: selectedColor.toARGB32() == color.toARGB32() &&
                                  state.activeTool != TvAnnotationTool.eraser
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

              const SizedBox(width: 4),

              // Stroke Width Cycle
              Semantics(
                button: true,
                label: 'Stroke width',
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: notifier.cycleStrokeWidth,
                  child: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Container(
                      width: widthDotDiameter,
                      height: widthDotDiameter,
                      decoration: BoxDecoration(
                        color: state.activeTool == TvAnnotationTool.highlighter
                            ? state.highlighterColor.withValues(alpha: 0.85)
                            : Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),

              const _ToolbarDivider(),

              // Undo
              Semantics(
                button: true,
                label: strings.undoLabel,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: state.hasAnyInk ? notifier.undo : null,
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Icon(
                      Icons.undo_rounded,
                      size: 19,
                      color: state.hasAnyInk
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),

              // Clear All
              Semantics(
                button: true,
                label: strings.clearLabel,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: state.hasAnyInk ? notifier.clearStrokes : null,
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Icon(
                      Icons.delete_sweep_rounded,
                      size: 19,
                      color: state.hasAnyInk
                          ? const Color(0xFFFCA5A5)
                          : Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 2),

              // Close Toolbar
              Semantics(
                button: true,
                label: strings.closeLabel,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: notifier.closeToolbar,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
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

class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 7),
      color: Colors.white.withValues(alpha: 0.16),
    );
  }
}

class _ToolbarModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final Color activeTextColor;
  final VoidCallback onTap;

  const _ToolbarModeChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.activeTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? activeColor : Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: active ? activeTextColor : Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: active ? activeTextColor : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarToolButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final String? label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _ToolbarToolButton({
    required this.icon,
    required this.tooltip,
    this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: selected
            ? Colors.white.withValues(alpha: 0.22)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? 8 : 7,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: selected
                  ? Border.all(color: accent.withValues(alpha: 0.9), width: 1.4)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? accent : Colors.white.withValues(alpha: 0.85),
                ),
                if (label != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.85),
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

class _TvAnnotationPainter extends CustomPainter {
  final List<TvAnnotationStroke> strokes;
  final TvAnnotationStroke? activeStroke;

  const _TvAnnotationPainter({
    required this.strokes,
    required this.activeStroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _paintStroke(canvas, stroke);
    }
    if (activeStroke != null) {
      _paintStroke(canvas, activeStroke!);
    }
  }

  void _paintStroke(Canvas canvas, TvAnnotationStroke stroke) {
    if (stroke.points.isEmpty) return;

    final bool isHighlighter = stroke.tool == TvAnnotationTool.highlighter;
    final paint = Paint()
      ..color = isHighlighter
          ? stroke.color.withValues(alpha: 0.34)
          : stroke.color
      ..strokeWidth = stroke.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final path = Path();
    path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
    if (stroke.points.length == 1) {
      path.lineTo(
        stroke.points.first.dx + 0.5,
        stroke.points.first.dy + 0.5,
      );
    } else {
      for (int i = 1; i < stroke.points.length - 1; i++) {
        final midX = (stroke.points[i].dx + stroke.points[i + 1].dx) / 2;
        final midY = (stroke.points[i].dy + stroke.points[i + 1].dy) / 2;
        path.quadraticBezierTo(
          stroke.points[i].dx,
          stroke.points[i].dy,
          midX,
          midY,
        );
      }
      path.lineTo(stroke.points.last.dx, stroke.points.last.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TvAnnotationPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.activeStroke != activeStroke;
  }
}
