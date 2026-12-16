# Complete Dart Programming Curriculum (`01`–`12`)

A complete, beginner-to-professional **Pure Dart Programming** course inside `Flutter_Notes_2026` — covering everything from your very first `main()` function and type system to **Dart 3 Records & Pattern Matching, Sound Null Safety, Asynchronous Streams, Isolates, Garbage Collection, Testing, and SOLID Design Patterns**.

> **Part of the Master Course:** Return to the [Main Flutter & AI Curriculum](../README.md) or read [Module 00: Course Introduction](../00-Course_Introduction_AI_Mobile_and_Flutter/Readme.md).
>
> **Flutter-Focused Quick Recap?** See [Module 27: Dart Essentials for Flutter](../27-Dart_Essentials_for_Flutter/Readme.md) and the 1-page [Flutter & AI Cheatsheet](../CHEATSHEET.md).

---

## How to Use This Track

1. **Study `01` → `12` in order**: Every module is built for maximum clarity and step-by-step understanding:
   - **Plain-English Simple Meaning & Real-Life Analogy** before syntax
   - **One concept at a time** (minimal focused examples, never overloaded walls of code)
   - **Printed `Output:` blocks & Line-by-Line Explanation Tables** under examples
   - **Dry-Run Execution Traces & Mermaid Flow Diagrams** (loops, closures, event loop, isolates, GC)
   - **Common Mistakes, Collapsible Practice Solutions & Quick Check Interview Q&As**
2. **Focus on Pure Dart**: Every example uses standard Dart libraries (`dart:core`, `dart:math`, `dart:convert`, `dart:async`, `dart:isolate`, `dart:io`) so you can run them directly from your terminal or in [DartPad](https://dartpad.dev).
3. **Run & Test Locally**: Test concepts interactively in the companion [`dart_playground/`](dart_playground/bin/main.dart) CLI package (`dart run` and `dart test`).

---

## 12-Module Dart Curriculum Index

| # | Module | Key Topics Covered |
| --- | --- | --- |
| 01 | [Dart Fundamentals](01-Dart_Fundamentals/Readme.md) | `main()`, comments (`//`, `/* */`, `///`), `var`, `final`, `const`, `late`, `Object` vs `dynamic`, `int`, `double`, `num`, `String`, `bool`, `Runes`, operators (arithmetic, relational, logical, bitwise, ternary, cascade `..` / `?..`), JIT vs AOT compilation, `stdin` / `stdout` |
| 02 | [Control Flow & Loops](02-Control_Flow_and_Loops/Readme.md) | `if` / `else if` / `else`, ternary `?:`, `if-case`, classic `switch` statements, **Dart 3 `switch` expressions**, `when` guards, `for`, `for-in`, `while`, `do-while`, `break`, `continue`, labeled loops, exhaustive checking |
| 03 | [Functions & Closures](03-Functions_and_Closures/Readme.md) | Function anatomy, return types, positional & `[optional]` params, `{named}` + `required` + defaults, `=>` arrow syntax, first-class functions & `typedef`, anonymous callbacks, lexical scope & closures, loop-capture pitfall, higher-order functions, recursion, tear-offs |
| 04 | [Object-Oriented Programming](04-Object_Oriented_Programming/Readme.md) | Classes, objects, constructors (default, named, `const`, `factory`, redirecting, initializer lists & `assert`), `_private` library scope, getters/setters, encapsulation, `extends` & `super`, polymorphism & `@override`, `abstract`, implicit `implements`, `mixin` & `with` & `on` linearization, Dart 3 class modifiers (`base`, `interface`, `final`, `sealed`, `mixin class`), `==`/`hashCode`, callable classes |
| 05 | [Collections & Data Structures](05-Collections_and_Data_Structures/Readme.md) | `List` (fixed, growable, `filled`, `generate`, `unmodifiable`), `Set` (`HashSet`, `LinkedHashSet`, set math), `Map` (`putIfAbsent`, `update`, `entries`), **lazy `Iterable` pipelines** (`.map`, `.where`, `.whereType`, `.expand`, `.fold`, `.reduce`, `.any`, `.every`), collection `if`/`for`/spread (`...`, `...?`), `Comparable`, custom `Stack<T>` & `Queue` / LRU cache |
| 06 | [Advanced Language Features](06-Advanced_Language_Features/Readme.md) | Sound Null Safety (`?`, `!`, `late`, `??`, `??=`, `?.`, `?[]`, type promotion rules), Generics (`<T>`, upper bounds, generic methods), Enhanced Enums, `extension` methods & **`extension type`**, Dart 3 Records, Dart 3 Patterns & Destructuring (list, map, object, JSON validation), `typedef`, operator overloading |
| 07 | [Error & Exception Handling](07-Error_and_Exception_Handling/Readme.md) | `Exception` vs `Error`, `try`, `on SpecificType`, `catch (e, s)`, `StackTrace`, `rethrow` vs `throw e`, `finally`, custom exception hierarchies, `assert()`, sealed `Result<T, E>` pattern vs throwing |
| 08 | [Asynchronous Programming](08-Asynchronous_Programming/Readme.md) | Event Loop (**Microtask Queue** vs **Event Queue**), `Future<T>`, `async`/`await`, `Future.wait`/`any`/`(f1, f2).wait`, `Completer<T>`, `Stream<T>` (single-subscription vs broadcast), `async*` + `yield`/`yield*`, `StreamController`, stream operators & subscriptions |
| 09 | [Concurrency, Isolates & Memory](09-Concurrency_Isolates_and_Memory/Readme.md) | Shared-nothing Isolates, `Isolate.run()`, long-lived worker isolates (`Isolate.spawn`, `SendPort`, `ReceivePort`, `Isolate.exit`), sendable vs unsendable objects, Generational Garbage Collection (Scavenger New Space vs Mark-Sweep Old Space), leak prevention |
| 10 | [Libraries, Packages & Project Structure](10-Libraries_Packages_and_Project_Structure/Readme.md) | Library scoping, `import` (`as`, `show`, `hide`, `deferred as`), `export` barrel files, `part`/`part of`, `bin/`, `lib/`, `lib/src/`, `test/`, `pubspec.yaml`, caret versioning `^1.2.3`, Pub Workspaces, `dart pub` commands |
| 11 | [Testing, Debugging & Code Quality](11-Testing_Debugging_and_Code_Quality/Readme.md) | `package:test` (`test`, `group`, `setUp`, `tearDown`), matchers (`equals`, `throwsA`, `isA`, `completion`, `emitsInOrder`), Fakes vs Stubs vs Mocks, `dart:developer` (`log`, `debugger`), `analysis_options.yaml` & `package:lints`, `dart analyze`, `dart fix`, `dart format`, `dart doc` |
| 12 | [Professional Dart: SOLID & Design Patterns](12-Professional_Dart_SOLID_and_Patterns/Readme.md) | Clean code, **SOLID Principles** in idiomatic Dart, Design Patterns (Repository, Factory, Strategy, Observer via `Stream`, Decorator, Singleton pitfalls & DI), layered CLI/backend project architecture, and Capstone **Task Engine** |

---

## Quick Verification (`dart_playground`)

```bash
cd dart_programming/dart_playground
dart pub get
dart analyze
dart test
dart run bin/main.dart
```
