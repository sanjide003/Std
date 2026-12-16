import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_branding.dart';
import '../core/theme/app_typography.dart';
import '../providers/quran_providers.dart';
import '../providers/tv_annotation_provider.dart';
import '../services/web_platform_bridge.dart';
import 'web_pwa_widgets.dart';

/// Applies OS-level landscape lock & immersive UI on native devices,
/// and triggers fullscreen + landscape orientation lock on Web browsers.
Future<void> applyTvModePlatformState(bool enabled) async {
  try {
    if (enabled) {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await SystemChrome.setPreferredOrientations(const []);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  } catch (_) {}

  if (kIsWeb) {
    await WebPlatformBridge.instance.setTvModeBrowser(enabled);
  }
}

/// Prevents double-scaling on explicit pixel-sized typography (Arabic / Translation)
/// when the root MaterialApp TextScaler is active.
class NoTextScaling extends StatelessWidget {
  final Widget child;

  const NoTextScaling({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: child,
    );
  }
}

/// Toggles TV / Classroom Mode, persists preference, applies landscape/fullscreen,
/// and displays a sleek top banner without overlapping drawers.
Future<void> toggleTvMode(
  BuildContext context,
  WidgetRef ref, {
  bool? forceValue,
}) async {
  final current = ref.read(settingsProvider);
  final next = forceValue ?? !current.tvModeEnabled;
  if (next == current.tvModeEnabled && forceValue != null) return;

  final t = ref.read(stringsProvider);
  await applyTvModePlatformState(next);

  await ref.read(settingsProvider.notifier).updateWith((cur) {
    final double nextTextScale;
    if (next && cur.tvFontScale < 1.25) {
      nextTextScale = 1.35;
    } else if (!next && (cur.tvFontScale - 1.35).abs() < 0.02) {
      nextTextScale = 1.0;
    } else {
      nextTextScale = cur.tvFontScale;
    }
    final synced = AppTypography.withLockedTranslationSize(
      cur,
      cur.translationFontSize,
    );
    return synced.copyWith(
      tvModeEnabled: next,
      tvFontScale: nextTextScale,
    );
  });

  if (!context.mounted) return;
  showTopForegroundNotice(
    context,
    message: next ? t.tvModeEnabledNotice : t.tvModeOffNotice,
    textDirection: t.textDirection,
    icon: next ? Icons.tv_rounded : Icons.stay_current_portrait_rounded,
  );
}

/// Computes horizontal page padding that expands comfortably for 16:9 TV screens
/// when TV Mode is active, while keeping comfortable readable margins on desktop/mobile.
double responsivePageHorizontalPadding(
  BuildContext context, {
  required bool tvModeEnabled,
  double normalMaxWidth = 960,
  double minPad = 16.0,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final effectiveMax = tvModeEnabled ? 1560.0 : normalMaxWidth;
  final diff = (width - effectiveMax) / 2;
  return diff > minPad ? diff : minPad;
}

/// Steps Arabic and body/translation fonts proportionally at a locked ratio.
void stepAppFontSize(WidgetRef ref, int delta) {
  final notifier = ref.read(settingsProvider.notifier);
  notifier.updateWith((s) => AppTypography.stepProportional(s, delta));
}

/// Optional top-bar Previous / Next page stepper used when TV Mode is active.
class TvHeaderPagerControls {
  final String pageLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String? previousTooltip;
  final String? nextTooltip;

  const TvHeaderPagerControls({
    required this.pageLabel,
    this.onPrevious,
    this.onNext,
    this.previousTooltip,
    this.nextTooltip,
  });
}

/// Always-visible compact A- / A+ font size buttons for screen AppBars.
class AppBarFontSizeControls extends ConsumerWidget {
  final Color foregroundColor;
  final Color? backgroundColor;

  const AppBarFontSizeControls({
    super.key,
    this.foregroundColor = Colors.white,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final t = ref.watch(stringsProvider);
    final bool canDecrease = AppTypography.canStepDown(settings);
    final bool canIncrease = AppTypography.canStepUp(settings);
    final bool isCompact = MediaQuery.sizeOf(context).width < 385;
    final Color chipBg =
        backgroundColor ?? foregroundColor.withValues(alpha: 0.14);

    return NoTextScaling(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Container(
          decoration: BoxDecoration(
            color: chipBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: foregroundColor.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: '${t.fontSize} -',
                child: InkWell(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(9),
                  ),
                  onTap: canDecrease ? () => stepAppFontSize(ref, -1) : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 6.5 : 8,
                      vertical: 6,
                    ),
                    child: Text(
                      'A-',
                      style: TextStyle(
                        fontSize: isCompact ? 11.5 : 12,
                        fontWeight: FontWeight.w800,
                        color: canDecrease
                            ? foregroundColor
                            : foregroundColor.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 16,
                color: foregroundColor.withValues(alpha: 0.2),
              ),
              Tooltip(
                message: '${t.fontSize} +',
                child: InkWell(
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(9),
                  ),
                  onTap: canIncrease ? () => stepAppFontSize(ref, 1) : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 6.5 : 8,
                      vertical: 6,
                    ),
                    child: Text(
                      'A+',
                      style: TextStyle(
                        fontSize: isCompact ? 11.5 : 12,
                        fontWeight: FontWeight.w800,
                        color: canIncrease
                            ? foregroundColor
                            : foregroundColor.withValues(alpha: 0.4),
                      ),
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

/// AppBar action button for toggling TV / Classroom Mode from any top bar.
class TvModeActionButton extends ConsumerWidget {
  final Color iconColor;
  final bool compact;

  const TvModeActionButton({
    super.key,
    this.iconColor = Colors.white,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tvMode = ref.watch(settingsProvider.select((s) => s.tvModeEnabled));
    final t = ref.watch(stringsProvider);
    final isNarrow = compact || MediaQuery.sizeOf(context).width < 400;

    return NoTextScaling(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Material(
          color: tvMode
              ? AppBranding.accentGold
              : iconColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => unawaited(toggleTvMode(context, ref)),
            child: Tooltip(
              message: t.tvModeTitle,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isNarrow ? 6 : 10,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tvMode ? Icons.connected_tv_rounded : Icons.tv_rounded,
                      size: isNarrow ? 16 : 18,
                      color: tvMode ? const Color(0xFF1A1400) : iconColor,
                    ),
                    SizedBox(width: isNarrow ? 3 : 4),
                    Text(
                      isNarrow ? 'TV' : t.tvModeShort,
                      style: TextStyle(
                        fontSize: isNarrow ? 11.5 : 12,
                        fontWeight: FontWeight.w800,
                        color: tvMode ? const Color(0xFF1A1400) : iconColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact classroom TV controls rendered directly inside the emerald top header
/// bar when TV Mode is active (zero extra sub-bar beneath the header).
class TvHeaderControlsInline extends ConsumerWidget {
  final VoidCallback? onOpenSettings;
  final TvHeaderPagerControls? pager;

  const TvHeaderControlsInline({
    super.key,
    this.onOpenSettings,
    this.pager,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    if (!settings.tvModeEnabled) return const SizedBox.shrink();

    final t = ref.watch(stringsProvider);
    final bool penToolbarOpen = ref.watch(
      tvAnnotationProvider.select((s) => s.isToolbarOpen),
    );
    final bool canDecrease = AppTypography.canStepDown(settings);
    final bool canIncrease = AppTypography.canStepUp(settings);

    return NoTextScaling(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppBranding.accentGold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.connected_tv_rounded,
                    size: 14,
                    color: Color(0xFF1A1400),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    t.tvLandscapeBadge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1400),
                    ),
                  ),
                ],
              ),
            ),

            if (pager != null) ...[
              const SizedBox(width: 6),
              _HeaderTvPagerChip(pager: pager!),
            ],

            const SizedBox(width: 6),
            _HeaderTvQuickFontChip(
              onDecrease: canDecrease ? () => stepAppFontSize(ref, -1) : null,
              onIncrease: canIncrease ? () => stepAppFontSize(ref, 1) : null,
              fontTooltip: t.fontSize,
            ),

            const SizedBox(width: 6),
            Tooltip(
              message: t.tvPenTooltip,
              child: Material(
                color: penToolbarOpen
                    ? AppBranding.accentGold
                    : Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () =>
                      ref.read(tvAnnotationProvider.notifier).toggleToolbar(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: 14.5,
                          color: penToolbarOpen
                              ? const Color(0xFF1A1400)
                              : Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          t.penLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: penToolbarOpen
                                ? const Color(0xFF1A1400)
                                : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (onOpenSettings != null) ...[
              const SizedBox(width: 6),
              Material(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onOpenSettings,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.tune_rounded,
                          size: 14.5,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          t.settings,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(width: 6),
            Material(
              color: const Color(0xFFB91C1C).withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () =>
                    unawaited(toggleTvMode(context, ref, forceValue: false)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.close_fullscreen_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        t.tvModeExitLabel,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderTvPagerChip extends StatelessWidget {
  final TvHeaderPagerControls pager;

  const _HeaderTvPagerChip({required this.pager});

  @override
  Widget build(BuildContext context) {
    final bool hasPrev = pager.onPrevious != null;
    final bool hasNext = pager.onNext != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: pager.previousTooltip ?? '',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: pager.onPrevious,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 17,
                  color: hasPrev
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              pager.pageLabel,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Tooltip(
            message: pager.nextTooltip ?? '',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: pager.onNext,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: hasNext
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderTvQuickFontChip extends StatelessWidget {
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final String fontTooltip;

  const _HeaderTvQuickFontChip({
    required this.onDecrease,
    required this.onIncrease,
    required this.fontTooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: '$fontTooltip -',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: onDecrease,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                child: Text(
                  'A-',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: onDecrease != null
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 1,
            height: 13,
            color: Colors.white.withValues(alpha: 0.24),
          ),
          Tooltip(
            message: '$fontTooltip +',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: onIncrease,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                child: Text(
                  'A+',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: onIncrease != null
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full TV / Classroom Mode & Font Size controls mounted inside Top Settings Drawer & Settings Tab.
class TvDisplaySettingsSection extends ConsumerWidget {
  const TvDisplaySettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          secondary: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (settings.tvModeEnabled
                      ? AppBranding.accentGold
                      : cs.primary)
                  .withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              settings.tvModeEnabled
                  ? Icons.connected_tv_rounded
                  : Icons.tv_rounded,
              color: settings.tvModeEnabled
                  ? AppBranding.accentGold
                  : cs.primary,
              size: 20,
            ),
          ),
          title: Text(
            t.tvModeTitle,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          subtitle: Text(
            t.tvModeDesc,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: cs.onSurfaceVariant,
            ),
          ),
          value: settings.tvModeEnabled,
          onChanged: (v) => unawaited(toggleTvMode(context, ref, forceValue: v)),
        ),
        const SizedBox(height: 10),

        // Single Unified Font Size Control (scales Arabic & Body/Translation in exact 1.50x lockstep)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                t.fontSize,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${(AppTypography.unifiedScale(settings) * 100).round()}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: cs.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton.filledTonal(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove_rounded, size: 18),
              onPressed: AppTypography.canStepDown(settings)
                  ? () => notifier.updateWith(
                        (s) => AppTypography.stepProportional(s, -1),
                      )
                  : null,
            ),
            Expanded(
              child: Slider(
                min: AppTypography.minTranslationFontSize,
                max: AppTypography.maxTranslationFontSize,
                divisions: 56,
                value: settings.translationFontSize.clamp(
                  AppTypography.minTranslationFontSize,
                  AppTypography.maxTranslationFontSize,
                ),
                onChanged: (v) => notifier.updateWith(
                  (s) => AppTypography.withLockedTranslationSize(s, v),
                ),
              ),
            ),
            IconButton.filledTonal(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add_rounded, size: 18),
              onPressed: AppTypography.canStepUp(settings)
                  ? () => notifier.updateWith(
                        (s) => AppTypography.stepProportional(s, 1),
                      )
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
