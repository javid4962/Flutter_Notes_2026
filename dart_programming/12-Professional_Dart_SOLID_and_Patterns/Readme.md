# Module 12: Professional Dart — Clean Code, SOLID & Design Patterns

## Topics Covered

```txt
Clean Code Rules in Dart (Before vs After comparisons!)
All 5 SOLID Principles explained simply with Bad vs Good Dart code:
  - S: Single Responsibility Principle (SRP)
  - O: Open/Closed Principle (OCP)
  - L: Liskov Substitution Principle (LSP)
  - I: Interface Segregation Principle (ISP)
  - D: Dependency Inversion Principle (DIP)
Essential Design Patterns in Dart:
  - Repository Pattern (hiding DB/API/Files behind clean contracts)
  - Strategy Pattern (using Dart `typedef` functions instead of boilerplate classes)
  - Observer Pattern (using Broadcast Streams cleanly)
  - Decorator Pattern (wrapping extra behavior like Logging without changing core classes)
  - Singleton Pitfalls vs Constructor Dependency Injection
Layered Pure Dart Architecture & Walkthrough of `dart_playground/lib/task_engine/`
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Writing Code Humans Love Maintaining

## Simple Meaning

Anyone can write 100 lines that work **today**. Professional Dart engineering is writing clean, modular code so **6 months later** you can add features or swap databases **without breaking existing logic or rewriting tests**.

---

# 2. Clean Code Quick Habits (Before vs After)

### Habit 1: Guard Clauses (Avoid Deep Arrow-Head Nesting!)

```dart
// BAD (Hard to read nested pyramids):
String processOrderBad(int? qty, bool paid) {
  if (qty != null) {
    if (qty > 0) {
      if (paid) {
        return 'Shipped $qty item(s)';
      } else {
        return 'Unpaid';
      }
    } else {
      return 'Invalid qty';
    }
  }
  return 'Missing qty';
}

// GOOD (Early-return Guard Clauses -> crystal clear & flat!):
String processOrderClean(int? qty, bool paid) {
  if (qty == null) return 'Missing qty';
  if (qty <= 0) return 'Invalid qty';
  if (!paid) return 'Unpaid';
  return 'Shipped $qty item(s)';
}
```

### Habit 2: Immutability (`final` + `copyWith`)
Keep data models immutable (`final String title; final bool done;`) and produce updated copies via `.copyWith(done: true)` so passing models across Streams or Isolates never causes surprise mutations!

---

# 3. Clean Layered Architecture & Dependency Inversion (Diagram)

```mermaid
flowchart TB
    CLI["CLI / UI Entry (bin/main.dart)"] -->|"calls"| Service["TaskService (Business Rules Only)"]
    Service -->|"depends ONLY on interface"| RepoContract["abstract interface class TaskRepository"]
    Mem["InMemoryTaskRepository (Tests / Dev)"] -->|"implements"| RepoContract
    File["JsonFileTaskRepository (Disk Storage)"] -->|"implements"| RepoContract
```

Notice the superpower here: **`TaskService` never mentions files, SQLite, or HTTP!** Swapping storage engines changes zero lines of `TaskService` and zero unit tests.

---

# 4. All 5 SOLID Principles Unpacked With Examples

## 4.1 S — Single Responsibility Principle (SRP)

**Simple Meaning:** One class should own **one clear job**.
- **Violation:** `InvoiceManager` computes tax, connects to SMTP email, AND writes PDF bytes. Changing email credentials forces touching tax code!
- **Fix:** Split into `TaxCalculator`, `InvoiceMailer`, and `InvoicePdfWriter`.

## 4.2 O — Open/Closed Principle (OCP)

**Simple Meaning:** Add new variants (like a new discount type) by **adding new classes**, NOT hacking existing `if/else` chains everywhere!

```dart
abstract interface class DiscountRule {
  double apply(double total);
}

class FlatDiscount implements DiscountRule {
  final double off;
  const FlatDiscount(this.off);
  @override
  double apply(double total) => (total - off).clamp(0, total);
}

class PercentDiscount implements DiscountRule {
  final double percent;
  const PercentDiscount(this.percent);
  @override
  double apply(double total) => total * (1 - percent / 100);
}

// Adding `FestiveBogoDiscount` later requires ZERO edits to checkoutTotal()!
double checkoutTotal(double subtotal, DiscountRule rule) => rule.apply(subtotal);

void main() {
  print('Flat ₹100 off ₹500 -> ₹${checkoutTotal(500, const FlatDiscount(100))}');
  print('20% off ₹500       -> ₹${checkoutTotal(500, const PercentDiscount(20))}');
}
```

### Output
```txt
Flat ₹100 off ₹500 -> ₹400.0
20% off ₹500       -> ₹400.0
```

## 4.3 L — Liskov Substitution Principle (LSP)

**Simple Meaning:** If a function asks for a `Storage`, **any subtype you pass must actually work**—never surprise callers by overriding a method just to `throw UnimplementedError()`!
- **Violation:** Making `ReadOnlyFile implements FileStorage` and crashing on `write()`.
- **Fix:** Separate `ReadableStorage` and `WritableStorage` cleanly!

## 4.4 I — Interface Segregation Principle (ISP)

**Simple Meaning:** Don't force classes to implement huge 10-method interfaces when they only need 2 methods! Keep contracts small and focused:

```dart
abstract interface class TaskReader {
  List<String> listAll();
}

abstract interface class TaskWriter {
  void save(String title);
}
```

## 4.5 D — Dependency Inversion Principle (DIP)

**Simple Meaning:** Pass dependencies **INTO** a class via its constructor (`TaskService(TaskRepository repo)`) instead of creating `final repo = SqliteRepo();` hardcoded inside!

```dart
abstract interface class Notifier {
  void notify(String msg);
}

class ConsoleNotifier implements Notifier {
  @override
  void notify(String msg) => print('[NOTIFY] $msg');
}

class OrderProcessor {
  // Dependency injected via constructor -> trivial to swap FakeNotifier in tests!
  OrderProcessor(this._notifier);
  final Notifier _notifier;

  void completeOrder(String id) {
    _notifier.notify('Order $id confirmed!');
  }
}

void main() {
  OrderProcessor(ConsoleNotifier()).completeOrder('ORD-77');
}
```

### Output
```txt
[NOTIFY] Order ORD-77 confirmed!
```

---

# 5. Essential Design Patterns in Idiomatic Dart

## 5.1 Repository + Observer Pattern (Via Broadcast Stream)

1. **Repository**: Abstracts *where* items live (`getAll`, `save`).
2. **Observer**: `watchAll()` returns a `Stream<List<TaskItem>>` so any listener updates automatically whenever data changes!

See the complete implementation inside [`dart_playground/lib/task_engine/`](../dart_playground/lib/task_engine/task_service.dart).

## 5.2 Strategy Pattern (Dart Function Shorthand!)

Whenever a strategy has just one behavior (like sorting tasks differently), Dart lets you pass a **function type** directly instead of creating tiny wrapper classes:

```dart
typedef SortRule<T> = int Function(T a, T b);

List<T> sortedCopy<T>(List<T> items, SortRule<T> compare) =>
    [...items]..sort(compare);

void main() {
  final words = ['Flutter', 'AI', 'Dart'];
  print('By length: ${sortedCopy(words, (a, b) => a.length.compareTo(b.length))}');
  print('A-Z      : ${sortedCopy(words, (a, b) => a.compareTo(b))}');
}
```

### Output
```txt
By length: [AI, Dart, Flutter]
A-Z      : [AI, Dart, Flutter]
```

## 5.3 Decorator Pattern (Adding Logging Without Touching Core Classes)

Wrap an existing repository in a decorator implementing the **same interface** to add timing, caching, or logging without modifying the original class:

```dart
abstract interface class KeyValueStore {
  String? get(String key);
  void set(String key, String value);
}

class MemoryStore implements KeyValueStore {
  final Map<String, String> _data = {};
  @override
  String? get(String key) => _data[key];
  @override
  void set(String key, String value) => _data[key] = value;
}

class LoggingStoreDecorator implements KeyValueStore {
  LoggingStoreDecorator(this._inner);
  final KeyValueStore _inner;

  @override
  String? get(String key) {
    print('[Log] Reading "$key"');
    return _inner.get(key);
  }

  @override
  void set(String key, String value) {
    print('[Log] Writing "$key" = "$value"');
    _inner.set(key, value);
  }
}

void main() {
  final KeyValueStore store = LoggingStoreDecorator(MemoryStore());
  store.set('theme', 'dark');
  print('Value: ${store.get('theme')}');
}
```

### Output
```txt
[Log] Writing "theme" = "dark"
[Log] Reading "theme"
Value: dark
```

## 5.4 Why Global Singletons Hurt vs Constructor Injection

Writing `Db.instance.save(...)` everywhere hides dependencies and shares dirty state across unit tests. Passing dependencies through constructors makes every class's requirements **explicit and 100% testable**.

---

# 6. Common Beginner Mistakes

1. **Over-engineering simple scripts with 8 interfaces**: Apply SOLID where variation, storage swaps, or test isolation genuinely need abstraction—keep simple utilities simple!
2. **Global mutable Singletons (`Session.current.user = ...`)**: Leaks test state between unit tests and creates hidden coupling.
3. **Returning mutable internal lists (`return _items;`) from Repositories**: Lets outside code do `repo.getAll().clear()`! Always return `List.unmodifiable(_items)`.

---

# 7. Practice Tasks

1. **Capstone Extension**: Inside `dart_playground/lib/task_engine/`, add a `deleteTask(String id)` method returning `Result<void>` and write unit tests covering both existing and missing IDs.
2. **Logging Decorator**: Wrap `InMemoryTaskRepository` with a `LoggingTaskRepository implements TaskRepository` decorator logging every `save()`.
3. **Stacked Discount**: Compose `List<DiscountRule>` inside `applyAllDiscounts(double price, List<DiscountRule> rules)` using `.fold()`.

<details>
<summary>View Sample Solution (Tasks 2 & 3)</summary>

```dart
import 'package:dart_playground/dart_playground.dart';

class LoggingTaskRepo implements TaskRepository {
  LoggingTaskRepo(this._inner, this._log);
  final TaskRepository _inner;
  final void Function(String message) _log;

  @override
  List<TaskItem> getAll() => _inner.getAll();

  @override
  TaskItem? findById(String id) => _inner.findById(id);

  @override
  void save(TaskItem item) {
    _log('Saving [${item.id}]: ${item.title} (done=${item.done})');
    _inner.save(item);
  }

  @override
  Stream<List<TaskItem>> watchAll() => _inner.watchAll();
}
```

</details>

---

# 8. Quick Check & Interview Questions

<details>
<summary>1. How does Dependency Inversion improve unit testing?</summary>

High-level services depend only on `abstract interface` contracts passed via constructors, so production passes `SqliteTaskRepo` while unit tests inject a blazing-fast `InMemoryTaskRepo` Fake in milliseconds.

</details>

<details>
<summary>2. Why return List.unmodifiable(...) from Repository getters?</summary>

Returning the internal mutable `_list` lets accidental caller mutations (`list.clear()` or `list.sort()`) silently corrupt stored state without triggering repository streams or validation.

</details>

<details>
<summary>3. When is a Dart function typedef cleaner than a single-method Strategy class?</summary>

Whenever the behavior needs no persistent internal fields—like comparators, validators, or log formatters—a `typedef` lets callers pass compact inline lambdas or method tear-offs directly.

</details>

---

# 9. Quick Revision & Final Summary

```txt
Guard Clauses    → early returns keep code flat and readable
SOLID in Dart    → small classes + focused interfaces + constructor injection
Repository       → hides RAM / File / SQLite behind one clean contract
Strategy / Stream→ flexible function typedefs + reactive Stream observers
Decorator        → wrap logging/caching around existing interfaces safely
```

---

⬅️ [Previous: Module 11 - Testing, Debugging & Code Quality](../11-Testing_Debugging_and_Code_Quality/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md)
