import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/api_config.dart';
import 'web_platform_bridge.dart';

class TtqAudioState {
  final String? activeKey;
  final bool isLoading;
  final int errorTick;
  final String? lastError;

  const TtqAudioState({
    this.activeKey,
    this.isLoading = false,
    this.errorTick = 0,
    this.lastError,
  });

  TtqAudioState copyWith({
    String? activeKey,
    bool clearActiveKey = false,
    bool? isLoading,
    int? errorTick,
    String? lastError,
  }) {
    return TtqAudioState(
      activeKey: clearActiveKey ? null : (activeKey ?? this.activeKey),
      isLoading: isLoading ?? this.isLoading,
      errorTick: errorTick ?? this.errorTick,
      lastError: lastError ?? this.lastError,
    );
  }
}

({int surah, int ayah})? parseTtqSurahAyahRef(String refText) {
  final match = RegExp(r'(\d{1,3})\s*:\s*(\d{1,3})').firstMatch(refText);
  if (match == null) return null;
  final surah = int.tryParse(match.group(1) ?? '');
  final ayah = int.tryParse(match.group(2) ?? '');
  if (surah == null || ayah == null || surah < 1 || surah > 114 || ayah < 1) {
    return null;
  }
  return (surah: surah, ayah: ayah);
}

class TtqAudioController extends StateNotifier<TtqAudioState> {
  static const MethodChannel _ttsChannel = MethodChannel('com.ibadia/arabic_tts');

  static const Map<String, String> _singleLetterSpoken = {
    'أ': 'ألف',
    'ا': 'ألف',
    'ء': 'همزة',
    'ب': 'باء',
    'ت': 'تاء',
    'ث': 'ثاء',
    'ج': 'جيم',
    'ح': 'حاء',
    'خ': 'خاء',
    'د': 'دال',
    'ذ': 'ذال',
    'ر': 'راء',
    'ز': 'زاي',
    'س': 'سين',
    'ش': 'شين',
    'ص': 'صاد',
    'ض': 'ضاد',
    'ط': 'طاء',
    'ظ': 'ظاء',
    'ع': 'عين',
    'غ': 'غين',
    'ف': 'فاء',
    'ق': 'قاف',
    'ك': 'كاف',
    'ل': 'لام',
    'م': 'ميم',
    'ن': 'نون',
    'ه': 'هاء',
    'هـ': 'هاء',
    'و': 'واو',
    'ي': 'ياء',
  };

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;
  int _playEpoch = 0;

  TtqAudioController() : super(const TtqAudioState()) {
    _stateSub = _player.onPlayerStateChanged.listen((playerState) {
      if (!mounted) return;
      if (playerState == PlayerState.playing) {
        state = state.copyWith(isLoading: false);
      }
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      state = state.copyWith(clearActiveKey: true, isLoading: false);
    });
    if (!kIsWeb) {
      _ttsChannel.setMethodCallHandler((call) async {
        if (call.method == 'onTtsState' && mounted) {
          final status = call.arguments as String?;
          if (status == 'error') {
            _emitError('Arabic speech engine is unavailable on this device.');
          } else {
            state = state.copyWith(clearActiveKey: true, isLoading: false);
          }
        }
      });
    }
  }

  String _sanitizeArabicForSpeech(String raw) {
    final trimmed = raw.trim();
    final mapped = _singleLetterSpoken[trimmed];
    if (mapped != null) return mapped;
    return trimmed
        .replaceAll(RegExp(r'[۝﴿﴾٠-٩0-9]'), ' ')
        .replaceAll('·', ' ، ')
        .replaceAll('ـ', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> playAyah({
    required String key,
    required String reciterId,
    required int surah,
    required int ayah,
  }) async {
    if (state.activeKey == key) {
      await stop();
      return;
    }
    await stop();

    final epoch = ++_playEpoch;
    final reciter = ApiConfig.reciterById(reciterId);
    final url = reciter.everyAyahUrl(surah, ayah);

    state = state.copyWith(activeKey: key, isLoading: true);

    try {
      await _player.play(UrlSource(url));
      if (epoch != _playEpoch || !mounted) return;
      state = state.copyWith(isLoading: false);
    } catch (_) {
      if (epoch != _playEpoch || !mounted) return;
      _emitError('Could not stream ayah recitation. Check internet connection.');
    }
  }

  Future<void> playArabicText({
    required String key,
    required String arabicText,
  }) async {
    if (state.activeKey == key) {
      await stop();
      return;
    }
    await stop();

    final cleaned = _sanitizeArabicForSpeech(arabicText);
    if (cleaned.isEmpty) return;

    final epoch = ++_playEpoch;
    state = state.copyWith(activeKey: key, isLoading: false);

    if (kIsWeb) {
      final ok = WebPlatformBridge.instance.speakArabic(
        cleaned,
        onDone: () {
          if (epoch == _playEpoch && mounted) {
            state = state.copyWith(clearActiveKey: true, isLoading: false);
          }
        },
        onError: () {
          if (epoch == _playEpoch && mounted) {
            state = state.copyWith(clearActiveKey: true, isLoading: false);
          }
        },
      );
      if (!ok && epoch == _playEpoch && mounted) {
        _emitError('Arabic speech synthesis is not available in this browser.');
      }
      return;
    }

    try {
      final started = await _ttsChannel.invokeMethod<bool>(
        'speakArabic',
        {'text': cleaned},
      );
      if (epoch != _playEpoch || !mounted) return;
      if (started != true) {
        _emitError('Arabic speech engine is not available on this device.');
      }
    } catch (_) {
      if (epoch == _playEpoch && mounted) {
        _emitError('Arabic speech engine is not available on this device.');
      }
    }
  }

  void _emitError(String message) {
    state = state.copyWith(
      clearActiveKey: true,
      isLoading: false,
      errorTick: state.errorTick + 1,
      lastError: message,
    );
  }

  Future<void> stop() async {
    ++_playEpoch;
    try {
      await _player.stop();
    } catch (_) {}
    if (kIsWeb) {
      WebPlatformBridge.instance.stopArabicSpeech();
    } else {
      try {
        await _ttsChannel.invokeMethod<void>('stop');
      } catch (_) {}
    }
    if (!mounted) return;
    state = state.copyWith(clearActiveKey: true, isLoading: false);
  }

  void stopOnDispose() {
    ++_playEpoch;
    unawaited(_player.stop().catchError((_) {}));
    if (kIsWeb) {
      WebPlatformBridge.instance.stopArabicSpeech();
    } else {
      unawaited(_ttsChannel.invokeMethod<void>('stop').catchError((_) {}));
    }
    Future<void>.microtask(() {
      if (!mounted) return;
      state = state.copyWith(clearActiveKey: true, isLoading: false);
    });
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}

final ttqAudioProvider =
    StateNotifierProvider<TtqAudioController, TtqAudioState>((ref) {
  return TtqAudioController();
});
