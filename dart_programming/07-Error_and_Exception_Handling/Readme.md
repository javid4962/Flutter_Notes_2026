# Module 07: Error & Exception Handling

## Topics Covered

```txt
Exception vs Error in Dart (when to catch vs when to fix bugs)
try, on SpecificType, catch (error, stackTrace), finally
Preserving original stack traces with rethrow (vs throw e)
Creating custom domain Exception classes
assert() for debug-time invariant checking
Error propagation across architectural layers
Functional error handling: sealed Result<T, E> vs throwing exceptions
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Things go wrong in real applications: network connections drop, files are missing, users enter malformed numbers, and APIs return `404`. Writing resilient Dart code means separating **recoverable external failures (`Exception`)** from **programmer bugs (`Error`)** and propagating failures cleanly without swallowing stack traces.

---

# 2. `Exception` vs `Error` (Critical Distinction!)

| Base Type | Meaning | Should You Catch It? | Examples |
| --- | --- | --- | --- |
| **`Exception`** | Expected, recoverable condition at runtime | **Yes!** Handle & show feedback or retry | `FormatException`, `SocketException`, `TimeoutException`, custom `AuthException` |
| **`Error`** | Programmer bug violating program invariants | **No — fix the code bug!** | `RangeError`, `StateError`, `TypeError`, `AssertionError`, `StackOverflowError` |

> [!WARNING]
> Writing a blanket `catch (e)` everywhere silently hides real programmer bugs (`RangeError`, `TypeError`). Use **`on SpecificException catch (e)`** wherever possible!

---

# 3. `try / on / catch / rethrow / finally` Flow Diagram

```mermaid
flowchart TD
    Try["try { riskyWork(); }"] -->|"Throws NetworkException"| OnNet["on NetworkException catch (e, s)"]
    Try -->|"Throws Other Exception"| Gen["catch (e, s)"]
    Try -->|"Succeeds"| Fin["finally { cleanup(); } (ALWAYS Runs!)"]
    OnNet -->|"Can handle?"| Fin
    OnNet -->|"Must escalate with original StackTrace"| Rethrow["rethrow;"]
    Gen --> Fin
```

## 3.1 All Clauses Together

```dart
import 'dart:async';

class ConfigParseException implements Exception {
  final String field;
  final String detail;
  const ConfigParseException(this.field, this.detail);

  @override
  String toString() => 'ConfigParseException($field): $detail';
}

int parsePort(String raw) {
  final port = int.tryParse(raw);
  if (port == null || port < 1 || port > 65535) {
    throw ConfigParseException('PORT', 'Expected 1..65535, got "$raw"');
  }
  return port;
}

void main() {
  try {
    final port = parsePort('99999');
    print('Listening on $port');
  } on ConfigParseException catch (e) {
    // Handles typed custom exception cleanly
    print('Config warning: ${e.detail}');
  } on TimeoutException catch (e, stackTrace) {
    print('Timed out: $e\n$stackTrace');
    rethrow; // Preserves original call stack for caller/Crashlytics!
  } finally {
    print('Always runs: closing config file handle.');
  }
}
```

### Why `rethrow` Instead of `throw e`?
- `throw e;` resets the stack trace pointer to the `catch` line—erasing **where** the original crash happened!
- `rethrow;` re-throws the exact exception **while preserving the original `StackTrace`**.

---

# 4. Assertions (`assert()`) for Debug Invariants

`assert(condition, message)` verifies assumptions during development/tests (`dart --enable-asserts` or debug builds) and is **completely stripped out in production AOT builds** (zero runtime cost!):

```dart
double calculatePercentage(int score, int total) {
  assert(total > 0, 'Total marks must exceed 0');
  return (score / total) * 100;
}
```

> [!CAUTION]
> Never validate **user input or API payloads** with `assert(...)`, because assertions do NOT run in production builds! Always use `if (...) throw ArgumentError(...)` or return a failure object for runtime checks.

---

# 5. Functional Error Handling (`sealed class Result<T, E>`) vs Exceptions

In large Dart/Flutter apps, callers often forget which exceptions a method might throw (Dart has no checked exceptions like Java's `throws`). Modeling expected failures as a **`sealed class Result`** forces every caller to handle both success and failure at **compile time**:

```dart
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}

final class Err<T> extends Result<T> {
  final String message;
  const Err(this.message);
}

Result<double> divideSafely(double a, double b) {
  if (b == 0) return const Err('Cannot divide by zero');
  return Ok(a / b);
}

void main() {
  final outcome = divideSafely(10, 0);
  switch (outcome) {
    case Ok(:final value):
      print('Result: $value');
    case Err(:final message):
      print('Handled cleanly without try/catch: $message');
  }
}
```

---

# 6. Complete Runnable Example & Breakdown

```dart
class InsufficientStockException implements Exception {
  final String sku;
  final int available;
  const InsufficientStockException(this.sku, this.available);

  @override
  String toString() => 'InsufficientStockException: $sku only has $available left';
}

class Warehouse {
  final Map<String, int> _inventory = {'SKU-1': 3};

  void reserve(String sku, int qty) {
    if (qty <= 0) throw ArgumentError.value(qty, 'qty', 'Must be > 0');
    final stock = _inventory[sku] ?? 0;
    if (stock < qty) throw InsufficientStockException(sku, stock);
    _inventory[sku] = stock - qty;
  }
}

void main() {
  final warehouse = Warehouse();
  try {
    warehouse.reserve('SKU-1', 5);
  } on InsufficientStockException catch (e) {
    print('Notify user: ${e.sku} only has ${e.available} unit(s) available.');
  } on ArgumentError catch (e) {
    print('Developer bug caught: $e');
  } finally {
    print('Inventory check complete.');
  }
}
```

---

# 7. Common Beginner Mistakes

1. **Empty `catch (_) {}` blocks**: Silently swallows crashes and makes debugging impossible! At minimum log the error (`log('Failed', error: e, stackTrace: s)`).
2. **Writing `throw e;` instead of `rethrow;`**: Destroys the original failure stack trace line number.
3. **Throwing raw Strings (`throw 'Something went wrong';`)**: Strings have no class type for `on MyException` and no clean structure. Implement `Exception` classes instead.
4. **Using `assert()` for form/API input validation**: Assertions vanish in production release builds!

---

# 8. Practice Tasks

1. **Custom Exception Hierarchy**: Create `sealed class NetworkFailure implements Exception` with `OfflineException` and `UnauthorizedException`, and handle each with `on` clauses.
2. **Stack Trace Preservation**: Write two functions (`inner()`, `outer()`) and compare stack trace output between `rethrow` and `throw e`.
3. **JSON Safe Parser with `Result<T>`**: Wrap `jsonDecode` in a helper returning `Ok(Map)` or `Err(String)`.

<details>
<summary>View Sample Solution (Tasks 1 & 3)</summary>

```dart
import 'dart:convert';

sealed class Result<T> {
  const Result();
}
final class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}
final class Err<T> extends Result<T> {
  final String error;
  const Err(this.error);
}

Result<Map<String, dynamic>> decodeJsonObject(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return Ok(decoded);
    return const Err('Expected top-level JSON object');
  } on FormatException catch (e) {
    return Err('Malformed JSON: ${e.message}');
  }
}

void main() {
  print(switch (decodeJsonObject('{"ok": true}')) {
    Ok(:final value) => 'Decoded: $value',
    Err(:final error) => 'Failed: $error',
  });
}
```

</details>

---

# 9. Quick Check & Interview Questions

<details>
<summary>1. Why does Dart recommend catching specific Exceptions with on rather than bare catch (e)?</summary>

Bare `catch (e)` catches programmer bugs like `TypeError`, `RangeError`, and `NoSuchMethodError` alongside expected failures like `FormatException`, masking real bugs. Specifying `on FormatException catch (e)` catches only failures you know how to recover from.

</details>

<details>
<summary>2. What is the exact difference between rethrow and throw e?</summary>

`rethrow` preserves the original `StackTrace` pointing to the exact line where the error first occurred. `throw e` replaces the stack trace origin with the line inside the `catch` block.

</details>

<details>
<summary>3. Does finally run even if the try block executes return?</summary>

**Yes!** `finally` always executes right before control leaves the `try/catch` construct—whether via normal completion, `return`, or an uncaught exception—making it ideal for closing files, locks, or database handles.

</details>

---

# 10. Quick Revision & Final Summary

```txt
Exception vs Error → recoverable runtime failures vs programmer bugs
on X catch (e, s)  → match exact exception + capture error & StackTrace
rethrow            → escalate error while preserving original StackTrace
finally            → guaranteed cleanup block (closing resources)
sealed Result<T>   → compile-time exhaustive failure handling without throw
```

---

⬅️ [Previous: Module 06 - Advanced Language Features](../06-Advanced_Language_Features/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 08 - Asynchronous Programming](../08-Asynchronous_Programming/Readme.md) ➡️
