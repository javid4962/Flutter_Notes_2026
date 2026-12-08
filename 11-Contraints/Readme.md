# Flutter Constraints and Sizing Widgets

## Topics Covered

```txt
"Constraints go down, sizes go up"
BoxConstraints
ConstrainedBox
AspectRatio
IntrinsicHeight
FractionallySizedBox
```

---

# 1. Introduction

Flutter layout is based on a very important rule:

```txt
Constraints go down.
Sizes go up.
Parent sets position.
```

This means a parent widget gives size limits to its child, the child chooses a size within those limits, and then the parent decides where to place that child. Flutter’s official constraint guide explains this as the core rule for understanding Flutter layout. ([Flutter Documentation][1])

---

# 2. “Constraints Go Down, Sizes Go Up”

## Simple Meaning

Flutter layout works like this:

```mermaid
sequenceDiagram
    participant Parent as Parent Widget (e.g., Center)
    participant Child as Child Widget (e.g., Container 100x100)
    Parent->>Child: 1. Constraints go DOWN (minW..maxW, minH..maxH)
    Child-->>Parent: 2. Chosen Size goes UP (width: 100, height: 100)
    Note over Parent: 3. Parent sets Child Position (x, y)
```

Example:

```dart
Center(
  child: Container(
    width: 100,
    height: 100,
    color: Colors.blue,
  ),
)
```

Flow:

```txt
Center tells Container:
"You can be at most this much width and height."

Container says:
"I want to be 100 x 100."

Center says:
"Okay, I will place you in the center."
```

---

## Real-Life Analogy

Imagine a teacher gives a student a drawing box.

```txt
Teacher says:
"Draw inside this box only."

Student draws inside that limit.

Teacher places the drawing on the board.
```

In Flutter:

```txt
Teacher = parent widget
Drawing box = constraints
Student drawing = child size
Board placement = parent positioning
```

---

# 3. What are Constraints?

Constraints are size rules given by a parent to a child.

They tell the child:

```txt
Minimum width
Maximum width
Minimum height
Maximum height
```

Flutter uses `BoxConstraints` for box layout. Official docs describe `BoxConstraints` as immutable layout constraints for `RenderBox` layout, where a valid size must satisfy min and max width/height limits. ([Flutter API Docs][2])

---

# 4. `BoxConstraints`

## What is `BoxConstraints`?

`BoxConstraints` defines the minimum and maximum size a widget can have.

It contains:

```dart
BoxConstraints(
  minWidth: 0,
  maxWidth: 300,
  minHeight: 0,
  maxHeight: 500,
)
```

Meaning:

```txt
Width can be from 0 to 300.
Height can be from 0 to 500.
```

A size is valid only when it follows this rule:

```txt
minWidth <= width <= maxWidth
minHeight <= height <= maxHeight
```

Flutter’s API documentation states these same conditions for a size to respect `BoxConstraints`. ([Flutter API Docs][2])

---

## Common Types of Constraints

### 1. Tight Constraints

Tight constraints force a widget to have an exact size.

Example:

```txt
width must be 100
height must be 50
```

```dart
BoxConstraints.tight(
  const Size(100, 50),
)
```

Flutter’s `BoxConstraints.tight` creates constraints where min and max width are equal, and min and max height are equal. ([Flutter API Docs][3])

---

### 2. Loose Constraints

Loose constraints allow the child to be smaller than the maximum size (`minWidth = 0`, `minHeight = 0`).

```dart
BoxConstraints.loose(const Size(300, 200))
// Same as: BoxConstraints(minWidth: 0, maxWidth: 300, minHeight: 0, maxHeight: 200)
```

### 3. Bounded Constraints

Bounded means the max size is finite (`maxWidth < double.infinity`).

```dart
const BoxConstraints(maxWidth: 300, maxHeight: 500)
```

### 4. Unbounded Constraints

Unbounded means the maximum size is `double.infinity`. This happens inside `ListView`, `SingleChildScrollView`, or along the main axis of `Row`/`Column`.

```dart
const BoxConstraints(maxHeight: double.infinity)
```

### 5. Other Useful `BoxConstraints` Constructors

```dart
BoxConstraints.tightFor(width: 200)       // Exact width 200, loose height
BoxConstraints.expand(height: 120)        // Exact height 120, fills all available width
```

---

# 5. Why Constraints Matter

Many Flutter layout errors happen because of constraints.

Common problems:

```txt
RenderFlex overflowed
BoxConstraints forces an infinite width
Vertical viewport was given unbounded height
Incorrect use of Expanded
TextField taking infinite width
Image not sizing properly
```

A strong Flutter developer must understand constraints because layout bugs are usually constraint problems.

---

# 6. Simple Constraint Example

```dart
Container(
  width: 300,
  height: 200,
  color: Colors.orange,
  child: Container(
    width: 100,
    height: 100,
    color: Colors.blue,
  ),
)
```

The outer container gives space to the inner container.

But the child cannot simply choose any size it wants. It must follow the parent’s constraints.

---

# 7. `ConstrainedBox`

## What is `ConstrainedBox`?

`ConstrainedBox` adds extra constraints to its child.

Simple meaning:

```txt
ConstrainedBox = give min/max size rules to child
```

Flutter’s API describes `ConstrainedBox` as a widget that imposes additional constraints on its child. ([Flutter API Docs][4])

---

## Basic Example

```dart
ConstrainedBox(
  constraints: const BoxConstraints(
    minWidth: 200,
    minHeight: 100,
  ),
  child: Container(
    color: Colors.blue,
    child: const Text('Hello'),
  ),
)
```

Meaning:

```txt
The child must be at least 200 wide and 100 high.
```

---

## Example: Minimum Button Width

```dart
ConstrainedBox(
  constraints: const BoxConstraints(
    minWidth: 200,
    minHeight: 50,
  ),
  child: ElevatedButton(
    onPressed: () {},
    child: const Text('Login'),
  ),
)
```

Output idea:

```txt
Button will not become smaller than 200 x 50.
```

---

## Example: Maximum Width Card

```dart
Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: 400,
    ),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'This card will not become wider than 400 pixels.',
        ),
      ),
    ),
  ),
)
```

Useful for:

```txt
Tablet layouts
Web layouts
Login forms
Profile cards
Responsive forms
```

---

## Important Point

`ConstrainedBox` does not always force the final size if the parent gives stricter constraints.

Example:

```txt
Parent says max width is 150.
ConstrainedBox says min width is 300.
Parent wins because parent constraints are stronger.
```

Flutter layout always starts from the parent.

---

# 8. `ConstrainedBox` Use Cases

Use `ConstrainedBox` when you want:

```txt
Minimum button size
Maximum form width
Minimum card height
Responsive web/mobile layout
Prevent widgets from becoming too small or too large
```

---

# 9. `AspectRatio`

## What is `AspectRatio`?

`AspectRatio` tries to size its child using a fixed width-to-height ratio.

Simple meaning:

```txt
AspectRatio = keep width and height in a fixed proportion
```

Flutter’s API says `AspectRatio` attempts to size the child to a specific aspect ratio, expressed as width divided by height. For example, `16 / 9` means a 16:9 width-to-height ratio. ([Flutter API Docs][5])

---

## Basic Syntax

```dart
AspectRatio(
  aspectRatio: 16 / 9,
  child: Container(
    color: Colors.blue,
  ),
)
```

Meaning:

```txt
Width : Height = 16 : 9
```

---

## Common Aspect Ratios

| Ratio    |      Value | Common Use                |
| -------- | ---------: | ------------------------- |
| `1 / 1`  |      `1.0` | Square image/profile card |
| `16 / 9` | `1.777...` | Video, banner             |
| `4 / 3`  | `1.333...` | Old-style image/card      |
| `3 / 2`  |      `1.5` | Product image             |
| `9 / 16` |   `0.5625` | Vertical story/video      |

---

## Example: Video Box

```dart
AspectRatio(
  aspectRatio: 16 / 9,
  child: Container(
    color: Colors.black,
    child: const Center(
      child: Icon(
        Icons.play_circle,
        color: Colors.white,
        size: 60,
      ),
    ),
  ),
)
```

This keeps the video box proportional on different screen sizes.

---

## Example: Product Image

```dart
Card(
  child: Column(
    children: [
      AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.asset(
          'assets/images/product.png',
          fit: BoxFit.cover,
        ),
      ),
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Product Name'),
      ),
    ],
  ),
)
```

This is useful because product images look consistent even on different devices.

---

## When to Use `AspectRatio`

Use it for:

```txt
Videos
Product images
Banners
Cards
Thumbnails
Media previews
Image grids
```

---

# 10. `IntrinsicHeight`

## What is `IntrinsicHeight`?

`IntrinsicHeight` sizes its child to the child’s intrinsic height.

Simple meaning:

```txt
IntrinsicHeight = measure natural height first, then layout
```

Flutter’s API says `IntrinsicHeight` sizes its child to the child’s intrinsic height and can make all children in a `Row` as tall as the tallest child. However, it is relatively expensive because it adds a speculative layout pass before final layout. ([Flutter API Docs][6])

---

## Basic Example

```dart
IntrinsicHeight(
  child: Row(
    children: [
      Container(
        width: 100,
        color: Colors.blue,
        child: const Text('Short'),
      ),
      Container(
        width: 100,
        color: Colors.orange,
        child: const Text(
          'This is a longer text\nwith multiple lines',
        ),
      ),
    ],
  ),
)
```

Without `IntrinsicHeight`, children in a `Row` may not automatically match height visually.

With `IntrinsicHeight`, the row can make children match the height of the tallest child.

---

## Practical Example: Vertical Divider in Row

A common use case is making a `VerticalDivider` stretch to match row height.

```dart
IntrinsicHeight(
  child: Row(
    children: const [
      Expanded(
        child: Text(
          'Left side content\nwith two lines',
        ),
      ),
      VerticalDivider(
        thickness: 1,
        color: Colors.grey,
      ),
      Expanded(
        child: Text(
          'Right side',
        ),
      ),
    ],
  ),
)
```

Without `IntrinsicHeight`, the `VerticalDivider` may not get the expected height.

---

## Important Performance Warning

`IntrinsicHeight` is expensive compared to normal layout widgets. Flutter’s API documentation warns that it adds an extra layout pass and can be costly in deep widget trees. ([Flutter API Docs][6])

So do not use it everywhere.

Use it only when needed.

---

## When to Use `IntrinsicHeight`

Use it when:

```txt
Children in a Row should match the tallest child
VerticalDivider needs full row height
You need natural content height
Normal Row/Column layout cannot solve the height issue
```

Avoid it in:

```txt
Large lists
ListView.builder with many items
Performance-sensitive screens
Deep nested widgets
```

---

# 11. `FractionallySizedBox`

## What is `FractionallySizedBox`?

`FractionallySizedBox` sizes its child to a fraction of the available space.

Simple meaning:

```txt
FractionallySizedBox = child size based on parent percentage
```

Flutter’s API describes it as a widget that sizes its child to a fraction of the total available space. ([Flutter API Docs][7])

---

## Basic Example

```dart
FractionallySizedBox(
  widthFactor: 0.5,
  child: Container(
    height: 50,
    color: Colors.blue,
  ),
)
```

Meaning:

```txt
Child width = 50% of available parent width
```

---

## Width and Height Factor

```dart
FractionallySizedBox(
  widthFactor: 0.8,
  heightFactor: 0.3,
  child: Container(
    color: Colors.green,
  ),
)
```

Meaning:

```txt
Width = 80% of parent width
Height = 30% of parent height
```

If `widthFactor` is non-null, Flutter gives the child a tight width constraint based on the incoming max width multiplied by the factor. ([Flutter API Docs][8])

---

## Example: Responsive Login Button

```dart
FractionallySizedBox(
  widthFactor: 0.8,
  child: ElevatedButton(
    onPressed: () {},
    child: const Text('Login'),
  ),
)
```

Meaning:

```txt
Button takes 80% of parent width.
```

Useful because the button adapts to screen width.

---

## Example: Bottom Sheet Width

```dart
Center(
  child: FractionallySizedBox(
    widthFactor: 0.9,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Payment Summary'),
            SizedBox(height: 10),
            Text('Total: ₹499'),
          ],
        ),
      ),
    ),
  ),
)
```

The card takes 90% of the available width.

---

## Alignment in `FractionallySizedBox`

By default, the child is centered.

```dart
FractionallySizedBox(
  alignment: Alignment.centerLeft,
  widthFactor: 0.5,
  child: Container(
    height: 40,
    color: Colors.orange,
  ),
)
```

Meaning:

```txt
Child takes 50% width and aligns to the left.
```

`FractionallySizedBox` has an `alignment` property that controls how the child is positioned. ([Flutter API Docs][9])

---

# 11.5 `UnconstrainedBox`, `LimitedBox`, `OverflowBox`, and `IntrinsicWidth`

### `UnconstrainedBox`

Removes parent constraints so a child can render at its natural size (note: if the child exceeds parent bounds, Flutter shows a yellow/black overflow warning unless clipped).

```dart
Container(
  width: 200,
  height: 200,
  color: Colors.grey.shade300,
  child: UnconstrainedBox(
    child: Container(width: 80, height: 80, color: Colors.blue), // Renders 80x80 instead of 200x200
  ),
)
```

### `LimitedBox`

Applies `maxWidth` / `maxHeight` **only when the parent gives unbounded constraints** (such as inside `ListView`).

```dart
ListView(
  children: [
    LimitedBox(
      maxHeight: 140,
      child: Container(color: Colors.teal), // Safely gets 140px height instead of crashing!
    ),
  ],
)
```

### `OverflowBox`

Allows its child to overflow the parent's `BoxConstraints` intentionally without throwing an overflow error:

```dart
SizedBox(
  width: 100,
  height: 100,
  child: OverflowBox(
    maxWidth: 160,
    maxHeight: 160,
    child: Container(width: 150, height: 150, color: Colors.orange.withValues(alpha: 0.5)),
  ),
)
```

### `IntrinsicWidth`

Sizes a `Column`'s width to match its widest child (useful when all buttons in a narrow menu should share the widest button's width):

```dart
IntrinsicWidth(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElevatedButton(onPressed: () {}, child: const Text('Save')),
      ElevatedButton(onPressed: () {}, child: const Text('Save and Continue')),
    ],
  ),
)
```

---

# 12. `FractionallySizedBox` vs `Expanded`

| Feature      | `FractionallySizedBox`       | `Expanded`                    |
| ------------ | ---------------------------- | ----------------------------- |
| Based on     | Percentage of parent size    | Remaining space in Row/Column |
| Works inside | Many parent layouts          | Only Row, Column, Flex        |
| Example      | 80% screen width button      | Fill remaining row width      |
| Best for     | Responsive percentage sizing | Flex layouts                  |

Example:

```dart
FractionallySizedBox(widthFactor: 0.8)
```

means:

```txt
Use 80% of available width.
```

Example:

```dart
Expanded(child: Text('Hello'))
```

means:

```txt
Take remaining flex space.
```

---

# 13. Combined Example: Constraint Demo App

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const ConstraintDemoApp());
}

class ConstraintDemoApp extends StatelessWidget {
  const ConstraintDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ConstraintDemoScreen(),
    );
  }
}

class ConstraintDemoScreen extends StatelessWidget {
  const ConstraintDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Constraints Demo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: double.infinity,
                minHeight: 80,
              ),
              child: Container(
                color: Colors.blue,
                alignment: Alignment.center,
                child: const Text(
                  'ConstrainedBox: minimum height 80',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 20),

            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(
                    Icons.play_circle,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            FractionallySizedBox(
              widthFactor: 0.8,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('80% Width Button'),
              ),
            ),

            const SizedBox(height: 20),

            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.orange.shade100,
                      padding: const EdgeInsets.all(12),
                      child: const Text(
                        'Left side\nwith more content\nand more height',
                      ),
                    ),
                  ),
                  const VerticalDivider(
                    thickness: 2,
                    color: Colors.grey,
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.greenAccent,
                      padding: const EdgeInsets.all(12),
                      child: const Text('Right side'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

# 14. Code Explanation

## `ConstrainedBox`

```dart
ConstrainedBox(
  constraints: BoxConstraints(
    minWidth: double.infinity,
    minHeight: 80,
  ),
)
```

This makes the child take full available width and at least 80 height.

---

## `AspectRatio`

```dart
AspectRatio(
  aspectRatio: 16 / 9,
)
```

This creates a video-like rectangle.

---

## `FractionallySizedBox`

```dart
FractionallySizedBox(
  widthFactor: 0.8,
)
```

This makes the button 80% of the parent width.

---

## `IntrinsicHeight`

```dart
IntrinsicHeight(
  child: Row(...),
)
```

This helps the `VerticalDivider` match the height of the row content.

---

# 15. Common Beginner Mistakes

## Mistake 1: Thinking Child Controls Everything

Wrong thinking:

```txt
I gave Container width 500, so it must become 500.
```

Correct thinking:

```txt
The parent must allow 500.
A child cannot break parent constraints normally.
```

Example:

```dart
Center(
  child: Container(
    width: 500,
    height: 100,
    color: Colors.red,
  ),
)
```

On a phone screen smaller than 500 width, the container cannot exceed the available constraints.

---

## Mistake 2: Using `IntrinsicHeight` Everywhere

Bad:

```dart
ListView.builder(
  itemBuilder: (context, index) {
    return IntrinsicHeight(
      child: Row(...),
    );
  },
)
```

Why bad?

```txt
IntrinsicHeight can be expensive.
Using it many times in long lists can hurt performance.
```

Better:

```txt
Use fixed heights, Expanded, Align, or normal layout when possible.
```

---

## Mistake 3: Using `AspectRatio` Without Bounded Constraints

`AspectRatio` needs meaningful constraints from its parent.

Problem cases may happen when the parent gives unlimited width or height.

Better:

```dart
SizedBox(
  width: 300,
  child: AspectRatio(
    aspectRatio: 16 / 9,
    child: Container(color: Colors.blue),
  ),
)
```

or place it in a normal bounded layout.

---

## Mistake 4: Confusing `ConstrainedBox` and `SizedBox`

| Widget           | Use                               |
| ---------------- | --------------------------------- |
| `SizedBox`       | Exact width/height or empty space |
| `ConstrainedBox` | Min/max width/height rules        |

Example:

```dart
SizedBox(
  width: 200,
  height: 50,
  child: ElevatedButton(...),
)
```

This gives exact size.

```dart
ConstrainedBox(
  constraints: const BoxConstraints(
    minWidth: 200,
    minHeight: 50,
  ),
  child: ElevatedButton(...),
)
```

This gives minimum size.

---

## Mistake 5: Using `FractionallySizedBox` Without Available Parent Size

`FractionallySizedBox` calculates size based on available parent space.

If the parent has unclear or unbounded constraints, the result may not be what you expect.

Better:

```dart
SizedBox(
  width: 300,
  height: 200,
  child: FractionallySizedBox(
    widthFactor: 0.5,
    heightFactor: 0.5,
    child: Container(color: Colors.red),
  ),
)
```

---

# 16. Best Practices

```txt
Use BoxConstraints to understand min/max sizing rules.
Use ConstrainedBox for min/max size control.
Use AspectRatio for media, images, videos, and consistent cards.
Use IntrinsicHeight only when natural height is really needed.
Use FractionallySizedBox for percentage-based responsive sizing.
Avoid expensive intrinsic layout in large lists.
Always remember: parent constraints control child possibilities.
```

---

# 17. Quick Comparison Table

| Concept / Widget       | Main Purpose                            |
| ---------------------- | --------------------------------------- |
| Constraints go down    | Parent sends size rules to child        |
| Sizes go up            | Child chooses size and reports back     |
| Parent sets position   | Parent places child after size is known |
| `BoxConstraints`       | Defines min/max width and height        |
| `ConstrainedBox`       | Adds constraints to child               |
| `AspectRatio`          | Keeps width/height ratio                |
| `IntrinsicHeight`      | Sizes child based on natural height     |
| `FractionallySizedBox` | Sizes child using percentage of parent  |

---

# 18. Practice Tasks

## Task 1: Minimum Button Size

Create a button using `ConstrainedBox`.

Requirements:

```txt
Minimum width: 220
Minimum height: 55
Text: Register
```

---

## Task 2: Video Card

Create a video preview using `AspectRatio`.

Requirements:

```txt
Aspect ratio: 16 / 9
Black background
Play icon in center
```

---

## Task 3: Responsive Login Form

Create a login form where the form width is 85% of the screen using `FractionallySizedBox`.

Fields:

```txt
Email
Password
Login button
```

---

## Task 4: Equal Height Row

Create a row with two cards.

One card has short text.

One card has long text.

Use `IntrinsicHeight` to make both cards visually equal height.

---

## Task 5: Constraint Experiment

Create this:

```dart
Center(
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 200,
      maxWidth: 300,
      minHeight: 100,
      maxHeight: 150,
    ),
    child: Container(
      color: Colors.blue,
      child: Text('Test Constraints'),
    ),
  ),
)
```

Change min and max values and observe the output.

---

# 19. Final Summary

The most important Flutter layout rule is:

```txt
Constraints go down.
Sizes go up.
Parent sets position.
```

Meaning:

```txt
Parent tells child the allowed size.
Child chooses size inside that range.
Parent places child.
```

Use this decision guide:

```txt
Need min/max size?
Use ConstrainedBox.

Need fixed ratio like video/image?
Use AspectRatio.

Need percentage of parent size?
Use FractionallySizedBox.

Need natural equal height?
Use IntrinsicHeight carefully.

Need to understand layout error?
Check BoxConstraints.
```

Once you understand constraints clearly, layout widgets like `Row`, `Column`, `Expanded`, `Flexible`, `Stack`, `Container`, and `SizedBox` become much easier to debug and use professionally.

---

# Quick Check & Interview Questions

<details>
<summary>1. Why does Container(width: 100, height: 100) fill the entire screen when placed directly as Scaffold.body (without Center)?</summary>

Wait: `Scaffold.body` passes **loose** constraints (`0..screenWidth`), whereas placing it directly as `MaterialApp.home` / `SizedBox.expand` child passes **tight** constraints (`minWidth == maxWidth == screenWidth`), forcing the child to fill the screen regardless of `width: 100`. Wrapping with `Center` relaxes tight constraints into loose ones so the child's own `100x100` wins.

</details>

<details>
<summary>2. Why does putting an unexpanded ListView inside a Column throw "Vertical viewport was given unbounded height"?</summary>

`Column` gives its non-flex children **unbounded** (`maxHeight = infinity`) constraints along the vertical axis, and `ListView` wants to expand to fit all available viewport height. Wrapping `ListView` in `Expanded` (or giving it a fixed `SizedBox` height) provides bounded height constraints.

</details>

[1]: https://docs.flutter.dev/ui/layout/constraints "Understanding constraints"
[2]: https://api.flutter.dev/flutter/rendering/BoxConstraints-class.html "BoxConstraints class - rendering library - Dart API"
[3]: https://api.flutter.dev/flutter/rendering/BoxConstraints/BoxConstraints.tight.html "BoxConstraints.tight constructor - rendering library"
[4]: https://api.flutter.dev/flutter/widgets/ConstrainedBox/constraints.html "constraints property - ConstrainedBox class - widgets library"
[5]: https://api.flutter.dev/flutter/widgets/AspectRatio-class.html "AspectRatio class - widgets library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/IntrinsicHeight-class.html "IntrinsicHeight class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/widgets/FractionallySizedBox-class.html "FractionallySizedBox class - widgets library - Dart API"
[8]: https://api.flutter.dev/flutter/widgets/FractionallySizedBox/widthFactor.html "widthFactor property - FractionallySizedBox class"
[9]: https://api.flutter.dev/flutter/widgets/FractionallySizedBox/alignment.html "alignment property - FractionallySizedBox class"

---

⬅️ [Previous: Module 10](../10-LayoutWidgets/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 12](../12-Lists&Grids/Readme.md) ➡️
