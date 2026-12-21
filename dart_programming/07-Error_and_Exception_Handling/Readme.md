# Module 07: Error & Exception Handling

## Topics Covered

```txt
Why programs fail & the vital difference between Exception and Error
try / on / catch / finally step-by-step (with Output & execution trace)
Specific-to-general ordering of `on` blocks
Capturing the `StackTrace` (`catch (e, stackTrace)`)
Preserving original failure locations: `rethrow` vs `throw e` (side-by-side proof!)
Building custom domain Exceptions
`assert()` for debug-time programmer checks (and why production ignores it!)
Functional error modeling: `sealed class Result<T>` vs throwing exceptions
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: `Exception` vs `Error`

## Simple Meaning & Real-Life Analogy

Imagine driving a car:
- **`Exception` = A flat tire or out-of-gas situation.** Nothing is broken in the car's design; external conditions happened. You **pull over safely (`catch`)**, notify the passenger, or refill fuel!
- **`Error` = The steering wheel came loose in your hands.** That is a **code/design defect** (reading index `10` of a 3-item list: `RangeError`, or calling `.first` on `[]`: `StateError`). You should **fix the code bug**, NOT silence it with `catch`!

| Base Type | What Caused It? | Should You `catch` It? | Common Built-In Examples |
| --- | --- | --- | --- |
| **`Exception`** | External input, network drop, missing file, bad format | **Yes** (recover & show friendly message) | `FormatException`, `TimeoutException`, `SocketException` |
| **`Error`** | Programmer bug violating logic invariants | **No — fix the bug!** | `RangeError`, `StateError`, `TypeError`, `ArgumentError`, `StackOverflowError` |

---

# 2. How `try / on / catch / finally` Flows

```mermaid
flowchart TD
    Try["try { parseUserAge(raw); }"] -->|"Succeeds"| Fin["finally { cleanup(); } (ALWAYS Runs!)"]
    Try -->|"Throws FormatException"| OnFmt["on FormatException catch (e)"]
    Try -->|"Throws Anything Else"| Gen["catch (e, stackTrace)"]
    OnFmt -->|"Can handle?"| Fin
    Gen -->|"Need caller to handle too?"| Rethrow["rethrow; (keeps original line number!)"]
    Gen -->|"Handled here"| Fin
```

## 2.1 Minimal Single-Concept Examples

### Example A: Handling One Known Exception (`try` + `on`)

```dart
void main() {
  const userInput = 'twenty-five';

  try {
    final age = int.parse(userInput);
    print('User age is $age');
  } on FormatException {
    print('Please enter digits only (received "$userInput").');
  }
  print('Program kept running safely!');
}
```

### Output
```txt
Please enter digits only (received "twenty-five").
Program kept running safely!
```

### Example B: Specific `on` Blocks + `finally` Cleanup

Notice **`finally` ALWAYS executes**—even if `try` succeeded, caught an error, OR executed a `return` statement!

```dart
String readConfig(String portText) {
  print('1. Opening config reader...');
  try {
    final port = int.parse(portText);
    if (port < 1 || port > 65535) {
      throw RangeError.range(port, 1, 65535, 'port');
    }
    return 'Valid port: $port';
  } on FormatException catch (e) {
    return 'Bad number text: ${e.message}';
  } catch (e, stackTrace) {
    print('Unexpected problem: $e\nTop stack line: ${stackTrace.toString().split('\n').first}');
    return 'Fallback port 8080';
  } finally {
    print('2. Closing config reader (ALWAYS runs!).');
  }
}

void main() {
  print(readConfig('abc'));
}
```

### Output
```txt
1. Opening config reader...
2. Closing config reader (ALWAYS runs!).
Bad number text: Invalid radix-10 number
```

Notice the order! Even when returning `'Bad number text...'`, `finally` printed `2. Closing config reader` **before** control returned to `main()`.

---

# 3. `rethrow` vs `throw e` (Critical Debugging Rule!)

## Why Do We Need `rethrow`?

Suppose a helper function catches an error to log it, then passes the error upward so the caller knows the request failed:
- Writing **`throw e;`** **overwrites the StackTrace**, making crash reports point to the `catch` block instead of the real buggy line!
- Writing **`rethrow;`** passes the exact same error upward **while keeping the original crash line untouched**!

```dart
void step3DeepFailure() {
  throw const FormatException('Bad token on line 1'); // Real origin!
}

void step2Wrapper({required bool useRethrow}) {
  try {
    step3DeepFailure();
  } catch (e) {
    print('[Log] Saw error inside wrapper');
    if (useRethrow) {
      rethrow; // Keeps step3DeepFailure in StackTrace!
    } else {
      throw e; // Erases step3DeepFailure from StackTrace!
    }
  }
}

void main() {
  try {
    step2Wrapper(useRethrow: true);
  } catch (e, s) {
    print('Caller sees origin:\n${s.toString().split('\n').take(2).join('\n')}');
  }
}
```

### Sample stack trace

File paths, line numbers and extra frames depend on the runtime. Check that the first failing function is step3DeepFailure and that the wrapper preserves the origin.

```txt
[Log] Saw error inside wrapper
Caller sees origin:
#0      step3DeepFailure (file:...)
#1      step2Wrapper (file:...)
```

---

# 4. Writing Custom Domain Exceptions

Never write `throw 'Not enough balance';` (raw Strings don't match typed `on` blocks!). Define clean, readable `implements Exception` classes:

```dart
class InsufficientBalanceException implements Exception {
  final double currentBalance;
  final double requestedAmount;

  const InsufficientBalanceException(this.currentBalance, this.requestedAmount);

  @override
  String toString() =>
      'InsufficientBalanceException: tried ₹$requestedAmount with only ₹$currentBalance available';
}

void withdraw(double balance, double amount) {
  if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'Must exceed 0');
  if (amount > balance) throw InsufficientBalanceException(balance, amount);
  print('Withdrew ₹$amount. Remaining: ₹${balance - amount}');
}

void main() {
  try {
    withdraw(500, 750);
  } on InsufficientBalanceException catch (e) {
    print('Notify user -> Need ₹${e.requestedAmount - e.currentBalance} more.');
  }
}
```

### Output
```txt
Notify user -> Need ₹250.0 more.
```

---

# 5. Assertions (`assert()`) — Debug-Time Only!

**Simple Meaning:** `assert(condition, message)` is an internal sanity check for **developers during testing**. When running in **production release builds**, Dart removes every `assert(...)` line completely for maximum speed!

```dart
double averageMarks(List<int> marks) {
  assert(marks.isNotEmpty, 'Caller bug: never pass empty marks to averageMarks()');
  return marks.fold<int>(0, (sum, m) => sum + m) / marks.length;
}
```

> [!CAUTION]
> **NEVER validate user input or server APIs with `assert()`!** Since release builds strip `assert`, invalid user input would slip straight past unchecked in production. Use `if (...) throw ArgumentError(...)` or return `Result` instead.

---

# 6. Modern Alternative: `sealed class Result<T>` (No Hidden Surprises!)

## Why Do Modern Dart Apps Prefer `Result<T>` Over `throw` for Expected Failures?

When a function throws an exception, Dart's function signature (`User parseUser(String json)`) gives **zero clue** that callers must wrap it in `try/catch`. Returning a **`sealed class Result<T>`** forces the caller to handle both `Ok` and `Err` cleanly at compile time:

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
  if (b == 0) return const Err('Division by zero is not allowed');
  return Ok(a / b);
}

void main() {
  for (final pair in [(10.0, 2.0), (10.0, 0.0)]) {
    final outcome = divideSafely(pair.$1, pair.$2);
    final text = switch (outcome) {
      Ok(:final value) => 'Answer: $value',
      Err(:final message) => 'Error handled cleanly: $message',
    };
    print(text);
  }
}
```

### Output
```txt
Answer: 5.0
Error handled cleanly: Division by zero is not allowed
```

---

# 7. Common Beginner Mistakes

1. **Swallowing failures silently (`catch (_) {}`)**: The bug disappears from logs while users stare at broken screens. Always log or display recovery UI.
2. **Putting general `catch (e)` ABOVE `on SpecificException`**: Put specific handlers first, general `catch (e)` last.
3. **Writing `throw e;` instead of `rethrow;`**: Destroys the original source line in stack traces.
4. **Validating user input with `assert()`**: Disappears in production AOT builds!

---

# 8. Practice Tasks

1. **JSON Decoder Wrapper**: Write `Result<Map<String, Object?>> safeJson(String raw)` catching `FormatException` cleanly and returning `Ok` or `Err`.
2. **Custom Auth Exceptions**: Build `sealed class AuthFailure implements Exception` (`WrongPassword`, `AccountLocked`) and match them using `on`.
3. **Dry Run `finally`**: Trace what prints if `try` returns `'OK'` inside a function that also has a `finally { print('Cleanup'); }` block.

<details>
<summary>View Sample Solution (Task 1 & 2)</summary>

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

Result<Map<String, Object?>> safeJson(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, Object?>) return Ok(decoded);
    return const Err('Expected a JSON object');
  } on FormatException catch (e) {
    return Err('Malformed JSON: ${e.message}');
  }
}

void main() {
  print(switch (safeJson('{"status": 200}')) {
    Ok(:final value) => 'Success: $value',
    Err(:final error) => 'Failed: $error',
  });
  print(switch (safeJson('{broken')) {
    Ok(:final value) => 'Success: $value',
    Err(:final error) => 'Failed: $error',
  });
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
Success: {status: 200}
Failed: Malformed JSON: Unexpected character
```

</details>

---

# 9. Quick Check & Interview Questions

<details>
<summary>1. What is the conceptual difference between Exception and Error in Dart?</summary>

An `Exception` represents an expected runtime failure external to your code's correctness (network dropout, malformed text) that callers should `catch` and recover from. An `Error` (`RangeError`, `StateError`) signals a developer bug violating logic assumptions that should be fixed rather than silently caught.

</details>

<details>
<summary>2. Why should you always write rethrow instead of throw e inside a catch block?</summary>

`rethrow` re-emits the exception while keeping its original `StackTrace` intact so developers know exact crash origins. `throw e` replaces the stack trace origin with the `catch` line itself.

</details>

<details>
<summary>3. When is assert() stripped by Dart, and why does that matter?</summary>

Assertions run in debug/JIT development mode (or with `--enable-asserts`) and are stripped completely from production AOT release builds. Never use `assert` to validate untrusted user or network input!

</details>

---

# 10. Quick Revision & Final Summary

```txt
Exception vs Error → recover from Exception / fix bug for Error
on X catch (e, s)  → catch specific failure + read error & StackTrace
rethrow            → pass error upward without erasing original StackTrace
finally            → runs unconditionally even after `return`
sealed Result<T>   → forces caller to handle Ok & Err cleanly at compile time
```

---

⬅️ [Previous: Module 06 - Advanced Language Features](../06-Advanced_Language_Features/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 08 - Asynchronous Programming](../08-Asynchronous_Programming/Readme.md) ➡️
