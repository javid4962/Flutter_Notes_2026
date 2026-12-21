# Module 02: Control Flow & Loops

## Topics Covered

```txt
Sequential vs Branching vs Looping execution
Conditional branching: if, else if, else
Conditional ternary operator (?:) — good vs messy usage
if-case pattern guard (Dart 3)
Classic switch statements (no accidental fallthrough in Dart 3!)
Modern Dart 3 switch expressions (=>, ||, relational >= && <, when guards, exhaustiveness)
For loops (for, step-by-step dry run trace) & for-in loops
While vs do-while loops (0-or-more vs at-least-1)
Loop control: continue, break, and labeled outer loops (outerLoop:)
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction

## Simple Meaning

Normally, Dart reads your code top-to-bottom one line at a time. **Control flow** lets your program **make decisions** (*skip or choose a path*) and **repeat actions** (*loop over items or retry until a goal is met*).

```txt
Conditions (if / switch) → pick WHICH path to run
Loops (for / while)      → decide HOW MANY TIMES to run
```

## Real-Life Analogy

Imagine walking up to a metro station ticket gate:
- **Condition (`if/else`)**: *IF* your card has balance → open gate; *ELSE* → show "Recharge Required".
- **Loop (`for-in`)**: Scan each passenger in the queue one by one until the line is empty.

---

# 2. Control Flow Visual Overview

```mermaid
flowchart TD
    In["Input Score / Order"] --> Cond{"if / switch Check"}
    Cond -->|"Matches Condition 1"| B1["Run Branch A"]
    Cond -->|"Matches Condition 2 + when Guard"| B2["Run Branch B"]
    Cond -->|"Fallback (_ or else)"| B3["Run Default Branch"]
    B1 --> Loop["Optional Loop (for / while)"]
    B2 --> Loop
    B3 --> Loop
    Loop -->|"continue -> next item | break -> exit loop"| Done["Program Continues"]
```

---

# 3. Decision Branching (`if`, `else if`, `else`)

Remember from Module 01: Dart conditions **must strictly be `bool`** (`true` or `false`).

## 3.1 Basic `if` / `else`

```dart
void main() {
  const int battery = 15;

  if (battery < 20) {
    print('Low battery — turn on saver mode!');
  } else {
    print('Battery level is healthy.');
  }
}
```

### Output
```txt
Low battery — turn on saver mode!
```

## 3.2 `else if` Ladder (Mutually Exclusive Ranges)

Dart tests conditions **from top to bottom** and executes **only the first true branch**:

```dart
String classifyMarks(int score) {
  if (score >= 90) {
    return 'Grade A+';
  } else if (score >= 75) {
    return 'Grade A';
  } else if (score >= 50) {
    return 'Pass';
  } else {
    return 'Needs Practice';
  }
}

void main() {
  print(classifyMarks(82));
  print(classifyMarks(41));
}
```

### Output
```txt
Grade A
Needs Practice
```

## 3.3 Ternary Operator (`condition ? whenTrue : whenFalse`)

Use the ternary operator for **one clean, short assignment or return**:

```dart
void main() {
  const int unreadCount = 3;
  final String label = unreadCount == 0 ? 'All caught up' : '$unreadCount unread messages';
  print(label);
}
```

### Output
```txt
3 unread messages
```

> [!TIP]
> Never chain 3 ternary operators inside one line (`a ? b ? c : d : e`). Whenever there are more than 2 outcomes, use a `switch` expression or `if/else`.

## 3.4 `if-case` Pattern Guard (Dart 3)

**Why do we need `if-case`?** When data comes from an unknown `Object` or dynamic JSON pair, `if-case` **checks the shape AND extracts variables in one step**:

```dart
void printValidPoint(Object input) {
  if (input case (int x, int y) when x >= 0 && y >= 0) {
    print('Valid Quadrant-1 point: x=$x, y=$y');
  } else {
    print('Rejected input: $input');
  }
}

void main() {
  printValidPoint((12, 25));
  printValidPoint((-3, 10));
}
```

### Output
```txt
Valid Quadrant-1 point: x=12, y=25
Rejected input: (-3, 10)
```

---

# 4. Classic `switch` Statement vs Dart 3 `switch` Expression

## 4.1 Classic `switch` Statement (Executing Actions)

In older languages like C or Java, forgetting `break;` accidentally ran the next case too (**fallthrough bug**). In **Dart 3**, non-empty cases **automatically stop** when finished!

```dart
void runCommand(String command) {
  switch (command) {
    case 'play':
    case 'resume': // Empty case falls through intentionally to share the next block!
      print('Playback running...');
    case 'pause':
      print('Playback paused.');
    default:
      print('Unknown command: $command');
  }
}

void main() {
  runCommand('resume');
  runCommand('pause');
}
```

### Output
```txt
Playback running...
Playback paused.
```

## 4.2 Modern Dart 3 `switch` Expression (Returning Values Cleanly!)

**Simple Meaning:** Instead of writing `case ...: return ...;` ten times, a **`switch` expression** directly produces a value using `=>`.

```dart
String describeHttpStatus(int code) => switch (code) {
      200 || 201 => 'Success ($code)',
      >= 400 && < 500 => 'Client Error ($code)',
      >= 500 && < 600 => 'Server Error ($code)',
      _ => 'Other Status ($code)', // Wildcard matches everything else
    };

void main() {
  print(describeHttpStatus(201));
  print(describeHttpStatus(404));
  print(describeHttpStatus(503));
}
```

### Output
```txt
Success (201)
Client Error (404)
Server Error (503)
```

### Features Inside `switch` Expressions Unpacked

| Syntax | Meaning | Example |
| --- | --- | --- |
| `=>` | Maps matched pattern to result value | `200 => 'OK'` |
| `\|\|` | Logical OR combining multiple values on one line | `200 \|\| 201` |
| `>= 400 && < 500` | Relational range pattern | Checks bounds concisely |
| `when condition` | Extra runtime check on matched item | `_ when isVip => 'Free'` |
| `_` | Wildcard (replaces `default:`) | Catches remaining values |

## 4.3 Exhaustiveness Check (Why the Compiler Loves `switch`)

When switching over an `enum` or `bool` or `sealed` class, Dart checks **every possible case** at compile time. If you miss one, your code refuses to compile until you handle it!

---

# 5. Loops: Repeating Actions Cleanly

## 5.1 Standard `for` Loop (With Dry-Run Trace!)

**When to use:** When you know **how many times** to repeat, or need the numeric **index** (`0, 1, 2...`).

```dart
void main() {
  int total = 0;
  for (int i = 1; i <= 4; i++) {
    total += i;
    print('Step i=$i -> total=$total');
  }
}
```

### Output
```txt
Step i=1 -> total=1
Step i=2 -> total=3
Step i=3 -> total=6
Step i=4 -> total=10
```

### Dry-Run Trace Table

| Iteration | Condition (`i <= 4`) | Body (`total += i`) | Post-Step (`i++`) |
| --- | --- | --- | --- |
| Start | `i = 1` -> `true` | `total = 0 + 1 = 1` | `i` becomes `2` |
| #2 | `i = 2` -> `true` | `total = 1 + 2 = 3` | `i` becomes `3` |
| #3 | `i = 3` -> `true` | `total = 3 + 3 = 6` | `i` becomes `4` |
| #4 | `i = 4` -> `true` | `total = 6 + 4 = 10` | `i` becomes `5` |
| Exit | `i = 5` -> `false` | Loop terminates! | — |

## 5.2 `for-in` Loop (Preferred When Index Isn't Needed)

```dart
void main() {
  const skills = ['Dart', 'OOP', 'Streams'];
  for (final skill in skills) {
    print('Mastering: $skill');
  }
}
```

### Output
```txt
Mastering: Dart
Mastering: OOP
Mastering: Streams
```

## 5.3 `while` vs `do-while`

| Loop | Checks Condition | Minimum Executions | Best Use Case |
| --- | --- | --- | --- |
| `while (cond)` | **Before** entering body | **0** (skips if false initially) | Reading unknown queue / countdown |
| `do { ... } while (cond);` | **After** running body | **1** (always runs at least once!) | Menus, password prompt at least once |

```dart
void main() {
  int batteries = 0;
  while (batteries > 0) {
    print('Never prints because condition is false at start!');
  }

  int attempt = 0;
  do {
    attempt++;
    print('do-while runs attempt #$attempt even if condition ends false!');
  } while (attempt < 1);
}
```

### Output
```txt
do-while runs attempt #1 even if condition ends false!
```

---

# 6. `continue`, `break`, and Labeled Loops

| Keyword | Action |
| --- | --- |
| `continue` | Skips the remaining lines **only for this iteration** and jumps to the next step |
| `break` | Terminates the **innermost** loop immediately |
| `break outerLoop;` | Terminates a specific **outer loop** when nested inside loops |

## 6.1 Side-by-Side `continue` vs `break`

```dart
void main() {
  for (int i = 1; i <= 5; i++) {
    if (i == 2) continue; // Skip printing 2
    if (i == 4) break;    // Stop completely when reaching 4
    print('Number: $i');
  }
}
```

### Output
```txt
Number: 1
Number: 3
```

## 6.2 Labeled Outer Break (`outerLoop:`)

```dart
void main() {
  final grid = [
    [10, 20, 30],
    [40, 50, 60],
  ];

  outerLoop:
  for (int row = 0; row < grid.length; row++) {
    for (int col = 0; col < grid[row].length; col++) {
      if (grid[row][col] == 20) {
        print('Found 20 at row=$row, col=$col -> exiting BOTH loops!');
        break outerLoop;
      }
    }
  }
}
```

### Output
```txt
Found 20 at row=0, col=1 -> exiting BOTH loops!
```

---

# 7. Complete Runnable Example & Breakdown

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

    final shipping = switch (order.total) {
      >= 2000 => 'Free Priority Express',
      >= 1000 => 'Free Standard',
      _ => '₹60 Standard',
    };
    print('${order.id}: Confirmed -> $shipping');
  }
}
```

### Output
```txt
ORD-1: Confirmed -> ₹60 Standard
ORD-2: Skipped (unpaid)
ORD-3: Confirmed -> Free Priority Express
```

---

# 8. Common Beginner Mistakes

1. **Forgetting `;` at the end of `do { ... } while (cond);`**: Unlike `while`, `do-while` requires a semicolon after the closing `)`.
2. **Adding an unnecessary `default:` / `_` when switching on an `enum`**: If you handle every enum value explicitly, omitting `_` guarantees the compiler will warn you whenever you add a new enum value later!
3. **Writing infinite `while (true)` loops without a guaranteed `break`**: Always ensure an exit path updates the loop condition or calls `break`.

---

# 9. Practice Tasks

1. **Pattern FizzBuzz**: Loop `1..15`, using a `switch` expression on `(i % 3 == 0, i % 5 == 0)` to print `Fizz`, `Buzz`, `FizzBuzz`, or the number.
2. **VIP Shipping Switch**: Write `shippingFee(int amount, {required bool isVip})` using a `when isVip` guard.
3. **Prime Scanner with `continue outer`**: Print all prime numbers from `2` to `25` using a labeled outer loop.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
String fizzBuzz(int n) => switch ((n % 3 == 0, n % 5 == 0)) {
      (true, true) => 'FizzBuzz',
      (true, false) => 'Fizz',
      (false, true) => 'Buzz',
      (false, false) => '$n',
    };

String shippingFee(int amount, {required bool isVip}) => switch (amount) {
      _ when isVip => 'Free (VIP)',
      >= 1000 => 'Free (> ₹1000)',
      _ => '₹60 Standard',
    };

void main() {
  for (int i = 1; i <= 15; i++) {
    print(fizzBuzz(i));
  }
  print(shippingFee(300, isVip: true));
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
1
2
Fizz
4
Buzz
Fizz
7
8
Fizz
Buzz
11
Fizz
13
14
FizzBuzz
Free (VIP)
```

</details>

---

# 10. Quick Check & Interview Questions

<details>
<summary>1. Why doesn't Dart 3 need break statements inside every non-empty switch case?</summary>

Dart prevents accidental C-style case fallthrough automatically. When the body of a non-empty case finishes, execution leaves the `switch` block cleanly. Only empty cases (`case 'a': case 'b':`) share logic intentionally.

</details>

<details>
<summary>2. What is the difference between a switch statement and a switch expression?</summary>

A `switch` statement executes code blocks (`case x: ...`), whereas a `switch` expression returns a value (`=>`), supports comma-separated arms, and enforces compile-time exhaustiveness checking.

</details>

<details>
<summary>3. When is do-while better than while?</summary>

When the loop body must run **at least once** before evaluating whether to repeat (for example, prompting a user for valid input or rolling dice until a `6`).

</details>

---

# 11. Quick Revision & Final Summary

```txt
bool only        → conditions never accept 0/1 or empty strings
if-case          → check pattern + extract variables in one step
switch expr      → returns values cleanly using =>, ||, >=, and when guards
for-in vs for    → use for-in unless index `i` is needed
continue / break → skip current step vs exit loop (or labeled outer loop)
```

---

⬅️ [Previous: Module 01 - Dart Fundamentals](../01-Dart_Fundamentals/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 03 - Functions & Closures](../03-Functions_and_Closures/Readme.md) ➡️
