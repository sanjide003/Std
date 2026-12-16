import 'digital_ink_service.dart';

class _WebDigitalInkBridge implements DigitalInkBridge {
  @override
  bool get isRecognitionSupported => false;

  @override
  Future<InkRecognitionOutcome> recognize({
    required WhiteboardLanguage lang,
    required List<InkStrokeData> strokes,
    required double writingWidth,
    required double writingHeight,
  }) async {
    return const InkRecognitionOutcome(candidates: []);
  }

  @override
  Future<void> dispose() async {}
}

DigitalInkBridge createPlatformDigitalInkBridge() => _WebDigitalInkBridge();
