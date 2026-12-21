# Lecture Notes: Flutter Basic App Structure Widgets

## Topics:

```txt
MaterialApp
Scaffold
AppBar
body
routes
title
debugShowCheckedModeBanner
```

---

# 1. Introduction

In Flutter, everything displayed on the screen is a **widget**.

A simple Flutter app usually starts like this:

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
void main() {
  runApp(const MyApp());
}
```

Inside `MyApp`, we commonly use:

```dart
MaterialApp(
  home: Scaffold(
    appBar: AppBar(),
    body: Widget(),
  ),
)
```

This structure is very important because most beginner Flutter apps follow this pattern:

```txt
main()
  ↓
runApp()
  ↓
MaterialApp
  ↓
Scaffold
  ↓
AppBar + body
```

---

# 2. Basic App Structure

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Flutter App',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Home Page'),
        ),
        body: const Center(
          child: Text('Welcome to Flutter'),
        ),
      ),
    );
  }
}
```

This example uses all the main concepts:

| Concept                      | Used For                  |
| ---------------------------- | ------------------------- |
| `MaterialApp`                | App-level setup           |
| `Scaffold`                   | Page layout structure     |
| `AppBar`                     | Top bar                   |
| `body`                       | Main screen content       |
| `title`                      | App title / app bar title |
| `debugShowCheckedModeBanner` | Hide debug banner         |

---

# 3. `MaterialApp`

## What is `MaterialApp`?

`MaterialApp` is a high-level widget used to create a Flutter app that follows Material Design.

It provides app-level configuration such as:

```txt
Theme
Navigation
Routes
Title
Home screen
Debug banner control
Localization support
```

Flutter’s official API describes `MaterialApp` as an application that uses Material Design and a convenience widget that wraps many widgets commonly required for Material Design apps. ([Flutter API Docs][1])

---

## Simple Meaning

Think of `MaterialApp` as the **main container of the complete app**.

It controls the overall app behavior.

Example:

```dart
MaterialApp(
  title: 'Shopping App',
  debugShowCheckedModeBanner: false,
  home: HomeScreen(),
)
```

Meaning:

```txt
This app is called Shopping App.
Do not show the debug banner.
Start the app with HomeScreen.
```

---

## Common Properties of `MaterialApp`

| Property | Purpose |
| --- | --- |
| `title` | App title used by the OS task switcher |
| `home` | First screen of the app (default `/` route) |
| `routes` | Named navigation route table |
| `initialRoute` | Starting route name when using `routes` |
| `onGenerateRoute` | Dynamic route factory (handles route arguments) |
| `onUnknownRoute` | Fallback 404 screen when a route name is not found |
| `theme` / `darkTheme` / `themeMode` | App colors, typography, and light/dark switching |
| `debugShowCheckedModeBanner` | Shows/hides the top-right DEBUG ribbon |
| `navigatorKey` | Global key to navigate without local `BuildContext` |
| `builder` | Wraps every route (e.g., global text scale clamp or loading overlay) |
| `locale` / `supportedLocales` / `localizationsDelegates` | Multi-language and RTL setup |

### Examples for Important `MaterialApp` Properties

#### `theme`, `darkTheme`, and `themeMode`

```dart
MaterialApp(
  theme: ThemeData.light(useMaterial3: true),
  darkTheme: ThemeData.dark(useMaterial3: true),
  themeMode: ThemeMode.system, // Follows device light/dark mode
  home: const HomeScreen(),
)
```

#### `onGenerateRoute` (Passing Arguments to Named Routes)

```dart
MaterialApp(
  onGenerateRoute: (settings) {
    if (settings.name == '/details') {
      final productId = settings.arguments as int;
      return MaterialPageRoute(
        builder: (_) => DetailsScreen(productId: productId),
      );
    }
    return MaterialPageRoute(builder: (_) => const HomeScreen());
  },
)
```

#### `onUnknownRoute` (404 Fallback Screen)

```dart
MaterialApp(
  routes: {'/': (_) => const HomeScreen()},
  onUnknownRoute: (settings) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: Center(child: Text('No route defined for ${settings.name}')),
      ),
    );
  },
)
```

#### `builder` (Wrapping Every Screen)

```dart
MaterialApp(
  builder: (context, child) {
    return SafeArea(child: child ?? const SizedBox.shrink());
  },
  home: const HomeScreen(),
)
```

---

# 4. `Scaffold`

## What is `Scaffold`?

`Scaffold` provides the basic visual structure of a screen.

It gives ready-made spaces for:

```txt
AppBar
Body
Drawer
FloatingActionButton
BottomNavigationBar
SnackBar
BottomSheet
```

Flutter’s official API explains that `Scaffold` supports common Material layout parts such as `AppBar`, `BottomAppBar`, and `FloatingActionButton`. ([Flutter API Docs][2])

---

## Simple Meaning

Think of `Scaffold` as the **layout frame of one screen**.

Example:

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Home'),
  ),
  body: const Center(
    child: Text('Home Page Body'),
  ),
)
```

Here:

```txt
AppBar = top area
body = main content area
```

---

## Real-Life Example

A mobile screen usually has:

```txt
Top bar
Main content
Bottom bar
Floating button
```

`Scaffold` provides these areas easily.

### All Major `Scaffold` Slots with Example

| Property | Purpose |
| --- | --- |
| `appBar` | Top bar widget (`AppBar`) |
| `body` | Primary screen content |
| `floatingActionButton` | Primary circular/extended action button |
| `floatingActionButtonLocation` | Placement of the FAB (`endFloat`, `centerDocked`, etc.) |
| `drawer` / `endDrawer` | Left and right slide-out navigation drawers |
| `bottomNavigationBar` | Bottom tabs (`NavigationBar` / `BottomNavigationBar`) |
| `backgroundColor` | Custom page background color |
| `resizeToAvoidBottomInset` | Whether body resizes when keyboard opens (`true` by default) |

```dart
Scaffold(
  backgroundColor: Colors.grey.shade50,
  appBar: AppBar(title: const Text('Store')),
  drawer: const Drawer(
    child: Center(child: Text('Menu Drawer')),
  ),
  body: const Center(child: Text('Main Store Body')),
  floatingActionButton: FloatingActionButton(
    onPressed: () {},
    child: const Icon(Icons.add_shopping_cart),
  ),
  floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
  bottomNavigationBar: NavigationBar(
    destinations: const [
      NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
    ],
  ),
)
```

---

# 5. `AppBar`

## What is `AppBar`?

`AppBar` is the top bar of the screen.

It is usually placed inside the `appBar` property of `Scaffold`.

Flutter’s official API says app bars are typically used in `Scaffold.appBar`, which places the app bar as a fixed-height widget at the top of the screen. ([Flutter API Docs][3])

---

## Basic Example

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Dashboard'),
  ),
  body: const Center(
    child: Text('Dashboard Screen'),
  ),
)
```

---

## Common Properties of `AppBar`

| Property | Purpose |
| --- | --- |
| `title` | Shows screen title |
| `backgroundColor` | Sets app bar background color |
| `foregroundColor` | Sets default color for title and icons |
| `centerTitle` | Centers the title (`bool`) |
| `leading` | Left-side widget, usually back/menu icon |
| `automaticallyImplyLeading` | Auto-adds back arrow or drawer button when `true` |
| `actions` | Right-side buttons/icons (`List<Widget>`) |
| `elevation` | Shadow below app bar |
| `scrolledUnderElevation` | Material 3 elevation when content scrolls under the bar |
| `bottom` | Extra widget below title (typically `TabBar`) |
| `flexibleSpace` | Background widget stacked behind title (e.g., gradient) |

### Example: `AppBar` with Gradient `flexibleSpace` and `foregroundColor`

```dart
AppBar(
  title: const Text('Catalog'),
  centerTitle: true,
  foregroundColor: Colors.white,
  automaticallyImplyLeading: false,
  scrolledUnderElevation: 0,
  flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Colors.indigo, Colors.blue],
      ),
    ),
  ),
)
```

---

## Example with Icons

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Products'),
    centerTitle: true,
    backgroundColor: Colors.blue,
    leading: const Icon(Icons.menu),
    actions: [
      IconButton(
        icon: const Icon(Icons.search),
        onPressed: () {
          print('Search clicked');
        },
      ),
      IconButton(
        icon: const Icon(Icons.shopping_cart),
        onPressed: () {
          print('Cart clicked');
        },
      ),
    ],
  ),
  body: const Center(
    child: Text('Product List'),
  ),
)
```

---

## `AppBar` Layout

```txt
------------------------------------------------
| leading |          title          | actions   |
------------------------------------------------
|                 body content                  |
------------------------------------------------
```

Example:

```txt
------------------------------------------------
| menu    |        Products         | search cart |
------------------------------------------------
```

---

# 6. `body`

## What is `body`?

`body` is the main content area of the screen.

It belongs to `Scaffold`.

Example:

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Home'),
  ),
  body: const Center(
    child: Text('Welcome'),
  ),
)
```

Here, the `Text` widget is displayed in the body area.

---

## Simple Meaning

```txt
AppBar = screen heading area
body = main content area
```

---

## Body with `Center`

```dart
body: const Center(
  child: Text('Hello Flutter'),
)
```

This shows text in the center of the screen.

---

## Body with `Column`

```dart
body: Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: const [
    Text('Welcome'),
    Text('Learn Flutter'),
    Text('Build Apps'),
  ],
)
```

This displays widgets vertically.

---

## Body with `ListView`

```dart
body: ListView(
  children: const [
    ListTile(
      leading: Icon(Icons.person),
      title: Text('Javid'),
      subtitle: Text('Flutter Developer'),
    ),
    ListTile(
      leading: Icon(Icons.person),
      title: Text('Rahul'),
      subtitle: Text('Java Developer'),
    ),
  ],
)
```

This displays scrollable content.

---

# 7. `title`

The word `title` can appear in two common places:

```txt
MaterialApp title
AppBar title
```

They are not the same.

---

## 7.1 `MaterialApp title`

```dart
MaterialApp(
  title: 'Food Delivery App',
)
```

This title is used by the operating system or app switcher in some platforms.

It is not usually visible inside the mobile app screen.

---

## 7.2 `AppBar title`

```dart
AppBar(
  title: const Text('Home Page'),
)
```

This title is visible at the top of the screen.

Flutter’s official API describes `AppBar.title` as the primary widget displayed in the app bar, typically a `Text` widget describing the current contents of the app. ([Flutter API Docs][4])

---

## Difference Between Both

| `MaterialApp title`                       | `AppBar title`                  |
| ----------------------------------------- | ------------------------------- |
| App-level title                           | Screen-level title              |
| Usually not directly visible on mobile UI | Visible in top bar              |
| Used by system/app switcher               | Used by user to identify screen |
| Written inside `MaterialApp`              | Written inside `AppBar`         |

---

## Example

```dart
MaterialApp(
  title: 'My Shopping App',
  home: Scaffold(
    appBar: AppBar(
      title: const Text('Products'),
    ),
    body: const Center(
      child: Text('Product List'),
    ),
  ),
)
```

Meaning:

```txt
App title: My Shopping App
Current screen title: Products
```

---

# 8. `debugShowCheckedModeBanner`

## What is `debugShowCheckedModeBanner`?

When Flutter runs in debug mode, it shows a small **DEBUG** banner on the top-right corner.

To hide it:

```dart
debugShowCheckedModeBanner: false
```

Flutter’s official documentation explains that this banner exists because debug mode enables many diagnostics, so debug performance does not represent release performance. ([Flutter API Docs][5])

---

## Example

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    appBar: AppBar(
      title: const Text('Home'),
    ),
    body: const Center(
      child: Text('Hello Flutter'),
    ),
  ),
)
```

---

## Important Point

This property belongs to `MaterialApp`, not `Scaffold`.

Correct:

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
)
```

Wrong:

```dart
Scaffold(
  debugShowCheckedModeBanner: false,
)
```

---

# 9. `routes`

## What are Routes?

Routes are named pages/screens in a Flutter app.

Example:

```txt
/        → HomeScreen
/login   → LoginScreen
/profile → ProfileScreen
```

`MaterialApp.routes` is the application’s top-level routing table. When `Navigator.pushNamed` is called, Flutter looks up the route name in this map. ([Flutter API Docs][6])

---

## Why Use Routes?

Without routes:

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const ProfileScreen(),
  ),
);
```

With routes:

```dart
Navigator.pushNamed(context, '/profile');
```

Routes make navigation cleaner, especially when the app has many screens.

---

## Basic Routes Example

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  title: 'Routes Demo',
  initialRoute: '/',
  routes: {
    '/': (context) => const HomeScreen(),
    '/login': (context) => const LoginScreen(),
    '/profile': (context) => const ProfileScreen(),
  },
)
```

---

## Full Example with Routes

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Routes Demo',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/login');
          },
          child: const Text('Go to Login'),
        ),
      ),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Screen'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/profile');
          },
          child: const Text('Go to Profile'),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Screen'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Go Back'),
        ),
      ),
    );
  }
}
```

---

# 10. `home` vs `routes`

## Using `home`

Use `home` when the app has one main starting screen.

```dart
MaterialApp(
  home: HomeScreen(),
)
```

Flutter’s official API says `home` is the widget for the default route `/`, and it is displayed first when the app starts normally unless `initialRoute` is specified. ([Flutter API Docs][7])

---

## Using `routes`

Use `routes` when the app has multiple named screens.

```dart
MaterialApp(
  routes: {
    '/': (context) => const HomeScreen(),
    '/login': (context) => const LoginScreen(),
  },
)
```

---

## Important Rule

Do not use both `home` and route `/` together.

Avoid this:

```dart
MaterialApp(
  home: const HomeScreen(),
  routes: {
    '/': (context) => const AnotherHomeScreen(),
  },
)
```

Better:

```dart
MaterialApp(
  routes: {
    '/': (context) => const HomeScreen(),
    '/login': (context) => const LoginScreen(),
  },
)
```

Flutter’s `MaterialApp` constructor requires at least one of `home`, `routes`, `onGenerateRoute`, or `builder` to be non-null. If only `routes` is used, it must include `/` as the default route. ([Flutter API Docs][8])

---

# 11. Complete Beginner App Example

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyShoppingApp());
}

class MyShoppingApp extends StatelessWidget {
  const MyShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/products': (context) => const ProductsScreen(),
        '/cart': (context) => const CartScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Home'),
        centerTitle: true,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/products');
          },
          child: const Text('View Products'),
        ),
      ),
    );
  }
}

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
            icon: const Icon(Icons.shopping_cart),
          ),
        ],
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.fastfood),
            title: Text('Burger'),
            subtitle: Text('₹120'),
          ),
          ListTile(
            leading: Icon(Icons.local_pizza),
            title: Text('Pizza'),
            subtitle: Text('₹250'),
          ),
          ListTile(
            leading: Icon(Icons.restaurant),
            title: Text('Biryani'),
            subtitle: Text('₹180'),
          ),
        ],
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
      ),
      body: const Center(
        child: Text(
          'Your cart is empty',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
```

---

# 12. Code Flow Explanation

## Step 1

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyShoppingApp root widget.

```dart
void main() {
  runApp(const MyShoppingApp());
}
```

The app starts from `main()` and loads `MyShoppingApp`.

---

## Step 2

```dart
MaterialApp(
  title: 'Shopping App',
  debugShowCheckedModeBanner: false,
  initialRoute: '/',
  routes: {
    '/': (context) => const HomeScreen(),
    '/products': (context) => const ProductsScreen(),
    '/cart': (context) => const CartScreen(),
  },
)
```

`MaterialApp` controls app-level setup.

It defines:

```txt
App title
Debug banner setting
Starting route
Screen routes
```

---

## Step 3

```dart
Scaffold(
  appBar: AppBar(),
  body: Widget(),
)
```

Each screen uses `Scaffold` to create a proper page structure.

---

## Step 4

```dart
Navigator.pushNamed(context, '/products');
```

This moves from one screen to another using a route name.

---

# 13. Common Mistakes

## Mistake 1: Writing `debugShowCheckedModeBanner` inside `Scaffold`

Wrong:

```dart
Scaffold(
  debugShowCheckedModeBanner: false,
)
```

Correct:

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
)
```

---

## Mistake 2: Missing `home` or `routes`

Wrong:

```dart
MaterialApp(
  title: 'My App',
)
```

Correct:

```dart
MaterialApp(
  title: 'My App',
  home: HomeScreen(),
)
```

or:

```dart
MaterialApp(
  title: 'My App',
  routes: {
    '/': (context) => HomeScreen(),
  },
)
```

---

## Mistake 3: Using `home` and `/` Route Together

Avoid:

```dart
MaterialApp(
  home: HomeScreen(),
  routes: {
    '/': (context) => LoginScreen(),
  },
)
```

Use one clear starting method.

---

## Mistake 4: AppBar Without Scaffold

Wrong:

```dart
MaterialApp(
  home: AppBar(
    title: Text('Home'),
  ),
)
```

Correct:

```dart
MaterialApp(
  home: Scaffold(
    appBar: AppBar(
      title: Text('Home'),
    ),
    body: Text('Body'),
  ),
)
```

---

## Mistake 5: Route Name Spelling Error

Declared route:

```dart
routes: {
  '/profile': (context) => ProfileScreen(),
}
```

Wrong navigation:

```dart
Navigator.pushNamed(context, '/profiles');
```

Correct:

```dart
Navigator.pushNamed(context, '/profile');
```

---

# 14. Best Practices

## 1. Keep `MaterialApp` only once

Usually, one app should have one main `MaterialApp`.

Good:

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
void main() {
  runApp(const MyApp());
}
```

Inside `MyApp`:

```dart
return MaterialApp(...);
```

Avoid creating `MaterialApp` again inside every screen.

---

## 2. Use `Scaffold` for each screen

Each full page should normally have its own `Scaffold`.

Example:

```dart
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(...);
  }
}
```

---

## 3. Use named routes for multiple screens

For 2 or more screens, routes make navigation cleaner.

```dart
routes: {
  '/': (context) => const HomeScreen(),
  '/login': (context) => const LoginScreen(),
  '/profile': (context) => const ProfileScreen(),
}
```

---

## 4. Hide debug banner during class projects

```dart
debugShowCheckedModeBanner: false
```

This makes the app preview cleaner during learning and screenshots.

---

# 15. Mini Project: Simple Navigation App

## Requirement

Create an app with 3 screens:

```txt
Home Screen
About Screen
Contact Screen
```

Use:

```txt
MaterialApp
Scaffold
AppBar
body
routes
title
debugShowCheckedModeBanner
```

---

## Solution

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const SimpleNavigationApp());
}

class SimpleNavigationApp extends StatelessWidget {
  const SimpleNavigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Navigation App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/about': (context) => const AboutScreen(),
        '/contact': (context) => const ContactScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to Home Screen',
              style: TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/about');
              },
              child: const Text('Go to About'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/contact');
              },
              child: const Text('Go to Contact'),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: const Center(
        child: Text(
          'This is About Screen',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact'),
      ),
      body: const Center(
        child: Text(
          'This is Contact Screen',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
```

---

# 16. Quick Revision Table

| Topic                        | Simple Meaning           |
| ---------------------------- | ------------------------ |
| `MaterialApp`                | Main app-level widget    |
| `Scaffold`                   | Screen layout structure  |
| `AppBar`                     | Top bar of screen        |
| `body`                       | Main content area        |
| `routes`                     | Named screen navigation  |
| `title` in `MaterialApp`     | App/system title         |
| `title` in `AppBar`          | Visible screen title     |
| `debugShowCheckedModeBanner` | Shows/hides DEBUG banner |

---

# 17. Practice Tasks

## Task 1

Create a Flutter app with:

```txt
MaterialApp
Scaffold
AppBar
body
```

Show text:

```txt
Welcome to Flutter
```

---

## Task 2

Hide the debug banner using:

```dart
debugShowCheckedModeBanner: false
```

---

## Task 3

Create 3 routes:

```txt
/
/login
/dashboard
```

Navigate from Home to Login and Login to Dashboard.

---

## Task 4

Create an `AppBar` with:

```txt
title
centerTitle
backgroundColor
actions
```

---

## Task 5

Create a food app screen:

```txt
App title: Food App
AppBar title: Food Menu
Body: List of 5 food items
Cart icon in AppBar actions
```

---

# 18. Final Summary

The basic Flutter app structure is:

```dart
MaterialApp(
  title: 'App Name',
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    appBar: AppBar(
      title: Text('Screen Name'),
    ),
    body: Widget(),
  ),
)
```

Simple meaning:

```txt
MaterialApp = complete app setup
Scaffold = one screen structure
AppBar = top bar
body = main content
routes = navigation map
title = app/screen name
debugShowCheckedModeBanner = debug label control
```

This structure is the foundation for building almost every beginner Flutter screen.

[1]: https://api.flutter.dev/flutter/material/MaterialApp-class.html "MaterialApp class - material library - Dart API"
[2]: https://api.flutter.dev/flutter/material/Scaffold-class.html "Scaffold class - material library - Dart API"
[3]: https://api.flutter.dev/flutter/material/AppBar-class.html "AppBar class - material library - Dart API"
[4]: https://api.flutter.dev/flutter/material/AppBar/title.html "title property - AppBar class - material library - Dart API"
[5]: https://api.flutter.dev/flutter/material/MaterialApp/debugShowCheckedModeBanner.html "debugShowCheckedModeBanner - material.dart"
[6]: https://api.flutter.dev/flutter/material/MaterialApp/routes.html "routes property - MaterialApp class - material library"
[7]: https://api.flutter.dev/flutter/material/MaterialApp/home.html "home property - MaterialApp class - material library - Dart API"
[8]: https://api.flutter.dev/flutter/material/MaterialApp/MaterialApp.html "MaterialApp constructor - Dart API"

---

⬅️ [Previous: Module 02](../02-Project_Anatomy/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 04](../04-Widget_Tree_Concept/Readme.md) ➡️
