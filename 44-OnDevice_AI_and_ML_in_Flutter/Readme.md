# On-Device AI & Edge Machine Learning in Flutter

## Topics Covered

```txt
Why On-Device AI matters (Privacy, Offline, 0ms Latency, $0 API Cost)
Google ML Kit in Flutter:
  - Text Recognition (OCR)
  - Barcode & QR Scanning
  - Face Detection
  - Image Labeling
  - Language Identification & Offline Translation
Custom TensorFlow Lite models (tflite_flutter) inside Isolates
On-Device Small Language Models (Gemma / MediaPipe GenAI)
Managing model downloads & RAM checks
Hybrid AI Routing (On-device first -> Cloud LLM fallback)
Common mistakes & practice tasks
```

---

# 1. Introduction

Cloud LLMs require internet, add network latency, and charge per token. **On-Device AI** runs ML models directly on the user's phone CPU/GPU/NPU:

| Benefit | Impact on Mobile App |
| --- | --- |
| **Offline capability** | Works on airplanes, basements, and poor rural networks |
| **Privacy** | Sensitive photos, medical/ID docs, and voice stay on the phone |
| **Zero marginal cost** | Unlimited scans/predictions without per-token API bills |
| **Real-time speed** | < 30 ms per frame for live camera overlays |

---

# 2. Google ML Kit (`google_mlkit_*`)

Google ML Kit offers turnkey, battery-efficient on-device ML APIs for Android and iOS.

## 2.1 Offline Text Recognition (OCR)

```bash
flutter pub add google_mlkit_text_recognition
```

```dart
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

Future<String> scanDocumentText(String imagePath) async {
  final inputImage = InputImage.fromFilePath(imagePath);
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  try {
    final RecognizedText recognized = await recognizer.processImage(inputImage);
    for (final block in recognized.blocks) {
      debugPrint('Block: ${block.text} @ ${block.boundingBox}');
    }
    return recognized.text;
  } finally {
    await recognizer.close(); // Always release native memory!
  }
}
```

## 2.2 Barcode & QR Scanning (`google_mlkit_barcode_scanning` / `mobile_scanner`)

```dart
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

Future<List<String>> scanBarcodes(String imagePath) async {
  final inputImage = InputImage.fromFilePath(imagePath);
  final scanner = BarcodeScanner(formats: [BarcodeFormat.qrCode, BarcodeFormat.ean13]);

  try {
    final barcodes = await scanner.processImage(inputImage);
    return barcodes.map((b) => b.rawValue ?? '').where((v) => v.isNotEmpty).toList();
  } finally {
    await scanner.close();
  }
}
```

## 2.3 Face Detection (`google_mlkit_face_detection`)

Useful for KYC selfie checks (checking eyes open, smiling, or head angle without uploading raw biometrics to a server first):

```dart
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

Future<bool> hasFrontFacingPerson(String imagePath) async {
  final inputImage = InputImage.fromFilePath(imagePath);
  final detector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true, // smilingProbability, eyeOpenProbability
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  try {
    final faces = await detector.processImage(inputImage);
    if (faces.isEmpty) return false;
    final face = faces.first;
    final leftEyeOpen = (face.leftEyeOpenProbability ?? 0) > 0.6;
    final rightEyeOpen = (face.rightEyeOpenProbability ?? 0) > 0.6;
    return leftEyeOpen && rightEyeOpen;
  } finally {
    await detector.close();
  }
}
```

## 2.4 Image Labeling, Language ID & Offline Translation

- **`google_mlkit_image_labeling`**: Tags objects in photos (`Food`, `Plant`, `Laptop`) completely offline.
- **`google_mlkit_language_id`**: Detects language code (`en`, `hi`, `te`, `ar`) from short text.
- **`google_mlkit_translation`**: Downloads ~30 MB language packs once and translates offline via `OnDeviceTranslator`.

---

# 3. Custom TensorFlow Lite Models (`tflite_flutter`)

When you train your own `.tflite` model (e.g., plant disease classifier, audio wake-word detector, or custom gesture model), bundle it in `assets/models/` and run inference using `tflite_flutter` **inside an Isolate** so UI animations never drop frames:

```yaml
flutter:
  assets:
    - assets/models/plant_classifier.tflite
    - assets/models/labels.txt
```

```dart
import 'dart:isolate';
import 'package:tflite_flutter/tflite_flutter.dart';

Future<List<double>> runClassifierInIsolate(
  List<List<List<List<double>>>> inputTensor, // [1, 224, 224, 3]
  List<int> outputShape,                      // [1, 10]
) async {
  // Load interpreter or pass model bytes into Isolate.run
  final interpreter = await Interpreter.fromAsset('assets/models/plant_classifier.tflite');

  return await Isolate.run(() {
    final output = List.generate(
      outputShape[0],
      (_) => List.filled(outputShape[1], 0.0),
    );
    interpreter.run(inputTensor, output);
    interpreter.close();
    return output[0];
  });
}
```

---

# 4. On-Device Small Language Models (Gemma / MediaPipe GenAI)

Modern flagship phones (8 GB+ RAM, Snapdragon/Apple NPU) can run **quantized 2B–4B Small Language Models (SLMs)** like **Gemma** locally on-device using packages such as `flutter_gemma` or MediaPipe LLM Inference (`mediapipe_genai`).

## 4.1 Key Practical Rules for On-Device LLMs

1. **Never bundle a 1.5 GB `.bin`/`.task` model inside your APK/IPA**: App stores enforce binary size limits (~150–200 MB). Download the model **after install** on Wi-Fi with a progress bar (`Dio.download`) into `getApplicationSupportDirectory()`.
2. **Check device RAM & storage** before downloading/initializing.
3. **Expect simpler reasoning**: 2B on-device models excel at summarizing short notes, rewriting text, and offline chat, while complex multi-tool reasoning belongs on Cloud LLMs.

---

# 5. Hybrid AI Routing Pattern (Best of Both Worlds)

Route simple/offline tasks locally and escalate complex reasoning to the cloud:

```dart
enum AiRoute { onDevice, cloud }

class HybridAiRouter {
  Future<String> extractReceiptSummary(String imagePath, {required bool isOnline}) async {
    // Step 1: Always run instant offline ML Kit OCR locally ($0)
    final rawOcrText = await scanDocumentText(imagePath);

    if (!isOnline) {
      // Offline fallback: return local regex/OCR lines immediately
      return 'Offline OCR Scan:\n$rawOcrText';
    }

    // Step 2: Online -> send compact OCR text (100x cheaper than raw image!) to Cloud LLM
    return await sendCompactTextToCloudLlm(rawOcrText);
  }

  Future<String> sendCompactTextToCloudLlm(String text) async => 'Structured summary';
}
```

Notice how running ML Kit OCR on-device first and sending **only the extracted text** to a Cloud LLM cuts upload size by **99%** and reduces token costs dramatically!

---

# 6. Common Beginner Mistakes

1. **Forgetting `.close()` on ML Kit detectors**: Leaks native C++/Obj-C memory quickly on camera streams.
2. **Running TFLite inference on the main UI thread**: Causes visible UI freezes; offload heavy tensor math to an Isolate.
3. **Bundling 1 GB `.tflite`/Gemma weights in `assets/`**: Exceeds Play Store/App Store binary limits; download weights on demand after install.

---

# 7. Practice Tasks

1. Build an offline business-card/receipt OCR scanner using `google_mlkit_text_recognition`.
2. Build a QR/Barcode scanner that decodes product barcodes offline.
3. Implement the **Hybrid AI Router** that extracts text offline via ML Kit and optionally summarizes it with a Cloud LLM when online.

---

# 8. Quick Revision & Final Summary

```txt
On-Device AI → offline, private, <30ms, $0 API cost
ML Kit       → ready-made OCR, QR, Face, Labeling, Translation (always .close())
tflite       → custom .tflite models (run in Isolate for 60fps UI)
SLM (Gemma)  → download weights post-install on Wi-Fi, check RAM
Hybrid AI    → OCR/filter on-device first -> send compact text to Cloud LLM
```
