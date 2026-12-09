# Module 03: Functions & Closures

## Topics Covered

```txt
Function anatomy, return types & top-level vs local functions
Positional, optional positional ([...]), and named ({...}) parameters
required vs default parameter values
Arrow functions (=>)
Functions as first-class objects & Function types (typedef)
Anonymous functions (lambdas) & tear-offs
Lexical scope & Closures (capturing outer state cleanly)
Higher-order functions (functions accepting/returning functions)
Recursion & base cases
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Functions let you package reusable logic under a clear name. In Dart, functions are **first-class objects** of type `Function` — meaning you can store them in variables, pass them as callbacks (like `onPressed`), and return them dynamically from other functions.

---

# 2. Function Anatomy & Parameter Types

```dart
ReturnType functionName(ParamType param1, {NamedType namedParam = defaultVal}) {
  return value;
}
```

Dart supports three clean parameter styles:

| Style | Syntax | Call Site Example | Best For |
| --- | --- | --- | --- |
| **Required Positional** | `int add(int a, int b)` | `add(2, 3)` | 1–2 obvious parameters |
| **Optional Positional** | `String log(String msg, [String level = 'INFO'])` | `log('Ready')` or `log('Oops', 'WARN')` | Small progressive defaults |
| **Named (`{}`)** | `void book({required String seat, bool meal = false})` | `book(seat: '12A', meal: true)` | 3+ parameters & readable call sites |

```dart
// 1. Arrow shorthand (only for a single expression!)
int multiply(int a, int b) => a * b;

// 2. Named parameters with required + default values
String createProfile({
  required String name,
  String role = 'Student',
  int? graduationYear, // Optional nullable parameter (defaults to null)
}) {
  final yearTag = graduationYear != null ? ' ($graduationYear)' : '';
  return '$name - $role$yearTag';
}

// 3. Optional positional parameters in [square brackets]
String formatHeading(String title, [int level = 1]) => '${'#' * level} $title';
```

> [!NOTE]
> You can combine required positional parameters *first* followed by `{named}` **or** `[optional positional]` parameters (`void fetch(String url, {int timeoutSec = 10})`), **but never both `{}` and `[]` in the same function**.

---

# 3. Lexical Scope & Closures (Visual Memory Model)

A **closure** is a function object that accesses variables from its surrounding lexical scope—even after the outer function has returned!

```mermaid
flowchart LR
    Call["makeCounter(start: 10) executes & finishes"] --> Heap["Captured Variable 'count = 10' stays alive on Heap"]
    ClosureA["inc() closure #1"] -->|"reads & mutates"| Heap
    Call2["makeCounter(start: 0)"] --> Heap2["Separate 'count = 0' on Heap"]
    ClosureB["inc() closure #2"] -->|"independent state"| Heap2
```

```dart
// Returns a Function that takes no arguments and returns an int
int Function() makeCounter({int start = 0}) {
  int count = start; // Captured by the inner anonymous function!
  return () {
    count++;
    return count;
  };
}

void main() {
  final counterA = makeCounter(start: 10);
  final counterB = makeCounter();

  print(counterA()); // 11
  print(counterA()); // 12
  print(counterB()); // 1 (independent closure state!)
}
```

### Why Closures Matter
- Event callbacks (`onClick: () => deleteItem(id)`) remember `id` automatically without creating extra helper classes.
- Factory/multiplier generators (`makeTaxCalculator(rate)`) encapsulate configuration cleanly.

---

# 4. First-Class Functions, `typedef`, & Higher-Order Functions

Because functions are objects, we can define readable aliases with `typedef`:

```dart
typedef PriceRule = double Function(double price);

double applyPricing(double originalPrice, PriceRule rule) {
  return rule(originalPrice);
}

// Higher-order function returning a custom rule
PriceRule discountBy(double percent) {
  return (price) => price * (1 - percent / 100);
}

void main() {
  final studentDiscount = discountBy(20); // 20% off
  print(applyPricing(500, studentDiscount)); // 400.0

  // Passing an inline anonymous function (lambda)
  print(applyPricing(500, (p) => p - 50));   // 450.0
}
```

---

# 5. Function Tear-Offs (Cleaner Callbacks)

When a lambda simply forwards its argument unchanged (`(x) => print(x)`), pass the function reference directly—this is called a **tear-off**:

```dart
void printBanner(String item) => print('*** $item ***');

void main() {
  const topics = ['Functions', 'Closures', 'Records'];

  // Verbose lambda:
  topics.forEach((t) => printBanner(t));

  // Idiomatic Dart tear-off (clean & linter-preferred):
  topics.forEach(printBanner);
}
```

---

# 6. Recursion & Guarding Base Cases

A recursive function calls itself on a **smaller subproblem** until reaching a **base case** (otherwise it crashes with `StackOverflowError`).

```dart
int factorial(int n) {
  if (n < 0) throw ArgumentError.value(n, 'n', 'Cannot be negative');
  if (n <= 1) return 1; // Base case!
  return n * factorial(n - 1);
}
```

> [!WARNING]
> Dart does **not** optimize tail recursion automatically across platforms. For very deep chains (e.g., 100,000 steps), prefer an iterative `for`/`while` loop to avoid overflowing the call stack.

---

# 7. Complete Runnable Example & Breakdown

```dart
typedef Validator = String? Function(String value);

Validator minLengthValidator(int min) {
  return (value) => value.trim().length < min
      ? 'Must be at least $min characters'
      : null;
}

List<String> runAllValidators(String input, List<Validator> rules) {
  final errors = <String>[];
  for (final rule in rules) {
    final result = rule(input);
    if (result != null) errors.add(result);
  }
  return errors;
}

void main() {
  final errors = runAllValidators('hi', [
    minLengthValidator(6),
    (v) => v.contains('@') ? null : 'Missing @ symbol',
  ]);
  print(errors); // [Must be at least 6 characters, Missing @ symbol]
}
```

### Code Breakdown

| Symbol | Role |
| --- | --- |
| `typedef Validator = ...` | Gives complex function signatures a clear, reusable name |
| `minLengthValidator(6)` | Higher-order closure capturing `min = 6` inside returned validation rule |
| `runAllValidators` | Composes both named closure validators and inline anonymous rules uniformly |

---

# 8. Common Beginner Mistakes

1. **Using `=>` with `{}` blocks**: Writing `int f() => { return 1; };` actually creates a `Set<int>` return bug or compile error! Arrow functions take a **single expression** without braces or `return`.
2. **Omitting return types (`foo(x) => x`)**: Defaults return type to `dynamic`, hiding bugs until runtime. Always annotate parameter and return types explicitly on named functions.
3. **Modifying default parameter values expecting mutable defaults**: Default parameter values (`[List items = const []]`) must be **compile-time constants**. Create mutable defaults inside the body via `items ??= []`.

---

# 9. Practice Tasks

1. **Multiplier Factory**: Write `int Function(int) makeMultiplier(int factor)` and build `doubleIt` and `tripleIt`.
2. **Named Parameter Invoice**: Write `printInvoice({required String item, int qty = 1, required double unitPrice, double taxRate = 0.18})`.
3. **Custom `myWhere` Filter**: Write a generic higher-order function `List<T> myWhere<T>(List<T> items, bool Function(T) test)` without calling `.where()`.
4. **Recursive Binary Search**: Implement `int binarySearch(List<int> sorted, int target, int low, int high)`.

<details>
<summary>View Sample Solution (Tasks 1 & 3)</summary>

```dart
int Function(int) makeMultiplier(int factor) => (n) => n * factor;

List<T> myWhere<T>(List<T> items, bool Function(T) test) {
  final matches = <T>[];
  for (final item in items) {
    if (test(item)) matches.add(item);
  }
  return matches;
}

void main() {
  final tripleIt = makeMultiplier(3);
  print(tripleIt(7)); // 21

  final evens = myWhere([1, 2, 3, 4, 5, 6], (n) => n.isEven);
  print(evens); // [2, 4, 6]
}
```

</details>

---

# 10. Quick Check & Interview Questions

<details>
<summary>1. What makes a closure different from a regular function?</summary>

A closure remembers and accesses variables from its enclosing lexical scope even after the outer function finishes executing—keeping that state privately encapsulated per closure instance.

</details>

<details>
<summary>2. Why can you NOT make a default parameter value a non-const List like void f([List<int> a = []])?</summary>

Dart requires default parameter values to be compile-time constants (`const []`) so every call without the argument doesn't allocate or silently share mutating lists across separate calls. Accept a nullable parameter (`List<int>? a`) and allocate `final list = a ?? [];` inside the body instead.

</details>

<details>
<summary>3. When should you use named parameters ({}) vs positional parameters?</summary>

Use positional parameters for 1–2 tightly coupled obvious arguments (like `max(a, b)`), and `{named}` parameters when there are multiple options, booleans, or optional flags whose meaning would be unclear at the call site (`sendEmail(to: '...', isHtml: true)`).

</details>

---

# 11. Quick Revision & Final Summary

```txt
=> arrow         → single expression only (no {} or return keyword)
{} vs []         → named optional parameters vs positional optional parameters
Closures         → inner functions capturing & persisting outer variables on the heap
typedef          → clean aliases for callback & strategy signatures
Tear-off         → pass `printItem` instead of `(x) => printItem(x)`
```

---

⬅️ [Previous: Module 02 - Control Flow & Loops](../02-Control_Flow_and_Loops/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 04 - Object-Oriented Programming](../04-Object_Oriented_Programming/Readme.md) ➡️
