import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_typography.dart';
import '../data/makharij_atlas_data.dart';
import '../providers/quran_providers.dart';
import '../services/ttq_audio_service.dart';
import '../widgets/ttq_audio_button.dart';
import '../widgets/tv_mode_widgets.dart';

enum _AtlasMode { letters, compare }

enum _AtlasOrder { makhraj, alphabetical }

class MakharijPhotoAtlasScreen extends ConsumerStatefulWidget {
  const MakharijPhotoAtlasScreen({super.key});

  @override
  ConsumerState<MakharijPhotoAtlasScreen> createState() =>
      _MakharijPhotoAtlasScreenState();
}

class _MakharijPhotoAtlasScreenState
    extends ConsumerState<MakharijPhotoAtlasScreen> {
  _AtlasMode _mode = _AtlasMode.letters;
  _AtlasOrder _order = _AtlasOrder.makhraj;
  MakhrajZone? _zoneFilter;
  final Map<String, GlobalKey> _letterKeys = {};
  final Map<String, GlobalKey> _groupKeys = {};
  late final TtqAudioController _audioCtrl;

  @override
  void initState() {
    super.initState();
    _audioCtrl = ref.read(ttqAudioProvider.notifier);
  }

  @override
  void dispose() {
    _audioCtrl.stopOnDispose();
    super.dispose();
  }

  GlobalKey _keyForLetter(String id) =>
      _letterKeys.putIfAbsent(id, () => GlobalKey());

  GlobalKey _keyForGroup(String id) =>
      _groupKeys.putIfAbsent(id, () => GlobalKey());

  void _jumpToLetter(String entryId) {
    final ctx = _letterKeys[entryId]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
        alignment: 0.05,
      );
    }
  }

  void _jumpToComparisonGroup(String groupId) {
    setState(() {
      _zoneFilter = null;
      _mode = _AtlasMode.compare;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _groupKeys[groupId]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
          alignment: 0.05,
        );
      }
    });
  }

  void _openZoomDialog({
    required String title,
    required String assetPath,
    required AppStrings t,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) => _AtlasDiagramZoomDialog(
        title: title,
        assetPath: assetPath,
        resetTooltip: t.ttqResetZoom,
        zoomHint: t.ttqZoomHint,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TtqAudioState>(ttqAudioProvider, (prev, next) {
      if (next.errorTick != (prev?.errorTick ?? 0) && next.lastError != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.lastError!)));
      }
    });

    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = settings.themeMode == 'sepia';
    final headerBg =
        isDark ? AppBranding.darkEmerald : AppBranding.headerEmerald;
    final canvasBg = isDark
        ? const Color(0xFF0A0D0C)
        : (isSepia ? const Color(0xFFFBF6E9) : const Color(0xFFF3F6F4));
    final cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));
    final accent = isDark ? const Color(0xFF4CD994) : const Color(0xFF0B7A43);
    final expLang = t.explanationLang;
    final isMl = expLang == 'ml';
    final scale = AppTypography.unifiedScale(settings);
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 920,
    );

    final orderedEntries = MakharijAtlasData.entries
        .where((e) => _zoneFilter == null || e.zone == _zoneFilter)
        .toList()
      ..sort(
        (a, b) => _order == _AtlasOrder.makhraj
            ? a.makhrajOrder.compareTo(b.makhrajOrder)
            : a.alphaOrder.compareTo(b.alphaOrder),
      );

    final filteredGroups = MakharijAtlasData.comparisonGroups
        .where((g) => _zoneFilter == null || g.zone == _zoneFilter)
        .toList();

    return Directionality(
      textDirection: t.textDirection,
      child: Scaffold(
        backgroundColor: canvasBg,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: settings.tvModeEnabled ? 4 : null,
          backgroundColor: headerBg,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          title: settings.tvModeEnabled
              ? Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Text(
                        t.tajweedMakharijAtlasTab,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TvHeaderControlsInline(),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.tajweedMakharijAtlasTab,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      'مَخَارِجُ الْحُرُوفِ وَالمُقَارَنَة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
          actions: settings.tvModeEnabled
              ? const [SizedBox.shrink()]
              : const [
                  AppBarFontSizeControls(),
                  TvModeActionButton(),
                  SizedBox(width: 4),
                ],
        ),
        body: NoTextScaling(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Control Deck
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Mode Tabs
                      SegmentedButton<_AtlasMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment<_AtlasMode>(
                            value: _AtlasMode.letters,
                            label: Text(
                              isMl
                                  ? 'എല്ലാ അക്ഷരങ്ങളും (ഓർഡറിൽ)'
                                  : 'All Letters (Ordered)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ButtonSegment<_AtlasMode>(
                            value: _AtlasMode.compare,
                            label: Text(
                              isMl
                                  ? 'താരതമ്യം (Compare)'
                                  : 'Compare Similar Letters',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (sel) {
                          if (sel.isNotEmpty) {
                            setState(() => _mode = sel.first);
                          }
                        },
                      ),
                      if (_mode == _AtlasMode.letters) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(
                                isMl ? 'ഉച്ചാരണ ക്രമം' : 'Makhraj Order',
                              ),
                              selected: _order == _AtlasOrder.makhraj,
                              onSelected: (_) =>
                                  setState(() => _order = _AtlasOrder.makhraj),
                            ),
                            ChoiceChip(
                              label: Text(
                                isMl
                                    ? 'അക്ഷരമാലാ ക്രമം (أ–ي)'
                                    : 'Alphabetical (أ–ي)',
                              ),
                              selected: _order == _AtlasOrder.alphabetical,
                              onSelected: (_) => setState(
                                () => _order = _AtlasOrder.alphabetical,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      // Zone Filters
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final z in MakharijAtlasData.zones)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: FilterChip(
                                  label: Text(z.label.forLang(expLang)),
                                  selected: _zoneFilter == z.zone,
                                  onSelected: (_) =>
                                      setState(() => _zoneFilter = z.zone),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (_mode == _AtlasMode.letters &&
                          orderedEntries.isNotEmpty) ...[
                        Divider(height: 22, color: cardBorder),
                        Text(
                          isMl
                              ? 'നേരിട്ട് കാണാൻ അക്ഷരത്തിൽ തൊടുക (അല്ലെങ്കിൽ താഴോട്ട് സ്ക്രോൾ ചെയ്യുക):'
                              : 'Tap any letter to jump directly, or scroll down sequentially:',
                          style: TextStyle(
                            fontSize: AppTypography.scaled(11.8, scale),
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final entry in orderedEntries)
                                InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => _jumpToLetter(entry.id),
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 42,
                                      minHeight: 42,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerHighest
                                          .withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: cardBorder),
                                    ),
                                    child: Text(
                                      entry.letterAr,
                                      style: GoogleFonts.amiri(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_mode == _AtlasMode.letters)
                  for (int i = 0; i < orderedEntries.length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    KeyedSubtree(
                      key: _keyForLetter(orderedEntries[i].id),
                      child: _LetterAtlasCard(
                        entry: orderedEntries[i],
                        displayIndex: i + 1,
                        expLang: expLang,
                        strings: t,
                        isDark: isDark,
                        accent: accent,
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        scale: scale,
                        onZoom: (assetPath, title) => _openZoomDialog(
                          title: title,
                          assetPath: assetPath,
                          t: t,
                        ),
                        onCompare: () => _jumpToComparisonGroup(
                          orderedEntries[i].compareGroupId,
                        ),
                      ),
                    ),
                  ]
                else if (filteredGroups.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      children: [
                        Text(
                          isMl
                              ? 'ഈ വിഭാഗത്തിൽ പ്രത്യേക താരതമ്യ കാർഡുകൾ ഇല്ല.'
                              : 'No comparison cards in this zone filter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppTypography.scaled(14, scale),
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => setState(() => _zoneFilter = null),
                          child: Text(
                            isMl
                                ? 'എല്ലാ താരതമ്യങ്ങളും കാണിക്കുക'
                                : 'Show All Comparisons',
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (int i = 0; i < filteredGroups.length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    KeyedSubtree(
                      key: _keyForGroup(filteredGroups[i].id),
                      child: _ComparisonGroupCard(
                        group: filteredGroups[i],
                        expLang: expLang,
                        strings: t,
                        isDark: isDark,
                        accent: accent,
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        scale: scale,
                        onZoom: (assetPath, title) => _openZoomDialog(
                          title: title,
                          assetPath: assetPath,
                          t: t,
                        ),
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

class _WeightBadge extends StatelessWidget {
  final MakhrajWeight weight;
  final String expLang;
  final bool isDark;

  const _WeightBadge({
    required this.weight,
    required this.expLang,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isMl = expLang == 'ml';
    late final Color color;
    late final IconData icon;
    late final String label;

    switch (weight) {
      case MakhrajWeight.heavy:
        color = isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);
        icon = Icons.north_east_rounded;
        label = isMl ? 'എപ്പോഴും കനം (തഫ്ഖീം)' : 'Always Heavy';
      case MakhrajWeight.conditional:
        color = isDark ? const Color(0xFFFFCA62) : const Color(0xFFB45309);
        icon = Icons.tune_rounded;
        label = isMl ? 'സന്ദർഭാനുസൃതം' : 'Conditional Weight';
      case MakhrajWeight.light:
        color = isDark ? const Color(0xFF4CD994) : const Color(0xFF0B7A43);
        icon = Icons.south_east_rounded;
        label = isMl ? 'എപ്പോഴും നേർമ (തർഖീഖ്)' : 'Always Light';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _AtlasDiagramThumbnail extends StatelessWidget {
  final String assetPath;
  final String fallbackLetter;
  final VoidCallback onTap;

  const _AtlasDiagramThumbnail({
    required this.assetPath,
    required this.fallbackLetter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, __, ___) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      fallbackLetter,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiri(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Zoom',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

class _LetterAtlasCard extends ConsumerWidget {
  final MakharijAtlasEntry entry;
  final int displayIndex;
  final String expLang;
  final AppStrings strings;
  final bool isDark;
  final Color accent;
  final Color cardBg;
  final Color cardBorder;
  final double scale;
  final void Function(String assetPath, String title) onZoom;
  final VoidCallback onCompare;

  const _LetterAtlasCard({
    required this.entry,
    required this.displayIndex,
    required this.expLang,
    required this.strings,
    required this.isDark,
    required this.accent,
    required this.cardBg,
    required this.cardBorder,
    required this.scale,
    required this.onZoom,
    required this.onCompare,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isMl = expLang == 'ml';
    final displayTitle = '${entry.nameAr} · ${isMl ? entry.nameMl : entry.nameEn}';

    final diagramColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AtlasDiagramThumbnail(
          assetPath: entry.imagePath,
          fallbackLetter: entry.letterAr,
          onTap: () => onZoom(entry.imagePath, displayTitle),
        ),
        if (entry.secondaryImagePath != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => onZoom(
              entry.secondaryImagePath!,
              '${entry.nameAr} · ${isMl ? 'താരതമ്യ ചിത്രം' : 'Comparison Diagram'}',
            ),
            icon: const Icon(Icons.zoom_in_rounded, size: 18),
            label: Text(
              isMl
                  ? 'വിശദമായ താരതമ്യ / ദന്ത ചിത്രം കാണുക'
                  : 'Open Full Comparison / Dental Map',
            ),
          ),
        ],
      ],
    );

    final detailsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isMl ? 'ഉച്ചാരണ രീതി' : 'How to Articulate',
          style: TextStyle(
            fontSize: AppTypography.scaled(12.5, scale),
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.articulation.forLang(expLang),
          style: TextStyle(
            fontSize: AppTypography.scaled(13.4, scale),
            height: 1.52,
            color: cs.onSurface,
          ),
        ),
        Divider(height: 22, color: cardBorder),
        Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 16,
              color: isDark ? const Color(0xFFFFCA62) : const Color(0xFFB45309),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                isMl ? 'ശ്രദ്ധിക്കേണ്ട പിഴവ്' : 'Avoid This Mistake',
                style: TextStyle(
                  fontSize: AppTypography.scaled(12.5, scale),
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? const Color(0xFFFFCA62)
                      : const Color(0xFFB45309),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          entry.mistakeToAvoid.forLang(expLang),
          style: TextStyle(
            fontSize: AppTypography.scaled(13.2, scale),
            height: 1.5,
            color: cs.onSurfaceVariant,
          ),
        ),
        Divider(height: 22, color: cardBorder),
        Row(
          children: [
            Expanded(
              child: Text(
                isMl ? 'ഖുർആനിലെ ഉദാഹരണങ്ങൾ' : 'Quranic Examples',
                style: TextStyle(
                  fontSize: AppTypography.scaled(12.2, scale),
                  fontWeight: FontWeight.w800,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            TtqAudioButton(
              audioKey: 'atlas-${entry.id}',
              label: strings.ttqListenLabel,
              accent: accent,
              onPressed: () => ref.read(ttqAudioProvider.notifier).playArabicText(
                    key: 'atlas-${entry.id}',
                    arabicText:
                        '${entry.nameAr}، ${entry.examplesAr.join(' ، ')}',
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            entry.examplesAr.join('   ·   '),
            textAlign: TextAlign.right,
            style: GoogleFonts.amiri(
              fontSize: AppTypography.scaled(
                AppTypography.baselineArabicFontSize + 2,
                scale,
              ),
              fontWeight: FontWeight.w700,
              color: accent,
              height: 1.5,
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      entry.letterAr,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiri(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          displayIndex.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            entry.subZoneAr,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.amiri(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayTitle,
                      style: TextStyle(
                        fontSize: AppTypography.scaled(15.2, scale),
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.subZone.forLang(expLang),
                      style: TextStyle(
                        fontSize: AppTypography.scaled(12.2, scale),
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
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _WeightBadge(
                weight: entry.weight,
                expLang: expLang,
                isDark: isDark,
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(0, 36),
                ),
                onPressed: onCompare,
                icon: const Icon(Icons.compare_arrows_rounded, size: 17),
                label: Text(isMl ? 'താരതമ്യം' : 'Compare'),
              ),
            ],
          ),
          Divider(height: 22, color: cardBorder),
          LayoutBuilder(
            builder: (ctx, constraints) {
              if (constraints.maxWidth >= 660) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: diagramColumn),
                    const SizedBox(width: 16),
                    Expanded(child: detailsColumn),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  diagramColumn,
                  const SizedBox(height: 14),
                  detailsColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ComparisonGroupCard extends ConsumerWidget {
  final MakharijComparisonGroup group;
  final String expLang;
  final AppStrings strings;
  final bool isDark;
  final Color accent;
  final Color cardBg;
  final Color cardBorder;
  final double scale;
  final void Function(String assetPath, String title) onZoom;

  const _ComparisonGroupCard({
    required this.group,
    required this.expLang,
    required this.strings,
    required this.isDark,
    required this.accent,
    required this.cardBg,
    required this.cardBorder,
    required this.scale,
    required this.onZoom,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isMl = expLang == 'ml';
    final title = group.title.forLang(expLang);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              group.titleAr,
              textAlign: TextAlign.right,
              style: GoogleFonts.amiri(
                fontSize: AppTypography.scaled(19, scale),
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: AppTypography.scaled(15.5, scale),
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            group.subtitle.forLang(expLang),
            style: TextStyle(
              fontSize: AppTypography.scaled(12.8, scale),
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          _AtlasDiagramThumbnail(
            assetPath: group.diagramPath,
            fallbackLetter: group.items.map((e) => e.lettersAr).join(' · '),
            onTap: () => onZoom(group.diagramPath, title),
          ),
          if (group.secondaryDiagramPath != null) ...[
            const SizedBox(height: 10),
            _AtlasDiagramThumbnail(
              assetPath: group.secondaryDiagramPath!,
              fallbackLetter: group.items.map((e) => e.lettersAr).join(' · '),
              onTap: () => onZoom(group.secondaryDiagramPath!, '$title (2)'),
            ),
          ],
          const SizedBox(height: 14),
          for (int i = 0; i < group.items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          '${group.items[i].lettersAr}  ·  ${group.items[i].nameAr}',
                          style: GoogleFonts.amiri(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                      const Spacer(),
                      _WeightBadge(
                        weight: group.items[i].weight,
                        expLang: expLang,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    group.items[i].posture.forLang(expLang),
                    style: TextStyle(
                      fontSize: AppTypography.scaled(13, scale),
                      height: 1.48,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    group.items[i].keyCue.forLang(expLang),
                    style: TextStyle(
                      fontSize: AppTypography.scaled(12.2, scale),
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TtqAudioButton(
                        audioKey: 'cmp-${group.id}-${group.items[i].lettersAr}',
                        accent: accent,
                        onPressed: () =>
                            ref.read(ttqAudioProvider.notifier).playArabicText(
                                  key:
                                      'cmp-${group.id}-${group.items[i].lettersAr}',
                                  arabicText:
                                      '${group.items[i].nameAr}، ${group.items[i].exampleAr}',
                                ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            group.items[i].exampleAr,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.amiri(
                              fontSize: AppTypography.scaled(
                                AppTypography.baselineArabicFontSize,
                                scale,
                              ),
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          Divider(height: 22, color: cardBorder),
          Text(
            '${isMl ? 'ശ്രദ്ധിക്കുക: ' : 'Practice Tip: '}${group.tip.forLang(expLang)}',
            style: TextStyle(
              fontSize: AppTypography.scaled(12.8, scale),
              height: 1.48,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AtlasDiagramZoomDialog extends StatefulWidget {
  final String title;
  final String assetPath;
  final String resetTooltip;
  final String zoomHint;

  const _AtlasDiagramZoomDialog({
    required this.title,
    required this.assetPath,
    required this.resetTooltip,
    required this.zoomHint,
  });

  @override
  State<_AtlasDiagramZoomDialog> createState() =>
      _AtlasDiagramZoomDialogState();
}

class _AtlasDiagramZoomDialogState extends State<_AtlasDiagramZoomDialog>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformCtrl = TransformationController();
  late final AnimationController _animCtrl;
  Animation<Matrix4>? _anim;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_anim != null) {
          _transformCtrl.value = _anim!.value;
        }
      });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _transformCtrl.dispose();
    super.dispose();
  }

  void _animateTo(Matrix4 target) {
    _anim = Matrix4Tween(
      begin: _transformCtrl.value,
      end: target,
    ).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _animCtrl.forward(from: 0);
  }

  void _handleDoubleTap() {
    final currentScale = _transformCtrl.value.getMaxScaleOnAxis();
    if (currentScale > 1.2) {
      _animateTo(Matrix4.identity());
      return;
    }
    final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
    const double zoomScale = 2.8;
    final target = Matrix4.identity()
      ..translateByDouble(
        -pos.dx * (zoomScale - 1),
        -pos.dy * (zoomScale - 1),
        0,
        1,
      )
      ..scaleByDouble(zoomScale, zoomScale, 1, 1);
    _animateTo(target);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black.withValues(alpha: 0.96),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.zoomHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.68),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: widget.resetTooltip,
                    onPressed: () => _animateTo(Matrix4.identity()),
                    icon: const Icon(
                      Icons.restart_alt_rounded,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  return GestureDetector(
                    onDoubleTapDown: (details) => _doubleTapDetails = details,
                    onDoubleTap: _handleDoubleTap,
                    child: InteractiveViewer(
                      transformationController: _transformCtrl,
                      clipBehavior: Clip.none,
                      minScale: 1.0,
                      maxScale: 6.0,
                      boundaryMargin: const EdgeInsets.all(80),
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(
                              widget.assetPath,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
