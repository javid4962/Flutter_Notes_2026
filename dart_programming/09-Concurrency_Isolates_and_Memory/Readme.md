# Module 09: Concurrency, Isolates & Memory Management

## Topics Covered

```txt
Why `async/await` CANNOT fix heavy CPU freezes!
What is an Isolate? (Separate-Kitchen Analogy -> Zero Data Races!)
How Isolates communicate via Message Passing (`SendPort` & `ReceivePort`)
`Isolate.run()` step-by-step (one-shot background CPU work + Output trace)
Long-lived Worker Isolates (`Isolate.spawn` bidirectional request/reply loop)
Zero-copy transfer & Closure Capture pitfalls (`ArgumentError` rules!)
What CAN vs CANNOT cross an Isolate boundary
How Dart's Generational Garbage Collector works (Young Scavenger vs Old Mark-Sweep)
Top 4 Memory Leaks in Dart & how to avoid them
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Why Do We Need Isolates?

## Simple Meaning & Real-Life Analogy

Remember Module 08? `async`/`await` uses **one chef (1 thread)** who starts boiling water (`Future`), chops onions while waiting, and finishes the soup. That works great for **waiting**!

**What happens if that chef has to knead 50 kg of dough continuously (heavy CPU calculation)?** While kneading, the chef cannot answer customers or plate anything—everything freezes!

### Shared Threads vs Dart Isolates
- **Java/C++ Shared Threads**: 2 chefs share **1 kitchen and 1 cutting board** → if both grab the same bowl at once, data corrupts (**race conditions**), forcing complex `lock`/`mutex` traffic rules (**deadlocks**).
- **Dart Isolates**: 2 chefs work in **two completely separate private kitchens**, passing finished plates cleanly through a **delivery window (`SendPort` / `ReceivePort`)**!

```txt
1 Dart Isolate = 1 Private Memory Heap + 1 Independent Event Loop + 1 Private GC
Zero shared mutable objects = ZERO locks & ZERO race conditions!
```

---

# 2. Multi-Isolate Architecture Diagram

```mermaid
flowchart LR
    subgraph Main["Main Isolate (UI / CLI Entry)"]
        MH["Private Heap A"]
        ML["Event Loop A"]
    end
    subgraph Worker["Worker Isolate (Background CPU Thread)"]
        WH["Private Heap B"]
        WL["Event Loop B"]
    end
    Main -->|"1. Send task data via SendPort"| Worker
    Worker -->|"2. Return computed result via ReceivePort / Isolate.exit"| Main
```

---

# 3. `Isolate.run()` — Modern One-Shot Background Work

## Why `Isolate.run()` Is Awesome

Introduced in Dart 2.19+, `Isolate.run(() => ...)` handles spawning the worker, sending the result back via fast **zero-copy memory handover**, and shutting down the worker Isolate automatically!

```dart
import 'dart:async';
import 'dart:isolate';

int countPrimes(int limit) {
  var count = 0;
  for (var n = 2; n <= limit; n++) {
    var prime = true;
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        prime = false;
        break;
      }
    }
    if (prime) count++;
  }
  return count;
}

Future<void> main() async {
  // Runs timer on Main Isolate while heavy loop runs in parallel on Worker Isolate!
  final ticker = Timer.periodic(
    const Duration(milliseconds: 5),
    (t) => print('Main Isolate responsive tick #${t.tick}'),
  );

  try {
    final total = await Isolate.run(() => countPrimes(20000));
    print('Worker Isolate finished! Primes <= 20,000 = $total');
  } finally {
    ticker.cancel();
  }
}
```

### Sample Output
```txt
Main Isolate responsive tick #1
Main Isolate responsive tick #2
Worker Isolate finished! Primes <= 20,000 = 2262
```

The result is 2,262 primes. You may see zero, one or several ticks. [Timer.periodic](https://api.dart.dev/dart-async/Timer/Timer.periodic.html) depends on scheduling and the calculation may finish before the first tick. A tick demonstrates that the main isolate had an opportunity to handle an event. It cannot identify which CPU core ran the worker.

The finally block cancels the timer even when the worker throws. [Isolate.run](https://api.dart.dev/dart-isolate/Isolate/run.html) can transfer its result without copying it. Captured inputs and results still must be sendable. Keep open files and controllers out of the worker closure.

---

# 4. Long-Lived Worker Isolates (`Isolate.spawn` + Ports)

## When Do You Need `Isolate.spawn` Instead of `Isolate.run`?

Spawning a brand-new Isolate takes ~5–15ms. If your app processes 60 audio/sensor frames per second or runs thousands of tiny jobs, keep **one worker Isolate alive** and send messages back and forth cleanly:

```dart
import 'dart:async';
import 'dart:isolate';

Future<void> main() async {
  final handshakePort = ReceivePort();
  await Isolate.spawn(_workerEntry, handshakePort.sendPort);

  // Step 1: Receive the worker's own SendPort so Main can talk to Worker
  final SendPort workerSendPort = await handshakePort.first as SendPort;

  // Helper sending a payload + a temporary reply SendPort
  Future<String> processInWorker(String text) async {
    final replyPort = ReceivePort();
    workerSendPort.send((text, replyPort.sendPort));
    final answer = await replyPort.first as String;
    replyPort.close(); // Important: close temporary port!
    return answer;
  }

  print(await processInWorker('dart isolates'));
  print(await processInWorker('zero locks'));

  // Step 2: Tell worker to shut down cleanly so Dart exits!
  workerSendPort.send(null);
}

void _workerEntry(SendPort mainSendPort) {
  final workerReceive = ReceivePort();
  mainSendPort.send(workerReceive.sendPort); // Send address back to Main

  workerReceive.listen((message) {
    if (message == null) {
      workerReceive.close(); // Closes worker Isolate cleanly
      return;
    }
    final (String payload, SendPort replyTo) = message as (String, SendPort);
    replyTo.send(payload.toUpperCase());
  });
}
```

### Output
```txt
DART ISOLATES
ZERO LOCKS
```

---

# 5. Closure Capture Pitfalls & Sendable Objects

Not everything can walk through the Isolate delivery window!

| Sendable Across Isolates? | Examples |
| --- | --- |
| **YES** | `int`, `double`, `bool`, `String`, `null`, `List`, `Map`, `Set`, `Record`, `Uint8List`, `SendPort`, pure Dart objects containing sendable fields |
| **NO (Throws `ArgumentError`)** | `ReceivePort`, `Socket`, `Completer`, open `File`/`IOSink`, `StreamController`, FFI `Pointer` |

> [!CAUTION]
> **Watch Out for Hidden Closure Captures!**
> Inside `Isolate.run(() => parse(config.rawText))`, if `config` is a huge class holding a `Socket` or `StreamController`, Dart tries to capture **the entire `config` object** and crashes! Extract `final text = config.rawText;` **before** calling `Isolate.run(() => parse(text))`.

---

# 6. Generational Garbage Collection (How Dart Cleans Memory)

## Simple Meaning & Analogy

You never manually call `free(memory)` in Dart. The **Garbage Collector (GC)** finds objects no variable points to anymore and reclaims RAM automatically using two zones:

```mermaid
flowchart LR
    NewObj["New Object Allocated (loop string / temp Record)"] --> Young["New Space (Young Generation)"]
    Young -->|"Scavenger runs frequently (<1ms): short-lived trash swept instantly"| Freed["Reclaimed RAM"]
    Young -->|"Survived multiple sweeps -> Promoted"| Old["Old Space (Tenured Cache / Globals)"]
    Old -->|"Concurrent Mark-Sweep (rare, bigger clean)"| Freed
```

| Space | Stores | How Cleaned | Speed |
| --- | --- | --- | --- |
| **New Space (Young)** | Short-lived variables inside functions | **Scavenger** (copies live objects between 2 halves) | Ultra-fast (<1 ms) |
| **Old Space (Tenured)** | Long-lived caches, singletons, active state | **Concurrent Mark-Sweep / Compactor** | Infrequent |

## 6.1 Top 4 Memory Leaks (Even With a Garbage Collector!)

GC **only** cleans objects nothing references anymore. You leak memory whenever you forget to release references:
1. **Uncanceled `StreamSubscription`**: Holds callbacks and closures alive until the stream ends. Always call `sub.cancel()`.
2. **Unclosed `ReceivePort` or `Timer.periodic`**: Keeps not only memory alive, but keeps the entire CLI process from terminating!
3. **Unbounded `Map` Caches**: A global `cache[url] = bytes;` grows forever unless capped (e.g., LRU eviction).
4. **Closures Holding Giant Buffers**: Passing a callback created inside a method that holds a `50 MB Uint8List` keeps all 50 MB pinned in RAM!

---

# 7. Common Beginner Mistakes

1. **Expecting global `static int counter` to share across Isolates**: Modifying `counter` inside a worker Isolate leaves the Main Isolate's `counter` completely unchanged (two separate Heaps!).
2. **Leaving `ReceivePort` open after receiving one reply**: Hangs CLI apps forever at the end of `main()`! Always call `replyPort.close()`.
3. **Spawning an Isolate for trivial work like adding 100 numbers**: Spawning an Isolate costs a few milliseconds; reserve Isolates for work taking **> 5–15ms** (heavy JSON parsing, crypto, image/ML math).

---

# 8. Practice Tasks

1. **Heavy JSON in Isolate**: Decode a generated 50,000-element JSON string inside `Isolate.run()` cleanly by passing only the `String`.
2. **Worker Calculator Isolate**: Build a persistent worker Isolate receiving Records `('mul', 6, 7)` or `('add', 10, 20)` and shutting down cleanly when passed `'stop'`.

<details>
<summary>View Sample Solution (Task 1 — Heavy JSON Decoding in Isolate.run)</summary>

```dart
import 'dart:convert';
import 'dart:isolate';

Future<int> countItemsInWorker(String rawJsonArray) async {
  // Pass ONLY plain String into the closure — never heavy non-sendable controllers!
  return await Isolate.run(() {
    final decoded = jsonDecode(rawJsonArray) as List<dynamic>;
    return decoded.length;
  });
}

Future<void> main() async {
  final sample = jsonEncode(List.generate(5000, (i) => {'id': i}));
  final total = await countItemsInWorker(sample);
  print('Decoded item count in worker Isolate: $total');
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
Decoded item count in worker Isolate: 5000
```

</details>

---

# 9. Quick Check & Interview Questions

<details>
<summary>1. Why can two Dart Isolates NEVER cause a shared-memory race condition?</summary>

Each Isolate owns an isolated private memory heap and cannot access another Isolate's variables directly. All data exchange travels strictly through message ports (`SendPort`), eliminating mutex locks and concurrent memory corruption.

</details>

<details>
<summary>2. What happens if an Isolate.run() closure references a Socket or ReceivePort from outside?</summary>

Dart attempts to serialize/capture referenced closure variables across the Isolate boundary and immediately throws an `ArgumentError` (`Illegal argument in isolate message`) because sockets and ports are unsendable.

</details>

<details>
<summary>3. Why does creating small immutable objects inside functions rarely hurt Dart GC performance?</summary>

Short-lived allocations stay inside New Space (Young Generation), where Dart's copying Scavenger sweeps dead objects in sub-millisecond pauses, making tiny immutable values (`Record`s, local DTOs) extremely cheap.

</details>

---

# 10. Quick Revision & Final Summary

```txt
Isolate        → private Heap + private Event Loop (0 shared-memory bugs!)
Isolate.run()  → one-shot background CPU calculation returning via zero-copy handover
Spawn + Ports  → keep one worker alive for frequent messages; ALWAYS .close() ReceivePort!
Closure Trap   → extract plain String/int/Uint8List before passing into Isolate.run()
Generational GC→ fast New Space Scavenger + Old Space Mark-Sweep; cancel subs to avoid leaks
```

---

⬅️ [Previous: Module 08 - Asynchronous Programming](../08-Asynchronous_Programming/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 10 - Libraries, Packages & Project Structure](../10-Libraries_Packages_and_Project_Structure/Readme.md) ➡️
