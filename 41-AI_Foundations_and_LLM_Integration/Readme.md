# AI Foundations, LLM Integration & Streaming Chat UI in Flutter

## Topics Covered

```txt
What makes a mobile app "AI-powered"
Cloud LLM vs On-Device SLM vs Hybrid AI architecture
Core LLM parameters (Tokens, Context Window, System Prompt, Temperature, Top-P, Max Tokens)
Security rule: never ship AI API keys in APK/IPA/Web
Architecture Option A: Firebase AI Logic (firebase_ai) + App Check
Architecture Option B: Custom Backend Proxy (Cloud Functions / FastAPI / Serverpod)
Non-streaming vs SSE Streaming (Stream<String>)
Cancellable streaming with Dio CancelToken ("Stop Generating")
Production AI Chat UI (Auto-scroll, Markdown, Copy/Retry, Sliding History Window)
AI-assisted Flutter development workflow
Common mistakes & practice tasks
```

---

# 1. Introduction

Traditional mobile apps are **deterministic**: tapping button X always runs function Y and shows screen Z. **AI-powered mobile apps** combine deterministic Flutter UI with **probabilistic intelligence** (LLMs, vision models, speech models, and vector search) to understand natural language, images, voice, and user intent.

```txt
Traditional App : Input (Form / Tap)  ──▶ Fixed Logic   ──▶ Predictable Output
AI-Powered App  : Input (Text/Image/Voice) ──▶ Model + Context ──▶ Dynamic Reasoning + UI
```

---

# 2. Cloud LLM vs On-Device SLM vs Hybrid Architecture

| Approach | Runs Where | Latency | Offline? | Cost | Best Use Case |
| --- | --- | --- | --- | --- | --- |
| **Cloud LLM** (Gemini, GPT, Claude) | Remote GPU servers | 300ms–2s TTFT | No | Per token | Deep reasoning, long docs, coding, RAG |
| **On-Device ML / SLM** (ML Kit, TFLite, Gemma) | User's phone NPU/GPU | < 50ms | **Yes** | \$0 | OCR, barcode, face check, quick classify |
| **Hybrid AI** | Local first, Cloud fallback | Best of both | Partial | Optimized | Smart scanner + cloud summary |

---

# 3. Core LLM Concepts Every Flutter Developer Must Know

## 3.1 Tokens & Context Window

LLMs do not read words—they read **tokens** (~4 English characters or ~0.75 words per token).
- **Input tokens**: System prompt + chat history + user message + attached image/PDF.
- **Output tokens**: Generated reply (you pay per input + output token, and output tokens take the most time).
- **Context Window**: Maximum tokens a model can remember in one request. If conversation history exceeds the limit, older messages must be summarized or trimmed.

## 3.2 Key Generation Parameters

| Parameter | Purpose | Typical Mobile App Value |
| --- | --- | --- |
| `systemInstruction` | Sets persona, rules, tone, and output constraints | Always set clearly |
| `temperature` | Randomness/creativity (`0.0` = factual, `1.0+` = creative) | `0.1–0.3` for JSON/extraction, `0.7` for chat |
| `topP` | Nucleus sampling probability threshold | `0.9–0.95` |
| `maxOutputTokens` | Caps reply length to control cost & latency | `300–1024` for mobile chat |

---

# 4. Security Rule: Never Put AI API Keys in Flutter

> [!CAUTION]
> Never put a Gemini, OpenAI, or Anthropic API key inside `.env` or `--dart-define` in your Flutter app! Anyone can extract strings from an `.apk` or `.ipa` and drain your billing quota in minutes.

Use one of two **safe production architectures**:

```txt
Option A (Serverless Firebase):
  Flutter App (Firebase Auth + App Check) ──▶ Firebase AI Logic (firebase_ai) ──▶ Gemini API

Option B (Backend Proxy):
  Flutter App (JWT Auth) ──▶ Your Backend (Cloud Function / FastAPI / Serverpod) ──▶ Any LLM API
```

---

# 5. Option A: Firebase AI Logic (`firebase_ai`)

Google's official **`firebase_ai`** package lets Flutter apps call Gemini directly while **Firebase App Check** verifies the request came from your genuine signed app binary (no raw API key shipped in Dart).

```bash
flutter pub add firebase_core firebase_ai firebase_app_check
```

## 5.1 Basic & Streaming Call with `firebase_ai`

```dart
import 'package:firebase_ai/firebase_ai.dart';

class GeminiService {
  GeminiService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
      systemInstruction: Content.system(
        'You are a concise, helpful Flutter study assistant. Keep answers under 150 words.',
      ),
      generationConfig: GenerationConfig(
        temperature: 0.4,
        maxOutputTokens: 512,
      ),
    );
  }

  late final GenerativeModel _model;

  // 1. Single-shot non-streaming response
  Future<String> askOnce(String prompt) async {
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text ?? 'No response generated.';
  }

  // 2. Streaming token-by-token response
  Stream<String> askStream(String prompt) async* {
    final stream = _model.generateContentStream([Content.text(prompt)]);
    await for (final chunk in stream) {
      final text = chunk.text;
      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }
}
```

---

# 6. Option B: Backend Proxy + Cancellable SSE Streaming (`Dio`)

When using a custom backend (FastAPI, Node.js, Serverpod, or Cloud Functions), your backend holds the secret API key, enforces per-user rate limits, and streams **Server-Sent Events (SSE)** to Flutter.

## 6.1 Sample Backend SSE Endpoint (Node.js / Express Concept)

```javascript
app.post('/ai/chat/stream', verifyJwtAuth, rateLimiter, async (req, res) => {
  res.setHeader('Content-Type', 'text/event-stream');
  res.setHeader('Cache-Control', 'no-cache');

  // Stream chunks from Gemini/OpenAI SDK and forward each text delta:
  for await (const chunk of llmStream) {
    res.write(`data: ${JSON.stringify({ text: chunk.text })}\n\n`);
  }
  res.write('data: [DONE]\n\n');
  res.end();
});
```

## 6.2 Flutter Streaming Client with `CancelToken` ("Stop Generating")

```dart
import 'dart:convert';
import 'package:dio/dio.dart';

class ChatMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String text;
  final bool isError;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.isError = false,
  });

  ChatMessage copyWith({String? text, bool? isError}) => ChatMessage(
        id: id,
        role: role,
        text: text ?? this.text,
        isError: isError ?? this.isError,
      );

  Map<String, dynamic> toJson() => {'role': role, 'text': text};
}

class AiProxyClient {
  AiProxyClient(this._dio);
  final Dio _dio;

  Stream<String> streamChat({
    required List<ChatMessage> history,
    required CancelToken cancelToken,
  }) async* {
    final response = await _dio.post<ResponseBody>(
      '/ai/chat/stream',
      data: {'messages': history.map((m) => m.toJson()).toList()},
      cancelToken: cancelToken,
      options: Options(responseType: ResponseType.stream),
    );

    final lines = response.data!.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in lines) {
      if (!line.startsWith('data: ')) continue;
      final payload = line.substring(6).trim();
      if (payload == '[DONE]') break;

      final map = jsonDecode(payload) as Map<String, dynamic>;
      final delta = map['text'] as String?;
      if (delta != null && delta.isNotEmpty) {
        yield delta;
      }
    }
  }
}
```

---

# 7. Sliding Window Conversation Memory

Never send 500 old messages on every request—it wastes tokens and slows down responses. Keep a sliding window (e.g., last 10–12 messages) before calling the backend:

```dart
List<ChatMessage> buildContextWindow(List<ChatMessage> allMessages, {int maxTurns = 12}) {
  if (allMessages.length <= maxTurns) return allMessages;
  return allMessages.sublist(allMessages.length - maxTurns);
}
```

---

# 8. Production AI Chat Screen in Flutter

A great mobile AI chat UI handles:
- **Streaming updates** without jarring jumps (auto-scroll to bottom)
- **Rich Markdown rendering** (`flutter_markdown`) for bold headings, lists, and code snippets
- **Stop Generating** button wired to `CancelToken.cancel()`
- **Copy & Retry** actions on assistant messages

```dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key, required this.client});
  final AiProxyClient client;

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<ChatMessage> _messages = [];

  CancelToken? _activeCancelToken;
  bool _isStreaming = false;

  @override
  void dispose() {
    _activeCancelToken?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final prompt = _inputCtrl.text.trim();
    if (prompt.isEmpty || _isStreaming) return;

    _inputCtrl.clear();
    final userMsg = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      role: 'user',
      text: prompt,
    );
    final assistantMsg = ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}_ai',
      role: 'assistant',
      text: '',
    );

    setState(() {
      _messages.addAll([userMsg, assistantMsg]);
      _isStreaming = true;
    });
    _scrollToBottom();

    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    try {
      final window = buildContextWindow(_messages.sublist(0, _messages.length - 1));
      await for (final chunk in widget.client.streamChat(
        history: window,
        cancelToken: cancelToken,
      )) {
        if (!mounted) return;
        setState(() {
          final last = _messages.last;
          _messages[_messages.length - 1] = last.copyWith(text: last.text + chunk);
        });
        _scrollToBottom();
      }
    } on DioException catch (e) {
      if (!CancelToken.isCancel(e) && mounted) {
        setState(() {
          _messages[_messages.length - 1] = _messages.last.copyWith(
            text: 'Could not reach AI service. Tap retry.',
            isError: true,
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isStreaming = false);
      }
      _activeCancelToken = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Study Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg.role == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Card(
                    color: isUser
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (msg.text.isEmpty && _isStreaming)
                            const Text('Thinking...')
                          else
                            MarkdownBody(data: msg.text),
                          if (!isUser && msg.text.isNotEmpty)
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                icon: const Icon(Icons.copy, size: 18),
                                tooltip: 'Copy reply',
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: msg.text));
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Ask anything about Flutter...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _isStreaming
                      ? IconButton.filled(
                          onPressed: () => _activeCancelToken?.cancel('User stopped'),
                          icon: const Icon(Icons.stop),
                          tooltip: 'Stop generating',
                        )
                      : IconButton.filled(
                          onPressed: _sendMessage,
                          icon: const Icon(Icons.send),
                          tooltip: 'Send message',
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

# 8A. SSE Streaming Architecture & Line-by-Line Code Breakdown

```mermaid
sequenceDiagram
    participant UI as AiChatScreen (Flutter)
    participant Proxy as Backend Proxy / Cloud Function
    participant LLM as Gemini / OpenAI API
    UI->>Proxy: POST /ai/chat/stream (Firebase JWT + Prompt)
    Note over Proxy: Verify JWT + Check Rate Limit + Inject API Key
    Proxy->>LLM: Stream GenerateContent (with System Prompt)
    loop Every Generated Token Chunk
        LLM-->>Proxy: token delta
        Proxy-->>UI: SSE event ("data: Hello ")
        UI->>UI: Append chunk & scroll to bottom
    end
    Note over UI: User taps Stop -> CancelToken.cancel() closes SSE stream
```

### Code Explanation (`AiChatScreen`)

| Symbol / Pattern | What It Does |
| --- | --- |
| `ResponseType.stream` | Reads HTTP chunks incrementally as they arrive instead of buffering the full reply |
| `LineSplitter()` | Reassembles split TCP byte frames into clean newline-delimited `data:` lines |
| `CancelToken` | Aborts the HTTP connection immediately when the user taps **Stop Generating** |
| `if (!mounted) return;` | Prevents `setState()` crashes if the user pops the chat screen mid-stream |

---

# 9. AI-Assisted Flutter Development Workflow

When teaching learners how to build apps *with* AI coding assistants:
1. **Treat AI output like junior developer code**: Always run `flutter analyze` and `flutter test`.
2. **Watch for hallucinated APIs**: Verify widget constructors (`Material 3` vs deprecated Material 2 flags) against Flutter docs.
3. **Keep security boundaries strict**: Never paste production `.jks` passwords or API keys into prompts.

---

# 10. Common Beginner Mistakes

1. **Shipping API keys inside Flutter**: Always proxy via Firebase AI Logic + App Check or your own authenticated backend.
2. **Waiting for the full 10-second AI response without streaming**: Users think the app froze; stream tokens via SSE.
3. **Not checking `if (!mounted) return;`** inside `await for (final chunk in stream)`: Crashes if user navigates back mid-stream.
4. **Sending unlimited chat history**: Hits context limits and multiplies token bills—slice with a sliding window.

---

# 11. Practice Tasks

1. Build `AiChatScreen` using a mock `Stream<String>` first (yielding one word every 80ms) and verify "Stop Generating" works mid-stream.
2. Connect `AiProxyClient` to a local FastAPI or Cloud Function `/ai/chat/stream` endpoint.
3. Add a "Regenerate Response" button that removes the last AI bubble and re-sends the last user message.

<details>
<summary>View Sample Solution (Task 1 — Offline Mock Token Stream)</summary>

```dart
Stream<String> mockTokenStream(String prompt) async* {
  final words = 'Here is a streaming response for "$prompt" broken into smooth chunks.'.split(' ');
  for (final word in words) {
    await Future.delayed(const Duration(milliseconds: 80));
    yield '$word ';
  }
}
```

</details>

---

# 11A. Quick Check & Interview Questions

<details>
<summary>1. Why must you NEVER call OpenAI/Gemini REST endpoints with a raw API key directly from Flutter?</summary>

Anyone can decompile an `.apk`/`.ipa` or intercept traffic on a rooted phone to extract the API key and run up thousands of dollars in API usage. Always place keys on your backend proxy or use Firebase App Check + Firebase AI Logic.

</details>

<details>
<summary>2. What is a sliding context window in mobile chat apps?</summary>

LLM pricing and latency scale with total input tokens. Sending only the system instruction plus the last N messages (e.g., last 10 turns or a summary) prevents hitting token limits and controls cost.

</details>

<details>
<summary>3. Why use StreamSubscription / CancelToken in streaming AI UIs?</summary>

It lets users stop rambling generations immediately (saving battery and tokens) and ensures streams cancel cleanly inside `dispose()` when closing the chat screen.

</details>

---

# 12. Quick Revision & Final Summary

```txt
Cloud vs Edge  → Cloud LLM for reasoning; On-Device ML for 0ms offline privacy
Security       → NEVER embed LLM keys in Flutter; use Backend Proxy or Firebase App Check
Streaming      → Dio ResponseType.stream + LineSplitter + CancelToken
Chat UX        → Markdown rendering, auto-scroll, Stop button, sliding history window
```

---

⬅️ [Previous: Module 40](../40-Flavors_CICD_and_Deployment/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 42](../42-Structured_Output_Tools_and_Agents/Readme.md) ➡️
