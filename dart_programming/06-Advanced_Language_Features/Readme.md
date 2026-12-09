# Module 06: Advanced Language Features (Dart 3 Mastery)

## Topics Covered

```txt
Sound Null Safety deep dive (?, !, late, ?., ??, ??=, ?[], flow type promotion)
Generics (<T>, bounded <T extends num>, generic classes & methods)
Enhanced Enums (fields, constructors, methods, interfaces)
Extension methods & Dart 3 Extension Types (zero-cost compile-time wrappers)
Dart 3 Records (positional & named fields, multiple returns, structural equality)
Dart 3 Patterns & Destructuring (list, map, record, object, JSON validation)
typedef aliases (functions, generics, records)
Operator overloading (operator +, ==, [])
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Modern Dart (Dart 3+) goes far beyond Java-style classes. Features like **Sound Null Safety**, **Records**, **Pattern Matching**, **Enhanced Enums**, **Generics**, and **Extension Types** let the compiler catch entire classes of bugs before your program ever runs.

---

# 2. Sound Null Safety Flow & Promotion (Visual Diagram)

```mermaid
flowchart LR
    Var["String? rawInput"] -->|"if (rawInput == null) return;"| Promoted["Compiler promotes rawInput -> non-null String!"]
    Var -->|"rawInput?.length ?? 0"| SafeChain["Safe null-aware chain (returns int, never null)"]
    Var -->|"rawInput!"| Risk["Risky runtime assertion (crashes if null!)"]
```

### Flow Analysis Promotion Rules (When It Works vs Fails!)

```dart
int safeLength(String? text) {
  if (text == null) return 0; // Definite exit!
  return text.length;         // Promoted to non-nullable `String` automatically
}

class UserBox {
  String? nickname;
  int brokenPromotion() {
    if (nickname == null) return 0;
    // return nickname.length; // Compile error on mutable fields before promotion copy!
    final copy = nickname;     // Copy into local `final` variable first -> promotes safely!
    return copy != null ? copy.length : 0;
  }
}
```

### Null-Aware Cheat Operators

| Operator | Meaning | Example |
| --- | --- | --- |
| `?.` | Call property/method only if non-null | `user?.email` |
| `?..` | Null-aware cascade (skips entire chain if target is null) | `ctrl?..clear()..dispose();` |
| `?[i]` | Index safely on nullable list/map | `items?[0]` |
| `??` | Fallback value when left side is `null` | `name ?? 'Anonymous'` |
| `??=` | Assign only when variable is currently `null` | `cache ??= compute();` |
| `late` | Promises compiler it will be assigned before first read (`LateInitializationError` if not!) | `late final String token;` |

---

# 3. Generics (`<T>` & Bounded Type Parameters)

Generics prevent duplicating identical container logic for `int`, `String`, and `User` while maintaining strict type checking.

```dart
// Bounded generic: T must be a `num` (int or double)
T clampValue<T extends num>(T value, T minVal, T maxVal) {
  if (value < minVal) return minVal;
  if (value > maxVal) return maxVal;
  return value;
}

class ApiEnvelope<T> {
  final int statusCode;
  final T payload;
  const ApiEnvelope(this.statusCode, this.payload);
}

void main() {
  print(clampValue<int>(150, 0, 100));       // 100
  print(clampValue<double>(3.5, 0.0, 10.0)); // 3.5
  const res = ApiEnvelope<String>(200, 'OK');
  print('${res.statusCode}: ${res.payload}');
}
```

---

# 4. Enhanced Enums (Dart 2.17+)

Dart enums are full classes: they can hold `final` fields, `const` constructors, methods, getters, and implement interfaces!

```dart
enum HttpMethod implements Comparable<HttpMethod> {
  get('GET', isSafe: true),
  post('POST', isSafe: false),
  delete('DELETE', isSafe: false);

  const HttpMethod(this.verb, {required this.isSafe});
  final String verb;
  final bool isSafe;

  @override
  int compareTo(HttpMethod other) => verb.compareTo(other.verb);
}

void main() {
  print('${HttpMethod.get.verb} safe? ${HttpMethod.get.isSafe}'); // GET safe? true
}
```

---

# 5. Extensions vs Extension Types (Dart 3.3+)

## 5.1 `extension` Methods (Add Capabilities to Existing Types)

```dart
extension StringFormattingX on String {
  String get capitalized {
    final trimmed = trim();
    if (trimmed.isEmpty) return trimmed;
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }
}
```

## 5.2 `extension type` (Zero-Cost Compile-Time Wrappers!)

Wrap primitive types like `int` or `String` so you never accidentally mix up a `UserId` with an `OrderId` — with **zero object allocation overhead at runtime**:

```dart
extension type const UserId(String raw) {
  bool get isValid => raw.startsWith('usr_');
}

void deleteUser(UserId id) => print('Deleting user ${id.raw}');

void main() {
  const uid = UserId('usr_42');
  deleteUser(uid);
  // deleteUser('usr_42'); // Compile ERROR! Prevents passing plain String where UserId is expected
}
```

---

# 6. Dart 3 Records & Patterns (Destructuring & JSON Validation)

## 6.1 Records (Lightweight Anonymous Multi-Values)

```dart
// Function returning 2 values cleanly without creating a wrapper class!
(double min, double max) minMax(List<double> nums) {
  var low = nums.first, high = nums.first;
  for (final n in nums) {
    if (n < low) low = n;
    if (n > high) high = n;
  }
  return (low, high);
}

void main() {
  final (minVal, maxVal) = minMax([4.5, 1.2, 9.8, 3.0]); // Destructured!
  print('Min=$minVal, Max=$maxVal');

  // Records have structural equality automatically:
  print((10, 'dart') == (10, 'dart')); // true!
}
```

## 6.2 Pattern Matching & Safe JSON Validation

Combine `switch` / `if-case` with Map + List + Type patterns to validate external JSON safely without noisy casts:

```dart
void parseApiUser(Object json) {
  if (json case {'id': int id, 'name': String name, 'roles': [String primaryRole, ...]}) {
    print('Valid User #$id: $name (primary role: $primaryRole)');
  } else {
    print('Malformed JSON payload: $json');
  }
}
```

---

# 7. `typedef` Aliases & Operator Overloading

```dart
typedef JsonMap = Map<String, Object?>;
typedef GeoCoord = ({double lat, double lng});

class Vector2D {
  final double x;
  final double y;
  const Vector2D(this.x, this.y);

  Vector2D operator +(Vector2D other) => Vector2D(x + other.x, y + other.y);
  Vector2D operator *(double scale) => Vector2D(x * scale, y * scale);

  @override
  String toString() => 'Vector2D($x, $y)';
}
```

---

# 8. Complete Runnable Example & Breakdown

```dart
extension type const OrderId(int value) {}

sealed class ParseOutcome {}
class ValidOrder extends ParseOutcome {
  final OrderId id;
  final List<String> tags;
  ValidOrder(this.id, this.tags);
}
class InvalidOrder extends ParseOutcome {
  final String reason;
  InvalidOrder(this.reason);
}

ParseOutcome parseOrderJson(Object raw) => switch (raw) {
      {'orderId': int id, 'tags': List<Object?> items} when id > 0 => ValidOrder(
          OrderId(id),
          items.whereType<String>().toList(),
        ),
      {'orderId': int id} when id <= 0 => InvalidOrder('Order ID must be > 0'),
      _ => InvalidOrder('Missing required order fields'),
    };

void main() {
  final samples = [
    {'orderId': 101, 'tags': ['urgent', 'fragile']},
    {'orderId': -3, 'tags': []},
    'not-a-map',
  ];

  for (final sample in samples) {
    switch (parseOrderJson(sample)) {
      case ValidOrder(:final id, :final tags):
        print('Parsed Order #$id with tags $tags');
      case InvalidOrder(:final reason):
        print('Rejected: $reason');
    }
  }
}
```

---

# 9. Common Beginner Mistakes

1. **Overusing `!` (null assertion)**: Crashes with `Null check operator used on a null value`. Replace with `?.`, `??`, or an `if (x != null)` check.
2. **Expecting `late` variables to stay `null`-safe without checking**: Accessing an uninitialized `late` variable crashes at runtime—avoid `late` unless initialization is guaranteed 100% before read.
3. **Treating `extension type` as strict runtime encapsulation**: Remember an extension type can still be cast (`as String`) to its underlying representation at runtime; its main protection is compile-time type safety and zero allocation overhead.

---

# 10. Practice Tasks

1. **`swap<T>` + `minMax`**: Write a function returning `(int count, double average, int max)` as a Record from `List<int>`.
2. **Enhanced `OrderStatus` Enum**: Add `label` and `canCancel` boolean fields to `pending`, `shipped`, `delivered`, `cancelled`.
3. **Email `extension type`**: Create `extension type const EmailAddress(String value)` with `isValid` and test passing it cleanly.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
enum OrderStatus {
  pending('Pending Dispatch', canCancel: true),
  shipped('In Transit', canCancel: false),
  delivered('Delivered', canCancel: false),
  cancelled('Cancelled', canCancel: false);

  const OrderStatus(this.label, {required this.canCancel});
  final String label;
  final bool canCancel;
}

({int count, double avg, int max}) statsOf(List<int> nums) {
  if (nums.isEmpty) return (count: 0, avg: 0, max: 0);
  var sum = 0;
  var best = nums.first;
  for (final n in nums) {
    sum += n;
    if (n > best) best = n;
  }
  return (count: nums.length, avg: sum / nums.length, max: best);
}

void main() {
  final summary = statsOf([10, 40, 25, 85]);
  print('${summary.count} items, avg=${summary.avg}, max=${summary.max}');
  print(OrderStatus.pending.canCancel); // true
}
```

</details>

---

# 11. Quick Check & Interview Questions

<details>
<summary>1. Why doesn't if (myObject.nullableField != null) automatically promote a mutable class field in Dart?</summary>

Because between checking the getter and reading it a second time, a getter override or callback could theoretically mutate the field back to `null`! Copying it to a local `final` variable (`final val = myObject.nullableField;`) allows immediate flow promotion. (Note: private `final` fields in Dart 3.2+ *can* promote directly!)

</details>

<details>
<summary>2. What makes Dart 3 extension types faster than regular wrapper classes?</summary>

Regular wrapper classes allocate a new heap object (`Box(42)`). An `extension type` exists only at compile time—at runtime it compiles down directly to the raw underlying representation (`42`) with zero wrapper allocation.

</details>

<details>
<summary>3. Do Dart Records require overriding == and hashCode manually?</summary>

**No.** Records automatically compute structural `==` and `hashCode` across all positional and named fields, making them ideal as composite `Map` keys (`Map<(int row, int col), String>`).

</details>

---

# 12. Quick Revision & Final Summary

```txt
Null Safety     → prefer ??, ?., local `final` copy promotion; avoid !
Generics <T>    → reuse containers safely; bound with <T extends Base>
Enhanced Enum   → holds const fields, constructors & methods cleanly
extension type  → zero-allocation compile-time ID / unit safety
Records/Patterns→ lightweight multiple returns + declarative JSON validation
```

---

⬅️ [Previous: Module 05 - Collections & Data Structures](../05-Collections_and_Data_Structures/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 07 - Error & Exception Handling](../07-Error_and_Exception_Handling/Readme.md) ➡️
