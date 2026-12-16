import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_branding.dart';
import 'providers/quran_providers.dart';
import 'providers/tv_annotation_provider.dart';
import 'screens/home_screen.dart';
import 'services/hive_db.dart';
import 'services/web_platform_bridge.dart';
import 'widgets/tv_annotation_overlay.dart';
import 'widgets/tv_mode_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  } catch (_) {}
  await HiveDb.instance.ensureInitialized();
  runApp(const ProviderScope(child: IbadiaApp()));
}

class IbadiaApp extends ConsumerWidget {
  const IbadiaApp({super.key});

  static const List<String> _uiFontFallback = [
    'NotoSansMalayalam',
    'NotoSansArabic',
    'Amiri',
    'sans-serif',
  ];

  ThemeData _buildLightTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppBranding.primaryEmerald,
      brightness: Brightness.light,
      primary: AppBranding.primaryEmerald,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF3F6F4),
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _uiFontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppBranding.headerEmerald,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
    );
  }

  ThemeData _buildSepiaTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppBranding.headerEmerald,
      brightness: Brightness.light,
      primary: AppBranding.headerEmerald,
      surface: const Color(0xFFFBF6E9),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF4ECDA),
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _uiFontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppBranding.headerEmerald,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF10B981),
      brightness: Brightness.dark,
      primary: const Color(0xFF10B981),
      surface: const Color(0xFF141A17),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0A0D0C),
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _uiFontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppBranding.darkEmerald,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (themeModeKey, appLang, tvModeEnabled, tvFontScale) = ref.watch(
      settingsProvider.select(
        (s) => (s.themeMode, s.appLanguage, s.tvModeEnabled, s.tvFontScale),
      ),
    );
    ref.listen<bool>(
      settingsProvider.select((s) => s.tvModeEnabled),
      (prev, next) {
        if (prev != next) {
          applyTvModePlatformState(next);
          if (!next) {
            ref.read(tvAnnotationProvider.notifier).resetAll();
          }
        }
      },
    );
    if (tvModeEnabled) {
      // Ensure persisted TV mode applies on initial startup too
      WidgetsBinding.instance.addPostFrameCallback((_) {
        applyTvModePlatformState(true);
      });
    }

    final bool isDarkTheme = themeModeKey == 'dark';
    final bool isSepiaTheme = themeModeKey == 'sepia';
    final String browserThemeHex = isDarkTheme ? '#064E3B' : '#065F46';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      WebPlatformBridge.instance.dismissWebSplash();
      WebPlatformBridge.instance.syncBrowserTheme(
        browserThemeHex,
        isDark: isDarkTheme,
      );
    });

    final SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: isDarkTheme
          ? const Color(0xFF141A17)
          : (isSepiaTheme ? const Color(0xFFFFFDF7) : Colors.white),
      systemNavigationBarIconBrightness:
          isDarkTheme ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: isDarkTheme
          ? const Color(0xFF23302A)
          : (isSepiaTheme ? const Color(0xFFE7DEC9) : const Color(0xFFE2EBE6)),
    );

    final ThemeData activeLightTheme =
        isSepiaTheme ? _buildSepiaTheme() : _buildLightTheme();
    final ThemeMode materialThemeMode =
        isDarkTheme ? ThemeMode.dark : ThemeMode.light;

    final Locale activeLocale;
    switch (appLang) {
      case 'ml':
        activeLocale = const Locale('ml');
        break;
      case 'ar':
        activeLocale = const Locale('ar');
        break;
      default:
        activeLocale = const Locale('en');
        break;
    }

    return MaterialApp(
      title: AppBranding.appName,
      debugShowCheckedModeBanner: false,
      theme: activeLightTheme,
      darkTheme: _buildDarkTheme(),
      themeMode: materialThemeMode,
      locale: activeLocale,
      supportedLocales: const [
        Locale('en'),
        Locale('ml'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (ctx, child) {
        final mq = MediaQuery.of(ctx);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(tvFontScale.clamp(0.85, 2.2)),
            ),
            child: TvAnnotationOverlay(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: const HomeScreen(),
    );
  }
}
