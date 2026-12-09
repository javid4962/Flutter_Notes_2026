# Module 01: Dart Fundamentals

## Topics Covered

```txt
What is Dart and why it powers Flutter, CLI, Web & Backend
Program entry point: void main() and List<String> args
Compilation pipeline: JIT (Hot Reload) vs AOT (Native Release)
Comments (//, /* */, /// dartdoc)
Variables & Mutability (var, dynamic, Object, Object?, final, const, late)
Built-in Data Types (int, double, num, String, bool, Runes, Symbol)
String interpolation, multi-line strings & raw strings
Type checking & conversion (runtimeType, is, is!, as, parse, tryParse)
All Operators (arithmetic, relational, logical, bitwise, ternary, type-test, cascade ..)
Console Input & Output (print, stdout, stdin)
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

**Dart** is a strongly typed, object-oriented, class-based programming language created by Google. It compiles to **fast native ARM/x64 machine code** (for mobile/desktop/CLI), **JavaScript / WebAssembly** (for the web), and runs on a **JIT VM** during development so changes appear almost instantly.

In simple words:

```txt
Dart = Clean syntax like Java / C# / TypeScript
     + Fast native performance + Instant developer reload
     + Sound null safety built directly into the compiler
```

---

# 2. How Dart Runs Code (JIT vs AOT Pipeline)

One of Dart's superpowers is supporting **two compilation modes** from the exact same source code:

```mermaid
flowchart LR
    Src["Dart Source Code (.dart)"] --> Mode{"Build Mode?"}
    Mode -->|"Development (dart run / Hot Reload)"| JIT["Dart VM + JIT Compiler (Sub-second reload)"]
    Mode -->|"Mobile / Desktop Release (dart compile exe)"| AOT["AOT Native Machine Code (ARM64 / x64)"]
    Mode -->|"Web Release (dart compile js / wasm)"| Web["JavaScript / WasmGC Bundle"]
```

| Mode | Full Name | When Used | Key Benefit |
| --- | --- | --- | --- |
| **JIT** | Just-In-Time | While coding (`dart run`, Flutter debug) | Instant feedback & Stateful Hot Reload |
| **AOT** | Ahead-Of-Time | Production apps (`dart compile exe`, release builds) | Fast startup, predictable speed, zero JIT warmup |

---

# 3. Program Structure & `main()`

Every Dart program begins executing inside the top-level `main()` function.

```dart
/// Program entry point with optional CLI arguments.
void main(List<String> args) {
  print('Hello, Dart!');
  print('Arguments count: ${args.length}');
}
```

### Understand Each Part

| Token | Meaning |
| --- | --- |
| `void` | Return type indicating `main` does not return a value to the caller |
| `main` | Reserved entry-point function name required by the Dart VM |
| `(List<String> args)` | Optional parameter receiving command-line arguments (`dart run bin/app.dart --fast`) |
| `{ ... }` | Function body block containing executable statements |
| `print(...)` | Built-in function that writes a line to standard output (`stdout`) |
| `;` | Semicolon terminating each statement (mandatory in Dart) |

> [!TIP]
> If you don't need command-line arguments, write `void main() { ... }`. Top-level statements *outside* functions (other than variable/function/class declarations) are not allowed in Dart.

---

# 4. Comments & Documentation Comments

| Syntax | Name | Purpose |
| --- | --- | --- |
| `// text` | Single-line comment | Quick notes explaining **why** a line exists |
| `/* text */` | Multi-line block comment | Temporarily commenting out blocks (supports nesting in Dart!) |
| `/// text` | Documentation comment | Generates HTML API docs via `dart doc` and rich IDE hover tooltips |

```dart
/// Calculates the discounted price.
/// Throws an [ArgumentError] if [percent] is outside 0..100.
double applyDiscount(double price, double percent) {
  // Guard against invalid discount values
  if (percent < 0 || percent > 100) {
    throw ArgumentError('Percent must be 0..100');
  }
  return price * (1 - percent / 100);
}
```

---

# 5. Variables & Mutability (`var`, `final`, `const`, `late`, `dynamic`, `Object`)

## 5.1 Comparing Variable Declarations

| Keyword / Type | Can Reassign? | Type Checked At Compile Time? | Evaluated When? | Typical Use Case |
| --- | --- | --- | --- | --- |
| `var` | **Yes** | Yes (inferred once from initial value) | Runtime | Mutable local counter (`var count = 0;`) |
| Explicit (`int`, `String`) | **Yes** | Yes | Runtime | Clear public APIs & class fields |
| `final` | **No** (assigned once) | Yes | Runtime | User ID, timestamp, API response (`final now = DateTime.now();`) |
| `const` | **No** | Yes | **Compile time** | Fixed config, math constants (`const pi = 3.14159;`) |
| `late` | Yes (unless `late final`) | Yes | First read (lazy) | Variables initialized later, e.g. config loaded in `init()` |
| `Object` | Yes | Yes (must hold non-null object) | Runtime | Any non-null value while keeping type safety |
| `dynamic` | Yes | **No** (runtime checks only!) | Runtime | Decoding untyped JSON maps before casting (`Map<String, dynamic>`) |

## 5.2 Deep Dive: `var` vs `dynamic` vs `Object?`

```dart
void typeSafetyDemo() {
  var inferredName = 'Javid'; // Dart infers String permanently!
  // inferredName = 42;       // Compile ERROR: A value of type 'int' can't be assigned to 'String'

  dynamic flexible = 'Hello';
  flexible = 42;              // Allowed at compile time
  // flexible.toUpperCase();  // Compiles, then CRASHES at runtime (NoSuchMethodError on int!)

  Object? safeAny = 'Hello';
  // safeAny.toUpperCase();   // Compile ERROR: Object? doesn't have toUpperCase()
  if (safeAny is String) {
    print(safeAny.toUpperCase()); // Safe! Smart-promoted to String
  }
}
```

> [!WARNING]
> Beginners often confuse `var` with JavaScript's untyped `var`. In Dart, `var x = 10;` is **100% statically typed as `int`** — you can never assign `'abc'` to `x` later!

## 5.3 Deep Dive: `final` vs `const`

```dart
void finalVsConstDemo() {
  final currentTime = DateTime.now(); // Valid: DateTime.now() runs at runtime
  // const badTime = DateTime.now();  // Compile ERROR: not a compile-time constant

  const maxRetries = 3;               // Valid: literal known at compile time
  const a = [1, 2];
  const b = [1, 2];
  print(identical(a, b));             // true! Canonicalized to a single memory object

  final c = [1, 2];
  c.add(3);                           // Valid! final freezes the reference, NOT the List's contents
  // a.add(3);                        // Runtime ERROR: Unsupported operation: Cannot add to an unmodifiable list
}
```

---

# 6. Built-In Data Types

Everything in Dart is an **object** (even `int`, `bool`, and functions inherit from `Object`).

| Type | Stores | Range / Precision | Example |
| --- | --- | --- | --- |
| `int` | Whole integers | 64-bit signed on VM (`-2^63` to `2^63 - 1`) | `int score = 95; int hex = 0xFF;` |
| `double` | Decimal floating-point | 64-bit IEEE 754 | `double gpa = 9.4; double exp = 1.5e3;` |
| `num` | Supertype of both `int` and `double` | Either whole or decimal | `num anyNumber = 10; anyNumber = 10.5;` |
| `String` | UTF-16 text sequences | Immutable | `String title = 'Dart 3';` |
| `bool` | Truth values (`true` / `false`) | Strict boolean (no `1`/`0` truthiness!) | `bool isReady = true;` |
| `Runes` | UTF-32 Unicode code points | Handles multi-byte emojis cleanly | `Runes heart = Runes('\u2665');` |

## 6.1 Strings: Interpolation, Multi-Line & Raw Strings

```dart
void stringFeaturesDemo() {
  final item = 'Notebook';
  final qty = 3;
  final price = 45.0;

  // Interpolation: $identifier or ${expression}
  print('$qty x $item = ₹${qty * price}');

  // Multi-line string (preserves newlines)
  const bio = '''
Line 1: Pure Dart
Line 2: Cross-Platform
''';
  print(bio);

  // Raw string r'...' ignores escape sequences like \n or \$ (great for RegExp & Windows paths!)
  const winPath = r'C:\Users\Javid\notes\dart_01';
  print(winPath);
}
```

---

# 7. Type Checking & Type Conversion

## 7.1 Explicit String ↔ Number Conversion

Dart does **not** auto-coerce `'10' + 5`. Convert explicitly:

```dart
void conversionDemo() {
  int count = int.parse('42');          // 42 (throws FormatException on invalid text)
  double ratio = double.parse('3.14');  // 3.14
  int? maybe = int.tryParse('abc');     // null instead of throwing!

  String text = 100.toString();         // '100'
  String money = 19.987.toStringAsFixed(2); // '19.99'

  print('$count | $ratio | $maybe | $text | $money');
}
```

## 7.2 Type Test Operators (`is`, `is!`, `as`)

| Operator | Purpose | Example |
| --- | --- | --- |
| `is` | Checks type at runtime AND promotes variable in scope | `if (value is String) print(value.length);` |
| `is!` | Negated type check | `if (value is! int) return;` |
| `as` | Unsafe cast (throws `TypeError` if wrong) | `final n = value as int;` |

---

# 8. Complete Guide to Dart Operators

## 8.1 Arithmetic & Integer Division (`~/`)

| Operator | Meaning | Example (`a = 7, b = 2`) | Result |
| --- | --- | --- | --- |
| `+`, `-`, `*` | Add, subtract, multiply | `7 * 2` | `14` |
| `/` | Floating-point division | `7 / 2` | `3.5` (always returns `double`!) |
| `~/` | **Truncating integer division** | `7 ~/ 2` | `3` (returns `int`) |
| `%` | Remainder / Modulo | `7 % 2` | `1` |
| `++`, `--` | Prefix / Postfix increment & decrement | `++x`, `x--` | Adds/subtracts `1` |

## 8.2 Relational, Logical & Assignment Operators

- **Relational**: `==`, `!=`, `>`, `<`, `>=`, `<=` (Note: `==` checks structural/value equality in Dart strings, numbers, and records—NOT reference identity!).
- **Logical**: `!expr` (NOT), `&&` (short-circuit AND), `||` (short-circuit OR).
- **Compound Assignment**: `+=`, `-=`, `*=`, `/=`, `~/=`, `%=`, `??=` (assign only if `null`).

## 8.3 Conditional (`?:`), Null-Coalescing (`??`), and Cascade (`..`, `?..`)

The **Cascade operator (`..`)** lets you call multiple methods or set multiple properties on the **same object** cleanly:

```dart
class ReportBuilder {
  String title = '';
  final List<String> lines = [];
  void addLine(String line) => lines.add(line);
  void display() => print('[$title] -> ${lines.join(', ')}');
}

void cascadeDemo() {
  // Without cascade, you would repeat `report.` on every line.
  final report = ReportBuilder()
    ..title = 'Dart Summary'
    ..addLine('Variables')
    ..addLine('Operators')
    ..display();

  print('Built report with ${report.lines.length} lines.');
}
```

---

# 9. Console I/O (`dart:io` `stdin` & `stdout`)

While `print()` appends a newline, `dart:io` gives you inline prompts and keyboard input for CLI tools:

```dart
import 'dart:io';

void main() {
  stdout.write('Enter your name: ');
  final String? input = stdin.readLineSync();
  final String name = (input == null || input.trim().isEmpty) ? 'Guest' : input.trim();

  stdout.writeln('Welcome to Complete Dart, $name!');
}
```

---

# 10. Complete Runnable Example & Line-by-Line Explanation

```dart
void main(List<String> args) {
  const double taxRate = 0.18;
  final String customer = args.isNotEmpty ? args.first : 'Aarav';

  var subtotal = 0.0;
  final itemPrices = [499, 250];
  for (final price in itemPrices) {
    subtotal += price;
  }

  final int wholeTax = (subtotal * taxRate).round();
  final int packetsNeeded = 17 ~/ 5; // Integer division: 3 full packets of 5

  print('Customer : $customer');
  print('Subtotal : ₹${subtotal.toStringAsFixed(2)}');
  print('GST (18%): ₹$wholeTax');
  print('Full boxes: $packetsNeeded (leftover items: ${17 % 5})');
}
```

### Code Breakdown

| Line / Expression | Explanation |
| --- | --- |
| `const double taxRate = 0.18;` | Compile-time constant; cannot be modified at runtime |
| `args.isNotEmpty ? args.first : 'Aarav'` | Ternary expression falling back cleanly if no CLI arg is passed |
| `17 ~/ 5` vs `17 / 5` | `~/` performs integer floor division (`3`), whereas `/` returns `double` (`3.4`) |
| `${subtotal.toStringAsFixed(2)}` | Expression interpolation formatting decimal places |

---

# 11. Common Beginner Mistakes

1. **Expecting `var x = 5; x = 'hi';` to work**: Dart's `var` locks in `int` forever—use `dynamic` or `Object?` only when types truly vary.
2. **Checking truthiness like JavaScript (`if (name)` or `if (count)`)**: Fails to compile! Conditions in Dart must evaluate strictly to `bool` (`if (name.isNotEmpty)`, `if (count > 0)`).
3. **Using `int.parse(input)` on dirty user input**: Crashes with `FormatException`. Prefer `int.tryParse(input) ?? defaultValue`.
4. **Assuming `==` checks memory address like Java Strings**: In Dart, `'hi' == 'hi'` compares content; use `identical(a, b)` for reference identity.

---

# 12. Practice Tasks

1. **BMI Console Calculator**: Read weight (kg) and height (m) via `int.tryParse` / `double.tryParse`, compute `bmi = weight / (height * height)`, and print formatted output to 2 decimal places.
2. **Seconds Converter**: Given `3725` seconds, use `~/` and `%` to print `1h 2m 5s`.
3. **`final` vs `const` Experiment**: Create a `final` list and a `const` list, modify one, and check `identical()` on two identical `const` lists.
4. **Cascade Builder**: Refactor a multi-line object setup into a single cascade (`..`) chain.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
void main() {
  // Task 1: Safe BMI calculation
  const rawWeight = '68.5';
  const rawHeight = '1.75';
  final weight = double.tryParse(rawWeight) ?? 0;
  final height = double.tryParse(rawHeight) ?? 1;
  final bmi = weight / (height * height);
  print('BMI: ${bmi.toStringAsFixed(2)}');

  // Task 2: Seconds to h/m/s using ~/ and %
  const totalSeconds = 3725;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  print('${hours}h ${minutes}m ${seconds}s'); // 1h 2m 5s
}
```

</details>

---

# 13. Quick Check & Interview Questions

<details>
<summary>1. What is the difference between final and const in Dart?</summary>

`final` variables can only be assigned once, and their value can be computed at **runtime** (like `DateTime.now()`). `const` variables must be known at **compile time**, are deeply immutable, and identical `const` objects share the exact same memory instance (`canonicalized`).

</details>

<details>
<summary>2. Why is Object? safer than dynamic?</summary>

`dynamic` disables compile-time static method checking, allowing invalid calls like `(42 as dynamic).toUpperCase()` to compile and crash at runtime. `Object?` forces you to verify the type (`if (val is String)`) before calling `String` methods.

</details>

<details>
<summary>3. What does ~/ do vs / in Dart?</summary>

`/` always performs floating-point division and returns a `double` (`10 / 2 == 5.0`), whereas `~/` performs truncating integer division and returns an `int` (`7 ~/ 2 == 3`).

</details>

---

# 14. Quick Revision & Final Summary

```txt
main()           → entry point of every Dart program
var / final / const → inferred mutable / runtime single-assign / compile-time deep immutable
Object? > dynamic → prefer Object? + `is` checks over dynamic for type safety
~/ vs /          → integer floor division vs double division
.. (cascade)     → chain multiple property/method calls on the same target object
tryParse()       → safely parse user strings to int/double without crashing
```

---

🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 02 - Control Flow & Loops](../02-Control_Flow_and_Loops/Readme.md) ➡️
