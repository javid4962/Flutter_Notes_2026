# Advanced Flutter Scrolling and Slivers

## Topics Covered

```txt
SingleChildScrollView
CustomScrollView
SliverAppBar
SliverList
SliverGrid
Pinned headers
Floating headers
```

---

# 1. Introduction

Flutter has two main ways to create scrollable screens:

```txt
Normal scroll widgets
Sliver-based scroll widgets
```

Normal scroll widgets include:

```txt
SingleChildScrollView
ListView
GridView
PageView
```

Sliver-based scroll widgets include:

```txt
CustomScrollView
SliverAppBar
SliverList
SliverGrid
SliverToBoxAdapter
SliverPersistentHeader
```

A `CustomScrollView` lets you directly combine slivers to create advanced scrolling effects, such as an expanding app bar followed by a list and grid. Flutter’s API specifically gives `SliverAppBar`, `SliverList`, and `SliverGrid` as examples of slivers used inside a `CustomScrollView`. ([Flutter API Docs][1])

---

# 2. What is `SingleChildScrollView`?

## Simple Definition

`SingleChildScrollView` makes **one child widget** scrollable.

Simple meaning:

```txt
SingleChildScrollView = scrollable box for one child
```

Flutter describes `SingleChildScrollView` as a box where a single widget can be scrolled. It is useful when content normally fits on screen but must become scrollable on smaller screens, landscape mode, split-screen mode, or when the keyboard appears. ([Flutter API Docs][2])

---

## Basic Example

```dart
SingleChildScrollView(
  child: Column(
    children: const [
      Text('Item 1'),
      Text('Item 2'),
      Text('Item 3'),
      Text('Item 4'),
    ],
  ),
)
```

Here:

```txt
SingleChildScrollView = scrolling parent
Column = single child
Text widgets = children of Column
```

---

# 3. When to Use `SingleChildScrollView`

Use it when you have **small or medium content** that may overflow.

Good use cases:

```txt
Login form
Registration form
Profile details page
Settings form
About page
Terms and conditions page
Keyboard overflow fix
Small static content
```

Example:

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Login'),
  ),
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        const TextField(
          decoration: InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 16),
        const TextField(
          decoration: InputDecoration(labelText: 'Password'),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {},
          child: const Text('Login'),
        ),
      ],
    ),
  ),
)
```

---

# 4. When Not to Use `SingleChildScrollView`

Do not use it for very large dynamic lists.

Bad idea:

```dart
SingleChildScrollView(
  child: Column(
    children: List.generate(
      10000,
      (index) => ListTile(
        title: Text('Item $index'),
      ),
    ),
  ),
)
```

Why bad?

```txt
All items are created at once.
Performance becomes poor.
Memory usage increases.
Scrolling can become slow.
```

Flutter documentation warns that if content is usually bigger than the viewport, `SingleChildScrollView` can be expensive; for such cases, `ListView` is usually a better choice because it supports lazy building. ([Flutter API Docs][2])

Better:

```dart
ListView.builder(
  itemCount: 10000,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Item $index'),
    );
  },
)
```

---

# 5. `SingleChildScrollView` Common Pattern

## Pattern: Scrollable Form

```dart
SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Create Account',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 20),
      const TextField(
        decoration: InputDecoration(labelText: 'Name'),
      ),
      const SizedBox(height: 12),
      const TextField(
        decoration: InputDecoration(labelText: 'Email'),
      ),
      const SizedBox(height: 12),
      const TextField(
        decoration: InputDecoration(labelText: 'Password'),
      ),
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: () {},
        child: const Text('Register'),
      ),
    ],
  ),
)
```

This is common for login and registration screens.

---

# 6. What is a Sliver?

## Simple Definition

A sliver is a scrollable portion of a screen used inside `CustomScrollView`.

Simple meaning:

```txt
Sliver = special scrollable piece used inside CustomScrollView
```

Flutter’s docs explain that a sliver is backed by a `RenderSliver` and uses the `SliverConstraints` / `SliverGeometry` protocol, unlike normal box widgets such as `Container`, `Row`, and `SizedBox`, which use `BoxConstraints` and `Size`. ([Flutter API Docs][3])

---

## Normal Widget vs Sliver Widget

| Normal Box Widget | Sliver Widget                              |
| ----------------- | ------------------------------------------ |
| `Container`       | `SliverToBoxAdapter`                       |
| `ListView`        | `SliverList`                               |
| `GridView`        | `SliverGrid`                               |
| `AppBar`          | `SliverAppBar`                             |
| `Column`          | Multiple slivers inside `CustomScrollView` |

---

# 7. What is `CustomScrollView`?

## Simple Definition

`CustomScrollView` is a scrollable widget that lets you combine multiple slivers in one scroll view.

Simple meaning:

```txt
CustomScrollView = advanced scroll view for slivers
```

Flutter’s API describes `CustomScrollView` as a scroll view that creates custom scroll effects using slivers. It can contain lists, grids, and expanding headers in one coordinated scroll view. ([Flutter API Docs][1])

---

## Basic Syntax

```dart
CustomScrollView(
  slivers: [
    SliverAppBar(...),
    SliverList(...),
    SliverGrid(...),
  ],
)
```

Important:

```txt
CustomScrollView children are called slivers.
You cannot directly put normal widgets inside slivers list.
```

Wrong:

```dart
CustomScrollView(
  slivers: [
    Text('Hello'), // wrong
  ],
)
```

Correct:

```dart
CustomScrollView(
  slivers: [
    SliverToBoxAdapter(
      child: Text('Hello'),
    ),
  ],
)
```

---

# 8. Why Use `CustomScrollView`?

Use `CustomScrollView` when you want one smooth scrolling screen with different scroll sections.

Examples:

```txt
Collapsing app bar + list
Profile header + posts list
Product banner + grid
Dashboard header + categories + products
Sticky headers + list sections
List + grid in the same scroll view
```

Example structure:

```txt
CustomScrollView
├── SliverAppBar
├── SliverToBoxAdapter
├── SliverList
├── SliverGrid
└── SliverToBoxAdapter
```

---

# 9. `SliverAppBar`

## What is `SliverAppBar`?

`SliverAppBar` is an app bar that works inside a `CustomScrollView`.

Simple meaning:

```txt
SliverAppBar = scroll-aware AppBar
```

Flutter’s API says `SliverAppBar` is typically used as the first child of a `CustomScrollView`, allowing the app bar to change height according to scroll offset or float above scroll content. ([Flutter API Docs][4])

---

## Basic Example

```dart
CustomScrollView(
  slivers: [
    SliverAppBar(
      title: const Text('Products'),
      expandedHeight: 200,
      flexibleSpace: const FlexibleSpaceBar(
        background: FlutterLogo(),
      ),
    ),
    SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return ListTile(
            title: Text('Product $index'),
          );
        },
        childCount: 20,
      ),
    ),
  ],
)
```

---

## Important Properties of `SliverAppBar`

| Property          | Meaning                                       |
| ----------------- | --------------------------------------------- |
| `title`           | App bar title                                 |
| `expandedHeight`  | Height when fully expanded                    |
| `collapsedHeight` | Height when collapsed                         |
| `floating`        | App bar appears as soon as user scrolls up    |
| `pinned`          | App bar remains visible at top when collapsed |
| `snap`            | Floating app bar snaps fully visible/hidden   |
| `stretch`         | Stretches header on overscroll (`BouncingScrollPhysics`) |
| `flexibleSpace`   | Expandable area behind app bar                |
| `bottom`          | TabBar or extra bottom widget                 |
| `actions`         | Right-side icons                              |

### Example: Stretchable `SliverAppBar` with `actions` and `StretchMode`

```dart
CustomScrollView(
  physics: const BouncingScrollPhysics(),
  slivers: [
    SliverAppBar(
      expandedHeight: 220,
      collapsedHeight: 64,
      pinned: true,
      stretch: true,
      actions: [
        IconButton(icon: const Icon(Icons.share), onPressed: () {}),
      ],
      flexibleSpace: const FlexibleSpaceBar(
        title: Text('Profile'),
        stretchModes: [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
          StretchMode.fadeTitle,
        ],
        background: FlutterLogo(size: 120),
      ),
    ),
  ],
)
```

---

# 10. `SliverAppBar` with Expanded Header

```dart
SliverAppBar(
  expandedHeight: 220,
  pinned: true,
  flexibleSpace: FlexibleSpaceBar(
    title: const Text('Food Menu'),
    background: Image.network(
      'https://images.unsplash.com/photo-1504674900247-0877df9cc836',
      fit: BoxFit.cover,
    ),
  ),
)
```

Meaning:

```txt
At top: app bar is expanded.
When scrolling: app bar collapses.
Because pinned is true: collapsed bar remains visible.
```

---

# 11. `pinned`

## What is `pinned`?

`pinned: true` keeps the app bar visible at the top after it collapses.

Simple meaning:

```txt
pinned = stay at top
```

Example:

```dart
SliverAppBar(
  title: const Text('Pinned Header'),
  pinned: true,
  expandedHeight: 200,
  flexibleSpace: const FlexibleSpaceBar(
    background: FlutterLogo(),
  ),
)
```

Behavior:

```txt
Scroll down
↓
Expanded part collapses
↓
Toolbar remains fixed at top
```

Use `pinned` when the title, tabs, or navigation should stay visible.

---

# 12. `floating`

## What is `floating`?

`floating: true` makes the app bar appear immediately when the user scrolls back upward.

Simple meaning:

```txt
floating = quickly reappear while scrolling up
```

Example:

```dart
SliverAppBar(
  title: const Text('Floating Header'),
  floating: true,
)
```

Behavior:

```txt
Scroll down
↓
App bar disappears
↓
Slightly scroll up
↓
App bar appears immediately
```

Use `floating` when you want quick access to the app bar while scrolling.

---

# 13. `snap`

## What is `snap`?

`snap: true` makes a floating app bar snap fully open or closed.

Important rule:

```txt
snap: true requires floating: true
```

Example:

```dart
SliverAppBar(
  title: const Text('Snap Header'),
  floating: true,
  snap: true,
)
```

Behavior:

```txt
User scrolls slightly upward
↓
App bar quickly snaps into full visibility
```

---

# 14. Pinned vs Floating

| Feature                | `pinned`                | `floating`                   |
| ---------------------- | ----------------------- | ---------------------------- |
| Meaning                | Stays at top            | Reappears while scrolling up |
| Visible after collapse | Yes                     | Not always                   |
| Best for               | Important title/tabs    | Quick access toolbar         |
| Common use             | Product/category screen | News/feed screen             |

---

# 15. `SliverList`

## What is `SliverList`?

`SliverList` displays children in a linear scrollable list inside a `CustomScrollView`.

Simple meaning:

```txt
SliverList = ListView section inside CustomScrollView
```

Flutter’s `CustomScrollView` documentation says a list inside a custom sliver scroll view can be created using `SliverList`. ([Flutter API Docs][1])

---

## Basic `SliverList` Example

```dart
SliverList(
  delegate: SliverChildBuilderDelegate(
    (context, index) {
      return ListTile(
        leading: const Icon(Icons.person),
        title: Text('User $index'),
      );
    },
    childCount: 30,
  ),
)
```

---

## `SliverChildBuilderDelegate`

This works like `ListView.builder`.

```dart
SliverChildBuilderDelegate(
  (context, index) {
    return Widget;
  },
  childCount: itemCount,
)
```

Use it for dynamic or large data.

---

## Static `SliverList`

```dart
SliverList(
  delegate: SliverChildListDelegate(
    const [
      ListTile(title: Text('Profile')),
      ListTile(title: Text('Settings')),
      ListTile(title: Text('Logout')),
    ],
  ),
)
```

Use this when the list is small and fixed.

---

# 15.5 `SliverFixedExtentList` & `SliverPadding` & `SliverFillRemaining`

### `SliverFixedExtentList`

Much faster than `SliverList` when every item has the exact same height (`itemExtent`):

```dart
SliverFixedExtentList(
  itemExtent: 64,
  delegate: SliverChildBuilderDelegate(
    (context, index) => ListTile(title: Text('Fixed Row $index')),
    childCount: 100,
  ),
)
```

### `SliverPadding`

Adds padding around any sliver (you cannot wrap a sliver in normal `Padding`):

```dart
SliverPadding(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  sliver: SliverList(
    delegate: SliverChildBuilderDelegate(
      (context, index) => Card(child: ListTile(title: Text('Item $index'))),
      childCount: 10,
    ),
  ),
)
```

### `SliverFillRemaining`

Fills whatever vertical viewport space remains below earlier slivers (ideal for empty states or bottom-pinned footers inside `CustomScrollView`):

```dart
SliverFillRemaining(
  hasScrollBody: false,
  child: Center(
    child: Text('No more results'),
  ),
)
```

---

# 16. `SliverGrid`

## What is `SliverGrid`?

`SliverGrid` displays items in a grid inside a `CustomScrollView`.

Simple meaning:

```txt
SliverGrid = GridView section inside CustomScrollView
```

Flutter’s `GridView` API describes `GridView` as a scrollable grid, and `CustomScrollView` can be used when you need to combine that grid behavior with other slivers. ([Flutter API Docs][1])

---

## Basic `SliverGrid` Example

```dart
SliverGrid(
  delegate: SliverChildBuilderDelegate(
    (context, index) {
      return Card(
        child: Center(
          child: Text('Item $index'),
        ),
      );
    },
    childCount: 20,
  ),
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    childAspectRatio: 1,
  ),
)
```

---

## Important `SliverGrid` Properties

| Property           | Meaning                         |
| ------------------ | ------------------------------- |
| `delegate`         | Builds grid items               |
| `gridDelegate`     | Controls grid layout            |
| `crossAxisCount`   | Number of columns               |
| `crossAxisSpacing` | Space between columns           |
| `mainAxisSpacing`  | Space between rows              |
| `childAspectRatio` | Width-height ratio of each item |

---

# 17. `SliverToBoxAdapter`

## What is `SliverToBoxAdapter`?

`SliverToBoxAdapter` allows you to place a normal widget inside a `CustomScrollView`.

Simple meaning:

```txt
SliverToBoxAdapter = bridge between normal widget and sliver world
```

Example:

```dart
CustomScrollView(
  slivers: [
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Categories',
          style: TextStyle(fontSize: 24),
        ),
      ),
    ),
    SliverGrid(...),
  ],
)
```

Use it for:

```txt
Section titles
Banners
Profile headers
Buttons
Normal cards
Static widgets
```

---

# 18. Complete Example: SliverAppBar + SliverList

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const SliverDemoApp());
}

class SliverDemoApp extends StatelessWidget {
  const SliverDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductSliverScreen(),
    );
  }
}

class ProductSliverScreen extends StatelessWidget {
  const ProductSliverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = List.generate(
      30,
      (index) => 'Product ${index + 1}',
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Products'),
            pinned: true,
            expandedHeight: 220,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: Colors.deepOrange,
                child: const Center(
                  child: Icon(
                    Icons.shopping_bag,
                    size: 90,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ListTile(
                  leading: const Icon(Icons.shopping_cart),
                  title: Text(products[index]),
                  subtitle: const Text('Tap to view details'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                );
              },
              childCount: products.length,
            ),
          ),
        ],
      ),
    );
  }
}
```

---

# 19. Code Explanation

## `CustomScrollView`

```dart
CustomScrollView(
  slivers: [...]
)
```

This creates one scrollable area containing multiple sliver sections.

---

## `SliverAppBar`

```dart
SliverAppBar(
  pinned: true,
  expandedHeight: 220,
)
```

This creates an app bar that expands and collapses while scrolling.

---

## `SliverList`

```dart
SliverList(
  delegate: SliverChildBuilderDelegate(...)
)
```

This creates a lazy list section.

---

# 20. Complete Example: SliverAppBar + SliverGrid + SliverList

```dart
import 'package:flutter/material.dart';

class DashboardSliverScreen extends StatelessWidget {
  const DashboardSliverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Food',
      'Medicines',
      'Doctors',
      'Labs',
      'Orders',
      'Offers',
    ];

    final notifications = List.generate(
      15,
      (index) => 'Notification ${index + 1}',
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Dashboard'),
            pinned: true,
            floating: false,
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: Colors.blue,
                child: const Center(
                  child: Text(
                    'Welcome User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Categories',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return Card(
                  child: Center(
                    child: Text(categories[index]),
                  ),
                );
              },
              childCount: categories.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
          ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(notifications[index]),
                );
              },
              childCount: notifications.length,
            ),
          ),
        ],
      ),
    );
  }
}
```

---

# 21. Pinned Headers

## What is a Pinned Header?

A pinned header stays fixed at the top while content scrolls behind or below it.

Simple meaning:

```txt
Pinned header = sticky header
```

For `SliverAppBar`, use:

```dart
pinned: true
```

Example:

```dart
SliverAppBar(
  title: const Text('Pinned AppBar'),
  pinned: true,
)
```

Flutter also provides `PinnedHeaderSliver`, which keeps its child at the top of a `CustomScrollView` and is useful for a simpler pinned header without writing a `SliverPersistentHeaderDelegate`. ([Flutter API Docs][5])

---

# 22. Floating Headers

## What is a Floating Header?

A floating header appears when the user scrolls upward.

Simple meaning:

```txt
Floating header = comes back quickly when scrolling up
```

For `SliverAppBar`, use:

```dart
floating: true
```

Example:

```dart
SliverAppBar(
  title: const Text('Floating AppBar'),
  floating: true,
)
```

With snap:

```dart
SliverAppBar(
  title: const Text('Floating Snap AppBar'),
  floating: true,
  snap: true,
)
```

Use floating headers for feed-like apps where users often need quick toolbar access while scrolling.

---

# 23. Section Headers with `SliverPersistentHeader`

Sometimes you need sticky section headers like:

```txt
Fruits
Apple
Banana

Vegetables
Tomato
Potato
```

For this, use `SliverPersistentHeader`.

Example:

```dart
SliverPersistentHeader(
  pinned: true,
  delegate: SectionHeaderDelegate(
    title: 'Categories',
  ),
)
```

Delegate:

```dart
class SectionHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;

  SectionHeaderDelegate({
    required this.title,
  });

  @override
  double get minExtent => 60;

  @override
  double get maxExtent => 60;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SectionHeaderDelegate oldDelegate) {
    return oldDelegate.title != title;
  }
}
```

Use in `CustomScrollView`:

```dart
CustomScrollView(
  slivers: [
    SliverAppBar(
      title: const Text('Sticky Header Demo'),
      pinned: true,
    ),

    SliverPersistentHeader(
      pinned: true,
      delegate: SectionHeaderDelegate(title: 'Fruits'),
    ),

    SliverList(
      delegate: SliverChildListDelegate(
        const [
          ListTile(title: Text('Apple')),
          ListTile(title: Text('Banana')),
          ListTile(title: Text('Mango')),
        ],
      ),
    ),

    SliverPersistentHeader(
      pinned: true,
      delegate: SectionHeaderDelegate(title: 'Vegetables'),
    ),

    SliverList(
      delegate: SliverChildListDelegate(
        const [
          ListTile(title: Text('Tomato')),
          ListTile(title: Text('Potato')),
          ListTile(title: Text('Carrot')),
        ],
      ),
    ),
  ],
)
```

---

# 24. `SingleChildScrollView` vs `CustomScrollView`

| Feature                       | `SingleChildScrollView`    | `CustomScrollView`         |
| ----------------------------- | -------------------------- | -------------------------- |
| Child type                    | One normal widget          | Multiple slivers           |
| Best for                      | Simple forms/pages         | Advanced scrolling screens |
| Performance with huge list    | Poor if using large Column | Good with `SliverList`     |
| Supports expanding app bar    | No direct support          | Yes                        |
| Supports list + grid together | Not efficiently            | Yes                        |
| Beginner use                  | Easy                       | More advanced              |

---

# 25. `ListView` vs `SliverList`

| `ListView`                      | `SliverList`                           |
| ------------------------------- | -------------------------------------- |
| Complete scrollable list widget | List section inside `CustomScrollView` |
| Easy to use directly            | Used with slivers                      |
| Best for only list screen       | Best for mixed sliver screens          |
| Has `ListView.builder`          | Uses `SliverChildBuilderDelegate`      |

---

# 26. `GridView` vs `SliverGrid`

| `GridView`                         | `SliverGrid`                           |
| ---------------------------------- | -------------------------------------- |
| Complete scrollable grid widget    | Grid section inside `CustomScrollView` |
| Easy for only grid screen          | Used with app bar/list/headers         |
| Best for gallery/product grid only | Best for advanced mixed scrolling UI   |

---

# 27. Common Beginner Mistakes

## Mistake 1: Putting Normal Widgets Directly in `slivers`

Wrong:

```dart
CustomScrollView(
  slivers: [
    Text('Hello'),
  ],
)
```

Correct:

```dart
CustomScrollView(
  slivers: [
    SliverToBoxAdapter(
      child: Text('Hello'),
    ),
  ],
)
```

---

## Mistake 2: Using `SingleChildScrollView` with Huge Lists

Wrong:

```dart
SingleChildScrollView(
  child: Column(
    children: List.generate(
      5000,
      (index) => ListTile(title: Text('Item $index')),
    ),
  ),
)
```

Correct:

```dart
CustomScrollView(
  slivers: [
    SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return ListTile(title: Text('Item $index'));
        },
        childCount: 5000,
      ),
    ),
  ],
)
```

---

## Mistake 3: Forgetting `floating: true` with `snap: true`

Wrong:

```dart
SliverAppBar(
  snap: true,
)
```

Correct:

```dart
SliverAppBar(
  floating: true,
  snap: true,
)
```

---

## Mistake 4: Using `SliverAppBar` in `Scaffold.appBar`

Wrong:

```dart
Scaffold(
  appBar: SliverAppBar(),
)
```

Correct:

```dart
Scaffold(
  body: CustomScrollView(
    slivers: [
      SliverAppBar(),
    ],
  ),
)
```

Use normal `AppBar` in `Scaffold.appBar`.

Use `SliverAppBar` inside `CustomScrollView`.

---

# 28. Best Practices

```txt
Use SingleChildScrollView for simple small pages and forms.
Use ListView.builder for normal large lists.
Use GridView.builder for normal large grids.
Use CustomScrollView when combining app bar, list, grid, and headers.
Use SliverAppBar for collapsing/expanding/floating app bars.
Use SliverList for list sections inside CustomScrollView.
Use SliverGrid for grid sections inside CustomScrollView.
Use SliverToBoxAdapter to insert normal widgets.
Use pinned headers for sticky navigation or section titles.
Use floating headers when the toolbar should quickly reappear.
```

---

# 29. Practice Task 1: Scrollable Form

Create a registration page using:

```txt
SingleChildScrollView
Column
TextField
ElevatedButton
```

Fields:

```txt
Name
Email
Phone
Password
Confirm Password
Address
```

---

# 30. Practice Task 2: Collapsing Product Page

Create a product page using:

```txt
CustomScrollView
SliverAppBar
SliverList
```

Requirements:

```txt
Expanded product banner
Pinned app bar
List of product details
```

---

# 31. Practice Task 3: Dashboard with Grid and List

Create a dashboard using:

```txt
CustomScrollView
SliverAppBar
SliverToBoxAdapter
SliverGrid
SliverList
```

Sections:

```txt
Header
Categories grid
Recent orders list
```

---

# 32. Practice Task 4: Floating Header

Create a news feed screen using:

```txt
SliverAppBar
floating: true
snap: true
SliverList
```

Observe how the app bar appears when scrolling upward.

---

# 33. Practice Task 5: Sticky Section Headers

Create a grouped list using:

```txt
SliverPersistentHeader
pinned: true
SliverList
```

Sections:

```txt
Fruits
Vegetables
Drinks
```

Each section should remain sticky while its items scroll.

---

# 34. Quick Revision

```txt
SingleChildScrollView
Scrolls one child. Best for small pages/forms.

CustomScrollView
Advanced scroll view that combines slivers.

SliverAppBar
Scrollable app bar that can expand, collapse, pin, float, and snap.

SliverList
List section inside CustomScrollView.

SliverGrid
Grid section inside CustomScrollView.

SliverToBoxAdapter
Allows normal widgets inside CustomScrollView.

Pinned header
Header stays fixed at the top.

Floating header
Header quickly appears when scrolling upward.
```

---

# 35. Final Summary

Use this decision guide:

```txt
Simple form or static content?
Use SingleChildScrollView.

Only a large list?
Use ListView.builder.

Only a large grid?
Use GridView.builder.

Need app bar + list + grid + sticky sections?
Use CustomScrollView with slivers.

Need collapsing header?
Use SliverAppBar.

Need sticky section title?
Use SliverPersistentHeader or PinnedHeaderSliver.

Need normal widget inside sliver list?
Use SliverToBoxAdapter.
```

The most important sliver pattern is:

```dart
CustomScrollView(
  slivers: [
    SliverAppBar(...),
    SliverToBoxAdapter(child: ...),
    SliverList(...),
    SliverGrid(...),
  ],
)
```

This pattern is used in professional Flutter apps for dashboards, product pages, profile pages, social feeds, e-commerce screens, and advanced scrollable layouts.

[1]: https://api.flutter.dev/flutter/widgets/CustomScrollView-class.html "CustomScrollView class - widgets library - Dart API"
[2]: https://api.flutter.dev/flutter/widgets/SingleChildScrollView-class.html "SingleChildScrollView class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/widgets/CustomScrollView/slivers.html "slivers property - CustomScrollView class - widgets library"
[4]: https://api.flutter.dev/flutter/material/SliverAppBar-class.html "SliverAppBar class - material library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/PinnedHeaderSliver-class.html "PinnedHeaderSliver class - widgets library - Dart API"

---

⬅️ [Previous: Module 12](../12-Lists&Grids/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 14](../14-AppBars&Navigation/Readme.md) ➡️
