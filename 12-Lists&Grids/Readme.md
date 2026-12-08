# Flutter Scrollable Lists and Grids

## Topics Covered

```txt
ListView
ListView.builder
ListView.separated
GridView
ListTile
scroll physics
shrinkWrap
itemExtent
```

---

# 1. Introduction

In Flutter, lists and grids are used when we need to display multiple items.

Examples:

```txt
Product list
Food menu
Chat messages
Contacts list
Doctor list
Settings options
Image gallery
Dashboard cards
```

Flutter provides scrollable widgets such as `ListView` and `GridView`. `ListView` displays widgets linearly in the scroll direction, while `GridView` displays widgets in a two-dimensional grid layout. Flutter API documentation describes `ListView` as the most commonly used scrolling widget. ([Flutter API Docs][1])

---

# 2. `ListView`

## What is `ListView`?

`ListView` is a scrollable list of widgets arranged one after another.

Simple meaning:

```txt
ListView = scrollable Column
```

Example:

```dart
ListView(
  children: const [
    Text('Item 1'),
    Text('Item 2'),
    Text('Item 3'),
  ],
)
```

Output idea:

```txt
Item 1
Item 2
Item 3
```

The difference between `Column` and `ListView` is:

| `Column`                         | `ListView`                        |
| -------------------------------- | --------------------------------- |
| Not scrollable by default        | Scrollable                        |
| Good for small fixed UI          | Good for long content             |
| Can overflow if content is large | Handles scrolling                 |
| Builds all children directly     | Builder versions can build lazily |

---

# 3. Basic `ListView` Example

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Simple ListView'),
  ),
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
      ListTile(
        leading: Icon(Icons.person),
        title: Text('Priya'),
        subtitle: Text('UI Designer'),
      ),
    ],
  ),
)
```

Use normal `ListView` when you have a small fixed number of children.

---

# 4. `ListView.builder`

## What is `ListView.builder`?

`ListView.builder` creates list items only when they are needed.

Simple meaning:

```txt
ListView.builder = efficient list for many/dynamic items
```

Flutter’s API says `ListView.builder` is appropriate for large or infinite lists because the builder is called only for visible children. It also says providing `itemCount` helps the list estimate its maximum scroll extent. ([Flutter API Docs][2])

---

## Syntax

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return Widget;
  },
)
```

| Property      | Meaning                        |
| ------------- | ------------------------------ |
| `itemCount`   | Total number of list items     |
| `itemBuilder` | Function that builds each item |
| `index`       | Current item position          |
| `context`     | BuildContext of current item   |

---

## Example: Food List

```dart
class FoodListScreen extends StatelessWidget {
  const FoodListScreen({super.key});

  final List<String> foods = const [
    'Biryani',
    'Pizza',
    'Burger',
    'Dosa',
    'Idli',
    'Fried Rice',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food List')),
      body: ListView.builder(
        itemCount: foods.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.fastfood),
            title: Text(foods[index]),
            trailing: const Icon(Icons.arrow_forward_ios),
          );
        },
      ),
    );
  }
}
```

---

## When to Use `ListView.builder`

Use it when:

```txt
Items come from a list
Items come from API
Items come from Firebase
List is large
List length is dynamic
You want better performance
```

Examples:

```txt
100 products
1000 users
Chat messages
Medicine list
Order history
Doctor list
```

---

# 5. `ListView.separated`

## What is `ListView.separated`?

`ListView.separated` creates list items with separators between them.

Simple meaning:

```txt
ListView.separated = ListView.builder + divider/separator
```

Flutter’s API says separators appear only between list items: separator 0 appears after item 0, and the last separator appears before the last item. The `separatorBuilder` runs from index 0 to `itemCount - 1`. ([Flutter API Docs][3])

---

## Syntax

```dart
ListView.separated(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return Widget;
  },
  separatorBuilder: (context, index) {
    return Divider();
  },
)
```

---

## Example

```dart
class ContactListScreen extends StatelessWidget {
  const ContactListScreen({super.key});

  final List<String> contacts = const [
    'Javid',
    'Rahul',
    'Priya',
    'Arun',
    'Kiran',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: ListView.separated(
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(
              child: Text(contacts[index][0]),
            ),
            title: Text(contacts[index]),
            subtitle: const Text('Tap to view profile'),
          );
        },
        separatorBuilder: (context, index) {
          return const Divider(
            height: 1,
            thickness: 1,
          );
        },
      ),
    );
  }
}
```

---

## When to Use `ListView.separated`

Use it when every item needs a separator.

Examples:

```txt
Contacts list
Settings list
Chat users list
Transaction history
Profile details
Notification list
```

---

# 6. `ListView` vs `ListView.builder` vs `ListView.separated`

| Widget               | Best Use                         |
| -------------------- | -------------------------------- |
| `ListView`           | Small fixed list                 |
| `ListView.builder`   | Large/dynamic list               |
| `ListView.separated` | Large/dynamic list with dividers |
| `Column`             | Small non-scrollable vertical UI |

---

# 7. `ListTile`

## What is `ListTile`?

`ListTile` is a ready-made row layout commonly used inside lists. It can contain leading icon/image, title, subtitle, trailing widget, and tap action. Flutter API describes `ListTile` as a row with one to three lines of text, optionally flanked by icons or widgets using `leading` and `trailing`. ([Flutter API Docs][4])

---

## Basic Syntax

```dart
ListTile(
  leading: Icon(Icons.person),
  title: Text('Javid'),
  subtitle: Text('Flutter Developer'),
  trailing: Icon(Icons.arrow_forward_ios),
  onTap: () {
    debugPrint('Tile clicked');
  },
)
```

---

## Important Properties

| Property      | Use                           |
| ------------- | ----------------------------- |
| `leading`     | Left-side widget              |
| `title`       | Main text                     |
| `subtitle`    | Secondary text                |
| `trailing`    | Right-side widget             |
| `onTap`       | Click action                  |
| `selected`    | Shows selected state          |
| `enabled`     | Enable/disable tile           |
| `isThreeLine` | Allows three-line tile layout |

---

## Example: Settings List

```dart
ListView(
  children: const [
    ListTile(
      leading: Icon(Icons.person),
      title: Text('Profile'),
      trailing: Icon(Icons.arrow_forward_ios),
    ),
    ListTile(
      leading: Icon(Icons.notifications),
      title: Text('Notifications'),
      trailing: Icon(Icons.arrow_forward_ios),
    ),
    ListTile(
      leading: Icon(Icons.logout),
      title: Text('Logout'),
      trailing: Icon(Icons.arrow_forward_ios),
    ),
  ],
)
```

---

# 8. `GridView`

## What is `GridView`?

`GridView` is used to display items in rows and columns.

Simple meaning:

```txt
GridView = scrollable grid layout
```

Examples:

```txt
Product grid
Photo gallery
Dashboard cards
Category grid
Food menu grid
Doctor category grid
```

Flutter’s API describes `GridView` as a scrollable grid list. Grid layouts are commonly controlled using delegates such as `SliverGridDelegateWithFixedCrossAxisCount`. ([Flutter API Docs][5])

---

## 8.1 `GridView.count`

Use `GridView.count` when you know how many columns you want.

```dart
GridView.count(
  crossAxisCount: 2,
  crossAxisSpacing: 10,
  mainAxisSpacing: 10,
  padding: const EdgeInsets.all(12),
  children: List.generate(8, (index) {
    return Card(
      child: Center(
        child: Text('Item ${index + 1}'),
      ),
    );
  }),
)
```

| Property           | Meaning                            |
| ------------------ | ---------------------------------- |
| `crossAxisCount`   | Number of columns in vertical grid |
| `crossAxisSpacing` | Horizontal spacing                 |
| `mainAxisSpacing`  | Vertical spacing                   |
| `padding`          | Outer spacing                      |

---

## 8.2 `GridView.builder`

Use `GridView.builder` for dynamic or large grid data.

```dart
class ProductGridScreen extends StatelessWidget {
  const ProductGridScreen({super.key});

  final List<String> products = const [
    'Biryani',
    'Pizza',
    'Burger',
    'Dosa',
    'Idli',
    'Fried Rice',
    'Noodles',
    'Juice',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Grid')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 3 / 2,
        ),
        itemBuilder: (context, index) {
          return Card(
            child: Center(
              child: Text(
                products[index],
                style: const TextStyle(fontSize: 20),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

`SliverGridDelegateWithFixedCrossAxisCount` creates a grid with a fixed number of tiles in the cross axis. For a vertical grid, that means a fixed number of columns. ([Flutter API Docs][6])

---

## 8.3 `GridView.extent` & `SliverGridDelegateWithMaxCrossAxisExtent` (Responsive Grid)

Instead of hardcoding columns, specify `maxCrossAxisExtent` (maximum width per tile) so phones show 2 columns while tablets automatically show 4+:

```dart
GridView.extent(
  maxCrossAxisExtent: 180,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  padding: const EdgeInsets.all(12),
  children: List.generate(
    10,
    (i) => Card(child: Center(child: Text('Tile ${i + 1}'))),
  ),
)
```

Or with `GridView.builder`:

```dart
GridView.builder(
  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 200,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    childAspectRatio: 1,
  ),
  itemCount: 20,
  itemBuilder: (context, index) => Card(child: Center(child: Text('Product $index'))),
)
```

---

# 9. Grid Important Properties

## `crossAxisCount`

```dart
crossAxisCount: 2
```

Means:

```txt
Show 2 columns in vertical GridView.
```

---

## `crossAxisSpacing`

```dart
crossAxisSpacing: 12
```

Means horizontal space between columns.

---

## `mainAxisSpacing`

```dart
mainAxisSpacing: 12
```

Means vertical space between rows.

---

## `childAspectRatio`

```dart
childAspectRatio: 3 / 2
```

Means:

```txt
Width : Height = 3 : 2
```

Use it to control grid item shape.

---

# 10. `ListView` vs `GridView`

| Feature        | `ListView`                   | `GridView`                   |
| -------------- | ---------------------------- | ---------------------------- |
| Layout         | One-dimensional              | Two-dimensional              |
| Display style  | Rows                         | Rows and columns             |
| Best for       | Contacts, messages, settings | Products, photos, categories |
| Common builder | `ListView.builder`           | `GridView.builder`           |
| Item shape     | Usually full-width row       | Usually card/tile            |

---

# 11. Scroll Physics

## What is Scroll Physics?

Scroll physics controls how scrolling behaves.

Simple meaning:

```txt
scroll physics = scrolling behavior/rules
```

Flutter’s API says `ScrollPhysics` determines how a `Scrollable` behaves, such as what happens when the user reaches the maximum scroll extent or stops scrolling. ([Flutter API Docs][7])

---

## Common Scroll Physics

| Physics                           | Meaning                               |
| --------------------------------- | ------------------------------------- |
| `BouncingScrollPhysics()`         | iOS-style bounce at edges             |
| `ClampingScrollPhysics()`         | Android-style clamp at edges          |
| `NeverScrollableScrollPhysics()`  | Disable user scrolling                |
| `AlwaysScrollableScrollPhysics()` | Allow scroll even if content is small |

---

## Example: Bouncing Scroll

```dart
ListView.builder(
  physics: const BouncingScrollPhysics(),
  itemCount: 20,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Item $index'),
    );
  },
)
```

`BouncingScrollPhysics` gives bounce-back behavior at the edge of scrollable content. ([Flutter API Docs][8])

---

## Example: Clamping Scroll

```dart
ListView.builder(
  physics: const ClampingScrollPhysics(),
  itemCount: 20,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Item $index'),
    );
  },
)
```

`ClampingScrollPhysics` prevents the scroll offset from exceeding the bounds of the content. ([Flutter API Docs][9])

---

## Example: Disable Inner List Scrolling

```dart
ListView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemCount: 5,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Inner Item $index'),
    );
  },
)
```

`NeverScrollableScrollPhysics` does not allow the user to scroll that scrollable widget. ([Flutter API Docs][10])

---

## Example: Always Scrollable (`AlwaysScrollableScrollPhysics`)

Useful when wrapping a short list in `RefreshIndicator` (pull-to-refresh) so the user can still pull down even when items don't fill the screen:

```dart
RefreshIndicator(
  onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
  child: ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: const [
      ListTile(title: Text('Only 1 item — still pull-to-refreshable!')),
    ],
  ),
)
```

---

# 11.5 `ScrollController` (Programmatic Scroll & Infinite Pagination)

`ScrollController` lets you jump/animate to a position and detect when the user scrolls near the bottom to load the next page:

```dart
class PaginatedListExample extends StatefulWidget {
  const PaginatedListExample({super.key});

  @override
  State<PaginatedListExample> createState() => _PaginatedListExampleState();
}

class _PaginatedListExampleState extends State<PaginatedListExample> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 200) {
        debugPrint('Near bottom — load more items!');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void scrollToTop() {
    _controller.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        controller: _controller,
        itemCount: 50,
        itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: scrollToTop,
        child: const Icon(Icons.arrow_upward),
      ),
    );
  }
}
```

---

# 12. `shrinkWrap`

## What is `shrinkWrap`?

`shrinkWrap` tells a scrollable widget to take only the size needed by its children instead of taking all available space.

Simple meaning:

```txt
shrinkWrap: true = list height depends on its children
```

Default:

```dart
shrinkWrap: false
```

---

## Normal ListView Behavior

A normal vertical `ListView` tries to take maximum available height.

Example:

```dart
Scaffold(
  body: ListView.builder(
    itemCount: 20,
    itemBuilder: (context, index) {
      return ListTile(title: Text('Item $index'));
    },
  ),
)
```

This is correct because `Scaffold.body` gives it available height.

---

## Problem: ListView Inside Column

Wrong:

```dart
Column(
  children: [
    const Text('Students'),
    ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return ListTile(title: Text('Student $index'));
      },
    ),
  ],
)
```

This often causes an error because `ListView` wants infinite height inside a `Column`.

---

## Fix 1: Use `Expanded`

Best when the list should take remaining screen height:

```dart
Column(
  children: [
    const Text('Students'),
    Expanded(
      child: ListView.builder(
        itemCount: 20,
        itemBuilder: (context, index) {
          return ListTile(title: Text('Student $index'));
        },
      ),
    ),
  ],
)
```

---

## Fix 2: Use `shrinkWrap: true`

Best when the list is small and should take only required height:

```dart
Column(
  children: [
    const Text('Students'),
    ListView.builder(
      shrinkWrap: true,
      itemCount: 5,
      itemBuilder: (context, index) {
        return ListTile(title: Text('Student $index'));
      },
    ),
  ],
)
```

---

## Important Performance Note

Use `shrinkWrap: true` carefully.

Why?

```txt
The list needs to calculate its total size from children.
This can be more expensive for large lists.
```

Best rule:

```txt
Large full-screen list → use Expanded
Small nested list → use shrinkWrap
```

---

# 13. `itemExtent`

## What is `itemExtent`?

`itemExtent` tells `ListView` that every item has the same fixed size in the scroll direction.

Simple meaning:

```txt
itemExtent = fixed height for each vertical list item
```

Flutter’s `ListView` API says when `itemExtent` is non-null, it forces children to have that extent in the scroll direction. ([Flutter API Docs][1])

---

## Example

```dart
ListView.builder(
  itemExtent: 72,
  itemCount: 50,
  itemBuilder: (context, index) {
    return ListTile(
      leading: const Icon(Icons.person),
      title: Text('User $index'),
    );
  },
)
```

Meaning:

```txt
Each item height is 72 pixels.
```

---

## Why Use `itemExtent`?

Use it for performance when all list items have the same height.

Benefits:

```txt
Flutter can calculate scroll position faster
List becomes more efficient
Useful for very large lists
```

---

## When Not to Use `itemExtent`

Do not use `itemExtent` when list items have different heights.

Bad:

```dart
ListView.builder(
  itemExtent: 60,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Title'),
      subtitle: Text('Some items have long subtitles that need more height'),
    );
  },
)
```

Problem:

```txt
Content may get clipped or layout may look wrong.
```

---

# 14. `itemExtent` vs `shrinkWrap`

| Concept                           | Purpose                           |
| --------------------------------- | --------------------------------- |
| `itemExtent`                      | Fixed size for each list item     |
| `shrinkWrap`                      | List takes size based on children |
| `itemExtent` improves performance | `shrinkWrap` may cost performance |
| Use for equal-height rows         | Use for small nested lists        |

---

# 15. Complete Example: ListView.builder with `itemExtent`

```dart
class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: ListView.builder(
        itemExtent: 72,
        itemCount: 100,
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(
              child: Text('${index + 1}'),
            ),
            title: Text('User ${index + 1}'),
            subtitle: const Text('Flutter Student'),
          );
        },
      ),
    );
  }
}
```

---

# 16. Complete Example: Nested List with `shrinkWrap`

```dart
class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key});

  final List<String> topics = const [
    'ListView',
    'GridView',
    'ListTile',
    'Scroll Physics',
    'shrinkWrap',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course Topics')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Flutter Layout Module',
                style: TextStyle(fontSize: 24),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.check_circle),
                  title: Text(topics[index]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

Important combination:

```dart
shrinkWrap: true,
physics: NeverScrollableScrollPhysics(),
```

This is commonly used when a `ListView` is inside another scrollable parent.

---

# 17. Complete Example: GridView.builder

```dart
class CategoryGridScreen extends StatelessWidget {
  const CategoryGridScreen({super.key});

  final List<String> categories = const [
    'Food',
    'Medicines',
    'Doctors',
    'Labs',
    'Offers',
    'Orders',
    'Profile',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: categories.length,
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
        ),
        itemBuilder: (context, index) {
          return Card(
            elevation: 3,
            child: Center(
              child: Text(
                categories[index],
                style: const TextStyle(fontSize: 20),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

---

# 18. Common Beginner Mistakes

## Mistake 1: Using `Column` for long lists

Wrong:

```dart
Column(
  children: [
    Text('Item 1'),
    Text('Item 2'),
    // many more
  ],
)
```

Correct:

```dart
ListView(
  children: [
    Text('Item 1'),
    Text('Item 2'),
  ],
)
```

---

## Mistake 2: Using `ListView` inside `Column` without height

Wrong:

```dart
Column(
  children: [
    Text('Header'),
    ListView.builder(
      itemCount: 10,
      itemBuilder: (context, index) => Text('Item $index'),
    ),
  ],
)
```

Correct:

```dart
Column(
  children: [
    const Text('Header'),
    Expanded(
      child: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) => Text('Item $index'),
      ),
    ),
  ],
)
```

---

## Mistake 3: Using `shrinkWrap: true` for huge lists unnecessarily

Avoid:

```dart
ListView.builder(
  shrinkWrap: true,
  itemCount: 10000,
  itemBuilder: ...
)
```

Better:

```dart
Expanded(
  child: ListView.builder(
    itemCount: 10000,
    itemBuilder: ...
  ),
)
```

---

## Mistake 4: Forgetting `itemCount`

Problem:

```dart
ListView.builder(
  itemBuilder: (context, index) {
    return Text('Item $index');
  },
)
```

This can behave like an infinite list.

Better:

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return Text(items[index]);
  },
)
```

---

## Mistake 5: Using `itemExtent` when item heights differ

Wrong:

```dart
ListView.builder(
  itemExtent: 50,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Long title'),
      subtitle: Text('Long subtitle that needs more space'),
    );
  },
)
```

Better:

```dart
ListView.builder(
  itemBuilder: (context, index) {
    return ListTile(
      title: Text('Long title'),
      subtitle: Text('Long subtitle that can decide its own height'),
    );
  },
)
```

---

# 19. Best Practices

```txt
Use ListView for small static scrollable lists.
Use ListView.builder for large or dynamic lists.
Use ListView.separated when dividers are needed.
Use GridView for product/category/photo layouts.
Use ListTile for standard row design.
Use itemCount in builder lists.
Use itemExtent when every item has equal height.
Use shrinkWrap only for small nested lists.
Use Expanded instead of shrinkWrap for full-screen flexible lists.
Use NeverScrollableScrollPhysics for inner list inside outer scroll view.
```

---

# 20. Practice Task 1: Student List

Create a `ListView.builder` with 20 students.

Each row should show:

```txt
CircleAvatar
Student name
Course name
Arrow icon
```

Use `ListTile`.

---

# 21. Practice Task 2: Settings Screen

Create a `ListView.separated` for:

```txt
Profile
Notifications
Privacy
Language
Help
Logout
```

Use `Divider` as separator.

---

# 22. Practice Task 3: Food Grid

Create a `GridView.builder` with 8 food items.

Each card should show:

```txt
Food icon
Food name
Price
```

Use 2 columns.

---

# 23. Practice Task 4: Nested List

Create a screen with:

```txt
Header text
Description text
Small list of 5 topics
Button
```

Use:

```dart
SingleChildScrollView
Column
ListView.builder(
  shrinkWrap: true,
  physics: NeverScrollableScrollPhysics(),
)
```

---

# 24. Practice Task 5: Item Extent

Create a `ListView.builder` with 100 users.

Use:

```dart
itemExtent: 80
```

Observe how every row gets the same height.

---

# 25. Quick Revision

```txt
ListView
Scrollable vertical/horizontal list.

ListView.builder
Efficient dynamic list. Builds visible items only.

ListView.separated
Dynamic list with separators.

GridView
Scrollable grid layout.

ListTile
Ready-made row with leading, title, subtitle, trailing.

Scroll physics
Controls scrolling behavior.

shrinkWrap
Makes list take only required height.

itemExtent
Gives fixed height/width to every item in scroll direction.
```

---

# 26. Final Summary

Use this decision guide:

```txt
Small fixed list?
Use ListView.

Large/dynamic list?
Use ListView.builder.

Need dividers between items?
Use ListView.separated.

Need rows and columns?
Use GridView.

Need standard row UI?
Use ListTile.

ListView inside Column?
Use Expanded for full remaining height.

Small nested list inside scroll view?
Use shrinkWrap: true + NeverScrollableScrollPhysics.

Every item same height?
Use itemExtent for better performance.
```

Most common real-world pattern:

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    final item = items[index];

    return ListTile(
      leading: const Icon(Icons.person),
      title: Text(item.name),
      subtitle: Text(item.description),
      trailing: const Icon(Icons.arrow_forward_ios),
    );
  },
)
```

This pattern is used in product lists, user lists, medicine lists, order history, doctor lists, settings screens, and many production Flutter apps.

[1]: https://api.flutter.dev/flutter/widgets/ListView-class.html "ListView class - widgets library - Dart API"
[2]: https://api.flutter.dev/flutter/widgets/ListView/ListView.builder.html "ListView.builder constructor - widgets.dart"
[3]: https://api.flutter.dev/flutter/widgets/ListView/ListView.separated.html "ListView.separated constructor - widgets.dart"
[4]: https://api.flutter.dev/flutter/material/ListTile-class.html "ListTile class - material library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/GridView-class.html "GridView class - widgets library - Dart API"
[6]: https://api.flutter.dev/flutter/rendering/SliverGridDelegateWithFixedCrossAxisCount-class.html "SliverGridDelegateWithFixedCro..."
[7]: https://api.flutter.dev/flutter/widgets/ScrollPhysics-class.html "ScrollPhysics class - widgets library - Dart API"
[8]: https://api.flutter.dev/flutter/widgets/BouncingScrollPhysics/BouncingScrollPhysics.html "BouncingScrollPhysics constructor - widgets.dart"
[9]: https://api.flutter.dev/flutter/widgets/ClampingScrollPhysics/ClampingScrollPhysics.html "ClampingScrollPhysics.new constructor - widgets.dart"
[10]: https://api.flutter.dev/flutter/widgets/NeverScrollableScrollPhysics-class.html "NeverScrollableScrollPhysics class - widgets library"

---

⬅️ [Previous: Module 11](../11-Contraints/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 13](../13-Scrolling&Slivers/Readme.md) ➡️
