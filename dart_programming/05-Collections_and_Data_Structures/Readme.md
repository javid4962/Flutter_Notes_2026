# Module 05: Collections & Data Structures

## Topics Covered

```txt
List (growable vs fixed-length, List.filled, List.generate, List.unmodifiable)
Set (HashSet, LinkedHashSet, union, intersection, difference)
Map (putIfAbsent, update, entries, Map.fromEntries, lookup performance)
Iterable & Lazy Evaluation (.map, .where, .whereType, .expand, .take, .skip)
Aggregation (.fold, .reduce, .any, .every, .firstWhere)
Collection if, collection for, spread (...) & null-aware spread (...?)
Sorting & Comparable<T>
Custom Data Structures in Dart (Stack<T>, Queue, FrequencyCounter, LRU concept)
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Real programs process lists of users, deduplicated tag sets, lookup dictionaries, and transformed streams of JSON items. Mastering Dart's built-in collections (`List`, `Set`, `Map`) and **lazy `Iterable` pipelines** writes faster, cleaner, bug-free code.

| Collection | Ordered? | Unique Items? | Lookup Speed | Literal Syntax |
| --- | --- | --- | --- | --- |
| **`List<T>`** | Yes (0-based index) | No (duplicates OK) | O(1) by index, O(n) by value | `[1, 2, 2]` |
| **`Set<T>`** | Insertion order (`LinkedHashSet`) | **Yes (duplicates ignored)** | **O(1)** `.contains()` | `{1, 2, 3}` |
| **`Map<K, V>`** | Insertion order (`LinkedHashMap`) | Unique keys | **O(1)** by key (`map[key]`) | `{'a': 1, 'b': 2}` |

> [!CAUTION]
> Writing `final s = {};` creates an empty **`Map<dynamic, dynamic>`**, NOT a `Set`! Always specify a type or use `<String>{}` for an empty `Set`.

---

# 2. Lazy `Iterable` Evaluation Pipeline (Visual Diagram)

Methods like `.where()` and `.map()` on `List` or `Set` do **NOT** immediately allocate new lists—they return a **lazy `Iterable`** that computes items one by one only when iterated (`for-in`, `.toList()`, `.take(n)`):

```mermaid
flowchart LR
    Src["[1, 2, 3, 4, 5, 6]"] -->|"where(n.isEven)"| W["Lazy Filter (yields 2, 4...)"]
    W -->|"map(n * 10)"| M["Lazy Transform (20, 40...)"]
    M -->|"take(2).toList()"| Out["Stops after 2nd match -> [20, 40]!"]
```

Notice that `.take(2).toList()` stops pulling after element `4`, never even running the predicate or transform on `5` and `6`!

---

# 3. `List<T>` Deep Dive

```dart
void listOperations() {
  // 1. Constructors
  final growable = <String>['Dart', 'Flutter'];
  final fixed = List<int>.filled(4, 0); // Fixed length 4: add() throws UnsupportedError!
  final squares = List<int>.generate(5, (i) => (i + 1) * (i + 1)); // [1, 4, 9, 16, 25]
  final locked = List<String>.unmodifiable(growable); // Prevents accidental mutation

  // 2. Mutations & slicing
  growable
    ..add('AI')
    ..insert(1, '3.x')
    ..removeWhere((e) => e == '3.x');

  final slice = squares.sublist(1, 4); // [4, 9, 16] (start inclusive, end exclusive)
  print('$fixed | $squares | $locked | $slice');
}
```

---

# 4. `Set<T>` & `Map<K, V>` Deep Dive

## 4.1 `Set<T>` Algebra (`union`, `intersection`, `difference`)

```dart
void setMathDemo() {
  final backendDevs = {'Aarav', 'Javid', 'Diya'};
  final mobileDevs = {'Javid', 'Meera', 'Diya'};

  print(backendDevs.union(mobileDevs));        // All unique devs
  print(backendDevs.intersection(mobileDevs)); // {'Javid', 'Diya'}
  print(backendDevs.difference(mobileDevs));   // {'Aarav'} (only backend)
}
```

> [!TIP]
> When checking membership (`if (allowedIds.contains(id))`) inside loops, convert a `List` to a `Set` first so lookups drop from O(n) to O(1)!

## 4.2 `Map<K, V>` Idiomatic Patterns (`putIfAbsent`, `update`, Grouping)

```dart
void mapPatternsDemo() {
  final scores = <String, int>{'Aarav': 80, 'Diya': 92};

  // Safely read or insert default
  scores.putIfAbsent('Javid', () => 85);

  // Increment existing OR initialize if missing
  scores.update('Aarav', (old) => old + 5, ifAbsent: () => 50);

  // Iterate entries with Dart 3 destructuring!
  for (final MapEntry(:key, :value) in scores.entries) {
    print('$key -> $value');
  }

  // Transform all values cleanly
  final curved = scores.map((name, val) => MapEntry(name, val + 2));
  print(curved);
}
```

---

# 5. Collection Transformation Methods (`.fold` vs `.reduce`, `.expand`, `.whereType`)

| Method | Purpose | Edge Case / Note |
| --- | --- | --- |
| `.where((e) => ...)` | Filters matching elements | Returns lazy `Iterable<T>` |
| `.whereType<String>()` | Filters AND narrows mixed list to `Iterable<String>` | Much safer than `.where((e) => e is String).cast()` |
| `.map((e) => ...)` | Transforms every element 1-to-1 | Lazy; call `.toList()` to materialize |
| `.expand((e) => ...)` | Flattens nested lists (`flatMap`) 1-to-N | Turns `[[1, 2], [3]]` into `[1, 2, 3]` |
| **`.fold(init, (acc, e) => ...)`** | Reduces to any summary type `R` cleanly | **Safe on empty lists** (returns `init`!) |
| **`.reduce((acc, e) => ...)`** | Combines elements using first item as seed | **Throws `StateError` on empty list!** |
| `.any(...)` / `.every(...)` | True if >= 1 matches / true if all match | Short-circuits early |

---

# 6. Declarative Collection Operators (`if`, `for`, `...`, `...?`)

Build dynamic lists/maps declaratively without imperative `.addAll()` boilerplate:

```dart
List<String> buildMenu({required bool isAdmin, List<String>? extraTags}) {
  return [
    'Home',
    'Profile',
    if (isAdmin) 'Admin Console',
    for (int i = 1; i <= 2; i++) 'Course $i',
    ...?extraTags, // Null-aware spread: adds nothing if extraTags is null!
  ];
}
```

---

# 7. Sorting & Custom Data Structures

## 7.1 Implementing `Comparable<T>`

```dart
class LeaderboardEntry implements Comparable<LeaderboardEntry> {
  final String name;
  final int points;
  const LeaderboardEntry(this.name, this.points);

  @override
  int compareTo(LeaderboardEntry other) => other.points.compareTo(points); // Descending!

  @override
  String toString() => '$name ($points)';
}
```

> [!WARNING]
> `list.sort()` mutates the list **in-place** and returns `void`! To avoid mutating shared state, copy first: `final sorted = [...items]..sort();`.

## 7.2 Generic Custom `Stack<T>` Data Structure

```dart
class Stack<T> {
  final List<T> _storage = [];

  void push(T item) => _storage.add(item);
  T pop() {
    if (_storage.isEmpty) throw StateError('Cannot pop from empty Stack');
    return _storage.removeLast();
  }

  T? get peek => _storage.isEmpty ? null : _storage.last;
  bool get isEmpty => _storage.isEmpty;
  int get length => _storage.length;
}
```

---

# 8. Complete Runnable Example & Breakdown

```dart
void main() {
  final rawEvents = [
    {'category': 'Food', 'amount': 180},
    {'category': 'Travel', 'amount': 420},
    {'category': 'Food', 'amount': 95},
    {'category': 'Books', 'amount': 310},
  ];

  // Group totals by category using fold / update
  final totalsByCategory = <String, int>{};
  for (final event in rawEvents) {
    final cat = event['category'] as String;
    final amt = event['amount'] as int;
    totalsByCategory.update(cat, (sum) => sum + amt, ifAbsent: () => amt);
  }

  final grandTotal = totalsByCategory.values.fold<int>(0, (a, b) => a + b);
  final bigCategories = totalsByCategory.entries
      .where((e) => e.value >= 250)
      .map((e) => '${e.key}: ₹${e.value}')
      .toList();

  print('Totals: $totalsByCategory | Grand: ₹$grandTotal');
  print('Big Spend Categories: $bigCategories');
}
```

---

# 9. Common Beginner Mistakes

1. **Writing `{}` expecting an empty `Set`**: `{}` is `Map<dynamic, dynamic>`. Use `<String>{}` for an empty `Set`.
2. **Calling `.reduce()` on empty lists**: Throws `Bad state: No element`. Always prefer `.fold(0, ...)`.
3. **Mutating a list inside a `for-in` loop**: Calling `items.remove(x)` while iterating throws `Concurrent modification during iteration`. Use `items.removeWhere(...)` or iterate over `[...items]`.
4. **Calling `.firstWhere(pred)` without `orElse` when no element matches**: Throws `StateError`. Use `firstWhereOrNull` or pass `orElse`.

---

# 10. Practice Tasks

1. **Word Frequency Counter**: Given `'dart is fast and dart is clean'`, return a `Map<String, int>` counting each word's occurrences.
2. **Bracket Validator using `Stack<String>`**: Check if `'({[]})'` is balanced vs `'([)]'`.
3. **Safe Aggregation**: Sum all positive prices from `['100', 'bad', '-5', '250']` using `.map(int.tryParse)`, `.whereType<int>()`, `.where((p) => p > 0)`, and `.fold()`.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
Map<String, int> countWords(String sentence) {
  final counts = <String, int>{};
  for (final word in sentence.toLowerCase().split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    counts.update(word, (n) => n + 1, ifAbsent: () => 1);
  }
  return counts;
}

bool isBalancedBrackets(String input) {
  const pairs = {')': '(', ']': '[', '}': '{'};
  final stack = <String>[];
  for (final ch in input.split('')) {
    if (pairs.containsValue(ch)) {
      stack.add(ch);
    } else if (pairs.containsKey(ch)) {
      if (stack.isEmpty || stack.removeLast() != pairs[ch]) return false;
    }
  }
  return stack.isEmpty;
}

void main() {
  print(countWords('Dart is fast and Dart is clean'));
  print(isBalancedBrackets('({[]})')); // true
  print(isBalancedBrackets('([)]'));   // false
}
```

</details>

---

# 11. Quick Check & Interview Questions

<details>
<summary>1. Why does Dart have Iterable.fold() in addition to Iterable.reduce()?</summary>

`.reduce()` requires at least 1 element and constrains the return type to match the element type (`List<int>` -> `int`). `.fold(initialValue, combine)` safely handles empty collections and can accumulate into any different return type (`List<Order>` -> `double`).

</details>

<details>
<summary>2. What is the difference between LinkedHashSet and HashSet in Dart?</summary>

Dart's default `{...}` literal creates a `LinkedHashSet`, which preserves insertion order at tiny extra memory cost. `HashSet` (`dart:collection`) offers unordered hashing when order doesn't matter.

</details>

<details>
<summary>3. Why does list.map(...).where(...) NOT print debug logs inside the lambda if you forget to iterate it?</summary>

`.map()` and `.where()` are **lazy Iterables**. Until consumed by `for-in`, `.toList()`, `.length`, or `.first`, zero elements are evaluated!

</details>

---

# 12. Quick Revision & Final Summary

```txt
List / Set / Map → indexed sequence / unique O(1) lookups / key-value dictionary
{} vs <T>{}      → {} is an empty Map; <T>{} is an empty Set
Lazy Iterable    → .where/.map wait until .toList() or iteration runs
.fold vs .reduce → prefer .fold (safe on empty collections!)
removeWhere()    → prevents ConcurrentModificationError when deleting items
```

---

⬅️ [Previous: Module 04 - Object-Oriented Programming](../04-Object_Oriented_Programming/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 06 - Advanced Language Features](../06-Advanced_Language_Features/Readme.md) ➡️
