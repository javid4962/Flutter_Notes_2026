# Flutter & AI-Powered Mobile Development — Quick Cheatsheet

[Division](dart_programming/01-Dart_Fundamentals/lessons/09-arithmetic-division-and-modulo.md) — `-10 ~/ 3` yields −3, `-10 % 3` yields 2 and `(-10).remainder(3)` yields −1. For an integer capacity require a positive value before computing full pages.

> One-page pocket reference for Modules `00`–`46` and the [12-Module Complete Dart Track](dart_programming/README.md). Return to the [Curriculum Index](README.md).

---

## 1. Dart 3 Essentials

```dart
// Variables & Immutability
final createdAt = DateTime.now();      // assigned once at runtime
const kPadding = 16.0;                 // compile-time canonical constant
String? nickname;                      // nullable
final display = nickname ?? 'Guest';   // null fallback (avoid !)

// Records & Pattern Matching
(double lat, double lng) coords = (12.97, 77.59);
final (lat, lng) = coords;

// Sealed Classes (exhaustive switch)
sealed class LoadState<T> {}
class Loading<T> extends LoadState<T> {}
class Ready<T> extends LoadState<T> { final T data; Ready(this.data); }
class Failed<T> extends LoadState<T> { final String msg; Failed(this.msg); }

// Parallel Async & Background CPU
final results = await Future.wait([fetchUser(), fetchOrders()]);
final parsed = await Isolate.run(() => jsonDecode(hugeJsonString));
```

---

## 2. Layout & Constraints Rule

> **"Constraints go down. Sizes go up. Parent sets position."**

| Symptom / Error | Cause | Fix |
| --- | --- | --- |
| `RenderFlex overflowed by X pixels` | `Row`/`Column` children exceed space | Wrap child in `Expanded`, `Flexible`, or `SingleChildScrollView` |
| `Vertical viewport was given unbounded height` | `ListView` directly inside `Column` | Wrap `ListView` in `Expanded` or give `SizedBox(height: ...)` |
| Child ignores `width`/`height` | Parent passes tight constraints (e.g., direct root) | Wrap child in `Center`, `Align`, or `UnconstrainedBox` |
| Sticky list state bug on delete/reorder | Missing identity key | Pass `key: ValueKey(item.id)` |

---

## 3. Widget Lifecycle & Keys Quick Map

- **StatelessWidget**: Immutable view driven strictly by constructor params + `InheritedWidget`.
- **StatefulWidget**:
  - `initState()` → subscribe streams, create `TextEditingController` / `AnimationController`.
  - `didChangeDependencies()` → read `Theme.of(context)` / `MediaQuery` if needed on init.
  - `build()` → pure UI description (never trigger API calls or `setState` here!).
  - `if (!mounted) return;` → always check after `await` before calling `setState` or `Navigator`.
  - `dispose()` → cancel timers/streams and dispose controllers.

---

## 4. State Management & Navigation Picker

| Need | Recommended Tool | Notes |
| --- | --- | --- |
| Local button toggle / counter | `StatefulWidget` / `ValueNotifier` | Zero dependencies, rebuilds small leaf via `ValueListenableBuilder` |
| Small–medium shared state | `Provider` (`ChangeNotifier`) | Use `context.watch` in `build`, `context.read` in `onPressed` |
| Scalable async caching & DI | `Riverpod` (`@riverpod`) | No `BuildContext` coupling; clean `AsyncValue.when` |
| Strict enterprise event trace | `Bloc / Cubit` | UI in `BlocBuilder`, navigation/SnackBar in `BlocListener` |
| Deep links + Web URLs + Tabs | `go_router` | `StatefulShellRoute.indexedStack` preserves tab scroll state |

---

## 5. Networking, Storage & Security

| Need | Package / Pattern | Critical Rule |
| --- | --- | --- |
| REST APIs & Auth Refresh | `dio` (`QueuedInterceptor`) | Set `connectTimeout`/`receiveTimeout`; cancel search with `CancelToken` |
| Reactive Offline SQLite | `drift` | Read local `Stream` first, sync API in background (`batch` upsert) |
| JWT / API Refresh Tokens | `flutter_secure_storage` | Never store secrets or tokens in `SharedPreferences` |
| Production Security | `--obfuscate --split-debug-info` | Keep OpenAI/Stripe secret keys on backend proxy, NEVER in Dart code |

---

## 6. AI-Powered Mobile Architecture Rules

| Feature | Recommended Stack | Guardrail |
| --- | --- | --- |
| Streaming Chat | SSE Proxy / Firebase AI Logic + `LineSplitter` | Proxy auth + rate limits server-side; include **Stop Generating** |
| JSON Extraction | `responseSchema` + `temperature: 0.0–0.2` | Always validate ranges (`amount > 0`) in Dart after `jsonDecode` |
| Tool / Agent Loops | `FunctionDeclaration` + `AgentStep` sealed state | Cap loop iterations (`steps < 5`); **require BottomSheet approval** for destructive/payment actions |
| Vision & Voice | Compress photos (`1024px`) + `speech_to_text` / `flutter_tts` | Stop TTS before listening so mic doesn't record speaker |
| On-Device ML / Hybrid AI | `google_mlkit` / `tflite_flutter` + Cloud escalation | Always `.close()` detectors; run TFLite inside `Isolate.run()`; extract OCR text locally before Cloud LLM |

---

## 7. Essential Flutter CLI Commands

```bash
flutter doctor -v                          # Check SDK, Android, Xcode, Chrome setup
flutter pub get                            # Install dependencies
flutter analyze                            # Static lint & null-safety check
flutter test --coverage                    # Run unit & widget tests
dart run build_runner build -d             # Generate freezed / json / drift / riverpod files
flutter run --profile                      # Benchmark 60/120 FPS in DevTools (never in Debug!)
flutter build appbundle --release \
  --obfuscate --split-debug-info=build/sym # Production Play Store bundle + crash symbols
```
