# Flutter Keys

## Topics :

```txt
ValueKey
ObjectKey
UniqueKey
GlobalKey
When keys matter in lists
Keys in reorderable UI
```

---

# 1. Introduction

In Flutter, a **Key** helps Flutter identify widgets, elements, and semantics nodes. A new widget updates an existing element only when its key matches the key of the current widget at that location. Keys must be unique among elements with the same parent. ([Flutter API Docs][1])

Simple meaning:

```txt
Key = identity card for a widget
```

Flutter uses keys to answer:

```txt
Is this the same widget as before?
Should I reuse the old state?
Should I create a new widget state?
Which list item moved?
Which form state should I access?
```

---

# 2. Why Do We Need Keys?

Normally, Flutter matches widgets by:

```txt
Widget type
Position in the widget tree
```

Example:

```dart
Column(
  children: const [
    Text('A'),
    Text('B'),
    Text('C'),
  ],
)
```

Here, Flutter can easily understand the order because these are simple static widgets.

But in dynamic UI, especially lists, items can be:

```txt
Inserted
Deleted
Reordered
Filtered
Animated
Moved from one place to another
```

In these cases, Flutter may need a key to correctly identify which widget is which.

---

# 3. Simple Real-Life Analogy

Imagine a classroom.

Students are sitting like this:

```txt
Seat 1 → Javid
Seat 2 → Rahul
Seat 3 → Priya
```

If students change seats, the teacher should identify students by **student ID**, not by seat number.

In Flutter:

```txt
Widget position = seat number
Key = student ID
```

Without keys, Flutter may think:

```txt
The student in seat 1 is still the same person.
```

But actually the student may have moved.

---

# 4. Types of Keys

Flutter keys are mainly divided into:

```txt
LocalKey
GlobalKey
```

`LocalKey` is not global and must be unique only among widgets with the same parent. `GlobalKey` must be unique across the entire app. ([Flutter API Docs][2])

```txt
Key
├── LocalKey
│   ├── ValueKey
│   ├── PageStorageKey   (subclass of ValueKey for saving scroll state)
│   ├── ObjectKey
│   └── UniqueKey
│
└── GlobalKey
```

---

# 5. `ValueKey`

## 5.1 What is `ValueKey`?

`ValueKey` identifies a widget using a value. Two `ValueKey`s are equal only if their values are equal using `operator ==`. ([Flutter API Docs][3])

Simple meaning:

```txt
ValueKey = key based on a simple value
```

Examples:

```dart
ValueKey(1)
ValueKey('user_101')
ValueKey(product.id)
ValueKey(email)
```

---

## 5.2 When to Use `ValueKey`

Use `ValueKey` when each item has a stable unique value.

Good values:

```txt
id
email
username
productId
orderId
database document ID
```

Example:

```dart
ListTile(
  key: ValueKey(user.id),
  title: Text(user.name),
)
```

---

## 5.3 Example: Product List with `ValueKey`

```dart
class Product {
  final int id;
  final String name;
  final double price;

  const Product({
    required this.id,
    required this.name,
    required this.price,
  });
}
```

```dart
final List<Product> products = const [
  Product(id: 1, name: 'Biryani', price: 180),
  Product(id: 2, name: 'Pizza', price: 250),
  Product(id: 3, name: 'Burger', price: 120),
];
```

```dart
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) {
    final product = products[index];

    return ListTile(
      key: ValueKey(product.id),
      title: Text(product.name),
      subtitle: Text('₹${product.price}'),
    );
  },
)
```

Here:

```txt
ValueKey(product.id)
```

helps Flutter identify each product even if the list order changes.

---

## 5.4 Best Use Case

```dart
ValueKey(item.id)
```

This is one of the most common and recommended key patterns for dynamic lists.

---

# 6. `ObjectKey`

## 6.1 What is `ObjectKey`?

`ObjectKey` identifies a widget using the identity of an object. Flutter describes it as a key that takes its identity from the object used as its value, and its equality uses `identical` on that object. ([Flutter API Docs][4])

Simple meaning:

```txt
ObjectKey = key based on the actual object instance
```

Example:

```dart
ObjectKey(product)
```

---

## 6.2 Difference Between `ValueKey` and `ObjectKey`

| Key         | Based On        | Example                |
| ----------- | --------------- | ---------------------- |
| `ValueKey`  | Value equality  | `ValueKey(product.id)` |
| `ObjectKey` | Object identity | `ObjectKey(product)`   |

---

## 6.3 Example

```dart
ListTile(
  key: ObjectKey(product),
  title: Text(product.name),
)
```

This means:

```txt
This ListTile belongs to this exact product object instance.
```

---

## 6.4 When to Use `ObjectKey`

Use `ObjectKey` when:

```txt
You already have unique object instances
You want widget identity tied to the object itself
The object instance stays stable
You do not have a simple ID field
```

Example:

```dart
class Student {
  final String name;
  final String course;

  Student(this.name, this.course);
}
```

```dart
ListTile(
  key: ObjectKey(student),
  title: Text(student.name),
  subtitle: Text(student.course),
)
```

---

## 6.5 Important Warning

If you recreate new object instances on every build, `ObjectKey` may not behave as expected.

Example problem:

```dart
final students = [
  Student('Javid', 'Flutter'),
  Student('Rahul', 'Java'),
];
```

If this list is recreated inside `build()` every time, the object instances may become new objects.

Better:

```dart
ValueKey(student.id)
```

when you have a stable ID.

---

# 7. `UniqueKey`

## 7.1 What is `UniqueKey`?

`UniqueKey` is a key that is only equal to itself. It cannot be created with a `const` constructor because every instance must be unique. ([Flutter API Docs][5])

Simple meaning:

```txt
UniqueKey = always new unique identity
```

Example:

```dart
UniqueKey()
```

---

## 7.2 When to Use `UniqueKey`

Use `UniqueKey` when you intentionally want Flutter to treat a widget as completely new.

Useful for:

```txt
Forcing widget recreation
Restarting animation
Resetting local widget state
Creating temporary unique widgets
Testing rebuild behavior
```

---

## 7.3 Example

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  child: Text(
    message,
    key: UniqueKey(),
  ),
)
```

Here, every time `message` changes, `UniqueKey()` can force Flutter to treat the child as a new widget.

---

## 7.4 Important Warning

Do not use `UniqueKey()` casually in list builders.

Bad:

```dart
ListTile(
  key: UniqueKey(),
  title: Text(product.name),
)
```

Problem:

```txt
Every rebuild creates a new key.
Flutter thinks every item is new.
State may reset unnecessarily.
Performance may reduce.
```

Better:

```dart
ListTile(
  key: ValueKey(product.id),
  title: Text(product.name),
)
```

Use stable keys for stable list items.

---

# 8. `GlobalKey`

## 8.1 What is `GlobalKey`?

`GlobalKey` is unique across the entire app. It can uniquely identify elements and can provide access to objects associated with those elements, such as `BuildContext`; for `StatefulWidget`, it can also provide access to `State`. ([Flutter API Docs][6])

Simple meaning:

```txt
GlobalKey = app-wide unique key with access to widget state/context
```

---

## 8.2 When to Use `GlobalKey`

Use `GlobalKey` when you need to:

```txt
Access FormState
Access a StatefulWidget's State object
Move a widget subtree while preserving state
Access context of a specific widget
Control widgets like forms from outside
```

Most common beginner use case:

```txt
Form validation
```

---

## 8.3 Example: `GlobalKey` with Form

```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void submitForm() {
    if (formKey.currentState!.validate()) {
      debugPrint('Form is valid');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Form'),
      ),
      body: Form(
        key: formKey,
        child: Column(
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Email',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter email';
                }
                return null;
              },
            ),
            ElevatedButton(
              onPressed: submitForm,
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
```

Here:

```dart
formKey.currentState!.validate()
```

accesses the `FormState`.

### Example 2: Accessing Widget Size & Position via `GlobalKey`

```dart
final GlobalKey boxKey = GlobalKey();

void printBoxSize() {
  final renderBox = boxKey.currentContext?.findRenderObject() as RenderBox?;
  if (renderBox != null) {
    debugPrint('Size: ${renderBox.size}');
    debugPrint('Top-Left Position: ${renderBox.localToGlobal(Offset.zero)}');
  }
}
```

---

## 8.3.5 `PageStorageKey` (Preserving Scroll Position Across Tabs)

`PageStorageKey` is a `ValueKey` that automatically saves and restores scroll offset (or expansion state) when switching between tabs or pages:

```dart
ListView.builder(
  key: const PageStorageKey<String>('products_tab_scroll'),
  itemCount: 50,
  itemBuilder: (context, index) => ListTile(title: Text('Product $index')),
)
```

Even if the user switches to another tab and comes back, `ListView` restores its exact scroll position!

---

## 8.4 Important Warning About `GlobalKey`

Global keys are powerful but should not be used unnecessarily. Flutter documentation notes that widgets with global keys can reparent their subtrees when moved, and this must happen in the same animation frame. ([Flutter API Docs][6])

In simple terms:

```txt
GlobalKey is heavier than ValueKey/ObjectKey.
Use it only when you really need global access or state preservation across locations.
```

For normal list items, prefer:

```dart
ValueKey(item.id)
```

not:

```dart
GlobalKey()
```

---

# 9. Comparison Table

| Key Type    | Identity Based On        | Scope       | Common Use                         |
| ----------- | ------------------------ | ----------- | ---------------------------------- |
| `ValueKey`  | Value equality           | Same parent | Lists with stable IDs              |
| `ObjectKey` | Object identity          | Same parent | Lists with stable object instances |
| `UniqueKey` | Unique instance          | Same parent | Force new widget/state reset       |
| `GlobalKey` | App-wide unique identity | Entire app  | FormState, access State/context    |

---

# 10. When Keys Matter

Keys matter when Flutter may confuse widgets because they have the same type and are in a changing order.

Important cases:

```txt
Dynamic lists
Reorderable lists
Animated lists
Removing/inserting list items
Stateful widgets inside lists
Form fields inside lists
Checkboxes inside lists
TextFields inside lists
Drag-and-drop UI
Tabs/pages where state must be preserved
```

---

# 11. When Keys Usually Do Not Matter

Keys are usually not needed for simple static UI.

Example:

```dart
Column(
  children: const [
    Text('Name'),
    Text('Email'),
    Text('Phone'),
  ],
)
```

No key is needed because:

```txt
The widgets are static
The order does not change
There is no local state confusion
```

---

# 12. Problem Without Keys in Lists

Imagine a list of stateful items:

```txt
Item A → checkbox selected
Item B → checkbox not selected
Item C → checkbox selected
```

If you reorder or remove one item without keys, Flutter may preserve state by position instead of by item identity.

Problem:

```txt
Checkbox state may appear on the wrong item.
TextField text may move to the wrong row.
Animation state may attach to the wrong item.
```

Keys solve this by giving each item a stable identity.

### Runnable Demo: Swapping Two Stateful Tiles (Without Keys vs With Keys)

```dart
class ColorTile extends StatefulWidget {
  final Color initialColor;
  const ColorTile({super.key, required this.initialColor});

  @override
  State<ColorTile> createState() => _ColorTileState();
}

class _ColorTileState extends State<ColorTile> {
  late Color color;

  @override
  void initState() {
    super.initState();
    color = widget.initialColor; // Stored in State!
  }

  @override
  Widget build(BuildContext context) {
    return Container(width: 80, height: 80, color: color);
  }
}

// WITHOUT keys: Swapping the two ColorTile widgets leaves colors unchanged
// because Flutter matches position 0 -> position 0 and reuses the old State!
// WITH ValueKey('red') and ValueKey('blue'): Flutter matches by key and swaps correctly!
Row(
  children: swapped
      ? const [
          ColorTile(key: ValueKey('blue'), initialColor: Colors.blue),
          ColorTile(key: ValueKey('red'), initialColor: Colors.red),
        ]
      : const [
          ColorTile(key: ValueKey('red'), initialColor: Colors.red),
          ColorTile(key: ValueKey('blue'), initialColor: Colors.blue),
        ],
)
```

---

# 13. Correct List Example with `ValueKey`

```dart
class Todo {
  final int id;
  final String title;
  bool isDone;

  Todo({
    required this.id,
    required this.title,
    this.isDone = false,
  });
}
```

```dart
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<Todo> todos = [
    Todo(id: 1, title: 'Learn Flutter'),
    Todo(id: 2, title: 'Practice ListView'),
    Todo(id: 3, title: 'Understand Keys'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: todos.length,
      itemBuilder: (context, index) {
        final todo = todos[index];

        return CheckboxListTile(
          key: ValueKey(todo.id),
          title: Text(todo.title),
          value: todo.isDone,
          onChanged: (value) {
            setState(() {
              todo.isDone = value ?? false;
            });
          },
        );
      },
    );
  }
}
```

Here:

```dart
key: ValueKey(todo.id)
```

helps Flutter preserve the correct identity of each todo item.

---

# 14. Keys in `ReorderableListView`

`ReorderableListView` is a list whose items can be reordered by dragging. Flutter’s API documentation says all list items in a `ReorderableListView` must have a key. ([Flutter API Docs][7])

Simple meaning:

```txt
ReorderableListView needs keys because items move from one position to another.
```

---

## 14.1 Basic Reorderable List Example

```dart
class ReorderExampleScreen extends StatefulWidget {
  const ReorderExampleScreen({super.key});

  @override
  State<ReorderExampleScreen> createState() => _ReorderExampleScreenState();
}

class _ReorderExampleScreenState extends State<ReorderExampleScreen> {
  final List<String> items = [
    'Biryani',
    'Pizza',
    'Burger',
    'Dosa',
    'Idli',
  ];

  void reorderItems(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reorderable List'),
      ),
      body: ReorderableListView(
        onReorder: reorderItems,
        children: [
          for (final item in items)
            ListTile(
              key: ValueKey(item),
              title: Text(item),
              leading: const Icon(Icons.drag_handle),
            ),
        ],
      ),
    );
  }
}
```

Important line:

```dart
key: ValueKey(item)
```

Because every item text is unique here.

---

## 14.2 Better Reorderable List with ID

If duplicate names are possible, use ID.

```dart
class FoodItem {
  final int id;
  final String name;

  const FoodItem({
    required this.id,
    required this.name,
  });
}
```

```dart
final List<FoodItem> foods = const [
  FoodItem(id: 1, name: 'Biryani'),
  FoodItem(id: 2, name: 'Pizza'),
  FoodItem(id: 3, name: 'Burger'),
];
```

```dart
ReorderableListView(
  onReorder: reorderItems,
  children: [
    for (final food in foods)
      ListTile(
        key: ValueKey(food.id),
        title: Text(food.name),
      ),
  ],
)
```

Better:

```dart
ValueKey(food.id)
```

because IDs are stable and unique.

---

# 15. Common Mistake in Reorderable UI

## Mistake: Using Index as Key

Bad:

```dart
ListTile(
  key: ValueKey(index),
  title: Text(items[index]),
)
```

Why bad?

```txt
Index changes when item moves.
Flutter may attach state to wrong item.
```

Better:

```dart
ListTile(
  key: ValueKey(item.id),
  title: Text(item.name),
)
```

or:

```dart
ListTile(
  key: ValueKey(item),
  title: Text(item),
)
```

only if item values are unique and stable.

---

# 16. Index Key vs ID Key

| Key                   | Good?                             | Reason                             |
| --------------------- | --------------------------------- | ---------------------------------- |
| `ValueKey(index)`     | Usually bad for reorderable lists | Index changes when order changes   |
| `ValueKey(item.id)`   | Best                              | ID stays with item                 |
| `ValueKey(item.name)` | Okay only if names are unique     | Duplicate names cause key conflict |
| `ObjectKey(item)`     | Good if object instance is stable | Uses object identity               |
| `UniqueKey()`         | Bad for stable reorderable lists  | Creates new identity               |

---

# 17. Stateful List Item Example

This example shows why stable keys matter.

```dart
class CounterTile extends StatefulWidget {
  final String title;

  const CounterTile({
    super.key,
    required this.title,
  });

  @override
  State<CounterTile> createState() => _CounterTileState();
}

class _CounterTileState extends State<CounterTile> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(widget.title),
      subtitle: Text('Count: $count'),
      trailing: IconButton(
        icon: const Icon(Icons.add),
        onPressed: () {
          setState(() {
            count++;
          });
        },
      ),
    );
  }
}
```

Correct usage:

```dart
Column(
  children: [
    CounterTile(
      key: const ValueKey('item_a'),
      title: 'Item A',
    ),
    CounterTile(
      key: const ValueKey('item_b'),
      title: 'Item B',
    ),
  ],
)
```

Without keys, if the order changes, Flutter may preserve state by position.

With keys, Flutter preserves state by item identity.

---

# 18. Practical Decision Guide

## Use `ValueKey` when:

```txt
You have a stable ID, email, username, document ID, product ID
```

Example:

```dart
ValueKey(user.id)
```

Best for:

```txt
Most ListView and ReorderableListView cases
```

---

## Use `ObjectKey` when:

```txt
You have a stable object instance
You want identity tied to the object itself
```

Example:

```dart
ObjectKey(user)
```

---

## Use `UniqueKey` when:

```txt
You want Flutter to treat the widget as brand new
You want to reset state
You want to force animation transition
```

Example:

```dart
key: UniqueKey()
```

Avoid for stable list items.

---

## Use `GlobalKey` when:

```txt
You need to access FormState
You need to access a StatefulWidget's State
You need app-wide unique identity
```

Example:

```dart
final formKey = GlobalKey<FormState>();
```

Avoid for normal list rows.

---

# 19. Full Example: Reorderable Todo App

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const KeyDemoApp());
}

class KeyDemoApp extends StatelessWidget {
  const KeyDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoReorderScreen(),
    );
  }
}

class Todo {
  final int id;
  final String title;

  const Todo({
    required this.id,
    required this.title,
  });
}

class TodoReorderScreen extends StatefulWidget {
  const TodoReorderScreen({super.key});

  @override
  State<TodoReorderScreen> createState() => _TodoReorderScreenState();
}

class _TodoReorderScreenState extends State<TodoReorderScreen> {
  final List<Todo> todos = [
    const Todo(id: 101, title: 'Learn ValueKey'),
    const Todo(id: 102, title: 'Practice ObjectKey'),
    const Todo(id: 103, title: 'Understand GlobalKey'),
    const Todo(id: 104, title: 'Build Reorderable UI'),
  ];

  void reorderTodos(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final Todo movedTodo = todos.removeAt(oldIndex);
      todos.insert(newIndex, movedTodo);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keys in Reorderable UI'),
      ),
      body: ReorderableListView(
        onReorder: reorderTodos,
        children: [
          for (final todo in todos)
            Card(
              key: ValueKey(todo.id),
              margin: const EdgeInsets.all(8),
              child: ListTile(
                leading: const Icon(Icons.drag_handle),
                title: Text(todo.title),
                subtitle: Text('ID: ${todo.id}'),
              ),
            ),
        ],
      ),
    );
  }
}
```

---

# 20. Code Explanation

## Model

```dart
class Todo {
  final int id;
  final String title;
}
```

Each todo has a stable unique ID.

---

## Key

```dart
key: ValueKey(todo.id)
```

Flutter uses this key to know:

```txt
This card belongs to this todo item.
```

Even if the item moves up or down, the key remains the same.

---

## Reorder Logic

```dart
if (newIndex > oldIndex) {
  newIndex -= 1;
}
```

This adjustment is commonly needed because removing the old item changes the list indexes before insertion.

---

# 21. Common Beginner Mistakes

## Mistake 1: Using `UniqueKey` in every list item

Bad:

```dart
ListTile(
  key: UniqueKey(),
  title: Text(product.name),
)
```

Problem:

```txt
Every rebuild creates a new key.
Flutter cannot preserve item identity properly.
```

---

## Mistake 2: Using index as key in reorderable list

Bad:

```dart
key: ValueKey(index)
```

Problem:

```txt
Index changes when item moves.
```

Better:

```dart
key: ValueKey(item.id)
```

---

## Mistake 3: Using duplicate keys

Bad:

```dart
ListTile(
  key: const ValueKey('same_key'),
  title: Text('Item 1'),
)

ListTile(
  key: const ValueKey('same_key'),
  title: Text('Item 2'),
)
```

Keys must be unique among widgets with the same parent. ([Flutter API Docs][1])

---

## Mistake 4: Using `GlobalKey` everywhere

Bad:

```dart
ListTile(
  key: GlobalKey(),
  title: Text(product.name),
)
```

Better:

```dart
ListTile(
  key: ValueKey(product.id),
  title: Text(product.name),
)
```

Use `GlobalKey` only when you need its special abilities.

---

# 22. Best Practices

## 1. Prefer stable IDs

Best:

```dart
ValueKey(item.id)
```

---

## 2. Do not use list index for moving items

Avoid:

```dart
ValueKey(index)
```

for reorderable lists.

---

## 3. Use keys only when needed

Do not add keys to every widget blindly.

Good use cases:

```txt
Dynamic lists
Reorderable UI
Stateful list items
Animated transitions
Forms needing GlobalKey
```

---

## 4. Keep keys stable

Bad:

```dart
key: ValueKey(DateTime.now())
```

Good:

```dart
key: ValueKey(user.id)
```

---

## 5. Use `GlobalKey` carefully

Good:

```dart
final formKey = GlobalKey<FormState>();
```

Avoid:

```dart
GlobalKey for every list item
```

---

# 23. Quick Revision

```txt
Key
Identity for widgets/elements.

ValueKey
Uses a stable value like id, email, productId.

ObjectKey
Uses the identity of an object instance.

UniqueKey
Always unique; useful when you want to force a widget to be new.

GlobalKey
Unique across the app; can access State, BuildContext, FormState.

Keys matter
When widgets move, reorder, insert, delete, or contain state.

ReorderableListView
Every item must have a key.
```

---

# 24. Practice Tasks

## Task 1

Create a `ListView.builder` of students.

Each student has:

```txt
id
name
course
```

Use:

```dart
ValueKey(student.id)
```

---

## Task 2

Create a `ReorderableListView` of food items.

Each food item should have:

```txt
id
name
price
```

Use a stable `ValueKey`.

---

## Task 3

Create a form using:

```dart
GlobalKey<FormState>
```

Validate:

```txt
Name should not be empty
Email should not be empty
Password should be at least 6 characters
```

---

## Task 4

Create two stateful counter cards.

Swap their order with and without keys.

Observe:

```txt
Without keys → state may attach to position
With keys → state follows correct item
```

---

# 25. Final Summary

The most important idea:

```txt
Keys help Flutter preserve the correct widget identity.
```

Use this rule:

```txt
Normal static UI → no key needed
Dynamic list → ValueKey(id)
Object-based identity → ObjectKey(object)
Force new widget → UniqueKey()
Access FormState/State globally → GlobalKey
Reorderable UI → every item must have a stable key
```

For most real Flutter apps, the most common key is:

```dart
ValueKey(item.id)
```

It is simple, stable, readable, and perfect for lists and reorderable UI.

---

# Quick Check & Interview Questions

<details>
<summary>1. What bug happens if you delete or reorder StatefulWidget cards in a ListView without Keys?</summary>

Flutter matches Elements by **runtimeType + position** when no Key exists, so deleting item 0 leaves item 0's old `State` (checkboxes, colors, text controllers) attached to the new item shifted into slot 0! Passing `ValueKey(item.id)` binds `State` to the item's identity.

</details>

<details>
<summary>2. When should you avoid UniqueKey() in build()?</summary>

Calling `UniqueKey()` inside `build()` forces Flutter to destroy and recreate that widget's `State` and `RenderObject` on every single rebuild, hurting performance and losing scroll/input state unless full recreation is intentionally desired.

</details>

[1]: https://api.flutter.dev/flutter/foundation/Key-class.html "Key class - foundation library - Dart API"
[2]: https://api.flutter.dev/flutter/foundation/LocalKey-class.html "LocalKey class - foundation library - Dart API"
[3]: https://api.flutter.dev/flutter/foundation/ValueKey-class.html "ValueKey class - foundation library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/ObjectKey-class.html "ObjectKey class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/foundation/UniqueKey-class.html "UniqueKey class - foundation library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/GlobalKey-class.html "GlobalKey class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/material/ReorderableListView-class.html "ReorderableListView class - material library - Dart API"

---

⬅️ [Previous: Module 07](../07-HotReload&HotRestart/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 09](../09-BasicWidgets/Readme.md) ➡️
