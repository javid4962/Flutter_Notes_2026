# Module 11: Testing, Debugging & Code Quality

## Topics Covered

```txt
Why Automated Tests Beat Manual Re-Checking
Anatomy of `package:test` (`test`, `group`, `setUp`, `tearDown`, `addTearDown`)
Essential Matchers (`equals`, `closeTo`, `isA`, `contains`, `throwsA`)
CRITICAL Beginner Trap: Why `expect(() => fn(), throws...)` needs `() =>`!
Testing Async Code (`completion()`, `emitsInOrder()`, closing streams cleanly)
Test Doubles Made Simple: Fakes vs Stubs vs Mocks
Debugging Tools (`dart:developer` `log()`, `debugger()`, `assert`, DevTools)
Strict Static Analysis (`analysis_options.yaml`: `strict-casts`, `strict-inference`, `strict-raw-types`)
SDK Quality CLI Commands (`dart format`, `dart analyze`, `dart fix --apply`, `dart doc`, `--coverage`)
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Why Automated Testing Matters

## Simple Meaning & Real-Life Analogy

Suppose you fix a bug in a login screen—and accidentally break discount math in checkout without noticing!
- **Manual Testing:** Clicking through 15 screens every time you edit 1 line (slow, tiring, error-prone).
- **Automated Unit Testing (`dart test`):** Pressing one button runs 200 checks in **under 1 second** and immediately flags the exact line that broke!

---

# 2. The Automated Quality Gate Workflow

```mermaid
flowchart LR
    Edit["1. Write / Refactor Dart Code"] --> Format["2. dart format . (Auto-indent cleanly)"]
    Format --> Analyze["3. dart analyze (Catch null, raw-type & lint issues)"]
    Analyze --> Test["4. dart test (Run fast Unit + Async Stream suites)"]
    Test --> Docs["5. dart doc . / Ship Safely!"]
```

---

# 3. Writing Clean Unit Tests with `package:test`

Place test files inside `test/` ending with **`_test.dart`** (e.g., `test/wallet_test.dart`). Follow the **Arrange → Act → Assert (AAA)** pattern:

```dart
import 'package:test/test.dart';

class Wallet {
  double balance = 0;

  void deposit(double amount) {
    if (amount <= 0) throw ArgumentError('Deposit must exceed 0');
    balance += amount;
  }
}

void main() {
  group('Wallet', () {
    late Wallet wallet;

    // Runs cleanly BEFORE EVERY single test in this group!
    setUp(() {
      wallet = Wallet();
    });

    test('starts with zero balance', () {
      // Assert
      expect(wallet.balance, equals(0.0));
    });

    test('adds valid deposit accurately', () {
      // Act
      wallet.deposit(150.5);
      // Assert (use closeTo for floating-point safety!)
      expect(wallet.balance, closeTo(150.5, 0.001));
    });

    test('throws ArgumentError when depositing 0 or negative', () {
      // IMPORTANT: pass a function `() => ...` so expect catches the error!
      expect(() => wallet.deposit(-10), throwsArgumentError);
    });
  });
}
```

## 3.1 Why Must Exception Tests Wrap Code in `() => ...`?

Look closely at what happens if you forget `() =>`:
- **Wrong:** `expect(wallet.deposit(-10), throwsArgumentError);`
  1. Dart evaluates arguments **before** entering `expect(...)`.
  2. `wallet.deposit(-10)` throws immediately → **test crashes before `expect` even starts!**
- **Right:** `expect(() => wallet.deposit(-10), throwsArgumentError);`
  1. `expect` receives the *function wrapper* itself.
  2. `expect` runs that function inside its own hidden `try/catch` and verifies `ArgumentError` was thrown!

## 3.2 Most Useful `package:test` Matchers

| Category | Matcher | Example |
| --- | --- | --- |
| **Numbers** | `equals(x)`, `closeTo(v, delta)`, `greaterThan(x)` | `expect(0.1 + 0.2, closeTo(0.3, 0.0001));` |
| **Strings / Lists** | `contains(x)`, `hasLength(n)`, `isEmpty` | `expect(['Dart', 'AI'], hasLength(2));` |
| **Errors / Types** | `isA<MyType>()`, `throwsA(isA<FormatException>())` | `expect(() => int.parse('x'), throwsFormatException);` |
| **Async Future** | `completion(matcher)` | `await expectLater(fetchAge(), completion(equals(21)));` |
| **Async Stream** | `emitsInOrder([...])`, `emitsDone` | `await expectLater(stream, emitsInOrder([1, 2, emitsDone]));` |

---

# 4. Testing Async Futures & Streams Cleanly

Always use **`await expectLater(...)`** when verifying `Future` completions or `Stream` event sequences:

```dart
import 'package:test/test.dart';

Stream<String> uploadSteps() async* {
  yield 'compressing';
  await Future<void>.delayed(const Duration(milliseconds: 5));
  yield 'uploading';
  yield 'done';
}

void main() {
  test('emits exact upload sequence before closing', () async {
    await expectLater(
      uploadSteps(),
      emitsInOrder(['compressing', 'uploading', 'done', emitsDone]),
    );
  });
}
```

---

# 5. Test Doubles Explained Simply: Fake vs Stub vs Mock

**Problem:** What if your `AuthService` calls `DateTime.now()` or a real Database? Real network/clock calls make tests slow and flaky!
**Solution:** Pass an **interface** and swap in a lightweight **Test Double**:

| Test Double | Simple Meaning | Example |
| --- | --- | --- |
| **Fake** | A simplified working in-memory implementation | `InMemoryTaskRepository` replacing SQLite/HTTP |
| **Stub** | Returns fixed hardcoded test answers | `FakeClock(DateTime(2026, 1, 1))` |
| **Mock** | Records how many times methods were called (`verify`) | `mocktail` verifying `analytics.logEvent()` fired once |

```dart
abstract interface class Clock {
  DateTime now();
}

// Fast, zero-dependency Fake Clock!
class FakeClock implements Clock {
  DateTime currentTime;
  FakeClock(this.currentTime);

  @override
  DateTime now() => currentTime;
}

bool isWeekend(Clock clock) {
  final day = clock.now().weekday;
  return day == DateTime.saturday || day == DateTime.sunday;
}
```

Notice how `isWeekend(FakeClock(DateTime(2026, 12, 12)))` works **every day of the year** regardless of what today's real date is!

---

# 6. Debugging & Strict Static Analysis

## 6.1 Structured Logs (`dart:developer`) vs `print()`

```dart
import 'dart:developer' as dev;

void tracePayment(String orderId, Object err, StackTrace st) {
  dev.log(
    'Payment retry triggered for $orderId',
    name: 'payments.retry',
    error: err,
    stackTrace: st,
  );
  // Programmatic breakpoint when debugging in VS Code / DevTools:
  // dev.debugger(when: orderId == 'debug_order');
}
```

## 6.2 Strict `analysis_options.yaml` Settings

Place `analysis_options.yaml` at your package root so the compiler catches hidden `dynamic` leaks automatically:

```yaml
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true       # Catches unsafe implicit downcasts from dynamic
    strict-inference: true   # Catches variables accidentally inferred as dynamic
    strict-raw-types: true   # Flags bare `List items;` missing `<T>`
```

## 6.3 Essential SDK Quality Commands

| Command | What It Does |
| --- | --- |
| `dart format .` | Formats spacing, commas & wrapping automatically (`--set-exit-if-changed` in CI!) |
| `dart analyze` | Runs compiler & lint rules (`0 issues` required before merging) |
| `dart fix --apply` | Auto-updates outdated syntax (`const`, `super.key`, unused imports) across all files |
| `dart test --coverage=coverage` | Generates line coverage data to spot untested branches |
| `dart doc .` | Generates HTML API reference site from your `///` doc comments |

---

# 7. Common Beginner Mistakes

1. **Sharing one global `final wallet = Wallet();` across tests without `setUp()`**: Test #2 inherits leftover balance from Test #1, creating order-dependent flaky tests!
2. **Writing `expect(stream, emitsInOrder(...))` without `await expectLater(...)`**: Test finishes and passes *before* async Stream events even arrive!
3. **Leaving `addTearDown` / `tearDown` missing on `StreamController`s**: Causes `dart test` to hang or leak state across test cases.

---

# 8. Practice Tasks

1. **Floating-Point Precision Test**: Verify `0.1 + 0.2` passes using `closeTo(0.3, 0.0001)` (and observe why `equals(0.3)` fails in IEEE-754 floating point!).
2. **Fake Clock Test**: Test `isExpired(DateTime expiry, Clock clock)` for yesterday, exact current time, and tomorrow using `FakeClock`.
3. **Strict Analyzer Audit**: Turn on `strict-raw-types: true` in `analysis_options.yaml` and fix any bare `List` or `Map` warnings `dart analyze` reports.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
import 'package:test/test.dart';

abstract interface class Clock {
  DateTime now();
}

class FakeClock implements Clock {
  FakeClock(this.fixedNow);
  final DateTime fixedNow;
  @override
  DateTime now() => fixedNow;
}

bool isExpired(DateTime expiresAt, Clock clock) =>
    clock.now().isAfter(expiresAt);

void main() {
  test('IEEE-754 float comparison uses closeTo', () {
    expect(0.1 + 0.2, closeTo(0.3, 0.0001));
  });

  test('isExpired checks strictly after expiresAt using FakeClock', () {
    final expiry = DateTime(2026, 12, 10, 12, 0);
    expect(isExpired(expiry, FakeClock(DateTime(2026, 12, 10, 11, 59))), isFalse);
    expect(isExpired(expiry, FakeClock(DateTime(2026, 12, 10, 12, 01))), isTrue);
  });
}
```

</details>

---

# 9. Quick Check & Interview Questions

<details>
<summary>1. Why does expect(() => fn(), throwsStateError) need a wrapper function?</summary>

Because Dart evaluates method arguments before calling `expect`. Passing `fn()` without `() =>` throws immediately outside `expect`'s catching scope and crashes the test runner instead of verifying the exception type.

</details>

<details>
<summary>2. What is the difference between a Fake and a Mock?</summary>

A **Fake** has a real lightweight working implementation (e.g., an in-memory `Map` storing saved tasks). A **Mock** intercepts calls to verify interaction counts/arguments (`verify(() => emailSender.send(...)).called(1)`).

</details>

<details>
<summary>3. Why does enabling strict-raw-types help catch bugs early?</summary>

Writing `final list = [];` or `Map cache;` silently defaults types to `dynamic`, disabling compile-time checks inside that collection. `strict-raw-types` flags missing type arguments immediately.

</details>

---

# 10. Quick Revision & Final Summary

```txt
AAA Pattern     → Arrange (setUp) -> Act -> Assert (expect)
() => throws... → ALWAYS wrap throwing test expressions inside a closure!
await expectLater → ALWAYS await async Future / Stream matchers
FakeClock / Repo→ inject interfaces so tests run deterministically offline
dart analyze/fix→ enforce strict types, clean formatting & 0 lint warnings
```

---

⬅️ [Previous: Module 10 - Libraries, Packages & Project Structure](../10-Libraries_Packages_and_Project_Structure/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 12 - Professional Dart: SOLID & Patterns](../12-Professional_Dart_SOLID_and_Patterns/Readme.md) ➡️
