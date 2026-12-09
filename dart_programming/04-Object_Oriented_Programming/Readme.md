# Module 04: Object-Oriented Programming (OOP) in Dart

## Topics Covered

```txt
Classes & objects (blueprint vs instance)
Instance members vs static members
Constructors: default, named, const, factory, redirecting, initializer lists (: assert)
Encapsulation & library-level privacy (_underscore)
Getters & setters (computed properties & validation)
Inheritance (extends, super constructors, method overriding, @override, polymorphism)
Abstract classes & implicit interfaces (implements)
Mixins (mixin, with, on) & mixin linearization order
Dart 3 Class Modifiers (base, interface, final, sealed, mixin class)
Object equality (==, hashCode) & Callable objects (call())
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Dart is a pure **object-oriented, single-inheritance** programming language with **mixins** and **interfaces**. Designing strong domain models—using immutability, `factory` constructors, `sealed` hierarchies, and clean composition—is what separates maintainable Dart codebases from fragile scripts.

---

# 2. OOP Mechanisms & Dart 3 Class Modifiers (Visual Map)

```mermaid
flowchart LR
    Abs["abstract class Animal"] -->|"extends (1 parent class only)"| Dog["class Dog extends Animal with Swimmer"]
    Mix["mixin Swimmer on Animal"] -->|"with (reuse behavior horizontally)"| Dog
    Int["abstract interface class Printable"] -->|"implements (must override ALL members)"| Dog
    Sealed["sealed class ApiResult"] -->|"exhaustive switch subtypes in same file"| Sub["Success / Failure"]
```

---

# 3. Classes, Constructors & Encapsulation

## 3.1 All 6 Constructor Forms in Dart

```dart
class BankAccount {
  // Library-private fields (visible anywhere inside the SAME .dart file/library!)
  final String owner;
  double _balance;

  // Static constant shared across all instances
  static const double minOpeningBalance = 100.0;

  // 1. Default constructor with Initializer List (: ...) validation BEFORE body runs
  BankAccount(this.owner, double initialDeposit)
      : assert(initialDeposit >= minOpeningBalance, 'Minimum ₹100 required'),
        _balance = initialDeposit;

  // 2. Named constructor (descriptive alternate construction)
  BankAccount.zero(this.owner) : _balance = 0;

  // 3. Redirecting constructor (forwards to primary constructor)
  BankAccount.vip(String owner) : this(owner, 10000);

  // 4. Read-only getter & validating setter
  double get balance => _balance;
  set deposit(double amount) {
    if (amount <= 0) throw ArgumentError('Deposit must be positive');
    _balance += amount;
  }

  // 5. Factory constructor (can return cached instance, subclass, or parsed object!)
  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      json['owner'] as String,
      (json['balance'] as num).toDouble(),
    );
  }
}
```

### Constructor Cheat Table

| Constructor | Syntax | Returns New Instance Always? | Common Use Case |
| --- | --- | --- | --- |
| **Default** | `ClassName(this.a)` | Yes | Standard initialization |
| **Named** | `ClassName.guest()` | Yes | Clear semantic alternative constructors |
| **`const`** | `const Point(this.x)` | Canonicalized at compile time | Immutable value objects & widgets |
| **Redirecting** | `ClassName.sub() : this(...)` | Delegates to another constructor | Avoid duplicating assertions/setup |
| **`factory`** | `factory ClassName.fromJson(...)` | **No** (can return cache or subtype) | JSON deserialization, caches, singletons |

> [!IMPORTANT]
> In Dart, `_private` privacy is **library-scoped (file-scoped)**, NOT class-scoped! Two classes in the **same `.dart` file** can read each other's `_balance`. To keep fields truly hidden from callers, place the class in its own library file (`lib/src/...`).

---

# 4. Inheritance (`extends`), `super` Parameters & Polymorphism

Every class can inherit from **at most one** superclass using `extends`. Dart 2.17+ supports **`super.field`** shorthand directly in subclass constructors:

```dart
abstract class Shape {
  final String label;
  const Shape(this.label);

  // Abstract method: subclasses MUST implement this
  double area();

  void describe() => print('$label area = ${area().toStringAsFixed(2)}');
}

class Circle extends Shape {
  final double radius;
  const Circle(this.radius) : super('Circle'); // Or `super.label` if passed as param

  @override
  double area() => 3.14159 * radius * radius;
}

class Rectangle extends Shape {
  final double width;
  final double height;
  const Rectangle(super.label, this.width, this.height); // Dart 3 super-parameter shorthand!

  @override
  double area() => width * height;
}
```

Notice **Polymorphism**: A `List<Shape>` holding `[Circle(3), Rectangle('Box', 4, 5)]` can call `shape.describe()` uniformly on every item without `if/else` type checks!

---

# 5. `extends` vs `implements` vs `with` (`mixin`)

| Keyword | Intent | Inherits Method Bodies? | Requires Overriding Everything? | How Many Allowed? |
| --- | --- | --- | --- | --- |
| `extends` | "Is a specialization of" | **Yes** | Only abstract methods | **1** |
| `implements` | "Strictly conforms to contract" | **No** (interface only!) | **Yes (ALL fields & methods)** | Unlimited (`A, B, C`) |
| `with` (`mixin`) | "Shares reusable capability" | **Yes** | Only abstract methods in mixin | Unlimited (`M1, M2`) |

### Mixins & Precedence Order (Linearization)

When two mixins define the same method (`log()`), **the last mixin listed after `with` wins**:

```dart
mixin Timestamped {
  DateTime createdAt() => DateTime.now();
  String tag() => 'Timestamped';
}

mixin Auditable {
  String tag() => 'Auditable';
}

class Order with Timestamped, Auditable {}

void main() {
  print(Order().tag()); // Prints 'Auditable' (rightmost mixin wins!)
}
```

Use `on SomeBase` (`mixin Flyable on Bird`) to restrict a mixin so it can only be attached to subclasses of `Bird` (and can call `Bird` methods directly).

---

# 6. Dart 3 Class Modifiers (`base`, `interface`, `final`, `sealed`)

Dart 3 gives library authors strict control over how external files extend or implement their classes:

| Modifier | Extend Outside Library? | Implement Outside Library? | Exhaustive in `switch`? | Constructible? |
| --- | --- | --- | --- | --- |
| *(none)* | Yes | Yes | No | Yes |
| `base` | **Yes** | No | No | Yes |
| `interface` | No | **Yes** | No | Yes |
| **`abstract interface`** | No | **Yes** (Pure Interface!) | No | No |
| **`final`** | **No** | **No** | No | Yes |
| **`sealed`** | **No** | **No** (same library only) | **Yes** | No (implicitly abstract) |

---

# 7. Value Equality (`==` & `hashCode`) and Callable Classes

By default in Dart, two separate instances `Point(1, 2) == Point(1, 2)` evaluate to `false` unless you override `==` and `hashCode` (or use `const` / Dart 3 Records):

```dart
class Point {
  final int x;
  final int y;
  const Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Point && runtimeType == other.runtimeType && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y); // Always pair hashCode with == for Sets & Maps!
}
```

### Callable Class (`call()`)
Implementing `call(...)` lets an object instance be invoked like a function:

```dart
class Greeter {
  final String prefix;
  const Greeter(this.prefix);
  String call(String name) => '$prefix, $name!';
}

void main() {
  const hello = Greeter('Namaste');
  print(hello('Javid')); // Invokes Greeter.call('Javid') -> 'Namaste, Javid!'
}
```

---

# 8. Complete Runnable Example & Breakdown

```dart
sealed class PaymentMethod {
  const PaymentMethod();
  String pay(double amount);
}

class UpiPayment extends PaymentMethod {
  final String vpa;
  const UpiPayment(this.vpa);

  @override
  String pay(double amount) => 'Paid ₹$amount via UPI ($vpa)';
}

class CardPayment extends PaymentMethod {
  final String last4;
  const CardPayment(this.last4);

  @override
  String pay(double amount) => 'Paid ₹$amount via Card ending $last4';
}

void main() {
  final List<PaymentMethod> methods = [
    const UpiPayment('javid@upi'),
    const CardPayment('4242'),
  ];

  for (final method in methods) {
    final badge = switch (method) {
      UpiPayment(:final vpa) => 'UPI [$vpa]',
      CardPayment(:final last4) => 'CARD [****$last4]',
    };
    print('$badge -> ${method.pay(499)}');
  }
}
```

### Code Breakdown

| Line / Keyword | Explanation |
| --- | --- |
| `sealed class PaymentMethod` | Restricts subclasses to this file so `switch (method)` needs zero `default` branch |
| `UpiPayment(:final vpa)` | Dart 3 object pattern matching extracts `method.vpa` directly inside the `switch` arm |
| `method.pay(499)` | Runtime polymorphism dispatches to the concrete subclass implementation |

---

# 9. Common Beginner Mistakes

1. **Overriding `==` without overriding `hashCode`**: Breaks `Set<MyClass>` and `Map<MyClass, ...>` lookups! Always use `Object.hash(...)`.
2. **Writing `class B implements A` when you meant `extends A`**: `implements` strips out all inherited implementations, forcing you to rewrite every method body.
3. **Accessing `this` fields inside `Constructor(this.a) : b = this.a + 1`**: Initializer lists cannot read `this` before construction finishes; bind a constructor parameter `int a` (`ClassName(int a) : a = a, b = a + 1`) instead.

---

# 10. Practice Tasks

1. Create a `Vehicle` hierarchy (`Car`, `ElectricScooter`) with `abstract class Vehicle`, a `BatteryPowered` mixin, and a `factory Vehicle.fromType(String)`.
2. Implement a `Money` value class with `const` constructor, custom `==`, `hashCode`, and `toString()`.
3. Model a `sealed class DownloadState` (`Idle`, `Progress(int percent)`, `Completed(String path)`, `Failed(String reason)`) and format status text using an exhaustive `switch`.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
mixin BatteryPowered {
  int batteryPercent = 100;
  void recharge() => batteryPercent = 100;
}

abstract class Vehicle {
  final String model;
  Vehicle(this.model);
  void move();

  factory Vehicle.fromType(String kind, String model) => switch (kind) {
        'scooter' => ElectricScooter(model),
        _ => Car(model),
      };
}

class Car extends Vehicle {
  Car(super.model);
  @override
  void move() => print('$model driving on highway');
}

class ElectricScooter extends Vehicle with BatteryPowered {
  ElectricScooter(super.model);
  @override
  void move() => print('$model gliding silently ($batteryPercent% battery)');
}

class Money {
  final int paise;
  final String currency;
  const Money(this.paise, [this.currency = 'INR']);

  @override
  bool operator ==(Object other) =>
      other is Money && paise == other.paise && currency == other.currency;

  @override
  int get hashCode => Object.hash(paise, currency);

  @override
  String toString() => '$currency ${(paise / 100).toStringAsFixed(2)}';
}
```

</details>

---

# 11. Quick Check & Interview Questions

<details>
<summary>1. What is the difference between a named constructor and a factory constructor?</summary>

A named constructor (`Class.named()`) always creates a new instance of that exact class. A `factory` constructor uses normal imperative code with `return`, allowing it to return a cached object, a subtype instance, or validate complex JSON before choosing what to return.

</details>

<details>
<summary>2. How does abstract interface class differ from plain abstract class in Dart 3?</summary>

`abstract interface class` prevents external libraries from using `extends`, enforcing pure contract-only `implements` behavior (similar to Java/C# interfaces), whereas `abstract class` allows inheritance with partial implementation.

</details>

<details>
<summary>3. If class C mixes in A and B (class C with A, B) and both define foo(), which runs?</summary>

`B.foo()` runs because mixins are linearized left-to-right on top of the superclass, so the **rightmost** mixin (`B`) overrides earlier ones unless `super.foo()` chains backward.

</details>

---

# 12. Quick Revision & Final Summary

```txt
extends / implements / with → inherit 1 class / implement N contracts / share N mixins
_private                    → library-scoped (file-scoped) privacy in Dart
factory                     → return cached instance, parsed object, or subclass
sealed class                → closed family enabling exhaustive Dart 3 switch matching
== & hashCode               → always override BOTH together via Object.hash(...)
```

---

⬅️ [Previous: Module 03 - Functions & Closures](../03-Functions_and_Closures/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 05 - Collections & Data Structures](../05-Collections_and_Data_Structures/Readme.md) ➡️
