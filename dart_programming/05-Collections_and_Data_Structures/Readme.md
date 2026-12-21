# Module 05: Collections & Data Structures

## Topics Covered

```txt
Choosing the right collection (List vs Set vs Map)
List in depth (growable, fixed-length, .generate, .unmodifiable, mutations & .sublist)
Set in depth (LinkedHashSet vs HashSet, O(1) lookup, union, intersection, difference)
Map in depth (putIfAbsent, update, entries destructuring, .map)
Important Beginner Gotcha: `{}` is an empty Map, NOT a Set!
Lazy `Iterable` Pipeline explained step-by-step (.where, .map, .take)
Essential Helpers (.whereType<T>, .expand, .fold vs .reduce, .any, .every)
Declarative Collection Operators (collection `if`, `for`, `...` & null-aware `...?`)
Sorting safely & Implementing Comparable<T>
Custom Data Structure: Generic Stack<T> with Dry-Run Trace
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Choosing `List`, `Set`, or `Map`

## Simple Meaning & Real-Life Analogy

- **`List<T>`** = A **numbered bookshelf** (`[0]`, `[1]`, `[2]`). Duplicates allowed, order strictly kept.
- **`Set<T>`** = A **club membership list**. No duplicates allowed; asking *"Is Javid a member?"* takes **O(1)** instant hash lookup!
- **`Map<K, V>`** = A **dictionary / phonebook**. Every unique **Key** (`'Javid'`) points directly to a **Value** (`9876543210`).

| Collection | Ordered? | Allows Duplicates? | Speed of Lookup | Literal Syntax |
| --- | --- | --- | --- | --- |
| `List<T>` | Yes (0-based index) | **Yes** | `O(1)` by index / `O(n)` search | `['a', 'b']` |
| `Set<T>` | Insertion order | **No** (auto-dedupes) | **`O(1)`** `.contains()` | `{'a', 'b'}` |
| `Map<K, V>` | Insertion order | Keys: **No**, Values: Yes | **`O(1)`** by key (`map[k]`) | `{'k': 10}` |

> [!CAUTION]
> Writing `final x = {};` creates an empty **`Map<dynamic, dynamic>`**, NOT a `Set`! For an empty `Set`, always write `<String>{}` or `Set<String>()`.

---

# 2. `List<T>` Step-by-Step

## 2.1 Creating Lists (Growable, Fixed, Generated, Locked)

```dart
void main() {
  final growable = <String>['Dart', 'Flutter'];
  final fixed = List<int>.filled(3, 0);          // Fixed length 3: [0, 0, 0]
  final squares = List<int>.generate(4, (i) => (i + 1) * (i + 1)); // [1, 4, 9, 16]
  final readOnly = List<String>.unmodifiable(growable);

  growable.add('AI');
  print('growable : $growable');
  print('fixed    : $fixed');
  print('squares  : $squares');
  print('readOnly : $readOnly');
}
```

### Output
```txt
growable : [Dart, Flutter, AI]
fixed    : [0, 0, 0]
squares  : [1, 4, 9, 16]
readOnly : [Dart, Flutter]
```

> [!NOTE]
> What happens if you call `fixed.add(5)` or `readOnly.add('X')`? Dart throws `UnsupportedError` because fixed-length and unmodifiable lists cannot change size!

## 2.2 Adding, Removing & Slicing Safely

```dart
void main() {
  final items = ['A', 'B', 'C', 'D', 'E'];
  items.insert(1, 'X');              // Insert at index 1 -> ['A', 'X', 'B', 'C', 'D', 'E']
  items.removeWhere((e) => e == 'X'); // Safe removal by condition

  // sublist(startInclusive, endExclusive)
  final middle = items.sublist(1, 4);
  print('items  : $items');
  print('middle : $middle');
}
```

### Output
```txt
items  : [A, B, C, D, E]
middle : [B, C, D]
```

---

# 3. `Set<T>` & Set Algebra

**Why do we need `Set<T>`?** Automatically removes duplicate tags and turns `.contains()` checks across 50,000 IDs from slow linear scans into instant O(1) lookups.

```dart
void main() {
  final androidTeam = {'Javid', 'Aarav', 'Diya'};
  final iosTeam = {'Diya', 'Meera', 'Javid'};

  print('All devs     : ${androidTeam.union(iosTeam)}');
  print('Both teams   : ${androidTeam.intersection(iosTeam)}');
  print('Android only : ${androidTeam.difference(iosTeam)}');
}
```

### Output
```txt
All devs     : {Javid, Aarav, Diya, Meera}
Both teams   : {Javid, Diya}
Android only : {Aarav}
```

---

# 4. `Map<K, V>` Patterns (`putIfAbsent`, `update`, Destructuring)

```dart
void main() {
  final marks = <String, int>{'Aarav': 80, 'Diya': 92};

  // Add ONLY if key doesn't already exist
  marks.putIfAbsent('Javid', () => 85);
  marks.putIfAbsent('Aarav', () => 0); // Ignored because Aarav exists!

  // Update existing value, OR insert default if missing
  marks.update('Aarav', (old) => old + 5, ifAbsent: () => 50);

  // Clean Dart 3 destructuring over entries:
  for (final MapEntry(:key, :value) in marks.entries) {
    print('$key scored $value');
  }
}
```

### Output
```txt
Aarav scored 85
Diya scored 92
Javid scored 85
```

---

# 5. Lazy `Iterable` Evaluation (Crucial Concept!)

## Simple Meaning

Calling `.where(...)` or `.map(...)` does **NOT** immediately create a brand-new list in memory! It creates a **lazy assembly line (`Iterable`)** that processes elements **one item at a time** only when you call `.toList()`, `.first`, or loop over it.

```mermaid
flowchart LR
    Src["[1, 2, 3, 4, 5, 6]"] -->|"where(isEven)"| Step1["Checks 1(no), 2(YES), 3(no), 4(YES)..."]
    Step1 -->|"map(n * 10)"| Step2["Transforms 2->20, 4->40"]
    Step2 -->|"take(2).toList()"| Out["Stops after item 4! Output: [20, 40]"]
```

```dart
void main() {
  final result = [1, 2, 3, 4, 5, 6]
      .where((n) {
        print('  checking $n');
        return n.isEven;
      })
      .map((n) => n * 10)
      .take(2)
      .toList(); // Stops right after finding 2 & 4 -> NEVER even checks 5 or 6!

  print('Final result: $result');
}
```

### Output
```txt
  checking 1
  checking 2
  checking 3
  checking 4
Final result: [20, 40]
```

---

# 6. Essential Collection Methods (`.fold` vs `.reduce`, `.whereType`, `.expand`)

| Method | What It Does | Safe on Empty List? |
| --- | --- | --- |
| `.where(test)` | Keeps matching items | Yes (`[]`) |
| `.whereType<int>()` | Filters AND narrows mixed list safely to `Iterable<int>` | Yes |
| `.map(fn)` | Converts each item 1-to-1 | Yes |
| `.expand(fn)` | Flattens nested lists (`[[1, 2], [3]]` -> `[1, 2, 3]`) | Yes |
| **`.fold(init, fn)`** | Summarizes into one value starting from `init` | **YES! Returns `init`** |
| **`.reduce(fn)`** | Summarizes using first item as start | **NO! Crashes (`StateError`) on `[]`** |

```dart
void main() {
  final mixed = <Object?>[10, 'skip', 25, null, 15];
  final numbers = mixed.whereType<int>().toList(); // [10, 25, 15]
  final sum = numbers.fold<int>(0, (acc, n) => acc + n);

  final nested = [
    ['Dart', 'Flutter'],
    ['AI'],
  ];
  final flat = nested.expand((group) => group).toList();

  print('Numbers: $numbers | Sum: $sum');
  print('Flattened: $flat');
}
```

### Output
```txt
Numbers: [10, 25, 15] | Sum: 50
Flattened: [Dart, Flutter, AI]
```

---

# 7. Declarative Collection Operators (`if`, `for`, `...`, `...?`)

Build clean dynamic lists inline without calling `.addAll()` repeatedly:

```dart
List<String> buildSidebar({required bool isAdmin, List<String>? extraTabs}) {
  return [
    'Dashboard',
    if (isAdmin) 'Admin Settings',
    for (int i = 1; i <= 2; i++) 'Module $i',
    ...?extraTabs, // Adds nothing if extraTabs is null!
  ];
}

void main() {
  print(buildSidebar(isAdmin: true, extraTabs: ['Help']));
  print(buildSidebar(isAdmin: false));
}
```

### Output
```txt
[Dashboard, Admin Settings, Module 1, Module 2, Help]
[Dashboard, Module 1, Module 2]
```

---

# 8. Sorting & Custom Data Structures

## 8.1 Why `list.sort()` Surprises Beginners

`sort()` changes the original list **in place** and returns `void` (so `final x = items.sort();` fails to compile!). Copy first if keeping the original intact: `final sorted = [...items]..sort();`.

## 8.2 Custom Generic `Stack<T>` (LIFO)

```dart
class Stack<T> {
  final List<T> _items = [];

  void push(T value) => _items.add(value);
  T pop() {
    if (_items.isEmpty) throw StateError('Cannot pop empty Stack');
    return _items.removeLast();
  }

  T? get peek => _items.isEmpty ? null : _items.last;
  bool get isEmpty => _items.isEmpty;
}

void main() {
  final history = Stack<String>()
    ..push('/home')
    ..push('/courses');
  print('Top: ${history.peek} | Popped: ${history.pop()} | Now top: ${history.peek}');
}
```

### Output
```txt
Top: /courses | Popped: /courses | Now top: /home
```

---

# 9. Common Beginner Mistakes

1. **Writing `var s = {};` expecting a `Set`**: Creates `Map<dynamic, dynamic>`. Always write `<String>{}`!
2. **Deleting elements inside `for (final x in list)`**: Throws `ConcurrentModificationError` because you changed length mid-iteration. Use `list.removeWhere((x) => ...)` or iterate over `[...list]`.
3. **Using `.reduce()` on an empty list**: Crashes with `StateError: No element`. Always prefer `.fold(0, ...)`.

---

# 10. Practice Tasks

1. **Word Counter**: Write `Map<String, int> countWords(String text)` using `split` + `Map.update`.
2. **Balanced Brackets**: Write `bool isBalanced(String expr)` checking `'({[]})'` vs `'([)]'` using `Stack<String>`.
3. **Safe Parse & Sum**: Turn `['10', 'oops', '25', '-4']` into the sum of positive integers using `.map(int.tryParse)`, `.whereType<int>()`, `.where(...)`, `.fold(...)`.

<details>
<summary>View Sample Solution (Tasks 1 & 3)</summary>

```dart
Map<String, int> countWords(String text) {
  final freq = <String, int>{};
  for (final word in text.toLowerCase().split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    freq.update(word, (n) => n + 1, ifAbsent: () => 1);
  }
  return freq;
}

void main() {
  print(countWords('Dart is neat and Dart is fast'));

  final raw = ['10', 'oops', '25', '-4'];
  final positiveSum = raw
      .map(int.tryParse)
      .whereType<int>()
      .where((n) => n > 0)
      .fold<int>(0, (sum, n) => sum + n);
  print('Positive sum: $positiveSum'); // 35
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
{dart: 2, is: 2, neat: 1, and: 1, fast: 1}
Positive sum: 35
```

</details>

---

# 11. Quick Check & Interview Questions

<details>
<summary>1. When should you convert a List to a Set before checking .contains()?</summary>

Inside loops or search filters checking thousands of items: `List.contains()` scans sequentially (`O(n)`), whereas `Set.contains()` uses hash buckets (`O(1)` instant lookup).

</details>

<details>
<summary>2. Why does a chained .where().map() stop running early when paired with .take(2)?</summary>

Both `.where()` and `.map()` return lazy `Iterable` objects that yield items on demand. Once `.take(2)` receives two transformed values, iteration halts without touching remaining elements.

</details>

<details>
<summary>3. Why is .fold() safer than .reduce()?</summary>

`.reduce()` crashes with `StateError` if the collection is empty and limits the accumulator to the same element type. `.fold(initialValue, combine)` handles empty collections gracefully and accumulates into any return type.

</details>

---

# 12. Quick Revision & Final Summary

```txt
List / Set / Map → indexed order / unique O(1) lookup / key-value dictionary
{} vs <T>{}      → empty Map vs empty Set
Lazy Iterable    → .where / .map pull items on demand until .toList()
.fold vs .reduce → prefer .fold (safe on empty lists!)
removeWhere      → prevents ConcurrentModificationError during removal
```

---

⬅️ [Previous: Module 04 - Object-Oriented Programming](../04-Object_Oriented_Programming/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 06 - Advanced Language Features](../06-Advanced_Language_Features/Readme.md) ➡️
