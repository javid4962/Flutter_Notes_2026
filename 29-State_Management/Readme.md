# State Management in Flutter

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

| Approach | Learning Curve | Boilerplate | Best For |
| --- | --- | --- | --- |
| `setState` / `ValueNotifier` | Very low | Minimal | Local widget UI state |
| `Provider` | Low | Low | Small to medium apps |
| `Riverpod` | Medium | Low–Medium | Scalable apps, async caching, compile-safe DI |
| `Bloc / Cubit` | Medium–High | Explicit | Large enterprise teams, strict event tracing |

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

---

# 9. Quick Revision & Final Summary

```txt
ValueNotifier → single-value lightweight updates
Provider      → BuildContext-based ChangeNotifier sharing
Riverpod      → compile-safe reactive state & async caching
Bloc / Cubit  → strict event/state separation for large apps
```
