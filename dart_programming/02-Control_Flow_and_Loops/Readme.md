# Module 02: Control Flow & Loops

## Topics Covered

```txt
Decision branching: if, else if, else
Conditional ternary operator (?:) and null-coalescing logic
if-case pattern matching guard
Classic switch statements (and why Dart needs no break fallthrough!)
Modern Dart 3 switch expressions & exhaustive checking
when guard clauses inside switch
Loops: for, for-in, while, do-while
Loop control: break, continue, and labeled loops
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Programs rarely execute top-to-bottom in one straight line. **Control flow** decides **which** block runs (conditions & pattern switching) and **how many times** a block repeats (loops).

Dart 3 upgraded `switch` from a C-style statement into a concise, **exhaustively checked expression** with `when` guards and pattern destructuring.

---

# 2. Control Flow & Exhaustive `switch` Architecture

```mermaid
flowchart TD
    In["Input Value / Status"] --> Cond{"if / switch expression"}
    Cond -->|"Matches Case 1 && guard"| B1["Execute Branch 1"]
    Cond -->|"Matches Case 2 (a || b)"| B2["Execute Branch 2"]
    Cond -->|"Exhaustive Default / Wildcard _"| B3["Execute Fallback Branch"]
    B1 --> Loop["Optional Loop (for / while) with continue / break"]
    B2 --> Loop
    B3 --> Loop
```

---

# 3. Conditional Branching (`if`, `else if`, `else`)

Remember: Dart conditions **must strictly be `bool`**—numbers (`1`), empty strings (`''`), or `null` do not act as booleans.

```dart
String classifyTemperature(int celsius) {
  if (celsius >= 35) {
    return 'Hot';
  } else if (celsius >= 20) {
    return 'Pleasant';
  } else {
    return 'Cold';
  }
}
```

## 3.1 Ternary Operator (`condition ? exprIfTrue : exprIfFalse`)

Use ternary for **short, single-expression values**:

```dart
final int items = 0;
final String label = items == 0 ? 'Cart Empty' : '$items item(s)';
```

> [!TIP]
> Avoid nesting 3 ternary expressions inside each other (`a ? b ? c : d : e`) — extract a helper function or `switch` expression for readability.

## 3.2 `if-case` Statement (Dart 3 Pattern Guard)

`if-case` lets you match structure, unwrap fields cleanly, and bind local variables in one check:

```dart
void processCoordinate(Object data) {
  if (data case (int x, int y) when x >= 0 && y >= 0) {
    print('Valid positive quadrant point: ($x, $y)');
  } else {
    print('Unsupported or negative coordinate: $data');
  }
}
```

---

# 4. Classic `switch` Statement vs Dart 3 `switch` Expression

## 4.1 Classic `switch` Statement

In Dart 3, **non-empty cases do NOT fall through** accidentally (so `break;` is optional at the end of a non-empty case!).

```dart
void handleCommand(String cmd) {
  switch (cmd) {
    case 'start':
    case 'run': // Empty case falls through intentionally to share logic!
      print('Starting engine...');
    case 'stop':
      print('Stopping engine.');
    default:
      print('Unknown command: $cmd');
  }
}
```

## 4.2 Dart 3 `switch` Expression (Modern & Concise)

A `switch` **expression** returns a value directly using `=>`, separates cases with `,`, and enforces **exhaustiveness** (the compiler errors if a possible enum/sealed/bool case is missing):

```dart
String httpStatusMessage(int code) => switch (code) {
      200 || 201 => 'Success',
      >= 400 && < 500 => 'Client Error ($code)',
      >= 500 && < 600 => 'Server Error ($code)',
      _ => 'Other Status ($code)', // Wildcard catches everything else
    };
```

### Notice the Upgrades in `switch` Expressions
1. **Relational patterns**: `>= 400 && < 500` directly inside cases!
2. **Logical-OR patterns**: `200 || 201` replaces empty fallthrough lines.
3. **Wildcard `_`**: Replaces `default:`.
4. **`when` guard clause**: Adds an arbitrary runtime condition on top of a pattern:

```dart
String shippingFee(int total, {required bool isVip}) => switch (total) {
      _ when isVip => 'Free (VIP)',
      >= 1000 => 'Free (> ₹1000)',
      _ => '₹60 standard shipping',
    };
```

---

# 5. Loops in Dart

## 5.1 Standard `for` Loop (Index Needed)

```dart
for (int i = 0; i < 5; i++) {
  print('Index: $i');
}
```

## 5.2 `for-in` Loop (Iterating Elements Cleanly)

Preferred whenever you don't need the numeric index:

```dart
const languages = ['Dart', 'Kotlin', 'Swift'];
for (final lang in languages) {
  print('Language: $lang');
}
```

## 5.3 `while` & `do-while` Loops

| Loop | Condition Checked | Runs At Least Once? | Best Use Case |
| --- | --- | --- | --- |
| `while (cond)` | **Before** each iteration | 0 or more times | Polling until done, token scanning |
| `do { ... } while (cond);` | **After** each iteration | **At least 1 time** | Interactive retry prompts / menu loops |

```dart
void retryExample() {
  int attempt = 0;
  do {
    attempt++;
    print('Attempt #$attempt');
  } while (attempt < 2);
}
```

---

# 6. `break`, `continue`, and Labeled Loops

| Keyword | Behavior |
| --- | --- |
| `continue` | Skips the rest of the current iteration and jumps to the next iteration |
| `break` | Exits the innermost loop immediately |
| `break labelName;` / `continue labelName;` | Breaks or continues an **outer** loop when nested |

```dart
void findPairTarget(List<int> nums, int target) {
  outerLoop:
  for (int i = 0; i < nums.length; i++) {
    for (int j = i + 1; j < nums.length; j++) {
      if (nums[i] + nums[j] == target) {
        print('Found pair: (${nums[i]}, ${nums[j]})');
        break outerLoop; // Exits BOTH loops cleanly!
      }
    }
  }
}
```

---

# 7. Complete Runnable Example & Explanation

```dart
void main() {
  final orders = [
    (id: 'ORD-1', total: 450, paid: true),
    (id: 'ORD-2', total: 1500, paid: false),
    (id: 'ORD-3', total: 2200, paid: true),
  ];

  for (final order in orders) {
    if (!order.paid) {
      print('${order.id}: Skipped (unpaid)');
      continue;
    }

    final tier = switch (order.total) {
      >= 2000 => 'Priority Express',
      >= 1000 => 'Standard Free',
      _ => 'Regular Shipping',
    };
    print('${order.id}: Ready -> $tier');
  }
}
```

### Code Breakdown

| Line / Syntax | What It Does |
| --- | --- |
| `if (!order.paid) continue;` | Guard clause skipping unpaid records immediately without deep nesting |
| `switch (order.total) { >= 2000 => ... }` | Evaluates relational bounds cleanly in order top-to-bottom |
| `for (final order in orders)` | Binds immutable `order` per iteration cleanly |

---

# 8. Common Beginner Mistakes

1. **Forgetting `;` after `do { ... } while (cond);`**: Unlike `while`, `do-while` ends with a semicolon.
2. **Writing `if (count = 5)` instead of `==`**: In Dart assignments are expressions of `int`, which causes an immediate `Conditions must have a static type of 'bool'` compile error—catch it early!
3. **Writing redundant `default:` in an exhaustive `switch` on an enum**: If all enum values are handled, `default:` / `_` triggers dead-code warnings and prevents compiler alerts if you later add a new enum value.

---

# 9. Practice Tasks

1. **FizzBuzz**: Loop `1..30`, printing `'FizzBuzz'` for multiples of 15, `'Fizz'` for 3, `'Buzz'` for 5, or the number itself—using a `switch` expression on `(i % 3, i % 5)`.
2. **Grade Calculator**: Convert numeric scores `0..100` into grades (`A+`, `A`, `B`, `C`, `Fail`) with invalid-range protection using a `switch` expression with relational patterns.
3. **Prime Finder with Labels**: Print the first 5 prime numbers between `10` and `50`, using `continue outer;` when a divisor is found.

<details>
<summary>View Sample Solution (Tasks 1 & 2 — Pattern Switch FizzBuzz & Grade Calculator)</summary>

```dart
String fizzBuzz(int n) => switch ((n % 3 == 0, n % 5 == 0)) {
      (true, true) => 'FizzBuzz',
      (true, false) => 'Fizz',
      (false, true) => 'Buzz',
      (false, false) => '$n',
    };

String gradeOf(int score) => switch (score) {
      < 0 || > 100 => 'Invalid Score',
      >= 90 => 'A+',
      >= 80 => 'A',
      >= 70 => 'B',
      >= 50 => 'C',
      _ => 'Fail',
    };

void main() {
  for (int i = 1; i <= 15; i++) {
    print(fizzBuzz(i));
  }
  print('Score 84 -> ${gradeOf(84)}');
}
```

</details>

---

# 10. Quick Check & Interview Questions

<details>
<summary>1. Does Dart's classic switch require break statements after every non-empty case?</summary>

In Dart 3, non-empty `switch` cases do **not** implicitly fall through to the next case, so `break` is no longer needed unless jumping out early inside a block. Empty cases (e.g., `case 'a': case 'b':`) still combine cases intentionally.

</details>

<details>
<summary>2. What is the difference between a switch statement and a switch expression?</summary>

A `switch` statement executes statement blocks and doesn't return a value directly (`switch (x) { case 1: ... }`). A `switch` expression evaluates to a value using `=>`, separates arms with commas, and guarantees exhaustiveness at compile time.

</details>

<details>
<summary>3. When is while preferred over do-while?</summary>

Use `while` when the loop body might need to execute **zero times** (e.g., reading until EOF on an empty queue). Use `do-while` when the body must run **at least once** before testing the exit condition.

</details>

---

# 11. Quick Revision & Final Summary

```txt
bool only        → if/while never treat numbers or empty strings as true/false
switch expr      → returns values via =>, supports >=, ||, when, and exhaustiveness
if-case          → unwraps records/objects cleanly inside an if statement
for-in vs for    → prefer for-in when index is unneeded
labeled loops    → break outerLoop / continue outerLoop cleanly exit nested loops
```

---

⬅️ [Previous: Module 01 - Dart Fundamentals](../01-Dart_Fundamentals/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 03 - Functions & Closures](../03-Functions_and_Closures/Readme.md) ➡️
