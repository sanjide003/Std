import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/api_config.dart';
import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_typography.dart';
import '../models/ibadah_models.dart';
import '../providers/quran_providers.dart';
import '../services/ibadah_audio_controller.dart';
import '../services/ibadah_data_service.dart';
import '../widgets/focused_index_scaffold.dart';
import '../widgets/ibadah_audio_card.dart';
import '../widgets/tv_mode_widgets.dart';
import 'settings_screen.dart';

enum IbadahSection {
  niyyah,
  salah,
  rawatib,
  mayyith,
}

class SalahHubView extends ConsumerWidget {
  final Future<void> Function(String featureId) onOpenFeature;

  const SalahHubView({
    super.key,
    required this.onOpenFeature,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = settings.themeMode == 'sepia';
    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 880,
    );
    final double scale = AppTypography.unifiedScale(settings);

    final items = <({
      int index,
      IconData icon,
      Color accent,
      String arabicTitle,
      String title,
      String subtitle,
      VoidCallback onTap,
    })>[
      (
        index: 1,
        icon: Icons.record_voice_over_rounded,
        accent: const Color(0xFF047857),
        arabicTitle: 'نِيَّةُ الصَّلَاةِ',
        title: t.actionNiyyah,
        subtitle: t.salahNiyyahDesc,
        onTap: () => onOpenFeature('ibadah_niyyah'),
      ),
      (
        index: 2,
        icon: Icons.menu_book_outlined,
        accent: const Color(0xFF0F766E),
        arabicTitle: 'الشُّرُوطُ وَالأَرْكَانُ وَالصِّفَةُ',
        title: t.salahHubCardTitle,
        subtitle: t.salahStepsDesc,
        onTap: () => onOpenFeature('ibadah_salah'),
      ),
      (
        index: 3,
        icon: Icons.schedule_rounded,
        accent: const Color(0xFFB45309),
        arabicTitle: 'السُّنَنُ الرَّوَاتِبُ وَالسُّوَرُ',
        title: t.actionRawatibSurahs,
        subtitle: t.salahRawatibDesc,
        onTap: () => onOpenFeature('ibadah_rawatib'),
      ),
      (
        index: 4,
        icon: Icons.volunteer_activism_rounded,
        accent: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
        arabicTitle: 'أَحْكَامُ الجَنَائِزِ وَالتَّلْقِينُ',
        title: t.actionMayyithGuide,
        subtitle: t.salahMayyithDesc,
        onTap: () => onOpenFeature('ibadah_mayyith'),
      ),
    ];

    return NoTextScaling(
      child: ListView(
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
        children: [
          Text(
            t.salahHubSubtitle,
            style: TextStyle(
              fontSize: AppTypography.scaled(13.5, scale),
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          for (final item in items)
            _SalahHubCard(
              indexText: ApiConfig.toArabicNumber(item.index),
              icon: item.icon,
              accent: item.accent,
              arabicTitle: item.arabicTitle,
              title: item.title,
              subtitle: item.subtitle,
              cardBg: cardBg,
              cardBorder: cardBorder,
              scale: scale,
              onTap: item.onTap,
            ),
        ],
      ),
    );
  }
}

class _SalahHubCard extends StatelessWidget {
  final String indexText;
  final IconData icon;
  final Color accent;
  final String arabicTitle;
  final String title;
  final String subtitle;
  final Color cardBg;
  final Color cardBorder;
  final double scale;
  final VoidCallback onTap;

  const _SalahHubCard({
    required this.indexText,
    required this.icon,
    required this.accent,
    required this.arabicTitle,
    required this.title,
    required this.subtitle,
    required this.cardBg,
    required this.cardBorder,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final double titlePx = AppTypography.scaled(16.0, scale);
    final double subtitlePx = AppTypography.scaled(12.2, scale);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.25),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 23, color: accent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                arabicTitle,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiri(
                                  fontSize: AppTypography.scaled(
                                    AppTypography.baselineArabicFontSize,
                                    scale,
                                  ),
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              indexText,
                              style: GoogleFonts.amiri(
                                fontSize: AppTypography.opticalArabic(subtitlePx),
                                fontWeight: FontWeight.w700,
                                color: accent.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: titlePx,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: subtitlePx,
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.72),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IbadahGuideScreen extends ConsumerStatefulWidget {
  final IbadahSection section;
  final void Function(int surahNo)? onOpenSurah;

  const IbadahGuideScreen({
    super.key,
    this.section = IbadahSection.salah,
    this.onOpenSurah,
  });

  @override
  ConsumerState<IbadahGuideScreen> createState() => _IbadahGuideScreenState();
}

class _IbadahGuideScreenState extends ConsumerState<IbadahGuideScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    IbadahAudioController.instance.stopOnDispose();
    super.dispose();
  }

  ({Color cardBg, Color cardBorder}) _palette(
    BuildContext context,
    String themeMode,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = themeMode == 'sepia';
    return (
      cardBg: isDark
          ? const Color(0xFF141A17)
          : (isSepia ? const Color(0xFFFFFDF7) : Colors.white),
      cardBorder: isDark
          ? const Color(0xFF23302A)
          : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6)),
    );
  }

  bool _matchesQuery(List<String> fields) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    for (final f in fields) {
      if (f.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  Future<void> _openFocusedDetail({
    required int initialIndex,
    required int itemCount,
    required String Function(int index, AppStrings strings, String headingLang)
        titleBuilder,
    required Widget Function(
      BuildContext context,
      int index,
      AppStrings strings,
      String headingLang,
      String expLang,
    ) itemBuilder,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FocusedDetailPage(
          initialIndex: initialIndex,
          itemCount: itemCount,
          settingsScope: SettingsScope.ibadah,
          titleBuilder: titleBuilder,
          itemBuilder: itemBuilder,
          onIndexChanged: (_) {
            IbadahAudioController.instance.stopOnDispose();
          },
        ),
      ),
    );
    IbadahAudioController.instance.stopOnDispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final lang = settings.appLanguage;
    final headingLang =
        settings.ibadahMalayalamHeadings ? 'ml' : contentLangFor(lang);
    final hStrings = AppStrings(headingLang);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _palette(context, settings.themeMode);
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 880,
    );

    // Stop playback automatically if audio bar visibility is toggled off in Settings.
    ref.listen<bool>(
      settingsProvider.select((s) => s.ibadahShowAudio),
      (prev, next) {
        if (prev == true && !next) {
          IbadahAudioController.instance.stopOnDispose();
        }
      },
    );

    // Show clean localized feedback when an offline audio asset is not bundled yet.
    ref.listen<int>(
      ibadahAudioProvider.select((s) => s.missingAssetTick),
      (prev, next) {
        if (prev != null && next > prev && mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.audioNotFoundMessage),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
    );

    switch (widget.section) {
      case IbadahSection.niyyah:
        return _buildNiyyahIndex(
          t: t,
          hStrings: hStrings,
          headingLang: headingLang,
          palette: palette,
          hPad: hPad,
          accentColor: accentColor,
          cs: cs,
        );
      case IbadahSection.salah:
        return _buildSalahIndex(
          t: t,
          hStrings: hStrings,
          headingLang: headingLang,
          palette: palette,
          hPad: hPad,
          accentColor: accentColor,
          cs: cs,
        );
      case IbadahSection.rawatib:
        return _buildRawatibIndex(
          t: t,
          hStrings: hStrings,
          headingLang: headingLang,
          palette: palette,
          hPad: hPad,
          accentColor: accentColor,
          cs: cs,
        );
      case IbadahSection.mayyith:
        return _buildMayyithIndex(
          t: t,
          hStrings: hStrings,
          headingLang: headingLang,
          palette: palette,
          hPad: hPad,
          accentColor: accentColor,
          cs: cs,
        );
    }
  }

  Widget _buildSearchAndList({
    required AppStrings t,
    required ({Color cardBg, Color cardBorder}) palette,
    required double hPad,
    required ColorScheme cs,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 8),
          child: FeatureIndexSearchBar(
            controller: _searchCtrl,
            query: _query,
            onChanged: (v) => setState(() => _query = v),
            onClear: () {
              _searchCtrl.clear();
              setState(() => _query = '');
            },
            hintText: t.searchItemsHint,
            clearTooltip: t.clearSearchLabel,
            cardBg: palette.cardBg,
            cardBorder: palette.cardBorder,
          ),
        ),
        Expanded(
          child: itemCount == 0
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 40,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t.noMatchingItems,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 28),
                  itemCount: itemCount,
                  itemBuilder: itemBuilder,
                ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. NIYYAH INDEX -> SINGLE FOCUSED NIYYAH DETAIL
  // ---------------------------------------------------------------------------
  Widget _buildNiyyahIndex({
    required AppStrings t,
    required AppStrings hStrings,
    required String headingLang,
    required ({Color cardBg, Color cardBorder}) palette,
    required double hPad,
    required Color accentColor,
    required ColorScheme cs,
  }) {
    final asyncBundle = ref.watch(ibadahNiyyahProvider);
    return asyncBundle.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _ErrorNotice(
        message: t.loadError,
        onRetry: () => ref.invalidate(ibadahNiyyahProvider),
        retryLabel: t.retry,
      ),
      data: (bundle) {
        final entries = <_NiyyahIndexEntry>[
          for (final fard in bundle.fardPrayers)
            _NiyyahIndexEntry.fard(fard),
          for (final sunnah in bundle.sunnahPrayers)
            _NiyyahIndexEntry.sunnah(sunnah),
          for (final other in bundle.otherNiyyahs)
            _NiyyahIndexEntry.other(other),
        ];

        final filteredIndices = <int>[
          for (int i = 0; i < entries.length; i++)
            if (_matchesQuery([
              entries[i].searchText,
            ]))
              i,
        ];

        return _buildSearchAndList(
          t: t,
          palette: palette,
          hPad: hPad,
          cs: cs,
          itemCount: filteredIndices.length,
          itemBuilder: (_, pos) {
            final fullIdx = filteredIndices[pos];
            final entry = entries[fullIdx];
            final String title = entry.fard != null
                ? entry.fard!.titleFor(headingLang)
                : entry.sunnah!.titleFor(headingLang);
            final String subtitle = entry.fard != null
                ? '${hStrings.fardBadgeLabel} · ${entry.fard!.rakaat} ${hStrings.rakaatUnitLabel}'
                : (entry.isOther
                    ? hStrings.otherNiyyahsBadgeLabel
                    : hStrings.sunnahBadgeLabel);
            final String arabicPreview = entry.fard != null
                ? entry.fard!.titleAr
                : entry.sunnah!.titleAr;

            return FeatureIndexTile(
              indexNumber: fullIdx + 1,
              title: title,
              subtitleMeta: subtitle,
              trailingArabic: arabicPreview,
              isHighlighted: entry.fard != null || entry.isOther,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              accentColor: (entry.fard != null || entry.isOther)
                  ? accentColor
                  : AppBranding.accentGold,
              onTap: () => _openFocusedDetail(
                initialIndex: fullIdx,
                itemCount: entries.length,
                titleBuilder: (idx, _, hLang) {
                  final e = entries[idx];
                  return e.fard != null
                      ? e.fard!.titleFor(hLang)
                      : e.sunnah!.titleFor(hLang);
                },
                itemBuilder: (_, idx, strings, hLang, eLang) {
                  final e = entries[idx];
                  return _NiyyahFocusedDetailBody(
                    entry: e,
                    orderNumber: idx + 1,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 2. SALAH GUIDE INDEX -> SINGLE FOCUSED STEP / SHART / ARKAN DETAIL
  // ---------------------------------------------------------------------------
  Widget _buildSalahIndex({
    required AppStrings t,
    required AppStrings hStrings,
    required String headingLang,
    required ({Color cardBg, Color cardBorder}) palette,
    required double hPad,
    required Color accentColor,
    required ColorScheme cs,
  }) {
    final asyncBundle = ref.watch(ibadahSalahGuideProvider);
    return asyncBundle.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _ErrorNotice(
        message: t.loadError,
        onRetry: () => ref.invalidate(ibadahSalahGuideProvider),
        retryLabel: t.retry,
      ),
      data: (bundle) {
        final entries = <_SalahIndexEntry>[
          if (bundle.conditions.isNotEmpty)
            _SalahIndexEntry.shart(bundle.conditions),
          if (bundle.arkan.isNotEmpty) _SalahIndexEntry.arkan(bundle.arkan),
          for (final step in bundle.steps) _SalahIndexEntry.step(step),
        ];

        final filteredIndices = <int>[
          for (int i = 0; i < entries.length; i++)
            if (_matchesQuery([entries[i].searchText(hStrings)])) i,
        ];

        final int stepOffset =
            (bundle.conditions.isNotEmpty ? 1 : 0) +
                (bundle.arkan.isNotEmpty ? 1 : 0);

        return _buildSearchAndList(
          t: t,
          palette: palette,
          hPad: hPad,
          cs: cs,
          itemCount: filteredIndices.length,
          itemBuilder: (_, pos) {
            final fullIdx = filteredIndices[pos];
            final entry = entries[fullIdx];
            late final String title;
            late final String subtitle;
            late final Color rowAccent;

            if (entry.conditions != null) {
              title = hStrings.shartChecklistTitle;
              subtitle = hStrings.shartCountSummary(entry.conditions!.length);
              rowAccent = accentColor;
            } else if (entry.arkan != null) {
              final qawliCount =
                  entry.arkan!.where((r) => r.isQawli).length;
              title = hStrings.arkanSectionTitle;
              subtitle =
                  '${hStrings.pillarsCountSummary(entry.arkan!.length, qawliCount)} · ${hStrings.fardBadgeLabel}';
              rowAccent = accentColor;
            } else {
              final step = entry.step!;
              title = step.titleFor(headingLang);
              subtitle =
                  '${step.postureFor(headingLang)} · ${step.isFard ? hStrings.fardBadgeLabel : hStrings.sunnahBadgeLabel}';
              rowAccent =
                  step.isFard ? accentColor : AppBranding.accentGold;
            }

            return FeatureIndexTile(
              indexNumber: fullIdx + 1,
              title: title,
              subtitleMeta: subtitle,
              isHighlighted: entry.step?.isFard ?? true,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              accentColor: rowAccent,
              onTap: () => _openFocusedDetail(
                initialIndex: fullIdx,
                itemCount: entries.length,
                titleBuilder: (idx, _, hLang) {
                  final e = entries[idx];
                  final hs = AppStrings(hLang);
                  if (e.conditions != null) return hs.shartChecklistTitle;
                  if (e.arkan != null) return hs.arkanSectionTitle;
                  return e.step!.titleFor(hLang);
                },
                itemBuilder: (_, idx, __, ___, ____) {
                  final e = entries[idx];
                  if (e.conditions != null) {
                    return _SalahShartFocusedBody(conditions: e.conditions!);
                  }
                  if (e.arkan != null) {
                    return _SalahArkanFocusedBody(
                      arkan: e.arkan!,
                      steps: bundle.steps,
                      stepOffset: stepOffset,
                    );
                  }
                  return _SalahStepFocusedBody(step: e.step!);
                },
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 3. RAWATIB & RECOMMENDED SURAHS INDEX -> SINGLE ITEM DETAIL
  // ---------------------------------------------------------------------------
  Widget _buildRawatibIndex({
    required AppStrings t,
    required AppStrings hStrings,
    required String headingLang,
    required ({Color cardBg, Color cardBorder}) palette,
    required double hPad,
    required Color accentColor,
    required ColorScheme cs,
  }) {
    final asyncBundle = ref.watch(ibadahSunnahSurahsProvider);
    return asyncBundle.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _ErrorNotice(
        message: t.loadError,
        onRetry: () => ref.invalidate(ibadahSunnahSurahsProvider),
        retryLabel: t.retry,
      ),
      data: (bundle) {
        final entries = <_RawatibIndexEntry>[
          for (final g in bundle.rawatib) ...[
            for (final item in g.before)
              _RawatibIndexEntry.rawatib(
                prayerGroup: g,
                rawatibItem: item,
                isBefore: true,
              ),
            for (final item in g.after)
              _RawatibIndexEntry.rawatib(
                prayerGroup: g,
                rawatibItem: item,
                isBefore: false,
              ),
          ],
          for (final sGroup in bundle.recommendedSurahs)
            _RawatibIndexEntry.surahGroup(sGroup),
        ];

        final filteredIndices = <int>[
          for (int i = 0; i < entries.length; i++)
            if (_matchesQuery([entries[i].searchText])) i,
        ];

        return _buildSearchAndList(
          t: t,
          palette: palette,
          hPad: hPad,
          cs: cs,
          itemCount: filteredIndices.length,
          itemBuilder: (_, pos) {
            final fullIdx = filteredIndices[pos];
            final entry = entries[fullIdx];
            late final String title;
            late final String subtitle;
            late final Color rowAccent;

            if (entry.rawatibItem != null) {
              final g = entry.prayerGroup!;
              final item = entry.rawatibItem!;
              final timingBadge = entry.isBefore
                  ? hStrings.beforePrayerLabel
                  : hStrings.afterPrayerLabel;
              final muakkadahLabel = item.isMuakkadah
                  ? hStrings.muakkadahBadgeLabel
                  : hStrings.ghairMuakkadahBadgeLabel;
              title = '${g.prayerFor(headingLang)} — ${item.timingFor(headingLang)}';
              subtitle =
                  '$timingBadge · $muakkadahLabel · ${item.rakaat} ${hStrings.rakaatUnitLabel}';
              rowAccent =
                  item.isMuakkadah ? accentColor : AppBranding.accentGold;
            } else {
              final sg = entry.surahGroup!;
              title = sg.occasionFor(headingLang);
              subtitle =
                  '${hStrings.recommendedSurahsTitle} · ${sg.surahs.length} ${hStrings.surahsCountUnitLabel}';
              rowAccent = AppBranding.accentGold;
            }

            return FeatureIndexTile(
              indexNumber: fullIdx + 1,
              title: title,
              subtitleMeta: subtitle,
              isHighlighted: entry.rawatibItem?.isMuakkadah ?? false,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              accentColor: rowAccent,
              onTap: () => _openFocusedDetail(
                initialIndex: fullIdx,
                itemCount: entries.length,
                titleBuilder: (idx, _, hLang) {
                  final e = entries[idx];
                  if (e.rawatibItem != null) {
                    return '${e.prayerGroup!.prayerFor(hLang)} — ${e.rawatibItem!.timingFor(hLang)}';
                  }
                  return e.surahGroup!.occasionFor(hLang);
                },
                itemBuilder: (_, idx, __, ___, ____) {
                  final e = entries[idx];
                  if (e.rawatibItem != null) {
                    return _RawatibItemFocusedBody(
                      group: e.prayerGroup!,
                      item: e.rawatibItem!,
                      isBefore: e.isBefore,
                      orderNumber: idx + 1,
                    );
                  }
                  return _RecommendedSurahsFocusedBody(
                    group: e.surahGroup!,
                    onOpenSurah: widget.onOpenSurah,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 4. MAYYITH GUIDE INDEX -> SINGLE FOCUSED ITEM DETAIL
  // ---------------------------------------------------------------------------
  Widget _buildMayyithIndex({
    required AppStrings t,
    required AppStrings hStrings,
    required String headingLang,
    required ({Color cardBg, Color cardBorder}) palette,
    required double hPad,
    required Color accentColor,
    required ColorScheme cs,
  }) {
    final asyncBundle = ref.watch(ibadahMayyithProvider);
    return asyncBundle.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _ErrorNotice(
        message: t.loadError,
        onRetry: () => ref.invalidate(ibadahMayyithProvider),
        retryLabel: t.retry,
      ),
      data: (bundle) {
        final entries = <_MayyithIndexEntry>[
          for (final stage in bundle.preparationStages)
            _MayyithIndexEntry.prep(stage),
          for (final n in bundle.niyyah) _MayyithIndexEntry.niyyah(n),
          for (final tk in bundle.takbirs) _MayyithIndexEntry.takbir(tk),
          for (final b in bundle.burialAndTalqeen)
            _MayyithIndexEntry.burial(b),
        ];

        final filteredIndices = <int>[
          for (int i = 0; i < entries.length; i++)
            if (_matchesQuery([entries[i].searchText])) i,
        ];

        return _buildSearchAndList(
          t: t,
          palette: palette,
          hPad: hPad,
          cs: cs,
          itemCount: filteredIndices.length,
          itemBuilder: (_, pos) {
            final fullIdx = filteredIndices[pos];
            final entry = entries[fullIdx];
            late final String title;
            late final String subtitle;
            late final Color rowAccent;

            if (entry.prep != null) {
              title = entry.prep!.titleFor(headingLang);
              subtitle = hStrings.mayyithPrepTitle;
              rowAccent = accentColor;
            } else if (entry.niyyah != null) {
              title = entry.niyyah!.titleFor(headingLang);
              subtitle = '${hStrings.mayyithNiyyahTitle} · ${hStrings.fardBadgeLabel}';
              rowAccent = accentColor;
            } else if (entry.takbir != null) {
              title = entry.takbir!.titleFor(headingLang);
              subtitle =
                  '${hStrings.mayyithTakbirsTitle} · ${hStrings.takbirLabel} ${entry.takbir!.takbirNumber}';
              rowAccent = AppBranding.accentGold;
            } else {
              title = entry.burial!.titleFor(headingLang);
              subtitle = hStrings.mayyithBurialTitle;
              rowAccent = accentColor;
            }

            return FeatureIndexTile(
              indexNumber: fullIdx + 1,
              title: title,
              subtitleMeta: subtitle,
              isHighlighted: entry.takbir != null,
              cardBg: palette.cardBg,
              cardBorder: palette.cardBorder,
              accentColor: rowAccent,
              onTap: () => _openFocusedDetail(
                initialIndex: fullIdx,
                itemCount: entries.length,
                titleBuilder: (idx, _, hLang) {
                  final e = entries[idx];
                  if (e.prep != null) return e.prep!.titleFor(hLang);
                  if (e.niyyah != null) return e.niyyah!.titleFor(hLang);
                  if (e.takbir != null) return e.takbir!.titleFor(hLang);
                  return e.burial!.titleFor(hLang);
                },
                itemBuilder: (_, idx, __, ___, ____) {
                  final e = entries[idx];
                  return _MayyithFocusedBody(
                    entry: e,
                    orderNumber: idx + 1,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// =============================================================================
// INDEX ENTRY DESCRIPTORS
// =============================================================================

class _NiyyahIndexEntry {
  final FardNiyyahPrayer? fard;
  final SunnahNiyyahItem? sunnah;
  final bool isOther;

  const _NiyyahIndexEntry.fard(this.fard)
      : sunnah = null,
        isOther = false;
  const _NiyyahIndexEntry.sunnah(this.sunnah)
      : fard = null,
        isOther = false;
  const _NiyyahIndexEntry.other(this.sunnah)
      : fard = null,
        isOther = true;

  String get searchText {
    if (fard != null) {
      return '${fard!.titleEn} ${fard!.titleMl} ${fard!.titleAr}';
    }
    return '${sunnah!.titleEn} ${sunnah!.titleMl} ${sunnah!.titleAr}';
  }
}

class _SalahIndexEntry {
  final List<SalahCondition>? conditions;
  final List<SalahRukn>? arkan;
  final SalahStep? step;

  const _SalahIndexEntry.shart(this.conditions)
      : arkan = null,
        step = null;
  const _SalahIndexEntry.arkan(this.arkan)
      : conditions = null,
        step = null;
  const _SalahIndexEntry.step(this.step)
      : conditions = null,
        arkan = null;

  String searchText(AppStrings hStrings) {
    if (conditions != null) {
      return '${hStrings.shartChecklistTitle} shart conditions നിബന്ധനകൾ';
    }
    if (arkan != null) {
      return '${hStrings.arkanSectionTitle} arkan fard pillars അർക്കാൻ';
    }
    return '${step!.titleEn} ${step!.titleMl} ${step!.postureEn} ${step!.postureMl}';
  }
}

class _RawatibIndexEntry {
  final PrayerRawatibGroup? prayerGroup;
  final RawatibItem? rawatibItem;
  final bool isBefore;
  final RecommendedSurahGroup? surahGroup;

  const _RawatibIndexEntry.rawatib({
    required this.prayerGroup,
    required this.rawatibItem,
    required this.isBefore,
  }) : surahGroup = null;

  const _RawatibIndexEntry.surahGroup(this.surahGroup)
      : prayerGroup = null,
        rawatibItem = null,
        isBefore = false;

  String get searchText {
    if (rawatibItem != null) {
      return '${prayerGroup!.prayerEn} ${prayerGroup!.prayerMl} ${rawatibItem!.timingEn} ${rawatibItem!.timingMl}';
    }
    final surahNames = surahGroup!.surahs
        .map((s) => '${s.nameEn} ${s.nameMl} ${s.nameAr}')
        .join(' ');
    return '${surahGroup!.occasionEn} ${surahGroup!.occasionMl} $surahNames';
  }
}

class _MayyithIndexEntry {
  final MayyithPrepStage? prep;
  final MayyithNiyyahItem? niyyah;
  final MayyithTakbirStep? takbir;
  final MayyithBurialItem? burial;

  const _MayyithIndexEntry.prep(this.prep)
      : niyyah = null,
        takbir = null,
        burial = null;
  const _MayyithIndexEntry.niyyah(this.niyyah)
      : prep = null,
        takbir = null,
        burial = null;
  const _MayyithIndexEntry.takbir(this.takbir)
      : prep = null,
        niyyah = null,
        burial = null;
  const _MayyithIndexEntry.burial(this.burial)
      : prep = null,
        niyyah = null,
        takbir = null;

  String get searchText {
    if (prep != null) return '${prep!.titleEn} ${prep!.titleMl}';
    if (niyyah != null) return '${niyyah!.titleEn} ${niyyah!.titleMl}';
    if (takbir != null) return '${takbir!.titleEn} ${takbir!.titleMl}';
    return '${burial!.titleEn} ${burial!.titleMl}';
  }
}

// =============================================================================
// FOCUSED SINGLE-ITEM DETAIL BODIES
// =============================================================================

({Color cardBg, Color cardBorder}) _detailPalette(
  BuildContext context,
  String themeMode,
) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isSepia = themeMode == 'sepia';
  return (
    cardBg: isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white),
    cardBorder: isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6)),
  );
}

class _NiyyahFocusedDetailBody extends ConsumerStatefulWidget {
  final _NiyyahIndexEntry entry;
  final int orderNumber;

  const _NiyyahFocusedDetailBody({
    required this.entry,
    required this.orderNumber,
  });

  @override
  ConsumerState<_NiyyahFocusedDetailBody> createState() =>
      _NiyyahFocusedDetailBodyState();
}

class _NiyyahFocusedDetailBodyState
    extends ConsumerState<_NiyyahFocusedDetailBody> {
  String _selectedRole = 'munfarid';

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    if (widget.entry.fard != null) {
      final prayer = widget.entry.fard!;
      final variant = prayer.variantForRole(_selectedRole);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Row(
              children: [
                _RoleSegmentButton(
                  label: hStrings.roleMunfarid,
                  selected: _selectedRole == 'munfarid',
                  accentColor: accentColor,
                  onTap: () {
                    IbadahAudioController.instance.stopOnDispose();
                    setState(() => _selectedRole = 'munfarid');
                  },
                ),
                _RoleSegmentButton(
                  label: hStrings.roleImam,
                  selected: _selectedRole == 'imam',
                  accentColor: accentColor,
                  onTap: () {
                    IbadahAudioController.instance.stopOnDispose();
                    setState(() => _selectedRole = 'imam');
                  },
                ),
                _RoleSegmentButton(
                  label: hStrings.roleMamoom,
                  selected: _selectedRole == 'mamoom',
                  accentColor: accentColor,
                  onTap: () {
                    IbadahAudioController.instance.stopOnDispose();
                    setState(() => _selectedRole = 'mamoom');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IbadahAudioCard(
            orderBadge: '${widget.orderNumber}',
            title: prayer.titleFor(headingLang),
            subtitle: variant.labelFor(headingLang),
            badgeText: '${prayer.rakaat} ${hStrings.rakaatUnitLabel}',
            badgeColor: accentColor,
            isHighlighted: true,
            arabicText: variant.arabic,
            transliterationMl: variant.transliterationMl,
            meaningText: variant.meaningFor(expLang),
            audioPath: variant.audioPath,
            showTransliteration: settings.ibadahShowTransliteration,
            showMeaning: settings.ibadahShowMeaning,
            showNotes: settings.ibadahShowNotes,
            showAudio: settings.ibadahShowAudio,
            strings: t,
            cardBg: palette.cardBg,
            cardBorder: palette.cardBorder,
          ),
        ],
      );
    }

    final item = widget.entry.sunnah!;
    final points = item.pointsFor(expLang);
    final double scale = AppTypography.unifiedScale(settings);
    return IbadahAudioCard(
      orderBadge: '${widget.orderNumber}',
      title: item.titleFor(headingLang),
      badgeText: widget.entry.isOther
          ? hStrings.otherNiyyahsBadgeLabel
          : hStrings.sunnahBadgeLabel,
      badgeColor: widget.entry.isOther ? accentColor : AppBranding.accentGold,
      isHighlighted: widget.entry.isOther,
      arabicText: item.arabic,
      transliterationMl: item.transliterationMl,
      meaningText: item.meaningFor(expLang),
      noteText: item.noteFor(expLang),
      audioPath: item.audioPath,
      showTransliteration: settings.ibadahShowTransliteration,
      showMeaning: settings.ibadahShowMeaning,
      showNotes: settings.ibadahShowNotes,
      showAudio: settings.ibadahShowAudio,
      strings: t,
      cardBg: palette.cardBg,
      cardBorder: palette.cardBorder,
      footerExtra: points.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final pt in points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      pt,
                      style: TextStyle(
                        fontSize: AppTypography.scaled(14.8, scale),
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SalahShartFocusedBody extends ConsumerWidget {
  final List<SalahCondition> conditions;

  const _SalahShartFocusedBody({required this.conditions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    final double scale = AppTypography.unifiedScale(settings);

    return NoTextScaling(
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.format_list_numbered_rounded,
                          size: 19,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          hStrings.shartChecklistTitle,
                          style: TextStyle(
                            fontSize: AppTypography.scaled(16.0, scale),
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          hStrings.shartCountSummary(conditions.length),
                          style: TextStyle(
                            fontSize: AppTypography.scaled(11.5, scale),
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: palette.cardBorder),
            for (int i = 0; i < conditions.length; i++) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            conditions[i].titleFor(headingLang),
                            style: TextStyle(
                              fontSize: AppTypography.scaled(14.5, scale),
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            conditions[i].descFor(expLang),
                            style: TextStyle(
                              fontSize: AppTypography.scaled(15.0, scale),
                              height: 1.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (i < conditions.length - 1)
                Divider(height: 1, color: palette.cardBorder),
            ],
          ],
        ),
      ),
    );
  }
}

class _SalahArkanFocusedBody extends ConsumerStatefulWidget {
  final List<SalahRukn> arkan;
  final List<SalahStep> steps;
  final int stepOffset;

  const _SalahArkanFocusedBody({
    required this.arkan,
    required this.steps,
    required this.stepOffset,
  });

  @override
  ConsumerState<_SalahArkanFocusedBody> createState() =>
      _SalahArkanFocusedBodyState();
}

class _SalahArkanFocusedBodyState
    extends ConsumerState<_SalahArkanFocusedBody> {
  final Set<int> _expandedRuknOrders = {};
  final Set<int> _expandedSunnahStepOrders = {};

  static const List<int> _qawliSunnahStepOrders = [2, 4, 9, 10, 13];

  String _categoryLabel(SalahRukn rukn, AppStrings t, String headingLang) {
    final jsonType = rukn.typeFor(headingLang);
    if (jsonType.trim().isNotEmpty) return jsonType;
    switch (rukn.category) {
      case 'qawli':
        return t.qawliBadgeLabel;
      case 'qalbi':
        return t.qalbiBadgeLabel;
      default:
        return t.filiBadgeLabel;
    }
  }

  void _jumpToStep(BuildContext context, int stepOrder) {
    final stepIdx = widget.steps.indexWhere((s) => s.order == stepOrder);
    if (stepIdx < 0) return;
    IbadahAudioController.instance.stopOnDispose();
    FocusedDetailPage.jumpTo(context, widget.stepOffset + stepIdx);
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    final qawliCount = widget.arkan.where((r) => r.isQawli).length;
    final qawliSunnahSteps = [
      for (final order in _qawliSunnahStepOrders)
        ...widget.steps.where((s) => s.order == order),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tier 1 Heading + Tier 2 Summary Badges
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.foundation_rounded,
                            size: 19,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            hStrings.arkanSectionTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            hStrings.pillarsCountSummary(
                              widget.arkan.length,
                              qawliCount,
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                            ),
                          ),
                        ),
                        Text(
                          t.tapToExpandRecitation,
                          style: TextStyle(
                            fontSize: 11.8,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: palette.cardBorder),
              for (int i = 0; i < widget.arkan.length; i++)
                Builder(
                  builder: (_) {
                    final rukn = widget.arkan[i];
                    final isQawli = rukn.isQawli;
                    final isExpanded =
                        isQawli && _expandedRuknOrders.contains(rukn.order);
                    final Color badgeColor =
                        isQawli ? accentColor : cs.onSurfaceVariant;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Material(
                          color: isQawli
                              ? Color.alphaBlend(
                                  accentColor.withValues(
                                    alpha: isExpanded ? 0.09 : 0.035,
                                  ),
                                  palette.cardBg,
                                )
                              : Colors.transparent,
                          child: InkWell(
                            onTap: isQawli
                                ? () {
                                    setState(() {
                                      if (isExpanded) {
                                        _expandedRuknOrders.remove(rukn.order);
                                      } else {
                                        _expandedRuknOrders.add(rukn.order);
                                      }
                                    });
                                  }
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isQawli
                                              ? accentColor
                                              : accentColor.withValues(
                                                  alpha: 0.14,
                                                ),
                                          borderRadius:
                                              BorderRadius.circular(9),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            '${rukn.order}',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: isQawli
                                                  ? Colors.white
                                                  : accentColor,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          rukn.titleFor(headingLang),
                                          style: TextStyle(
                                            fontSize: 14.2,
                                            fontWeight: isQawli
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            height: 1.4,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                      if (isQawli) ...[
                                        const SizedBox(width: 8),
                                        Icon(
                                          isExpanded
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons
                                                  .keyboard_arrow_down_rounded,
                                          color: accentColor,
                                          size: 24,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 42,
                                    ),
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeColor.withValues(
                                              alpha: isQawli ? 0.14 : 0.08,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            border: Border.all(
                                              color: badgeColor.withValues(
                                                alpha: isQawli ? 0.35 : 0.18,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (isQawli) ...[
                                                Icon(
                                                  Icons.record_voice_over_rounded,
                                                  size: 13,
                                                  color: accentColor,
                                                ),
                                                const SizedBox(width: 4),
                                              ],
                                              Text(
                                                _categoryLabel(
                                                  rukn,
                                                  t,
                                                  headingLang,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 11.2,
                                                  fontWeight: isQawli
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                  color: badgeColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isQawli)
                                          Text(
                                            t.tapToExpandRecitation,
                                            style: TextStyle(
                                              fontSize: 11.2,
                                              fontWeight: FontWeight.w700,
                                              color: accentColor,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: !isExpanded
                              ? const SizedBox.shrink()
                              : Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    2,
                                    12,
                                    12,
                                  ),
                                  child: IbadahAudioCard(
                                    orderBadge: '${rukn.order}',
                                    title: rukn.titleFor(headingLang),
                                    subtitle:
                                        _categoryLabel(rukn, t, headingLang),
                                    badgeText: hStrings.fardBadgeLabel,
                                    badgeColor: accentColor,
                                    isHighlighted: true,
                                    arabicText: rukn.arabic,
                                    transliterationMl: rukn.transliterationMl,
                                    meaningText: rukn.meaningMl,
                                    noteText: rukn.noteMl,
                                    audioPath: rukn.audioPath,
                                    showTransliteration: true,
                                    showMeaning: true,
                                    showNotes: true,
                                    showAudio: settings.ibadahShowAudio,
                                    strings: t,
                                    cardBg: palette.cardBg,
                                    cardBorder: palette.cardBorder,
                                    footerExtra: rukn.linkedStepOrder != null
                                        ? Align(
                                            alignment:
                                                AlignmentDirectional.centerStart,
                                            child: FilledButton.tonalIcon(
                                              onPressed: () => _jumpToStep(
                                                context,
                                                rukn.linkedStepOrder!,
                                              ),
                                              icon: const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 17,
                                              ),
                                              label: Text(
                                                t.openInStepOrderBtn,
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                        ),
                        if (i < widget.arkan.length - 1)
                          Divider(height: 1, color: palette.cardBorder),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),

        // Clearly separated Qawli Sunnahs section (Wajjahtu, Surah, First Tashahhud, Fajr Qunoot, Complete Dua before Salam)
        if (qawliSunnahSteps.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: palette.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppBranding.accentGold
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              size: 19,
                              color: AppBranding.accentGold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              t.qawliSunnahRecitationsTitle,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.qawliSunnahRecitationsNote,
                        style: TextStyle(
                          fontSize: 12.2,
                          height: 1.45,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.cardBorder),
                for (int i = 0; i < qawliSunnahSteps.length; i++)
                  Builder(
                    builder: (_) {
                      final step = qawliSunnahSteps[i];
                      final isExpanded =
                          _expandedSunnahStepOrders.contains(step.order);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Material(
                            color: isExpanded
                                ? AppBranding.accentGold
                                    .withValues(alpha: 0.06)
                                : Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  if (isExpanded) {
                                    _expandedSunnahStepOrders
                                        .remove(step.order);
                                  } else {
                                    _expandedSunnahStepOrders.add(step.order);
                                  }
                                });
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 12, 14, 12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 30,
                                          height: 30,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppBranding.accentGold
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              '${step.order}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppBranding.accentGold,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            step.titleFor(headingLang),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              height: 1.35,
                                              color: cs.onSurface,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          isExpanded
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons
                                                  .keyboard_arrow_down_rounded,
                                          color: AppBranding.accentGold,
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 42,
                                      ),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppBranding.accentGold
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                            ),
                                            child: Text(
                                              '${hStrings.sunnahBadgeLabel} · ${t.qawliBadgeLabel}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: AppBranding.accentGold,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            step.postureFor(headingLang),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: !isExpanded
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      2,
                                      12,
                                      12,
                                    ),
                                    child: IbadahAudioCard(
                                      orderBadge: '${step.order}',
                                      title: step.titleFor(headingLang),
                                      subtitle: step.postureFor(headingLang),
                                      badgeText: hStrings.sunnahBadgeLabel,
                                      badgeColor: AppBranding.accentGold,
                                      arabicText: step.arabic,
                                      transliterationMl: step.transliterationMl,
                                      meaningText: step.meaningFor(expLang),
                                      noteText: step.noteFor(expLang),
                                      audioPath: step.audioPath,
                                      showTransliteration: true,
                                      showMeaning: true,
                                      showNotes: true,
                                      showAudio: settings.ibadahShowAudio,
                                      strings: t,
                                      cardBg: palette.cardBg,
                                      cardBorder: palette.cardBorder,
                                      footerExtra: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: OutlinedButton.icon(
                                          onPressed: () =>
                                              _jumpToStep(context, step.order),
                                          icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 17,
                                          ),
                                          label: Text(t.openInStepOrderBtn),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          if (i < qawliSunnahSteps.length - 1)
                            Divider(height: 1, color: palette.cardBorder),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SalahStepFocusedBody extends ConsumerWidget {
  final SalahStep step;

  const _SalahStepFocusedBody({required this.step});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    return IbadahAudioCard(
      orderBadge: '${step.order}',
      title: step.titleFor(headingLang),
      subtitle: step.postureFor(headingLang),
      badgeText:
          step.isFard ? hStrings.fardBadgeLabel : hStrings.sunnahBadgeLabel,
      badgeColor: step.isFard ? accentColor : AppBranding.accentGold,
      isHighlighted: step.isFard,
      arabicText: step.arabic,
      transliterationMl: step.transliterationMl,
      meaningText: step.meaningFor(expLang),
      noteText: step.noteFor(expLang),
      audioPath: step.audioPath,
      showTransliteration: settings.ibadahShowTransliteration,
      showMeaning: settings.ibadahShowMeaning,
      showNotes: settings.ibadahShowNotes,
      showAudio: settings.ibadahShowAudio,
      strings: t,
      cardBg: palette.cardBg,
      cardBorder: palette.cardBorder,
    );
  }
}

class _RawatibItemFocusedBody extends ConsumerWidget {
  final PrayerRawatibGroup group;
  final RawatibItem item;
  final bool isBefore;
  final int orderNumber;

  const _RawatibItemFocusedBody({
    required this.group,
    required this.item,
    required this.isBefore,
    required this.orderNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    return IbadahAudioCard(
      orderBadge: '$orderNumber',
      title: item.timingFor(headingLang),
      subtitle:
          '${group.prayerFor(headingLang)} · ${isBefore ? hStrings.beforePrayerLabel : hStrings.afterPrayerLabel}',
      badgeText: item.isMuakkadah
          ? hStrings.muakkadahBadgeLabel
          : hStrings.ghairMuakkadahBadgeLabel,
      badgeColor: item.isMuakkadah ? accentColor : AppBranding.accentGold,
      isHighlighted: item.isMuakkadah,
      arabicText: item.arabic,
      transliterationMl: item.transliterationMl,
      meaningText: item.meaningMl,
      noteText: item.noteFor(expLang),
      audioPath: item.audioPath,
      showTransliteration: settings.ibadahShowTransliteration,
      showMeaning: settings.ibadahShowMeaning,
      showNotes: settings.ibadahShowNotes,
      showAudio: settings.ibadahShowAudio,
      strings: t,
      cardBg: palette.cardBg,
      cardBorder: palette.cardBorder,
    );
  }
}

class _RecommendedSurahsFocusedBody extends ConsumerWidget {
  final RecommendedSurahGroup group;
  final void Function(int surahNo)? onOpenSurah;

  const _RecommendedSurahsFocusedBody({
    required this.group,
    this.onOpenSurah,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    final double scale = AppTypography.unifiedScale(settings);
    final double namePx = AppTypography.scaled(15.0, scale);

    return NoTextScaling(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tier 1: Full-width heading + Tier 2 badge
            Text(
              group.occasionFor(headingLang),
              style: TextStyle(
                fontSize: AppTypography.scaled(17.0, scale),
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppBranding.accentGold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${hStrings.recommendedSurahsTitle} · ${group.surahs.length} ${hStrings.surahsCountUnitLabel}',
                    style: TextStyle(
                      fontSize: AppTypography.scaled(11.5, scale),
                      fontWeight: FontWeight.w800,
                      color: AppBranding.accentGold,
                    ),
                  ),
                ),
              ],
            ),
            if (settings.ibadahShowNotes) ...[
              const SizedBox(height: 10),
              Text(
                group.reasonFor(expLang),
                style: TextStyle(
                  fontSize: AppTypography.scaled(15.0, scale),
                  height: 1.55,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            for (final surah in group.surahs)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onOpenSurah == null
                        ? null
                        : () => onOpenSurah!(surah.surahNumber),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Tier 1: Arabic right-aligned on top, Malayalam/English directly below
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                surah.nameAr,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiri(
                                  fontSize: AppTypography.scaled(
                                    AppTypography.baselineArabicFontSize,
                                    scale,
                                  ),
                                  fontWeight: FontWeight.w700,
                                  color: accentColor,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${surah.surahNumber}. ${surah.nameFor(headingLang)}',
                            style: TextStyle(
                              fontSize: namePx,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            surah.tagFor(headingLang),
                            style: TextStyle(
                              fontSize: AppTypography.scaled(12.2, scale),
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          if (onOpenSurah != null) ...[
                            const SizedBox(height: 10),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.open_in_new_rounded,
                                      size: 15,
                                      color: accentColor,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      t.openInQuranReader,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: accentColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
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

class _MayyithFocusedBody extends ConsumerWidget {
  final _MayyithIndexEntry entry;
  final int orderNumber;

  const _MayyithFocusedBody({
    required this.entry,
    required this.orderNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final expLang = explanationLangFor(settings.appLanguage);
    final headingLang = settings.ibadahMalayalamHeadings
        ? 'ml'
        : contentLangFor(settings.appLanguage);
    final hStrings = AppStrings(headingLang);
    final palette = _detailPalette(context, settings.themeMode);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppBranding.accentGold : cs.primary;

    if (entry.prep != null) {
      final stage = entry.prep!;
      return IbadahAudioCard(
        orderBadge: '$orderNumber',
        title: stage.titleFor(headingLang),
        badgeText: hStrings.shafiiBadgeLabel,
        badgeColor: accentColor,
        arabicText: stage.arabic,
        transliterationMl: stage.transliterationMl,
        meaningText: stage.meaningMl,
        audioPath: stage.audioPath,
        showTransliteration: settings.ibadahShowTransliteration,
        showMeaning: settings.ibadahShowMeaning,
        showNotes: settings.ibadahShowNotes,
        showAudio: settings.ibadahShowAudio,
        strings: t,
        cardBg: palette.cardBg,
        cardBorder: palette.cardBorder,
        footerExtra: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final pt in stage.pointsFor(expLang))
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        pt,
                        style: TextStyle(
                          fontSize: AppTypography.scaled(
                            15.0,
                            AppTypography.unifiedScale(settings),
                          ),
                          height: 1.55,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    if (entry.niyyah != null) {
      final item = entry.niyyah!;
      return IbadahAudioCard(
        orderBadge: '$orderNumber',
        title: item.titleFor(headingLang),
        badgeText: hStrings.fardBadgeLabel,
        badgeColor: accentColor,
        arabicText: item.arabic,
        transliterationMl: item.transliterationMl,
        meaningText: item.meaningFor(expLang),
        audioPath: item.audioPath,
        showTransliteration: settings.ibadahShowTransliteration,
        showMeaning: settings.ibadahShowMeaning,
        showNotes: settings.ibadahShowNotes,
        showAudio: settings.ibadahShowAudio,
        strings: t,
        cardBg: palette.cardBg,
        cardBorder: palette.cardBorder,
      );
    }

    if (entry.takbir != null) {
      final step = entry.takbir!;
      return IbadahAudioCard(
        orderBadge: '$orderNumber',
        title: step.titleFor(headingLang),
        badgeText: '${hStrings.takbirLabel} ${step.takbirNumber}',
        badgeColor: AppBranding.accentGold,
        isHighlighted: true,
        arabicText: step.arabic,
        transliterationMl: step.transliterationMl,
        meaningText: step.meaningFor(expLang),
        noteText: step.noteFor(expLang),
        audioPath: step.audioPath,
        showTransliteration: settings.ibadahShowTransliteration,
        showMeaning: settings.ibadahShowMeaning,
        showNotes: settings.ibadahShowNotes,
        showAudio: settings.ibadahShowAudio,
        strings: t,
        cardBg: palette.cardBg,
        cardBorder: palette.cardBorder,
      );
    }

    final item = entry.burial!;
    return IbadahAudioCard(
      orderBadge: '$orderNumber',
      title: item.titleFor(headingLang),
      arabicText: item.arabic,
      transliterationMl: item.transliterationMl,
      meaningText: item.meaningMl,
      noteText: item.noteFor(expLang),
      audioPath: item.audioPath,
      showTransliteration: settings.ibadahShowTransliteration,
      showMeaning: settings.ibadahShowMeaning,
      showNotes: settings.ibadahShowNotes,
      showAudio: settings.ibadahShowAudio,
      strings: t,
      cardBg: palette.cardBg,
      cardBorder: palette.cardBorder,
    );
  }
}

// =============================================================================
// SMALL SHARED HELPERS
// =============================================================================

class _RoleSegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _RoleSegmentButton({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: selected ? accentColor : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  const _ErrorNotice({
    required this.message,
    required this.onRetry,
    required this.retryLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}
