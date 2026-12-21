# 1. Ten apples, three baskets

## 2. Learning objectives

Choose between `/`, `~/` and `%`. Predict a negative result, separate a duration into parts and decide whether an order needs a partially filled carton.

## 3. Prerequisites

Read [Dart 01, sections 3–8](../Readme.md) for `main`, `print`, variables, integers and strings. The first program uses only these. The later workshop previews [functions](../../03-Functions_and_Closures/Readme.md), [records](../../06-Advanced_Language_Features/Readme.md) and [exceptions](../../07-Error_and_Exception_Handling/Readme.md). Return to the implementation after those lessons.

## 4. Simple definition

Division answers “how many groups?” The answer depends on whether you allow part of a group. Modulo tells you the nonnegative amount left over for integer inputs and a nonzero divisor.

## 5. An everyday model

Share ten apples equally among three baskets. If you can slice them, each gets three and one third. Keep them whole and each basket gets three, with one apple outside. Negative apples have no physical counterpart here. Use the number line for signed values.

## 6. Why developers need this

A store displays 20 products per page. With 41 products, two pages are full. Stopping at two hides the final item. Always adding one page creates a blank page when the count is 40. We need both the number of full pages and whether anything remains.

## 7. How it works

For nonnegative counts and positive capacities, multiply the full groups by capacity and add the leftover to recover the original count.

```text
10 items → 3 full groups of 3 → 9 packed → 1 left
10 = 3 × 3 + 1
```

For signed integers, `~/` discards the fraction toward zero. At −3⅓ that gives −3. Its matching signed remainder is −1 because `(-3) * 3 + (-1) == -10`. Euclidean modulo chooses 2 because `(-4) * 3 + 2 == -10`. The two operations select different quotients. This is a mathematical model of the result, not a claim about processor instructions.

## 8. Syntax and rules

Dart imports `dart:core` automatically. In `a ~/ b` the left operand `a` is the dividend and `b` is the divisor. The two characters `~/` form one operator. Use parentheses to make grouping explicit. Multiplication, division and modulo bind more tightly than addition.

For integers, `a.remainder(b)` invokes a method on `a` with one argument. Parenthesize a negative receiver as `(-10).remainder(3)`. Writing `-10.remainder(3)` negates the result of the call.

## 9. Smallest working example

Use Dart ^3.12.0 and the [playground](../../dart_playground/pubspec.yaml). No external runtime library is needed. In `dart_programming/dart_playground` run `dart pub get` once, then `dart run bin/division.dart`.

```dart
void main() {
  print(10 / 3);
  print(10 ~/ 3);
  print(10 % 3);
}
```

## 10. Line by line

1. `void main()` starts execution with no arguments and returns no useful value. Braces enclose its statements.
2. Dart evaluates `10 / 3` before `print` displays the floating-point approximation.
3. `10 ~/ 3` gives the whole number of groups.
4. `10 % 3` gives the leftover. Each semicolon ends a statement. The closing brace ends the function.

## 11. Expected output

Observed on Dart 3.14.0 on Windows.

```text
3.3333333333333335
3
1
```

## 12. Beginner example — form teams

Twenty-three students can form `23 ~/ 5` full teams. The remaining `23 % 5` students are waiting. Check your answer by reconstructing `4 * 5 + 3`. Run this and the next three examples together with `dart run bin/arithmetic.dart`.

## 13. Intermediate example — display a timer

The [implementation](../../dart_playground/lib/arithmetic.dart) takes 3,725 seconds. Divide by 3,600 to get one hour. Pass only the 125 seconds left to the next split. Dividing all 3,725 by 60 would show 62 minutes alongside the hour, counting that hour twice.

| Input | Capacity | Full | Left |
|---:|---:|---:|---:|
| 3725 | 3600 | 1 | 125 |
| 125 | 60 | 2 | 5 |

## 14. Advanced example — paginate a catalog

```dart
/// Split a nonnegative quantity into full groups and leftover units.
({int full, int left}) splitUnits(int count, int capacity) {
  if (count < 0) {
    throw ArgumentError.value(count, 'count', 'must be nonnegative');
  }
  if (capacity <= 0) {
    throw ArgumentError.value(capacity, 'capacity', 'must be positive');
  }
  return (full: count ~/ capacity, left: count % capacity);
}

/// Include a final partial page or carton. Empty input needs no containers.
int containersNeeded(int count, int capacity) {
  final parts = splitUnits(count, capacity);
  return parts.full + (parts.left == 0 ? 0 : 1);
}

String formatDuration(int totalSeconds) {
  final hours = splitUnits(totalSeconds, 3600);
  final minutes = splitUnits(hours.left, 60);
  return '${hours.full}h ${minutes.full}m ${minutes.left}s';
}
```

Read `({int full, int left})` as a pair with named fields. The guards stop invalid data before division. `throw` exits the normal path and reports the offending argument. `final` keeps the returned pair in one local variable. The conditional `condition ? first : second` chooses zero for an exact fit and one for a partial page. The time formatter inserts each value into the string using interpolation.

With a known total of 41 and capacity 20, request pages 1 through 3. For a backend returning a continuation token instead of a total, follow its token contract. This formula cannot infer how many records remain on that server.

## 15. Real project — dispatch a cart

A warehouse uses cartons with six slots. A Flutter order summary can call `containersNeeded(quantity, 6)` whenever the quantity changes. For 24 units it displays four cartons. Add one item and a fifth is needed. Empty orders need zero. This assumes identical units and no weight limit.

[Executable driver](../../dart_playground/bin/arithmetic.dart) and observed output, including the signed cases:

```text
3.3333333333333335
3
1
-3
2
-1
4 teams, 3 waiting
1h 2m 5s
3 pages
4 cartons
```

## 16. Common mistakes

| Faulty expression | Symptom | Repair |
|---|---|---|
| `int pages = 41 / 20;` | A double cannot be assigned to int | Use `containersNeeded(41, 20)` for all pages |
| `count ~/ size + 1` | Extra empty page on exact multiples | Add one only when the leftover is positive |
| `(-10 / 3).floor()` for truncation | Gives −4 | Use `-10 ~/ 3` for −3 |
| `seconds ~/ 60` as the minute field | Field can exceed 59 | Use `(seconds % 3600) ~/ 60` |

## 17. Edge cases

Validate numeric text with `int.tryParse` and handle null before calling the helpers. Reject a zero or negative capacity even for an empty order. Integer `~/` and `%` require a nonzero divisor. Floating division by zero can produce infinity or NaN. Do not use either as a count. For very large inputs, check integer representation on the target platform.

## 18. Debugging guide

Set a breakpoint at the return in `containersNeeded`. Inspect `parts` for counts 19, 20 and 21 with capacity 20. Expect pairs (0,19), (1,0), (1,1). If 20 produces two pages, inspect the conditional. If 21 produces one, check whether the remainder was discarded. Run `dart test test/arithmetic_test.dart` to replay boundary tests.

## 19. Best practices

Choose units explicitly. Name a quantity `totalSeconds` or `amountPaise`. Keep a single currency's minor units as integers where the business rules support it. Decide who receives any indivisible remainder before writing a payment calculation.

## 20. Performance

The helper uses a fixed number of arithmetic operations without constructing a list of pages. The page contents still cost time and memory to load. Profile fetching and rendering separately before optimizing the calculation.

## 21. Security

Treat quantities from a client as untrusted. Recheck limits, stock and price on the server before confirming an order. A valid division result alone says nothing about permission to buy or available inventory.

## 22. Alternatives

| Dart operation | Result for −10 and 3 | Advantage | Limit and use | Complexity for learner |
|---|---:|---|---|---|
| `/` | −3.3333333333333335 | Keeps fractional information | Approximate ratios | Low |
| `~/` | −3 | Integer toward zero | Discards partial groups | Low |
| `%` | 2 | Nonnegative integer residue | Cyclic indexing, loses original sign | Medium |
| `remainder` | −1 | Pairs with truncation | Can be negative, signed reconciliation | Medium |
| `floor()` on quotient | −4 | Lower integer bound | Moves down even for negatives | Low |
| `round()` on quotient | −3 | Nearest integer | Can hide a partial group | Low |
| `truncate()` on quotient | −3 | Removes fraction | Requires a finite floating quotient | Medium |

## 23. Practice exercises

Write a prediction before running each task. Use the [workshop checklist](../exercises/arithmetic.md) to record your results.

| ID | Difficulty | Task and acceptance check |
|---|---|---|
| 1 | Beginner | Share 17 pencils among 4 learners. Give each 4 and retain 1. |
| 2 | Beginner | Split 482 into digits. Print 4, 8, 2 in order. |
| 3 | Beginner | Convert 135 minutes to hours and minutes. Show 2h 15m. |
| 4 | Intermediate | Predict all three integer results for −17 and 5. Verify the signed identity. |
| 5 | Intermediate | Convert 0, 59 and 60 seconds. Seconds always stay below 60. |
| 6 | Intermediate | Count pages for 0, 1, 20 and 21 items at capacity 20. Obtain 0, 1, 1 and 2. |
| 7 | Advanced | Share 100 paise among three recipients. Preserve the total and keep the largest difference at one. |
| 8 | Advanced | For counts 0–150 and capacities 1–20 verify that one fewer container would be insufficient. |
| 9 | Debugging | Repair `n ~/ size + 1`. Test 0, 20, 21 and reject zero capacity. |
| 10 | Project | Dispatch 24 and 25 units in six-slot cartons. Report cartons and spare slots. Reject negative orders. |

## 24. Solutions

Try all ten before opening the [worked answers](../solutions/arithmetic.md). Compare your reasoning as well as your results.

## 25. Interview preparation

### Basic

1. **What does `/` return for two integers?** A double, even for an exact quotient.
2. **How many full groups of five fit in 23?** Four, using `23 ~/ 5`.
3. **What does `23 % 5` tell us?** Three units remain.
4. **Which library supplies integer arithmetic?** Automatically imported `dart:core`.
5. **What is the divisor in `a ~/ b`?** The right operand `b`.

### Intermediate

1. **Why is `-7 ~/ 2` equal to −3?** Truncation moves toward zero.
2. **What is `-7 % 2`?** One, the nonnegative residue.
3. **How do you recover a signed dividend?** Multiply the truncated quotient by the divisor and add the signed remainder.
4. **Why validate before dividing?** It keeps invalid data out of the calculation and provides a meaningful error.
5. **How do you extract the last two digits of a positive integer?** Use `n % 100`. Pad leading zeroes when displaying.

### Advanced

1. **Why can floor and truncation differ?** For a negative noninteger, floor selects the smaller integer.
2. **Can `a % b` replace `a.remainder(b)` everywhere?** No. A negative dividend with a nonzero residual distinguishes them.
3. **Why avoid converting large counts to double before counting pages?** A rounded representation can cross a page boundary.
4. **What invariant proves minimal packing?** For positive capacity, the chosen count fits all items and one fewer cannot.
5. **Does a negative divisor force a negative modulo?** No. For integer inputs the residue stays below the divisor’s absolute value and at least zero.

### Scenarios

1. **A catalog shows an empty final page. What do you test?** Exact multiples and zero, looking for unconditional addition.
2. **A timer reads 1h 62m. What went wrong?** It counted whole hours again in the minutes field.
3. **A carousel moves left from index zero. Which operation wraps it?** `(index - 1) % length` after guarding against an empty list.

## 26. Quick revision

Use `/` for a fractional share, `~/` for whole groups, `%` for a nonnegative residue and `remainder` to reconstruct a signed dividend. Check the divisor first.

## 27. Knowledge assessment

Predict before revealing the answers. A correct explanation for each is the completion target.

1. What type does `8 / 4` produce?
2. How many pages hold 30 entries at ten per page?
3. Does `-8 % 3` equal `(-8).remainder(3)`?
4. Why reject zero capacity when the order is empty?

<details>
<summary>Answers and reasoning</summary>

1. A double. The operator determines the type even when the result is exactly 2.0.
2. Three. There is no partial page.
3. No. Modulo gives 1 and signed remainder gives −2 because truncation gives −2.
4. The capacity describes the container. An invalid configuration should surface even before the first order arrives.

</details>

## 28. Official references

[Dart operators](https://dart.dev/language/operators) · [Division](https://api.dart.dev/dart-core/num/operator_divide.html) · [Truncating division](https://api.dart.dev/dart-core/num/operator_truncate_divide.html) · [Modulo](https://api.dart.dev/dart-core/num/operator_modulo.html) · [Remainder](https://api.dart.dev/dart-core/num/remainder.html)

## 29. Related concepts

Return to [variables and conversion](../Readme.md), continue to [conditions and loops](../../02-Control_Flow_and_Loops/Readme.md), then revisit pagination with [Flutter lists](../../../12-Lists&Grids/Readme.md).
