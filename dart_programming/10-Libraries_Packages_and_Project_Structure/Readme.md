# Module 10: Libraries, Packages & Project Structure

## Topics Covered

```txt
What is a Library in Dart? (Why every `.dart` file is its own library)
How `_` (underscore) privacy works across files vs same file
All `import` styles explained (`dart:`, `package:`, relative, `as`, `show`, `hide`, `deferred`)
Why `lib/src/` exists & how `export` barrel files protect public APIs
`part` and `part of` (when codegen needs them vs why manual code avoids them)
Anatomy of a professional Dart project (`bin/`, `lib/`, `lib/src/`, `test/`, `example/`)
Understanding `pubspec.yaml` line-by-line & Semantic Versioning (`^1.2.3`)
`pubspec.lock` rule (Apps vs Libraries) & Dart Pub Workspaces (Monorepos)
Essential `dart pub` commands (`create`, `add`, `get`, `outdated`, `publish --dry-run`)
Common mistakes, practice tasks, quick check & revision summary
```

---

# 1. Introduction: Modular Code Without Spaghetti

## Simple Meaning & Real-Life Analogy

When writing a 40-line script, everything fits in `main.dart`. When building a 10,000-line product, putting everything in one file becomes impossible to read or test.

Imagine organizing a **restaurant**:
- **`lib/my_package.dart` (Front Counter / Public API)**: Only displays the clean menu items customers should order (`export`).
- **`lib/src/` (Kitchen Internals)**: Stoves, recipes, and raw prep hidden safely from outsiders!
- **`pubspec.yaml` (Supplier Manifest)**: Lists exact ingredient packages and Dart version requirements.

---

# 2. Library Visibility & Barrel Export Diagram

```mermaid
flowchart LR
    SrcA["lib/src/models.dart (_internalId hidden from other files)"] --> Barrel["lib/academy.dart (export 'src/models.dart';)"]
    SrcB["lib/src/grades.dart"] --> Barrel
    Secret["lib/src/crypto_helper.dart (NOT exported!)"] -.->|"Used internally only"| SrcB
    App["bin/main.dart or External App"] -->|"import 'package:academy/academy.dart';"| Barrel
```

### The Golden Visibility Rule in Dart
1. **Every `.dart` file is its own library** automatically.
2. Putting **`_`** before any class, function, or field (`_secretToken`) hides it from **all other files**, while keeping it accessible inside that **same file**.
3. Putting helper files inside **`lib/src/`** marks them as **internal implementation**—callers should import only your top-level barrel file (`lib/academy.dart`)!

---

# 3. Mastering `import` Modifiers

When importing multiple libraries cleanly without name clashes:

| Modifier | Purpose | Example | Plain-English Result |
| --- | --- | --- | --- |
| *(plain)* | Import everything exported | `import 'dart:math';` | All functions like `sqrt()`, `max()` become visible |
| **`as alias`** | Put everything under a namespace | `import 'dart:math' as math;` | Must write `math.Point` (prevents name collisions!) |
| **`show`** | Whitelist ONLY specific symbols | `import 'utils.dart' show slugify;` | Only `slugify` enters scope (clean autocomplete!) |
| **`hide`** | Blacklist one colliding symbol | `import 'dart:math' hide Point;` | Everything except `Point` enters scope |
| **`deferred as`** | Lazy-load heavy code on demand | `import 'chart.dart' deferred as chart;` | Loads when calling `await chart.loadLibrary();` (Web JS splits) |

## 3.1 Solving a Real Name Collision With `as`

Suppose `dart:math` defines `Point` AND your own file `geo.dart` defines `Point`:

```dart
import 'dart:math' as math;

class Point {
  final double x;
  final double y;
  const Point(this.x, this.y);
}

void main() {
  const myPoint = Point(3, 4);
  const mathPoint = math.Point<int>(3, 4);

  print('Mine: (${myPoint.x}, ${myPoint.y}) | Math magnitude: ${mathPoint.magnitude}');
}
```

### Output
```txt
Mine: (3.0, 4.0) | Math magnitude: 5.0
```

---

# 4. `export` Barrel Files vs `part` / `part of`

## 4.1 Clean Barrel File (`export`)

Instead of forcing users to write 5 separate `import` lines, re-export your public API from one barrel file (`lib/academy.dart`):

```dart
// File: lib/academy.dart
export 'src/models.dart' show Student, Course;
export 'src/grades.dart';
```

Now any consumer writes just **one clean import**:
```dart
import 'package:academy/academy.dart';
```

## 4.2 `part` and `part of` (Use Only When Required!)

- `part 'user.g.dart';` literally stitches two `.dart` files into **one single library**, allowing the generated file to read `_private` fields.
- **When to use:** Only when tools like `json_serializable`, `freezed`, or `drift` generate `.g.dart` / `.freezed.dart` files!
- **When NOT to use:** Never use `part` just to split ordinary business classes—prefer normal separate files + `import`/`export` so dependencies stay crystal clear.

---

# 5. Standard Dart Package Folder Layout

```txt
my_dart_app/
├── bin/
│   └── main.dart            # Terminal entry points (`dart run`)
├── lib/
│   ├── my_dart_app.dart     # Public barrel file exporting public classes/functions
│   └── src/                 # Private implementation files (hidden from external callers)
│       ├── models.dart
│       └── engine.dart
├── test/
│   └── engine_test.dart     # Unit tests (`dart test`)
├── example/
│   └── example.dart         # Sample script shown on pub.dev tab
├── analysis_options.yaml    # Lints & strict type rules
├── pubspec.yaml             # Project manifest & dependencies
└── pubspec.lock             # Exact locked dependency graph
```

> [!TIP]
> Notice why real Dart CLI apps put very little code inside `bin/main.dart`: files inside `bin/` cannot be imported by `test/`! Put logic inside `lib/` and have `bin/main.dart` simply call your `lib/` functions so `test/` can test everything cleanly.

---

# 6. `pubspec.yaml` & Caret Versioning (`^1.2.3`)

```yaml
name: task_engine
description: A modular Pure Dart task manager.
version: 1.0.0

environment:
  sdk: ^3.12.0   # Allows Dart >= 3.12.0 and < 4.0.0

dependencies:
  path: ^1.9.0   # Production dependency shipped with your app

dev_dependencies:
  lints: ^5.0.0  # Tools used ONLY while coding & testing (NOT bundled in release!)
  test: ^1.25.0
```

### Decoding Semantic Versioning (`MAJOR.MINOR.PATCH`)

| Syntax | Allowed Versions | Meaning |
| --- | --- | --- |
| `1.2.3` | Only `1.2.3` | Exact pin (too rigid for libraries) |
| **`^1.2.3`** | **`>= 1.2.3` and `< 2.0.0`** | Allows bug fixes (`1.2.4`) & new non-breaking features (`1.5.0`), blocks breaking `2.0.0`! |
| `any` | Any version | Dangerous — builds can break silently at any time! |

### `pubspec.lock`: Commit or Ignore?
- **Applications** (CLI tools, backends, Flutter apps): **Commit `pubspec.lock`** to Git so every teammate builds with identical package versions.
- **Reusable Libraries** (published on `pub.dev`): **Add `pubspec.lock` to `.gitignore`** so CI tests against the latest compatible dependency range.

---

# 7. Pub Workspaces (Dart 3.5+ Monorepos) & Essential CLI Commands

In large teams sharing a `core_models` package across both a server and a Flutter app, **Pub Workspaces** solve one unified `pubspec.lock` at the repo root:

```yaml
# Root pubspec.yaml
name: company_workspace
environment:
  sdk: ^3.12.0
workspace:
  - packages/core_models
  - apps/cli_tool
```

Each child package adds `resolution: workspace` inside its own `pubspec.yaml`.

### Quick CLI Reference

| Command | Purpose |
| --- | --- |
| `dart create -t console my_cli` | Creates a runnable console app (`-t package` for libraries) |
| `dart pub get` | Resolves & downloads packages listed in `pubspec.yaml` |
| `dart pub add http` | Adds `http` dependency cleanly (`--dev` adds to `dev_dependencies`) |
| `dart pub outdated` | Shows which dependencies have newer minor/major updates |
| `dart pub publish --dry-run` | Checks `README`, `CHANGELOG`, `LICENSE`, & warnings before publishing |

---

# 8. Common Beginner Mistakes

1. **Importing another package's `src/` folder (`import 'package:foo/src/internal.dart';`)**: Triggers `implementation_imports` lint warning and can break on minor updates. Always import top-level barrel files!
2. **Putting business logic directly in `bin/main.dart`**: Prevents writing unit tests inside `test/` against that logic. Keep `bin/` thin and logic in `lib/`!
3. **Putting `test` or `lints` inside `dependencies:` instead of `dev_dependencies:`**: Ships unnecessary test tooling inside production dependencies.

---

# 9. Practice Tasks

1. **Barrel Exercise**: Move two classes into `lib/src/`, create `lib/my_lib.dart` exporting only one class publicly via `show`, and verify `bin/main.dart` can access only the exported one cleanly.
2. **Collision Fix**: Import both `dart:math` (`Point`) and a custom `Point` class in one file using `as`.
3. **Caret Check**: Write down the exact `[min, max)` version range allowed by `^0.4.2` vs `^2.1.0` (careful with `0.x.y` pre-1.0 semantics!).

<details>
<summary>View Sample Solution (Task 3 — Semantic Versioning 0.x Rule)</summary>

- `^2.1.0` means **`>= 2.1.0 < 3.0.0`** (blocks major `3.0.0`).
- `^0.4.2` (pre-1.0 special rule!) means **`>= 0.4.2 < 0.5.0`** because before `1.0.0`, minor bumps (`0.5.0`) are treated as potentially breaking changes in Dart/SemVer!

</details>

---

# 10. Quick Check & Interview Questions

<details>
<summary>1. Why can two files NOT share a `_privateField` using `import`?</summary>

In Dart, `_` privacy applies at the **library (file)** boundary. Exporting or importing a file never exposes `_private` symbols to other files—making `lib/src/` + `_` a rock-solid encapsulation boundary.

</details>

<details>
<summary>2. Why should you prefer `export` barrels over `part` / `part of` for hand-written code?</summary>

Files using `part` merge into one giant shared namespace where every file secretly touches every other file's private variables. Normal separate libraries with explicit `import` and `export` keep dependencies visible and maintainable.

</details>

<details>
<summary>3. Why keep `bin/main.dart` tiny and move logic into `lib/`?</summary>

Files inside `lib/` are importable by `test/` (`import 'package:my_app/...'`), whereas `bin/` files are entry scripts and should not be imported by tests or other packages.

</details>

---

# 11. Quick Revision & Final Summary

```txt
lib/ + lib/src/  → public barrel APIs vs private internal implementation files
as / show / hide → avoid name collisions & keep namespaces clean
bin/ vs lib/     → keep bin/ thin so test/ can unit-test everything inside lib/
^1.2.3 vs ^0.4.2 → >=1.2.3 <2.0.0  vs  >=0.4.2 <0.5.0 (pre-1.0 special rule)
pubspec.lock     → commit for apps; gitignore for reusable pub.dev libraries
```

---

⬅️ [Previous: Module 09 - Concurrency, Isolates & Memory](../09-Concurrency_Isolates_and_Memory/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 11 - Testing, Debugging & Code Quality](../11-Testing_Debugging_and_Code_Quality/Readme.md) ➡️
