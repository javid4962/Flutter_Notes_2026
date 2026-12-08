# Flutter Layout Widgets

## Topics Covered

```txt
Row
Column
Stack
Positioned
Expanded
Flexible
Spacer
Wrap
Flow
Padding
Center
Align
```

---

# 1. Introduction

Flutter layout is created by placing widgets inside other widgets. `Row` and `Column` arrange children horizontally and vertically; `Stack` overlaps widgets; `Padding`, `Center`, and `Align` control spacing and positioning; `Expanded`, `Flexible`, and `Spacer` manage available space. Flutter’s official layout guide explains that layouts are built by composing widgets like rows, columns, padding, and alignment widgets together. ([Flutter Documentation][1])

Simple layout idea:

```txt
Parent widget gives constraints
        ↓
Child widget chooses size
        ↓
Parent positions child
```

---

# 2. `Row`

## What is `Row`?

`Row` displays its children horizontally in a left-to-right or right-to-left line. Flutter’s API describes `Row` as a widget that displays children in a horizontal array. ([Flutter API Docs][2])

Simple meaning:

```txt
Row = horizontal layout
```

---

## Basic Example

```dart
Row(
  children: const [
    Icon(Icons.home),
    SizedBox(width: 10),
    Text('Home'),
  ],
)
```

Output idea:

```txt
[home icon]  Home
```

---

## Important Properties

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.center,
  children: const [
    Icon(Icons.star),
    Text('4.8'),
  ],
)
```

| Property             | Meaning                                       |
| -------------------- | --------------------------------------------- |
| `children`           | Widgets inside the row                        |
| `mainAxisAlignment`  | Horizontal alignment                          |
| `crossAxisAlignment` | Vertical alignment                            |
| `mainAxisSize`       | Whether row takes full width (`max`) or minimum width (`min`) |
| `spacing`            | Uniform gap between children (Flutter 3.27+)  |

### All `MainAxisAlignment` & `CrossAxisAlignment` Values Explained

| `MainAxisAlignment` | Visual Spacing Result |
| --- | --- |
| `start` | `[A][B][C]          ` |
| `end` | `          [A][B][C]` |
| `center` | `     [A][B][C]     ` |
| `spaceBetween` | `[A]      [B]      [C]` (no outer space) |
| `spaceAround` | `  [A]    [B]    [C]  ` (half space on edges) |
| `spaceEvenly` | `   [A]   [B]   [C]   ` (equal space everywhere) |

| `CrossAxisAlignment` | Behavior |
| --- | --- |
| `start` / `center` / `end` | Aligns children along the cross axis |
| `stretch` | Forces children to fill cross-axis width/height |
| `baseline` | Aligns text baselines (requires `textBaseline: TextBaseline.alphabetic`) |

```dart
Row(
  mainAxisSize: MainAxisSize.min, // Shrinks Row to fit children
  crossAxisAlignment: CrossAxisAlignment.baseline,
  textBaseline: TextBaseline.alphabetic,
  spacing: 12, // Built-in gap between children (Flutter 3.27+)
  children: const [
    Text('₹', style: TextStyle(fontSize: 16)),
    Text('499', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
  ],
)
```

---

## Main Axis and Cross Axis in `Row`

```txt
Row main axis  = horizontal
Row cross axis = vertical
```

Example:

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: const [
    Text('Price'),
    Text('₹499'),
  ],
)
```

---

## Common Use Cases

```txt
Icon + Text
Price + button
Profile image + name
Rating stars
Horizontal menu
```

---

# 3. `Column`

## What is `Column`?

`Column` displays children vertically from top to bottom. Flutter’s API describes `Column` as a widget that displays children in a vertical array. ([Flutter API Docs][3])

Simple meaning:

```txt
Column = vertical layout
```

---

## Basic Example

```dart
Column(
  children: const [
    Icon(Icons.person),
    Text('Javid'),
    Text('Flutter Developer'),
  ],
)
```

Output idea:

```txt
[person icon]
Javid
Flutter Developer
```

---

## Main Axis and Cross Axis in `Column`

```txt
Column main axis  = vertical
Column cross axis = horizontal
```

Example:

```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: const [
    Text('Name: Javid'),
    Text('Course: Flutter'),
  ],
)
```

---

## Common Use Cases

```txt
Login form
Profile screen
Product details
Vertical menu
Dashboard sections
```

---

# 4. `Row` vs `Column`

| Widget   | Direction  | Main Axis     | Cross Axis    |
| -------- | ---------- | ------------- | ------------- |
| `Row`    | Horizontal | Left to right | Top to bottom |
| `Column` | Vertical   | Top to bottom | Left to right |

---

# 5. Common Row/Column Error: Overflow

## Problem

```dart
Row(
  children: const [
    Text('Very very very very very long product name'),
    Text('₹499'),
  ],
)
```

If text is too long, Flutter may show:

```txt
A RenderFlex overflowed
```

`Row` and `Column` do not automatically scroll; Flutter docs say if children do not fit, you should consider using a scrollable widget such as `ListView`. ([Flutter API Docs][2])

---

## Fix 1: Use `Expanded`

```dart
Row(
  children: const [
    Expanded(
      child: Text(
        'Very very very very very long product name',
        overflow: TextOverflow.ellipsis,
      ),
    ),
    Text('₹499'),
  ],
)
```

---

## Fix 2: Use Scroll View for Vertical Overflow

```dart
SingleChildScrollView(
  child: Column(
    children: [
      // many widgets
    ],
  ),
)
```

---

# 6. `Expanded`

## What is `Expanded`?

`Expanded` makes a child of `Row`, `Column`, or `Flex` fill the available space along the main axis. Flutter’s API says `Expanded` expands a child so it fills available space in the main axis. ([Flutter API Docs][4])

Simple meaning:

```txt
Expanded = take remaining available space
```

---

## Example in `Row`

```dart
Row(
  children: [
    Container(width: 80, height: 50, color: Colors.red),
    Expanded(
      child: Container(height: 50, color: Colors.blue),
    ),
  ],
)
```

Meaning:

```txt
Red box takes fixed 80 width.
Blue box takes remaining width.
```

---

## Example with `flex`

```dart
Row(
  children: [
    Expanded(
      flex: 1,
      child: Container(height: 50, color: Colors.red),
    ),
    Expanded(
      flex: 2,
      child: Container(height: 50, color: Colors.blue),
    ),
  ],
)
```

Meaning:

```txt
Red gets 1 part.
Blue gets 2 parts.
Total = 3 parts.
```

---

## When to Use `Expanded`

Use `Expanded` when:

```txt
A child should fill remaining space
Text should avoid Row overflow
Two widgets should share screen width
A Column child should take remaining height
```

---

# 7. `Flexible`

## What is `Flexible`?

`Flexible` controls how a child of `Row`, `Column`, or `Flex` uses available space. Unlike `Expanded`, `Flexible` allows the child to be smaller than the available space. ([Flutter API Docs][5])

Simple meaning:

```txt
Flexible = child may use available space, but does not have to fill all of it
```

---

## Example

```dart
Row(
  children: const [
    Flexible(
      child: Text(
        'This is a long text that can wrap if needed',
      ),
    ),
    Icon(Icons.info),
  ],
)
```

Here, text can take available space and wrap instead of forcing overflow.

### `FlexFit.loose` vs `FlexFit.tight`

- `Flexible(fit: FlexFit.loose, ...)` (default): Child can be smaller than its allocated flex space.
- `Flexible(fit: FlexFit.tight, ...)` (identical to `Expanded`): Child must fill 100% of its allocated flex space.

```dart
Row(
  children: [
    Flexible(
      fit: FlexFit.loose,
      child: Container(color: Colors.amber, child: const Text('Short')), // Wraps content
    ),
    Flexible(
      fit: FlexFit.tight,
      child: Container(color: Colors.lightBlue, child: const Text('Stretched')),
    ),
  ],
)
```

---

## `Expanded` vs `Flexible`

| `Expanded`                           | `Flexible`                                    |
| ------------------------------------ | --------------------------------------------- |
| Forces child to fill available space | Allows child to use only needed space         |
| Tight constraint                     | Loose constraint                              |
| Best for equal/fixed space sharing   | Best for text/content that may shrink or wrap |

Flutter’s constraint guide explains that `Expanded` ignores the child’s preferred width and forces it to use the expanded width. ([Flutter Documentation][6])

---

# 8. `Spacer`

## What is `Spacer`?

`Spacer` creates flexible empty space inside a `Row`, `Column`, or `Flex`. It takes available space using flex behavior. Flutter’s API notes that `Spacer` takes up available space, so `MainAxisAlignment.spaceAround`, `spaceBetween`, or `spaceEvenly` may not have visible effect when `Spacer` already consumes the extra space. ([Flutter API Docs][7])

Simple meaning:

```txt
Spacer = flexible empty space
```

---

## Example

```dart
Row(
  children: const [
    Text('Product Name'),
    Spacer(),
    Text('₹499'),
  ],
)
```

Output idea:

```txt
Product Name                         ₹499
```

---

## Spacer with Flex

```dart
Row(
  children: const [
    Text('Left'),
    Spacer(flex: 2),
    Text('Middle'),
    Spacer(flex: 1),
    Text('Right'),
  ],
)
```

The first spacer gets more empty space than the second spacer.

---

# 9. `Stack`

## What is `Stack`?

`Stack` allows widgets to overlap each other. Flutter’s API describes `Stack` as a widget that positions children relative to the edges of its box and is useful for overlapping children. ([Flutter API Docs][8])

Simple meaning:

```txt
Stack = widgets on top of each other
```

---

## Basic Example

```dart
Stack(
  children: [
    Container(
      width: 200,
      height: 200,
      color: Colors.blue,
    ),
    const Positioned(
      top: 20,
      left: 20,
      child: Icon(
        Icons.star,
        color: Colors.white,
        size: 40,
      ),
    ),
  ],
)
```

Output idea:

```txt
Blue box
Star icon placed over it
```

---

## Stack Paint Order

```dart
Stack(
  children: [
    FirstWidget(),  // bottom
    SecondWidget(), // middle
    ThirdWidget(),  // top
  ],
)
```

The first child is painted at the bottom, and later children appear above it. ([Flutter API Docs][8])

### Important `Stack` Properties (`alignment`, `fit`, `clipBehavior`)

| Property | Purpose |
| --- | --- |
| `alignment` | Default alignment for **non-`Positioned`** children (`Alignment.center`, `topRight`, etc.) |
| `fit` | How non-`Positioned` children are sized (`StackFit.loose`, `StackFit.expand`, `StackFit.passthrough`) |
| `clipBehavior` | `Clip.hardEdge` (default) or `Clip.none` so a badge can extend slightly outside the `Stack` bounds |

```dart
Stack(
  clipBehavior: Clip.none,
  alignment: Alignment.center,
  children: [
    const Icon(Icons.notifications, size: 40),
    Positioned(
      top: -4,
      right: -4,
      child: CircleAvatar(
        radius: 10,
        backgroundColor: Colors.red,
        child: const Text('3', style: TextStyle(fontSize: 11, color: Colors.white)),
      ),
    ),
  ],
)
```

---

## When to Use `Stack`

Use `Stack` for:

```txt
Image with text overlay
Banner with button over image
Notification badge on icon
Profile image with edit icon
Card with discount label
Floating custom UI
```

---

# 10. `Positioned`

## What is `Positioned`?

`Positioned` controls where a child is placed inside a `Stack`. It must be used as a descendant of `Stack`. ([Flutter API Docs][9])

Simple meaning:

```txt
Positioned = exact placement inside Stack
```

---

## Example

```dart
Stack(
  children: [
    Container(
      width: 250,
      height: 150,
      color: Colors.orange,
    ),
    const Positioned(
      right: 10,
      bottom: 10,
      child: Text(
        'SALE',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  ],
)
```

---

## Important Properties

| Property | Meaning              |
| -------- | -------------------- |
| `top`    | Distance from top    |
| `bottom` | Distance from bottom |
| `left`   | Distance from left   |
| `right`  | Distance from right  |
| `width`  | Fixed width          |
| `height` | Fixed height         |
| `child`  | Widget to position   |

### `Positioned.fill` and `Positioned.directional`

```dart
Stack(
  children: [
    Image.network('https://example.com/banner.jpg', fit: BoxFit.cover),
    // Covers entire Stack with a dark tint overlay
    Positioned.fill(
      child: Container(color: Colors.black38),
    ),
    // Automatically flips start/end in RTL languages (Arabic/Hebrew)
    const Positioned.directional(
      textDirection: TextDirection.ltr,
      top: 12,
      start: 12,
      child: Chip(label: Text('NEW')),
    ),
  ],
)
```

---

## Common Mistake

Wrong:

```dart
Column(
  children: [
    Positioned(
      top: 10,
      child: Text('Wrong'),
    ),
  ],
)
```

Correct:

```dart
Stack(
  children: const [
    Positioned(
      top: 10,
      child: Text('Correct'),
    ),
  ],
)
```

`Positioned` works only inside `Stack`.

---

# 11. `Wrap`

## What is `Wrap`?

`Wrap` displays children in multiple horizontal or vertical runs. If there is not enough space in the main axis, it moves children to the next line. ([Flutter API Docs][10])

Simple meaning:

```txt
Wrap = Row that automatically moves items to next line
```

---

## Basic Example

```dart
Wrap(
  spacing: 8,
  runSpacing: 8,
  children: const [
    Chip(label: Text('Flutter')),
    Chip(label: Text('Dart')),
    Chip(label: Text('Firebase')),
    Chip(label: Text('Provider')),
    Chip(label: Text('REST API')),
  ],
)
```

Output idea:

```txt
[Flutter] [Dart] [Firebase]
[Provider] [REST API]
```

---

## Important Properties

| Property       | Meaning                          |
| -------------- | -------------------------------- |
| `direction`    | Horizontal or vertical wrapping  |
| `spacing`      | Space between items in same line |
| `runSpacing`   | Space between lines              |
| `alignment`    | Alignment of items in each run   |
| `runAlignment` | Alignment between runs           |
| `children`     | Widgets inside wrap              |

---

## When to Use `Wrap`

Use `Wrap` for:

```txt
Tags
Chips
Skill list
Category list
Filter buttons
Responsive small cards
```

---

# 12. `Flow`

## What is `Flow`?

`Flow` is an advanced layout widget that positions children using a custom `FlowDelegate`. It is useful when you need custom paint-time positioning, animations, or special layouts. Flutter’s API also notes that `Wrap` provides the layout model some frameworks call “flow”; Flutter’s `Flow` is a separate advanced widget. ([Flutter API Docs][11])

Simple meaning:

```txt
Flow = advanced custom multi-child positioning
```

---

## Basic Concept

Most beginners should use:

```txt
Row
Column
Stack
Wrap
```

Use `Flow` only when normal layout widgets cannot create the required design.

---

## Simple Flow Example

```dart
Flow(
  delegate: SimpleFlowDelegate(),
  children: List.generate(
    5,
    (index) => Container(
      width: 50,
      height: 50,
      color: Colors.blue,
      margin: const EdgeInsets.all(4),
    ),
  ),
)
```

Delegate:

```dart
class SimpleFlowDelegate extends FlowDelegate {
  @override
  void paintChildren(FlowPaintingContext context) {
    for (int i = 0; i < context.childCount; i++) {
      context.paintChild(
        i,
        transform: Matrix4.translationValues(
          i * 60.0,
          i * 20.0,
          0,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant FlowDelegate oldDelegate) {
    return false;
  }
}
```

This places each child diagonally.

---

## When to Use `Flow`

Use `Flow` for:

```txt
Custom circular menu
Animated expanding buttons
Diagonal custom layout
Special visual positioning
Performance-sensitive custom movement
```

For normal wrapping chips, use `Wrap`, not `Flow`.

---

# 13. `Padding`

## What is `Padding`?

`Padding` adds empty space around its child. Flutter’s API says `Padding` insets its child by the given padding. ([Flutter API Docs][12])

Simple meaning:

```txt
Padding = space inside around child
```

---

## Basic Example

```dart
Padding(
  padding: const EdgeInsets.all(16),
  child: const Text('Hello Flutter'),
)
```

---

## Common Padding Types (All `EdgeInsets` Constructors)

```dart
EdgeInsets.all(16)                                  // 16 on all 4 sides
EdgeInsets.symmetric(horizontal: 20, vertical: 10)  // 20 left/right, 10 top/bottom
EdgeInsets.only(left: 16, top: 8)                   // Only specific sides
EdgeInsets.fromLTRB(12, 8, 12, 20)                  // Left, Top, Right, Bottom
EdgeInsetsDirectional.only(start: 16, end: 8)       // RTL-aware start/end padding
```

---

## Example

```dart
Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: const Text('Product Details'),
  ),
)
```

Meaning:

```txt
Text gets 16 pixels space around it inside Card.
```

---

# 14. `Center`

## What is `Center`?

`Center` centers its child inside itself. Flutter’s API lists `Center` as related to `Align`; `Center` is essentially an alignment widget fixed to center alignment. ([Flutter API Docs][13])

Simple meaning:

```txt
Center = place child in center
```

---

## Example

```dart
Center(
  child: Text('Centered Text'),
)
```

Common use:

```dart
Scaffold(
  body: Center(
    child: Text('Welcome'),
  ),
)
```

---

## When to Use `Center`

Use `Center` when:

```txt
Only one child should be exactly centered
Empty state message
Loading indicator
Login button in center
Icon in center
```

---

# 15. `Align`

## What is `Align`?

`Align` positions a child at a specific alignment inside itself. Flutter’s API explains that `Align` positions the child according to the given alignment value. ([Flutter API Docs][14])

Simple meaning:

```txt
Align = position child anywhere inside parent
```

---

## Basic Example

```dart
Align(
  alignment: Alignment.bottomRight,
  child: Text('Bottom Right'),
)
```

---

## Common Alignment Values

```dart
Alignment.center
Alignment.topLeft
Alignment.topCenter
Alignment.topRight
Alignment.centerLeft
Alignment.centerRight
Alignment.bottomLeft
Alignment.bottomCenter
Alignment.bottomRight
```

### Custom `Alignment(x, y)` Coordinates, `widthFactor` / `heightFactor`, & `FractionalOffset`

`Alignment(x, y)` treats the center as `(0, 0)`, top-left as `(-1, -1)`, and bottom-right as `(1, 1)`. By contrast, `FractionalOffset(dx, dy)` uses `(0, 0)` at top-left and `(1, 1)` at bottom-right.

```dart
Container(
  color: Colors.blue.shade50,
  height: 150,
  width: 250,
  child: const Align(
    alignment: Alignment(0.5, -0.5), // Upper-right quadrant
    child: Icon(Icons.star, color: Colors.orange, size: 32),
  ),
)

// Shrink-wrap parent to 1.5x the child's size using widthFactor/heightFactor
const Align(
  alignment: Alignment.center,
  widthFactor: 1.5,
  heightFactor: 1.5,
  child: Text('Padded by factor'),
)
```

---

## `Center` vs `Align`

| `Center`                       | `Align`                                             |
| ------------------------------ | --------------------------------------------------- |
| Only centers child             | Can place child anywhere                            |
| Simple                         | More flexible                                       |
| Equivalent to center alignment | Supports top, bottom, left, right, custom alignment |

Example:

```dart
Center(
  child: Text('Hello'),
)
```

Similar to:

```dart
Align(
  alignment: Alignment.center,
  child: Text('Hello'),
)
```

---

# 16. Combined Example: Product Card Layout

This example uses:

```txt
Row
Column
Expanded
Spacer
Padding
Card
Align
```

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const LayoutWidgetsApp());
}

class LayoutWidgetsApp extends StatelessWidget {
  const LayoutWidgetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductCardScreen(),
    );
  }
}

class ProductCardScreen extends StatelessWidget {
  const ProductCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Layout Widgets'),
      ),
      body: Center(
        child: Card(
          elevation: 4,
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  color: Colors.orange,
                  child: const Icon(
                    Icons.fastfood,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Chicken Biryani',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Spicy Hyderabadi biryani with raita',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₹180',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

---

# 17. Combined Example: Stack Banner

This example uses:

```txt
Stack
Positioned
Align
Container
```

```dart
Stack(
  children: [
    Container(
      height: 180,
      width: double.infinity,
      color: Colors.deepPurple,
    ),
    const Positioned(
      top: 20,
      left: 20,
      child: Text(
        'Special Offer',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    Positioned(
      bottom: 20,
      right: 20,
      child: ElevatedButton(
        onPressed: () {},
        child: const Text('Order Now'),
      ),
    ),
  ],
)
```

---

# 18. Combined Example: Skills Using Wrap

```dart
Wrap(
  spacing: 8,
  runSpacing: 8,
  children: const [
    Chip(label: Text('Flutter')),
    Chip(label: Text('Dart')),
    Chip(label: Text('Firebase')),
    Chip(label: Text('REST API')),
    Chip(label: Text('Provider')),
    Chip(label: Text('GitHub')),
  ],
)
```

This is better than `Row` when items may exceed screen width.

---

# 19. Quick Comparison Table

| Widget       | Main Use                                                          |
| ------------ | ----------------------------------------------------------------- |
| `Row`        | Arrange children horizontally                                     |
| `Column`     | Arrange children vertically                                       |
| `Stack`      | Overlap widgets                                                   |
| `Positioned` | Place child exactly inside `Stack`                                |
| `Expanded`   | Force child to fill available flex space                          |
| `Flexible`   | Allow child to use available flex space without forcing full fill |
| `Spacer`     | Add flexible empty space                                          |
| `Wrap`       | Move children to next line when space is not enough               |
| `Flow`       | Advanced custom child positioning                                 |
| `Padding`    | Add space around child                                            |
| `Center`     | Center child                                                      |
| `Align`      | Position child using alignment                                    |

---

# 20. Common Beginner Mistakes

## Mistake 1: Using `Positioned` outside `Stack`

Wrong:

```dart
Column(
  children: const [
    Positioned(
      top: 10,
      child: Text('Hello'),
    ),
  ],
)
```

Correct:

```dart
Stack(
  children: const [
    Positioned(
      top: 10,
      child: Text('Hello'),
    ),
  ],
)
```

---

## Mistake 2: Row overflow

Wrong:

```dart
Row(
  children: const [
    Text('Very long text that has no space to fit'),
    Icon(Icons.arrow_forward),
  ],
)
```

Correct:

```dart
Row(
  children: const [
    Expanded(
      child: Text(
        'Very long text that has no space to fit',
        overflow: TextOverflow.ellipsis,
      ),
    ),
    Icon(Icons.arrow_forward),
  ],
)
```

---

## Mistake 3: Using `Expanded` outside Row/Column/Flex

Wrong:

```dart
Scaffold(
  body: Expanded(
    child: Text('Wrong'),
  ),
)
```

Correct:

```dart
Column(
  children: const [
    Expanded(
      child: Text('Correct'),
    ),
  ],
)
```

---

## Mistake 4: Using `Row` for chips that should wrap

Wrong:

```dart
Row(
  children: const [
    Chip(label: Text('Flutter')),
    Chip(label: Text('Firebase')),
    Chip(label: Text('Provider')),
    Chip(label: Text('REST API')),
  ],
)
```

Correct:

```dart
Wrap(
  spacing: 8,
  runSpacing: 8,
  children: const [
    Chip(label: Text('Flutter')),
    Chip(label: Text('Firebase')),
    Chip(label: Text('Provider')),
    Chip(label: Text('REST API')),
  ],
)
```

---

# 21. Best Practices

```txt
Use Row for horizontal layout.
Use Column for vertical layout.
Use Expanded to fill remaining space.
Use Flexible when content should adapt but not force full space.
Use Spacer for flexible gaps.
Use Stack only when widgets must overlap.
Use Positioned only inside Stack.
Use Wrap for chips, tags, and responsive horizontal items.
Use Padding instead of Container when only spacing is needed.
Use Center for simple center alignment.
Use Align for custom alignment.
Use Flow only for advanced custom layouts.
```

---

# 22. Practice Tasks

## Task 1: Profile Header

Create a profile header using:

```txt
Column
CircleAvatar
Text
SizedBox
```

Layout:

```txt
Profile image
Name
Role
```

---

## Task 2: Product Row

Create a product row using:

```txt
Row
Expanded
Column
Icon
Text
```

Show:

```txt
Product image/icon
Product name
Description
Price
```

---

## Task 3: Offer Banner

Create a banner using:

```txt
Stack
Positioned
Container
Text
ElevatedButton
```

Show:

```txt
Background color
Offer title at top-left
Button at bottom-right
```

---

## Task 4: Skills Section

Create a skills section using:

```txt
Wrap
Chip
spacing
runSpacing
```

Skills:

```txt
Flutter
Dart
Firebase
REST API
Provider
GitHub
```

---

## Task 5: Spacing Practice

Create a UI using:

```txt
Padding
Center
Align
Spacer
SizedBox
```

Observe the difference between fixed space and flexible space.

---

# 23. Final Summary

The most important layout widgets are:

```txt
Row      → horizontal
Column   → vertical
Stack    → overlap
Wrap     → responsive multi-line layout
Padding  → spacing around child
Center   → center child
Align    → custom child position
Expanded → fill available space
Flexible → flexible but not forced
Spacer   → flexible empty space
```

A strong Flutter developer should understand this rule:

```txt
Use Row/Column for normal layout.
Use Stack/Positioned for overlap.
Use Expanded/Flexible/Spacer for space management.
Use Wrap for responsive chips/tags.
Use Padding/Center/Align for positioning and spacing.
```

[1]: https://docs.flutter.dev/ui/layout "Layouts in Flutter"
[2]: https://api.flutter.dev/flutter/widgets/Row-class.html "Row class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/widgets/Column-class.html "Column class - widgets library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/Expanded-class.html "Expanded class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/Flexible-class.html "Flexible class - widgets library - Dart API"
[6]: https://docs.flutter.dev/ui/layout/constraints "Understanding constraints"
[7]: https://api.flutter.dev/flutter/widgets/Spacer-class.html "Spacer class - widgets library - Dart API"
[8]: https://api.flutter.dev/flutter/widgets/Stack-class.html "Stack class - widgets library - Dart API"
[9]: https://api.flutter.dev/flutter/widgets/Positioned-class.html "Positioned class - widgets library - Dart API"
[10]: https://api.flutter.dev/flutter/widgets/Wrap-class.html "Wrap class - widgets library - Dart API"
[11]: https://api.flutter.dev/flutter/widgets/Flow-class.html "Flow class - widgets library - Dart API"
[12]: https://api.flutter.dev/flutter/widgets/Padding-class.html "Padding class - widgets library - Dart API"
[13]: https://api.flutter.dev/flutter/widgets/Center-class.html "Center class - widgets library - Dart API"
[14]: https://api.flutter.dev/flutter/widgets/Align-class.html "Align class - widgets library - Dart API"

---

⬅️ [Previous: Module 09](../09-BasicWidgets/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 11](../11-Contraints/Readme.md) ➡️
