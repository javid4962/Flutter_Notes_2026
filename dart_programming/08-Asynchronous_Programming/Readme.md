# Module 08: Asynchronous Programming (`Future`, `async`/`await`, `Stream`)

## Topics Covered

```txt
Why Asynchronous Code Exists (Synchronous Freeze vs Non-Blocking Waiting)
The Dart Event Loop step-by-step (Sync -> Microtask Queue -> Event Queue)
`Future<T>` explained simply (Order Token analogy & 3 Future states)
Reading Futures cleanly with `async` & `await` + `try/catch`
Running Multiple Futures at once (`Future.wait` & Dart 3 `(f1, f2).wait` Records!)
Bridging Callbacks with `Completer<T>`
`Stream<T>` explained simply (Conveyor Belt analogy)
Single-Subscription vs Broadcast Streams
Creating Streams (`async*` + `yield`/`yield*` vs `StreamController`)
Stream transformations & canceling `StreamSubscription` cleanly
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Why Do We Need Async Programming?

## Simple Meaning & Real-Life Analogy

Imagine ordering coffee at a busy cafe:
- **Synchronous (Blocking) way**: You stand frozen at the counter staring at the espresso machine for 2 minutes—the entire line behind you stops moving!
- **Asynchronous (Non-Blocking) way**: You get a **token number (`Future`)**, step aside, read your phone while the barista brews (`await`), and pick up your coffee when your number is called!

```txt
Future<String> = ONE coffee order delivered once in the future
Stream<String> = A conveyor belt delivering MANY items over time
```

---

# 2. The Dart Event Loop (Visual Trace!)

Every Dart program starts on a single thread controlled by an **Event Loop** that drains two internal queues in strict priority:

```mermaid
flowchart TD
    Sync["1. Run ALL synchronous code in main()"] --> MicroCheck{"2. Microtask Queue has items?"}
    MicroCheck -->|"Yes (scheduleMicrotask)"| RunMicro["Run NEXT Microtask"]
    RunMicro --> MicroCheck
    MicroCheck -->|"No (Empty!)"| EventCheck{"3. Event Queue has items?"}
    EventCheck -->|"Yes (Timers, File I/O, HTTP, Streams)"| RunEvent["Run ONE Event"]
    RunEvent --> MicroCheck
    EventCheck -->|"No"| Done["Program Complete"]
```

## 2.1 Execution Order Proof (Step-by-Step!)

```dart
import 'dart:async';

void main() {
  print('A. Sync start');

  Future(() => print('D. Event Queue (regular Future)'));
  scheduleMicrotask(() => print('C. Microtask Queue'));

  print('B. Sync end');
}
```

### Output
```txt
A. Sync start
B. Sync end
C. Microtask Queue
D. Event Queue (regular Future)
```

### Step-by-Step Trace
1. `main()` runs synchronously top-to-bottom: prints **A**, queues `Future` onto the **Event Queue**, queues `scheduleMicrotask` onto the **Microtask Queue**, prints **B**.
2. Once `main()` ends, the Event Loop checks the **Microtask Queue first** → runs and prints **C**.
3. Now Microtask Queue is empty, so it checks the **Event Queue** → runs and prints **D**.

---

# 3. `Future<T>`, `async`, & `await` Unpacked

## 3.1 The 3 States of a `Future<T>`

```txt
1. Uncompleted       → Still waiting for work (network/timer in progress)
2. Completed (Value) → Finished with data of type T (`await` returns T)
3. Completed (Error) → Failed (`await` throws the error into your `try/catch`!)
```

## 3.2 Writing Clean `async` / `await` Code

Add `async` before the function body `{` so you can use `await` inside. Notice `await` **pauses only that function**, leaving the rest of your app responsive!

```dart
Future<String> fetchGreeting(String name) async {
  // Simulate a 100ms network call
  await Future<void>.delayed(const Duration(milliseconds: 100));
  if (name.isEmpty) throw ArgumentError('Name cannot be empty');
  return 'Welcome, $name!';
}

Future<void> main() async {
  print('Loading greeting...');
  try {
    final message = await fetchGreeting('Javid');
    print(message);
  } on ArgumentError catch (e) {
    print('Failed: ${e.message}');
  }
}
```

### Output
```txt
Loading greeting...
Welcome, Javid!
```

### Rule Every Beginner Should Remember
An `async` function **ALWAYS wraps its return value inside a `Future`**. If you return `String`, the signature is `Future<String>`. If you return nothing, the signature is `Future<void>`.

---

# 4. Sequential and concurrent requests

Imagine opening a dashboard. The greeting needs a name, while a badge needs an alert count. Neither request needs the other's result. Each simulated operation below asks for a 100 ms delay. Start both before waiting so their waiting periods can overlap.

If the second call needs an ID from the first, await the first result before starting the second. Running independent asynchronous operations concurrently does not move synchronous CPU work to another isolate.

```dart
Future<String> fetchUser() async {
  await Future<void>.delayed(const Duration(milliseconds: 100));
  return 'Aarav';
}

Future<int> fetchAlerts() async {
  await Future<void>.delayed(const Duration(milliseconds: 100));
  return 4;
}

Future<void> main() async {
  final sw = Stopwatch()..start();

  // Both calls start before the combined wait. The record preserves both types.
  final (user, alerts) = await (fetchUser(), fetchAlerts()).wait;

  sw.stop();
  print('$user has $alerts alerts (finished in ~${sw.elapsedMilliseconds}ms)');
}
```

### Sample output (elapsed time varies)
```txt
Aarav has 4 alerts (finished in ~126ms)
```

> [!TIP]
The values Aarav and 4 are fixed. The stopwatch includes scheduling overhead. The observed 126 ms is one run, not a promised speedup.

**Failure exercise.** Replace the return in fetchAlerts with `throw StateError('offline');`. The combined wait finishes after both futures settle. A [ParallelWaitError](https://api.dart.dev/dart-async/FutureRecord2/wait.html) exposes successful values and individual errors by position. Handle the failure before updating a dashboard. A failed request does not automatically cancel its sibling.

Use record wait for a fixed collection of differently typed results. Use Future.wait for a variable number of results sharing a useful element type.

---

# 5. Bridging Legacy Callbacks with `Completer<T>`

Sometimes an older timer or callback library doesn't return a `Future`. `Completer<T>` lets you create a `Future` manually and resolve it whenever the callback fires:

```dart
import 'dart:async';

Future<String> wrapCallback() {
  final completer = Completer<String>();
  Timer(const Duration(milliseconds: 20), () {
    completer.complete('Callback resolved cleanly!');
  });
  return completer.future;
}

Future<void> main() async {
  print(await wrapCallback());
}
```

### Output
```txt
Callback resolved cleanly!
```

---

# 6. `Stream<T>`: Multiple Values Over Time

## Simple Meaning & Analogy

If a `Future<T>` is a single delivered parcel, a **`Stream<T>`** is a **sushi conveyor belt**: items arrive one after another (`1, 2, 3...`), errors may appear on the belt, and eventually the belt shuts down (`onDone`).

## 6.1 Single-Subscription vs Broadcast Streams

| Property | Single-Subscription *(default)* | Broadcast (`StreamController.broadcast()`) |
| --- | --- | --- |
| **Max Listeners** | **1** (a 2nd `.listen()` crashes!) | **Unlimited** simultaneous listeners |
| **Buffering** | Buffers events until listener attaches | Drops events fired before listener joins |
| **Typical Use** | File reading, HTTP byte downloads, `async*` | Mouse clicks, UI events, live state updates |

## 6.2 Creating Streams Declaratively with `async*`, `yield`, & `yield*`

Notice the `*` in `async*`! It emits values step-by-step using `yield`:

```dart
Stream<int> countdown(int from) async* {
  for (int i = from; i >= 1; i--) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    yield i; // Emits `i` and pauses until listener handles it
  }
}

Future<void> main() async {
  await for (final tick in countdown(3)) {
    print('Countdown: $tick');
  }
  print('Liftoff!');
}
```

### Output
```txt
Countdown: 3
Countdown: 2
Countdown: 1
Liftoff!
```

## 6.3 Creating Streams Imperatively with `StreamController`

Use `StreamController` when different parts of your program push events via `controller.add(...)`:

```dart
import 'dart:async';

Future<void> main() async {
  final controller = StreamController<String>.broadcast();

  final subscription = controller.stream
      .map((raw) => raw.trim().toUpperCase())
      .where((msg) => msg.isNotEmpty)
      .listen(
        (clean) => print('Listener got: $clean'),
        onDone: () => print('Stream closed!'),
      );

  controller.add('  hello ');
  controller.add('   '); // Filtered out by .where()
  controller.add('dart streams');

  await controller.close();
  await subscription.cancel();
}
```

### Output
```txt
Listener got: HELLO
Listener got: DART STREAMS
Stream closed!
```

---

# 7. Common Beginner Mistakes

1. **Forgetting `await` on an async call**: Calling `saveUser();` without `await` continues immediately while saving happens unpredictably in the background!
2. **Choosing concurrency blindly** can overload a service. Await dependent operations in order. For independent calls use a bounded batch when the list is large or rate limits apply.
3. **Forgetting to `.close()` a `StreamController` or `.cancel()` a `StreamSubscription`**: Leaks timers and listeners indefinitely!
4. **Attaching 2 listeners to a single-subscription stream**: Throws `StateError: Stream has already been listened to`. Use `.asBroadcastStream()` or `StreamController.broadcast()`.

---

# 8. Practice Tasks

1. **Event Loop Quiz**: Predict the exact print order of `sync`, `Future`, and `scheduleMicrotask`, then run to verify.
2. **Concurrent Data Fetch**: Combine 3 independent `Future` functions (`name`, `score`, `badges`) concurrently using Dart 3 `(f1, f2, f3).wait`.
3. **Filtered Event Ticker**: Create an `async*` stream yielding `1..8`, keep only odd numbers, multiply each by `10`, and consume via `await for`.

<details>
<summary>View Sample Solution (Tasks 2 & 3)</summary>

```dart
Future<String> loadName() async => 'Diya';
Future<int> loadScore() async => 98;
Future<int> loadBadges() async => 5;

Stream<int> oddTensStream() async* {
  for (int i = 1; i <= 8; i++) {
    yield i;
  }
}

Future<void> main() async {
  final (name, score, badges) = await (loadName(), loadScore(), loadBadges()).wait;
  print('$name -> score=$score, badges=$badges');

  await for (final val in oddTensStream().where((n) => n.isOdd).map((n) => n * 10)) {
    print('Tick: $val'); // 10, 30, 50, 70
  }
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
Diya -> score=98, badges=5
Tick: 10
Tick: 30
Tick: 50
Tick: 70
```

</details>

---

# 9. Quick Check & Interview Questions

<details>
<summary>1. Why does scheduleMicrotask run BEFORE Future(() => ...)?</summary>

Dart's Event Loop always empties the entire Microtask Queue before taking the next single event from the Event Queue.

</details>

<details>
<summary>2. Does async/await create a new background thread?</summary>

**No!** `async`/`await` runs concurrently on the **same single Isolate thread** by yielding control while I/O waits. For heavy CPU math on separate threads, use `Isolate.run()` (Module 09).

</details>

<details>
<summary>3. When do you pick async* vs StreamController?</summary>

Pick `async*` when values naturally generate from one sequential loop/algorithm (`yield`). Pick `StreamController` when independent methods, UI clicks, or socket callbacks push events over time (`controller.add(x)`).

</details>

---

# 10. Quick Revision & Final Summary

```txt
Event Loop       → Sync code -> drain Microtask Queue -> pop 1 Event Queue item
Future<T>        → 1 async result (Uncompleted -> Value or Error)
(f1, f2).wait    → wait for concurrent work with typed results
Stream<T>        → 0, 1, or many async values over time
async* / Controller → yield stream items cleanly; ALWAYS .close() & .cancel()!
```

---

⬅️ [Previous: Module 07 - Error & Exception Handling](../07-Error_and_Exception_Handling/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 09 - Concurrency, Isolates & Memory](../09-Concurrency_Isolates_and_Memory/Readme.md) ➡️
