import 'digital_ink_service_web.dart'
    if (dart.library.io) 'digital_ink_service_native.dart' as impl;
import 'digital_ink_types.dart';

export 'digital_ink_types.dart';

abstract class DigitalInkBridge {
  bool get isRecognitionSupported;

  Future<InkRecognitionOutcome> recognize({
    required WhiteboardLanguage lang,
    required List<InkStrokeData> strokes,
    required double writingWidth,
    required double writingHeight,
  });

  Future<void> dispose();
}

DigitalInkBridge createDigitalInkBridge() =>
    impl.createPlatformDigitalInkBridge();
