# Navigation, Declarative Routing & Deep Linking

## Topics Covered

```txt
Navigator 1.0 stack (push, pop, pushReplacement, pushAndRemoveUntil)
Returning data from screens
Custom PageRouteBuilder transitions
Declarative routing with go_router
Path & query parameters
Nested navigation (ShellRoute & StatefulShellRoute)
Auth redirects & route guards
auto_route awareness
Deep linking (App Links & Universal Links)
Web URL path strategy
Common mistakes & practice tasks
```

---

# 1. Introduction

Small apps can navigate with `Navigator.push()`, while production apps with deep links, web URLs, nested tabs, and auth redirects need declarative routing such as `go_router`.

```txt
Navigator 1.0 → imperative stack (push/pop)
go_router     → declarative URL-based routing + deep links
```

---

# 2. `Navigator` 1.0 Stack Operations

## 2.1 `push` & `pop`

```dart
// Open DetailsScreen on top of current screen
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const DetailsScreen()),
);

// Close current screen and return to previous screen
Navigator.pop(context);
```

## 2.2 `pushReplacement` (Login → Home)

Replaces the current route so pressing Back does **not** return to the login or splash screen:

```dart
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (_) => const HomeScreen()),
);
```

## 2.3 `pushAndRemoveUntil` (Logout → Clear Entire Stack)

Removes all previous routes from memory so the user starts fresh on `LoginScreen`:

```dart
Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (_) => const LoginScreen()),
  (route) => false, // false = remove every previous route
);
```

## 2.4 Returning Data from a Screen

```dart
// Screen A: await the popped result
final String? selectedCity = await Navigator.push<String>(
  context,
  MaterialPageRoute(builder: (_) => const CityPickerScreen()),
);
if (!context.mounted) return;
debugPrint('Picked: $selectedCity');

// Screen B: pass value back when popping
Navigator.pop(context, 'Hyderabad');
```

## 2.5 Custom Page Transitions (`PageRouteBuilder`)

```dart
Navigator.push(
  context,
  PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, animation, secondaryAnimation) => const DetailsScreen(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.1),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );
    },
  ),
);
```

---

# 3. Declarative Routing with `go_router`

`go_router` is Flutter's official recommended declarative router package built on top of `Router` (`Navigator` 2.0).

## 3.1 Install Package

```bash
flutter pub add go_router
```

## 3.2 Basic `GoRouter` Setup with `MaterialApp.router`

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('Page not found: ${state.uri}')),
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
```

## 3.3 `context.go()` vs `context.push()`

| Method | Behavior |
| --- | --- |
| `context.go('/settings')` | Replaces current route stack to match `/settings` URL hierarchy |
| `context.push('/settings')` | Pushes `/settings` onto stack (shows back button) |
| `context.pop()` | Pops current route |
| `context.goNamed('home')` | Navigates by route `name` instead of hardcoded path string |

---

# 4. Path Parameters, Query Parameters & `extra`

```dart
GoRoute(
  path: '/products/:id',
  name: 'product_details',
  builder: (context, state) {
    final String id = state.pathParameters['id']!;
    final String? coupon = state.uri.queryParameters['coupon'];
    final Product? product = state.extra as Product?;

    return ProductDetailsScreen(
      productId: id,
      couponCode: coupon,
      product: product,
    );
  },
)

// Navigate with path + query params:
// context.go('/products/42?coupon=SAVE20');
```

> [!TIP]
> Avoid relying solely on `state.extra` for web or deep links because `extra` is lost when the browser refreshes or opens a URL cold. Always pass an ID in the URL path (`:id`) and fetch if `extra` is null.

---

# 5. Nested Tab Navigation (`StatefulShellRoute`)

`StatefulShellRoute.indexedStack` keeps each bottom-navigation tab's scroll position and inner stack alive when switching tabs:

```dart
StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  },
  branches: [
    StatefulShellBranch(
      routes: [GoRoute(path: '/home', builder: (_, __) => const HomeTab())],
    ),
    StatefulShellBranch(
      routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileTab())],
    ),
  ],
)
```

---

# 6. Auth Redirects & Route Guards

Use `redirect` and `refreshListenable` on `GoRouter` so unauthenticated users are automatically sent to `/login` and redirected back once logged in:

```dart
final GoRouter guardedRouter = GoRouter(
  refreshListenable: authNotifier, // ChangeNotifier that triggers re-evaluation
  redirect: (context, state) {
    final bool loggedIn = authNotifier.isLoggedIn;
    final bool goingToLogin = state.matchedLocation == '/login';

    if (!loggedIn && !goingToLogin) return '/login';
    if (loggedIn && goingToLogin) return '/';
    return null; // No redirect needed
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
  ],
);
```

---

# 7. Deep Linking (Android App Links & iOS Universal Links)

Deep linking opens a specific screen in your app when the user taps an `https://` URL (or custom scheme like `myapp://product/42`).

## 7.1 Android Setup (`AndroidManifest.xml`)

Add an `<intent-filter>` inside `<activity>` in `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data android:name="flutter_deeplinking_enabled" android:value="true" />
<intent-filter android:autoVerify="true">
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="https" android:host="shop.example.com" />
</intent-filter>
```

Host `https://shop.example.com/.well-known/assetlinks.json` containing your app's SHA-256 signing fingerprint.

## 7.2 iOS Setup (`Runner.entitlements` + `Info.plist`)

1. Enable **Associated Domains** in Xcode (`applinks:shop.example.com`).
2. Add `<key>FlutterDeepLinkingEnabled</key><true/>` to `ios/Runner/Info.plist`.
3. Host `https://shop.example.com/.well-known/apple-app-site-association`.

---

# 8. Web Clean URLs (`usePathUrlStrategy`)

By default Flutter Web uses hash URLs (`example.com/#/products/42`). To remove `#` and use clean URLs (`example.com/products/42`):

> **Assembly note** — Web entry point. Declare flutter_web_plugins from the Flutter SDK and include the widgets import and MyApp.

```dart
import 'package:flutter_web_plugins/url_strategy.dart';

void main() {
  usePathUrlStrategy();
  runApp(const MyApp());
}
```

---

# 9. `auto_route` Awareness

`auto_route` is a popular alternative to `go_router` that uses `build_runner` annotations (`@AutoRouterConfig`, `@RoutePage()`) to generate strongly typed route arguments (`ProductDetailsRoute(id: 42)`). Choose `go_router` for zero code-generation simplicity and official Flutter support, or `auto_route` if you prefer compile-time generated route classes.

---

# 9A. Routing & Auth Guard Architecture (Visual Flow)

```mermaid
flowchart TD
    A["App Launch / Deep Link (/products/42)"] --> B{"go_router redirect()"}
    B -->|"Not logged in & protected route"| C["Redirect to /login?from=/products/42"]
    B -->|"Logged in & on /login"| D["Redirect to / (Home)"]
    B -->|"Allowed"| E["Match Route"]
    E --> F{"ShellRoute / StatefulShellRoute?"}
    F -->|"Tab 0: Shop"| G["IndexedStack Branch 0 (Preserves Scroll)"]
    F -->|"Tab 1: Cart"| H["IndexedStack Branch 1 (Preserves Scroll)"]
    C -->|"User logs in -> AuthNotifier.notifyListeners()"| B
```

---

# 9B. Complete Runnable Example: Protected Checkout Flow

Run this login gate to see how a pushed route sends a result to its caller. Signing in returns true. Back dismisses the gate without a successful result. The in-memory flag simulates login for this exercise. A real server must authorize access to the product.

**Three separate decisions**

- Use [Navigator.pop](https://api.flutter.dev/flutter/widgets/Navigator/pop.html) to return a value to a waiting route. Here the shop remains on the stack throughout.
- Use replacement when the previous screen should leave the history. Replacing the shop with the gate would change the return path in this example.
- Use [PopScope](https://api.flutter.dev/flutter/widgets/PopScope-class.html) when the screen needs to declare whether back navigation is allowed, for example during an unsaved edit. The deprecated WillPopScope does not support Android predictive back.

**Try both paths** from a fresh launch. Cancel the gate and confirm the shop remains visible. Try again and sign in. Back from the product should return to the shop without reopening the gate.

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ShopHomePage()));

class ShopAuthState extends ChangeNotifier {
  bool loggedIn = false;
  void login() {
    loggedIn = true;
    notifyListeners();
  }
}

final shopAuth = ShopAuthState();

class ShopHomePage extends StatelessWidget {
  const ShopHomePage({super.key});

  Future<void> _openProduct(BuildContext context, int id) async {
    if (!shopAuth.loggedIn) {
      final didLogin = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginGatePage()),
      );
      if (didLogin != true || !context.mounted) return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailPage(productId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop Navigation Demo')),
      body: Center(
        child: FilledButton(
          onPressed: () => _openProduct(context, 42),
          child: const Text('View Protected Product #42'),
        ),
      ),
    );
  }
}

class LoginGatePage extends StatelessWidget {
  const LoginGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In Required')),
      body: Center(
        child: FilledButton(
          onPressed: () {
            shopAuth.login();
            Navigator.pop(context, true);
          },
          child: const Text('Sign In & Continue'),
        ),
      ),
    );
  }
}

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Product #$productId')),
      body: Center(child: Text('Unlocked Product #$productId')),
    );
  }
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `Navigator.push<bool>(...)` | Opens `LoginGatePage` and awaits a typed `bool?` result when it pops |
| `if (didLogin != true \|\| !context.mounted) return;` | Prevents opening the protected screen if login was cancelled or the widget unmounted while awaiting |
| `Navigator.pop(context, true)` | Closes the login gate and sends `true` back to the caller's `await` |
| `go_router` equivalent | In production apps, `redirect` + `refreshListenable: shopAuth` automates this check across deep links and web URLs |

---

# 10. Common Mistakes & Best Practices

1. **Closing the initial route** can leave the app without the expected screen. Use `Navigator.maybePop(context)` to consult the route’s pop policy and handle an unhandled request at the appropriate level.
2. **Leaving a standalone login page in history** may reopen it on Back. Replace that page after success or redirect declaratively. A temporary login gate can instead pop a result as above.
3. **Forgetting `if (!context.mounted) return;` after `await Navigator.push(...)`**: Causes unsafe `BuildContext` usage across async gaps.

---

# 11. Practice Tasks

1. Build a 3-screen `go_router` app (`/`, `/products/:id`, `/login`) with a redirect guard.
2. Implement a 3-tab `StatefulShellRoute.indexedStack` layout where each tab preserves its scroll position.
3. Test opening `/products/99` on Android emulator via `adb shell am start -a android.intent.action.VIEW -d "https://shop.example.com/products/99"`.

<details>
<summary>View Sample Solution (Task 1 — 3-screen go_router with redirect guard)</summary>

```dart
final authNotifier = ValueNotifier<bool>(false);

final router = GoRouter(
  refreshListenable: authNotifier,
  redirect: (context, state) {
    final loggedIn = authNotifier.value;
    final goingToLogin = state.matchedLocation == '/login';
    if (!loggedIn && !goingToLogin) {
      return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
    }
    if (loggedIn && goingToLogin) {
      return state.uri.queryParameters['from'] ?? '/';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(
      path: '/products/:id',
      builder: (_, state) => ProductScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
  ],
);
```

</details>

---

# 11A. Quick Check & Interview Questions

<details>
<summary>1. What is the difference between ShellRoute and StatefulShellRoute.indexedStack?</summary>

`ShellRoute` wraps child routes in a shared scaffold (like a `NavigationBar`), but switching tabs recreates the child route state unless carefully cached. `StatefulShellRoute.indexedStack` keeps a separate navigation stack and `IndexedStack` widget branch per tab, preserving scroll positions and form state automatically.

</details>

<details>
<summary>2. Why does go_router use refreshListenable for authentication?</summary>

`refreshListenable` (typically a `ChangeNotifier` or `ValueNotifier`) re-evaluates `redirect()` automatically whenever login state changes—even if the user is deep inside a sub-route—without manually calling `context.go('/login')` from scattered widgets.

</details>

<details>
<summary>3. Why should you check context.mounted after await Navigator.push(...)?</summary>

While the pushed route is open, the parent widget could be removed from the widget tree (for example, by a parent rebuild or logout redirect). Accessing `Navigator` or `ScaffoldMessenger` with an unmounted `BuildContext` triggers a Flutter lifecycle error.

</details>

---

# 12. Quick Revision & Final Summary

```txt
Navigator.pushReplacement → replace screen (splash/login)
Navigator.pushAndRemoveUntil → clear entire stack (logout)
go_router                 → declarative URL routing + deep linking
StatefulShellRoute        → persistent bottom-tab navigation stacks
redirect + refreshListenable → automatic auth route guards
```

---

⬅️ [Previous: Module 27](../27-Dart_Essentials_for_Flutter/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 29](../29-State_Management/Readme.md) ➡️
