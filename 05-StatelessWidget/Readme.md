# `build()`, Immutability, When to Use, `BuildContext`, Passing Data via Constructor

## Topics: 

```txt
build()
immutability
when to use StatelessWidget / StatefulWidget
BuildContext
passing data via constructor
```

---

# 1. Introduction

In Flutter, UI is created using **widgets**. A widget describes what should appear on the screen. Flutter widgets are immutable descriptions of UI, and Flutter converts them into elements that manage the underlying render tree. ([Flutter API Docs][1])

A basic Flutter widget looks like this:

```dart
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('Hello Flutter');
  }
}
```

The most important method here is:

```dart
Widget build(BuildContext context)
```

---

# 2. What is `build()`?

## Simple Definition

`build()` is a method that returns the UI of a widget.

Flutter documentation explains that a widget’s main job is to implement a `build()` function, which describes the widget using other lower-level widgets. ([Flutter][2])

Simple meaning:

```txt
build() = method that builds the UI
```

---

## Basic Example

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('Welcome to Flutter');
  }
}
```

Here:

```dart
return const Text('Welcome to Flutter');
```

means this widget displays a `Text` widget.

---

# 3. Structure of `build()`

```dart
@override
Widget build(BuildContext context) {
  return Widget();
}
```

## Explanation

| Part                   | Meaning                                   |
| ---------------------- | ----------------------------------------- |
| `@override`            | We are overriding the parent class method |
| `Widget`               | Return type of the method                 |
| `build`                | Method name                               |
| `BuildContext context` | Location information of the widget        |
| `return`               | Returns the UI widget                     |

---

# 4. `build()` in `StatelessWidget`

A `StatelessWidget` is used when the widget does not manage mutable state. Flutter’s API describes `StatelessWidget` as a widget that does not require mutable state and builds other widgets that describe the UI more concretely. ([Flutter API Docs][3])

Example:

```dart
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Welcome Student',
          style: TextStyle(fontSize: 26),
        ),
      ),
    );
  }
}
```

This widget is stateless because the displayed text does not change internally.

---

# 5. `build()` in `StatefulWidget`

A `StatefulWidget` is used when the widget has mutable state. Flutter’s API explains that state is information that can be read when the widget is built and might change during the widget’s lifetime. ([Flutter API Docs][4])

Example:

```dart
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int count = 0;

  void increaseCount() {
    setState(() {
      count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter Example'),
      ),
      body: Center(
        child: Text(
          'Count: $count',
          style: const TextStyle(fontSize: 30),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: increaseCount,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

When the button is clicked:

```txt
count changes
↓
setState() is called
↓
build() runs again
↓
UI updates
```

---

# 6. When is `build()` Called?

`build()` can be called many times during the app lifecycle. Flutter’s API says the framework calls the `build()` method in different situations to describe the part of the UI represented by the widget. ([Flutter API Docs][5])

Common situations:

```txt
When the widget appears first time
When setState() is called
When parent widget rebuilds
When inherited data changes
When screen size/theme/localization changes
```

---

## Important Rule

Do not put heavy work inside `build()`.

Bad:

```dart
@override
Widget build(BuildContext context) {
  fetchProductsFromApi(); // bad practice
  return const Scaffold();
}
```

Why this is bad:

```txt
build() may run many times.
API calls may repeat unnecessarily.
App performance may reduce.
```

Better:

```dart
@override
void initState() {
  super.initState();
  fetchProductsFromApi();
}
```

The `initState()` method is called exactly once for each `State` object when it is inserted into the tree. ([Flutter API Docs][6])

---

# 7. What is Immutability?

## Simple Definition

Immutability means once an object is created, its values should not be changed.

Flutter widgets are immutable. Flutter’s official API describes a widget as an immutable description of part of the user interface. ([Flutter API Docs][1])

Simple meaning:

```txt
Widget object values should not be changed after creation.
```

---

## Example

```dart
const Text('Hello')
```

This `Text` widget describes:

```txt
Show the word Hello
```

If the text changes to:

```dart
const Text('Welcome')
```

Flutter creates a new widget description.

---

# 8. Why Are Flutter Widgets Immutable?

Flutter’s architecture documentation explains that because widgets are immutable, a change to the widget tree creates a new set of widget objects, but this does not mean the underlying representation must be rebuilt from zero. ([Flutter][7])

Simple explanation:

```txt
Widgets are lightweight descriptions.
Flutter can recreate them quickly.
The element tree helps Flutter compare old and new widgets.
Only necessary UI parts are updated.
```

---

## Example

Before state change:

```dart
Text('Count: 0')
```

After state change:

```dart
Text('Count: 1')
```

Flutter creates a new `Text` widget description, compares it with the old one, and updates the needed part of the UI.

---

# 9. Mutable State vs Immutable Widget

This is very important.

## Widget is immutable

```dart
class UserCard extends StatelessWidget {
  final String name;

  const UserCard({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Text(name);
  }
}
```

Here, `name` is `final`.

That means after creating the widget, the value should not be changed.

---

## State is mutable

```dart
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int count = 0;

  void increment() {
    setState(() {
      count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text('Count: $count');
  }
}
```

Here:

```txt
CounterScreen widget = immutable
count variable inside State = mutable
```

Flutter separates widget configuration from state. The `State` object stores mutable information for a `StatefulWidget`. ([Flutter API Docs][8])

---

# 10. When to Use `StatelessWidget`

Use `StatelessWidget` when the UI does not change internally.

## Good examples

```txt
Logo widget
Static title
Profile display card
Product card with fixed data
Button UI
Welcome screen
About screen
```

Example:

```dart
class ProductCard extends StatelessWidget {
  final String name;
  final double price;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text('₹$price'),
      ),
    );
  }
}
```

This widget only displays data passed from outside.

So `StatelessWidget` is enough.

---

# 11. When to Use `StatefulWidget`

Use `StatefulWidget` when the UI changes based on internal state.

## Good examples

```txt
Counter value
Password visibility toggle
Checkbox selection
Radio button selection
Form input validation
Loading indicator
Tab selection
Expanded/collapsed card
Favorite button
```

Example:

```dart
class PasswordField extends StatefulWidget {
  const PasswordField({super.key});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool isHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: isHidden,
      decoration: InputDecoration(
        labelText: 'Password',
        suffixIcon: IconButton(
          icon: Icon(
            isHidden ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() {
              isHidden = !isHidden;
            });
          },
        ),
      ),
    );
  }
}
```

Here, the UI changes when the eye icon is clicked.

So `StatefulWidget` is needed.

---

# 12. What is `BuildContext`?

## Simple Definition

`BuildContext` tells Flutter where a widget is located in the widget tree.

Flutter’s API defines `BuildContext` as a handle to the location of a widget in the widget tree. ([Flutter API Docs][9])

Simple meaning:

```txt
BuildContext = address/location of a widget in the widget tree
```

---

## Example

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Center(
      child: Text('Hello'),
    ),
  );
}
```

Here, `context` represents the location of this widget inside the tree.

---

# 13. Why Do We Need `BuildContext`?

`BuildContext` helps us access information from the widget tree.

Common uses:

```txt
Navigation
Theme access
Screen size access
Snackbar
Dialog
InheritedWidget / Provider access
Localization
```

---

## Example 1: Navigation

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const ProfileScreen(),
  ),
);
```

Here, `context` helps `Navigator` find the navigation system above the current widget.

---

## Example 2: Theme (`Theme.of` vs `ColorScheme.of` / `TextTheme.of`)

```dart
Text(
  'Hello',
  style: Theme.of(context).textTheme.headlineMedium,
)

// Granular lookups in newer Flutter versions (only rebuild when that sub-aspect changes):
final colors = ColorScheme.of(context);
final textTheme = TextTheme.of(context);
```

Here, `context` helps Flutter find the nearest `Theme`.

---

## Example 3: Screen Size (`MediaQuery.sizeOf` vs `MediaQuery.of`)

```dart
// Recommended: rebuilds ONLY when screen size changes (not when keyboard opens)
final screenWidth = MediaQuery.sizeOf(context).width;

// Reads full MediaQueryData (rebuilds on any MediaQuery property change)
final mediaData = MediaQuery.of(context);
```

Here, `context` helps Flutter access screen size information.

---

## Example 4: SnackBar & Dialog

```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('Saved successfully'),
  ),
);
```

And checking `context.mounted` after `await` in a `StatelessWidget` callback:

```dart
ElevatedButton(
  onPressed: () async {
    await Future.delayed(const Duration(seconds: 1));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Done after async wait')),
    );
  },
  child: const Text('Save'),
)
```

Here, `context` helps Flutter find `ScaffoldMessenger` safely.

---

# 14. Common `BuildContext` Mistake

## Problem

Using a `context` that is above `Scaffold` for `SnackBar`.

Wrong:

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hello')),
            );
          },
          child: const Text('Show SnackBar'),
        ),
      ),
    );
  }
}
```

Sometimes the `context` may not be under the widget you are trying to access.

Better:

```dart
class SnackBarExample extends StatelessWidget {
  const SnackBarExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Builder(
          builder: (newContext) {
            return ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(newContext).showSnackBar(
                  const SnackBar(
                    content: Text('Hello Student'),
                  ),
                );
              },
              child: const Text('Show SnackBar'),
            );
          },
        ),
      ),
    );
  }
}
```

`Builder` gives a new `BuildContext` below the current location.

---

# 15. Passing Data via Constructor

## Simple Definition

Passing data via constructor means sending values from one widget to another widget when creating that widget.

Example:

```dart
ProductCard(
  name: 'Biryani',
  price: 180,
)
```

Here, `name` and `price` are passed to `ProductCard`.

Flutter’s cookbook shows passing data to a new screen by creating the detail screen with data and navigating to it. ([Flutter][10])

---

# 16. Why Pass Data via Constructor?

Use constructor passing when:

```txt
Parent widget has data
Child widget needs that data
Data is simple and direct
The child only needs to display or use the value
```

Example:

```txt
HomeScreen has product data.
ProductCard needs product name and price.
Pass product name and price through constructor.
```

---

# 17. Example: Passing Data to a Custom Widget

## Step 1: Create reusable widget

```dart
class StudentCard extends StatelessWidget {
  final String name;
  final String course;

  const StudentCard({
    super.key,
    required this.name,
    required this.course,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person),
        title: Text(name),
        subtitle: Text(course),
      ),
    );
  }
}
```

## Step 2: Use widget and pass data

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        children: [
          StudentCard(
            name: 'Javid',
            course: 'Flutter Development',
          ),
          StudentCard(
            name: 'Rahul',
            course: 'Java Full Stack',
          ),
        ],
      ),
    );
  }
}
```

Here:

```txt
HomeScreen passes data
StudentCard receives data
StudentCard displays data
```

---

# 18. Constructor Parameters: Required and Optional

## Required Constructor Parameters

Use `required` when the value must be passed.

```dart
class ProductCard extends StatelessWidget {
  final String name;
  final double price;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Text('$name - ₹$price');
  }
}
```

Usage:

```dart
ProductCard(
  name: 'Pizza',
  price: 250,
)
```

If you do not pass `name` or `price`, Dart shows an error.

---

## Optional Constructor Parameters

Use nullable values or default values when data is optional.

### Nullable value

```dart
class UserCard extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const UserCard({
    super.key,
    required this.name,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: imageUrl == null
          ? const Icon(Icons.person)
          : Image.network(imageUrl!),
      title: Text(name),
    );
  }
}
```

---

### Default value

```dart
class CustomButton extends StatelessWidget {
  final String text;
  final Color color;

  const CustomButton({
    super.key,
    required this.text,
    this.color = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
      ),
      onPressed: () {},
      child: Text(text),
    );
  }
}
```

Usage:

```dart
CustomButton(text: 'Login')
```

or:

```dart
CustomButton(
  text: 'Delete',
  color: Colors.red,
)
```

---

## Passing Callbacks & Child Widgets via Constructor

Reusable widgets often accept functions (`VoidCallback` or `ValueChanged<T>`) and child widgets (`Widget child`) so the parent controls behavior and content:

```dart
class ActionCard extends StatelessWidget {
  final String title;
  final VoidCallback onConfirm;
  final ValueChanged<bool> onToggle;
  final Widget? trailing;

  const ActionCard({
    super.key,
    required this.title,
    required this.onConfirm,
    required this.onToggle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: trailing ??
            ElevatedButton(
              onPressed: onConfirm,
              child: const Text('Confirm'),
            ),
        onTap: () => onToggle(true),
      ),
    );
  }
}
```

Usage:

```dart
ActionCard(
  title: 'Enable Notifications',
  onConfirm: () => debugPrint('Confirmed'),
  onToggle: (enabled) => debugPrint('Toggled: $enabled'),
)
```

---

## Why `const` Constructors Matter

When a widget has all `final` fields and a `const` constructor, calling `const MyBadge()` tells Dart to reuse the exact same object instance across rebuilds, helping Flutter skip redundant subtree work:

```dart
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    );
  }
}

// Usage: Flutter skips recreating this widget when title is constant
const SectionHeader(title: 'Featured Products')
```

---

# 19. Passing Data from One Screen to Another

## Example: Product List to Product Details

### Product model

```dart
class Product {
  final String name;
  final double price;
  final String description;

  const Product({
    required this.name,
    required this.price,
    required this.description,
  });
}
```

---

### Product list screen

```dart
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  final List<Product> products = const [
    Product(
      name: 'Biryani',
      price: 180,
      description: 'Hyderabadi spicy biryani',
    ),
    Product(
      name: 'Pizza',
      price: 250,
      description: 'Cheese loaded pizza',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];

          return ListTile(
            title: Text(product.name),
            subtitle: Text('₹${product.price}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return ProductDetailsScreen(
                      product: product,
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

---

### Product details screen

```dart
class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '₹${product.price}',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            Text(product.description),
          ],
        ),
      ),
    );
  }
}
```

Flow:

```txt
ProductListScreen
↓
User taps product
↓
Navigator opens ProductDetailsScreen
↓
Product object is passed through constructor
↓
Details screen displays product data
```

---

# 20. Complete Example: `build()`, `BuildContext`, Constructor Data

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CourseScreen(),
    );
  }
}

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses'),
      ),
      body: ListView(
        children: const [
          CourseCard(
            title: 'Flutter Development',
            duration: '45 Days',
            trainer: 'Javid',
          ),
          CourseCard(
            title: 'Java Full Stack',
            duration: '90 Days',
            trainer: 'Rahul',
          ),
          CourseCard(
            title: 'Firebase Basics',
            duration: '10 Days',
            trainer: 'Arun',
          ),
        ],
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final String title;
  final String duration;
  final String trainer;

  const CourseCard({
    super.key,
    required this.title,
    required this.duration,
    required this.trainer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        leading: const Icon(Icons.school),
        title: Text(title),
        subtitle: Text('Duration: $duration\nTrainer: $trainer'),
        trailing: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$title selected'),
              ),
            );
          },
          child: const Text('Join'),
        ),
      ),
    );
  }
}
```

---

# 21. Code Explanation

## `build()`

Every widget returns its UI from `build()`.

Example:

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(...);
}
```

---

## Immutability

Constructor values are marked as `final`.

```dart
final String title;
final String duration;
final String trainer;
```

This means once `CourseCard` is created, these values should not be changed.

---

## `BuildContext`

Used here:

```dart
ScaffoldMessenger.of(context).showSnackBar(...)
```

The `context` helps Flutter find the nearest `ScaffoldMessenger`.

---

## Passing data via constructor

Data is passed like this:

```dart
CourseCard(
  title: 'Flutter Development',
  duration: '45 Days',
  trainer: 'Javid',
)
```

Received like this:

```dart
const CourseCard({
  super.key,
  required this.title,
  required this.duration,
  required this.trainer,
});
```

Displayed like this:

```dart
title: Text(title),
subtitle: Text('Duration: $duration\nTrainer: $trainer'),
```

---

# 22. When to Use Each Concept

| Concept                  | When to Use                                                       |
| ------------------------ | ----------------------------------------------------------------- |
| `build()`                | Every widget uses it to return UI                                 |
| Immutability             | Use `final` fields in widgets to keep configuration stable        |
| `StatelessWidget`        | UI does not change internally                                     |
| `StatefulWidget`         | UI changes based on internal state                                |
| `BuildContext`           | Navigation, theme, media query, snackbar, dialog, provider access |
| Constructor data passing | Parent sends simple data to child widget or next screen           |

---

# 23. Common Beginner Mistakes

## Mistake 1: Changing widget variables directly

Bad:

```dart
class ProductCard extends StatelessWidget {
  String name;

  ProductCard({super.key, required this.name});

  void changeName() {
    name = 'New Name'; // bad idea
  }

  @override
  Widget build(BuildContext context) {
    return Text(name);
  }
}
```

Good:

```dart
class ProductCard extends StatelessWidget {
  final String name;

  const ProductCard({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Text(name);
  }
}
```

---

## Mistake 2: Doing API calls inside `build()`

Bad:

```dart
@override
Widget build(BuildContext context) {
  loadUsers();
  return const Scaffold();
}
```

Good:

```dart
@override
void initState() {
  super.initState();
  loadUsers();
}
```

---

## Mistake 3: Forgetting `required`

Bad:

```dart
class UserCard extends StatelessWidget {
  final String name;

  const UserCard({
    super.key,
    this.name, // error because name is non-nullable
  });

  @override
  Widget build(BuildContext context) {
    return Text(name);
  }
}
```

Good:

```dart
class UserCard extends StatelessWidget {
  final String name;

  const UserCard({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Text(name);
  }
}
```

---

## Mistake 4: Using wrong `BuildContext`

Sometimes a `context` is not under the widget you want to access.

Solution:

```dart
Builder(
  builder: (context) {
    return ElevatedButton(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Correct context')),
        );
      },
      child: const Text('Click'),
    );
  },
)
```

---

# 24. Best Practices

## 1. Keep widget fields `final`

```dart
final String title;
final int age;
final double price;
```

---

## 2. Use `const` constructors when possible

```dart
const Text('Hello')
const SizedBox(height: 20)
const Icon(Icons.home)
```

This helps Flutter optimize widget creation.

---

## 3. Keep `build()` clean

Good:

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: buildBody(),
  );
}
```

---

## 4. Split large UI into smaller widgets

Bad:

```txt
HomeScreen has 1000 lines
```

Good:

```txt
HomeScreen
├── HeaderSection
├── CategorySection
├── ProductList
└── BottomSection
```

---

## 5. Use constructor passing for simple parent-to-child data

Good:

```dart
ProductCard(
  name: product.name,
  price: product.price,
)
```

For large shared app state, use state management like Provider, Riverpod, Bloc, or similar.

---

# 25. Mini Project: Student Profile App

## Requirement

Create a Flutter app that displays student profile cards.

Each card should receive:

```txt
name
course
age
city
```

through constructor.

---

## Solution

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const StudentApp());
}

class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StudentScreen(),
    );
  }
}

class StudentScreen extends StatelessWidget {
  const StudentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profiles'),
      ),
      body: ListView(
        children: const [
          StudentCard(
            name: 'Javid',
            course: 'Flutter',
            age: 24,
            city: 'Vijayawada',
          ),
          StudentCard(
            name: 'Rahul',
            course: 'Java',
            age: 25,
            city: 'Hyderabad',
          ),
          StudentCard(
            name: 'Priya',
            course: 'Firebase',
            age: 23,
            city: 'Chennai',
          ),
        ],
      ),
    );
  }
}

class StudentCard extends StatelessWidget {
  final String name;
  final String course;
  final int age;
  final String city;

  const StudentCard({
    super.key,
    required this.name,
    required this.course,
    required this.age,
    required this.city,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.person),
        ),
        title: Text(name),
        subtitle: Text(
          'Course: $course\nAge: $age\nCity: $city',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.info),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$name is learning $course'),
              ),
            );
          },
        ),
      ),
    );
  }
}
```

---

# 26. Practice Tasks

## Task 1

Create a `BookCard` widget and pass these values through constructor:

```txt
bookName
author
price
```

---

## Task 2

Create a `FoodCard` widget and pass:

```txt
foodName
price
rating
```

Display 5 food items using `ListView`.

---

## Task 3

Create a `ProfileScreen` and pass:

```txt
name
email
phone
address
```

from `HomeScreen` to `ProfileScreen`.

---

## Task 4

Create a counter app and print this inside `build()`:

```dart
print('build method called');
```

Click the button and observe how many times `build()` runs.

---

# 27. Quick Revision

```txt
build()
Returns the UI of a widget.

immutability
Widget values should not be changed after creation.

StatelessWidget
Use when UI does not change internally.

StatefulWidget
Use when UI changes based on internal state.

BuildContext
Represents the widget's location in the widget tree.

Constructor data passing
Used to send data from parent widget to child widget or from one screen to another.
```

---

# 28. Final Summary

The most important Flutter beginner idea is:

```txt
Widgets are immutable UI descriptions.
build() creates those descriptions.
BuildContext tells where the widget is located.
Constructor passing sends data into widgets.
```

Simple flow:

```txt
Parent widget has data
        ↓
Pass data through constructor
        ↓
Child widget receives final variables
        ↓
build() uses those variables
        ↓
UI is displayed
```

Example:

```dart
StudentCard(
  name: 'Javid',
  course: 'Flutter',
)
```

Inside `StudentCard`:

```dart
final String name;
final String course;
```

Then in `build()`:

```dart
Text(name)
Text(course)
```

That is the foundation of reusable Flutter widget development.

---

# Quick Check & Interview Questions

<details>
<summary>1. Why should custom StatelessWidget constructors include const and super.key?</summary>

Adding `const` allows Flutter to canonicalize and skip rebuilding unchanging subtrees, and `{super.key}` lets callers attach `ValueKey`/`GlobalKey` when reordering or inspecting the widget in lists or tests.

</details>

<details>
<summary>2. When does a StatelessWidget actually rebuild?</summary>

Whenever its parent rebuilds with updated constructor parameters, when an `InheritedWidget` (`Theme.of(context)`, `MediaQuery`) it reads changes, or when the route animates/updates its dependencies.

</details>

[1]: https://api.flutter.dev/flutter/widgets/Widget-class.html "Widget class - widgets library - Dart API"
[2]: https://docs.flutter.dev/ui "Building user interfaces with Flutter"
[3]: https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html "StatelessWidget class - widgets library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html "StatefulWidget class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/State/build.html "build method - State class - widgets library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/State/initState.html "initState method - State class - widgets library - Dart API"
[7]: https://docs.flutter.dev/resources/architectural-overview "Flutter architectural overview"
[8]: https://api.flutter.dev/flutter/widgets/State-class.html "State class - widgets library - Dart API"
[9]: https://api.flutter.dev/flutter/widgets/BuildContext-class.html "BuildContext class - widgets library - Dart API"
[10]: https://docs.flutter.dev/cookbook/navigation/passing-data "Send data to a new screen"

---

⬅️ [Previous: Module 04](../04-Widget_Tree_Concept/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 06](../06-StatefulWidgets/Readme.md) ➡️
