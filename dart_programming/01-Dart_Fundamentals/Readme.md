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

Dart is a programming language. A program is a set of instructions. In a Flutter app, Dart can calculate a price, respond to a tap and describe what to draw. A **type** tells the analyzer what operations a value supports. For example, a string can be trimmed and an integer can be checked for evenness.

### Before your first program

1. Follow [SDK setup](../../01-Flutter_SDK_Setup/Readme.md). Flutter includes Dart.
2. Open a new terminal and run `dart --version`. If it cannot find Dart, check that the Flutter SDK's bin folder is on PATH and restart the terminal.
3. Create `hello.dart` in a practice folder, paste the program in section 3, save it and run `dart run hello.dart` from that folder. Change the message and run again.

Sound null safety catches many accidental uses of missing values. You can still trigger a runtime failure by asserting a null value is present or by reading an uninitialized late field.

## Real-Life Analogy

A compiler resembles a translator preparing a manual for different readers. You can share the rules for calculating an order total. Device access still depends on the target platform, just as a translated recipe can call for equipment unavailable in a particular kitchen.

---

# 2. How Dart Runs Your Code (JIT vs AOT)

During native development the Dart virtual machine can compile code as it runs. Ahead-of-time compilation prepares native code before launch. Web builds have their own compilation targets. Use Flutter build commands for Flutter apps and Dart commands for standalone programs.

```mermaid
flowchart LR
    Src["Your Code (main.dart)"] --> Mode{"Which Mode?"}
    Mode -->|"Coding / Testing (dart run / Hot Reload)"| JIT["Dart VM + JIT Compiler"]
    Mode -->|"Native Dart CLI (dart compile exe)"| AOT["AOT Compiler -> Native Machine Code (ARM64 / x64)"]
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
> The entry file needs a main function. Library files imported by that program can omit it. Every executable script must contain one top-level `main()`.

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

If a variable like `userId` or `taxRate` should never accidentally change halfway through a function, a single assignment lets the analyzer catch accidental reassignment.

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
| `Runes` | Unicode code points | `'🚀'.runes` | A displayed symbol can contain multiple code points |

A String’s length counts UTF-16 code units. The rocket emoji has two code units and one code point. A flag can contain two code points and still look like one symbol. For limits expressed in user-perceived characters, study [grapheme clusters](https://dart.dev/language/built-in-types#runes-and-grapheme-clusters).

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

This terminal example uses dart:io. Use a text field in a Flutter screen. Browser code cannot import dart:io.

Use `stdout.write()` when you want the prompt and user's typing on the **same line**:

```dart
import 'dart:io';

void main() {
  stdout.write('Enter your name: ');
  final String? typed = stdin.readLineSync(); // Returns null if stream hits EOF
  final trimmed = (typed ?? '').trim();
  final cleanName = trimmed.isEmpty ? 'Learner' : trimmed;
  print('Welcome to Complete Dart, $cleanName!');
}
```

### Output with piped input `  Ada  ` (the terminal does not echo piped input)
```txt
Enter your name: Welcome to Complete Dart, Ada!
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
| `int n = int.parse(raw);` | Crashes with `FormatException` on `'abc'` | Check the nullable result of `int.tryParse(raw)`. Default only if zero has the right meaning. |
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

### Output
```txt
BMI = 22.37
Digits of 482 -> 4, 8, 2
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
tryParse           → check for null before using the parsed number
.. (cascade)       → call multiple methods/fields on one object cleanly
```

---

🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 02 - Control Flow & Loops](../02-Control_Flow_and_Loops/Readme.md) ➡️


## Official reading

[Dart platforms](https://dart.dev/overview) · [Types](https://dart.dev/language/built-in-types) · [Null safety](https://dart.dev/null-safety/understanding-null-safety) · [Variables](https://dart.dev/language/variables) · [Execution log](../../docs/audit/DART_01_RUNS.md)
