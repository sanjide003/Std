import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/app_branding.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_typography.dart';
import '../data/adhkar_data.dart';
import '../models/adhkar_tasbih_model.dart';
import '../providers/islamic_features_providers.dart';
import '../providers/quran_providers.dart';
import '../services/export_service.dart';
import '../widgets/focused_index_scaffold.dart';
import '../widgets/tv_mode_widgets.dart';
import 'settings_screen.dart';

class AdhkarDuasView extends ConsumerStatefulWidget {
  final String kind; // 'dhikr' | 'dua'

  const AdhkarDuasView({super.key, this.kind = 'dhikr'});

  @override
  ConsumerState<AdhkarDuasView> createState() => _AdhkarDuasViewState();
}

class _AdhkarDuasViewState extends ConsumerState<AdhkarDuasView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void didUpdateWidget(covariant AdhkarDuasView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) {
      _query = '';
      _searchCtrl.clear();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static String _categoryLabel(String cat, AppStrings t) {
    switch (cat) {
      case 'all':
        return t.allAdhkarLabel;
      case 'favorites':
        return t.favoritesOnlyLabel;
      case 'morning':
        return t.morningAdhkar;
      case 'evening':
        return t.eveningAdhkar;
      case 'after_salah':
        return t.afterSalahAdhkar;
      case 'inside_salah':
        return t.insideSalahCategory;
      case 'adhan_iqamah':
        return t.adhanIqamahCategory;
      case 'general_daily':
        return t.generalDailyDuasCategory;
      case 'after_five_prayers':
        return t.afterFivePrayersDuaCategory;
      case 'after_adhan':
        return t.afterAdhanDuaCategory;
      case 'after_wudu':
        return t.afterWuduDuaCategory;
      case 'tarawih':
        return t.tarawihDuasCategory;
      case 'sunnah_prayers':
        return t.sunnahPrayerDuasCategory;
      default:
        return t.dailyDuasCategory;
    }
  }

  static IconData _categoryIcon(String key) {
    switch (key) {
      case 'all':
        return Icons.grid_view_rounded;
      case 'favorites':
        return Icons.favorite_rounded;
      case 'morning':
        return Icons.wb_sunny_rounded;
      case 'evening':
        return Icons.nights_stay_rounded;
      case 'after_salah':
        return Icons.mosque_rounded;
      case 'inside_salah':
        return Icons.self_improvement_rounded;
      case 'adhan_iqamah':
        return Icons.record_voice_over_rounded;
      case 'general_daily':
        return Icons.menu_book_rounded;
      case 'after_five_prayers':
        return Icons.mosque_rounded;
      case 'after_adhan':
        return Icons.notifications_active_rounded;
      case 'after_wudu':
        return Icons.water_drop_rounded;
      case 'tarawih':
        return Icons.dark_mode_rounded;
      case 'sunnah_prayers':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.bookmark_rounded;
    }
  }

  static Color _categoryAccent(String key, ColorScheme cs) {
    switch (key) {
      case 'all':
        return cs.primary;
      case 'favorites':
        return const Color(0xFFDC2626);
      case 'morning':
        return const Color(0xFFD97706);
      case 'evening':
        return const Color(0xFF4F46E5);
      case 'after_salah':
      case 'after_five_prayers':
        return const Color(0xFF0B7A43);
      case 'inside_salah':
        return const Color(0xFF0F766E);
      case 'adhan_iqamah':
      case 'after_adhan':
        return const Color(0xFF0284C7);
      case 'after_wudu':
        return const Color(0xFF0891B2);
      case 'tarawih':
        return const Color(0xFF7C3AED);
      case 'sunnah_prayers':
        return const Color(0xFFB45309);
      default:
        return cs.primary;
    }
  }

  void _openCategoryPage(BuildContext context, String categoryKey) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdhkarCategoryListScreen(
          kind: widget.kind,
          categoryKey: categoryKey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adhkarState = ref.watch(adhkarProvider);
    final t = ref.watch(stringsProvider);
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia =
        ref.watch(settingsProvider.select((s) => s.themeMode == 'sepia'));

    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));

    final tvMode = ref.watch(settingsProvider.select((s) => s.tvModeEnabled));
    final Color accentColor = isDark ? AppBranding.accentGold : cs.primary;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: tvMode,
      normalMaxWidth: 880,
      minPad: 14.0,
    );

    final listLang = contentLangFor(appLang);
    final listStrings = AppStrings(listLang);
    final q = _query.trim().toLowerCase();

    final sourceEntries = AdhkarCatalog.entries
        .where((e) => e.kind == widget.kind)
        .toList(growable: false);

    final categoryKeys = widget.kind == 'dhikr'
        ? AdhkarCatalog.dhikrCategoryKeys
        : AdhkarCatalog.duaCategoryKeys;

    final categoryTiles = <({
      String key,
      String label,
      String badgeText,
      IconData icon,
      Color accent,
    })>[];

    final allKeys = <String>['all', ...categoryKeys, 'favorites'];
    for (final key in allKeys) {
      final isComingSoon = widget.kind == 'dua' &&
          AdhkarCatalog.comingSoonDuaCategories.contains(key);
      final int count = switch (key) {
        'all' => sourceEntries.length,
        'favorites' => sourceEntries
            .where((e) => adhkarState.favoriteIds.contains(e.id))
            .length,
        _ => sourceEntries.where((e) => e.category == key).length,
      };
      categoryTiles.add((
        key: key,
        label: _categoryLabel(key, t),
        badgeText: isComingSoon
            ? t.comingSoonLabel
            : t.adhkarItemsCountLabel(count),
        icon: _categoryIcon(key),
        accent: _categoryAccent(key, cs),
      ));
    }

    final searchEntries = q.isEmpty
        ? const <AdhkarEntry>[]
        : <AdhkarEntry>[
            for (final entry in sourceEntries)
              if (entry.titleFor(listLang).toLowerCase().contains(q) ||
                  entry.titleEn.toLowerCase().contains(q) ||
                  entry.titleMl.toLowerCase().contains(q) ||
                  entry.reference.toLowerCase().contains(q) ||
                  _categoryLabel(entry.category, listStrings)
                      .toLowerCase()
                      .contains(q) ||
                  _categoryLabel(entry.category, t).toLowerCase().contains(q) ||
                  entry.arabic.contains(_query.trim()))
                entry,
          ];

    final isCompactPhone = MediaQuery.sizeOf(context).width < 365;
    final textScale = MediaQuery.textScalerOf(context)
        .scale(1.0)
        .clamp(0.85, 2.2);
    final double tileExtent =
        (isCompactPhone ? 108.0 : 114.0) + math.max(0.0, textScale - 1.0) * 44.0;

    return Directionality(
      textDirection: t.textDirection,
      child: Column(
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
              cardBg: cardBg,
              cardBorder: cardBorder,
            ),
          ),
          Expanded(
            child: q.isNotEmpty
                ? (searchEntries.isEmpty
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
                        itemCount: searchEntries.length,
                        itemBuilder: (ctx, pos) {
                          final entry = searchEntries[pos];
                          final isFav =
                              adhkarState.favoriteIds.contains(entry.id);
                          final catLabel =
                              _categoryLabel(entry.category, listStrings);
                          return FeatureIndexTile(
                            indexNumber: pos + 1,
                            title: entry.titleFor(listLang),
                            subtitleMeta: '$catLabel · ${entry.reference}',
                            trailingLabel: isFav ? '★' : null,
                            cardBg: cardBg,
                            cardBorder: cardBorder,
                            accentColor: accentColor,
                            onTap: () {
                              Navigator.of(ctx).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => FocusedDetailPage(
                                    initialIndex: pos,
                                    itemCount: searchEntries.length,
                                    settingsScope: SettingsScope.all,
                                    titleBuilder: (idx, _, hLang) =>
                                        searchEntries[idx].titleFor(hLang),
                                    itemBuilder: (_, idx, __, hLang, expLang) {
                                      final item = searchEntries[idx];
                                      return _AdhkarFocusedDetailBody(
                                        key: ValueKey(item.id),
                                        entry: item,
                                        categoryLabel: _categoryLabel(
                                          item.category,
                                          AppStrings(hLang),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ))
                : ListView(
                    padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 28),
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: isCompactPhone ? 8 : 11,
                          crossAxisSpacing: isCompactPhone ? 8 : 11,
                          mainAxisExtent: tileExtent,
                        ),
                        itemCount: categoryTiles.length,
                        itemBuilder: (ctx, idx) {
                          final tile = categoryTiles[idx];
                          final iconTint = isDark && tile.accent == cs.primary
                              ? AppBranding.accentGold
                              : tile.accent;
                          return Material(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _openCategoryPage(ctx, tile.key),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isCompactPhone ? 5 : 7,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: cardBorder),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.2 : 0.035,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: iconTint.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color:
                                              iconTint.withValues(alpha: 0.22),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        tile.icon,
                                        size: 21,
                                        color: iconTint,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      tile.label,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: isCompactPhone ? 10.6 : 11.4,
                                        fontWeight: FontWeight.w700,
                                        height: 1.15,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tile.badgeText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class AdhkarCategoryListScreen extends ConsumerStatefulWidget {
  final String kind;
  final String categoryKey;

  const AdhkarCategoryListScreen({
    super.key,
    required this.kind,
    required this.categoryKey,
  });

  @override
  ConsumerState<AdhkarCategoryListScreen> createState() =>
      _AdhkarCategoryListScreenState();
}

class _AdhkarCategoryListScreenState
    extends ConsumerState<AdhkarCategoryListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adhkarState = ref.watch(adhkarProvider);
    final t = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = settings.themeMode == 'sepia';

    final Color headerBg =
        isDark ? AppBranding.darkEmerald : AppBranding.headerEmerald;
    final Color canvasBg = isDark
        ? const Color(0xFF0A0D0C)
        : (isSepia ? const Color(0xFFFBF6E9) : const Color(0xFFF3F6F4));
    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));
    final Color accentColor = isDark ? AppBranding.accentGold : cs.primary;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: settings.tvModeEnabled,
      normalMaxWidth: 880,
      minPad: 14.0,
    );

    final listLang = contentLangFor(settings.appLanguage);
    final listStrings = AppStrings(listLang);
    final q = _query.trim().toLowerCase();
    final title = _AdhkarDuasViewState._categoryLabel(widget.categoryKey, t);

    final isComingSoonCategory = widget.kind == 'dua' &&
        AdhkarCatalog.comingSoonDuaCategories.contains(widget.categoryKey);

    final sourceEntries = AdhkarCatalog.entries
        .where((e) => e.kind == widget.kind)
        .toList(growable: false);

    final visibleEntries = isComingSoonCategory
        ? const <AdhkarEntry>[]
        : <AdhkarEntry>[
            for (final entry in sourceEntries)
              if ((widget.categoryKey == 'all' ||
                      (widget.categoryKey == 'favorites' &&
                          adhkarState.favoriteIds.contains(entry.id)) ||
                      entry.category == widget.categoryKey) &&
                  (q.isEmpty ||
                      entry.titleFor(listLang).toLowerCase().contains(q) ||
                      entry.titleEn.toLowerCase().contains(q) ||
                      entry.titleMl.toLowerCase().contains(q) ||
                      entry.reference.toLowerCase().contains(q) ||
                      _AdhkarDuasViewState._categoryLabel(
                        entry.category,
                        listStrings,
                      ).toLowerCase().contains(q) ||
                      entry.arabic.contains(_query.trim())))
                entry,
          ];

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
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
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
              : Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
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
          child: Column(
            children: [
              if (!isComingSoonCategory)
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 6),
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
                    cardBg: cardBg,
                    cardBorder: cardBorder,
                  ),
                ),
              Expanded(
                child: isComingSoonCategory
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: hPad,
                            vertical: 24,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 28,
                            ),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.hourglass_top_rounded,
                                    size: 30,
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    t.comingSoonLabel,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: accentColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  t.comingSoonUpdatingDesc,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : visibleEntries.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.categoryKey == 'favorites' &&
                                            q.isEmpty
                                        ? Icons.favorite_border_rounded
                                        : Icons.search_off_rounded,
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
                            itemCount: visibleEntries.length,
                            itemBuilder: (ctx, pos) {
                              final entry = visibleEntries[pos];
                              final isFav =
                                  adhkarState.favoriteIds.contains(entry.id);
                              final catLabel =
                                  _AdhkarDuasViewState._categoryLabel(
                                entry.category,
                                listStrings,
                              );

                              return FeatureIndexTile(
                                indexNumber: pos + 1,
                                title: entry.titleFor(listLang),
                                subtitleMeta: '$catLabel · ${entry.reference}',
                                trailingLabel: isFav ? '★' : null,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                accentColor: accentColor,
                                onTap: () {
                                  Navigator.of(ctx).push<void>(
                                    MaterialPageRoute(
                                      builder: (_) => FocusedDetailPage(
                                        initialIndex: pos,
                                        itemCount: visibleEntries.length,
                                        settingsScope: SettingsScope.all,
                                        titleBuilder: (idx, _, hLang) =>
                                            visibleEntries[idx].titleFor(hLang),
                                        itemBuilder:
                                            (_, idx, __, hLang, expLang) {
                                          final item = visibleEntries[idx];
                                          return _AdhkarFocusedDetailBody(
                                            key: ValueKey(item.id),
                                            entry: item,
                                            categoryLabel:
                                                _AdhkarDuasViewState
                                                    ._categoryLabel(
                                              item.category,
                                              AppStrings(hLang),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdhkarFocusedDetailBody extends ConsumerStatefulWidget {
  final AdhkarEntry entry;
  final String categoryLabel;

  const _AdhkarFocusedDetailBody({
    super.key,
    required this.entry,
    required this.categoryLabel,
  });

  @override
  ConsumerState<_AdhkarFocusedDetailBody> createState() =>
      _AdhkarFocusedDetailBodyState();
}

class _AdhkarFocusedDetailBodyState
    extends ConsumerState<_AdhkarFocusedDetailBody> {
  bool _showMeaning = false;

  @override
  void didUpdateWidget(covariant _AdhkarFocusedDetailBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.id != widget.entry.id) {
      _showMeaning = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final adhkarState = ref.watch(adhkarProvider);
    final notifier = ref.read(adhkarProvider.notifier);
    final t = ref.watch(stringsProvider);
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final expLang = explanationLangFor(appLang);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia =
        ref.watch(settingsProvider.select((s) => s.themeMode == 'sepia'));

    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));

    final settings = ref.watch(settingsProvider);
    final double scale = AppTypography.unifiedScale(settings);
    final double titlePx = AppTypography.scaled(16.5, scale);
    final double refPx = AppTypography.scaled(12.2, scale);
    final double meaningPx = AppTypography.scaled(15.0, scale);
    final double arabicPx = AppTypography.readingArabicPx(settings);

    final entry = widget.entry;
    final bool isFavorite = adhkarState.favoriteIds.contains(entry.id);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardBorder),
      ),
      child: NoTextScaling(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tier 1: Full-width Title & Unboxed Typographic Metadata
              Text(
                entry.titleFor(contentLangFor(appLang)),
                style: TextStyle(
                  fontSize: titlePx,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${widget.categoryLabel} · ${entry.reference}',
                style: TextStyle(
                  fontSize: refPx,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              // Tier 2: Action Row (Share, Copy, Favorite)
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _AdhkarActionChip(
                    icon: Icons.share_rounded,
                    label: t.share,
                    color: cs.primary,
                    borderColor: cardBorder,
                    onTap: () {
                      final shareBody =
                          '${entry.titleFor(contentLangFor(appLang))}\n\n${entry.arabic}\n\n${entry.translationFor(expLang)}\n(${entry.reference})';
                      ExportService.shareText(
                        shareBody,
                        subject: entry.titleFor(contentLangFor(appLang)),
                      );
                    },
                  ),
                  _AdhkarActionChip(
                    icon: Icons.copy_rounded,
                    label: t.copyLabel,
                    color: cs.onSurfaceVariant,
                    borderColor: cardBorder,
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${entry.arabic}\n\n${entry.translationFor(expLang)}\n(${entry.reference})',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t.copiedNameNotice),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  _AdhkarActionChip(
                    icon: isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    label: t.favoritesOnlyLabel,
                    color: isFavorite ? cs.error : cs.onSurfaceVariant,
                    borderColor: cardBorder,
                    onTap: () => notifier.toggleFavorite(entry.id),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF101915)
                      : (isSepia
                          ? const Color(0xFFF6EFE0)
                          : const Color(0xFFF1F7F4)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    entry.arabic,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.amiri(
                      fontSize: arabicPx,
                      height: 1.9,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 46),
                  alignment: AlignmentDirectional.centerStart,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  side: BorderSide(color: cardBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => setState(() => _showMeaning = !_showMeaning),
                icon: Icon(
                  _showMeaning
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: cs.primary,
                ),
                label: Text(
                  _showMeaning ? t.hideMeaningLabel : t.showMeaningLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _showMeaning
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          entry.translationFor(expLang),
                          style: TextStyle(
                            fontSize: meaningPx,
                            height: 1.65,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DigitalTasbihView extends ConsumerStatefulWidget {
  const DigitalTasbihView({super.key});

  @override
  ConsumerState<DigitalTasbihView> createState() => _DigitalTasbihViewState();
}

class _DigitalTasbihViewState extends ConsumerState<DigitalTasbihView> {
  int _tapPulseCount = 0;

  void _handleTap(TasbihState tasbihState) {
    final hitTarget = ref.read(tasbihProvider.notifier).tap();
    if (mounted) {
      setState(() => _tapPulseCount++);
    }
    if (tasbihState.vibrateOnTap) {
      if (hitTarget) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
  }

  Future<void> _showTargetSheet(
    BuildContext context,
    TasbihState tasbihState,
    AppStrings t,
  ) async {
    const options = [33, 99, 100, 1000, 0];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.targetLabel,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final target in options)
                    ChoiceChip(
                      label: Text(
                        target == 0 ? t.unlimitedLabel : '$target',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      selected: tasbihState.activeTarget == target,
                      onSelected: (_) {
                        ref.read(tasbihProvider.notifier).setTarget(target);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const String _addCustomMenuValue = '__add_custom_dhikr__';
  static final RegExp _arabicScriptRe = RegExp(r'[\u0600-\u06FF]');

  Future<void> _showAddCustomDialog(
    BuildContext context,
    AppStrings t,
  ) async {
    final dhikrCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: '33');

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final currentVal = int.tryParse(countCtrl.text.trim()) ?? 0;
          return AlertDialog(
            title: Text(t.addCustomDhikr),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: dhikrCtrl,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t.customDhikrName,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: countCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: t.customDhikrTargetLabel,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tgt in const [33, 99, 100, 0])
                        ChoiceChip(
                          label: Text(tgt == 0 ? t.unlimitedLabel : '$tgt'),
                          selected: currentVal == tgt,
                          onSelected: (_) {
                            setDialogState(() {
                              countCtrl.text = '$tgt';
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(t.cancelLabel),
              ),
              FilledButton(
                onPressed: () {
                  final text = dhikrCtrl.text.trim();
                  if (text.isEmpty) return;
                  final target = int.tryParse(countCtrl.text.trim()) ?? 33;
                  ref.read(tasbihProvider.notifier).addCustomPreset(
                        title: text,
                        arabic: text,
                        defaultTarget: target < 0 ? 0 : target,
                      );
                  Navigator.pop(ctx);
                },
                child: Text(t.applyLabel),
              ),
            ],
          );
        },
      ),
    );
    Future.delayed(const Duration(milliseconds: 350), () {
      dhikrCtrl.dispose();
      countCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasbih = ref.watch(tasbihProvider);
    final notifier = ref.read(tasbihProvider.notifier);
    final t = ref.watch(stringsProvider);
    final appLang = ref.watch(settingsProvider.select((s) => s.appLanguage));
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSepia = ref.watch(settingsProvider.select((s) => s.themeMode == 'sepia'));

    final Color cardBg = isDark
        ? const Color(0xFF141A17)
        : (isSepia ? const Color(0xFFFFFDF7) : Colors.white);
    final Color cardBorder = isDark
        ? const Color(0xFF23302A)
        : (isSepia ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6));

    final settings = ref.watch(settingsProvider);
    final bool tvMode = settings.tvModeEnabled;
    final double scale = AppTypography.unifiedScale(settings);
    final double dropLabelPx = AppTypography.scaled(14.5, scale);
    final double orbSubTitlePx = AppTypography.scaled(15.5, scale);
    final double orbArabicPx = AppTypography.readingArabicPx(settings);
    final preset = tasbih.activePreset;
    final cycle = tasbih.activeCycleCount;
    final target = tasbih.activeTarget;
    final progress = target > 0 ? (cycle / target).clamp(0.0, 1.0) : 0.0;
    final hPad = responsivePageHorizontalPadding(
      context,
      tvModeEnabled: tvMode,
      normalMaxWidth: 860,
      minPad: 14.0,
    );

    final listLang = contentLangFor(appLang);
    final presetTitle = preset.titleFor(listLang).trim();
    final presetArabic = preset.arabic.trim();
    final bool hasDistinctSubtitle =
        presetTitle.isNotEmpty && presetTitle != presetArabic;
    final bool mainTextIsArabic = _arabicScriptRe.hasMatch(presetArabic);

    return Directionality(
      textDirection: t.textDirection,
      child: LayoutBuilder(
        builder: (context, viewportConstraints) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: tasbih.tapAnywhere ? () => _handleTap(tasbih) : null,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0.0, viewportConstraints.maxHeight - 24),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. TOP SECTION: Dropdown + Controls + Quick Stats (away from thumb tap zone)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: t.selectDhikrLabel,
                                    isDense: true,
                                    filled: true,
                                    fillColor: cardBg,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(color: cardBorder),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(color: cardBorder),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: preset.id,
                                      isExpanded: true,
                                      borderRadius: BorderRadius.circular(14),
                                      icon: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: cs.primary,
                                      ),
                                      items: [
                                        for (final p in tasbih.allPresets)
                                          DropdownMenuItem<String>(
                                            value: p.id,
                                            child: NoTextScaling(
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      p.titleFor(listLang),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: dropLabelPx,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  if (p
                                                          .titleFor(listLang)
                                                          .trim() !=
                                                      p.arabic.trim()) ...[
                                                    const SizedBox(width: 8),
                                                    ConstrainedBox(
                                                      constraints:
                                                          const BoxConstraints(
                                                        maxWidth: 130,
                                                      ),
                                                      child: Text(
                                                        p.arabic,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        textDirection:
                                                            TextDirection.rtl,
                                                        style:
                                                            GoogleFonts.amiri(
                                                          fontSize: AppTypography
                                                              .opticalArabic(
                                                            dropLabelPx,
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: cs.primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                        DropdownMenuItem<String>(
                                          value: _addCustomMenuValue,
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons
                                                    .add_circle_outline_rounded,
                                                size: 19,
                                                color: cs.primary,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  t.addCustomDhikr,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                    color: cs.primary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val == null) return;
                                        if (val == _addCustomMenuValue) {
                                          _showAddCustomDialog(context, t);
                                          return;
                                        }
                                        notifier.selectPreset(val);
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              if (preset.isCustom) ...[
                                const SizedBox(width: 8),
                                IconButton.outlined(
                                  tooltip: t.deleteCustomLabel,
                                  onPressed: () =>
                                      notifier.deleteCustomPreset(preset.id),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: cs.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Controls Card moved to TOP
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              children: [
                                SwitchListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  secondary: Icon(
                                    Icons.touch_app_rounded,
                                    color: cs.primary,
                                  ),
                                  title: Text(
                                    t.tapAnywhereLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    t.tapAnywhereHint,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  value: tasbih.tapAnywhere,
                                  onChanged: (_) =>
                                      notifier.toggleTapAnywhere(),
                                ),
                                const Divider(height: 1),
                                SwitchListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  secondary: Icon(
                                    Icons.vibration_rounded,
                                    color: cs.primary,
                                  ),
                                  title: Text(
                                    t.vibrateOnTapLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  value: tasbih.vibrateOnTap,
                                  onChanged: (_) =>
                                      notifier.toggleVibrateOnTap(),
                                ),
                                const Divider(height: 1),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                          ),
                                          onPressed: () => _showTargetSheet(
                                              context, tasbih, t),
                                          icon: const Icon(
                                            Icons.flag_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            '${t.targetLabel}: ${target == 0 ? t.unlimitedLabel : target}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                          ),
                                          onPressed: notifier.resetCycle,
                                          icon: const Icon(
                                            Icons.refresh_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            t.resetCycleLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Quick metrics row
                          Row(
                            children: [
                              Expanded(
                                child: _TasbihStatTile(
                                  label: t.todayTotalLabel,
                                  value: '${tasbih.todayTotal}',
                                  cs: cs,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _TasbihStatTile(
                                  label: t.lifetimeTotalLabel,
                                  value: '${tasbih.activeLifetimeCount}',
                                  cs: cs,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => _showTargetSheet(
                                      context, tasbih, t),
                                  child: _TasbihStatTile(
                                    label: t.targetLabel,
                                    value: target == 0
                                        ? t.unlimitedLabel
                                        : '$target',
                                    cs: cs,
                                    highlight: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // 2. LOWER-MID SECTION: Raised Thumb-Zone Tap Counter Orb + Expanding Tap Zone Frame
                    _TasbihTapZoneFrame(
                      active: tasbih.tapAnywhere,
                      tapPulseVersion: _tapPulseCount,
                      accentColor: cs.primary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              children: [
                                NoTextScaling(
                                  child: Column(
                                    children: [
                                      Directionality(
                                        textDirection: mainTextIsArabic
                                            ? TextDirection.rtl
                                            : t.textDirection,
                                        child: Text(
                                          presetArabic,
                                          textAlign: TextAlign.center,
                                          style: mainTextIsArabic
                                              ? GoogleFonts.amiri(
                                                  fontSize: orbArabicPx,
                                                  fontWeight: FontWeight.w700,
                                                  height: 1.35,
                                                  color: cs.primary,
                                                )
                                              : TextStyle(
                                                  fontSize: orbSubTitlePx,
                                                  fontWeight: FontWeight.w800,
                                                  height: 1.3,
                                                  color: cs.primary,
                                                ),
                                        ),
                                      ),
                                      if (hasDistinctSubtitle) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          presetTitle,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: orbSubTitlePx,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Interactive Circular Counter Orb (raised into comfortable thumb arc)
                                Builder(
                                  builder: (ctx) {
                                    final double orbOuter = math.min(
                                      210.0,
                                      MediaQuery.sizeOf(ctx).width * 0.56,
                                    );
                                    final double orbRing = orbOuter - 6.0;
                                    final double orbInner = orbOuter - 36.0;
                                    return GestureDetector(
                                      onTap: () => _handleTap(tasbih),
                                      child: SizedBox(
                                        width: orbOuter,
                                        height: orbOuter,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            SizedBox(
                                              width: orbRing,
                                              height: orbRing,
                                              child: CircularProgressIndicator(
                                                value: target > 0 ? progress : 1.0,
                                                strokeWidth: 10,
                                                backgroundColor: cs.outlineVariant
                                                    .withValues(alpha: 0.3),
                                                color: target > 0 && cycle == target
                                                    ? AppBranding.accentGold
                                                    : cs.primary,
                                              ),
                                            ),
                                            Container(
                                              width: orbInner,
                                              height: orbInner,
                                              decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                cs.primary
                                                    .withValues(alpha: 0.14),
                                                cs.primaryContainer
                                                    .withValues(alpha: 0.5),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: cs.primary
                                                  .withValues(alpha: 0.35),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: NoTextScaling(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  '$cycle',
                                                  style: TextStyle(
                                                    fontSize: 52,
                                                    fontWeight: FontWeight.w900,
                                                    color: cs.primary,
                                                    fontFeatures: const [
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  target == 0
                                                      ? t.unlimitedLabel
                                                      : '/ $target',
                                                  style: TextStyle(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  t.tapToCount,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                                  },
                                ),
                              ],
                            ),
                          ),

                          // Open breathing space below the orb so it stays centered in the thumb zone
                          SizedBox(
                            height: (viewportConstraints.maxHeight * 0.11)
                                .clamp(52.0, 96.0),
                          ),
                        ],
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
}

class _TasbihStatTile extends StatelessWidget {
  final String label;
  final String value;
  final ColorScheme cs;
  final bool highlight;

  const _TasbihStatTile({
    required this.label,
    required this.value,
    required this.cs,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? cs.primaryContainer.withValues(alpha: 0.65)
            : cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: highlight ? cs.primary : cs.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TasbihTapZoneFrame extends StatefulWidget {
  final bool active;
  final int tapPulseVersion;
  final Color accentColor;
  final Widget child;

  const _TasbihTapZoneFrame({
    required this.active,
    required this.tapPulseVersion,
    required this.accentColor,
    required this.child,
  });

  @override
  State<_TasbihTapZoneFrame> createState() => _TasbihTapZoneFrameState();
}

class _TasbihTapZoneFrameState extends State<_TasbihTapZoneFrame>
    with TickerProviderStateMixin {
  late final AnimationController _zoneCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _zoneCurve;
  late final Animation<double> _pulseCurve;

  @override
  void initState() {
    super.initState();
    _zoneCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: widget.active ? 1.0 : 0.0,
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _zoneCurve = CurvedAnimation(
      parent: _zoneCtrl,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _pulseCurve = CurvedAnimation(
      parent: _pulseCtrl,
      curve: Curves.easeOut,
    );
  }

  @override
  void didUpdateWidget(covariant _TasbihTapZoneFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (widget.active != oldWidget.active) {
      if (disableAnimations) {
        _zoneCtrl.value = widget.active ? 1.0 : 0.0;
      } else if (widget.active) {
        _zoneCtrl.forward(from: 0.0);
      } else {
        _zoneCtrl.reverse();
      }
    }

    if (widget.tapPulseVersion != oldWidget.tapPulseVersion &&
        widget.active &&
        !disableAnimations) {
      _pulseCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _zoneCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _TasbihTapZonePainter(
        zoneProgress: _zoneCurve,
        pulseProgress: _pulseCurve,
        accentColor: widget.accentColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: widget.child,
      ),
    );
  }
}

class _TasbihTapZonePainter extends CustomPainter {
  final Animation<double> zoneProgress;
  final Animation<double> pulseProgress;
  final Color accentColor;

  _TasbihTapZonePainter({
    required this.zoneProgress,
    required this.pulseProgress,
    required this.accentColor,
  }) : super(repaint: Listenable.merge([zoneProgress, pulseProgress]));

  @override
  void paint(Canvas canvas, Size size) {
    final t = zoneProgress.value.clamp(0.0, 1.0);
    final p = pulseProgress.value.clamp(0.0, 1.0);
    if (t <= 0.001 && p <= 0.001) return;

    final fullRect = (Offset.zero & size).deflate(1.5);
    final fullRRect = RRect.fromRectAndRadius(
      fullRect,
      const Radius.circular(25),
    );

    final orbCenter = Offset(size.width / 2, math.min(size.height * 0.44, 178));
    const startRadius = 86.0;
    final startRRect = RRect.fromRectAndRadius(
      Rect.fromCircle(center: orbCenter, radius: startRadius),
      const Radius.circular(startRadius),
    );

    if (t > 0.001) {
      final currentRRect = RRect.lerp(startRRect, fullRRect, t)!;

      final fillPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = accentColor.withValues(alpha: 0.035 * t);
      canvas.drawRRect(currentRRect, fillPaint);

      final outlinePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = accentColor.withValues(alpha: 0.88 * t);
      canvas.drawRRect(currentRRect, outlinePaint);

      // Faint leading echo wave while expanding outward from circular orb
      if (t > 0.02 && t < 0.98) {
        final echoT = math.min(1.0, t * 1.12);
        final echoRRect = RRect.lerp(startRRect, fullRRect, echoT)!;
        final echoPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = accentColor.withValues(alpha: (1.0 - t) * 0.55);
        canvas.drawRRect(echoRRect, echoPaint);
      }
    }

    if (p > 0.001 && p < 0.999 && t > 0.25) {
      final pulseRRect = fullRRect.inflate(p * 3.0);
      final pulsePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = accentColor.withValues(alpha: (1.0 - p) * 0.48 * t);
      canvas.drawRRect(pulseRRect, pulsePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihTapZonePainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}

class _AdhkarActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  const _AdhkarActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
