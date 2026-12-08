# Performance, Isolates & Rendering Internals

## Topics Covered

```txt
Frame budget (16.6ms for 60Hz / 8.3ms for 120Hz)
Impeller vs Skia rendering engine
Scoping rebuilds & const constructors
RepaintBoundary & AutomaticKeepAliveClientMixin
List & Image performance (itemExtent, cacheWidth)
Isolates (Isolate.run, compute, long-lived SendPort/ReceivePort)
Custom RenderObject & RenderBox awareness
DevTools CPU, Memory & Raster profiling
Reducing app bundle size
Common mistakes & practice tasks
```

---

# 1. Introduction

Smooth Flutter apps consistently render frames within **16.6 ms** (60 fps) or **8.3 ms** (120 fps ProMotion displays). When the UI thread (Dart) or Raster thread (GPU) takes longer, users feel **jank** (dropped frames).

---

# 2. Impeller Rendering Engine

Modern Flutter uses **Impeller** (enabled by default on iOS and Android API 29+) instead of legacy Skia:
- **Pre-compiles shaders** at engine build time, eliminating first-run shader compilation jank.
- Predictable frame times for complex gradients, blurs, and animations.

---

# 3. Scoping Rebuilds & Avoiding Expensive `build()`

## 3.1 Keep `setState()` Close to the Changing Leaf Widget

Avoid calling `setState()` at the top of a giant `Scaffold` every 100ms (e.g., for a stopwatch); extract a small `StatefulWidget` or use `ValueListenableBuilder`:

```dart
// Good: only the Text widget rebuilds when timerNotifier changes
ValueListenableBuilder<int>(
  valueListenable: timerNotifier,
  builder: (_, seconds, __) => Text('$seconds s'),
)
```

## 3.2 Prefer Stateless Widgets Over Helper Methods

Extracting widgets into `class HeaderWidget extends StatelessWidget` (instead of `Widget _buildHeader()`) gives Flutter its own `Element` boundary and `const` optimization!

## 3.3 Avoid `Opacity` Widget for Animations

Using `Opacity(opacity: controller.value, child: ...)` saves an expensive offscreen layer every frame. Use `FadeTransition` or `AnimatedOpacity` instead.

---

# 4. `RepaintBoundary` & `AutomaticKeepAliveClientMixin`

## 4.1 `RepaintBoundary`

Wraps a fast-animating subtree (like a video player, `CustomPaint` chart, or spinner) so Flutter caches surrounding static widgets as a GPU layer instead of repainting the whole screen:

```dart
RepaintBoundary(
  child: CustomPaint(painter: LiveWaveformPainter(samples)),
)
```

## 4.2 `AutomaticKeepAliveClientMixin`

Keeps a heavy `TabBarView` or `PageView` child alive in memory when switching tabs so it doesn't re-fetch API data on swipe:

```dart
class FeedTab extends StatefulWidget {
  const FeedTab({super.key});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Mandatory!
    return const Center(child: Text('Tab stays alive'));
  }
}
```

---

# 5. Isolates (True Multi-Core Concurrency)

Dart is single-threaded per isolate. To run heavy CPU work (parsing large JSON, CSV, encryption, image filtering) without freezing UI animations, spawn an **Isolate**:

## 5.1 One-Off Background Task (`Isolate.run`)

```dart
import 'dart:convert';
import 'dart:isolate';

Future<List<Map<String, dynamic>>> parseHeavyJson(String raw) {
  return Isolate.run(() {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  });
}
```

## 5.2 Long-Lived Worker Isolate (`ReceivePort` & `SendPort`)

If you perform background work repeatedly (e.g., real-time audio or search indexing), keep one worker isolate alive instead of spawning a new isolate every call:

```dart
import 'dart:isolate';

Future<void> runWorkerDemo() async {
  final receivePort = ReceivePort();
  await Isolate.spawn(_workerEntry, receivePort.sendPort);

  final SendPort workerSendPort = await receivePort.first as SendPort;
  final replyPort = ReceivePort();
  workerSendPort.send(('hash_me', replyPort.sendPort));

  final result = await replyPort.first;
  debugPrint('Worker result: $result');
  replyPort.close();
}

void _workerEntry(SendPort mainSendPort) {
  final workerReceive = ReceivePort();
  mainSendPort.send(workerReceive.sendPort);

  workerReceive.listen((message) {
    final (String input, SendPort replyTo) = message as (String, SendPort);
    replyTo.send(input.toUpperCase());
  });
}
```

---

# 6. Custom `RenderObject` & `RenderBox` Awareness

Most custom UIs use `StatelessWidget` + `CustomPainter`. When you need custom layout + hit testing at engine level (e.g., a custom spreadsheet or rich text editor), extend `LeafRenderObjectWidget` / `SingleChildRenderObjectWidget` and implement `RenderBox` (`performLayout`, `paint`, `hitTestSelf`).

---

# 7. Profiling in **Profile Mode** (Never Profile in Debug Mode!)

Debug mode disables JIT optimizations and adds assertions. Always measure performance in **Profile mode** on a **real device**:

```bash
flutter run --profile
```

In **Flutter DevTools**:
- **Performance tab**: Look for red bars exceeding `16.6ms` on **UI** (Dart code) or **Raster** (expensive clips/shadows/large images).
- **Track Widget Rebuilds**: Spot widgets rebuilding unnecessarily.
- **Memory tab**: Take heap snapshots before/after closing screens to catch undisposed controllers.

---

# 8. Reducing App Bundle Size

```bash
# 1. Split Android APKs by CPU architecture (or upload AppBundle to Play Store)
flutter build apk --split-per-abi

# 2. Analyze exact size breakdown per package/asset
flutter build appbundle --analyze-size

# 3. Tree-shake unused Material Icons (enabled by default in release builds)
```

---

# 9. Common Mistakes & Best Practices

1. **Measuring FPS in Debug mode**: Debug mode is intentionally slow; use `--profile`.
2. **Using `ListView(children: ...)` for 500 items**: Always use `ListView.builder` (and `itemExtent` when heights match).
3. **Loading 4000px images into 60px avatars**: Set `cacheWidth: 120` to cut RAM usage by 90%+.

---

# 10. Practice Tasks

1. Run your app with `flutter run --profile` and inspect frame timings in DevTools.
2. Offload parsing a large JSON array using `Isolate.run()`.
3. Run `flutter build apk --analyze-size` and identify your largest assets/packages.

---

# 11. Quick Revision & Final Summary

```txt
16.6 ms        → frame budget for smooth 60 fps
Impeller       → pre-compiled shaders, zero shader warmup jank
Isolate.run()  → run heavy CPU work off the UI isolate
RepaintBoundary→ isolate fast-changing animations from static UI
--profile      → only valid mode for benchmarking performance
```
