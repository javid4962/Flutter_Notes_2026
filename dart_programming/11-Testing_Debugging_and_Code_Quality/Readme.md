# Module 11: Testing, Debugging & Code Quality

## Topics Covered

```txt
Unit testing with `package:test` (test, group, setUp, tearDown, setUpAll)
Assertions & Matchers (equals, isA, throwsA, contains, closeTo, completion, emitsInOrder)
Fakes vs Stubs vs Mocks (testability without brittle setups)
Debugging tools (`dart:developer` log(), debugger(), assert, Dart DevTools)
Static analysis (`analysis_options.yaml`, `package:lints`, strict-casts / strict-inference)
Formatting & Automation (`dart format`, `dart analyze`, `dart fix --apply`, `dart doc`)
Code coverage (`dart test --coverage`)
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Code that isn't tested or analyzed breaks silently during refactoring. Dart ships first-class tooling right in the SDK: **`dart analyze`**, **`dart format`**, **`dart fix`**, **`dart doc`**, and **`dart test`**. Combining automated unit tests with strict static analysis turns refactoring from scary guesswork into safe engineering.

---

# 2. Automated Quality Gate Pipeline (Visual Diagram)

```mermaid
flowchart LR
    Code["Edit Dart Code"] --> Format["dart format --set-exit-if-changed ."]
    Format --> Analyze["dart analyze (Strict Lints + Type Rules)"]
    Analyze --> Unit["dart test (Unit + Async Stream + Exception Tests)"]
    Unit --> Cov["dart test --coverage / CI Green!"]
```

---

# 3. Writing Unit Tests with `package:test`

Put test files inside `test/` ending with **`_test.dart`** (e.g., `test/calculator_test.dart`):

```dart
import 'package:test/test.dart';

class BankLedger {
  double balance = 0;
  void deposit(double amount) {
    if (amount <= 0) throw ArgumentError('Must be > 0');
    balance += amount;
  }
}

void main() {
  group('BankLedger', () {
    late BankLedger ledger;

    setUp(() {
      // Fresh instance before EVERY test inside this group!
      ledger = BankLedger();
    });

    test('starts at zero balance', () {
      expect(ledger.balance, equals(0.0));
    });

    test('adds positive deposits accurately', () {
      ledger.deposit(150.5);
      expect(ledger.balance, closeTo(150.5, 0.001));
    });

    test('throws ArgumentError on zero or negative deposit', () {
      // IMPORTANT: pass a closure () => ... so expect catches the throw!
      expect(() => ledger.deposit(-10), throwsArgumentError);
    });
  });
}
```

## 3.1 Essential `package:test` Matchers

| Category | Matchers | Example |
| --- | --- | --- |
| **Equality & Numeric** | `equals(v)`, `closeTo(v, delta)`, `greaterThan(x)` | `expect(pi, closeTo(3.14, 0.01));` |
| **Collections & Strings** | `hasLength(n)`, `contains(x)`, `containsAll([...])`, `isEmpty` | `expect(tags, contains('dart'));` |
| **Types & Exceptions** | `isA<MyType>()`, `throwsA(isA<FormatException>())`, `throwsStateError` | `expect(() => parse('x'), throwsFormatException);` |
| **Async Futures** | `completion(matcher)`, `throwsA(...)` on Future | `await expectLater(fetchAge(), completion(equals(25)));` |
| **Async Streams** | `emits(v)`, `emitsInOrder([...])`, `emitsDone` | `await expectLater(stream, emitsInOrder([1, 2, emitsDone]));` |

---

# 4. Fakes vs Stubs vs Mocks (Clean Test Doubles)

Before pulling in heavy mock packages, remember **interface-based Fakes** in Dart require zero magic and run deterministically:

```dart
abstract interface class Clock {
  DateTime now();
}

// Simple Fake implementation for deterministic tests!
class FakeClock implements Clock {
  DateTime current;
  FakeClock(this.current);
  @override
  DateTime now() => current;
}
```

| Test Double | How It Works | Best For |
| --- | --- | --- |
| **Fake** | Lightweight working in-memory implementation (`InMemoryTaskRepo`) | Repositories, caches, `Clock` |
| **Stub** | Hardcoded canned responses (`alwaysReturnUser()`) | Fixed HTTP/sensor edge cases |
| **Mock** | Records calls to verify interactions (`verify(() => log.send(...))`) | Verifying side effects (`mocktail`) |

---

# 5. Debugging & Strict `analysis_options.yaml`

## 5.1 Logging Without `print()` Clutter (`dart:developer`)

```dart
import 'dart:developer' as dev;

void debugSession(String userId, Object err, StackTrace st) {
  dev.log(
    'Session check failed',
    name: 'auth.session',
    error: err,
    stackTrace: st,
  );
  // Pause debugger programmatically when attached:
  // dev.debugger(when: userId == 'test_admin');
}
```

## 5.2 Hardening `analysis_options.yaml`

```yaml
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true       # Flags unsafe implicit `dynamic` downcasts
    strict-inference: true   # Flags inferred `dynamic` lists/maps
    strict-raw-types: true   # Flags `List items;` missing `<T>`
```

## 5.3 Essential Quality CLI Commands

```bash
dart format .                # Auto-formats indentation, commas & line length (80 chars default)
dart analyze                 # Runs compiler + lint checks from analysis_options.yaml
dart fix --apply             # Automatically applies safe lint fixes across all files!
dart test                    # Runs all *_test.dart suites
dart doc .                   # Generates searchable HTML documentation from `///` comments
```

---

# 6. Common Beginner Mistakes

1. **Calling `expect(fn(-1), throwsArgumentError)` instead of `expect(() => fn(-1), ...)`**: Without wrapping inside a closure `() =>`, `fn(-1)` throws **before** `expect()` even runs!
2. **Sharing mutable global state across tests without `setUp()`**: Causes flaky tests whose pass/fail depends on test execution order.
3. **Leaving `dart test` hanging when a `StreamController` isn't closed**: Always close controllers inside `tearDown()` or `addTearDown(ctrl.close)`.

---

# 7. Practice Tasks

1. **Async Stream Test**: Write a test using `emitsInOrder(['loading', 'done', emitsDone])` on a countdown/status `Stream`.
2. **Strict Analyzer Exercise**: Enable `strict-casts: true` and `strict-raw-types: true` in `analysis_options.yaml` and fix any warnings `dart analyze` discovers.
3. **Timeout & Exception Test**: Assert both valid parsing and `FormatException` throws using `throwsA(isA<FormatException>())`.

<details>
<summary>View Sample Solution (Task 1 — Testing Async Future & Stream)</summary>

```dart
import 'package:test/test.dart';

Stream<String> statusUpdates() async* {
  yield 'loading';
  await Future.delayed(const Duration(milliseconds: 10));
  yield 'done';
}

void main() {
  test('emits loading then done before closing', () async {
    await expectLater(
      statusUpdates(),
      emitsInOrder(['loading', 'done', emitsDone]),
    );
  });
}
```

</details>

---

# 8. Quick Check & Interview Questions

<details>
<summary>1. Why must exception tests wrap the failing call inside a closure () => ...?</summary>

Dart evaluates function arguments eagerly before entering `expect(...)`. Passing `expect(divide(1, 0), throwsException)` executes `divide(1, 0)` immediately and crashes the test runner instead of passing the throwing function to `expect` to catch cleanly!

</details>

<details>
<summary>2. What does addTearDown() offer over tearDown()?</summary>

`tearDown()` runs after every test in a group. `addTearDown(() => tempDir.deleteSync(recursive: true))` lets an individual test clean up its own specific temporary files or ports even if an assertion fails mid-test!

</details>

<details>
<summary>3. What does strict-raw-types catch in analysis_options.yaml?</summary>

Writing bare `List items = [];` or `Map cache = {};` silently infers `dynamic` type arguments. `strict-raw-types: true` catches missing type parameters so you write `List<String>` / `Map<String, int>` explicitly.

</details>

---

# 9. Quick Revision & Final Summary

```txt
setUp / tearDown  → isolate every unit test with fresh objects
() => throwingFn  → wrap throwing calls in a lambda inside expect(...)
emitsInOrder      → deterministic Stream assertion matcher
strict-casts/raw  → eliminate silent dynamic type leaks via analysis_options.yaml
dart fix --apply  → auto-apply lint modernizations across your codebase
```

---

⬅️ [Previous: Module 10 - Libraries, Packages & Project Structure](../10-Libraries_Packages_and_Project_Structure/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 12 - Professional Dart: SOLID & Patterns](../12-Professional_Dart_SOLID_and_Patterns/Readme.md) ➡️
