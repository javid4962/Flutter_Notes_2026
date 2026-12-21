# Baseline findings · 848760e

Source paths are linked in the [module table](MODULE_AUDIT.md). Lines refer to the original checkout.

| Source | Classification | Evidence and repair |
|---|---|---|
| README usage vs syllabus stages 1–3 | Needs restructuring | 00–46 introduces callbacks before D03. Put Dart first. |
| D01 L197 | Incorrect generalization | An uninitialized var can be dynamic. Explain initialized inference separately. |
| D01 L240, 273–287 | Poor demonstration | Lazy evaluation requires an initializer. Remove simulated credential logging. |
| D01 L377–395 | Insufficient explanation | Positive examples work. Negative inputs distinguish modulo from remainder. |
| D01 L432 | Poor demonstration | Local known to be null. Allow input to exercise both branches. |
| D01 L495–518 | Correct for positive duration | Retain the 3725-second trace and test boundaries. |
| F28 L326–414 | Outdated and incorrect | The login gate uses push and pop. Neither PopScope nor pushReplacement implements its result. See [Navigator.pop](https://api.flutter.dev/flutter/widgets/Navigator/pop.html) and [WillPopScope](https://api.flutter.dev/flutter/widgets/WillPopScope-class.html). |
| F29 and demo_app/lib/demos/state_cart_demo.dart L6–23 | Missing comparative lab | Existing controller uses double prices. Compare integer minor units and share tests across state implementations. |
| F45 L33–49 | Insufficient production guidance | Topic-only cache can reuse a result after account changes. Parallel misses call the API twice. |
| F45 L55–73 | Insufficient production guidance | Regex misses formatted identifiers. Keep backend authorization and add data minimization. See [OWASP guidance](https://cheatsheetseries.owasp.org/cheatsheets/LLM_Prompt_Injection_Prevention_Cheat_Sheet.html). |
| demo_app/README.md L3 | Missing instructions | Replace scaffold text with setup and tests. |

Compare D01–12 with F27 before removing duplication. Counts alone cannot establish technical accuracy.
