# Module 10: Libraries, Packages & Project Structure

## Topics Covered

```txt
Library scoping & how `_` (underscore) privacy works across files
import syntax (package:, relative paths, as aliases, show, hide, deferred as)
export barrel files & exposing clean public APIs
part / part of (how code generators use them vs why manual files avoid them)
Standard Dart Package Layout (bin/, lib/, lib/src/, test/, example/)
pubspec.yaml & semantic versioning (^1.2.3 caret syntax)
Dart Pub Workspaces (monorepo multi-package management)
Essential `dart pub` & CLI commands (create, get, add, upgrade, publish --dry-run)
Common mistakes, practice tasks & quick check
```

---

# 1. Introduction

As programs grow beyond one `main.dart` file, clean **modular structure** keeps internals private, exposes crisp public APIs, resolves versioned third-party packages reliably via `pub.dev`, and prevents circular import spaghetti.

---

# 2. Package Visibility & Barrel Export Flow (Visual Diagram)

```mermaid
flowchart LR
    SrcA["lib/src/models.dart (_internalHelper hidden)"] --> Barrel["lib/my_pkg.dart (export 'src/models.dart';)"]
    SrcB["lib/src/client.dart"] --> Barrel
    SrcPriv["lib/src/secret_utils.dart (NOT exported)"] -.->|"Internal only"| SrcB
    App["External App / bin/main.dart"] -->|"import 'package:my_pkg/my_pkg.dart';"| Barrel
```

### The Golden Dart Library Rule
- Every `.dart` file is its own **library** (unless linked with `part`).
- Anything placed inside **`lib/src/`** is considered **private implementation detail**—external packages should only import the top-level barrel file (`lib/my_pkg.dart`).

---

# 3. `import` Modifiers (`as`, `show`, `hide`, `deferred as`)

| Syntax | Purpose | Example |
| --- | --- | --- |
| `import 'dart:math';` | Import core SDK library | `sqrt(16)` |
| `import 'package:http/http.dart' as http;` | Namespace prefix avoiding name clashes | `http.get(...)` |
| `import 'utils.dart' show formatMoney;` | Import **only** listed symbols (cleaner namespace) | `formatMoney(50)` |
| `import 'utils.dart' hide legacyParser;` | Import everything **except** listed symbol | Avoids accidental ambiguity |
| `import 'heavy.dart' deferred as heavy;` | Lazy load module on demand (primarily Web JS chunks) | `await heavy.loadLibrary();` |

---

# 4. `export` Barrel Files & `part` / `part of`

## 4.1 Barrel Files (`export`)

Expose multiple clean internal files through a single entry point:

```dart
// lib/banking.dart
library banking;

export 'src/account.dart' show BankAccount;
export 'src/money.dart';
```

## 4.2 `part` and `part of` (When Code Generators Need It)

`part 'user.g.dart';` merges two files into **one single library** so generated code can access `_private` members.
- **DO use** `part` when required by `json_serializable`, `freezed`, or `drift_dev`.
- **DO NOT use** `part` manually to split ordinary classes—prefer separate libraries + `import`/`export` so dependencies remain explicit!

---

# 5. Standard Dart Project & `pubspec.yaml` Anatomy

```txt
my_cli_pkg/
├── bin/
│   └── my_cli_pkg.dart     # Executable entry points (`dart run`)
├── lib/
│   ├── my_cli_pkg.dart     # Public library barrel (`export ...`)
│   └── src/                # Internal modules (never imported directly by consumers)
├── test/
│   └── my_cli_pkg_test.dart
├── analysis_options.yaml   # Lint & compiler strictness config
├── pubspec.yaml            # Package metadata, SDK constraint, dependencies
└── pubspec.lock            # Exact pinned versions (commit for apps, ignore for libraries)
```

### Understanding Caret Syntax (`^1.2.3`) in `pubspec.yaml`

```yaml
name: task_engine
description: Clean modular Dart task package.
version: 1.0.0

environment:
  sdk: ^3.12.0   # Allows >= 3.12.0 and < 4.0.0 (no breaking major upgrades!)

dependencies:
  path: ^1.9.0   # Means >= 1.9.0 and < 2.0.0

dev_dependencies:
  lints: ^5.0.0
  test: ^1.25.0
```

---

# 6. Pub Workspaces & `dart pub` CLI Reference

For multi-package monorepos, Dart 3.5+ supports **Pub Workspaces** in the root `pubspec.yaml` (`resolution: workspace` in child packages + `workspace: [packages/core, apps/cli]`) so all packages share one `pubspec.lock`.

| Command | Action |
| --- | --- |
| `dart create -t console my_app` | Scaffold a runnable CLI Dart project (`package` for reusable libs) |
| `dart pub add <pkg>` | Add dependency automatically to `pubspec.yaml` (`--dev` for `dev_dependencies`) |
| `dart pub get` | Download & resolve `.dart_tool/package_config.json` |
| `dart pub outdated` | Inspect available minor/major dependency updates |
| `dart pub publish --dry-run` | Validate license, README, CHANGELOG, and warnings before publishing to `pub.dev` |

---

# 7. Practice Tasks

1. **Barrel Design**: Split a `Student` class and `GradeCalculator` into `lib/src/student.dart` and `lib/src/grades.dart`, re-exporting them through `lib/academy.dart` using `show`.
2. **Conflict Resolution**: Import `dart:math` (`Point`) and a custom `Point` class in one file using `as geo;` so both coexist without compiler ambiguity.

<details>
<summary>View Sample Solution (Tasks 1 & 2)</summary>

```dart
// lib/academy.dart (Barrel file)
export 'src/grades.dart' show computeGpa;
export 'src/student.dart';

// Conflict-safe import example inside bin/main.dart:
import 'dart:math' as math;

class Point {
  final int x, y;
  const Point(this.x, this.y);
}

void main() {
  const custom = Point(3, 4);
  const mathPt = math.Point<int>(3, 4);
  print('Custom=(${custom.x},${custom.y}) vs Math=${mathPt.magnitude}');
}
```

</details>

---

# 8. Quick Check & Interview Questions

<details>
<summary>1. Why should library authors place internal files inside lib/src/ instead of lib/?</summary>

By Dart convention and `dart analyze` lints (`implementation_imports`), anything under `lib/src/` is private to the package. Callers should only import top-level barrel files directly under `lib/`, letting authors refactor `lib/src/` safely without breaking users.

</details>

<details>
<summary>2. What range of versions does ^2.3.1 match in pubspec.yaml?</summary>

Caret syntax `^2.3.1` matches `>=2.3.1 <3.0.0` (compatible minor and patch updates while blocking potentially breaking `3.0.0` major bumps).

</details>

<details>
<summary>3. Why should apps commit pubspec.lock to Git while reusable library packages often exclude it?</summary>

Applications (CLI/backend/Flutter apps) commit `pubspec.lock` so CI and every teammate build with bit-identical package versions. Reusable libraries want `dart test` in CI to test against the latest compatible dependency ranges (`^`), not stale locked versions.

</details>

---

# 9. Quick Revision & Final Summary

```txt
lib/src/        → internal implementation files (not directly imported externally)
export '...'    → clean barrel file API surface (`show` / `hide` Supported)
as prefix       → resolves symbol name collisions across two packages
^1.2.3          → >=1.2.3 and <2.0.0 Semantic Versioning range
pubspec.lock    → commit for apps; dart pub publish --dry-run checks package quality
```

---

⬅️ [Previous: Module 09 - Concurrency, Isolates & Memory](../09-Concurrency_Isolates_and_Memory/Readme.md) | 🏠 [Dart Track Index](../README.md) | 📘 [Flutter Curriculum](../../README.md) | [Next: Module 11 - Testing, Debugging & Code Quality](../11-Testing_Debugging_and_Code_Quality/Readme.md) ➡️
