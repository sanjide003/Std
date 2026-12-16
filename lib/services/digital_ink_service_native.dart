import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'digital_ink_service.dart';

class _NativeDigitalInkBridge implements DigitalInkBridge {
  static const String _handwritingApiUrl =
      'https://inputtools.google.com/request?ime=handwriting&app=translate';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 7),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 7),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  bool get _isMobileSupported => Platform.isAndroid || Platform.isIOS;

  @override
  bool get isRecognitionSupported => _isMobileSupported;

  @override
  Future<InkRecognitionOutcome> recognize({
    required WhiteboardLanguage lang,
    required List<InkStrokeData> strokes,
    required double writingWidth,
    required double writingHeight,
  }) async {
    if (!_isMobileSupported || strokes.isEmpty) {
      return const InkRecognitionOutcome(candidates: []);
    }
    return _recognizeViaOnlineApi(
      lang: lang,
      strokes: strokes,
      writingWidth: writingWidth,
      writingHeight: writingHeight,
    );
  }

  Future<InkRecognitionOutcome> _recognizeViaOnlineApi({
    required WhiteboardLanguage lang,
    required List<InkStrokeData> strokes,
    required double writingWidth,
    required double writingHeight,
  }) async {
    int? baseTime;
    final inkPayload = <List<List<int>>>[];
    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      baseTime ??= s.points.first.t;
      final xs = <int>[];
      final ys = <int>[];
      final ts = <int>[];
      for (final p in s.points) {
        xs.add(p.x.round());
        ys.add(p.y.round());
        ts.add(math.max(0, p.t - baseTime));
      }
      inkPayload.add([xs, ys, ts]);
    }

    if (inkPayload.isEmpty) {
      return const InkRecognitionOutcome(candidates: []);
    }

    try {
      final response = await _dio.post<dynamic>(
        _handwritingApiUrl,
        data: <String, dynamic>{
          'options': 'enable_pre_space',
          'requests': [
            <String, dynamic>{
              'writing_guide': <String, int>{
                'writing_area_width':
                    (writingWidth > 10 ? writingWidth : 800.0).round(),
                'writing_area_height':
                    (writingHeight > 10 ? writingHeight : 600.0).round(),
              },
              'ink': inkPayload,
              'language': lang.bcp47Tag,
            },
          ],
        },
      );

      final candidates = _parseInputToolsResponse(response.data);
      return InkRecognitionOutcome(
        candidates: candidates,
        source: candidates.isNotEmpty
            ? InkRecognitionSource.cloudHandwritingApi
            : InkRecognitionSource.none,
      );
    } on DioException catch (e) {
      return InkRecognitionOutcome(
        candidates: const [],
        errorMessage: e.message ?? 'Network error during recognition',
      );
    } catch (e) {
      return InkRecognitionOutcome(
        candidates: const [],
        errorMessage: e.toString(),
      );
    }
  }

  List<String> _parseInputToolsResponse(dynamic data) {
    if (data is! List || data.length < 2) return const [];
    if (data[0]?.toString() != 'SUCCESS') return const [];
    final entries = data[1];
    if (entries is! List || entries.isEmpty) return const [];

    final unique = <String>[];
    final seen = <String>{};

    void addCandidate(dynamic value) {
      if (value == null) return;
      final trimmed = value.toString().trim();
      if (trimmed.isEmpty) return;
      if (seen.add(trimmed) && unique.length < 6) {
        unique.add(trimmed);
      }
    }

    final first = entries.first;
    if (first is List && first.length >= 2 && first[1] is List) {
      for (final item in first[1] as List) {
        addCandidate(item);
      }
    } else if (first is Map && first['result'] is List) {
      for (final group in first['result'] as List) {
        if (group is List) {
          for (final item in group) {
            addCandidate(item);
          }
        } else {
          addCandidate(group);
        }
      }
    }
    return unique;
  }

  @override
  Future<void> dispose() async {
    _dio.close(force: false);
  }
}

DigitalInkBridge createPlatformDigitalInkBridge() => _NativeDigitalInkBridge();
