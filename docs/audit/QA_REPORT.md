# QA report · first implementation pass

Baseline 848760e on Windows, Flutter 3.50.1 and Dart 3.14.0. This report covers the work delivered so far. [Progress](../../PROGRESS.md) tracks the unfinished curriculum.

## Reproduce the checks

| Working directory | Commands | Observed result |
|---|---|---|
| dart_programming/dart_playground | `dart analyze`, `dart test -r expanded` | Clean, 17 passed including four arithmetic tests |
| Same folder | `dart run bin/division.dart`, `dart run bin/arithmetic.dart`, `dart run bin/arithmetic_solutions.dart` | All completed. Minimality held for 3,020 input pairs. |
| demo_app | `flutter analyze --no-pub`, `flutter test --no-pub -r expanded` | Clean, four widget tests passed |
| projects/shopping_cart | `flutter analyze --no-pub`, `flutter test --no-pub -r expanded`, `flutter build web --no-pub --no-wasm-dry-run` | Clean, eight tests passed, web build succeeded |
| Checkout root | `python tools/check_curriculum.py` | Checks local path spelling, section counts, exercises, interview questions and two embedded source files |

Run pub get in each package before using --no-pub on a fresh checkout. The Flutter packages used offline dependency resolution here. Format was applied to new Dart files. The existing demo dependency files were preserved. The cart uses an independent lockfile and requires Flutter ≥3.47 with Dart ^3.13.0.

## Evidence and limits

All original paths appear in the [inventory](REPOSITORY_INVENTORY.md). Structural scans and isolated analysis are separate from a full editorial review. The [module table](MODULE_AUDIT.md) records proposals and source evidence. No unsupported scores were assigned.

- [Dart 01](DART_01_RUNS.md) includes 17 successful output comparisons after editing. [Dart 02–12](DART_02_12_RUNS.md) records 76 extracted program runs. Timing and trace text vary. The revised D08 and D09 examples ran again after editing.
- [Isolated diagnostics](CODE_VALIDATION.md) describe baseline fragments. The [33 assembly notes](SNIPPET_TRIAGE.md) explain context. These Flutter fences were not run. The other Flutter fences with main may still have warnings or runtime issues.
- Changes address inference, late initialization, sensitive logging, modulo, order packing, route results, cache scope, redaction limits, concurrent futures and timer cleanup. The cart compares seven state approaches without ranking performance.
- The web build does not validate browser interaction. External services, native targets, device permissions, screen readers and live AI integrations were not exercised. Local path checks do not validate remote links, fragments or rendered Mermaid.

## Change manifest

A denotes a new file and M denotes an edited file. Paths are relative to the repository root.

```text
A	CHANGELOG.md
A	PROGRESS.md
A	dart_programming/01-Dart_Fundamentals/exercises/arithmetic.md
A	dart_programming/01-Dart_Fundamentals/lessons/09-arithmetic-division-and-modulo.md
A	dart_programming/01-Dart_Fundamentals/solutions/arithmetic.md
A	dart_programming/dart_playground/bin/arithmetic.dart
A	dart_programming/dart_playground/bin/arithmetic_solutions.dart
A	dart_programming/dart_playground/bin/division.dart
A	dart_programming/dart_playground/lib/arithmetic.dart
A	dart_programming/dart_playground/test/arithmetic_test.dart
A	docs/audit/CODE_VALIDATION.md
A	docs/audit/COVERAGE_MATRIX.md
A	docs/audit/DART_01_RUNS.md
A	docs/audit/DART_02_12_RUNS.md
A	docs/audit/IMPROVEMENT_BACKLOG.md
A	docs/audit/MODULE_AUDIT.md
A	docs/audit/QA_REPORT.md
A	docs/audit/REPOSITORY_INVENTORY.md
A	docs/audit/SNIPPET_TRIAGE.md
A	docs/audit/TECHNICAL_CORRECTIONS.md
A	docs/audit/VERSION_VERIFICATION.md
A	docs/roadmap/README.md
A	projects/shopping_cart/.gitignore
A	projects/shopping_cart/README.md
A	projects/shopping_cart/analysis_options.yaml
A	projects/shopping_cart/lib/cart.dart
A	projects/shopping_cart/lib/main.dart
A	projects/shopping_cart/pubspec.lock
A	projects/shopping_cart/pubspec.yaml
A	projects/shopping_cart/test/cart_test.dart
A	projects/shopping_cart/web/index.html
A	tools/check_curriculum.py
M	01-Flutter_SDK_Setup/Readme.md
M	02-Project_Anatomy/Readme.md
M	03-App_entry&MaterialApp/Readme.md
M	07-HotReload&HotRestart/Readme.md
M	18-Material3&Cupertino/Readme.md
M	19-Themeing&Styling/Readme.md
M	20-Assets&Media/Readme.md
M	21-Responsive&AdaptiveUI/Readme.md
M	26-Internationalization/Readme.md
M	28-Navigation_and_Deep_Linking/Readme.md
M	29-State_Management/Readme.md
M	32-Backend_Integration_Firebase_Supabase_Custom/Readme.md
M	35-Payments_Analytics_and_Auth_Flows/Readme.md
M	36-Testing_and_QA/Readme.md
M	39-Web_Desktop_and_Embedded/Readme.md
M	45-AI_Production_Guardrails_and_Capstone/Readme.md
M	AI_POWERED_FLUTTER_SYLLABUS.md
M	CHEATSHEET.md
M	README.md
M	dart_programming/01-Dart_Fundamentals/Readme.md
M	dart_programming/02-Control_Flow_and_Loops/Readme.md
M	dart_programming/03-Functions_and_Closures/Readme.md
M	dart_programming/04-Object_Oriented_Programming/Readme.md
M	dart_programming/05-Collections_and_Data_Structures/Readme.md
M	dart_programming/06-Advanced_Language_Features/Readme.md
M	dart_programming/07-Error_and_Exception_Handling/Readme.md
M	dart_programming/08-Asynchronous_Programming/Readme.md
M	dart_programming/09-Concurrency_Isolates_and_Memory/Readme.md
M	demo_app/README.md
```
