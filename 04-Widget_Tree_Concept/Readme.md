# Lecture Notes: Flutter Widget System

## Topics Covered

```txt
Everything is a widget
Composition over inheritance
Widget tree vs Element tree vs Render tree overview
```

---

# 1. Introduction

Flutter UI is built using **widgets**. Text, images, icons, buttons, rows, columns, padding, alignment, layout, navigation, themes, and even invisible layout helpers are widgets.

Flutter’s official layout documentation explains that almost everything in Flutter is a widget, including visible things like text and images and invisible layout things like rows, columns, and grids. Flutter layouts are created by **composing widgets together**. ([Flutter][1])

Basic idea:

```txt
Flutter UI = many small widgets combined together
```

Example:

```dart
Center(
  child: Text('Hello Flutter'),
)
```

Here:

```txt
Center = widget
Text = widget
child = widget placed inside another widget
```

---

# 2. Everything is a Widget

## 2.1 What is a Widget?

A widget is an object that describes part of the user interface.

Flutter’s official API describes a widget as an **immutable description** of part of a UI. Widgets are inflated into elements, and elements manage the underlying render tree. ([Flutter API Docs][2])

Simple meaning:

```txt
Widget = UI description
```

A widget tells Flutter:

```txt
What should appear?
How should it look?
Where should it be placed?
How should it behave?
```

---

## 2.2 Examples of Widgets

| UI Part              | Flutter Widget   |
| -------------------- | ---------------- |
| Text                 | `Text`           |
| Image                | `Image`          |
| Button               | `ElevatedButton` |
| Icon                 | `Icon`           |
| Screen structure     | `Scaffold`       |
| Top bar              | `AppBar`         |
| Horizontal layout    | `Row`            |
| Vertical layout      | `Column`         |
| Center alignment     | `Center`         |
| Padding space        | `Padding`        |
| Empty space          | `SizedBox`       |
| Navigation app setup | `MaterialApp`    |

Example combining visible and layout widgets:

```dart
Scaffold(
  appBar: AppBar(title: const Text('Widgets Demo')),
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        const Icon(Icons.flutter_dash, size: 48, color: Colors.blue),
        const SizedBox(height: 12),
        const Text('Everything is a Widget'),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {},
          child: const Text('Tap Me'),
        ),
      ],
    ),
  ),
)
```

---

## 2.3 Visible and Invisible Widgets

Not every widget is directly visible.

### Visible widgets

```dart
Text('Hello')
Icon(Icons.home)
Image.asset('assets/logo.png')
ElevatedButton(...)
```

These are visible on screen.

### Invisible layout widgets

```dart
Padding(...)
Center(...)
Column(...)
Row(...)
SizedBox(...)
Expanded(...)
```

These widgets may not directly draw something, but they control layout, spacing, alignment, and size.

Example:

```dart
Padding(
  padding: const EdgeInsets.all(20),
  child: Text('Hello Flutter'),
)
```

Here:

```txt
Text = visible widget
Padding = invisible layout widget
```

---

# 3. Simple Widget Tree Example

Code:

```dart
MaterialApp(
  home: Scaffold(
    appBar: AppBar(
      title: Text('Home'),
    ),
    body: Center(
      child: Text('Welcome'),
    ),
  ),
)
```

Widget tree:

```txt
MaterialApp
└── Scaffold
    ├── AppBar
    │   └── Text
    └── Center
        └── Text
```

This is called a **widget tree** because widgets are nested inside other widgets.

---

# 4. Why Flutter Says “Everything is a Widget”

In many frameworks, UI is divided into separate concepts:

```txt
View
Layout
Style
Controller
Animation
```

In Flutter, many of these are represented through widgets.

Example:

```dart
Container(
  padding: const EdgeInsets.all(16),
  margin: const EdgeInsets.all(10),
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(12),
  ),
  child: const Text('Hello'),
)
```

In this example:

| Concept  | Flutter Approach                 |
| -------- | -------------------------------- |
| Layout   | `Container`, `Padding`, `Margin` |
| Styling  | `BoxDecoration`                  |
| Child UI | `Text`                           |
| Shape    | `BorderRadius`                   |
| Color    | `Colors.blue`                    |

Flutter’s UI documentation says widgets describe what their view should look like based on their configuration and state. When state changes, Flutter rebuilds the widget description and compares it with the previous description to update the render tree efficiently. ([Flutter][3])

---

# 5. Widget Composition

## 5.1 What is Composition?

Composition means building a big UI by combining many small widgets.

Simple meaning:

```txt
Composition = small widgets joined together to make bigger widgets
```

Example:

```dart
Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: const [
        Icon(Icons.person),
        SizedBox(width: 12),
        Text('Javid'),
      ],
    ),
  ),
)
```

This UI is created by combining:

```txt
Card
Padding
Row
Icon
SizedBox
Text
```

---

## 5.2 Real-Life Example

Think about building a house.

A house is made using:

```txt
Bricks
Cement
Doors
Windows
Tiles
Paint
```

Similarly, Flutter apps are made using:

```txt
Text
Image
Container
Row
Column
Padding
Button
Card
```

Instead of creating one huge widget, we combine small widgets.

---

# 6. Composition Over Inheritance

## 6.1 What is Inheritance?

Inheritance means creating a class from another class.

Example:

```dart
class Animal {
  void eat() {
    print('Animal eats');
  }
}

class Dog extends Animal {
  void bark() {
    print('Dog barks');
  }
}
```

Here:

```txt
Dog inherits Animal
```

Inheritance is useful in programming, but Flutter UI usually prefers **composition**.

---

## 6.2 What is Composition Over Inheritance?

Composition over inheritance means:

```txt
Instead of creating large inheritance chains,
build features by combining smaller reusable objects/widgets.
```

Flutter’s internal design documentation says Flutter widgets are built using aggressive composition, and this causes UIs to contain many widgets. ([Flutter][4])

In simple Flutter terms:

```txt
Do not create one giant widget class for everything.
Create small widgets and combine them.
```

---

## 6.3 Bad Approach: Large Widget

```dart
class BigProfileScreen extends StatelessWidget {
  const BigProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // profile image code
          // name code
          // email code
          // button code
          // address code
          // settings code
          // logout code
        ],
      ),
    );
  }
}
```

Problem:

```txt
Too much code in one widget
Hard to read
Hard to reuse
Hard to test
Hard to maintain
```

---

## 6.4 Good Approach: Composition

```dart
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: const [
          ProfileHeader(),
          ProfileDetails(),
          ProfileActions(),
        ],
      ),
    );
  }
}
```

Now each part is separated:

```dart
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        CircleAvatar(
          radius: 40,
          child: Icon(Icons.person),
        ),
        SizedBox(height: 10),
        Text(
          'Javid',
          style: TextStyle(fontSize: 24),
        ),
      ],
    );
  }
}
```

```dart
class ProfileDetails extends StatelessWidget {
  const ProfileDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        ListTile(
          leading: Icon(Icons.email),
          title: Text('javid@example.com'),
        ),
        ListTile(
          leading: Icon(Icons.phone),
          title: Text('+91 9876543210'),
        ),
      ],
    );
  }
}
```

```dart
class ProfileActions extends StatelessWidget {
  const ProfileActions({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: null,
      child: Text('Edit Profile'),
    );
  }
}
```

This is composition.

---

# 7. Benefits of Composition

| Benefit                | Explanation                                        |
| ---------------------- | -------------------------------------------------- |
| Reusable code          | Same widget can be used in many screens            |
| Cleaner UI code        | Each widget has one responsibility                 |
| Easy debugging         | Error is easier to locate                          |
| Easy testing           | Small widgets are easier to test                   |
| Better teamwork        | Different developers can work on different widgets |
| Professional structure | Real Flutter apps use widget composition heavily   |

---

# 8. Example: Product Card Using Composition

## Output idea

```txt
--------------------------------
| [Image]  Biryani             |
|          ₹180                |
|          Delicious biryani   |
|          [Add to Cart]       |
--------------------------------
```

## Code

```dart
import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final String price;
  final String description;
  final IconData icon;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProductIcon(icon: icon),
            const SizedBox(width: 16),
            ProductInfo(
              name: name,
              price: price,
              description: description,
            ),
          ],
        ),
      ),
    );
  }
}
```

```dart
class ProductIcon extends StatelessWidget {
  final IconData icon;

  const ProductIcon({
    super.key,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: 50,
      color: Colors.orange,
    );
  }
}
```

```dart
class ProductInfo extends StatelessWidget {
  final String name;
  final String price;
  final String description;

  const ProductInfo({
    super.key,
    required this.name,
    required this.price,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.green,
            ),
          ),
          Text(description),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
}
```

Here:

```txt
ProductCard = complete card
ProductIcon = image/icon section
ProductInfo = text and button section
```

This is better than writing everything inside one big widget.

---

# 9. Widget Tree, Element Tree, Render Tree

Flutter has three important trees:

```mermaid
flowchart LR
    W["Widget Tree (Immutable Blueprint)"] -->|"createElement() / update()"| E["Element Tree (Mutable Lifecycle & State)"]
    E -->|"createRenderObject() / updateRenderObject()"| R["Render Tree (Layout Constraints & GPU Paint)"]
```

Flutter’s learning documentation describes these as Flutter’s three primary trees: `Widget`, `Element`, and `RenderObject`. Widgets provide the declarative API, elements connect widgets to rendering, and render objects translate widget values into painting calls. ([Flutter][5])

---

# 10. Widget Tree

## 10.1 What is Widget Tree?

The widget tree is the structure created by nesting widgets.

Example:

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Home'),
  ),
  body: const Center(
    child: Text('Hello'),
  ),
)
```

Widget tree:

```txt
Scaffold
├── AppBar
│   └── Text
└── Center
    └── Text
```

---

## 10.2 Important Points About Widgets

Widgets are:

```txt
Immutable
Lightweight
Configuration objects
Recreated often
Used to describe UI
```

Important meaning:

```txt
When UI changes, Flutter creates new widget objects.
Flutter does not directly edit the old widget.
```

Example:

```dart
Text('Hello')
```

When text changes:

```dart
Text('Welcome')
```

Flutter creates a new widget description.

---

# 11. Element Tree

## 11.1 What is Element Tree?

An element is the real connection between a widget and its place in the app tree.

Flutter’s API describes an element as an instantiation of a widget at a particular location in the tree. It also says that widgets are immutable, but the element at a location can stay while its associated widget changes after rebuilds. ([Flutter API Docs][6])

Simple meaning:

```txt
Widget = description
Element = live object that holds widget's location in the tree
```

---

## 11.2 Why Do We Need Elements?

Widgets are recreated often.

If Flutter only used widgets, it would lose track of:

```txt
Where the widget is located
Which state belongs to which widget
What changed after rebuild
What should be updated
```

Elements solve this problem.

They keep the connection between:

```txt
Old widget
New widget
State object
Render object
Tree location
```

---

## 11.3 Simple Example

First build:

```dart
Text('Hello')
```

Later rebuild:

```dart
Text('Welcome')
```

Flutter may keep the same element location and update its widget configuration.

Simple idea:

```txt
Old widget: Text('Hello')
Same element location
New widget: Text('Welcome')
```

### `Widget.canUpdate` — How Elements Reuse or Replace Nodes

When `build()` creates a new widget tree, the Element tree checks:

```dart
Widget.canUpdate(oldWidget, newWidget)
// returns: oldWidget.runtimeType == newWidget.runtimeType && oldWidget.key == newWidget.key
```

- **Same `runtimeType` and `key`**: Element stays alive, updates its `widget` reference, and keeps its `State` and `RenderObject` (fast!).
- **Different `runtimeType` or `key`**: Old element (and its `State`) is deactivated/unmounted, and a new element is created.

```dart
// Same type (Text -> Text): Element reused, only text content updates
Text('Count: 0')  // rebuilds to -> Text('Count: 1')

// Different type (Text -> Icon): Element replaced
isDone ? const Icon(Icons.check) : const Text('Pending')
```

### Types of Elements and RenderObjectWidgets

| Category | Element Type | Examples |
| --- | --- | --- |
| Component widgets | `StatelessElement`, `StatefulElement` | `MyCard`, `CounterScreen` (compose other widgets; no direct `RenderObject`) |
| Leaf render widgets | `LeafRenderObjectElement` | `RichText`, `RawImage` (no widget children) |
| Single-child render widgets | `SingleChildRenderObjectElement` | `Padding`, `Align`, `Opacity`, `Transform` |
| Multi-child render widgets | `MultiChildRenderObjectElement` | `Row`, `Column`, `Stack`, `Wrap` |

---

# 12. Render Tree

## 12.1 What is Render Tree?

The render tree is responsible for actual screen work like:

```txt
Layout
Size calculation
Position calculation
Painting
Hit testing
```

A `RenderObjectElement` has an associated `RenderObject`, and the render object handles concrete operations like layout, painting, and hit testing. ([Flutter API Docs][7])

Simple meaning:

```txt
Render tree = actual drawing and layout work
```

---

## 12.2 Examples of Render Objects

Flutter’s architecture overview explains that render objects are primitives such as `RenderParagraph` for text, `RenderImage` for images, and `RenderTransform` for transforms. ([Flutter][8])

| Widget      | Possible Render Work                             |
| ----------- | ------------------------------------------------ |
| `Text`      | Render paragraph/text                            |
| `Image`     | Render image                                     |
| `Container` | Render box/decoration depending on configuration |
| `Transform` | Render transform                                 |
| `Row`       | Render flex layout                               |
| `Column`    | Render flex layout                               |

---

# 13. Difference Between Widget, Element, and Render Tree

| Tree         | Simple Meaning        | Main Job                                           |
| ------------ | --------------------- | -------------------------------------------------- |
| Widget tree  | UI description        | Says what UI should look like                      |
| Element tree | Live connection       | Holds location and links widgets to render objects |
| Render tree  | Drawing/layout system | Calculates size, position, paint, and hit testing  |

---

## Easy Memory Trick

```txt
Widget = What should be shown?
Element = Where is it in the app?
RenderObject = How to layout and draw it?
```

---

# 14. Simple Comparison Example

Code:

```dart
const Center(
  child: Text('Hello Flutter'),
)
```

### Widget tree

```txt
Center
└── Text
```

### Element tree

```txt
CenterElement
└── TextElement
```

### Render tree

```txt
RenderPositionedBox
└── RenderParagraph
```

Meaning:

```txt
Center widget describes center alignment.
Center element stores its position in the tree.
RenderPositionedBox performs layout positioning.

Text widget describes text.
Text element stores its location.
RenderParagraph paints the text.
```

---

# 15. Important: Not Every Widget Directly Draws UI

Some widgets create render objects.

Some widgets only help organize or configure other widgets.

Example:

```dart
StatelessWidget
StatefulWidget
InheritedWidget
```

These are mainly component/configuration widgets.

Render-object widgets are closer to actual layout and painting.

Flutter’s architecture overview explains that during the build phase, Flutter creates or updates render objects for `RenderObjectElement`s in the element tree. ([Flutter][8])

---

# 16. Build and Rebuild Overview

## 16.1 What Happens When UI Changes?

Suppose we have this:

```dart
Text('Count: 0')
```

After button click:

```dart
Text('Count: 1')
```

Flutter process:

```txt
State changes
    ↓
build() runs again
    ↓
New widget tree is created
    ↓
Element tree compares old and new widgets
    ↓
Render tree updates only what is needed
    ↓
Screen is updated
```

Flutter’s UI documentation explains that when a widget’s state changes, the widget rebuilds its description, and the framework compares it with the previous description to determine minimal changes needed in the render tree. ([Flutter][3])

---

# 17. Full Example: Counter App Flow

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const CounterApp());
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CounterScreen(),
    );
  }
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int count = 0;

  void incrementCount() {
    setState(() {
      count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    print('Build method called');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget Tree Demo'),
      ),
      body: Center(
        child: Text(
          'Count: $count',
          style: const TextStyle(fontSize: 30),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: incrementCount,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

## What happens when button is clicked?

```txt
User taps FloatingActionButton
    ↓
incrementCount() runs
    ↓
setState() changes count
    ↓
build() runs again
    ↓
New widget tree is created
    ↓
Text changes from Count: 0 to Count: 1
    ↓
Element tree updates the related part
    ↓
Render tree paints updated text
```

---

# 18. Common Beginner Confusion

## Confusion 1: “Does Flutter recreate the whole app?”

Flutter may recreate widget objects during rebuild, but it does not blindly redraw everything from zero.

Better understanding:

```txt
Widgets are recreated.
Elements are reused when possible.
Render objects are updated only where needed.
```

---

## Confusion 2: “Is widget the actual thing on screen?”

Not exactly.

```txt
Widget = description
RenderObject = actual layout/painting object
```

A widget is like a blueprint. The render object performs the real layout and painting work.

---

## Confusion 3: “Why is build() called many times?”

`build()` can be called many times because widgets are lightweight descriptions.

So do not put heavy work inside `build()`.

Avoid:

```dart
@override
Widget build(BuildContext context) {
  fetchDataFromApi(); // bad practice
  return Scaffold(...);
}
```

Better:

```dart
@override
void initState() {
  super.initState();
  fetchDataFromApi();
}
```

---

# 19. Best Practices

## 19.1 Create Small Widgets

Bad:

```dart
class HomeScreen extends StatelessWidget {
  // 1000 lines of UI code
}
```

Good:

```dart
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        HeaderSection(),
        ProductListSection(),
        FooterSection(),
      ],
    );
  }
}
```

---

## 19.2 Prefer Composition

Use:

```dart
Card(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('Hello'),
  ),
)
```

Instead of creating unnecessary inheritance chains.

---

## 19.3 Keep Widgets Reusable

Reusable widget:

```dart
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(text),
    );
  }
}
```

Usage:

```dart
CustomButton(
  text: 'Login',
  onPressed: () {},
)
```

```dart
CustomButton(
  text: 'Register',
  onPressed: () {},
)
```

One widget, multiple uses.

---

# 20. Classroom Analogy

## Flutter app as a restaurant menu

| Flutter Concept | Restaurant Analogy                            |
| --------------- | --------------------------------------------- |
| Widget          | Menu item description                         |
| Element         | Order placed at table number                  |
| RenderObject    | Kitchen preparing and serving the actual food |

Example:

```txt
Widget says: "Show Biryani"
Element says: "This Biryani belongs to Table 5"
RenderObject says: "Prepare and serve it visually on screen"
```

---

# 21. Quick Revision

```txt
Everything is a widget:
Flutter UI is built using widgets.

Composition:
Build big UI by combining small widgets.

Composition over inheritance:
Prefer combining reusable widgets instead of creating complex parent-child class chains.

Widget tree:
The UI description tree.

Element tree:
The live tree that connects widgets to their position and state.

Render tree:
The tree responsible for layout, painting, and hit testing.
```

---

# 22. Practice Tasks

## Task 1

Create this widget tree:

```txt
Scaffold
└── Center
    └── Column
        ├── Icon
        ├── Text
        └── ElevatedButton
```

---

## Task 2

Create a reusable `ProfileCard` widget using composition.

It should contain:

```txt
CircleAvatar
Name Text
Email Text
Edit Profile Button
```

---

## Task 3

Split this screen into smaller widgets:

```txt
HomeScreen
├── HeaderSection
├── CategorySection
├── ProductSection
└── BottomSection
```

---

## Task 4

Write the difference between:

```txt
Widget tree
Element tree
Render tree
```

in your own words.

---

# 23. Final Summary

Flutter uses widgets as the foundation of UI development.

The key idea is:

```txt
Build UI by composing small widgets.
```

Flutter internally manages three trees:

```txt
Widget tree  → describes the UI
Element tree → keeps live connection and location
Render tree  → handles layout, painting, and hit testing
```

The most important beginner understanding is:

```txt
Widget is not the final painted object.
Widget is only the description.
Element connects it.
RenderObject draws it.
```

Once this concept is clear, topics like `BuildContext`, `StatefulWidget`, `setState()`, keys, rebuilds, and performance become much easier to understand.

---

# Quick Check & Interview Questions

<details>
<summary>1. Why can Flutter recreate thousands of Widgets per second without lagging?</summary>

Widgets are tiny, immutable configuration objects (`Widget` tree). When UI changes, Flutter diffs the new Widgets against the existing long-lived `Element` tree and updates only changed `RenderObject` properties instead of tearing down native OS views.

</details>

<details>
<summary>2. What is BuildContext under the hood?</summary>

`BuildContext` IS the `Element` for that widget at its exact position in the Element Tree—which is why `Theme.of(context)` and `Navigator.of(context)` walk upward through ancestor elements.

</details>

[1]: https://docs.flutter.dev/ui/layout "Layouts in Flutter"
[2]: https://api.flutter.dev/flutter/widgets/Widget-class.html "Widget class - widgets library - Dart API"
[3]: https://docs.flutter.dev/ui "Building user interfaces with Flutter"
[4]: https://docs.flutter.dev/resources/inside-flutter "Inside Flutter"
[5]: https://docs.flutter.dev/learn/pathway/how-flutter-works "How Flutter works"
[6]: https://api.flutter.dev/flutter/widgets/Element-class.html "Element class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/widgets/RenderObjectElement-class.html "RenderObjectElement class - widgets library - Dart API"
[8]: https://docs.flutter.dev/resources/architectural-overview "Flutter architectural overview"

---

⬅️ [Previous: Module 03](../03-App_entry&MaterialApp/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 05](../05-StatelessWidget/Readme.md) ➡️
