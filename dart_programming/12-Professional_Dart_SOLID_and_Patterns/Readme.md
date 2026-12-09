# Module 12: Professional Dart — Clean Code, SOLID & Design Patterns

## Topics Covered

```txt
Clean Code Principles in Dart (immutability, small single-purpose functions, guard clauses)
SOLID Principles explained cleanly in idiomatic Dart
Essential Design Patterns:
  - Repository Pattern (separating storage/API from domain logic)
  - Factory & Named Construction Pattern
  - Strategy Pattern (classes OR clean function typedefs!)
  - Observer Pattern via Broadcast Streams
  - Decorator / Adapter Pattern
  - Dependency Injection vs Singleton anti-patterns
Layered Pure Dart Project Architecture
Mini Capstone Design: Modular Task & Expense Engine (`dart_playground`)
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

Syntax gets your program compiling; **architecture and design principles** keep it changeable a year later without breaking everything when requirements change. In this final module, you bring together OOP, `sealed` classes, interfaces, Streams, and tests into clean, production-grade Dart design.

---

# 2. Clean Layered Architecture & Dependency Inversion (Visual Diagram)

```mermaid
flowchart TB
    CLI["Presentation / CLI Layer (bin/main.dart)"] -->|"calls"| Service["Application / Use-Case Service (TaskService)"]
    Service -->|"depends ONLY on interface"| RepoInterface["abstract interface class TaskRepository"]
    InMem["InMemoryTaskRepository"] -->|"implements"| RepoInterface
    FileJson["JsonFileTaskRepository"] -->|"implements"| RepoInterface
```

Notice the **Dependency Inversion** arrow: `InMemoryTaskRepository` and `JsonFileTaskRepository` depend on the domain interface—`TaskService` **never** knows or cares whether tasks live in RAM, SQLite, JSON files, or PostgreSQL!

---

# 3. The 5 SOLID Principles in Idiomatic Dart

## S — Single Responsibility Principle (SRP)
> *"A class or module should have one clear reason to change."*

- **Bad**: `InvoiceManager` calculates taxes, prints to console, AND writes SQLite rows.
- **Good**: `TaxCalculator` computes totals; `InvoicePrinter` formats strings; `InvoiceRepository` handles persistence.

## O — Open/Closed Principle (OCP)
> *"Open for extension, closed for modification."*

Adding a new discount tier shouldn't force rewriting `switch` statements in 6 places—define a strategy interface or function type:

```dart
abstract interface class DiscountRule {
  double apply(double amount);
}

class FlatDiscount implements DiscountRule {
  final double off;
  const FlatDiscount(this.off);
  @override
  double apply(double amount) => (amount - off).clamp(0, amount);
}

class PercentDiscount implements DiscountRule {
  final double percent;
  const PercentDiscount(this.percent);
  @override
  double apply(double amount) => amount * (1 - percent / 100);
}
```

## L — Liskov Substitution Principle (LSP)
> *"Subtypes must be safely usable wherever the base type is expected."*

Never override a method just to `throw UnimplementedError()` (e.g., making `ReadOnlyStorage implements Storage` and throwing inside `save()`). Split `Reader` and `Writer` instead!

## I — Interface Segregation Principle (ISP)
> *"Keep interfaces small and role-focused."*

```dart
abstract interface class ReadableStore<T> {
  Future<List<T>> loadAll();
}

abstract interface class WritableStore<T> {
  Future<void> save(T item);
}
```

## D — Dependency Inversion Principle (DIP)
> *"Pass dependencies IN via constructors instead of instantiating concrete implementations inside classes."*

```dart
class CheckoutService {
  // Constructor Injection: easy to test with FakePaymentGateway!
  CheckoutService(this._gateway);
  final PaymentGateway _gateway;

  Future<bool> pay(double amount) => _gateway.charge(amount);
}

abstract interface class PaymentGateway {
  Future<bool> charge(double amount);
}
```

---

# 4. Essential Design Patterns in Modern Dart

## 4.1 Repository Pattern + Observer Pattern (`Stream`)

Combine a clean storage interface with a `.broadcast()` Stream so listeners stay updated without coupling:

```dart
import 'dart:async';

class TaskItem {
  final String id;
  final String title;
  final bool done;

  const TaskItem({required this.id, required this.title, this.done = false});

  TaskItem copyWith({bool? done}) =>
      TaskItem(id: id, title: title, done: done ?? this.done);
}

abstract interface class TaskRepository {
  List<TaskItem> getAll();
  void save(TaskItem item);
  Stream<List<TaskItem>> watchAll();
}

class InMemoryTaskRepository implements TaskRepository {
  final Map<String, TaskItem> _store = {};
  final _changes = StreamController<List<TaskItem>>.broadcast();

  @override
  List<TaskItem> getAll() => List.unmodifiable(_store.values);

  @override
  void save(TaskItem item) {
    _store[item.id] = item;
    _changes.add(getAll());
  }

  @override
  Stream<List<TaskItem>> watchAll() => _changes.stream;

  Future<void> dispose() => _changes.close();
}
```

## 4.2 Strategy Pattern (Dart Function Shortcut!)

In Java you often need small strategy classes; in Dart, **a function `typedef` often IS the cleanest Strategy pattern**:

```dart
typedef SortStrategy<T> = int Function(T a, T b);

List<T> sortWith<T>(List<T> items, SortStrategy<T> strategy) =>
    [...items]..sort(strategy);
```

## 4.3 Singleton Pitfalls vs Constructor Injection

While Dart supports `static final instance = MyDb._();`, **global singletons hurt testing** because tests cannot swap in fakes cleanly. Prefer **constructor injection** (passing shared instances down from `main()` or a lightweight service locator).

---

# 5. Putting It All Together: Capstone Task Engine Architecture

Inside [`dart_playground/lib/task_engine/`](../dart_playground/lib/task_engine/task_service.dart), all 12 modules combine into a testable engine:
- Immutable models (`TaskItem` + `copyWith`)
- Exhaustive `sealed class TaskResult<T>`
- Segregated `TaskRepository` interface + `InMemoryTaskRepository` with broadcast `Stream`
- Clean `TaskService` business rules verified with `package:test` unit tests!

---

# 6. Common Beginner Mistakes

1. **Over-engineering tiny scripts with 10 interfaces**: Apply SOLID where variation or testability actually exists—don't add an interface for every helper class that never varies.
2. **Global mutable Singletons (`AppState.instance.user = ...`)**: Creates hidden dependencies that leak state between unit tests.
3. **Mutating input lists inside services**: Returning `List.unmodifiable(...)` or `[...items]` prevents external callers from corrupting repository internals.

---

# 7. Practice Tasks

1. **Decorator Pattern**: Wrap `TaskRepository` in a `LoggingTaskRepository` that logs every `save()` call before delegating to the inner repository.
2. **File-Backed Swap**: Implement a `JsonFileTaskRepository implements TaskRepository` (`dart:io` + `dart:convert`) and swap it into `TaskService` without touching a single line of `TaskService`.
3. **Strategy Checkout**: Add a `CouponDiscount` rule to `DiscountRule` and unit-test stacking rules cleanly.

<details>
<summary>View Sample Solution (Task 1 — Logging Decorator on TaskRepository)</summary>

```dart
class LoggingTaskRepository implements TaskRepository {
  LoggingTaskRepository(this._inner, this._logger);
  final TaskRepository _inner;
  final void Function(String msg) _logger;

  @override
  List<TaskItem> getAll() => _inner.getAll();

  @override
  void save(TaskItem item) {
    _logger('Saving task [${item.id}]: ${item.title} (done=${item.done})');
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
<summary>1. How does Dependency Inversion make unit testing effortless?</summary>

Because high-level services accept abstractions (`abstract interface class TaskRepository`) via constructor parameters instead of hardcoding SQLite/HTTP clients inside `main` methods, tests pass a fast in-memory Fake repository with zero network or disk setup.

</details>

<details>
<summary>2. Why prefer copyWith() on immutable models instead of mutable setters?</summary>

Immutable objects guarantee safe sharing across Streams, Isolates, and UI rebuilds—nothing can mutate an object out from under another listener's feet, and value comparisons remain predictable.

</details>

<details>
<summary>3. When is a Dart function typedef better than a 1-method abstract Strategy class?</summary>

When the strategy has only a single behavior (`int Function(Task a, Task b)` comparator or `void Function(String)` logger), a `typedef` avoids boilerplate wrapper classes and supports inline lambdas and tear-offs directly.

</details>

---

# 9. Quick Revision & Final Summary

```txt
SRP / ISP / DIP → small focused roles + interface contracts + constructor injection
Repository      → isolates data sources (RAM / File / API) behind clean interfaces
copyWith()      → safe immutable updates without accidental side effects
Strategy / Stream → composable behavior via typedefs + reactive Observer notifications
Congrats!       → Ready to build Dart CLIs, Serverpod backends, & Flutter + AI apps!
```

---

⬅️ [Previous: Module 11 - Testing, Debugging & Code Quality](../11-Testing_Debugging_and_Code_Quality/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md)
