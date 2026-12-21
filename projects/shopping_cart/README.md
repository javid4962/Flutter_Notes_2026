# Shopping cart lab

## Problem and objectives

A stationery shop sells notebooks at ₹12.50 and pens at ₹3.75. Preserve the same checkout total while changing who owns the cart. After the lab, explain which widget listens for changes, how an action reaches the model and when the state disappears.

## Prerequisites and setup

Read [Dart classes](../../dart_programming/04-Object_Oriented_Programming/Readme.md), [widget lifecycle](../../06-StatefulWidgets/Readme.md) and [state management](../../29-State_Management/Readme.md). Use Flutter ≥3.47 with Dart ^3.13.0. The lockfile records Material UI 1.14.0, Provider 6.1.5+1, Flutter Riverpod 3.5.0 and Flutter Bloc 9.1.2.

Run inside this folder.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Screens and requirements

The first screen lists seven approaches. Each opens the same cart with quantity buttons, a total and a Clear action. Start empty, reject removal below zero, and reset after leaving the route. Keep prices in integer paise. Support successive taps before the next frame. Use descriptive button tooltips. No account or network is required for the cart logic.

## Architecture and implementation

- [lib/cart.dart](lib/cart.dart) defines two products, three possible actions and an immutable map of quantities. The total is derived on demand, so clearing the map cannot leave a stale amount.
- [lib/main.dart](lib/main.dart) builds the menu and shared view. Follow a button tap through the send callback to Cart.apply and then back to the displayed total.
- [test/cart_test.dart](test/cart_test.dart) runs one script against every approach.
- [web/index.html](web/index.html) loads the Flutter web application.

| Approach | Owner and update path | Trade-off and suitable use |
|---|---|---|
| setState | Route state assigns a replacement cart and schedules a build | Few moving parts for one screen. Sharing with distant descendants needs additional wiring. |
| ValueNotifier | Route owns a value and a builder listens for replacement | Simple for one snapshot. Mutating the current value in place can skip notifications. |
| ChangeNotifier | Route creates the model and disposes it. Model explicitly notifies listeners. | Convenient for multiple operations. A forgotten notification leaves stale UI. |
| Provider | ChangeNotifierProvider owns the same model. Consumer reads it from the tree. | Useful when descendants need one instance. Scope placement determines lifetime. |
| Riverpod | Route ProviderScope holds a notifier. The consumer watches state and reads the command target. | Useful for scoped overrides. Moving the scope changes what survives navigation. |
| Cubit | BlocProvider owns a Cubit. A method emits the next snapshot. | Direct command API with stream-based observation. Adds a package and lifecycle. |
| Bloc | BlocProvider owns a Bloc. An event handler emits the next snapshot. | Explicit events aid tracing. Async events need a deliberate ordering policy. |

All variants rebuild the shared cart view. This exercise measures behavioral equivalence. It provides no speed ranking.

## Milestones and tests

1. Calculate the total manually. Two notebooks and a pen cost 2 × 1250 + 375 = 2875 paise.
2. Open each implementation and reproduce that basket. Remove one notebook to reach ₹16.25.
3. Clear, add a pen and return to the menu. Reopen the route and expect ₹0.00.
4. Run the widget suite. If rapid taps lose an item, inspect whether the callback used an old snapshot from build. If a previous basket reappears, inspect the owner’s lifetime.

## Assessment and extensions

Award four points for correct totals and boundaries, two for route lifecycle, two for tests that run across all adapters and two for explaining ownership. Extend the exercise with a stock limit of five pens. Add a test for the sixth tap before changing the model. For real checkout, revalidate stock and price on the backend.

[Provider](https://pub.dev/packages/provider) · [Riverpod](https://pub.dev/packages/flutter_riverpod) · [Flutter Bloc](https://pub.dev/packages/flutter_bloc)
