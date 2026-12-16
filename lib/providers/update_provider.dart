import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/config/app_branding.dart';
import '../services/android_updater_bridge.dart';
import '../services/web_platform_bridge.dart';

class AppUpdateState {
  final String currentVersion;
  final int currentBuildNumber;
  final bool isChecking;
  final bool isDownloading;
  final bool isInstalling;
  final double? downloadProgress;
  final bool updateAvailable;
  final String? latestVersion;
  final int? latestBuildNumber;
  final String? downloadUrl;
  final String? downloadedApkPath;
  final bool needsInstallPermission;
  final String? errorMessage;
  final UpdateCheckOutcome? lastManualOutcome;

  const AppUpdateState({
    this.currentVersion = AppBranding.appVersion,
    this.currentBuildNumber = AppBranding.appBuildNumber,
    this.isChecking = false,
    this.isDownloading = false,
    this.isInstalling = false,
    this.downloadProgress,
    this.updateAvailable = false,
    this.latestVersion,
    this.latestBuildNumber,
    this.downloadUrl,
    this.downloadedApkPath,
    this.needsInstallPermission = false,
    this.errorMessage,
    this.lastManualOutcome,
  });

  bool get isBusy => isChecking || isDownloading || isInstalling;

  AppUpdateState copyWith({
    String? currentVersion,
    int? currentBuildNumber,
    bool? isChecking,
    bool? isDownloading,
    bool? isInstalling,
    double? downloadProgress,
    bool clearDownloadProgress = false,
    bool? updateAvailable,
    String? latestVersion,
    int? latestBuildNumber,
    String? downloadUrl,
    String? downloadedApkPath,
    bool clearDownloadedApkPath = false,
    bool? needsInstallPermission,
    String? errorMessage,
    bool clearError = false,
    UpdateCheckOutcome? lastManualOutcome,
    bool clearLastManualOutcome = false,
  }) {
    return AppUpdateState(
      currentVersion: currentVersion ?? this.currentVersion,
      currentBuildNumber: currentBuildNumber ?? this.currentBuildNumber,
      isChecking: isChecking ?? this.isChecking,
      isDownloading: isDownloading ?? this.isDownloading,
      isInstalling: isInstalling ?? this.isInstalling,
      downloadProgress: clearDownloadProgress
          ? null
          : (downloadProgress ?? this.downloadProgress),
      updateAvailable: updateAvailable ?? this.updateAvailable,
      latestVersion: latestVersion ?? this.latestVersion,
      latestBuildNumber: latestBuildNumber ?? this.latestBuildNumber,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      downloadedApkPath: clearDownloadedApkPath
          ? null
          : (downloadedApkPath ?? this.downloadedApkPath),
      needsInstallPermission:
          needsInstallPermission ?? this.needsInstallPermission,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastManualOutcome: clearLastManualOutcome
          ? null
          : (lastManualOutcome ?? this.lastManualOutcome),
    );
  }
}

enum UpdateCheckOutcome {
  updateAvailable,
  upToDate,
  unavailable,
}

class AppUpdateNotifier extends StateNotifier<AppUpdateState> {
  AppUpdateNotifier() : super(const AppUpdateState()) {
    _hydrateLocalVersion();
  }

  Future<void> _hydrateLocalVersion() async {
    if (!kIsWeb && AndroidUpdaterBridge.instance.isSupported) {
      final info = await AndroidUpdaterBridge.instance.getAppVersionInfo();
      if (info != null) {
        final effectiveBuild = info.versionCode > state.currentBuildNumber
            ? info.versionCode
            : state.currentBuildNumber;
        state = state.copyWith(
          currentVersion:
              info.versionName.isNotEmpty ? info.versionName : null,
          currentBuildNumber: effectiveBuild,
        );
      }
    }
  }

  /// Checks whether a newer build exists on GitHub Releases / Vercel fallback (Android)
  /// or `/app_version.json` (Web/PWA).
  Future<UpdateCheckOutcome> checkForUpdates({bool silent = true}) async {
    if (state.isChecking || state.isDownloading) {
      return state.updateAvailable
          ? UpdateCheckOutcome.updateAvailable
          : UpdateCheckOutcome.upToDate;
    }

    state = state.copyWith(
      isChecking: true,
      clearError: true,
      clearLastManualOutcome: !silent,
    );

    try {
      await _hydrateLocalVersion();

      final List<String> manifestUrls = _resolveManifestUrls();
      if (manifestUrls.isEmpty) {
        state = state.copyWith(
          isChecking: false,
          lastManualOutcome: silent ? null : UpdateCheckOutcome.unavailable,
        );
        return UpdateCheckOutcome.unavailable;
      }

      Map<String, dynamic>? decoded;
      String? lastError;

      for (final manifestUrl in manifestUrls) {
        try {
          final baseUri = Uri.parse(manifestUrl);
          final bustedUri = baseUri.replace(
            queryParameters: {
              ...baseUri.queryParameters,
              't': DateTime.now().millisecondsSinceEpoch.toString(),
            },
          );

          final response = await http
              .get(bustedUri, headers: const {'Accept': 'application/json'})
              .timeout(const Duration(seconds: 12));

          if (response.statusCode != 200) {
            lastError = 'HTTP ${response.statusCode}';
            continue;
          }

          final trimmedBody = response.body.trimLeft();
          if (!trimmedBody.startsWith('{')) {
            lastError = 'invalid_manifest';
            continue;
          }

          final parsed = jsonDecode(trimmedBody);
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
            break;
          }
        } catch (e) {
          lastError = e.toString();
        }
      }

      if (decoded == null) {
        state = state.copyWith(
          isChecking: false,
          errorMessage: silent ? null : (lastError ?? 'unavailable'),
          lastManualOutcome: silent ? null : UpdateCheckOutcome.unavailable,
        );
        return UpdateCheckOutcome.unavailable;
      }

      final remoteVersion =
          (decoded['version'] ?? AppBranding.appVersion).toString();
      final rawBuild = decoded['buildNumber'];
      final int remoteBuild = rawBuild is int
          ? rawBuild
          : int.tryParse(rawBuild?.toString() ?? '') ?? 0;
      final String remoteCommit =
          (decoded['commit'] ?? '').toString().trim();

      final String? remoteApkUrl = decoded['apkUrl']?.toString().trim();
      final resolvedDownloadUrl =
          (remoteApkUrl != null && remoteApkUrl.isNotEmpty)
              ? remoteApkUrl
              : AppBranding.resolvedAndroidApkUrl;

      final bool hasNewerBuild = remoteBuild > state.currentBuildNumber;
      final bool hasNewerWebCommit = kIsWeb &&
          remoteCommit.isNotEmpty &&
          AppBranding.appCommit.isNotEmpty &&
          remoteCommit != AppBranding.appCommit;

      if (hasNewerBuild || hasNewerWebCommit) {
        final bool buildChanged = state.latestBuildNumber != remoteBuild;
        state = state.copyWith(
          isChecking: false,
          updateAvailable: true,
          latestVersion: remoteVersion,
          latestBuildNumber:
              remoteBuild > 0 ? remoteBuild : state.currentBuildNumber,
          downloadUrl: resolvedDownloadUrl,
          clearDownloadedApkPath: buildChanged,
          needsInstallPermission:
              buildChanged ? false : state.needsInstallPermission,
          lastManualOutcome:
              silent ? null : UpdateCheckOutcome.updateAvailable,
        );
        return UpdateCheckOutcome.updateAvailable;
      }

      state = state.copyWith(
        isChecking: false,
        updateAvailable: false,
        latestVersion: remoteVersion,
        latestBuildNumber: remoteBuild,
        lastManualOutcome: silent ? null : UpdateCheckOutcome.upToDate,
      );
      return UpdateCheckOutcome.upToDate;
    } catch (e) {
      state = state.copyWith(
        isChecking: false,
        errorMessage: silent ? null : e.toString(),
        lastManualOutcome: silent ? null : UpdateCheckOutcome.unavailable,
      );
      return UpdateCheckOutcome.unavailable;
    }
  }

  void clearManualOutcome() {
    state = state.copyWith(clearLastManualOutcome: true);
  }

  List<String> _resolveManifestUrls() {
    if (kIsWeb) {
      final origin = WebPlatformBridge.instance.currentWebUrl;
      if (origin.isEmpty) return const [];
      final cleanOrigin = origin.replaceAll(RegExp(r'/+$'), '');
      return ['$cleanOrigin/app_version.json'];
    }
    return AppBranding.androidManifestCandidateUrls;
  }

  /// Executes 1-click update:
  /// - Web/PWA: clears service worker caches and reloads the newest deploy.
  /// - Android APK: downloads `latest/Ibadia.apk` with live progress, then
  ///   launches Android's PackageInstaller (handling unknown-app permission cleanly).
  Future<void> performOneClickUpdate() async {
    if (kIsWeb) {
      state = state.copyWith(isInstalling: true, clearError: true);
      await WebPlatformBridge.instance.applyWebUpdate();
      state = state.copyWith(isInstalling: false);
      return;
    }

    // If APK was already downloaded and user just granted install permission, install right away.
    final cachedPath = state.downloadedApkPath;
    if (cachedPath != null && state.needsInstallPermission) {
      await _installApkFile(cachedPath);
      return;
    }

    final apkCandidates = AppBranding.androidApkCandidateUrls(state.downloadUrl);
    if (apkCandidates.isEmpty) {
      state = state.copyWith(errorMessage: 'missing_apk_url');
      return;
    }

    state = state.copyWith(
      isDownloading: true,
      downloadProgress: 0.0,
      needsInstallPermission: false,
      clearDownloadedApkPath: true,
      clearError: true,
    );

    String? filePath;
    for (final apkUrl in apkCandidates) {
      filePath = await AndroidUpdaterBridge.instance.downloadApk(
        url: apkUrl,
        onProgress: (p) {
          if (mounted) {
            state = state.copyWith(downloadProgress: p);
          }
        },
      );
      if (filePath != null) break;
    }

    if (filePath == null) {
      state = state.copyWith(
        isDownloading: false,
        clearDownloadProgress: true,
        errorMessage: 'download_failed',
      );
      return;
    }

    state = state.copyWith(
      isDownloading: false,
      downloadedApkPath: filePath,
    );

    await _installApkFile(filePath);
  }

  /// Automatically resumes APK installation when the user returns from
  /// Android Settings after granting "Install unknown apps".
  Future<void> resumePendingInstallIfPermitted() async {
    if (kIsWeb ||
        !state.needsInstallPermission ||
        state.isInstalling ||
        state.isDownloading) {
      return;
    }
    final cachedPath = state.downloadedApkPath;
    if (cachedPath == null || cachedPath.isEmpty) return;
    final permitted =
        await AndroidUpdaterBridge.instance.canRequestPackageInstalls();
    if (permitted && mounted) {
      await _installApkFile(cachedPath);
    }
  }

  Future<void> _installApkFile(String filePath) async {
    state = state.copyWith(isInstalling: true, clearError: true);
    final res = await AndroidUpdaterBridge.instance.installApk(filePath);
    if (!mounted) return;

    switch (res) {
      case ApkInstallResult.started:
        state = state.copyWith(
          isInstalling: false,
          needsInstallPermission: false,
        );
      case ApkInstallResult.permissionRequired:
        state = state.copyWith(
          isInstalling: false,
          needsInstallPermission: true,
        );
      case ApkInstallResult.failed:
        state = state.copyWith(
          isInstalling: false,
          errorMessage: 'install_failed',
        );
    }
  }

  Future<void> openApkInBrowserFallback() async {
    final apkUrl = (state.downloadUrl != null && state.downloadUrl!.isNotEmpty)
        ? state.downloadUrl!
        : AppBranding.resolvedAndroidApkUrl;
    if (apkUrl.isEmpty) return;

    if (kIsWeb) {
      WebPlatformBridge.instance.openExternalUrl(apkUrl);
    } else {
      await AndroidUpdaterBridge.instance.openExternalUrl(apkUrl);
    }
  }
}

final updateProvider =
    StateNotifierProvider<AppUpdateNotifier, AppUpdateState>((ref) {
  return AppUpdateNotifier();
});
