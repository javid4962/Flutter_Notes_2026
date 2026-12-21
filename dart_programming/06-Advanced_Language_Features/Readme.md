# Module 06: Advanced Language Features (Dart 3 Mastery)

## Topics Covered

```txt
Sound Null Safety deep dive:
  - Why nulls crash apps & how `?` protects you at compile time
  - All null-aware operators (`?.`, `?..`, `?[i]`, `??`, `??=`, `!`)
  - Flow analysis & type promotion (plus mutable-field gotcha!)
Generics (`<T>`, generic classes, bounded `<T extends num>`)
Enhanced Enums (fields, const constructors, methods, interfaces)
Extension Methods (`extension on Type`)
Dart 3 Extension Types (`extension type`) — zero-cost wrappers explained cleanly!
Dart 3 Records (positional & named multi-values, equality)
Dart 3 Patterns & Destructuring (list, map, record, object & JSON validation)
`typedef` aliases & Operator Overloading (`operator +`, `operator *`)
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Sound Null Safety Deep Dive

## Simple Meaning & Why Do We Need It?

In older languages, **any** variable could secretly contain `null` ("empty / missing"). Calling `.length` on `null` caused the famous **NullPointerException crash** in production.

In **Sound Null Safety**:
- `String name = 'Javid';` → **Non-nullable**: compiler guarantees it is NEVER `null`.
- `String? nickname = null;` → **Nullable** (`?`): might be `null`, so Dart forces you to handle the empty case safely before calling `.length` or `.toUpperCase()`!

```mermaid
flowchart LR
    Var["String? nickname"] -->|"if (nickname == null) return;"| Promoted["Compiler promotes nickname -> non-null String!"]
    Var -->|"nickname?.length ?? 0"| Chain["Safe fallback chain (int, never null)"]
    Var -->|"nickname!"| Risk["Forced unwrap (crashes if null!)"]
```

## 1.1 Null-Aware Operators Unpacked

| Operator | Plain-English Meaning | Example | Result if Left Is `null` |
| --- | --- | --- | --- |
| `?.` | Read property/method ONLY if non-null | `nick?.length` | Evaluates to `null` (no crash!) |
| `??` | Provide fallback value when left is `null` | `nick ?? 'Guest'` | `'Guest'` |
| `??=` | Store value ONLY if variable is `null` | `nick ??= 'Guest';` | Stores `'Guest'` |
| `?..` | Null-aware cascade (skip entire chain if `null`) | `ctrl?..clear()` | Does nothing cleanly |
| `?[i]` | Safe list/map indexing on nullable container | `items?[0]` | `null` |
| `!` | "Trust me, it isn't `null`" assertion | `nick!.length` | **Crashes at runtime (`TypeError`)!** |

## 1.2 Flow Promotion & The Mutable-Field Gotcha

```dart
int safeLength(String? input) {
  if (input == null) return 0; // Early exit proves input is NOT null below!
  return input.length;         // Compiler promotes input -> `String` cleanly!
}

class Profile {
  String? bio; // Mutable public field!

  int bioLength() {
    // if (bio == null) return 0;
    // return bio.length; // Error: external subclass/getter could mutate mutable field!

    // FIX: copy into a local `final` variable first -> promotes safely!
    final currentBio = bio;
    if (currentBio == null) return 0;
    return currentBio.length;
  }
}

void main() {
  print('safeLength(null)  = ${safeLength(null)}');
  print('safeLength("hi")  = ${safeLength("hi")}');
  final p = Profile()..bio = 'Dart Dev';
  print('bioLength         = ${p.bioLength()}');
}
```

### Output
```txt
safeLength(null)  = 0
safeLength("hi")  = 2
bioLength         = 8
```

---

# 2. Generics (`<T>` & Bounded Type Parameters)

## Simple Meaning & Why Do We Need It?

Instead of writing `IntBox`, `StringBox`, and `UserBox` separately, **Generics** add a **type placeholder `<T>`** so one class works safely with any type without losing autocomplete or type checking.

```dart
// Bounded generic: T must be `int` or `double` (`num`)
T clampNumber<T extends num>(T value, T minVal, T maxVal) {
  if (value < minVal) return minVal;
  if (value > maxVal) return maxVal;
  return value;
}

class ResponseBox<T> {
  final int statusCode;
  final T data;
  const ResponseBox(this.statusCode, this.data);
}

void main() {
  print(clampNumber<int>(150, 0, 100));
  print(clampNumber<double>(3.5, 0.0, 10.0));
  const res = ResponseBox<String>(200, 'Loaded');
  print('${res.statusCode}: ${res.data}');
}
```

### Output
```txt
100
3.5
200: Loaded
```

---

# 3. Enhanced Enums

## Why Do We Need Enhanced Enums?

Plain enums (`enum Role { admin, guest }`) only hold labels. Dart's **Enhanced Enums** act like immutable classes that carry descriptions, icons, colors, and methods directly on every constant!

```dart
enum HttpMethod {
  get('GET', isSafe: true),
  post('POST', isSafe: false),
  delete('DELETE', isSafe: false);

  const HttpMethod(this.verb, {required this.isSafe});
  final String verb;
  final bool isSafe;
}

void main() {
  for (final method in HttpMethod.values) {
    print('${method.verb} -> idempotent/safe? ${method.isSafe}');
  }
}
```

### Output
```txt
GET -> idempotent/safe? true
POST -> idempotent/safe? false
DELETE -> idempotent/safe? false
```

---

# 4. `extension` Methods vs Dart 3 `extension type`

## 4.1 `extension` Methods (Add Helper Methods to Built-In Classes!)

Even though `String` belongs to Dart's SDK, extensions let you attach `.capitalized` directly onto every `String`:

```dart
extension StringCleanX on String {
  String get capitalized {
    final t = trim();
    if (t.isEmpty) return t;
    return '${t[0].toUpperCase()}${t.substring(1)}';
  }
}

void main() {
  print('  flutter & dart '.capitalized);
}
```

### Output
```txt
Flutter & dart
```

## 4.2 Dart 3 `extension type` (Zero-Cost ID Protection)

**Problem:** Functions taking `(String userId, String orderId)` are dangerously easy to swap by mistake!
**Solution:** Wrap them in an **`extension type`**. At compile time, `UserId` and `OrderId` cannot be mixed up; at runtime, it compiles directly to a raw `String` with **zero extra heap wrapper allocation**!

```dart
extension type const UserId(String raw) {
  bool get isValid => raw.startsWith('usr_');
}

extension type const OrderId(String raw) {}

void cancelOrder(UserId user, OrderId order) {
  print('User ${user.raw} cancelled ${order.raw}');
}

void main() {
  const uid = UserId('usr_101');
  const oid = OrderId('ord_999');
  cancelOrder(uid, oid);
  // cancelOrder(oid, uid); // COMPILE ERROR! Swap caught before running!
}
```

### Output
```txt
User usr_101 cancelled ord_999
```

---

# 5. Dart 3 Records & Pattern Matching

## 5.1 Records (Returning Multiple Values Cleanly!)

Previously, returning both `min` and `max` forced you to create a `MinMaxResult` class or return an untyped `List`. **Records** bundle fields concisely with built-in structural `==`:

```dart
({int min, int max}) findBounds(List<int> nums) {
  var low = nums.first;
  var high = nums.first;
  for (final n in nums) {
    if (n < low) low = n;
    if (n > high) high = n;
  }
  return (min: low, max: high);
}

void main() {
  final bounds = findBounds([14, 3, 92, 47]);
  // Destructure named record fields into local variables:
  final (:min, :max) = bounds;
  print('Min=$min, Max=$max');
  print('Equal records? ${(10, 'ok') == (10, 'ok')}');
}
```

### Output
```txt
Min=3, Max=92
Equal records? true
```

## 5.2 Pattern Matching on Lists, Maps & JSON Payloads

Validating JSON traditionally required 10 lines of `is Map`, `containsKey`, and `as String` casts. Dart 3 **Map & List Patterns** validate shape AND bind variables cleanly at once:

```dart
String parseOrderPayload(Object payload) => switch (payload) {
      {'id': int id, 'items': [String firstItem, ...]} when id > 0 =>
        'Order #$id (first: $firstItem)',
      {'id': int id} when id <= 0 => 'Invalid non-positive ID: $id',
      _ => 'Malformed payload',
    };

void main() {
  print(parseOrderPayload({'id': 42, 'items': ['Book', 'Pen']}));
  print(parseOrderPayload({'id': -1, 'items': ['Pen']}));
  print(parseOrderPayload({'broken': true}));
}
```

### Output
```txt
Order #42 (first: Book)
Invalid non-positive ID: -1
Malformed payload
```

---

# 6. `typedef` Aliases & Operator Overloading

```dart
typedef GeoPoint = ({double lat, double lng});

class Vector2D {
  final double x;
  final double y;
  const Vector2D(this.x, this.y);

  Vector2D operator +(Vector2D other) => Vector2D(x + other.x, y + other.y);
  Vector2D operator *(double scale) => Vector2D(x * scale, y * scale);

  @override
  String toString() => 'Vector2D($x, $y)';
}

void main() {
  const GeoPoint home = (lat: 16.5, lng: 80.6);
  final moved = (const Vector2D(3, 4) + const Vector2D(1, 2)) * 2;
  print('Home: $home | Vector: $moved');
}
```

### Output
```txt
Home: (lat: 16.5, lng: 80.6) | Vector: Vector2D(8.0, 12.0)
```

---

# 7. Common Beginner Mistakes

1. **Using `!` everywhere (`user!.name!.length`)**: Just one unexpected `null` crashes your app. Prefer `user?.name?.length ?? 0` or `if (user != null)`.
2. **Expecting `extension` methods to work on `dynamic`**: Extensions are resolved **statically** at compile time, so `(val as dynamic).myExtensionMethod()` throws `NoSuchMethodError`!
3. **Treating `extension type` as runtime security**: Someone can still write `uid as String` at runtime—`extension type` guards **compile-time** mistakes cleanly without runtime cost.

---

# 8. Practice Tasks

1. **Email `extension type`**: Create `extension type const EmailAddress(String value)` with a `bool get isValid` getter checking `@` and `.`.
2. **List Destructuring**: Match `[first, ...middle, last]` cleanly on `[10, 20, 30, 40, 50]` using a pattern variable or `if-case`.
3. **Currency Enum**: Build `enum Currency { inr('₹', 1.0), usd('\$', 84.0), eur('€', 91.0) }` with a `double toInr(double amount)` method.

<details>
<summary>View Sample Solution (Tasks 1, 2 & 3)</summary>

```dart
extension type const EmailAddress(String value) {
  bool get isValid => value.contains('@') && value.contains('.');
}

enum Currency {
  inr('₹', 1.0),
  usd('\$', 84.0),
  eur('€', 91.0);

  const Currency(this.symbol, this.inrRate);
  final String symbol;
  final double inrRate;

  double toInr(double amount) => amount * inrRate;
}

void main() {
  const email = EmailAddress('javid@dev.io');
  print('Valid email? ${email.isValid}');

  final numbers = [10, 20, 30, 40, 50];
  if (numbers case [final first, ...final middle, final last]) {
    print('first=$first, middle=$middle, last=$last');
  }

  print('10 USD in INR: ₹${Currency.usd.toInr(10)}');
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
Valid email? true
first=10, middle=[20, 30, 40], last=50
10 USD in INR: ₹840.0
```

</details>

---

# 9. Quick Check & Interview Questions

<details>
<summary>1. Why doesn't a nullable public class field promote automatically after `if (field != null)`?</summary>

Because between the null check and the next read, a getter override or callback could alter that field. Copying it to a local `final` variable (`final f = obj.field; if (f != null) ...`) guarantees immutability within the function scope so the compiler promotes it immediately.

</details>

<details>
<summary>2. What is the difference between extension methods and extension types?</summary>

An `extension` adds extra methods/getters onto an **existing type** (like adding `.capitalized` to `String`). An `extension type` creates a distinct **compile-time wrapper type** (like `UserId`) over a representation type (`String`) with zero runtime wrapper object overhead.

</details>

<details>
<summary>3. Why do Records make great Map keys without overriding == or hashCode?</summary>

Dart Records provide built-in structural equality (`(1, 'a') == (1, 'a')` is `true`) and matching `hashCode` across all positional and named fields automatically.

</details>

---

# 10. Quick Revision & Final Summary

```txt
?. / ?? / ??=   → handle null gracefully; copy nullable fields locally to promote
Generics <T>    → type-safe reusable containers + upper bounds `<T extends num>`
Enhanced Enum   → holds const fields & methods cleanly per enum constant
extension type  → compile-time type safety (UserId vs OrderId) at 0 runtime cost
Records/Patterns→ multiple return values + expressive JSON destructuring
```

---

⬅️ [Previous: Module 05 - Collections & Data Structures](../05-Collections_and_Data_Structures/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 07 - Error & Exception Handling](../07-Error_and_Exception_Handling/Readme.md) ➡️
