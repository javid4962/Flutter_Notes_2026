# Module 04: Object-Oriented Programming (OOP) in Dart

## Topics Covered

```txt
What is a Class vs an Object? (Blueprint vs House analogy)
Fields, Methods, `this`, & `static` members (instance vs shared state)
Constructors unpacked one-by-one:
  - Default constructor & `this.` shorthand
  - Initializer list (`: assert(...)`) — validating before body runs
  - Named constructors (`Class.guest()`)
  - Redirecting constructors (`: this(...)`)
  - `const` constructors (immutable compile-time objects)
  - `factory` constructors (caching, subclasses & JSON parsing)
Encapsulation (`_private` library-scoped rule!), Getters & Setters
Single Inheritance (`extends`, `super`, Dart 3 super-parameters)
Method Overriding (`@override`) & Runtime Polymorphism
Abstract classes (`abstract`) vs Explicit Contracts (`implements`)
Mixins (`mixin`, `with`, `on`) & Method precedence diagram
Dart 3 Class Modifiers (`base`, `interface`, `abstract interface`, `final`, `sealed`)
Value Equality (`==` & `hashCode`) & Callable Classes (`call()`)
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Classes vs Objects

## Simple Meaning & Real-Life Analogy

Imagine building houses from an architect's blueprint:
- **Class (`class Student`)** = The **blueprint**. It defines what every student *has* (name, marks) and *can do* (greet, study), taking zero space as an actual student yet.
- **Object (`Student('Javid', 95)`)** = A **real house built from that blueprint**. You can create 100 separate objects from one class—each holding its own values!

```dart
class Student {
  // Instance fields (each object gets its own copy)
  String name;
  int marks;

  // Constructor runs when creating the object
  Student(this.name, this.marks);

  // Method (behavior)
  void introduce() {
    print('Hi, I am $name and I scored $marks.');
  }
}

void main() {
  final s1 = Student('Aarav', 88);
  final s2 = Student('Diya', 96);

  s1.introduce();
  s2.introduce();
}
```

### Output
```txt
Hi, I am Aarav and I scored 88.
Hi, I am Diya and I scored 96.
```

---

# 2. Instance vs `static` Members

## Why Do We Need `static`?

- **Instance fields (`student.name`)**: Different per student (`Aarav` vs `Diya`).
- **`static` fields (`Student.totalStudents`)**: Belongs to the **Class itself**, NOT individual objects—shared once across the entire program!

```dart
class CounterTicket {
  static int nextNumber = 1; // Shared across ALL tickets!
  final int ticketId;

  CounterTicket() : ticketId = nextNumber++;
}

void main() {
  final t1 = CounterTicket();
  final t2 = CounterTicket();
  print('t1=${t1.ticketId}, t2=${t2.ticketId}, next=${CounterTicket.nextNumber}');
}
```

### Output
```txt
t1=1, t2=2, next=3
```

---

# 3. Every Constructor Form Unpacked Step-by-Step

## 3.1 Default Constructor + Initializer List (`: assert(...)`)

Initializer lists run **before** the constructor `{ body }`, making them ideal for setting `final` fields and validating rules early:

```dart
class Temperature {
  final double celsius;

  // Initializer list checks condition BEFORE creating the object!
  Temperature(this.celsius)
      : assert(celsius >= -273.15, 'Cannot go below absolute zero!');
}

void main() {
  final room = Temperature(24.5);
  print('Room temp: ${room.celsius}°C');
}
```

### Output
```txt
Room temp: 24.5°C
```

## 3.2 Named & Redirecting Constructors

**Why do we need Named Constructors?** Because Dart does not support overloading `User(a)` and `User(a, b)` with the same name—named constructors (`User.guest()`, `User.fromMap()`) make intent crystal clear!

```dart
class Rectangle {
  final double width;
  final double height;

  // 1. Primary constructor
  Rectangle(this.width, this.height);

  // 2. Named constructor
  Rectangle.unitSquare()
      : width = 1,
        height = 1;

  // 3. Redirecting constructor forwards directly to primary constructor (: this(...))
  Rectangle.square(double size) : this(size, size);

  double get area => width * height;
}

void main() {
  print('Unit: ${Rectangle.unitSquare().area}');
  print('Square(5): ${Rectangle.square(5).area}');
}
```

### Output
```txt
Unit: 1.0
Square(5): 25.0
```

## 3.3 `const` Constructors (Compile-Time Frozen Objects)

If **every field is `final`**, adding `const` allows Dart to reuse identical instances in memory:

```dart
class AppColor {
  final int hex;
  const AppColor(this.hex);
}

void main() {
  const red1 = AppColor(0xFFFF0000);
  const red2 = AppColor(0xFFFF0000);
  print('Same memory instance? ${identical(red1, red2)}');
}
```

### Output
```txt
Same memory instance? true
```

## 3.4 `factory` Constructors (Caching, Subtypes & JSON)

**Simple Meaning:** Regular constructors *always* build a brand-new instance. A `factory` constructor acts like a normal method that uses `return`, letting you:
- Parse external JSON cleanly
- Return an existing cached object
- Return a subclass instance!

```dart
class User {
  final String name;
  final String role;

  const User(this.name, this.role);

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      json['name'] as String,
      (json['role'] as String?) ?? 'Member',
    );
  }
}

void main() {
  final user = User.fromJson({'name': 'Meera'});
  print('${user.name} -> ${user.role}');
}
```

### Output
```txt
Meera -> Member
```

---

# 4. Encapsulation, Library Privacy (`_`) & Getters/Setters

## 4.1 Crucial Dart Rule: `_` Is File-Scoped (Library-Scoped)!

In Java/C++, `private` hides fields **from other classes even in the same file**. In Dart, putting `_` in front of a name (`_balance`) hides it **from other `.dart` files**! Any class inside the **same `.dart` file** can read `_balance`—external files cannot!

## 4.2 Controlled Access via Getters & Validating Setters

```dart
class Wallet {
  double _balance = 0; // Hidden outside this file/library

  // Getter: looks like reading a property (`wallet.balance`), no `()`!
  double get balance => _balance;

  void addFunds(double amount) {
    if (amount <= 0) throw ArgumentError('Amount must be positive');
    _balance += amount;
  }
}

void main() {
  final wallet = Wallet()..addFunds(500);
  print('Current balance: ₹${wallet.balance}');
}
```

### Output
```txt
Current balance: ₹500.0
```

---

# 5. Inheritance (`extends`), `@override`, & Polymorphism

## Simple Meaning & Analogy

- **Inheritance (`extends`)**: A `Dog` *is an* `Animal`. It automatically inherits shared properties (`name`, `eat()`) so you never duplicate common code.
- **Polymorphism ("Many Forms")**: Storing `[Dog(), Cat()]` in one `List<Animal>` and calling `animal.speak()` lets each object respond in its own way!

```dart
abstract class Shape {
  final String label;
  const Shape(this.label);

  double area(); // Abstract method: no body, subclasses MUST implement it!

  void printSummary() => print('$label area = ${area().toStringAsFixed(2)}');
}

class Circle extends Shape {
  final double radius;
  // Dart 3 `super.label` passes directly to parent constructor!
  const Circle(super.label, this.radius);

  @override
  double area() => 3.14159 * radius * radius;
}

class Box extends Shape {
  final double width;
  final double height;
  const Box(super.label, this.width, this.height);

  @override
  double area() => width * height;
}

void main() {
  final shapes = <Shape>[const Circle('Coin', 3), const Box('Card', 4, 5)];
  for (final shape in shapes) {
    shape.printSummary(); // Polymorphic dispatch!
  }
}
```

### Output
```txt
Coin area = 28.27
Card area = 20.00
```

---

# 6. `extends` vs `implements` vs `mixin` (`with`)

```mermaid
flowchart LR
    Abs["abstract class Bird"] -->|"extends (inherit 1 parent)"| Duck["class Duck extends Bird with Swimmer"]
    Mix["mixin Swimmer on Bird"] -->|"with (reuse horizontal code)"| Duck
    Int["abstract interface class Printable"] -->|"implements (must override EVERY member)"| Duck
```

| Keyword | Relationship | Inherits Method Bodies? | Must Override Everything? | Limit |
| --- | --- | --- | --- | --- |
| `extends` | "Is a specialized version of" | **Yes** | Only abstract methods | **1 parent** |
| `implements` | "Signs the exact contract of" | **No!** | **Yes (ALL fields & methods)** | Unlimited |
| `with` (`mixin`) | "Gains plug-in ability" | **Yes** | Only abstract mixin methods | Unlimited |

## 6.1 Mixins & Precedence Order (Which Wins?)

If two mixins define the same method name, **the rightmost mixin after `with` wins**:

```dart
mixin LogConsole {
  String channel() => 'Console';
}

mixin LogFile {
  String channel() => 'File';
}

class AuditService with LogConsole, LogFile {}

void main() {
  print(AuditService().channel()); // LogFile is listed last -> wins!
}
```

### Output
```txt
File
```

Use `on ParentClass` (`mixin Flyable on Bird`) to restrict which classes can attach your mixin.

---

# 7. Dart 3 Class Modifiers (`base`, `interface`, `final`, `sealed`)

| Modifier | `extends` outside file? | `implements` outside file? | Exhaustive in `switch`? | Purpose |
| --- | --- | --- | --- | --- |
| *(plain)* | Yes | Yes | No | Open to all |
| `base` | **Yes** | No | No | Allow subclassing without losing invariants |
| `interface` | No | **Yes** | No | Let external mocks implement contract only |
| **`abstract interface`** | No | **Yes** | No | **Pure clean interface (like Java/C#)** |
| **`final`** | **No** | **No** | No | Lock class hierarchy completely |
| **`sealed`** | Same file only | Same file only | **Yes!** | **Finite states (`Success`, `Error`)** |

---

# 8. Value Equality (`==` & `hashCode`) & Callable Objects (`call()`)

By default, two separate instances `Point(1, 2) == Point(1, 2)` compare **memory addresses** (`false`) unless you override both `==` and `hashCode`:

```dart
class GridPoint {
  final int x;
  final int y;
  const GridPoint(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridPoint && runtimeType == other.runtimeType && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y); // Required for Set & Map lookups!
}

void main() {
  final p1 = GridPoint(2, 5); // Non-const separate objects!
  final p2 = GridPoint(2, 5);
  print('Equal values? ${p1 == p2}');
  print('Set deduped count: ${{p1, p2}.length}');
}
```

### Output
```txt
Equal values? true
Set deduped count: 1
```

Implementing `call(...)` makes an object callable like a function (`final greet = Greeter(); greet('Javid');`).

---

# 9. Common Beginner Mistakes

1. **Overriding `==` without `hashCode`**: `Set` and `Map` lookup keys rely on matching `hashCode` first! Always pair them via `Object.hash(...)`.
2. **Writing `implements` when wanting inherited code**: `class Child implements Parent` throws away `Parent`'s implementations—use `extends` when reusing code.
3. **Expecting `_secret` to be hidden from another class in the SAME `.dart` file**: Dart's `_` hides things at the **file/library** boundary, not per class!

---

# 10. Practice Tasks

1. **Bank Account Hierarchy**: Model `sealed class Account` -> `SavingsAccount` (with interest) and `CurrentAccount`, printing fees using an exhaustive `switch`.
2. **Value Equality Book**: Create a `Book(isbn, title)` overriding `==` and `hashCode` based only on `isbn`, then insert duplicates into a `Set<Book>`.
3. **Mixin Precedence Experiment**: Mix two logging mixins (`ConsoleLog`, `FileLog`) into one class and swap their order to watch precedence flip.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
sealed class Account {
  final String owner;
  const Account(this.owner);
}

class SavingsAccount extends Account {
  final double interestRate;
  const SavingsAccount(super.owner, this.interestRate);
}

class CurrentAccount extends Account {
  const CurrentAccount(super.owner);
}

class Book {
  final String isbn;
  final String title;
  const Book(this.isbn, this.title);

  @override
  bool operator ==(Object other) => other is Book && isbn == other.isbn;

  @override
  int get hashCode => isbn.hashCode;
}

void main() {
  final accounts = <Account>[const SavingsAccount('Javid', 4.5), const CurrentAccount('Shop')];
  for (final acc in accounts) {
    final desc = switch (acc) {
      SavingsAccount(:final owner, :final interestRate) => '$owner earns $interestRate%',
      CurrentAccount(:final owner) => '$owner business checking (0%)',
    };
    print(desc);
  }

  final uniqueBooks = {const Book('978-1', 'Dart'), const Book('978-1', 'Dart 2nd Ed')};
  print('Unique ISBN count: ${uniqueBooks.length}'); // 1
}
```

### Output from the worked solution (Dart 3.14.0)
```txt
Javid earns 4.5%
Shop business checking (0%)
Unique ISBN count: 1
```

</details>

---

# 11. Quick Check & Interview Questions

<details>
<summary>1. Why use a factory constructor instead of a regular named constructor?</summary>

Regular constructors always allocate a fresh object of that exact class. A `factory` constructor can inspect input data first, return a previously cached instance (cache/singleton), or construct and return a concrete subclass.

</details>

<details>
<summary>2. How does abstract interface class prevent misuse compared to abstract class?</summary>

External libraries can `extends` a plain `abstract class` and couple tightly to internal concrete helpers. `abstract interface class` forbids `extends` outside the library—forcing callers to treat it purely as an interface (`implements`).

</details>

<details>
<summary>3. Why can constructor initializer lists NOT access `this` methods?</summary>

Initializer lists run **before** the object's fields finish initializing (`super` hasn't finished yet). Accessing `this` before all non-nullable fields exist would read uninitialized memory.

</details>

---

# 12. Quick Revision & Final Summary

```txt
Class vs Object → blueprint vs live instance
6 Constructors  → default, : initializer list, named, : this() redirect, const, factory
_private        → file/library-scoped privacy in Dart
extends / implements / with → inherit 1 / sign N contracts / share N mixins (last wins!)
sealed / final  → Dart 3 closed hierarchy & exhaustive switch checks
== & hashCode   → always implement BOTH using Object.hash(...)
```

---

⬅️ [Previous: Module 03 - Functions & Closures](../03-Functions_and_Closures/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 05 - Collections & Data Structures](../05-Collections_and_Data_Structures/Readme.md) ➡️
