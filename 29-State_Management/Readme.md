# State Management in Flutter

[Compare seven implementations of the same cart](../projects/shopping_cart/README.md). Run the shared widget tests before changing any implementation.

## Topics Covered

```txt
Ephemeral state vs App state
Lifting state up
ValueNotifier & ValueListenableBuilder
ChangeNotifier & ListenableBuilder
InheritedWidget & InheritedNotifier
Provider package
Riverpod (Provider, Notifier, AsyncNotifier, FutureProvider, @riverpod)
Bloc & Cubit (flutter_bloc, BlocBuilder, BlocListener, BlocConsumer)
Choosing the right state management solution
Common mistakes & practice tasks
```

---

# 1. Introduction

Every interactive app manages two kinds of state:

| State Type | Meaning | Examples | Best Tool |
| --- | --- | --- | --- |
| **Ephemeral (Local) State** | Contained inside one widget | Tab index, password visibility, animation | `StatefulWidget`, `ValueNotifier` |
| **App (Shared) State** | Shared across screens/features | Auth user, shopping cart, theme, API cache | `Provider`, `Riverpod`, `Bloc` |

---

# 2. Built-In Flutter State Tools (Zero Packages)

## 2.1 Lifting State Up

When two sibling widgets need the same state, move the state to their nearest common parent and pass data + callbacks down via constructors.

## 2.2 `ValueNotifier` & `ValueListenableBuilder`

`ValueNotifier<T>` holds a single value and notifies only the `ValueListenableBuilder` listening to it—avoiding full-screen `setState()` rebuilds:

```dart
class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  final ValueNotifier<int> _counter = ValueNotifier<int>(0);

  @override
  void dispose() {
    _counter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ValueListenableBuilder<int>(
          valueListenable: _counter,
          builder: (context, count, child) => Text('Count: $count'),
        ),
        ElevatedButton(
          onPressed: () => _counter.value++,
          child: const Text('Increment'),
        ),
      ],
    );
  }
}
```

## 2.3 `ChangeNotifier` & `ListenableBuilder`

For multiple fields/methods, extend `ChangeNotifier` and rebuild widgets using Flutter's built-in `ListenableBuilder`:

```dart
class CartModel extends ChangeNotifier {
  final List<String> _items = [];
  List<String> get items => List.unmodifiable(_items);

  void addItem(String item) {
    _items.add(item);
    notifyListeners();
  }
}

// In UI:
ListenableBuilder(
  listenable: cartModel,
  builder: (context, child) => Text('Items: ${cartModel.items.length}'),
)
```

## 2.4 `InheritedWidget` & `InheritedNotifier`

`InheritedWidget` propagates data efficiently down the widget tree (this is how `Theme.of(context)` and `Provider` work internally):

```dart
class CartScope extends InheritedNotifier<CartModel> {
  const CartScope({
    super.key,
    required CartModel cart,
    required super.child,
  }) : super(notifier: cart);

  static CartModel of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CartScope>()!.notifier!;
  }
}
```

---

# 3. `Provider` Package

## 3.1 Setup

```bash
flutter pub add provider
```

## 3.2 `ChangeNotifierProvider` & `MultiProvider`

> **Assembly note** — Import provider and Flutter widgets. Include the CartModel from the preceding section and your MyApp.

```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartModel()),
      ],
      child: const MyApp(),
    ),
  );
}
```

## 3.3 `watch` vs `read` vs `select`

| Method | Rebuilds Widget? | Where to Use |
| --- | --- | --- |
| `context.watch<CartModel>()` | Yes, on any `notifyListeners()` | Inside `build()` |
| `context.read<CartModel>()` | **No** | Inside `onPressed` / callbacks |
| `context.select<CartModel, int>((c) => c.items.length)` | Only when selected value changes | Inside `build()` for fine-grained rebuilds |

```dart
@override
Widget build(BuildContext context) {
  final int count = context.select<CartModel, int>((c) => c.items.length);

  return Scaffold(
    body: Center(child: Text('Cart items: $count')),
    floatingActionButton: FloatingActionButton(
      onPressed: () => context.read<CartModel>().addItem('Biryani'),
      child: const Icon(Icons.add),
    ),
  );
}
```

---

# 4. `Riverpod` (`flutter_riverpod`)

Riverpod is a compile-safe, context-independent reactive state and caching framework.

## 4.1 Setup & `ProviderScope`

```bash
flutter pub add flutter_riverpod
```

Wrap the root app with `ProviderScope`:

> **Assembly note** — Import flutter_riverpod and Flutter widgets. Supply MyApp as the child of ProviderScope.

```dart
void main() {
  runApp(const ProviderScope(child: MyApp()));
}
```

## 4.2 `NotifierProvider` (Synchronous Mutable State)

```dart
class CartNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  void addItem(String item) => state = [...state, item]; // Immutable state update
  void clear() => state = [];
}

final cartProvider = NotifierProvider<CartNotifier, List<String>>(CartNotifier.new);
```

## 4.3 `FutureProvider` & `AsyncValue` (Async Data)

`AsyncValue<T>` cleanly handles `loading`, `data`, and `error` states via `.when(...)`:

```dart
final userProfileProvider = FutureProvider<String>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return 'Javid (Flutter Dev)';
});

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<String> profileAsync = ref.watch(userProfileProvider);

    return profileAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
      data: (name) => Text('Hello, $name'),
    );
  }
}
```

## 4.4 `AsyncNotifierProvider` & `ref.watch` / `ref.read` / `ref.listen`

- `ref.watch(provider)`: Rebuilds `ConsumerWidget` when state changes.
- `ref.read(provider.notifier)`: Calls methods inside `onPressed` without subscribing.
- `ref.listen(provider, (prev, next) { ... })`: Runs side effects like showing a `SnackBar` or navigating on error.

```dart
class TodoController extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async => ['Learn Riverpod'];

  Future<void> addTodo(String title) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => [...(state.value ?? []), title]);
  }
}

final todoProvider = AsyncNotifierProvider<TodoController, List<String>>(
  TodoController.new,
);
```

---

# 5. `Bloc` & `Cubit` (`flutter_bloc`)

Bloc separates **Events** (user actions) or **Cubit methods** from **States** (UI snapshots), making business logic predictable and easy to unit-test.

## 5.1 Setup

```bash
flutter pub add flutter_bloc
```

## 5.2 `Cubit` (Simpler Method-Based Bloc)

```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void increment() => emit(state + 1);
  void decrement() => emit(state - 1);
}
```

## 5.3 `Bloc` (Event-Driven Architecture)

```dart
sealed class AuthEvent {}
class LoginRequested extends AuthEvent {
  final String email;
  LoginRequested(this.email);
}
class LogoutRequested extends AuthEvent {}

sealed class AuthState {}
class AuthIdle extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccess extends AuthState {
  final String email;
  AuthSuccess(this.email);
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthIdle()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      await Future.delayed(const Duration(seconds: 1));
      emit(AuthSuccess(event.email));
    });
    on<LogoutRequested>((event, emit) => emit(AuthIdle()));
  }
}
```

## 5.4 `BlocProvider`, `BlocBuilder`, `BlocListener`, `BlocConsumer`

| Widget | Purpose |
| --- | --- |
| `BlocProvider` | Provides a Bloc/Cubit to its subtree and auto-closes it |
| `BlocBuilder` | Rebuilds UI in response to new states |
| `BlocListener` | Runs one-time side effects (SnackBar, Dialog, Navigation) |
| `BlocConsumer` | Combines `BlocBuilder` + `BlocListener` |

```dart
BlocConsumer<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signed in as ${state.email}')),
      );
    }
  },
  builder: (context, state) => switch (state) {
    AuthIdle() => ElevatedButton(
      onPressed: () => context.read<AuthBloc>().add(LoginRequested('j@dev.io')),
      child: const Text('Login'),
    ),
    AuthLoading() => const CircularProgressIndicator(),
    AuthSuccess(:final email) => Text('Logged in: $email'),
  },
)
```

---

# 6. Choosing the Right State Management Solution

```mermaid
flowchart LR
    A["Where is the state used?"] -->|"Single widget only"| B["StatefulWidget / ValueNotifier"]
    A -->|"Shared across screens"| C{"Team & Complexity?"}
    C -->|"Small-medium, familiar BuildContext"| D["Provider (ChangeNotifier)"]
    C -->|"Async caching, DI, compile safety"| E["Riverpod (@riverpod / AsyncNotifier)"]
    C -->|"Strict event log & enterprise team"| F["Bloc / Cubit (flutter_bloc)"]
```

| Approach | Learning Curve | Boilerplate | Best For |
| --- | --- | --- | --- |
| `setState` / `ValueNotifier` | Very low | Minimal | Local widget UI state |
| `Provider` | Low | Low | Small to medium apps |
| `Riverpod` | Medium | Low–Medium | Scalable apps, async caching, compile-safe DI |
| `Bloc / Cubit` | Medium–High | Explicit | Large enterprise teams, strict event tracing |

---

# 6A. Complete Runnable Example: Multi-Filter Task Cart (`ChangeNotifier` + `ListenableBuilder`)

No extra packages required—this pattern scales directly to `Provider` and `Riverpod`:

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: CartScreen()));

class CartController extends ChangeNotifier {
  final List<String> _items = [];
  List<String> get items => List.unmodifiable(_items);
  int get count => _items.length;

  void addItem(String name) {
    _items.add(name);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cart = CartController();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: _cart,
          builder: (_, __) => Text('Cart (${_cart.count})'),
        ),
        actions: [
          IconButton(onPressed: _cart.clear, icon: const Icon(Icons.delete)),
        ],
      ),
      body: ListenableBuilder(
        listenable: _cart,
        builder: (_, __) {
          if (_cart.items.isEmpty) {
            return const Center(child: Text('Cart is empty'));
          }
          return ListView.builder(
            itemCount: _cart.items.length,
            itemBuilder: (_, i) => ListTile(title: Text(_cart.items[i])),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _cart.addItem('Flutter Book #${_cart.count + 1}'),
        child: const Icon(Icons.add_shopping_cart),
      ),
    );
  }
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `List.unmodifiable(_items)` | Prevents external widgets from mutating `_items` without calling `notifyListeners()` |
| `ListenableBuilder` | Rebuilds only the `AppBar` title and body `ListView`, leaving the `Scaffold` and `FloatingActionButton` untouched |
| `_cart.dispose()` | Releases listener registrations when the screen leaves the tree |

---

# 7. Common Mistakes & Best Practices

1. **Using `context.watch()` inside `onPressed`**: Throws an assertion error; always use `context.read()`.
2. **Mutating lists in-place in Riverpod/Bloc**: Calling `state.add(x)` does not emit a new reference; always emit a new list `[...state, x]`.
3. **Putting navigation/SnackBars inside `builder`**: Put side effects in `BlocListener` or `ref.listen`.

---

# 8. Practice Tasks

1. Build a theme switcher using `ValueNotifier<ThemeMode>`.
2. Build a shopping cart with `Provider` using `context.select` for the cart badge count.
3. Implement an async product list with `Riverpod` `FutureProvider` + pull-to-refresh (`ref.invalidate`).
4. Build a login flow using `AuthBloc` + `BlocConsumer`.

<details>
<summary>View Sample Solution (Task 1 & 3 — ThemeMode ValueNotifier & Riverpod Async Refresh)</summary>

```dart
// Task 1: Zero-package theme switcher
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

ValueListenableBuilder<ThemeMode>(
  valueListenable: themeNotifier,
  builder: (_, mode, __) => MaterialApp(
    themeMode: mode,
    theme: ThemeData.light(),
    darkTheme: ThemeData.dark(),
    home: SwitchListTile(
      title: const Text('Dark Mode'),
      value: mode == ThemeMode.dark,
      onChanged: (v) => themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light,
    ),
  ),
);

// Task 3: Riverpod RefreshIndicator
RefreshIndicator(
  onRefresh: () => ref.refresh(productsProvider.future),
  child: productsAsync.when(
    data: (items) => ListView.builder(...),
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (err, _) => Text('Error: $err'),
  ),
);
```

</details>

---

# 8A. Quick Check & Interview Questions

<details>
<summary>1. Why does context.watch() fail inside a button's onPressed callback?</summary>

`context.watch()` registers the widget's `BuildContext` as a dependent that must rebuild whenever the provider changes. Event callbacks like `onPressed` run outside `build()`, so subscribing inside them makes no sense and triggers a Provider assertion. Use `context.read()` to dispatch actions.

</details>

<details>
<summary>2. How does Riverpod improve on Provider?</summary>

Riverpod is independent of `BuildContext` (no `ProviderNotFoundException` at runtime), supports multiple providers of the same type cleanly, handles async loading/error/data states out of the box via `AsyncValue`, and offers auto-disposal when listeners unmount.

</details>

<details>
<summary>3. When should you use BlocListener instead of BlocBuilder?</summary>

Use `BlocListener` for one-time imperative side effects when state transitions (showing a `SnackBar`, navigating to `/home`, opening a dialog) because `BlocBuilder` can be called multiple times by Flutter during layout/animations.

</details>

---

# 9. Quick Revision & Final Summary

```txt
ValueNotifier → single-value lightweight updates
Provider      → BuildContext-based ChangeNotifier sharing
Riverpod      → compile-safe reactive state & async caching
Bloc / Cubit  → strict event/state separation for large apps
```

---

⬅️ [Previous: Module 28](../28-Navigation_and_Deep_Linking/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 30](../30-Networking_and_APIs/Readme.md) ➡️
