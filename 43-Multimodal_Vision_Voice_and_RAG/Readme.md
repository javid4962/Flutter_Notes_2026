# Multimodal AI (Vision, Documents, Voice) & RAG in Flutter

## Topics Covered

```txt
Multimodal Vision AI (Image + Text prompts)
Image compression before AI upload (flutter_image_compress)
Receipt / Food / Document Scanner with Structured Output
PDF & Document Q&A (file_picker + pre-signed upload)
Voice-Powered AI (speech_to_text + flutter_tts)
Live Voice Assistant state loop
RAG (Retrieval-Augmented Generation) architecture for mobile
Embeddings, Vector Databases (pgvector / Firestore Vector) & Citations UI
Common mistakes & practice tasks
```

---

# 1. Introduction

Modern AI models are **multimodal**—they understand **images, audio, PDFs, and text** together. Combined with **RAG (Retrieval-Augmented Generation)**, your Flutter app can answer questions grounded in a user's own notes, PDFs, or company knowledge base with clickable source citations.

---

# 2. Multimodal Vision AI (Image + Prompt)

## 2.1 Compress Images Before Sending!

A raw 12MP phone photo is 4–8 MB and wastes bandwidth, latency, and image tokens. Resize/compress to ~1024px JPEG (~150 KB) with `flutter_image_compress` before sending to an AI API:

```dart
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';

Future<Uint8List> compressForVisionAi(String filePath) async {
  final result = await FlutterImageCompress.compressWithFile(
    filePath,
    minWidth: 1024,
    minHeight: 1024,
    quality: 80,
  );
  if (result == null) throw Exception('Image compression failed');
  return result;
}
```

## 2.2 Sending Image + Text to Gemini (`InlineDataPart`)

Example: **Receipt & Expense Vision Scanner** combining `image_picker` + Vision + Structured JSON:

```dart
import 'dart:typed_data';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:image_picker/image_picker.dart';

Future<String> analyzeReceiptImage() async {
  final picker = ImagePicker();
  final XFile? photo = await picker.pickImage(source: ImageSource.camera);
  if (photo == null) return 'Cancelled';

  final Uint8List imageBytes = await compressForVisionAi(photo.path);

  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash',
    generationConfig: GenerationConfig(
      temperature: 0.1,
      responseMimeType: 'application/json',
    ),
  );

  final prompt = Content.multi([
    TextPart(
      'Extract merchant, date, totalAmount, and lineItems from this receipt image as JSON.',
    ),
    InlineDataPart('image/jpeg', imageBytes),
  ]);

  final response = await model.generateContent([prompt]);
  return response.text ?? '{}';
}
```

---

# 3. Document & PDF Understanding

For multi-page PDFs (`file_picker` with `allowedExtensions: ['pdf']`):
1. **Small PDFs**: Upload to your backend (or Firebase Storage) via pre-signed URL.
2. **Large PDFs (50+ pages)**: Never send raw bytes repeatedly on every chat question—index the PDF once in your backend **RAG pipeline** and query only relevant chunks!

---

# 4. Voice-Powered Mobile AI (`speech_to_text` + `flutter_tts`)

Voice turns a mobile app into a hands-free assistant (ideal for driving, cooking, accessibility, or language-learning apps).

```bash
flutter pub add speech_to_text flutter_tts
```

## 4.1 Voice Assistant Loop

```txt
Tap Mic ──▶ SpeechToText listens ──▶ Recognized Text ──▶ Stream LLM Reply ──▶ FlutterTts speaks reply
```

```dart
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceAiController {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  Future<bool> init() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    return await _stt.initialize();
  }

  Future<void> startListening({
    required void Function(String partialOrFinal, bool isFinal) onText,
  }) async {
    await _tts.stop(); // Stop AI speaking when user interrupts
    await _stt.listen(
      onResult: (result) => onText(result.recognizedWords, result.finalResult),
      listenOptions: SpeechListenOptions(listenMode: ListenMode.confirmation),
    );
  }

  Future<void> stopListening() => _stt.stop();
  Future<void> speak(String text) => _tts.speak(text);

  void dispose() {
    _stt.cancel();
    _tts.stop();
  }
}
```

Remember to declare `RECORD_AUDIO` in `AndroidManifest.xml` and `NSMicrophoneUsageDescription` + `NSSpeechRecognitionUsageDescription` in `ios/Runner/Info.plist`.

---

# 5. RAG (Retrieval-Augmented Generation) for Mobile Apps

## 5.1 Why RAG Instead of Fine-Tuning?

| Need | Fine-Tuning | RAG |
| --- | --- | --- |
| Up-to-date docs / prices / user notes | Stale immediately | **Instant** (update DB anytime) |
| Source citations ("Page 4 of Policy.pdf") | Cannot cite reliably | **Built-in citations** |
| Per-user private data isolation | Unsafe to mix in weights | Enforced via SQL/RLS (`user_id`) |

## 5.2 End-to-End RAG Pipeline

```txt
INGESTION (Backend):
  PDF / Notes ──▶ Split into 500-token chunks ──▶ Generate Embeddings ──▶ Store in Vector DB (pgvector)

QUERY (User asks question):
  Question ──▶ Embed Question ──▶ Vector Similarity Search (Top 5 chunks) ──▶ Prompt + Chunks ──▶ LLM Answer + Sources
```

## 5.3 Example Supabase `pgvector` SQL Search Function

```sql
CREATE OR REPLACE FUNCTION match_documents (
  query_embedding vector(768),
  match_count int DEFAULT 5
)
RETURNS TABLE (id bigint, content text, source_title text, similarity float)
LANGUAGE sql STABLE AS $$
  SELECT id, content, source_title,
         1 - (embedding <=> query_embedding) AS similarity
  FROM document_chunks
  WHERE auth.uid() = user_id
  ORDER BY embedding <=> query_embedding
  LIMIT match_count;
$$;
```

## 5.4 Rendering Verifiable Citations in Flutter UI

Return `{ "answer": "...", "sources": [{"title": "Lecture_04.pdf", "page": 3}] }` from your RAG endpoint and show clickable source chips below the AI message:

```dart
Wrap(
  spacing: 8,
  children: sources.map((source) {
    return ActionChip(
      avatar: const Icon(Icons.description, size: 16),
      label: Text('${source.title} (p.${source.page})'),
      onPressed: () => openDocumentPage(source.title, source.page),
    );
  }).toList(),
)
```

---

# 6. Common Beginner Mistakes

1. **Uploading uncompressed 5MB camera photos**: Slows AI responses by 5–10 seconds; always compress to ~1024px JPEG first.
2. **Letting `FlutterTts` and `SpeechToText` run simultaneously**: AI hears its own voice! Always call `_tts.stop()` before `_stt.listen()`.
3. **Skipping `user_id` filtering in RAG vector search**: Leaks other users' private documents into answers.

---

# 7. Practice Tasks

1. Build a **Meal / Receipt Scanner** using `image_picker` + `flutter_image_compress` + Vision JSON extraction.
2. Build a **Voice Assistant Button** that transcribes speech with `speech_to_text` and reads the AI reply aloud with `flutter_tts`.
3. Design a RAG response card that displays both Markdown answer text and clickable source citation chips.

---

# 8. Quick Revision & Final Summary

```txt
Vision AI   → compress image (1024px) before sending InlineDataPart
Voice AI    → speech_to_text -> LLM -> flutter_tts (stop TTS before listening)
RAG         → Chunk -> Embed -> Vector Search (pgvector/Firestore) -> Grounded Answer
Citations   → Return source metadata so users can verify AI answers
```
