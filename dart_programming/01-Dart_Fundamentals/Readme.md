# Module 01: Dart Fundamentals

## Topics Covered

```txt
What is Dart and why do we learn it?
How Dart executes code (JIT vs AOT vs Web)
Program entry point: void main() and List<String> args
Comments (//, /* */, /// doc comments)
Variables & Memory Boxes (var, explicit types, dynamic, Object, Object?)
Immutability (final vs const vs late)
Built-in Data Types (int, double, num, String, bool, Runes)
String features (interpolation, multiline, raw strings r'...')
Type conversion (parse vs tryParse vs toStringAsFixed) & Type checks (is, is!, as)
All Operators step-by-step (Arithmetic, ~/ vs /, %, ++i vs i++, Relational, Logical, Cascade ..)
Console Input & Output (print, stdout.write, stdin.readLineSync)
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. What is Dart & Why Do We Use It?

## Simple Meaning

**Dart** is a clean, modern, strongly typed programming language developed by Google. You write your logic once in clear, readable code, and Dart compiles it to run natively on **phones, desktops, web browsers, and backend servers**.

```txt
Dart = Clean Syntax (like Java / C# / TypeScript)
     + Native Speed (compiles straight to machine code)
     + Sound Null Safety (catches null crashes BEFORE you run the app)
```

## Real-Life Analogy

Imagine translating an instruction manual:
- Some languages force you to write different manuals for Android phones, iPhones, laptops, and websites.
- Dart lets you write **one single manual** and uses specialized compilers to publish native editions everywhere—while still giving you a fast instant-preview mode during editing.

---

# 2. How Dart Runs Your Code (JIT vs AOT)

Computers do not execute plain English or raw `.dart` text files directly; they understand binary machine code (`0`s and `1`s) or browser code. Dart solves both **fast coding** and **fast production apps** by offering two compilation engines:

```mermaid
flowchart LR
    Src["Your Code (main.dart)"] --> Mode{"Which Mode?"}
    Mode -->|"Coding / Testing (dart run / Hot Reload)"| JIT["Dart VM + JIT Compiler (Sub-second edits)"]
    Mode -->|"Mobile / Server Release (dart compile exe)"| AOT["AOT Compiler -> Native Machine Code (ARM64 / x64)"]
    Mode -->|"Web Browser (dart compile js / wasm)"| Web["JavaScript / WasmGC Bundle"]
```

| Mode | Full Form | When Used | Why It Matters |
| --- | --- | --- | --- |
| **JIT** | Just-In-Time | While coding & debugging | Compiles lines on the fly so changes appear in under 1 second (**Hot Reload**) |
| **AOT** | Ahead-Of-Time | Final production release | Pre-compiles everything before launch so the app starts fast and runs smoothly |

---

# 3. Your First Dart Program (`void main()`)

## Simple Meaning

Every house has a **front door**. In Dart, `main()` is the front door where the Dart VM always begins reading your program.

```dart
void main() {
  print('Hello, Dart!');
}
```

### Output
```txt
Hello, Dart!
```

### Line-by-Line Explanation

| Token | Name | Plain-English Meaning |
| --- | --- | --- |
| `void` | Return type | Tells Dart: "This function does work, and sends **no value** back when done." |
| `main` | Function name | Mandatory entry-point name the Dart runtime looks for first. |
| `()` | Parameter list | Holds inputs passed to the function (empty here). |
| `{ ... }` | Function body | Curly braces wrap every instruction belonging to `main`. |
| `print(...)` | Built-in helper | Prints text to the terminal and jumps to a new line. |
| `;` | Semicolon | Marks the end of an instruction (just like a period `.` ends a sentence). |

## 3.1 Receiving Command-Line Arguments (`List<String> args`)

When building terminal tools, users can type extra words after your command (e.g., `dart run hello.dart Javid Release`). Dart passes those words into `args`:

```dart
void main(List<String> args) {
  print('Total inputs: ${args.length}');
  if (args.isNotEmpty) {
    print('First argument: ${args[0]}');
  }
}
```

### Output (when run with `dart run hello.dart Javid`)
```txt
Total inputs: 1
First argument: Javid
```

> [!WARNING]
> **What happens if `main` is missing?**
> Dart refuses to start the program and reports `NoSuchMethodError` / missing entry point. Every executable script must contain one top-level `main()`.

---

# 4. Comments (`//`, `/* */`, `///`)

## Why Do We Need Comments?

Comments are ignored by the computer when running the program. They exist purely for **humans** (and documentation tools) reading the code 6 months later.

| Syntax | Type | Best Used For |
| --- | --- | --- |
| `// note` | Single-line comment | Explaining **why** a non-obvious line exists |
| `/* note */` | Multi-line comment | Commenting out a multi-line block while testing (supports nesting in Dart!) |
| `/// note` | Documentation comment | Describing public classes & functions (`dart doc` turns these into HTML docs!) |

```dart
/// Calculates final price after applying [discountPercent].
/// Note: [discountPercent] should be between 0 and 100.
double finalPrice(double price, double discountPercent) {
  // Convert percentage (e.g. 20) into multiplier (0.80)
  final multiplier = 1 - (discountPercent / 100);
  return price * multiplier;
}

void main() {
  print(finalPrice(500, 20));
}
```

### Output
```txt
400.0
```

---

# 5. Variables: Storing Data Safely

## Simple Meaning & Analogy

Think of a **variable** as a labeled storage box in memory:
- The **label** is the variable name (`age`, `studentName`).
- The **box shape** is the data type (`int` box only fits whole numbers, `String` box only fits text).

## 5.1 Explicit Type Declaration

```dart
void main() {
  String studentName = 'Aarav';
  int age = 21;
  double marks = 88.5;
  bool isPassed = true;

  print('Name: $studentName');
  print('Age: $age | Marks: $marks | Passed: $isPassed');
}
```

### Output
```txt
Name: Aarav
Age: 21 | Marks: 88.5 | Passed: true
```

## 5.2 `var` (Type Inference — NOT Untyped!)

**Simple Meaning:** Instead of typing `String` on both left and right (`String city = 'Chennai';`), write `var` and let Dart **look at the right side** and figure out the type automatically.

```dart
void main() {
  var city = 'Vijayawada'; // Dart permanently locks `city` as String
  var score = 100;         // Dart permanently locks `score` as int

  city = 'Hyderabad';      // OK: still a String
  // city = 999;           // COMPILE ERROR: A value of type 'int' can't be assigned to 'String'

  print('$city -> $score');
}
```

### Output
```txt
Hyderabad -> 100
```

> [!IMPORTANT]
> With `var city = 'Paris';`, Dart infers String from the initializer. Assigning an integer later fails analysis. A declaration like `var value;` without an initializer has type dynamic. See [Dart variables](https://dart.dev/language/variables).

## 5.3 `dynamic` vs `Object` vs `Object?`

What if a box genuinely needs to hold a `String` first and an `int` later? Dart offers two ways—one **dangerous** and one **safe**:

| Keyword | Can Change Type? | Checks Methods Before Run? | Safe for Beginners? |
| --- | --- | --- | --- |
| `dynamic` | Yes | **No** (can crash at runtime!) | Avoid except JSON maps |
| `Object?` | Yes | **Yes** (must check `if (x is String)` first) | **Yes (Preferred)** |

```dart
void main() {
  dynamic looseBox = 'Hello';
  looseBox = 42;
  print(looseBox);
  // looseBox.toUpperCase(); // Compiles, then CRASHES at runtime! (int has no toUpperCase)

  Object? safeBox = 'Dart';
  // print(safeBox.length);  // Compile ERROR: compiler protects you!
  if (safeBox is String) {
    print('Length safely checked: ${safeBox.length}');
  }
}
```

### Output
```txt
42
Length safely checked: 4
```

---

# 6. Constants & Single-Assignment (`final` vs `const` vs `late`)

## Why Do We Need `final` and `const`?

If a variable like `userId` or `taxRate` should never accidentally change halfway through a function, locking it prevents bugs and helps Dart optimize memory.

| Keyword | Can Reassign? | Known When? | Best Analogy |
| --- | --- | --- | --- |
| **`var` / Type** | **Yes** | Runtime | Pencil notes (can erase & rewrite) |
| **`final`** | **No** | **Runtime** (first time line runs) | Ink receipt printed at checkout (fixed once created) |
| **`const`** | **No** | **Compile time** (hardcoded forever) | Engraved metal plaque (fixed before program even starts) |
| **`late`** | Yes (or 1x if `late final`) | Lazy with initializer | Without one, assign before reading |

## 6.1 Side-by-Side Example

```dart
void main() {
  final DateTime openedAt = DateTime.now(); // Valid: clock time only known at runtime
  // const badTime = DateTime.now();        // Compile ERROR: clock time isn't constant!

  const double pi = 3.14159;                // Known before running -> valid `const`

  print('Read the clock: ${openedAt.year > 0}, pi: $pi');
  // Memory Canonicalization Proof:
  const listA = [1, 2];
  const listB = [1, 2];
  print('const shares memory? ${identical(listA, listB)}'); // true!

  final listC = [1, 2];
  listC.add(3); // Works! `final` locks the variable box, NOT the list contents
  print('Modified final list: $listC');
}
```

### Output
```txt
Read the clock: true, pi: 3.14159
const shares memory? true
Modified final list: [1, 2, 3]
```

> [!WARNING]
> Notice `final listC = [1, 2];` still allows `listC.add(3)`, whereas `listC = [9, 9];` is illegal. Meanwhile `listA.add(3)` on a `const` list crashes at runtime because `const` makes **both** the variable and its contents frozen forever!

## 6.2 Understanding `late`

Without an initializer, assign a value before reading. With an initializer such as `late final String label = buildLabel();`, Dart defers that call until the first read. Use ordinary initialization when possible.

```dart
void main() {
  late String course; // Not ready yet

  // ... load config ...
  course = 'Dart'; // Assigned before first read
  print('Course: $course');
}
```

### Output
```txt
Course: Dart
```

---

# 7. Built-In Data Types Unpacked

Everything in Dart is an **object** (meaning numbers, text, and booleans even have methods like `.toUpperCase()` or `.isEven`).

| Type | What It Stores | Key Examples | Handy Built-In Properties |
| --- | --- | --- | --- |
| `int` | Whole numbers (no decimal) | `0`, `-42`, `0xFF` (255) | `.isEven`, `.isOdd`, `.abs()` |
| `double` | Decimal numbers | `3.14`, `99.0`, `1.5e2` (150.0) | `.round()`, `.floor()`, `.toStringAsFixed(2)` |
| `num` | Parent of `int` & `double` | Holds either `10` or `10.5` | Common when parsing JSON numbers |
| `String` | Text sequences | `'Hi'`, `"Dart"` | `.length`, `.trim()`, `.contains()` |
| `bool` | Strictly `true` or `false` | `true`, `false` | Used in `if` and `while` |
| `Runes` | Unicode UTF-32 code points | `'🚀'.runes` | Safe handling of multi-byte emojis |

## 7.1 Strings: Interpolation, Multi-Line & Raw Strings

```dart
void main() {
  final item = 'Pen';
  final qty = 4;
  final unitPrice = 12.5;

  // 1. Interpolation: $name for single variable, ${...} for math/expressions
  print('$qty x $item = ₹${qty * unitPrice}');

  // 2. Multi-line string (keeps line breaks exactly as written)
  const address = '''
Line 1: Tech Park
Line 2: Bengaluru''';
  print(address);

  // 3. Raw string r'...' treats \ literally (essential for Windows paths & RegExp!)
  const folder = r'C:\Users\Javid\dart_notes';
  print('Folder path: $folder');
}
```

### Output
```txt
4 x Pen = ₹50.0
Line 1: Tech Park
Line 2: Bengaluru
Folder path: C:\Users\Javid\dart_notes
```

---

# 8. Converting & Checking Types

Unlike JavaScript (`'5' + 2 == '52'`), Dart refuses to guess conversions silently. You convert explicitly:

```dart
void main() {
  // 1. Safe parsing (tryParse returns null instead of crashing on bad text!)
  final int validAge = int.parse('25');
  final int? badInput = int.tryParse('twenty');
  final double price = double.tryParse('49.95') ?? 0.0;

  // 2. Number to String
  final String formatted = price.toStringAsFixed(1); // Rounds to 1 decimal

  print('age=$validAge | bad=$badInput | formatted=$formatted');
}
```

### Output
```txt
age=25 | bad=null | formatted=50.0
```

## 8.1 Type Check Operators (`is`, `is!`, `as`)

| Operator | Purpose | Example | Safe? |
| --- | --- | --- | --- |
| `is` | Checks type AND upgrades variable automatically | `if (x is String) print(x.length);` | **Yes** |
| `is!` | Checks "is NOT of type" | `if (x is! int) return;` | **Yes** |
| `as` | Forces type cast (throws `TypeError` if wrong) | `final n = x as int;` | Only when 100% certain |

---

# 9. Every Dart Operator Explained Step-by-Step

## 9.1 Arithmetic & Truncating Division (`/` vs `~/`)

[Open the division workshop with tested examples and ten exercises](lessons/09-arithmetic-division-and-modulo.md).

Beginners frequently mix up `/` and `~/`:

```dart
void main() {
  print('10 + 3  = ${10 + 3}');
  print('10 - 3  = ${10 - 3}');
  print('10 * 3  = ${10 * 3}');
  print('10 / 3  = ${10 / 3}');   // Normal division ALWAYS returns double!
  print('10 ~/ 3 = ${10 ~/ 3}');  // Integer division chops off decimal part -> int
  print('10 % 3  = ${10 % 3}');   // Remainder after dividing 10 by 3
}
```

### Output
```txt
10 + 3  = 13
10 - 3  = 7
10 * 3  = 30
10 / 3  = 3.3333333333333335
10 ~/ 3 = 3
10 % 3  = 1
```

## 9.2 Prefix (`++x`) vs Postfix (`x++`) — Dry-Run Trace

| Expression | Step 1 | Step 2 | Value Returned |
| --- | --- | --- | --- |
| `b = ++a` (Prefix) | Increment `a` first (`a = 5 -> 6`) | Return new `a` (`6`) | `6` |
| `b = a++` (Postfix) | Read old `a` first (`5`) | Increment `a` afterward (`5 -> 6`) | `5` |

```dart
void main() {
  int a = 5;
  int prefixVal = ++a; // a becomes 6 first, prefixVal gets 6
  int b = 5;
  int postfixVal = b++; // postfixVal gets 5 first, then b becomes 6

  print('prefix: val=$prefixVal, a=$a');
  print('postfix: val=$postfixVal, b=$b');
}
```

### Output
```txt
prefix: val=6, a=6
postfix: val=5, b=6
```

## 9.3 Relational, Logical & Short-Circuit Evaluation

- **Relational**: `==`, `!=`, `>`, `<`, `>=`, `<=` (Note: `==` checks **content equality** on numbers, Strings, and Records!).
- **Logical**:
  - `!flag` (flips `true <-> false`)
  - `condA && condB` (AND: stops immediately if `condA` is `false` — called **short-circuiting**!)
  - `condA || condB` (OR: stops immediately if `condA` is `true`)

```dart
void main(List<String> args) {
  final String? name = args.isEmpty ? null : args.first;
  // Without arguments, the first condition is false and the second is skipped.
  if (name != null && name.isNotEmpty) {
    print('Hi $name');
  } else {
    print('Name is empty or null');
  }
}
```

### Output
```txt
Name is empty or null
```

## 9.4 Compound Assignment, Null-Aware (`??`, `??=`) & Cascade (`..`)

**Simple Meaning of Cascade (`..`):** Instead of repeating an object's variable name on 4 consecutive lines (`cart.add(...); cart.add(...);`), `..` runs each call on the **same object** cleanly:

```dart
class Profile {
  String name = '';
  int level = 1;
  void show() => print('Player: $name (Lv.$level)');
}

void main() {
  final player = Profile()
    ..name = 'Meera'
    ..level = 5
    ..show(); // Still returns the Profile object itself!

  String? nickname;
  nickname ??= 'Rookie'; // Assigns ONLY because nickname is null right now
  print('Nickname: $nickname | Parent check: ${player.name}');
}
```

### Output
```txt
Player: Meera (Lv.5)
Nickname: Rookie | Parent check: Meera
```

---

# 10. Console Input & Output (`dart:io`)

Use `stdout.write()` when you want the prompt and user's typing on the **same line**:

```dart
import 'dart:io';

void main() {
  stdout.write('Enter your name: ');
  final String? typed = stdin.readLineSync(); // Returns null if stream hits EOF
  final String cleanName = (typed ?? '').trim().isEmpty ? 'Learner' : typed!.trim();
  print('Welcome to Complete Dart, $cleanName!');
}
```

---

# 11. Complete Mini-Program: Time & Billing Summary

```dart
void main() {
  const int totalSeconds = 3725;
  final int hours = totalSeconds ~/ 3600;
  final int remainingAfterHours = totalSeconds % 3600;
  final int minutes = remainingAfterHours ~/ 60;
  final int seconds = remainingAfterHours % 60;

  print('$totalSeconds seconds = ${hours}h ${minutes}m ${seconds}s');
}
```

### Output
```txt
3725 seconds = 1h 2m 5s
```

### Step-by-Step Dry Run
1. `3725 ~/ 3600` = `1` full hour (leftover `% 3600` = `125` seconds).
2. `125 ~/ 60` = `2` full minutes (leftover `% 60` = `5` seconds).
3. Final formatted result prints `1h 2m 5s`.

---

# 12. Common Beginner Mistakes

| Mistake | Why It Breaks | Correct Fix |
| --- | --- | --- |
| `var x = 10; x = 'ten';` | `var` permanently locked `x` as `int` | Keep types consistent or use `Object?` |
| `if (count)` or `if (text)` | Dart conditions require strictly `bool` | Write `if (count > 0)` or `if (text.isNotEmpty)` |
| `int n = int.parse(raw);` | Crashes with `FormatException` on `'abc'` | Use `int.tryParse(raw) ?? 0` |
| `int half = 10 / 2;` | `/` returns `double` (`5.0`), cannot fit in `int` | Use `10 ~/ 2` for integer division or change type to `double` |

---

# 13. Practice Tasks

1. **BMI Calculator**: Store weight (`68.5`) and height (`1.75`), calculate `weight / (height * height)`, and print the result formatted to 2 decimal places.
2. **Even/Odd & Digit Split**: Given a 3-digit integer (`482`), use `~/` and `%` to print hundreds (`4`), tens (`8`), and ones (`2`) separately.
3. **Null-Aware Config**: Start with `String? theme;` and assign `'light'` only if null using `??=`, then print its `.toUpperCase()`.
4. **Cascade Card**: Create a `Note` class with `title`, `body`, `printSummary()` and initialize/display it in one cascade chain.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
void main() {
  // Task 1: BMI
  const double weightKg = 68.5;
  const double heightM = 1.75;
  final double bmi = weightKg / (heightM * heightM);
  print('BMI = ${bmi.toStringAsFixed(2)}');

  // Task 2: Digit splitting using ~/ and %
  const int numVal = 482;
  final int hundreds = numVal ~/ 100;
  final int tens = (numVal ~/ 10) % 10;
  final int ones = numVal % 10;
  print('Digits of $numVal -> $hundreds, $tens, $ones');
}
```

</details>

---

# 14. Quick Check & Interview Questions

<details>
<summary>1. What is the difference between final and const?</summary>

`final` can only be set once, and its value can come from runtime calculations (`DateTime.now()`). `const` must be known at compile time before the app runs, is deeply immutable (even lists inside cannot be modified), and shares a single canonical instance in memory.

</details>

<details>
<summary>2. Why should beginners avoid dynamic unless necessary?</summary>

`dynamic` turns off compile-time method and type checking. Typos or mismatched types compile silently and crash at runtime with `NoSuchMethodError`. Using `Object?` with `is` type checks gives flexibility with full compile-time safety.

</details>

<details>
<summary>3. Why does 10 / 2 fail to assign to an int variable?</summary>

In Dart, `/` always performs floating-point division and returns a `double` (`5.0`). Use the truncating integer division operator `~/` (`10 ~/ 2 == 5`) whenever an `int` quotient is needed.

</details>

---

# 15. Quick Revision & Final Summary

```txt
main()             → starting door of every Dart program
var / final / const→ inferred mutable / runtime single-set / compile-time frozen
Object? over dynamic→ keeps compiler safety while checking runtime types via `is`
/ vs ~/            → double division vs whole-number integer division
tryParse ?? 0      → safe string-to-number conversion without crashes
.. (cascade)       → call multiple methods/fields on one object cleanly
```

---

🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 02 - Control Flow & Loops](../02-Control_Flow_and_Loops/Readme.md) ➡️
