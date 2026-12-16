import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;

class AppBranding {
  static const String appName = 'Ibadia';
  static const String appNameEn = 'Ibadia';
  static const String appNameMl = 'ഇബാദിയ';
  static const String appNameAr = 'عبادية';
  static const String appTagline = 'Quran, Prayer & Daily Adhkar';
  static const String appVersion = '5.0.0';

  static const Color primaryEmerald = Color(0xFF047857);
  static const Color darkEmerald = Color(0xFF064E3B);
  static const Color headerEmerald = Color(0xFF065F46);
  static const Color accentGold = Color(0xFFD97706);

  static const int appBuildNumber = int.fromEnvironment(
    'APP_BUILD_NUMBER',
    defaultValue: 5,
  );

  static const String appCommit = String.fromEnvironment(
    'APP_COMMIT',
    defaultValue: '',
  );

  static const String logoAsset = 'assets/branding/app_logo.png';
  static const String logoForegroundAsset = 'assets/branding/app_logo_foreground.png';

  static const String webAppUrl = String.fromEnvironment(
    'WEB_APP_URL',
    defaultValue: 'https://ibadia.vercel.app',
  );

  static const String defaultAndroidApkUrl =
      'https://github.com/sanjide003/Std/releases/download/latest/Ibadia.apk';

  static const String defaultUpdateManifestUrl =
      'https://github.com/sanjide003/Std/releases/download/latest/version.json';

  static const String androidApkUrl = String.fromEnvironment(
    'ANDROID_APK_URL',
    defaultValue: defaultAndroidApkUrl,
  );

  static const String updateManifestUrl = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
    defaultValue: defaultUpdateManifestUrl,
  );

  static String get _normalizedWebBaseUrl {
    final trimmed = webAppUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return trimmed.isNotEmpty ? trimmed : 'https://ibadia.vercel.app';
  }

  static String get resolvedAndroidApkUrl {
    final explicit = androidApkUrl.trim();
    return explicit.isNotEmpty ? explicit : defaultAndroidApkUrl;
  }

  static String get resolvedAndroidUpdateManifestUrl {
    final explicit = updateManifestUrl.trim();
    if (explicit.isNotEmpty) return explicit;
    final apk = resolvedAndroidApkUrl;
    final idx = apk.lastIndexOf('/');
    if (idx > 0) return '${apk.substring(0, idx)}/version.json';
    return defaultUpdateManifestUrl;
  }

  static List<String> get androidManifestCandidateUrls {
    final webBase = _normalizedWebBaseUrl;
    final candidates = <String>[
      resolvedAndroidUpdateManifestUrl,
      '$webBase/downloads/version.json',
      '$webBase/version.json',
      defaultUpdateManifestUrl,
    ];
    final unique = <String>[];
    for (final url in candidates) {
      final trimmed = url.trim();
      if (trimmed.isNotEmpty && !unique.contains(trimmed)) {
        unique.add(trimmed);
      }
    }
    return unique;
  }

  static List<String> androidApkCandidateUrls([String? manifestApkUrl]) {
    final webBase = _normalizedWebBaseUrl;
    final candidates = <String>[
      if (manifestApkUrl != null) manifestApkUrl,
      resolvedAndroidApkUrl,
      '$webBase/downloads/Ibadia.apk',
      defaultAndroidApkUrl,
    ];
    final unique = <String>[];
    for (final url in candidates) {
      final trimmed = url.trim();
      if (trimmed.isNotEmpty && !unique.contains(trimmed)) {
        unique.add(trimmed);
      }
    }
    return unique;
  }

  static bool get isAndroidNative => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static String localizedName(String appLang) {
    switch (appLang) {
      case 'ml':
        return appNameMl;
      case 'ar':
        return appNameAr;
      default:
        return appNameEn;
    }
  }
}
