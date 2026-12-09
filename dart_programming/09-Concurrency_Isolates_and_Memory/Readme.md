# Module 09: Concurrency, Isolates & Memory Management

## Topics Covered

```txt
Why Dart uses Isolates instead of shared-memory Threads
Shared-nothing architecture (own Heap + own Event Loop -> zero data races!)
Isolate.run() for one-shot background CPU computation
Long-lived Worker Isolates (Isolate.spawn, ReceivePort, SendPort, Isolate.exit)
Sendable vs Unsendable objects across Isolates & closure capture pitfalls
Garbage Collection (Young Space Scavenger vs Old Space Mark-Sweep)
Memory leaks in Dart & how to prevent them
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

`Future` and `async`/`await` handle **waiting** (network I/O, timers) cleanly on a single thread—but what if you run heavy CPU math like parsing a 50 MB JSON string, resizing photos, compressing files, or hashing passwords? Heavy synchronous work blocks the Event Loop.

Instead of Java/C++-style shared-memory threads (which suffer from mutex locks, deadlocks, and data races), Dart runs concurrent code inside **Isolates**.

---

# 2. Multi-Isolate Message Passing & Memory Isolation (Visual Diagram)

```mermaid
flowchart LR
    subgraph Main["Main Isolate"]
        MH["Private Heap (A)"]
        ML["Event Loop + UI / Main"]
    end
    subgraph Worker["Worker Isolate"]
        WH["Private Heap (B)"]
        WL["Event Loop (CPU Heavy)"]
    end
    Main -->|"SendPort.send(message / data copy)"| Worker
    Worker -->|"ReceivePort / Isolate.exit(result)"| Main
```

Because **no two Isolates share mutable memory**:
- **Zero race conditions** and **no mutex/lock deadlocks**!
- Each Isolate has its **own independent Garbage Collector**, so GC pauses in a worker never stutter the main Isolate!

---

# 3. `Isolate.run()` (Modern One-Shot Worker)

Introduced in Dart 2.19+, `Isolate.run()` spawns a worker Isolate, executes your computation closure, moves the result back to the caller, and shuts down automatically:

```dart
import 'dart:convert';
import 'dart:isolate';

Future<int> countKeysInHugeJson(String rawJson) async {
  // Runs on a separate OS CPU thread cleanly!
  return await Isolate.run(() {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    return decoded.length;
  });
}
```

> [!TIP]
> Since Dart 2.15+, finishing an Isolate via `Isolate.run()` (or `Isolate.exit(port, result)`) **transfers ownership** of the result object in **O(1)** time without deep-copying megabytes of memory!

---

# 4. Long-Lived Worker Isolates (`Isolate.spawn` + `SendPort` / `ReceivePort`)

When your CLI server, audio processor, or search engine runs hundreds of tasks per second, spawning a fresh Isolate each time has ~5–10ms startup overhead. Keep **one worker Isolate alive** with a bidirectional request/reply channel:

```dart
import 'dart:async';
import 'dart:isolate';

Future<void> main() async {
  final initPort = ReceivePort();
  await Isolate.spawn(_workerLoop, initPort.sendPort);

  // First message from worker is its SendPort
  final workerSendPort = await initPort.first as SendPort;

  Future<String> askWorker(String text) async {
    final replyPort = ReceivePort();
    workerSendPort.send((text, replyPort.sendPort));
    final response = await replyPort.first as String;
    replyPort.close();
    return response;
  }

  print(await askWorker('dart isolates')); // DART ISOLATES
  print(await askWorker('zero locks'));    // ZERO LOCKS

  // Tell worker to shut down cleanly
  workerSendPort.send(null);
}

void _workerLoop(SendPort mainPort) {
  final workerReceive = ReceivePort();
  mainPort.send(workerReceive.sendPort);

  workerReceive.listen((message) {
    if (message == null) {
      workerReceive.close(); // Exiting closes the worker Isolate!
      return;
    }
    final (String payload, SendPort replyTo) = message as (String, SendPort);
    replyTo.send(payload.toUpperCase());
  });
}
```

---

# 5. Closure Capture Pitfall & Sendable Types

Not every object can travel across a `SendPort`!

| Can Send Across Isolates? | Examples |
| --- | --- |
| **Yes** | `int`, `double`, `bool`, `String`, `null`, `List`, `Map`, `Set`, `Record`, `TransferableTypedData`, `SendPort`, plain pure-Dart classes |
| **No (`ArgumentError`)** | `Socket`, `ReceivePort`, `Completer`, open `File` / `IOSink`, FFI `Pointer` |

> [!CAUTION]
> Inside `Isolate.run(() => ...)`, Dart checks **all variables captured by your closure**, even if referenced tangentially! Never capture a `StreamController` or `Socket` inside the `Isolate.run` lambda—pass only plain primitives, `String`, `Uint8List`, or simple DTOs.

---

# 6. Generational Garbage Collection & Memory Management

The Dart VM divides memory into two generations using a **Generational Garbage Collector**:

| Heap Generation | Objects Stored | Collector Algorithm | Speed |
| --- | --- | --- | --- |
| **New Space (Young)** | Short-lived allocations (loop strings, Records, temporary Lists) | **Scavenger** (copying active survivors) | **Ultra-fast (<1 ms)** |
| **Old Space (Tenured)** | Long-lived survivors (caches, global singletons) | Concurrent **Mark-Sweep** | Slower, runs rarely |

### Top 4 Memory Leaks to Prevent in Long-Running Dart Apps
1. **Uncanceled `StreamSubscription`**: Holds references to callbacks and closures indefinitely—always store subscriptions and call `.cancel()`.
2. **Unclosed `ReceivePort` or `Timer.periodic`**: Keeps the entire Dart Isolate process alive forever instead of exiting cleanly!
3. **Unbounded in-memory `Map` caches**: Cap cache sizes (e.g., LRU eviction or max entries).
4. **Long-lived closures capturing massive objects**: Avoid holding a 20 MB `Uint8List` in scope if a small inner callback only needs its length!

---

# 7. Practice Tasks

1. **Prime Benchmark**: Compute prime numbers up to `300,000` inside `Isolate.run()` while an async `Timer.periodic` prints ticks every `50ms` on the main Isolate without stalling.
2. **Worker Calculator**: Create a long-lived worker Isolate that accepts `('add', 10, 20)` or `('mul', 6, 7)` Records and replies with integer results cleanly, shutting down when sent `'quit'`.

<details>
<summary>View Sample Solution (Task 1 — Isolate.run + Responsive Event Loop)</summary>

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
  final ticker = Timer.periodic(
    const Duration(milliseconds: 50),
    (t) => print('Main loop still responsive tick #${t.tick}'),
  );

  final total = await Isolate.run(() => countPrimes(250000));
  ticker.cancel();
  print('Primes found off main thread: $total');
}
```

</details>

---

# 8. Quick Check & Interview Questions

<details>
<summary>1. Why do Dart Isolates not suffer from traditional multithreading deadlocks?</summary>

Each Isolate has its own private heap and cannot directly read or mutate variables belonging to another Isolate. Because communication happens exclusively via asynchronous message passing (`SendPort`), shared-memory locks and race conditions do not exist.

</details>

<details>
<summary>2. What happens if you forget to close a ReceivePort in a CLI application?</summary>

An open `ReceivePort` tells the Dart VM that external messages might still arrive, preventing `main()` from exiting and hanging the process indefinitely!

</details>

<details>
<summary>3. How does Isolate.run() differ from async/await?</summary>

`async`/`await` shares the **same Isolate thread** and interleaves tasks during I/O waits. `Isolate.run()` spawns a **separate CPU execution thread** with its own Event Loop for CPU-intensive computation.

</details>

---

# 9. Quick Revision & Final Summary

```txt
Isolates       → isolated memory heap + independent Event Loop (0 shared-state locks)
Isolate.run()  → one-shot background CPU work returning via zero-copy Isolate.exit
Spawn + Ports  → persistent worker Isolate for repeated high-frequency jobs
Garbage Coll.  → fast Young Space Scavenger + Old Space Mark-Sweep
Close Ports!   → always close ReceivePorts / cancel Timers so CLI processes exit
```

---

⬅️ [Previous: Module 08 - Asynchronous Programming](../08-Asynchronous_Programming/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 10 - Libraries, Packages & Project Structure](../10-Libraries_Packages_and_Project_Structure/Readme.md) ➡️
