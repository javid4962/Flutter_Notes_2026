# Module 08: Asynchronous Programming (`Future`, `async`/`await`, `Stream`)

## Topics Covered

```txt
Synchronous vs Asynchronous execution
How the Dart Event Loop works (Call Stack, Microtask Queue, Event Queue)
Future<T> states & constructors (Future.value, Future.error, Future.delayed, Future.microtask)
async & await keywords & try/catch async errors
Running Futures in parallel: Future.wait & Dart 3 Record (f1, f2).wait / waitError handling
Completer<T> (converting legacy callbacks into Futures)
Streams: Single-Subscription vs Broadcast Streams
Creating Streams with async*, yield, yield* & StreamController
Listening cleanly (StreamSubscription, pause, resume, cancel) & Stream transformations
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Network requests, file reads, timers, and user input take time. If Dart stopped the thread to wait for a 2-second HTTP response, your UI or CLI server would freeze solid. **Asynchronous programming** lets a single Dart Isolate schedule work, yield control while the OS waits, and resume cleanly when data arrives.

---

# 2. The Dart Event Loop (Microtask vs Event Queue)

Every Dart Isolate runs a single **Event Loop** draining two queues in strict priority order:

```mermaid
flowchart TD
    Start["main() synchronous code completes"] --> MicroCheck{"Microtask Queue empty?"}
    MicroCheck -->|"No (scheduleMicrotask, sync Future.value)"| RunMicro["Run NEXT Microtask"]
    RunMicro --> MicroCheck
    MicroCheck -->|"Yes"| EventCheck{"Event Queue empty?"}
    EventCheck -->|"No (Timers, File I/O, HTTP, Streams)"| RunEvent["Run NEXT Event"]
    RunEvent --> MicroCheck
    EventCheck -->|"Yes"| Exit["Isolate Idle / Exits"]
```

### Key Execution Order Proof

```dart
import 'dart:async';

void main() {
  print('1. Sync start');
  Future(() => print('4. Event Queue (Future)'));
  scheduleMicrotask(() => print('3. Microtask Queue'));
  print('2. Sync end');
}
// Output: 1 -> 2 -> 3 -> 4 (ALL Microtasks run before ANY Event Queue item!)
```

---

# 3. `Future<T>`, `async`, `await`, & Parallel Waiting

A `Future<T>` is a promise for **one asynchronous value (or error)** arriving later.

## 3.1 Sequential vs Parallel (`Future.wait` & Dart 3 Record `.wait`)

```dart
Future<String> fetchUser() async {
  await Future.delayed(const Duration(milliseconds: 200));
  return 'Javid';
}

Future<int> fetchPoints() async {
  await Future.delayed(const Duration(milliseconds: 200));
  return 950;
}

Future<void> main() async {
  // BAD (Sequential): takes 200ms + 200ms = 400ms
  // final u = await fetchUser();
  // final p = await fetchPoints();

  // GOOD (Parallel with Dart 3 Record .wait — fully strongly typed!):
  final (user, points) = await (fetchUser(), fetchPoints()).wait;
  print('$user has $points points'); // Completed in ~200ms!
}
```

## 3.2 Bridging Callbacks with `Completer<T>`

```dart
Future<String> waitForLegacyCallback() {
  final completer = Completer<String>();
  // Suppose a third-party callback notifies you later:
  Future.delayed(const Duration(milliseconds: 50), () {
    if (!completer.isCompleted) {
      completer.complete('Legacy Callback Done');
    }
  });
  return completer.future;
}
```

---

# 4. Streams (`Stream<T>`) Deep Dive

While `Future<T>` delivers **1 value**, a `Stream<T>` delivers **0, 1, or many values over time** (real-time sensor events, chat tokens, file chunks).

## 4.1 Single-Subscription vs Broadcast Streams

| Stream Type | Max Listeners | Buffers Missed Events? | Common Source |
| --- | --- | --- | --- |
| **Single-Subscription** *(default)* | **1** (`listen` twice throws `StateError`) | Yes (until listener attaches) | File read stream, HTTP byte stream, `async*` |
| **Broadcast** (`.asBroadcastStream()` / `.broadcast()`) | **Many** | No (events before listen are dropped) | Mouse clicks, global event bus, state changes |

## 4.2 Generators (`async*`, `yield`, `yield*`)

```dart
Stream<int> countdown(int start) async* {
  for (int i = start; i >= 0; i--) {
    await Future.delayed(const Duration(milliseconds: 50));
    yield i; // Emits next value to subscribers
  }
}

Stream<int> wrappedCountdown() async* {
  yield 99;
  yield* countdown(3); // Delegates directly to another stream!
}
```

## 4.3 `StreamController` & Transformations

```dart
import 'dart:async';

Future<void> main() async {
  final controller = StreamController<String>.broadcast();

  final sub = controller.stream
      .map((s) => s.trim().toUpperCase())
      .where((s) => s.isNotEmpty)
      .listen(
        (msg) => print('Received: $msg'),
        onError: (Object err) => print('Stream error: $err'),
        onDone: () => print('Stream closed cleanly.'),
      );

  controller.add('  hello  ');
  controller.add('   '); // Filtered out by .where()
  controller.add('dart streams');

  await controller.close(); // Triggers onDone
  await sub.cancel();       // Always cancel subscriptions when done!
}
```

---

# 5. Complete Runnable Example & Breakdown

```dart
import 'dart:async';

Future<String> fetchWithRetry(
  Future<String> Function() task, {
  int maxRetries = 3,
}) async {
  for (int attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      return await task();
    } catch (e) {
      if (attempt == maxRetries) rethrow;
      await Future.delayed(Duration(milliseconds: 50 * attempt));
    }
  }
  throw StateError('Unreachable');
}

Future<void> main() async {
  var tries = 0;
  final result = await fetchWithRetry(() async {
    tries++;
    if (tries < 3) throw TimeoutException('Simulated glitch #$tries');
    return 'Loaded on try #$tries';
  });
  print(result);
}
```

---

# 6. Common Beginner Mistakes

1. **Forgetting `await` on an async function**: Calling `saveData();` without `await` launches it fire-and-forget; any exception inside may become an unhandled async error or execute out of order!
2. **Awaiting inside a loop when independent tasks can run in parallel**: Replace `for (final id in ids) await fetch(id);` with `await Future.wait(ids.map(fetch));` (or batched concurrency).
3. **Never closing `StreamController` / `StreamSubscription`**: Leaves active timers and objects pinned in RAM forever.
4. **Calling `.listen()` twice on a non-broadcast `Stream`**: Throws `Bad state: Stream has already been listened to`. Use `StreamController.broadcast()`.

---

# 7. Practice Tasks

1. **Event Loop Predictor**: Write a snippet mixing `print`, `scheduleMicrotask`, `Future()`, and `Future.value()` and predict the exact output order before running it.
2. **Parallel Loader**: Write two async functions (`loadProfile`, `loadSettings`) and load both concurrently using `(f1, f2).wait`.
3. **Live Ticker Filter**: Create an `async*` stream yielding `1..10`, transform it with `.where((n) => n.isEven).map((n) => n * n)`, and consume it with `await for`.

<details>
<summary>View Sample Solution (Task 3 — async* Generator + await for)</summary>

```dart
Stream<int> numberTicker(int max) async* {
  for (int i = 1; i <= max; i++) {
    await Future.delayed(const Duration(milliseconds: 20));
    yield i;
  }
}

Future<void> main() async {
  final squaredEvens = numberTicker(6)
      .where((n) => n.isEven)
      .map((n) => n * n);

  await for (final val in squaredEvens) {
    print('Square: $val'); // 4, 16, 36
  }
}
```

</details>

---

# 8. Quick Check & Interview Questions

<details>
<summary>1. Why does scheduleMicrotask run before Future(() => ...)?</summary>

Dart's Event Loop always drains the entire **Microtask Queue** completely before picking the next single item from the **Event Queue**. Scheduling too many recursive microtasks can actually starve the Event Queue!

</details>

<details>
<summary>2. What is the advantage of (futureA, futureB).wait over Future.wait([futureA, futureB]) in Dart 3?</summary>

`Future.wait([f1, f2])` returns `List<Object>` if the futures have different types (requiring unsafe `as` casts). Dart 3's Record `.wait` extension preserves exact heterogeneous types: `(String, int) = await (fetchName(), fetchAge()).wait`!

</details>

<details>
<summary>3. When do you use async* vs StreamController?</summary>

Use **`async*`** when a function naturally produces values sequentially (counting, polling loops, paginating APIs). Use **`StreamController`** when external events from callbacks, WebSockets, or multiple methods (`controller.add(event)`) push values imperatively.

</details>

---

# 9. Quick Revision & Final Summary

```txt
Event Loop       → executes Sync -> drains Microtask Queue -> pops 1 Event Queue item
async / await    → flattens Future chains cleanly with try/catch
(f1, f2).wait    → parallel execution preserving distinct static return types
async* + yield   → declarative Stream generator
StreamController → imperative stream sink; ALWAYS .close() and .cancel() subscriptions
```

---

⬅️ [Previous: Module 07 - Error & Exception Handling](../07-Error_and_Exception_Handling/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 09 - Concurrency, Isolates & Memory](../09-Concurrency_Isolates_and_Memory/Readme.md) ➡️
