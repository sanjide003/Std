import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

@JS('__ibadiaPwa')
external _IbadiaPwaJs? get _ibadiaPwa;

@JS()
@staticInterop
class _IbadiaPwaJs {}

extension _IbadiaPwaJsExt on _IbadiaPwaJs {
  external bool isIOS();
  external bool isStandalone();
  external bool canInstall();
  external bool isOnline();
  external String currentUrl();
  external JSPromise<JSString> promptInstall();
  external bool openExternal(String url);
  external JSPromise<JSBoolean> applyWebUpdate();
  external JSPromise<JSBoolean> setTvMode(bool enabled);
  external void syncThemeColor(String hexColor, bool isDark);
  external void dismissSplash();
}

@JS('speechSynthesis')
external _SpeechSynthesisJs? get _speechSynthesis;

@JS()
@staticInterop
class _SpeechSynthesisJs {}

extension _SpeechSynthesisJsExt on _SpeechSynthesisJs {
  external void cancel();
  external void speak(_SpeechSynthesisUtteranceJs utterance);
  external JSArray<_SpeechSynthesisVoiceJs> getVoices();
}

@JS()
@staticInterop
class _SpeechSynthesisVoiceJs {}

extension _SpeechSynthesisVoiceJsExt on _SpeechSynthesisVoiceJs {
  external String get lang;
}

@JS('SpeechSynthesisUtterance')
extension type _SpeechSynthesisUtteranceJs._(JSObject _) implements JSObject {
  external factory _SpeechSynthesisUtteranceJs(String text);
  external set lang(String value);
  external set rate(num value);
  external set voice(_SpeechSynthesisVoiceJs? value);
  external set onend(JSFunction? handler);
  external set onerror(JSFunction? handler);
}

class WebPlatformBridge {
  WebPlatformBridge._() {
    _syncState();
    web.window.addEventListener(
      'ibadia-pwa-changed',
      ((web.Event _) => _syncState()).toJS,
    );
    web.window.addEventListener(
      'online',
      ((web.Event _) => _syncState()).toJS,
    );
    web.window.addEventListener(
      'offline',
      ((web.Event _) => _syncState()).toJS,
    );
  }

  static final WebPlatformBridge instance = WebPlatformBridge._();

  final ValueNotifier<bool> canInstallNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isStandaloneNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isOnlineNotifier = ValueNotifier<bool>(true);

  void _syncState() {
    final pwa = _ibadiaPwa;
    if (pwa == null) {
      isOnlineNotifier.value = web.window.navigator.onLine;
      return;
    }
    try {
      canInstallNotifier.value = pwa.canInstall();
      isStandaloneNotifier.value = pwa.isStandalone();
      isOnlineNotifier.value = pwa.isOnline();
    } catch (_) {}
  }

  bool get isIosWeb {
    try {
      return _ibadiaPwa?.isIOS() ?? false;
    } catch (_) {
      return false;
    }
  }

  String get currentWebUrl {
    try {
      final raw = _ibadiaPwa?.currentUrl() ?? web.window.location.origin;
      final uri = Uri.tryParse(raw);
      if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
        return uri.origin;
      }
      return web.window.location.origin;
    } catch (_) {
      return '';
    }
  }

  Future<void> promptPwaInstall() async {
    final pwa = _ibadiaPwa;
    if (pwa == null) return;
    try {
      await pwa.promptInstall().toDart;
    } catch (_) {}
    _syncState();
  }

  bool openExternalUrl(String url) {
    final pwa = _ibadiaPwa;
    if (pwa != null) {
      try {
        return pwa.openExternal(url);
      } catch (_) {}
    }
    try {
      web.window.open(url, '_blank');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> applyWebUpdate() async {
    final pwa = _ibadiaPwa;
    if (pwa != null) {
      try {
        await pwa.applyWebUpdate().toDart;
        return;
      } catch (_) {}
    }
    web.window.location.reload();
  }

  Future<void> setTvModeBrowser(bool enabled) async {
    final pwa = _ibadiaPwa;
    if (pwa == null) return;
    try {
      await pwa.setTvMode(enabled).toDart;
    } catch (_) {}
  }

  void syncBrowserTheme(String hexColor, {bool isDark = false}) {
    try {
      _ibadiaPwa?.syncThemeColor(hexColor, isDark);
    } catch (_) {}
  }

  void dismissWebSplash() {
    try {
      _ibadiaPwa?.dismissSplash();
    } catch (_) {}
  }

  bool speakArabic(
    String text, {
    VoidCallback? onDone,
    VoidCallback? onError,
  }) {
    final synth = _speechSynthesis;
    if (synth == null) return false;
    try {
      synth.cancel();
      final utterance = _SpeechSynthesisUtteranceJs(text);
      utterance.lang = 'ar-SA';
      utterance.rate = 0.85;
      try {
        final voices = synth.getVoices().toDart;
        _SpeechSynthesisVoiceJs? preferred;
        for (final v in voices) {
          final l = v.lang.toLowerCase();
          if (l.startsWith('ar-sa')) {
            preferred = v;
            break;
          }
          if (preferred == null && l.startsWith('ar')) {
            preferred = v;
          }
        }
        if (preferred != null) {
          utterance.voice = preferred;
        }
      } catch (_) {}
      utterance.onend = ((JSAny? _) {
        onDone?.call();
      }).toJS;
      utterance.onerror = ((JSAny? _) {
        onError?.call();
      }).toJS;
      synth.speak(utterance);
      return true;
    } catch (_) {
      return false;
    }
  }

  void stopArabicSpeech() {
    try {
      _speechSynthesis?.cancel();
    } catch (_) {}
  }
}
