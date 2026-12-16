# Dart Essentials for Flutter Developers

## Topics Covered

```txt
Variables (var, final, const), Data types & Operators
Control Flow (if/else, switch, for, while, break, continue)
Functions (positional, optional, named, arrow, closures)
Collections (List, Set, Map, .map(), .where(), collection-if / spread)
Exception Handling (try, catch, on, finally, custom Exception)
Null safety (?, !, late, ??, ?.)
OOP in Dart (classes, constructors, abstract, implements, extends)
Mixins (mixin, with, on)
Extension methods & extension types
Generics (<T>, bounded generics)
Dart 3 Records & Destructuring
Pattern Matching & switch expressions
Sealed classes & exhaustive handling
Futures, async / await & Future.wait
Streams & StreamController
Isolates & Isolate.run()
Common mistakes & practice tasks
```

---

# 1. Introduction

Flutter apps are written in **Dart**. Understanding Dart's fundamentals, type system, modern Dart 3 features, and asynchronous programming prevents most runtime crashes and makes widget trees cleaner and safer.

> **Simple Meaning:** Module `27` gives you every Dart skill needed directly inside Flutter screens (`BuildContext`, `State`, `async`/`await`, `sealed` states, Records). Want full step-by-step mastery with beginner analogies, dry-run traces, and `dart test` exercises? Study the **[12-Module Pure Dart Curriculum](../dart_programming/README.md)**:
>
> | Topic Here | Full Deep-Dive Module |
> | --- | --- |
> | Variables, Operators, Control Flow, Functions | [01 Fundamentals](../dart_programming/01-Dart_Fundamentals/Readme.md), [02 Control Flow](../dart_programming/02-Control_Flow_and_Loops/Readme.md), [03 Functions & Closures](../dart_programming/03-Functions_and_Closures/Readme.md) |
> | Classes, Constructors, Mixins, Collections | [04 OOP](../dart_programming/04-Object_Oriented_Programming/Readme.md), [05 Collections](../dart_programming/05-Collections_and_Data_Structures/Readme.md) |
> | Null Safety, Generics, Records, Patterns, Errors | [06 Advanced Dart 3](../dart_programming/06-Advanced_Language_Features/Readme.md), [07 Errors & Result](../dart_programming/07-Error_and_Exception_Handling/Readme.md) |
> | Async Event Loop, Streams, Isolates & GC | [08 Async](../dart_programming/08-Asynchronous_Programming/Readme.md), [09 Isolates & Memory](../dart_programming/09-Concurrency_Isolates_and_Memory/Readme.md) |

---

# 1A. Dart Fundamentals (Variables, Control Flow, Functions, Collections & Errors)

## 1A.1 Variables, `var`, `final`, `const`, and Data Types

| Keyword | Can Reassign? | Known At | Use Case |
| --- | --- | --- | --- |
| `var` / explicit type | Yes | Runtime | Mutable local state (`count++`) |
| `final` | **No** (set once) | Runtime | API results, widget fields (`final String name;`) |
| `const` | **No** | Compile time | Fixed UI widgets & constants (`const SizedBox(height: 16)`) |

```dart
void basicsDemo() {
  int age = 24;
  double price = 199.50;
  String name = 'Javid';
  bool isEnrolled = true;

  var city = 'Vijayawada';       // Inferred as String
  final loginTime = DateTime.now(); // Set once at runtime
  const appTitle = 'Flutter AI';    // Compile-time constant

  // String interpolation ($variable or ${expression})
  print('$name ($age) from $city - Total: ₹${price * 2} at $loginTime ($appTitle, $isEnrolled)');
}
```

Output:
```txt
Javid (24) from Vijayawada - Total: ₹399.0 at 2026-12-16 ... (Flutter AI, true)
```

> **Plain-English Rule:** Prefer `const` for fixed compile-time values (`const EdgeInsets.all(16)`), `final` for values loaded once at runtime (`final userId = ...`), and `var` only when a local variable needs reassignment.

## 1A.2 Operators & Control Flow (`if/else`, `switch`, `for`, `while`)

```dart
void controlFlowDemo(int score, String grade) {
  // 1. if / else and ternary operator
  final status = score >= 50 ? 'Pass' : 'Fail';
  print('Status: $status');

  // 2. Classic switch statement
  switch (grade) {
    case 'A':
      print('Excellent');
    case 'B':
      print('Good');
    default:
      print('Keep practicing');
  }

  // 3. for, for-in, and while loops
  for (int i = 1; i <= 3; i++) {
    if (i == 2) continue; // Skips 2
    print('Step $i');
  }

  for (final item in ['Dart', 'Flutter', 'AI']) {
    print(item);
  }

  int retries = 0;
  while (retries < 2) {
    retries++;
  }
}
```

## 1A.3 Functions (Positional, Optional, Named, Arrow & Closures)

Flutter widgets use **named parameters** (`required` or default values) almost everywhere:

```dart
// Arrow function (single-expression shorthand)
int square(int n) => n * n;

// Named parameters (most common in Flutter)
String greetUser({required String name, String role = 'Learner'}) {
  return 'Hello $name ($role)';
}

// Optional positional parameter in [brackets]
String formatTag(String label, [String prefix = '#']) => '$prefix$label';

// Higher-order function & closure
void runAction(int times, void Function(int index) action) {
  for (int i = 0; i < times; i++) {
    action(i);
  }
}
```

## 1A.4 Collections (`List`, `Set`, `Map` & `.map` / `.where` / `.fold`)

| Collection | Ordered? | Unique Items? | Syntax |
| --- | --- | --- | --- |
| `List<T>` | Yes | No | `['Apple', 'Banana']` |
| `Set<T>` | Insertion order | **Yes** | `{'Dart', 'Flutter'}` |
| `Map<K, V>` | Key-value pairs | Unique keys | `{'name': 'Javid', 'score': 95}` |

```dart
void collectionsDemo() {
  final prices = <int>[100, 250, 80, 400];

  // Filter items > 100 and apply 10% discount
  final discounted = prices
      .where((p) => p > 100)
      .map((p) => p * 0.9)
      .toList(); // [225.0, 360.0]

  final total = prices.fold<int>(0, (sum, p) => sum + p); // 830

  final uniqueTags = {'flutter', 'ai', 'flutter'}; // {'flutter', 'ai'}
  final user = <String, dynamic>{'name': 'Javid', 'isPro': true};
  print('$discounted | total=$total | tags=$uniqueTags | user=${user['name']}');
}
```

Output:
```txt
[225.0, 360.0] | total=830 | tags={flutter, ai} | user=Javid
```

## 1A.5 Exception Handling (`try`, `on`, `catch`, `finally`, Custom Exception)

```dart
class InsufficientBalanceException implements Exception {
  final String message;
  const InsufficientBalanceException(this.message);

  @override
  String toString() => 'InsufficientBalanceException: $message';
}

void withdraw(double balance, double amount) {
  try {
    if (amount > balance) {
      throw const InsufficientBalanceException('Not enough funds');
    }
    print('Remaining: ${balance - amount}');
  } on InsufficientBalanceException catch (e) {
    print('Handled domain error: ${e.message}');
  } catch (e, stackTrace) {
    print('Unexpected error: $e\n$stackTrace');
  } finally {
    print('Transaction attempt finished');
  }
}
```

Output (`withdraw(500, 750)`):
```txt
Handled domain error: Not enough funds
Transaction attempt finished
```

---

# 2. Sound Null Safety

## 2.1 Nullable vs Non-Nullable Types (`?`)

By default in Dart, variables cannot hold `null`. Adding `?` allows `null`:

```dart
String name = 'Javid';   // Non-nullable: cannot be null
String? nickname;        // Nullable: starts as null
```

## 2.2 Null-Aware Operators (`?.`, `??`, `??=`)

| Operator | Meaning | Example |
| --- | --- | --- |
| `?.` | Call only if not null | `user?.name` |
| `??` | Provide default fallback if null | `nickname ?? 'Guest'` |
| `??=` | Assign only if currently null | `cache ??= loadCache();` |

```dart
void printUserLength(String? username) {
  final int length = username?.length ?? 0;
  debugPrint('Length: $length');
}
```

## 2.3 Null Assertion (`!`) vs Safe Promotion

`!` tells Dart "I guarantee this is not null" — if you are wrong, it throws a runtime crash (`Null check operator used on a null value`). Prefer `if (value != null)` type promotion instead:

```dart
// Avoid unless guaranteed:
// final len = username!.length;

// Safe type promotion:
if (username != null) {
  debugPrint('Uppercase: ${username.toUpperCase()}'); // Promoted to String
}
```

## 2.4 `late` Keyword

`late` promises Dart that a non-nullable variable will be initialized before it is read (common for controllers initialized in `initState()`):

```dart
late final AnimationController controller; // Initialized once in initState()
late String lazyValue = expensiveCompute(); // Computed lazily on first access
```

---

# 3. Object-Oriented Programming in Dart

## 3.1 Named, `const`, `factory`, and Redirecting Constructors

```dart
class User {
  final String id;
  final String name;
  final String role;

  // Generative const constructor
  const User({
    required this.id,
    required this.name,
    this.role = 'member',
  });

  // Named constructor
  const User.admin({required String id, required String name})
      : this(id: id, name: name, role: 'admin');

  // Factory constructor (can return cached instance or parse JSON)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      role: (json['role'] as String?) ?? 'member',
    );
  }
}
```

## 3.2 `extends` vs `implements` vs `abstract`

| Keyword | Purpose |
| --- | --- |
| `abstract class` | Defines a contract or partial base class that cannot be instantiated directly |
| `extends` | Inherits implementation and fields from one superclass |
| `implements` | Treats a class as an interface; you must override every method/getter |

```dart
abstract class AuthRepository {
  Future<User?> currentUser();
}

class FirebaseAuthRepository implements AuthRepository {
  @override
  Future<User?> currentUser() async => const User(id: '1', name: 'Javid');
}
```

---

# 4. Mixins (`mixin`, `with`, `on`)

Mixins let you reuse methods and properties across unrelated classes without single-inheritance limits (for example, `SingleTickerProviderStateMixin` in Flutter):

```dart
mixin LoggerMixin {
  void logInfo(String message) => debugPrint('[INFO] $message');
}

// Restrict mixin to State subclasses using `on`
mixin MountedSafeMixin<T extends StatefulWidget> on State<T> {
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }
}

class _MyScreenState extends State<MyScreen>
    with LoggerMixin, MountedSafeMixin<MyScreen> {
  void update() {
    logInfo('Updating UI');
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
```

---

# 5. Extension Methods & Extension Types

## 5.1 Extension Methods (`extension ... on ...`)

Add helper methods or getters to existing types like `BuildContext`, `String`, or `DateTime` without subclassing:

```dart
extension ContextThemeX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  double get screenWidth => MediaQuery.sizeOf(this).width;
}

extension StringCapitalizeX on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

// Usage in build(BuildContext context):
// Text('flutter'.capitalized, style: TextStyle(color: context.colors.primary))
```

## 5.2 Extension Types (Zero-Cost Wrappers in Dart 3.3+)

Extension types wrap an existing type at compile time with zero runtime allocation overhead (great for type-safe IDs):

```dart
extension type const UserId(String value) {
  bool get isValid => value.startsWith('usr_');
}

void fetchOrders(UserId id) {
  debugPrint('Fetching for ${id.value}');
}
```

---

# 6. Generics (`<T>`)

Generics let classes and functions work safely with any type while preserving compile-time type checking:

```dart
class ApiResponse<T> {
  final T? data;
  final String? error;

  const ApiResponse.success(this.data) : error = null;
  const ApiResponse.failure(this.error) : data = null;

  bool get isSuccess => error == null;
}

// Bounded generic: T must extend num
T clampValue<T extends num>(T value, T min, T max) {
  if (value < min) return min;
  if (value > max) return max;
  return value;
}
```

---

# 7. Dart 3 Records & Destructuring

Records are lightweight, anonymous, immutable value types for returning multiple values from a function without creating a wrapper class:

```dart
// Positional + named fields in a Record
(double lat, double lng, {String label}) getLocation() {
  return (16.5062, 80.6480, label: 'Vijayawada');
}

void showLocation() {
  // Destructuring into local variables
  final (lat, lng, :label) = getLocation();
  debugPrint('$label -> $lat, $lng');
}
```

---

# 8. Pattern Matching & `switch` Expressions

Modern Dart `switch` expressions return values directly, support destructuring, and enforce exhaustiveness:

```dart
String describeHttpStatus(int code) => switch (code) {
  >= 200 && < 300 => 'Success',
  401 || 403 => 'Unauthorized',
  404 => 'Not Found',
  >= 500 => 'Server Error',
  _ => 'Unknown ($code)',
};

// Pattern matching on JSON maps safely
void parseUser(Object json) {
  if (json case {'name': String name, 'age': int age}) {
    debugPrint('$name is $age years old');
  }
}
```

---

# 9. `sealed` Classes & Exhaustive State Modeling

A `sealed` class restricts all direct subclasses to the same library. The Dart compiler knows every possible subtype, so `switch` expressions require **no `default` branch** and warn you if you miss a state:

```dart
sealed class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final String userName;
  AuthAuthenticated(this.userName);
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

Widget buildAuthView(AuthState state) => switch (state) {
  AuthInitial() => const Text('Please sign in'),
  AuthLoading() => const CircularProgressIndicator(),
  AuthAuthenticated(:final userName) => Text('Welcome, $userName'),
  AuthError(:final message) => Text('Error: $message'),
};
```

---

# 10. Collections, Spread (`...`) & Collection `if` / `for`

Inside Flutter `children: []` lists, collection `if`, `for`, and spread (`...`) keep UI code declarative:

```dart
Column(
  children: [
    const Text('Header'),
    if (isLoggedIn) const Text('Welcome back!'),
    for (final item in items) ListTile(title: Text(item)),
    ...extraWidgets, // Spreads a List<Widget> inline
  ],
)
```

---

# 11. `Future`, `async` / `await`, and `Future.wait`

A `Future<T>` represents a single asynchronous result that completes later (API call, disk read, timer):

```dart
Future<String> fetchProfile() async {
  await Future.delayed(const Duration(seconds: 1));
  return 'Javid';
}

// Run independent async calls in parallel with Future.wait!
Future<void> loadDashboard() async {
  try {
    final results = await Future.wait([
      fetchProfile(),
      fetchNotificationsCount(),
    ]);
    debugPrint('Profile: ${results[0]}, Alerts: ${results[1]}');
  } catch (e) {
    debugPrint('Failed: $e');
  }
}

Future<int> fetchNotificationsCount() async => 4;
```

---

# 12. `Stream` & `StreamController`

A `Stream<T>` delivers **zero or more values over time** (real-time chat messages, sensor events, auth state changes, search debouncing):

```dart
import 'dart:async';

class CounterStreamService {
  final StreamController<int> _controller = StreamController<int>.broadcast();
  int _count = 0;

  Stream<int> get stream => _controller.stream;

  void increment() {
    _count++;
    _controller.add(_count);
  }

  void dispose() {
    _controller.close(); // Always close StreamControllers to prevent memory leaks!
  }
}

// Creating a stream with async* and yield
Stream<int> countdown(int from) async* {
  for (int i = from; i >= 0; i--) {
    await Future.delayed(const Duration(seconds: 1));
    yield i;
  }
}
```

---

# 13. Isolates & `Isolate.run()`

Dart runs on a single event loop per isolate. Heavy synchronous work (parsing huge JSON files, encrypting data, resizing images) on the main UI isolate drops frames. Offload heavy CPU work using `Isolate.run()`:

```dart
import 'dart:convert';
import 'dart:isolate';

Future<List<dynamic>> parseLargeJsonInBackground(String rawJson) async {
  return await Isolate.run(() {
    return jsonDecode(rawJson) as List<dynamic>;
  });
}
```

---

# 14. Common Beginner Mistakes

1. **Using `!` everywhere**: Causes `Null check operator used on a null value` crashes. Use `??` or `if (x != null)`.
2. **Awaiting sequential calls when they can run in parallel**: Use `Future.wait([...])` when calls are independent.
3. **Forgetting to close `StreamController` / cancel `StreamSubscription`**: Causes memory leaks when widgets dispose.
4. **Blocking the main isolate**: Running heavy loops/JSON parsing in `build()` freezes animations; use `Isolate.run()`.

---

# 15. Practice Tasks

1. Create a `sealed class Result<T>` with `Success<T>` and `Failure<T>` and switch over it exhaustively.
2. Write an extension on `DateTime` that returns `'Today'`, `'Yesterday'`, or formatted `dd/MM/yyyy`.
3. Write a `countdown(10)` stream using `async*` and listen to it in Dart.
4. Offload parsing a 10,000-item JSON string using `Isolate.run()`.

<details>
<summary>View Sample Solution (Tasks 1 & 2 — Sealed Result & DateTime Extension)</summary>

```dart
sealed class Result<T> {
  const Result();
}
class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
}
class Failure<T> extends Result<T> {
  final String error;
  const Failure(this.error);
}

extension DateLabelX on DateTime {
  String toFriendlyLabel() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    if (date == today) return 'Today';
    if (date == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
  }
}
```

</details>

---

# 15A. Quick Check & Interview Questions

<details>
<summary>1. What is the difference between final and const in Dart?</summary>

`final` is assigned once at runtime (e.g., `final now = DateTime.now()`), whereas `const` is evaluated at **compile time** and canonicalized so identical `const` widgets share one memory instance across rebuilds.

</details>

<details>
<summary>2. Why should you prefer Future.wait([...]) over awaiting two independent API calls sequentially?</summary>

Awaiting them one after another sums their latencies (`1s + 1s = 2s`). `Future.wait` starts both concurrently and completes when the slower call finishes (`max(1s, 1s) = 1s`).

</details>

<details>
<summary>3. What makes sealed classes paired with Dart 3 switch expressions safer than traditional enums or inheritance?</summary>

`sealed` classes let each subtype carry different fields (unlike plain enums) while enabling the Dart compiler to verify exhaustiveness so adding a new subtype immediately flags every unhandled `switch`.

</details>

---

# 16. Quick Revision & Final Summary

```txt
Null safety  → ? nullable, ?? fallback, avoid !
Mixins       → share behavior across classes with `with`
Extensions   → add methods to existing classes cleanly
Records      → return multiple values without boilerplate classes
Sealed class → exhaustive compile-time state handling
Future       → single async value; use Future.wait for parallelism
Stream       → multiple async values over time; always close controllers
Isolate.run  → run heavy CPU work off the UI thread
```

---

⬅️ [Previous: Module 26](../26-Internationalization/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 28](../28-Navigation_and_Deep_Linking/Readme.md) ➡️
