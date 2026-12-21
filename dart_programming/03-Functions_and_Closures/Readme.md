# Module 03: Functions & Closures

## Topics Covered

```txt
What is a Function? (Recipe / Machine analogy)
Function anatomy (return type, name, parameters, body)
Arrow functions (=>) and when NOT to use them
All 3 Parameter Styles:
  - Required positional parameters
  - Optional positional parameters ([...])
  - Named parameters ({...}, required, default values)
Functions as First-Class Objects & typedef aliases
Anonymous functions (lambdas) & Tear-offs
Lexical Scope & Closures (step-by-step Heap memory diagram + trace)
Higher-Order Functions (building custom filter & pricing rules)
Recursion explained with Call-Stack trace
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction

## Simple Meaning

A **function** is a named, reusable block of code that takes **inputs** (parameters), performs **one clear job**, and optionally sends back an **output** (return value).

## Real-Life Analogy

Think of a **juice blender**:
- **Inputs (Parameters):** Mango + Milk (`fruit`, `liquid`)
- **Inside Body:** Blend for 30 seconds
- **Output (Return Value):** 1 Glass of Mango Shake (`String` / `Drink`)

Without functions, you would copy-paste the same 20 lines of code everywhere!

---

# 2. Anatomy of a Dart Function

```dart
int addNumbers(int a, int b) {
  return a + b;
}

void main() {
  final int total = addNumbers(12, 8);
  print('Sum = $total');
}
```

### Output
```txt
Sum = 20
```

### Line-by-Line Explanation

| Part | Meaning |
| --- | --- |
| `int` | **Return type**: promises callers this function always returns a whole number |
| `addNumbers` | **Function name** in `lowerCamelCase` |
| `(int a, int b)` | **Parameters**: input variables created for this call |
| `return a + b;` | Sends result back and immediately exits the function |

## 2.1 Arrow Functions (`=>`) — Single-Expression Shorthand

When a function has **just one single return expression**, replace `{ return ...; }` with `=>`:

```dart
// Long form:
int squareLong(int n) {
  return n * n;
}

// Short Arrow form (identical behavior!):
int square(int n) => n * n;

void main() {
  print(square(6));
}
```

### Output
```txt
36
```

> [!CAUTION]
> **What happens if you write `void f() => { print('hi'); };`?**
> In Dart, `=>` expects ONE expression—adding `{ ... }` turns it into a `Set` literal or syntax error! Never use `{}` with `=>`.

---

# 3. All 3 Parameter Styles Unpacked

Choosing clean parameter styles makes your code read like plain English.

| Style | Syntax | Call Site | Best For |
| --- | --- | --- | --- |
| **Required Positional** | `int add(int a, int b)` | `add(3, 5)` | 1–2 obvious inputs |
| **Optional Positional** | `String log(String msg, [String level = 'INFO'])` | `log('Hi')` or `log('Oops', 'ERR')` | Progressive optional defaults |
| **Named (`{}`)** | `void send({required String to, bool urgent = false})` | `send(to: 'a@b.com', urgent: true)` | 3+ parameters, booleans, & Flutter widgets |

## 3.1 Named Parameters (`{required ..., optional = default}`)

**Why do we need named parameters?** Compare these two calls:
- Positional: `createUser('Javid', true, false)` ← *What do `true` and `false` mean?! Impossible to guess!*
- Named: `createUser(name: 'Javid', isAdmin: true, sendWelcome: false)` ← *100% self-documenting!*

```dart
String createProfile({
  required String name, // Must ALWAYS be provided by caller
  String role = 'Student', // Has a default value if omitted
  int? batchYear, // Nullable: defaults to null if omitted
}) {
  final yearText = batchYear != null ? ' - Batch $batchYear' : '';
  return '$name ($role$yearText)';
}

void main() {
  print(createProfile(name: 'Diya'));
  print(createProfile(batchYear: 2026, name: 'Javid', role: 'Mentor'));
}
```

### Output
```txt
Diya (Student)
Javid (Mentor - Batch 2026)
```

Notice that callers can pass named arguments **in any order**!

## 3.2 Optional Positional Parameters (`[...]`)

```dart
String formatTag(String label, [String prefix = '#']) => '$prefix$label';

void main() {
  print(formatTag('dart'));
  print(formatTag('dart', '@'));
}
```

### Output
```txt
#dart
@dart
```

> [!NOTE]
> You may place required positional parameters *first* before `{named}` or `[optional]` (`void save(String id, {bool sync = true})`), **but never mix `{}` and `[]` in the same parameter list**.

---

# 4. First-Class Functions, `typedef`, & Anonymous Functions

In Dart, **functions are values**—just like `42` or `'hello'`. You can store a function inside a variable, put it in a `List`, or pass it into another function.

## 4.1 `typedef` (Giving Readable Names to Function Types)

Writing `double Function(double)` repeatedly gets noisy. Use `typedef`:

```dart
typedef PriceRule = double Function(double price);

double checkout(double original, PriceRule applyRule) {
  return applyRule(original);
}

void main() {
  // Anonymous function (lambda) stored in a variable
  final PriceRule flat50 = (double p) => p - 50;

  print('After flat ₹50: ${checkout(500, flat50)}');
  print('After 10% off: ${checkout(500, (p) => p * 0.9)}');
}
```

### Output
```txt
After flat ₹50: 450.0
After 10% off: 450.0
```

## 4.2 Function Tear-Offs

When an inline callback only forwards its argument directly (`(x) => printItem(x)`), drop the wrapper and pass `printItem` directly (**tear-off**):

```dart
void printTopic(String t) => print('-> $t');

void main() {
  const list = ['Functions', 'Closures'];
  list.forEach(printTopic); // Clean tear-off instead of `(x) => printTopic(x)`
}
```

### Output
```txt
-> Functions
-> Closures
```

---

# 5. Lexical Scope & Closures (Deep Explanation + Memory Trace)

## 5.1 Lexical Scope ("Where Can a Variable Be Seen?")

Variables created inside `{ ... }` live only inside those braces (and nested inner functions inside them):

```dart
void outer() {
  const outerSecret = 'Only inside outer & inner';
  void inner() {
    print(outerSecret); // Allowed! Inner sees outer variables
  }
  inner();
}
```

## 5.2 What Is a Closure?

**Simple Meaning:** Normally, a function's local variables vanish when the function finishes running. A **closure** is an inner function that **"packs a backpack"** containing outer local variables it references—so those variables **stay alive on the Heap** even after the outer function finishes!

```mermaid
flowchart LR
    CallA["makeCounter(start: 10) runs & returns"] --> HeapA["Heap Box A: count = 10 -> 11 -> 12"]
    FnA["counterA()"] -->|"reads & updates"| HeapA
    CallB["makeCounter(start: 0) runs & returns"] --> HeapB["Heap Box B: count = 0 -> 1"]
    FnB["counterB()"] -->|"completely separate!"| HeapB
```

```dart
int Function() makeCounter({int start = 0}) {
  int count = start; // Packed into the returned closure's backpack!

  return () {
    count++;
    return count;
  };
}

void main() {
  final counterA = makeCounter(start: 10);
  final counterB = makeCounter();

  print('A1: ${counterA()}');
  print('A2: ${counterA()}');
  print('B1: ${counterB()}');
  print('A3: ${counterA()}');
}
```

### Output
```txt
A1: 11
A2: 12
B1: 1
A3: 13
```

### Step-by-Step Trace
1. `makeCounter(start: 10)` creates `count = 10` inside Box A and returns the increment function. `makeCounter` finishes, **but Box A stays alive** because `counterA` references `count`.
2. `counterA()` increments Box A (`10 -> 11`), returning `11`.
3. `counterB = makeCounter()` creates a **brand-new** Box B (`count = 0`). Calling `counterB()` touches only Box B (`1`) without affecting `counterA`!

---

# 6. Higher-Order Functions (Building Your Own `.where`)

A **higher-order function** either accepts a function as a parameter or returns a function:

```dart
List<T> customFilter<T>(List<T> items, bool Function(T item) test) {
  final matches = <T>[];
  for (final item in items) {
    if (test(item)) matches.add(item);
  }
  return matches;
}

void main() {
  final nums = [10, 15, 22, 33, 40];
  final evens = customFilter(nums, (n) => n.isEven);
  final big = customFilter(nums, (n) => n >= 25);

  print('Evens: $evens');
  print('Big >= 25: $big');
}
```

### Output
```txt
Evens: [10, 22, 40]
Big >= 25: [33, 40]
```

---

# 7. Recursion & The Call Stack

**Simple Meaning:** A function solving a big problem by solving a slightly smaller copy of the **same** problem until hitting an easy **base case**.

```dart
int factorial(int n) {
  if (n < 0) throw ArgumentError.value(n, 'n', 'Must be >= 0');
  if (n <= 1) return 1; // BASE CASE: stops recursion!
  return n * factorial(n - 1);
}

void main() {
  print('4! = ${factorial(4)}');
}
```

### Output
```txt
4! = 24
```

### Call-Stack Unwind Trace
```txt
factorial(4) calls 4 * factorial(3)
  factorial(3) calls 3 * factorial(2)
    factorial(2) calls 2 * factorial(1)
      factorial(1) hits base case -> returns 1
    returns 2 * 1 = 2
  returns 3 * 2 = 6
returns 4 * 6 = 24
```

> [!WARNING]
> Every recursive step consumes Stack memory. If you forget the base case (or recurse 100,000 times), Dart crashes with `StackOverflowError`. For huge sequences, prefer a `for` or `while` loop.

---

# 8. Common Beginner Mistakes

1. **Omitting types (`add(a, b) => a + b;`)**: Infers `dynamic` parameters and return type, hiding bugs. Always annotate types explicitly!
2. **Expecting mutable default parameters (`void f([List<int> a = []])`)**: Default parameter values **must be compile-time `const`**. Use `[List<int>? a]` and `final list = a ?? [];` inside the body instead.
3. **Mutating a variable outside a `for` loop inside delayed callbacks (no closure isolation)**: Prefer `for (final item in items)` which creates a fresh binding per iteration cleanly in modern Dart.

---

# 9. Practice Tasks

1. **Multiplier Generator**: Write `int Function(int) makeMultiplier(int factor)` to create `triple = makeMultiplier(3)`.
2. **Receipt Printer**: Write `printReceipt({required String item, int qty = 1, required double unitPrice, double taxRate = 0.18})`.
3. **Custom `customMap<T, R>`**: Transform a `List<T>` into `List<R>` using a callback without calling `.map()`.

<details>
<summary>View Sample Solution (Tasks 1 & 3)</summary>

```dart
int Function(int) makeMultiplier(int factor) => (int n) => n * factor;

List<R> customMap<T, R>(List<T> items, R Function(T item) transform) {
  final result = <R>[];
  for (final item in items) {
    result.add(transform(item));
  }
  return result;
}

void main() {
  final triple = makeMultiplier(3);
  print(triple(8)); // 24

  final lengths = customMap(['Dart', 'Flutter', 'AI'], (s) => s.length);
  print(lengths); // [4, 7, 2]
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
24
[4, 7, 2]
```

</details>

---

# 10. Quick Check & Interview Questions

<details>
<summary>1. What makes a closure keep outer variables alive in memory?</summary>

When an inner function references a variable from its enclosing scope, Dart allocates that captured variable inside a closure context object on the Heap rather than destroying it on the Stack when the outer function returns.

</details>

<details>
<summary>2. Why should default values in parameters always be const?</summary>

Default parameter values are evaluated once and shared across calls without arguments. Requiring compile-time `const` defaults (`const []`) prevents accidental shared mutation bugs across unrelated function invocations.

</details>

<details>
<summary>3. When is a tear-off preferred over an anonymous lambda?</summary>

Whenever the lambda only passes its arguments straight through unchanged (`items.forEach(print)` instead of `items.forEach((e) => print(e))`), a tear-off avoids creating an extra closure wrapper and improves readability.

</details>

---

# 11. Quick Revision & Final Summary

```txt
=> arrow         → single expression only (no {} or `return`)
{} named params  → self-documenting call sites (`required` or `= default`)
typedef          → clean alias for callback & strategy signatures
Closures         → inner functions preserving outer variables independently per call
Base case        → mandatory exit inside every recursive function
```

---

⬅️ [Previous: Module 02 - Control Flow & Loops](../02-Control_Flow_and_Loops/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 04 - Object-Oriented Programming](../04-Object_Oriented_Programming/Readme.md) ➡️
