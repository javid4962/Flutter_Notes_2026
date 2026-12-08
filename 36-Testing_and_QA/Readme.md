# Testing & Quality Assurance in Flutter

## Topics Covered

```txt
Testing pyramid (Unit, Widget, Golden, Integration)
Unit testing & mocking with mocktail
Widget testing (testWidgets, find, pump vs pumpAndSettle)
Golden (Visual Regression) testing
Integration & E2E testing (integration_test & patrol)
Mocking HTTP & Platform Channels
Code coverage reports
Common mistakes & practice tasks
```

---

# 1. Introduction

Automated tests catch regressions before users do and give you confidence to refactor or upgrade dependencies safely.

| Test Type | Speed | What It Tests | Location |
| --- | --- | --- | --- |
| **Unit Test** | Fastest (ms) | Pure Dart classes, repositories, Blocs/Notifiers | `test/` |
| **Widget Test** | Fast | UI rendering, taps, text input, layout, accessibility | `test/` |
| **Golden Test** | Fast | Pixel-by-pixel visual UI comparison against reference PNG | `test/goldens/` |
| **Integration / E2E** | Slowest | Full app on real emulator/device + native permissions | `integration_test/` |

---

# 2. Unit Testing & Mocking (`flutter_test` + `mocktail`)

```bash
flutter pub add --dev mocktail
```

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

abstract class PriceApi {
  Future<double> fetchDiscount(String code);
}

class CartCalculator {
  CartCalculator(this.api);
  final PriceApi api;

  Future<double> finalTotal(double subtotal, String code) async {
    final discount = await api.fetchDiscount(code);
    return (subtotal - discount).clamp(0, double.infinity);
  }
}

class MockPriceApi extends Mock implements PriceApi {}

void main() {
  late MockPriceApi mockApi;
  late CartCalculator calculator;

  setUp(() {
    mockApi = MockPriceApi();
    calculator = CartCalculator(mockApi);
  });

  test('applies discount without going below zero', () async {
    when(() => mockApi.fetchDiscount('SAVE50')).thenAnswer((_) async => 50);

    final total = await calculator.finalTotal(200, 'SAVE50');

    expect(total, 150);
    verify(() => mockApi.fetchDiscount('SAVE50')).called(1);
  });
}
```

---

# 3. Widget Testing (`testWidgets`)

## 3.1 `pump()` vs `pumpAndSettle()`

| Method | Meaning | When to Use |
| --- | --- | --- |
| `await tester.pump()` | Advances **1 frame** (rebuilds after `setState`) | Immediate updates or infinite loading spinners |
| `await tester.pump(Duration(ms))` | Advances clock by exact duration | Timers, debouncers |
| `await tester.pumpAndSettle()` | Pumps repeatedly until all animations stop | Navigation transitions, `AnimatedContainer` |

> [!WARNING]
> Calling `pumpAndSettle()` when a `CircularProgressIndicator` is spinning infinitely will time out and fail the test! Use `pump()` instead.

## 3.2 Complete Widget Test Example

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Text('Count: $count'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => count++),
        child: const Icon(Icons.add),
      ),
    );
  }
}

void main() {
  testWidgets('increments counter when FAB is tapped', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterPage()));

    expect(find.text('Count: 0'), findsOneWidget);
    expect(find.text('Count: 1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Count: 1'), findsOneWidget);
  });
}
```

## 3.3 Common Finders & Actions

- `find.text('Login')`, `find.byKey(ValueKey('submit_btn'))`, `find.byType(TextField)`, `find.byIcon(Icons.search)`
- `await tester.enterText(find.byType(TextField), 'javid@example.com')`
- `await tester.drag(find.byType(ListView), const Offset(0, -300))`

---

# 4. Golden (Visual Regression) Testing

Golden tests render a widget to a PNG image and compare it pixel-by-pixel against a saved baseline so accidental CSS/theme/padding shifts are caught immediately:

```dart
testWidgets('PrimaryButton matches golden', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: FilledButton(onPressed: () {}, child: const Text('Pay Now')),
        ),
      ),
    ),
  );

  await expectLater(
    find.byType(FilledButton),
    matchesGoldenFile('goldens/primary_button.png'),
  );
});
```

Generate/update baseline goldens:

```bash
flutter test --update-goldens
```

Note: Run golden tests on the same OS (commonly Linux Docker in CI) or use the `alchemist` package so font rendering matches across developer machines.

---

# 5. Integration & E2E Testing (`integration_test` & `patrol`)

`integration_test` runs the full app on an Android emulator, iOS simulator, or desktop window:

```yaml
dev_dependencies:
  integration_test:
    sdk: flutter
```

`integration_test/app_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:my_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full login flow', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    // Tap login, enter credentials, verify HomeScreen appears
  });
}
```

Run on device:

```bash
flutter test integration_test/app_test.dart
```

For native OS permission popups, notifications, and WebViews (which standard `integration_test` cannot tap), use **`patrol`**.

---

# 6. Mocking Platform Channels in Tests

```dart
TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
    .setMockMethodCallHandler(
  const MethodChannel('com.example.app/battery'),
  (MethodCall call) async {
    if (call.method == 'getBatteryLevel') return 85;
    return null;
  },
);
```

---

# 7. Code Coverage

```bash
flutter test --coverage
# Generates coverage/lcov.info (viewable with VS Code Coverage Gutters or genhtml)
```

---

# 8. Common Mistakes & Best Practices

1. **Making real network calls in unit/widget tests**: Always mock repositories/Dio so tests are deterministic and work offline.
2. **Wrapping widget tests without `MaterialApp` / `Scaffold`**: Material widgets like `TextField` or `ListTile` throw `No Material widget found` unless wrapped in `MaterialApp(home: Scaffold(...))`.
3. **Using `pumpAndSettle()` on infinite animations**: Causes 10-minute test timeouts.

---

# 9. Practice Tasks

1. Write unit tests for a repository using `mocktail` covering both `Success` and `Failure` cases.
2. Write a widget test that types into an email/password `Form`, taps Submit, and verifies validation error text appears.
3. Generate and verify a Golden test for a custom `ProductCard` widget.

---

# 10. Quick Revision & Final Summary

```txt
Unit tests        → test logic & repositories fast with mocktail
Widget tests      → test UI & gestures with WidgetTester
pump vs settle    → pump() = 1 frame; pumpAndSettle() = until animations finish
Golden tests      → catch visual pixel regressions automatically
Integration tests → test complete user journeys on real devices
```
