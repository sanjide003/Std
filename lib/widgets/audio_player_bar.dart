import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/api_config.dart';
import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../providers/audio_provider.dart';
import '../providers/quran_providers.dart';
import 'tv_mode_widgets.dart';

String _formatAudioDuration(Duration d) {
  final totalSec = d.inSeconds < 0 ? 0 : d.inSeconds;
  final mins = (totalSec ~/ 60).toString().padLeft(1, '0');
  final secs = (totalSec % 60).toString().padLeft(2, '0');
  return '$mins:$secs';
}

String _audioRepeatModeLabel(AppStrings t, AudioRepeatMode mode) {
  return switch (mode) {
    AudioRepeatMode.nextAyah => t.repeatModeNextAyah,
    AudioRepeatMode.repeatAyah => t.repeatModeRepeatAyah,
    AudioRepeatMode.repeatSurah => t.repeatModeRepeatSurah,
  };
}

class ReaderAudioPlayerBar extends ConsumerStatefulWidget {
  const ReaderAudioPlayerBar({super.key});

  @override
  ConsumerState<ReaderAudioPlayerBar> createState() =>
      _ReaderAudioPlayerBarState();
}

class _ReaderAudioPlayerBarState extends ConsumerState<ReaderAudioPlayerBar> {
  double? _dragPositionMs;
  bool _isDragging = false;
  int? _trackedSurahNumber;
  int? _trackedAyahNumber;

  Widget _buildRepeatIcon(AudioRepeatMode mode, ColorScheme cs) {
    switch (mode) {
      case AudioRepeatMode.nextAyah:
        return Icon(
          Icons.repeat_rounded,
          size: 20,
          color: cs.onSurfaceVariant,
        );
      case AudioRepeatMode.repeatAyah:
        return Icon(
          Icons.repeat_one_rounded,
          size: 20,
          color: cs.primary,
        );
      case AudioRepeatMode.repeatSurah:
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.repeat_rounded,
              size: 20,
              color: cs.primary,
            ),
            Positioned(
              right: -4,
              top: -3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'S',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: cs.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    if (settings.tvModeEnabled) {
      return const SizedBox.shrink();
    }

    final audio = ref.watch(quranAudioProvider);
    if (!audio.isVisible) {
      _dragPositionMs = null;
      _isDragging = false;
      return const SizedBox.shrink();
    }

    if (_trackedSurahNumber != audio.surahNumber ||
        _trackedAyahNumber != audio.ayahNumber) {
      _trackedSurahNumber = audio.surahNumber;
      _trackedAyahNumber = audio.ayahNumber;
      _dragPositionMs = null;
      _isDragging = false;
    }

    final t = ref.watch(stringsProvider);
    final reciter = ApiConfig.reciterById(settings.reciterId);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final surahTitle = audio.summary == null
        ? '${t.surahLabel} ${audio.surahNumber ?? 1}'
        : ((settings.appLanguage == 'ar' || settings.appLanguage == 'ml')
            ? audio.summary!.nameArabic
            : '${audio.summary!.number}. ${audio.summary!.englishName}');

    final totalMs = audio.duration.inMilliseconds;
    final canSeek = totalMs > 0 && !audio.isBuffering;
    final rawPosMs = _isDragging && _dragPositionMs != null
        ? _dragPositionMs!.round()
        : audio.position.inMilliseconds;
    final clampedPosMs = totalMs > 0 ? rawPosMs.clamp(0, totalMs) : 0;
    final displayPosition = Duration(milliseconds: clampedPosMs);
    final repeatLabel = _audioRepeatModeLabel(t, audio.repeatMode);
    final isRepeatHighlighted = audio.repeatMode != AudioRepeatMode.nextAyah;

    final isCompactPhone = MediaQuery.sizeOf(context).width < 400;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? cs.surfaceContainerHigh
            : cs.primaryContainer.withValues(alpha: 0.45),
        border: Border(
          bottom: BorderSide(
            color: cs.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        isCompactPhone ? 10 : 12,
        8,
        isCompactPhone ? 6 : 8,
        6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: isCompactPhone ? 30 : 34,
                height: isCompactPhone ? 30 : 34,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: audio.isBuffering
                    ? Padding(
                        padding: EdgeInsets.all(isCompactPhone ? 7 : 8),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.primary,
                        ),
                      )
                    : Icon(
                        Icons.graphic_eq_rounded,
                        size: isCompactPhone ? 17 : 18,
                        color: cs.primary,
                      ),
              ),
              SizedBox(width: isCompactPhone ? 8 : 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$surahTitle • ${t.ayahLabel} ${audio.ayahNumber ?? 1}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isCompactPhone ? 13 : 13.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      audio.errorMessage ??
                          reciter.displayName(settings.appLanguage),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: audio.errorMessage != null
                            ? cs.error
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: t.previousAyah,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints.tightFor(
                  width: isCompactPhone ? 32 : 36,
                  height: isCompactPhone ? 32 : 36,
                ),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.skip_previous_rounded,
                  size: isCompactPhone ? 20 : 22,
                ),
                onPressed: () =>
                    ref.read(quranAudioProvider.notifier).playPreviousAyah(),
              ),
              FilledButton(
                onPressed: () =>
                    ref.read(quranAudioProvider.notifier).togglePlayPause(),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompactPhone ? 8 : 10,
                  ),
                  minimumSize: Size(isCompactPhone ? 36 : 40, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Icon(
                  audio.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 20,
                ),
              ),
              IconButton(
                tooltip: t.nextAyah,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints.tightFor(
                  width: isCompactPhone ? 32 : 36,
                  height: isCompactPhone ? 32 : 36,
                ),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.skip_next_rounded,
                  size: isCompactPhone ? 20 : 22,
                ),
                onPressed: () =>
                    ref.read(quranAudioProvider.notifier).playNextAyah(),
              ),
              Tooltip(
                message: repeatLabel,
                child: Material(
                  color: isRepeatHighlighted
                      ? cs.primary.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => ref
                        .read(quranAudioProvider.notifier)
                        .cycleRepeatMode(),
                    child: Padding(
                      padding: EdgeInsets.all(isCompactPhone ? 6 : 8),
                      child: _buildRepeatIcon(audio.repeatMode, cs),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: t.closePlayer,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints.tightFor(
                  width: isCompactPhone ? 30 : 34,
                  height: isCompactPhone ? 30 : 34,
                ),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.close_rounded,
                  size: isCompactPhone ? 19 : 20,
                ),
                onPressed: () =>
                    ref.read(quranAudioProvider.notifier).stopAndClose(),
              ),
            ],
          ),
          const SizedBox(height: 2),
          if (audio.isBuffering && totalMs <= 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: null,
                  minHeight: 3.5,
                  backgroundColor: cs.outlineVariant.withValues(alpha: 0.35),
                  color: cs.primary,
                ),
              ),
            )
          else
            Directionality(
              textDirection: TextDirection.ltr,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3.5,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                    disabledThumbRadius: 4,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                  activeTrackColor: cs.primary,
                  inactiveTrackColor: cs.outlineVariant.withValues(alpha: 0.4),
                  thumbColor: cs.primary,
                  overlayColor: cs.primary.withValues(alpha: 0.16),
                  disabledActiveTrackColor: cs.outlineVariant,
                  disabledInactiveTrackColor:
                      cs.outlineVariant.withValues(alpha: 0.25),
                  disabledThumbColor: cs.outlineVariant,
                ),
                child: SizedBox(
                  height: 24,
                  child: Slider(
                    min: 0,
                    max: totalMs > 0 ? totalMs.toDouble() : 1.0,
                    value: totalMs > 0 ? clampedPosMs.toDouble() : 0.0,
                    allowedInteraction: SliderInteraction.tapAndSlide,
                    onChangeStart: canSeek
                        ? (value) {
                            setState(() {
                              _isDragging = true;
                              _dragPositionMs = value;
                            });
                          }
                        : null,
                    onChanged: canSeek
                        ? (value) {
                            setState(() {
                              _isDragging = true;
                              _dragPositionMs = value;
                            });
                          }
                        : null,
                    onChangeEnd: canSeek
                        ? (value) {
                            setState(() {
                              _isDragging = false;
                              _dragPositionMs = null;
                            });
                            ref.read(quranAudioProvider.notifier).seekTo(
                                  Duration(milliseconds: value.round()),
                                );
                          }
                        : null,
                  ),
                ),
              ),
            ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                children: [
                  Text(
                    totalMs > 0
                        ? _formatAudioDuration(displayPosition)
                        : '0:00',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: _isDragging ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => ref
                        .read(quranAudioProvider.notifier)
                        .cycleRepeatMode(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isRepeatHighlighted
                            ? cs.primary.withValues(alpha: 0.12)
                            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        repeatLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isRepeatHighlighted
                              ? cs.primary
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    totalMs > 0 ? _formatAudioDuration(audio.duration) : '--:--',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: cs.onSurfaceVariant,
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
}

/// Compact inline Quran audio player embedded directly inside the emerald
/// top header bar when TV Mode is active (prevents wasting vertical space).
class TvHeaderAudioPlayerInline extends ConsumerStatefulWidget {
  const TvHeaderAudioPlayerInline({super.key});

  @override
  ConsumerState<TvHeaderAudioPlayerInline> createState() =>
      _TvHeaderAudioPlayerInlineState();
}

class _TvHeaderAudioPlayerInlineState
    extends ConsumerState<TvHeaderAudioPlayerInline> {
  double? _dragPositionMs;
  bool _isDragging = false;
  int? _trackedSurahNumber;
  int? _trackedAyahNumber;

  Widget _buildHeaderRepeatIcon(AudioRepeatMode mode) {
    switch (mode) {
      case AudioRepeatMode.nextAyah:
        return const Icon(
          Icons.repeat_rounded,
          size: 16,
          color: Colors.white,
        );
      case AudioRepeatMode.repeatAyah:
        return const Icon(
          Icons.repeat_one_rounded,
          size: 16,
          color: Color(0xFF1A1400),
        );
      case AudioRepeatMode.repeatSurah:
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.repeat_rounded,
              size: 16,
              color: Color(0xFF1A1400),
            ),
            Positioned(
              right: -4,
              top: -3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 0.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1400),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'S',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: AppBranding.accentGold,
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    if (!settings.tvModeEnabled) {
      return const SizedBox.shrink();
    }

    final audio = ref.watch(quranAudioProvider);
    if (!audio.isVisible) {
      _dragPositionMs = null;
      _isDragging = false;
      return const SizedBox.shrink();
    }

    if (_trackedSurahNumber != audio.surahNumber ||
        _trackedAyahNumber != audio.ayahNumber) {
      _trackedSurahNumber = audio.surahNumber;
      _trackedAyahNumber = audio.ayahNumber;
      _dragPositionMs = null;
      _isDragging = false;
    }

    final t = ref.watch(stringsProvider);
    final surahTitle = audio.summary == null
        ? '${t.surahLabel} ${audio.surahNumber ?? 1}'
        : ((settings.appLanguage == 'ar' || settings.appLanguage == 'ml')
            ? audio.summary!.nameArabic
            : '${audio.summary!.number}. ${audio.summary!.englishName}');

    final totalMs = audio.duration.inMilliseconds;
    final canSeek = totalMs > 0 && !audio.isBuffering;
    final rawPosMs = _isDragging && _dragPositionMs != null
        ? _dragPositionMs!.round()
        : audio.position.inMilliseconds;
    final clampedPosMs = totalMs > 0 ? rawPosMs.clamp(0, totalMs) : 0;
    final displayPosition = Duration(milliseconds: clampedPosMs);
    final repeatLabel = _audioRepeatModeLabel(t, audio.repeatMode);
    final isRepeatHighlighted = audio.repeatMode != AudioRepeatMode.nextAyah;

    return NoTextScaling(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.26),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (audio.isBuffering)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                Icon(
                  Icons.graphic_eq_rounded,
                  size: 16,
                  color: audio.isPlaying
                      ? AppBranding.accentGold
                      : Colors.white,
                ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Tooltip(
                  message: audio.errorMessage ??
                      '$surahTitle • ${t.ayahLabel} ${audio.ayahNumber ?? 1}',
                  child: Text(
                    '$surahTitle • ${audio.ayahNumber ?? 1}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: audio.errorMessage != null
                          ? const Color(0xFFFDE68A)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Tooltip(
                message: t.previousAyah,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () =>
                      ref.read(quranAudioProvider.notifier).playPreviousAyah(),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.skip_previous_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Material(
                color: AppBranding.accentGold,
                borderRadius: BorderRadius.circular(7),
                child: InkWell(
                  borderRadius: BorderRadius.circular(7),
                  onTap: () =>
                      ref.read(quranAudioProvider.notifier).togglePlayPause(),
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: Icon(
                      audio.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 17,
                      color: const Color(0xFF1A1400),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Tooltip(
                message: t.nextAyah,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () =>
                      ref.read(quranAudioProvider.notifier).playNextAyah(),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.skip_next_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Tooltip(
                message: repeatLabel,
                child: Material(
                  color: isRepeatHighlighted
                      ? AppBranding.accentGold
                      : Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(7),
                    onTap: () => ref
                        .read(quranAudioProvider.notifier)
                        .cycleRepeatMode(),
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: Center(
                        child: _buildHeaderRepeatIcon(audio.repeatMode),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      totalMs > 0
                          ? _formatAudioDuration(displayPosition)
                          : '0:00',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: _isDragging
                            ? AppBranding.accentGold
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (audio.isBuffering && totalMs <= 0)
                      SizedBox(
                        width: 90,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: const LinearProgressIndicator(
                            value: null,
                            minHeight: 3,
                            backgroundColor: Colors.white24,
                            color: AppBranding.accentGold,
                          ),
                        ),
                      )
                    else
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                            disabledThumbRadius: 3.5,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 11,
                          ),
                          activeTrackColor: AppBranding.accentGold,
                          inactiveTrackColor: Colors.white24,
                          thumbColor: Colors.white,
                          overlayColor: Colors.white24,
                          disabledActiveTrackColor: Colors.white30,
                          disabledInactiveTrackColor: Colors.white12,
                          disabledThumbColor: Colors.white54,
                        ),
                        child: SizedBox(
                          width: 104,
                          height: 24,
                          child: Slider(
                            min: 0,
                            max: totalMs > 0 ? totalMs.toDouble() : 1.0,
                            value: totalMs > 0 ? clampedPosMs.toDouble() : 0.0,
                            allowedInteraction: SliderInteraction.tapAndSlide,
                            onChangeStart: canSeek
                                ? (value) {
                                    setState(() {
                                      _isDragging = true;
                                      _dragPositionMs = value;
                                    });
                                  }
                                : null,
                            onChanged: canSeek
                                ? (value) {
                                    setState(() {
                                      _isDragging = true;
                                      _dragPositionMs = value;
                                    });
                                  }
                                : null,
                            onChangeEnd: canSeek
                                ? (value) {
                                    setState(() {
                                      _isDragging = false;
                                      _dragPositionMs = null;
                                    });
                                    ref
                                        .read(quranAudioProvider.notifier)
                                        .seekTo(
                                          Duration(
                                            milliseconds: value.round(),
                                          ),
                                        );
                                  }
                                : null,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(
                      totalMs > 0
                          ? _formatAudioDuration(audio.duration)
                          : '--:--',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Tooltip(
                message: t.closePlayer,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () =>
                      ref.read(quranAudioProvider.notifier).stopAndClose(),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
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
