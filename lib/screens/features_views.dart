import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_typography.dart';
import '../models/islamic_features_model.dart';
import '../providers/islamic_features_providers.dart';
import '../providers/quran_providers.dart';
import '../services/prayer_alarm_bridge.dart';
import '../services/storage_service.dart';
import '../widgets/tv_mode_widgets.dart';
import '../widgets/web_pwa_widgets.dart';
import 'adhkar_tasbih_views.dart';
import 'asmaul_husna_view.dart';

/// Shared helper to open the City / GPS location picker bottom sheet.
Future<void> showPrayerLocationPickerSheet(
  BuildContext context,
  WidgetRef ref,
  AppStrings t,
) async {
  final settings = ref.read(settingsProvider);
  final cityCtrl = TextEditingController(text: settings.prayerCity);
  final countryCtrl = TextEditingController(text: settings.prayerCountry);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      return Directionality(
        textDirection: t.textDirection,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            minChildSize: 0.48,
            maxChildSize: 0.94,
            builder: (_, scrollCtrl) {
              return ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: cs.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t.changeCity,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await ref
                              .read(prayerTimesProvider.notifier)
                              .useGpsLocation(
                                permissionDeniedMsg: t.gpsPermissionError,
                                serviceDisabledMsg: t.gpsServiceDisabled,
                              );
                        },
                        icon: const Icon(Icons.my_location_rounded, size: 17),
                        label: Text(t.useGps),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: cityCtrl,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: t.cityFieldLabel,
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: countryCtrl,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (cityCtrl.text.trim().isNotEmpty &&
                                countryCtrl.text.trim().isNotEmpty) {
                              ref
                                  .read(prayerTimesProvider.notifier)
                                  .setCustomCity(
                                    cityCtrl.text,
                                    countryCtrl.text,
                                  );
                              Navigator.pop(ctx);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: t.countryFieldLabel,
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (cityCtrl.text.trim().isEmpty ||
                            countryCtrl.text.trim().isEmpty) {
                          return;
                        }
                        ref.read(prayerTimesProvider.notifier).setCustomCity(
                              cityCtrl.text,
                              countryCtrl.text,
                            );
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(t.applyLabel),
                    ),
                  ),
                  const Divider(height: 24),
                  Text(
                    t.popularCities,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...AlAdhanCatalog.quickCities.map((preset) {
                    final selected = settings.prayerLocationMode == 'city' &&
                        settings.prayerCity.toLowerCase() ==
                            preset.city.toLowerCase() &&
                        settings.prayerCountry.toLowerCase() ==
                            preset.country.toLowerCase();
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      selected: selected,
                      selectedTileColor:
                          cs.primaryContainer.withValues(alpha: 0.45),
                      leading: Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.location_city_rounded,
                        color: selected ? cs.primary : cs.onSurfaceVariant,
                      ),
                      title: Text(
                        preset.city,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(preset.country),
                      onTap: () {
                        ref
                            .read(prayerTimesProvider.notifier)
                            .selectCityPreset(preset);
                        Navigator.pop(ctx);
                      },
                    );
                  }),
                ],
              );
            },
          ),
        ),
      );
    },
  );
  cityCtrl.dispose();
  countryCtrl.dispose();
}

/// Shared Masjid Time Tune widget (+/- minutes per Salah) used in Prayer Times & Settings.
class PrayerTuneControlList extends ConsumerWidget {
  final bool compact;

  const PrayerTuneControlList({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;

    final prayers = <(String, String)>[
      ('fajr', t.fajrName),
      ('dhuhr', t.dhuhrName),
      ('asr', t.asrName),
      ('maghrib', t.maghribName),
      ('isha', t.ishaName),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t.tuneMinutes,
                style: TextStyle(
                  fontSize: compact ? 13 : 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (settings.hasAnyTune)
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () =>
                    notifier.updateWith((s) => s.clearTunes()),
                icon: const Icon(Icons.restart_alt_rounded, size: 16),
                label: Text(
                  t.resetTune,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ...prayers.map((entry) {
          final key = entry.$1;
          final label = entry.$2;
          final val = settings.tuneFor(key);
          final formatted = val == 0
              ? '0 ${t.minutesUnitShort}'
              : (val > 0
                  ? '+$val ${t.minutesUnitShort}'
                  : '$val ${t.minutesUnitShort}');

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: compact ? 13 : 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _StepperChipButton(
                  icon: Icons.remove_rounded,
                  tooltip: '$label -1 ${t.minutesUnitShort}',
                  onTap: val > -60
                      ? () => notifier.updateWith(
                            (s) => s.copyWithTune(key, s.tuneFor(key) - 1),
                          )
                      : null,
                ),
                SizedBox(
                  width: 68,
                  child: Text(
                    formatted,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: val == 0 ? cs.onSurfaceVariant : cs.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                _StepperChipButton(
                  icon: Icons.add_rounded,
                  tooltip: '$label +1 ${t.minutesUnitShort}',
                  onTap: val < 60
                      ? () => notifier.updateWith(
                            (s) => s.copyWithTune(key, s.tuneFor(key) + 1),
                          )
                      : null,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

/// Shared Prayer Alarm Sound, Volume, Vibration & Master Toggle controls.
class PrayerAlarmSoundControls extends ConsumerWidget {
  final bool compact;

  const PrayerAlarmSoundControls({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final alarmState = ref.watch(prayerAlarmProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final alarmNotifier = ref.read(prayerAlarmProvider.notifier);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: compact,
          title: Text(
            t.masterAlarmToggle,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: compact ? 13.5 : 14.5,
            ),
          ),
          subtitle: Text(
            t.masterAlarmDesc,
            style: TextStyle(fontSize: compact ? 11.5 : 12),
          ),
          value: settings.prayerAlarmMasterEnabled,
          onChanged: (val) => alarmNotifier.setMasterAlarmEnabled(val),
        ),
        const SizedBox(height: 10),
        Text(
          t.alarmSoundTypeLabel,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: compact ? 13 : 13.5,
          ),
        ),
        const SizedBox(height: 6),
        InputDecorator(
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            prefixIcon: Icon(
              Icons.music_note_rounded,
              size: 19,
              color: cs.primary,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.8),
              ),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: AlAdhanCatalog.soundById(settings.alarmSoundType).id,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              borderRadius: BorderRadius.circular(12),
              items: AlAdhanCatalog.alarmSounds.map((opt) {
                return DropdownMenuItem<String>(
                  value: opt.id,
                  child: Text(
                    opt.displayName(settings.appLanguage),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (val) async {
                if (val == null) return;
                if (alarmState.isPreviewingSound) {
                  await alarmNotifier.stopPreviewSound();
                }
                await settingsNotifier.updateWith(
                  (s) => s.copyWith(alarmSoundType: val),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.volume_up_rounded, size: 19, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                t.alarmVolumeLabel,
                style: TextStyle(
                  fontSize: compact ? 13 : 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${(settings.alarmVolume * 100).round()}%',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: cs.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: settings.alarmVolume.clamp(0.1, 1.0),
          min: 0.1,
          max: 1.0,
          divisions: 9,
          onChanged: (val) => settingsNotifier.updateWith(
            (s) => s.copyWith(alarmVolume: val),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(
            t.alarmVibrateLabel,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: compact ? 13 : 13.5,
            ),
          ),
          value: settings.alarmVibrate,
          onChanged: (val) => settingsNotifier.updateWith(
            (s) => s.copyWith(alarmVibrate: val),
          ),
        ),
        const SizedBox(height: 6),
        FilledButton.tonalIcon(
          onPressed: () => alarmNotifier.togglePreviewSound(),
          icon: Icon(
            alarmState.isPreviewingSound
                ? Icons.stop_rounded
                : Icons.play_arrow_rounded,
            size: 20,
          ),
          label: Text(
            alarmState.isPreviewingSound
                ? t.stopSoundLabel
                : t.previewSoundLabel,
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

/// Modal sheet for editing prayer alarm sounds directly from Prayer Times screen.
Future<void> showPrayerAlarmSoundSheet(
  BuildContext context,
  WidgetRef ref,
  AppStrings t,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) {
      return Directionality(
        textDirection: t.textDirection,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            24 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.alarmSoundSettings,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(t.done),
                  ),
                ],
              ),
              const Divider(height: 18),
              const PrayerAlarmSoundControls(),
            ],
          ),
        ),
      );
    },
  );
  // Stop preview playback cleanly when closing sheet
  await ref.read(prayerAlarmProvider.notifier).stopPreviewSound();
}

class _StepperChipButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _StepperChipButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              icon,
              size: 18,
              color: onTap == null
                  ? cs.onSurface.withValues(alpha: 0.25)
                  : cs.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared Hijri moon sighting offset selector (-1 / 0 / +1) used in Hijri Calendar & Settings.
class HijriAdjustmentControl extends ConsumerWidget {
  final bool compact;

  const HijriAdjustmentControl({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final t = ref.watch(stringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.hijriAdjustment,
          style: TextStyle(
            fontSize: compact ? 13 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: -1,
                label: Text(
                  t.dayMinusOne,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: compact ? 11.5 : 12.5),
                ),
              ),
              ButtonSegment(
                value: 0,
                label: Text(
                  t.dayZero,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: compact ? 11.5 : 12.5),
                ),
              ),
              ButtonSegment(
                value: 1,
                label: Text(
                  t.dayPlusOne,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: compact ? 11.5 : 12.5),
                ),
              ),
            ],
            selected: {settings.hijriAdjustment},
            onSelectionChanged: (sel) => notifier.updateWith(
              (s) => s.copyWith(hijriAdjustment: sel.first),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shared surface colors helper matching HomeScreen Light / Sepia / Dark modes.
({Color cardBg, Color cardBorder, Color headerBg}) _featurePalette(
  BuildContext context,
  AppSettings settings,
) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isSepia = settings.themeMode == 'sepia';
  return (
    headerBg: isDark ? AppBranding.darkEmerald : AppBranding.headerEmerald,
    cardBg: isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white),
    cardBorder: isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6)),
  );
}

class PrayerAutoSilentSection extends ConsumerWidget {
  final bool compact;

  const PrayerAutoSilentSection({super.key, this.compact = false});

  String _prayerName(String key, AppStrings t) {
    switch (key) {
      case 'fajr':
        return t.fajrName;
      case 'dhuhr':
        return t.dhuhrName;
      case 'asr':
        return t.asrName;
      case 'maghrib':
        return t.maghribName;
      case 'isha':
        return t.ishaName;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final prayerState = ref.watch(prayerTimesProvider);
    final alarmState = ref.watch(prayerAlarmProvider);
    final alarmNotifier = ref.read(prayerAlarmProvider.notifier);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNative = PrayerAlarmBridge.instance.isNativeAndroid;
    final prayerData = prayerState.data;
    final now = DateTime.now();

    const durations = [10, 15, 20, 25, 30];
    const jumuahDurations = [0, 25, 30, 45, 60];
    final bool useAdhanStart = settings.autoSilentStartRef == 'adhan';

    String? silentWindowFor(String key) {
      DateTime? startDt;
      for (final slot in alarmState.slots) {
        if (slot.prayerKey == key) {
          startDt = useAdhanStart ? slot.adhanTime : slot.iqamahTime;
          break;
        }
      }
      if (startDt == null && prayerData != null) {
        final adhanDt = prayerData.tunedTimeFor(
          key,
          settings.tuneFor(key),
          now,
        );
        if (useAdhanStart) {
          startDt = adhanDt;
        } else {
          final gap = settings.alarmConfigFor(key).iqamahGapMinutes;
          startDt = adhanDt.add(Duration(minutes: gap));
        }
      }
      if (startDt == null) return null;
      final durMins = settings.autoSilentDurationForSlot(key, startDt);
      final endDt = startDt.add(Duration(minutes: durMins));
      return '${DailyPrayerData.format12Hour(startDt, am: t.amLabel, pm: t.pmLabel)} – ${DailyPrayerData.format12Hour(endDt, am: t.amLabel, pm: t.pmLabel)}';
    }

    final IconData headerIcon;
    if (!settings.autoSilentEnabled) {
      headerIcon = Icons.notifications_active_outlined;
    } else if (settings.autoSilentMode == 'vibrate') {
      headerIcon = Icons.vibration_rounded;
    } else if (settings.autoSilentMode == 'mute') {
      headerIcon = Icons.volume_off_rounded;
    } else if (settings.autoSilentMode == 'dnd') {
      headerIcon = Icons.do_not_disturb_on_rounded;
    } else {
      headerIcon = Icons.notifications_off_rounded;
    }

    final bool isMuteMode = settings.autoSilentMode == 'mute';
    final bool isVibrateMode = settings.autoSilentMode == 'vibrate';
    final String permissionNeededMsg = settings.autoSilentMode == 'dnd'
        ? t.dndPermissionNeeded
        : t.soundPolicyNeededForSilent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              headerIcon,
              size: compact ? 19 : 22,
              color:
                  settings.autoSilentEnabled ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.autoSilentTitle,
                    style: TextStyle(
                      fontSize: compact ? 13.5 : 14.5,
                      fontWeight: FontWeight.w800,
                      color: settings.autoSilentEnabled
                          ? cs.primary
                          : cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.autoSilentDesc,
                    style: TextStyle(
                      fontSize: compact ? 11.5 : 12,
                      color: cs.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Switch(
              value: settings.autoSilentEnabled,
              onChanged: (val) async {
                final ok = await alarmNotifier.setAutoSilentEnabled(val);
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(permissionNeededMsg),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              },
            ),
          ],
        ),

        if (alarmState.autoSilentActiveNow) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Icon(headerIcon, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.dndActiveNowBannerForMode(settings.autoSilentMode),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => alarmNotifier.restoreNormalRingerNow(),
                  child: Text(t.restoreSoundNowBtn),
                ),
              ],
            ),
          ),
        ],

        if (isNative) ...[
          const SizedBox(height: 10),
          if (isVibrateMode && !alarmState.dndPermissionGranted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 17,
                    color: cs.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.vibrateNoPermissionNote,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: alarmState.dndPermissionGranted
                    ? cs.primaryContainer.withValues(alpha: 0.35)
                    : cs.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    alarmState.dndPermissionGranted
                        ? Icons.verified_user_rounded
                        : Icons.security_rounded,
                    size: 17,
                    color: alarmState.dndPermissionGranted
                        ? cs.primary
                        : cs.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alarmState.dndPermissionGranted
                          ? t.dndPermissionGranted
                          : permissionNeededMsg,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: alarmState.dndPermissionGranted
                            ? cs.primary
                            : cs.onErrorContainer,
                      ),
                    ),
                  ),
                  if (!alarmState.dndPermissionGranted)
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () => alarmNotifier.openDndPolicySettings(),
                      child: Text(
                        t.grantDndPermissionBtn,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          if ((isVibrateMode || alarmState.dndPermissionGranted) &&
              !alarmState.exactAlarmPermissionGranted) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cs.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.alarm_add_rounded,
                      size: 17, color: cs.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.exactAlarmNeeded,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onErrorContainer,
                      ),
                    ),
                  ),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () => alarmNotifier.openExactAlarmSettings(),
                    child: Text(
                      t.grantExactAlarmBtn,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ] else ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.autoSilentWebNote,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                if (kIsWeb) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => triggerAndroidApkDownload(context, t),
                    icon: Icon(
                      Icons.android_rounded,
                      size: 16,
                      color: isDark ? AppBranding.accentGold : cs.primary,
                    ),
                    label: Text(
                      t.downloadApkAction,
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),
        Text(
          t.autoSilentModeLabel,
          style: TextStyle(
            fontSize: compact ? 12.5 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            (
              id: 'silent',
              label: t.autoSilentModeSilent,
              icon: Icons.notifications_off_rounded,
            ),
            (
              id: 'vibrate',
              label: t.autoSilentModeVibrate,
              icon: Icons.vibration_rounded,
            ),
            (
              id: 'mute',
              label: t.autoSilentModeMute,
              icon: Icons.volume_off_rounded,
            ),
            (
              id: 'dnd',
              label: t.autoSilentModeDnd,
              icon: Icons.do_not_disturb_on_rounded,
            ),
          ].map((option) {
            final selected = settings.autoSilentMode == option.id;
            return ChoiceChip(
              avatar: Icon(
                option.icon,
                size: 16,
                color: selected ? cs.onPrimary : cs.onSurfaceVariant,
              ),
              label: Text(
                option.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? cs.onPrimary : cs.onSurface,
                ),
              ),
              selected: selected,
              selectedColor: cs.primary,
              showCheckmark: false,
              onSelected: (_) async {
                await settingsNotifier.updateWith(
                  (s) => s.copyWith(autoSilentMode: option.id),
                );
                if (isNative &&
                    option.id != 'vibrate' &&
                    settings.autoSilentEnabled &&
                    !alarmState.dndPermissionGranted &&
                    context.mounted) {
                  final msg = option.id == 'dnd'
                      ? t.dndPermissionNeeded
                      : t.soundPolicyNeededForSilent;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(msg),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            t.autoSilentModeHint(settings.autoSilentMode),
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ),

        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: SwitchListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            secondary: Icon(
              Icons.music_off_rounded,
              size: 19,
              color: (isMuteMode || settings.autoSilentMuteMedia)
                  ? cs.primary
                  : cs.onSurfaceVariant,
            ),
            title: Text(
              t.autoSilentMuteMediaLabel,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              isMuteMode
                  ? t.autoSilentMuteMediaIncludedHint
                  : t.autoSilentMuteMediaHint,
              style: TextStyle(
                fontSize: 11.5,
                color: cs.onSurfaceVariant,
              ),
            ),
            value: isMuteMode || settings.autoSilentMuteMedia,
            onChanged: isMuteMode
                ? null
                : (val) => settingsNotifier.updateWith(
                      (s) => s.copyWith(autoSilentMuteMedia: val),
                    ),
          ),
        ),

        const SizedBox(height: 12),
        Text(
          t.autoSilentStartRefLabel,
          style: TextStyle(
            fontSize: compact ? 12.5 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            (id: 'iqamah', label: t.autoSilentStartIqamah, icon: Icons.mosque_rounded),
            (id: 'adhan', label: t.autoSilentStartAdhan, icon: Icons.schedule_rounded),
          ].map((opt) {
            final selected = settings.autoSilentStartRef == opt.id;
            return ChoiceChip(
              avatar: Icon(
                opt.icon,
                size: 16,
                color: selected ? cs.onPrimary : cs.onSurfaceVariant,
              ),
              label: Text(
                opt.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? cs.onPrimary : cs.onSurface,
                ),
              ),
              selected: selected,
              selectedColor: cs.primary,
              showCheckmark: false,
              onSelected: (_) => settingsNotifier.updateWith(
                (s) => s.copyWith(autoSilentStartRef: opt.id),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 12),
        Text(
          t.autoSilentDurationLabel,
          style: TextStyle(
            fontSize: compact ? 12.5 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: durations.map((mins) {
            final selected = settings.autoSilentDurationMinutes == mins;
            return ChoiceChip(
              label: Text(
                '$mins ${t.minutesUnitShort}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? cs.onPrimary : cs.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              selected: selected,
              selectedColor: cs.primary,
              showCheckmark: false,
              onSelected: (_) => settingsNotifier.updateWith(
                (s) => s.copyWith(autoSilentDurationMinutes: mins),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 12),
        Text(
          t.autoSilentJumuahDurationLabel,
          style: TextStyle(
            fontSize: compact ? 12.5 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: jumuahDurations.map((mins) {
            final selected = settings.autoSilentJumuahDurationMinutes == mins;
            final label = mins == 0
                ? t.autoSilentJumuahSameLabel
                : '$mins ${t.minutesUnitShort}';
            return ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? cs.onPrimary : cs.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              selected: selected,
              selectedColor: cs.primary,
              showCheckmark: false,
              onSelected: (_) => settingsNotifier.updateWith(
                (s) => s.copyWith(autoSilentJumuahDurationMinutes: mins),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 12),
        Text(
          t.autoSilentPrayersLabel,
          style: TextStyle(
            fontSize: compact ? 12.5 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Column(
          children: AlAdhanCatalog.fivePrayerKeys.map((key) {
            final enabled = settings.isAutoSilentEnabledFor(key);
            final windowText = silentWindowFor(key);
            final activeAccent =
                isDark ? AppBranding.accentGold : cs.primary;
            final isFridayJumuah = key == 'dhuhr' &&
                now.weekday == DateTime.friday &&
                settings.autoSilentJumuahDurationMinutes > 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: enabled
                    ? cs.primaryContainer.withValues(alpha: 0.36)
                    : cs.surfaceContainerHighest.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    settingsNotifier.updateWith((s) {
                      final nextMap =
                          Map<String, bool>.from(s.autoSilentPrayers);
                      nextMap[key] = !(s.isAutoSilentEnabledFor(key));
                      return s.copyWith(autoSilentPrayers: nextMap);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: enabled
                            ? cs.primary.withValues(alpha: 0.45)
                            : cs.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          enabled
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 19,
                          color: enabled ? activeAccent : cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _prayerName(key, t),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight:
                                        enabled ? FontWeight.w700 : FontWeight.w600,
                                    color: enabled
                                        ? cs.onSurface
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              if (isFridayJumuah) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: activeAccent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    t.autoSilentJumuahBadge,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: activeAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (windowText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: enabled
                                  ? cs.primary.withValues(alpha: 0.12)
                                  : cs.surfaceContainerHighest
                                      .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              windowText,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: enabled
                                    ? activeAccent
                                    : cs.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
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
          }).toList(),
        ),
      ],
    );
  }
}

Future<void> showAutoSilentSheet(BuildContext context, AppStrings t) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) {
      return Directionality(
        textDirection: t.textDirection,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            24 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: const PrayerAutoSilentSection(),
        ),
      );
    },
  );
}

class FeaturesContainerView extends StatelessWidget {
  final TabController controller;
  final void Function(int surahNumber)? onOpenSurah;

  const FeaturesContainerView({
    super.key,
    required this.controller,
    this.onOpenSurah,
  });

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: controller,
      children: [
        PrayerTimesView(onOpenSurah: onOpenSurah),
        const HijriCalendarView(),
        const AdhkarDuasView(),
        const DigitalTasbihView(),
        const AsmaulHusnaView(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 1. PRAYER TIMES VIEW (Adhan, Iqamah & Alarm Schedule Cards)
// ---------------------------------------------------------------------------
class PrayerTimesView extends ConsumerStatefulWidget {
  final void Function(int surahNumber)? onOpenSurah;

  const PrayerTimesView({super.key, this.onOpenSurah});

  @override
  ConsumerState<PrayerTimesView> createState() => _PrayerTimesViewState();
}

class _PrayerTimesViewState extends ConsumerState<PrayerTimesView> {
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _prayerName(String key, AppStrings t) {
    switch (key) {
      case 'fajr':
        return t.fajrName;
      case 'sunrise':
        return t.sunriseName;
      case 'dhuhr':
        return t.dhuhrName;
      case 'asr':
        return t.asrName;
      case 'maghrib':
        return t.maghribName;
      case 'isha':
        return t.ishaName;
      default:
        return key;
    }
  }

  IconData _prayerIcon(String key) {
    switch (key) {
      case 'fajr':
        return Icons.wb_twilight_rounded;
      case 'sunrise':
        return Icons.wb_sunny_outlined;
      case 'dhuhr':
        return Icons.light_mode_rounded;
      case 'asr':
        return Icons.sunny_snowing;
      case 'maghrib':
        return Icons.nights_stay_outlined;
      case 'isha':
        return Icons.bedtime_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  ({String key, String name, DateTime time})? _resolveNextPrayer(
    DailyPrayerData data,
    AppSettings settings,
    AppStrings t,
  ) {
    for (final key in AlAdhanCatalog.fivePrayerKeys) {
      final dt = data.tunedTimeFor(key, settings.tuneFor(key), _now);
      if (dt.isAfter(_now)) {
        return (key: key, name: _prayerName(key, t), time: dt);
      }
    }
    final tomorrow = _now.add(const Duration(days: 1));
    final nextFajr =
        data.tunedTimeFor('fajr', settings.prayerTuneFajr, tomorrow);
    return (key: 'fajr', name: t.fajrName, time: nextFajr);
  }

  String _formatCountdown(Duration diff) {
    final safe = diff.isNegative ? Duration.zero : diff;
    final h = safe.inHours.toString().padLeft(2, '0');
    final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _openSlotEditor(ComputedPrayerSlot slot) async {
    final t = ref.read(stringsProvider);
    final settings = ref.read(settingsProvider);
    final currentCfg = settings.alarmConfigFor(slot.prayerKey);

    bool enabled = currentCfg.enabled;
    int iqamahGap = currentCfg.iqamahGapMinutes.clamp(
      0,
      slot.maxAllowedIqamahGap,
    );
    PrayerAlarmRef alarmRef = currentCfg.alarmRef;
    int alarmOffset = currentCfg.alarmOffsetMinutes;

    void persistSlotNow({bool enableMasterIfNeeded = false}) {
      final cfg = PrayerAlarmConfig(
        prayerKey: slot.prayerKey,
        enabled: enabled,
        iqamahGapMinutes: iqamahGap,
        alarmRef: alarmRef,
        alarmOffsetMinutes: alarmOffset,
      );
      ref.read(settingsProvider.notifier).updateWith(
            (s) => s.copyWithPrayerAlarmConfig(cfg),
          );
      if (enableMasterIfNeeded &&
          enabled &&
          !ref.read(settingsProvider).prayerAlarmMasterEnabled) {
        ref.read(prayerAlarmProvider.notifier).setMasterAlarmEnabled(true);
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final cs = Theme.of(sheetCtx).colorScheme;
            final iqamahDt = slot.adhanTime.add(Duration(minutes: iqamahGap));
            const int minIqamahOffset = -60;
            final int maxIqamahOffset =
                slot.safetyLimitTime.difference(iqamahDt).inMinutes.clamp(0, 60);

            if (alarmRef == PrayerAlarmRef.beforeAdhan) {
              alarmOffset = alarmOffset.clamp(0, 120);
            } else {
              alarmOffset = alarmOffset.clamp(minIqamahOffset, maxIqamahOffset);
            }

            DateTime? previewAlarmDt;
            if (enabled) {
              if (alarmRef == PrayerAlarmRef.beforeAdhan) {
                previewAlarmDt =
                    slot.adhanTime.subtract(Duration(minutes: alarmOffset));
              } else {
                previewAlarmDt = iqamahDt.add(Duration(minutes: alarmOffset));
              }
              if (previewAlarmDt.isAfter(slot.safetyLimitTime)) {
                previewAlarmDt = slot.safetyLimitTime;
              }
            }

            final String offsetHuman;
            if (alarmRef == PrayerAlarmRef.beforeAdhan) {
              offsetHuman = '$alarmOffset ${t.minutesUnitShort}';
            } else if (alarmOffset == 0) {
              offsetHuman = t.atIqamahTime;
            } else if (alarmOffset > 0) {
              offsetHuman = '+$alarmOffset ${t.minutesUnitShort}';
            } else {
              offsetHuman = '$alarmOffset ${t.minutesUnitShort}';
            }

            final nextBoundaryName = _prayerName(slot.nextBoundaryKey, t);
            final limitFormatted = DailyPrayerData.format12Hour(
              slot.safetyLimitTime,
              am: t.amLabel,
              pm: t.pmLabel,
            );

            return Directionality(
              textDirection: t.textDirection,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  18,
                  4,
                  18,
                  24 + MediaQuery.viewInsetsOf(sheetCtx).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _prayerIcon(slot.prayerKey),
                          color: cs.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_prayerName(slot.prayerKey, t)} — ${t.editScheduleLabel}',
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${t.adhanLabel}: ${DailyPrayerData.format12Hour(slot.adhanTime, am: t.amLabel, pm: t.pmLabel)}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: cs.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),

                    // Live computed summary row inside editor
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          _ScheduleMetricColumn(
                            label: t.adhanLabel,
                            value: DailyPrayerData.format12Hour(
                              slot.adhanTime,
                              am: t.amLabel,
                              pm: t.pmLabel,
                            ),
                            accentColor: cs.primary,
                            isHighlighted: true,
                          ),
                          _ScheduleMetricColumn(
                            label: t.iqamahLabel,
                            value: DailyPrayerData.format12Hour(
                              iqamahDt,
                              am: t.amLabel,
                              pm: t.pmLabel,
                            ),
                            accentColor: cs.onSurface,
                          ),
                          _ScheduleMetricColumn(
                            label: t.alarmLabel,
                            value: previewAlarmDt != null
                                ? DailyPrayerData.format12Hour(
                                    previewAlarmDt,
                                    am: t.amLabel,
                                    pm: t.pmLabel,
                                  )
                                : t.alarmOffLabel,
                            accentColor: previewAlarmDt != null
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Iqamah Gap Stepper
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.iqamahGapLabel,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '+$iqamahGap ${t.minutesUnitShort} (${t.maxShortLabel} ${slot.maxAllowedIqamahGap} ${t.minutesUnitShort})',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _StepperChipButton(
                          icon: Icons.remove_rounded,
                          tooltip: '-1',
                          onTap: iqamahGap > 0
                              ? () {
                                  setSheetState(() => iqamahGap -= 1);
                                  persistSlotNow();
                                }
                              : null,
                        ),
                        SizedBox(
                          width: 72,
                          child: Text(
                            '+$iqamahGap ${t.minutesUnitShort}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                        _StepperChipButton(
                          icon: Icons.add_rounded,
                          tooltip: '+1',
                          onTap: iqamahGap < slot.maxAllowedIqamahGap
                              ? () {
                                  setSheetState(() => iqamahGap += 1);
                                  persistSlotNow();
                                }
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [5, 10, 15, 20, 30]
                          .where((v) => v <= slot.maxAllowedIqamahGap)
                          .map((presetMin) {
                        final selected = iqamahGap == presetMin;
                        return ChoiceChip(
                          label: Text('+$presetMin ${t.minutesUnitShort}'),
                          selected: selected,
                          onSelected: (_) {
                            setSheetState(() => iqamahGap = presetMin);
                            persistSlotNow();
                          },
                        );
                      }).toList(),
                    ),

                    const Divider(height: 24),

                    // Per-Prayer Alarm Switch
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${_prayerName(slot.prayerKey, t)} ${t.alarmLabel}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      value: enabled,
                      onChanged: (v) {
                        setSheetState(() => enabled = v);
                        persistSlotNow(enableMasterIfNeeded: v);
                      },
                    ),

                    if (enabled) ...[
                      const SizedBox(height: 8),
                      Text(
                        t.alarmRefLabel,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<PrayerAlarmRef>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: PrayerAlarmRef.beforeAdhan,
                              label: Text(
                                t.beforeAdhanOption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            ButtonSegment(
                              value: PrayerAlarmRef.relativeToIqamah,
                              label: Text(
                                t.relativeToIqamahOption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                          selected: {alarmRef},
                          onSelectionChanged: (sel) {
                            setSheetState(() {
                              alarmRef = sel.first;
                              if (alarmRef == PrayerAlarmRef.beforeAdhan) {
                                alarmOffset = 10;
                              } else {
                                alarmOffset = -5.clamp(
                                  minIqamahOffset,
                                  maxIqamahOffset,
                                );
                              }
                            });
                            persistSlotNow();
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              alarmRef == PrayerAlarmRef.beforeAdhan
                                  ? t.minutesBeforeLabel
                                  : t.offsetFromIqamahLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _StepperChipButton(
                            icon: Icons.remove_rounded,
                            tooltip: '-1',
                            onTap: (alarmRef == PrayerAlarmRef.beforeAdhan
                                    ? alarmOffset > 0
                                    : alarmOffset > minIqamahOffset)
                                ? () {
                                    setSheetState(() => alarmOffset -= 1);
                                    persistSlotNow();
                                  }
                                : null,
                          ),
                          SizedBox(
                            width: 74,
                            child: Text(
                              offsetHuman,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ),
                          _StepperChipButton(
                            icon: Icons.add_rounded,
                            tooltip: '+1',
                            onTap: (alarmRef == PrayerAlarmRef.beforeAdhan
                                    ? alarmOffset < 120
                                    : alarmOffset < maxIqamahOffset)
                                ? () {
                                    setSheetState(() => alarmOffset += 1);
                                    persistSlotNow();
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Safety limit notice box
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 16,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t.safetyBufferNote(
                                nextBoundaryName,
                                limitFormatted,
                              ),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    Text(
                      t.autoSavedHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(t.done),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prayerState = ref.watch(prayerTimesProvider);
    final alarmState = ref.watch(prayerAlarmProvider);
    final settings = ref.watch(settingsProvider);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;
    final palette = _featurePalette(context, settings);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );

    final data = prayerState.data;
    final nextInfo =
        data != null ? _resolveNextPrayer(data, settings, t) : null;
    final methodObj = AlAdhanCatalog.methodById(settings.prayerMethod);
    final schoolLabel =
        settings.prayerSchool == 1 ? t.schoolHanafi : t.schoolShafi;
    final soundOption = AlAdhanCatalog.soundById(settings.alarmSoundType);

    final List<ComputedPrayerSlot> slots = data != null
        ? (alarmState.slots.length == 5
            ? alarmState.slots
            : data.computeDailySlots(
                referenceDay: _now,
                tuneFor: settings.tuneFor,
                configs: settings.prayerConfigs,
                masterAlarmEnabled: settings.prayerAlarmMasterEnabled,
                dismissedTodayKeys: alarmState.dismissedTodayKeys,
              ))
        : const [];

    final showKahfBanner = ref.watch(kahfBannerVisibleProvider);

    return ListView(
      padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 32),
      children: [
        if (showKahfBanner && widget.onOpenSurah != null) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_stories_rounded, color: cs.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.kahfBannerTitle,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            t.kahfBannerDesc,
                            style: TextStyle(
                              fontSize: 12.2,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => widget.onOpenSurah!(18),
                      icon: const Icon(Icons.menu_book_rounded, size: 16),
                      label: Text(t.kahfOpenSurahBtn),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => ref
                          .read(kahfBannerVisibleProvider.notifier)
                          .dismissForToday(),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: Text(t.closeLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        // Hero Card: Location, Hijri Date & Live Next-Prayer Countdown
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                palette.headerBg,
                AppBranding.darkEmerald,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: palette.headerBg.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    settings.prayerLocationMode == 'gps'
                        ? Icons.my_location_rounded
                        : Icons.location_on_rounded,
                    color: AppBranding.accentGold,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      settings.displayLocationLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: t.refreshLabel,
                    visualDensity: VisualDensity.compact,
                    onPressed: prayerState.isLoading
                        ? null
                        : () => ref
                            .read(prayerTimesProvider.notifier)
                            .load(forceRefresh: true),
                    icon: prayerState.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                  ),
                ],
              ),
              if (data != null) ...[
                const SizedBox(height: 6),
                Text(
                  '${data.hijriDay} ${HijriMonthCatalog.monthName(data.hijriMonthNumber, contentLangFor(t.lang))}${t.lang == 'ar' ? '' : ' (${data.hijriMonthAr})'} ${data.hijriYear} ${t.hijriEraShort}',
                  style: TextStyle(
                    color: AppBranding.accentGold.withValues(alpha: 0.95),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${t.weekdayFullFromEn(data.weekdayEn)}, ${data.gregorianReadable}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 16),
                if (nextInfo != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          MediaQuery.sizeOf(context).width < 370 ? 11 : 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.nextPrayerLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${nextInfo.name} • ${DailyPrayerData.format12Hour(nextInfo.time, am: t.amLabel, pm: t.pmLabel)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize:
                                      MediaQuery.sizeOf(context).width < 370
                                          ? 15
                                          : 17,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              t.remainingLabel,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              _formatCountdown(nextInfo.time.difference(_now)),
                              style: TextStyle(
                                color: AppBranding.accentGold,
                                fontSize:
                                    MediaQuery.sizeOf(context).width < 370
                                        ? 18
                                        : 20,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Quick Location Actions (Use GPS + Change City)
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: prayerState.isFetchingGps
                    ? null
                    : () => ref
                        .read(prayerTimesProvider.notifier)
                        .useGpsLocation(
                          permissionDeniedMsg: t.gpsPermissionError,
                          serviceDisabledMsg: t.gpsServiceDisabled,
                        ),
                icon: prayerState.isFetchingGps
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded, size: 18),
                label: Text(
                  prayerState.isFetchingGps ? t.gpsFetching : t.useGps,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showPrayerLocationPickerSheet(context, ref, t),
                icon: const Icon(Icons.edit_location_alt_rounded, size: 18),
                label: Text(
                  t.changeCity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),

        if (prayerState.gpsNotice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.errorContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: cs.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    prayerState.gpsNotice!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () =>
                      ref.read(prayerTimesProvider.notifier).clearGpsNotice(),
                  icon: Icon(Icons.close_rounded,
                      size: 16, color: cs.onErrorContainer),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Prayer Schedule Cards (Adhan, Iqamah, Alarm) — Shown IMMEDIATELY below Location
        if (data == null && prayerState.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 42),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (data == null && prayerState.error != null)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Column(
              children: [
                Icon(Icons.cloud_off_rounded, size: 36, color: cs.error),
                const SizedBox(height: 10),
                Text(t.loadError, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref
                      .read(prayerTimesProvider.notifier)
                      .load(forceRefresh: true),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(t.retry),
                ),
              ],
            ),
          )
        else if (data != null) ...[
          // Build chronological cards: Fajr, Sunrise strip, Dhuhr, Asr, Maghrib, Isha
          ...slots.expand((slot) {
            final isNext = nextInfo != null &&
                nextInfo.key == slot.prayerKey &&
                nextInfo.time.day == _now.day;
            final label = _prayerName(slot.prayerKey, t);
            final icon = _prayerIcon(slot.prayerKey);
            final cfg = settings.alarmConfigFor(slot.prayerKey);
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final highlightColor =
                isDark ? AppBranding.accentGold : cs.primary;

            final String alarmText;
            final Color alarmColor;
            if (!settings.prayerAlarmMasterEnabled ||
                !slot.prayerAlarmEnabled ||
                slot.alarmTime == null) {
              alarmText = t.alarmOffLabel;
              alarmColor = cs.onSurfaceVariant;
            } else if (slot.dismissedToday) {
              alarmText = t.dismissedTodayLabel;
              alarmColor = AppBranding.accentGold;
            } else {
              alarmText = DailyPrayerData.format12Hour(
                slot.alarmTime!,
                am: t.amLabel,
                pm: t.pmLabel,
              );
              alarmColor = highlightColor;
            }

            final bool alarmOn =
                settings.prayerAlarmMasterEnabled && cfg.enabled;

            final cardWidget = Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isNext
                    ? cs.primaryContainer.withValues(alpha: 0.45)
                    : palette.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isNext ? cs.primary : palette.cardBorder,
                  width: isNext ? 1.5 : 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openSlotEditor(slot),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Tier 1: Full-width Prayer Heading + optional Masjid tune delta
                        Row(
                          children: [
                            Icon(
                              icon,
                              size: 20,
                              color: isNext ? cs.primary : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isNext
                                      ? FontWeight.w800
                                      : FontWeight.w700,
                                  color: isNext ? cs.primary : cs.onSurface,
                                ),
                              ),
                            ),
                            if (slot.tuneMinutes != 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: highlightColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  slot.tuneMinutes > 0
                                      ? '+${slot.tuneMinutes} ${t.minutesUnitShort}'
                                      : '${slot.tuneMinutes} ${t.minutesUnitShort}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: highlightColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Tier 2: Action buttons bar below heading
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () async {
                                final bool turningOn = !cfg.enabled;
                                await ref
                                    .read(settingsProvider.notifier)
                                    .updateWith(
                                      (s) => s.copyWithPrayerAlarmConfig(
                                        cfg.copyWith(enabled: turningOn),
                                      ),
                                    );
                                if (turningOn &&
                                    !ref
                                        .read(settingsProvider)
                                        .prayerAlarmMasterEnabled) {
                                  await ref
                                      .read(prayerAlarmProvider.notifier)
                                      .setMasterAlarmEnabled(true);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: alarmOn
                                      ? highlightColor.withValues(alpha: 0.12)
                                      : cs.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: alarmOn
                                        ? highlightColor.withValues(alpha: 0.45)
                                        : cs.outlineVariant
                                            .withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      alarmOn
                                          ? Icons.alarm_on_rounded
                                          : Icons.alarm_off_rounded,
                                      size: 16,
                                      color: alarmColor,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      alarmText,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: alarmColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _openSlotEditor(slot),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: cs.outlineVariant
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.tune_rounded,
                                      size: 15,
                                      color: cs.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      t.editScheduleLabel,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: 0.36),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _ScheduleMetricColumn(
                                label: t.adhanLabel,
                                value: DailyPrayerData.format12Hour(
                                  slot.adhanTime,
                                  am: t.amLabel,
                                  pm: t.pmLabel,
                                ),
                                accentColor: highlightColor,
                                isHighlighted: true,
                                flex: 4,
                              ),
                              _ScheduleMetricColumn(
                                label:
                                    '${t.iqamahLabel} (+${slot.effectiveIqamahGap} ${t.minutesUnitShort})',
                                value: DailyPrayerData.format12Hour(
                                  slot.iqamahTime,
                                  am: t.amLabel,
                                  pm: t.pmLabel,
                                ),
                                accentColor: cs.onSurface,
                                flex: 3,
                              ),
                              _ScheduleMetricColumn(
                                label: t.alarmLabel,
                                value: alarmText,
                                accentColor: alarmColor,
                                flex: 3,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );

            if (slot.prayerKey == 'fajr') {
              final sunriseDt = data.tunedTimeFor('sunrise', 0, _now);
              final sunriseStrip = Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: palette.cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: palette.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      size: 18,
                      color: AppBranding.accentGold,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t.sunriseName,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      DailyPrayerData.format12Hour(
                        sunriseDt,
                        am: t.amLabel,
                        pm: t.pmLabel,
                      ),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppBranding.accentGold,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
              return [cardWidget, sunriseStrip];
            }
            return [cardWidget];
          }),

          const SizedBox(height: 4),

          // Method & School Info Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Icon(Icons.calculate_outlined,
                    size: 15, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${methodObj.displayName(settings.appLanguage)} • $schoolLabel',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                if (data.loadedFromCache) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      t.offlineCachedNote,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),
        ],

        // Master Prayer Alarm & Sound Quick Control Bar (Below Prayer Schedule)
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          decoration: BoxDecoration(
            color: settings.prayerAlarmMasterEnabled
                ? cs.primaryContainer.withValues(alpha: 0.38)
                : palette.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: settings.prayerAlarmMasterEnabled
                  ? cs.primary.withValues(alpha: 0.5)
                  : palette.cardBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    settings.prayerAlarmMasterEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    color: settings.prayerAlarmMasterEnabled
                        ? cs.primary
                        : cs.onSurfaceVariant,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.prayerAlarmsTitle,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          soundOption.displayName(settings.appLanguage),
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    onPressed: () => showPrayerAlarmSoundSheet(context, ref, t),
                    icon: Icon(Icons.graphic_eq_rounded, size: 17, color: cs.primary),
                    label: Text(
                      t.alarmSoundSettings,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Switch(
                    value: settings.prayerAlarmMasterEnabled,
                    onChanged: (v) => ref
                        .read(prayerAlarmProvider.notifier)
                        .setMasterAlarmEnabled(v),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Auto-Silent (DND) during Prayer Card (Below Alarms)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: settings.autoSilentEnabled
                ? cs.primaryContainer.withValues(alpha: 0.25)
                : palette.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: settings.autoSilentEnabled
                  ? cs.primary.withValues(alpha: 0.45)
                  : palette.cardBorder,
            ),
          ),
          child: const PrayerAutoSilentSection(),
        ),

        if (data != null) ...[
          const SizedBox(height: 12),

          // Direct Masjid Time Tune Section
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.cardBorder),
            ),
            child: const PrayerTuneControlList(),
          ),
        ],
      ],
    );
  }
}

class _ScheduleMetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;
  final bool isHighlighted;
  final int flex;

  const _ScheduleMetricColumn({
    required this.label,
    required this.value,
    required this.accentColor,
    this.isHighlighted = false,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isHighlighted ? 11 : 10.5,
            fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
            color: isHighlighted ? accentColor : cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isHighlighted ? 16.5 : 13,
            fontWeight: isHighlighted ? FontWeight.w900 : FontWeight.w700,
            color: accentColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

    if (!isHighlighted) {
      return Expanded(flex: flex, child: content);
    }

    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: accentColor.withValues(alpha: 0.25)),
        ),
        child: content,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. HIJRI-MONTH-FIRST CALENDAR VIEW (Large Hijri Day + Small English Date)
// ---------------------------------------------------------------------------
class HijriCalendarView extends ConsumerWidget {
  const HijriCalendarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cal = ref.watch(hijriCalendarProvider);
    final notifier = ref.read(hijriCalendarProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final t = ref.watch(stringsProvider);
    final cs = Theme.of(context).colorScheme;
    final palette = _featurePalette(context, settings);
    final double scale = AppTypography.unifiedScale(settings);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 860,
    );

    final now = DateTime.now();
    final contentLang = contentLangFor(t.lang);
    final hijriMonthPrimary = HijriMonthCatalog.monthName(
      cal.hijriMonth,
      contentLang,
    );
    final hijriMonthArabic = cal.days.isNotEmpty
        ? cal.days.first.hijriMonthAr
        : HijriMonthCatalog.monthName(cal.hijriMonth, 'ar');

    String gregorianSpan = '';
    if (cal.days.isNotEmpty) {
      final first = cal.days.first;
      final last = cal.days.last;
      final fm = t.gregMonthShort(first.gregorianMonth);
      final lm = t.gregMonthShort(last.gregorianMonth);
      if (first.gregorianYear == last.gregorianYear) {
        gregorianSpan = fm == lm
            ? '$fm ${first.gregorianYear}'
            : '$fm – $lm ${last.gregorianYear}';
      } else {
        gregorianSpan =
            '$fm ${first.gregorianYear} – $lm ${last.gregorianYear}';
      }
    }

    // Offset blank cells before Hijri Day 1 based on its Gregorian weekday (Sun=0..Sat=6)
    final int firstWeekday = cal.days.isNotEmpty
        ? (cal.days.first.gregorianDate.weekday % 7)
        : 0;

    CalendarDayEntry? selectedEntry;
    for (final d in cal.days) {
      if (d.gregorianYear == cal.selectedDate.year &&
          d.gregorianMonth == cal.selectedDate.month &&
          d.gregorianDay == cal.selectedDate.day) {
        selectedEntry = d;
        break;
      }
    }
    selectedEntry ??= cal.days.isNotEmpty ? cal.days.first : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 32),
      children: [
        // Hijri Month Navigation Header (Tier 1 full-width heading + Tier 2 nav actions)
        NoTextScaling(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            decoration: BoxDecoration(
              color: palette.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$hijriMonthPrimary ${cal.hijriYear} ${t.hijriEraShort}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppTypography.scaled(17.5, scale),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: AppTypography.scaled(13.0, scale),
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                    children: [
                      TextSpan(
                        text: hijriMonthArabic,
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.opticalArabic(
                            AppTypography.scaled(13.0, scale),
                          ),
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      if (gregorianSpan.isNotEmpty)
                        TextSpan(text: '  •  $gregorianSpan'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filledTonal(
                      tooltip: t.previousLabel,
                      visualDensity: VisualDensity.compact,
                      onPressed: notifier.previousMonth,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    TextButton.icon(
                      onPressed: notifier.goToToday,
                      icon: const Icon(Icons.today_rounded, size: 17),
                      label: Text(
                        t.todayLabel,
                        style: TextStyle(
                          fontSize: AppTypography.scaled(13.5, scale),
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: t.nextLabel,
                      visualDensity: VisualDensity.compact,
                      onPressed: notifier.nextMonth,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Hijri Calendar Grid Card (Large Hijri Day + Small Gregorian Date below)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.cardBorder),
          ),
          child: Column(
            children: [
              Row(
                children: List.generate(7, (idx) {
                  final isFri = idx == 5;
                  final wd = t.weekdayShort(idx);
                  return Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          wd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isFri ? cs.primary : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const Divider(height: 10),
              if (cal.isLoading && cal.days.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (cal.error != null && cal.days.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.cloud_off_rounded, size: 34, color: cs.error),
                      const SizedBox(height: 8),
                      Text(t.loadError, textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () => notifier.loadHijriMonth(
                          cal.hijriYear,
                          cal.hijriMonth,
                          forceRefresh: true,
                        ),
                        child: Text(t.retry),
                      ),
                    ],
                  ),
                )
              else
                Builder(
                  builder: (gridCtx) {
                    final textScale = MediaQuery.textScalerOf(gridCtx)
                        .scale(1.0)
                        .clamp(0.85, 2.2);
                    final cellAspectRatio = (0.86 /
                            math.max(1.0, textScale * 0.72))
                        .clamp(0.48, 0.86);
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 4,
                        childAspectRatio: cellAspectRatio,
                      ),
                      itemCount: firstWeekday + cal.days.length,
                      itemBuilder: (_, idx) {
                        if (idx < firstWeekday) {
                          return const SizedBox.shrink();
                        }
                        final dayIndex = idx - firstWeekday;
                        final dayEntry = cal.days[dayIndex];
                        final gDate = dayEntry.gregorianDate;
                        final isToday = gDate.year == now.year &&
                            gDate.month == now.month &&
                            gDate.day == now.day;
                        final isSelected = gDate.year == cal.selectedDate.year &&
                            gDate.month == cal.selectedDate.month &&
                            gDate.day == cal.selectedDate.day;
                        final isFriday = gDate.weekday == DateTime.friday;
                        final hasHoliday = dayEntry.holidays.isNotEmpty;

                        final showGregMonth =
                            dayIndex == 0 || dayEntry.gregorianDay == 1;
                        final smallGregText = showGregMonth
                            ? '${dayEntry.gregorianDay} ${t.gregMonthShort(dayEntry.gregorianMonth)}'
                            : '${dayEntry.gregorianDay}';

                        return Material(
                          color: isToday
                              ? cs.primary
                              : (isSelected
                                  ? cs.primaryContainer.withValues(alpha: 0.65)
                                  : (isFriday
                                      ? cs.primary.withValues(alpha: 0.06)
                                      : Colors.transparent)),
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: () => notifier.selectDay(gDate),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(11),
                                border: isSelected && !isToday
                                    ? Border.all(color: cs.primary, width: 1.4)
                                    : null,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 3,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${dayEntry.hijriDay}',
                                          style: TextStyle(
                                            fontSize: 16.5,
                                            height: 1.05,
                                            fontWeight: FontWeight.w800,
                                            color: isToday
                                                ? Colors.white
                                                : cs.onSurface,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                        if (hasHoliday) ...[
                                          const SizedBox(width: 2),
                                          Container(
                                            width: 5,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              color: isToday
                                                  ? Colors.white
                                                  : AppBranding.accentGold,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  smallGregText,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: showGregMonth
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isToday
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : (showGregMonth
                                            ? cs.primary
                                            : cs.onSurfaceVariant),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Selected Date Detail Card
        if (selectedEntry != null)
          NoTextScaling(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${selectedEntry.hijriDay}',
                        style: GoogleFonts.amiri(
                          fontSize: AppTypography.opticalArabic(
                            AppTypography.scaled(19.0, scale),
                          ),
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: AppTypography.scaled(14.5, scale),
                              fontWeight: FontWeight.w700,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    '${selectedEntry.hijriDay} ${HijriMonthCatalog.monthName(selectedEntry.hijriMonthNumber, contentLang)}',
                              ),
                              if (t.lang != 'ar') ...[
                                const TextSpan(text: ' ('),
                                TextSpan(
                                  text: selectedEntry.hijriMonthAr,
                                  style: GoogleFonts.amiri(
                                    fontSize: AppTypography.opticalArabic(
                                      AppTypography.scaled(14.5, scale),
                                    ),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const TextSpan(text: ')'),
                              ],
                              TextSpan(
                                text:
                                    ' ${selectedEntry.hijriYear} ${t.hijriEraShort}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${t.weekdayFullFromEn(selectedEntry.weekdayEn)}, ${selectedEntry.gregorianDay} ${t.gregMonthFull(selectedEntry.gregorianMonth)} ${selectedEntry.gregorianYear}',
                          style: TextStyle(
                            fontSize: AppTypography.scaled(12.5, scale),
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        if (selectedEntry.holidays.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            selectedEntry.holidays.join(' • '),
                            style: TextStyle(
                              fontSize: AppTypography.scaled(12.0, scale),
                              fontWeight: FontWeight.w700,
                              color: AppBranding.accentGold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 12),

        // Hijri Moon Sighting Offset (-1 / 0 / +1)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.cardBorder),
          ),
          child: const HijriAdjustmentControl(),
        ),
      ],
    );
  }
}
