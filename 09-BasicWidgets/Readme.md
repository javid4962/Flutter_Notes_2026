# Basic Flutter UI Widgets

## Topics Covered

```txt
Text
RichText
Image
Icon
Container
SizedBox
Card
CircleAvatar
Divider
ListTile
```

---

# 1. Introduction

Flutter UI is built by composing widgets. Text, images, icons, layout spacing, cards, profile avatars, dividers, and list rows are all widgets. Flutter’s widget catalog groups these kinds of widgets into categories such as text widgets, image/icon widgets, layout widgets, and Material components. ([Flutter Documentation][1])

Basic example:

```dart
Column(
  children: const [
    Text('Hello Flutter'),
    Icon(Icons.home),
    SizedBox(height: 20),
  ],
)
```

Here:

```txt
Text      → displays text
Icon      → displays icon
SizedBox  → creates space
Column    → arranges widgets vertically
```

---

# 2. `Text` Widget

## What is `Text`?

`Text` is used to display a single-style text in Flutter. It is one of the most commonly used widgets for labels, headings, descriptions, prices, names, and messages. Flutter’s `Text` widget supports styling, overflow handling, max lines, soft wrapping, and rich text through `Text.rich`. ([Flutter API Docs][2])

---

## Basic Example

```dart
const Text('Hello Flutter')
```

---

## Styled Text Example

```dart
const Text(
  'Welcome to Flutter',
  style: TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.blue,
  ),
)
```

---

## Important Properties

```dart
Text(
  'Flutter Development',
  style: TextStyle(fontSize: 24),
  textAlign: TextAlign.center,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
)
```

| Property    | Use                            |
| ----------- | ------------------------------ |
| `style`     | Text color, size, weight, font |
| `textAlign` | Align text left, right, center |
| `maxLines`  | Limit number of lines          |
| `overflow`  | Control overflow behavior      |
| `softWrap`  | Allow/prevent wrapping         |

---

## Example: Product Price

```dart
const Text(
  '₹499',
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Colors.green,
  ),
)
```

---

## When to Use `Text`

Use `Text` when the full text has one main style.

Examples:

```txt
Product name
Price
Title
Description
Button label
Profile name
Error message
```

---

# 3. `RichText` Widget

## What is `RichText`?

`RichText` is used when one paragraph needs multiple text styles. Flutter’s API describes `RichText` as a paragraph of rich text where the text is represented by a tree of `TextSpan` objects, and each `TextSpan` can have its own style. ([Flutter API Docs][3])

---

## Basic Example

```dart
RichText(
  text: const TextSpan(
    text: 'Hello ',
    style: TextStyle(
      color: Colors.black,
      fontSize: 22,
    ),
    children: [
      TextSpan(
        text: 'Flutter',
        style: TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
)
```

Output idea:

```txt
Hello Flutter
```

Here, `Hello` is black and `Flutter` is blue/bold.

---

## `Text` vs `RichText`

| `Text`               | `RichText`                        |
| -------------------- | --------------------------------- |
| One main style       | Multiple styles in same paragraph |
| Simple and common    | More flexible                     |
| Easier syntax        | Uses `TextSpan`                   |
| Best for normal text | Best for mixed-style text         |

---

## Better Alternative: `Text.rich`

For many cases, `Text.rich` is easier than direct `RichText`.

```dart
const Text.rich(
  TextSpan(
    text: 'Price: ',
    children: [
      TextSpan(
        text: '₹499',
        style: TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
)
```

---

## When to Use `RichText`

Use `RichText` when:

```txt
Part of text should be bold
Part of text should have different color
Terms and conditions text has clickable/highlighted words
Price has old price + new price
Profile text has label + value
```

Example:

```dart
const Text.rich(
  TextSpan(
    text: 'Status: ',
    style: TextStyle(color: Colors.black),
    children: [
      TextSpan(
        text: 'Active',
        style: TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
)
```

---

# 4. `Image` Widget

## What is `Image`?

`Image` is used to display images in Flutter. Flutter provides different constructors such as `Image.asset`, `Image.network`, `Image.file`, and `Image.memory` depending on where the image comes from. ([Flutter API Docs][4])

---

## Types of Images

| Constructor       | Use                       |
| ----------------- | ------------------------- |
| `Image.asset()`   | Image from project assets |
| `Image.network()` | Image from internet URL   |
| `Image.file()`    | Image from device file    |
| `Image.memory()`  | Image from bytes          |

---

## Asset Image Example

```dart
Image.asset(
  'assets/images/logo.png',
  width: 150,
  height: 150,
)
```

For this to work, declare the asset in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/images/
```

---

## Network Image Example

```dart
Image.network(
  'https://example.com/image.png',
  width: 200,
  height: 120,
  fit: BoxFit.cover,
)
```

---

## Important Properties

```dart
Image.asset(
  'assets/images/food.png',
  width: 200,
  height: 150,
  fit: BoxFit.cover,
)
```

| Property    | Use                       |
| ----------- | ------------------------- |
| `width`     | Image width               |
| `height`    | Image height              |
| `fit`       | How image fits inside box |
| `alignment` | Image alignment           |
| `color`     | Apply color tint          |

---

## Common `BoxFit` Values

| Value              | Meaning                                |
| ------------------ | -------------------------------------- |
| `BoxFit.cover`     | Fill box, may crop                     |
| `BoxFit.contain`   | Show full image, may leave empty space |
| `BoxFit.fill`      | Stretch image                          |
| `BoxFit.fitWidth`  | Fit based on width                     |
| `BoxFit.fitHeight` | Fit based on height                    |

---

## When to Use `Image`

Use `Image` for:

```txt
Product images
Profile pictures
Banners
Logos
Food images
Onboarding illustrations
```

---

# 5. `Icon` Widget

## What is `Icon`?

`Icon` displays a graphical symbol from an icon font, commonly Material icons in Flutter apps. Flutter’s icon examples show using icons with different sizes, colors, and accessibility labels. ([Flutter API Docs][5])

---

## Basic Example

```dart
const Icon(Icons.home)
```

---

## Styled Icon Example

```dart
const Icon(
  Icons.favorite,
  color: Colors.red,
  size: 40,
)
```

---

## Important Properties

| Property        | Use                 |
| --------------- | ------------------- |
| `icon`          | Which icon to show  |
| `size`          | Icon size           |
| `color`         | Icon color          |
| `semanticLabel` | Accessibility label |

---

## Example: Rating Icon

```dart
const Row(
  children: [
    Icon(Icons.star, color: Colors.orange, size: 20),
    SizedBox(width: 4),
    Text('4.8'),
  ],
)
```

---

## When to Use `Icon`

Use `Icon` for:

```txt
Menu icon
Search icon
Cart icon
Profile icon
Favorite icon
Rating star
Delete/edit buttons
```

---

# 6. `Container` Widget

## What is `Container`?

`Container` is a convenience widget that combines common painting, positioning, and sizing features. It can apply width, height, padding, margin, alignment, color, decoration, and child layout behavior. ([Flutter API Docs][6])

---

## Basic Example

```dart
Container(
  width: 200,
  height: 100,
  color: Colors.blue,
)
```

---

## Container with Child

```dart
Container(
  padding: const EdgeInsets.all(16),
  margin: const EdgeInsets.all(12),
  color: Colors.blue,
  child: const Text(
    'Hello Container',
    style: TextStyle(color: Colors.white),
  ),
)
```

---

## Container with Decoration

```dart
Container(
  width: 200,
  height: 100,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(
        blurRadius: 8,
        offset: Offset(2, 4),
        color: Colors.black26,
      ),
    ],
  ),
  child: const Text(
    'Card Box',
    style: TextStyle(color: Colors.white),
  ),
)
```

---

## Important Properties

| Property     | Use                              |
| ------------ | -------------------------------- |
| `width`      | Width of container               |
| `height`     | Height of container              |
| `padding`    | Space inside container           |
| `margin`     | Space outside container          |
| `alignment`  | Child alignment                  |
| `color`      | Background color                 |
| `decoration` | Border, radius, shadow, gradient |
| `child`      | Widget inside container          |

---

## Important Rule

Do not use both `color` and `decoration.color` together.

Wrong:

```dart
Container(
  color: Colors.blue,
  decoration: BoxDecoration(
    color: Colors.red,
  ),
)
```

Correct:

```dart
Container(
  decoration: BoxDecoration(
    color: Colors.red,
  ),
)
```

---

## When to Use `Container`

Use `Container` when you need:

```txt
Background color
Padding
Margin
Border radius
Border
Shadow
Fixed width/height
Gradient background
Alignment
```

---

# 7. `SizedBox` Widget

## What is `SizedBox`?

`SizedBox` is a box with a specified size. It is commonly used to create fixed spacing or force a child to a fixed width and height. ([Flutter API Docs][7])

---

## Use as Space

```dart
const SizedBox(height: 20)
```

This creates vertical space.

```dart
const SizedBox(width: 12)
```

This creates horizontal space.

---

## Use with Child

```dart
SizedBox(
  width: 200,
  height: 50,
  child: ElevatedButton(
    onPressed: () {},
    child: const Text('Login'),
  ),
)
```

This makes the button 200 width and 50 height.

---

## `SizedBox` vs `Container`

| `SizedBox`              | `Container`                                  |
| ----------------------- | -------------------------------------------- |
| Mainly for size/spacing | For size, color, decoration, padding, margin |
| Lightweight             | More flexible                                |
| Good for empty space    | Good for styled boxes                        |
| No decoration           | Supports decoration                          |

---

## When to Use `SizedBox`

Use `SizedBox` for:

```txt
Vertical spacing
Horizontal spacing
Fixed button size
Fixed image box
Empty placeholder
```

Example:

```dart
Column(
  children: const [
    Text('Email'),
    SizedBox(height: 10),
    Text('Password'),
  ],
)
```

---

# 8. `Card` Widget

## What is `Card`?

`Card` is a Material Design panel with rounded corners and elevation shadow. It is commonly used to group related information such as products, meals, contacts, albums, or locations. ([Flutter API Docs][8])

---

## Basic Example

```dart
const Card(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('This is a card'),
  ),
)
```

---

## Product Card Example

```dart
Card(
  elevation: 4,
  margin: const EdgeInsets.all(12),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: const [
        Icon(Icons.fastfood, size: 40),
        SizedBox(width: 16),
        Text(
          'Chicken Biryani',
          style: TextStyle(fontSize: 20),
        ),
      ],
    ),
  ),
)
```

---

## Important Properties

| Property       | Use                 |
| -------------- | ------------------- |
| `child`        | Content inside card |
| `elevation`    | Shadow depth        |
| `margin`       | Space outside card  |
| `shape`        | Border radius/shape |
| `color`        | Background color    |
| `clipBehavior` | Clip child content  |

---

## When to Use `Card`

Use `Card` for:

```txt
Product item
Profile card
Course card
Doctor card
Food item card
Settings option card
Notification item
```

---

# 9. `CircleAvatar` Widget

## What is `CircleAvatar`?

`CircleAvatar` is a circular widget commonly used to represent a user. It can show a profile image, initials, icon, or background color. Flutter documentation says it is typically used with a user’s profile image or initials. ([Flutter API Docs][9])

---

## Basic Example

```dart
const CircleAvatar(
  child: Icon(Icons.person),
)
```

---

## Initials Example

```dart
const CircleAvatar(
  radius: 30,
  backgroundColor: Colors.blue,
  child: Text(
    'JV',
    style: TextStyle(color: Colors.white),
  ),
)
```

---

## Image Example

```dart
const CircleAvatar(
  radius: 40,
  backgroundImage: AssetImage('assets/images/profile.jpg'),
)
```

---

## Important Properties

| Property          | Use                      |
| ----------------- | ------------------------ |
| `radius`          | Avatar size              |
| `backgroundColor` | Background color         |
| `backgroundImage` | Image inside avatar      |
| `child`           | Icon/text inside avatar  |
| `foregroundImage` | Foreground profile image |

---

## When to Use `CircleAvatar`

Use `CircleAvatar` for:

```txt
Profile photo
User initials
Doctor image
Student profile
Chat user image
Contact list image
```

---

# 10. `Divider` Widget

## What is `Divider`?

`Divider` is a thin horizontal line with padding on either side. It is commonly used to separate content in lists, drawers, settings screens, and profile pages. Flutter also suggests `ListTile.divideTiles` for dividers between `ListTile` items. ([Flutter API Docs][10])

---

## Basic Example

```dart
const Divider()
```

---

## Styled Divider

```dart
const Divider(
  height: 30,
  thickness: 2,
  color: Colors.grey,
  indent: 20,
  endIndent: 20,
)
```

---

## Important Properties

| Property    | Use                  |
| ----------- | -------------------- |
| `height`    | Total vertical space |
| `thickness` | Line thickness       |
| `color`     | Divider color        |
| `indent`    | Left spacing         |
| `endIndent` | Right spacing        |

---

## When to Use `Divider`

Use `Divider` for:

```txt
Separating list items
Separating settings options
Section separation
Drawer menu separation
Profile details separation
```

Example:

```dart
Column(
  children: const [
    ListTile(title: Text('Profile')),
    Divider(),
    ListTile(title: Text('Settings')),
    Divider(),
    ListTile(title: Text('Logout')),
  ],
)
```

---

# 11. `ListTile` Widget

## What is `ListTile`?

`ListTile` is a fixed-height row that usually contains text and optional leading/trailing widgets such as icons, images, checkboxes, or buttons. It commonly supports `leading`, `title`, `subtitle`, and `trailing`. ([Flutter API Docs][11])

---

## Basic Example

```dart
const ListTile(
  leading: Icon(Icons.person),
  title: Text('Javid'),
  subtitle: Text('Flutter Developer'),
  trailing: Icon(Icons.arrow_forward_ios),
)
```

---

## Important Properties

| Property   | Use               |
| ---------- | ----------------- |
| `leading`  | Left-side widget  |
| `title`    | Main text         |
| `subtitle` | Secondary text    |
| `trailing` | Right-side widget |
| `onTap`    | Tap action        |
| `dense`    | Compact layout    |
| `selected` | Selected state    |

---

## Clickable ListTile

```dart
ListTile(
  leading: const Icon(Icons.settings),
  title: const Text('Settings'),
  trailing: const Icon(Icons.arrow_forward_ios),
  onTap: () {
    debugPrint('Settings clicked');
  },
)
```

---

## ListTile in ListView

```dart
ListView(
  children: const [
    ListTile(
      leading: Icon(Icons.home),
      title: Text('Home'),
    ),
    ListTile(
      leading: Icon(Icons.person),
      title: Text('Profile'),
    ),
    ListTile(
      leading: Icon(Icons.settings),
      title: Text('Settings'),
    ),
  ],
)
```

---

## When to Use `ListTile`

Use `ListTile` for:

```txt
Settings rows
Profile details
Menu items
Chat list rows
Contact list rows
Product list rows
Notification rows
Drawer options
```

---

# 12. Combined Example: Profile Card UI

This example uses:

```txt
Card
CircleAvatar
Text
Icon
SizedBox
Divider
ListTile
```

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const BasicWidgetsApp());
}

class BasicWidgetsApp extends StatelessWidget {
  const BasicWidgetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProfileScreen(),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Basic Widgets Demo'),
      ),
      body: Center(
        child: Card(
          elevation: 5,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue,
                  child: Text(
                    'JV',
                    style: TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Javid',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Flutter Developer',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                Divider(height: 30),
                ListTile(
                  leading: Icon(Icons.email),
                  title: Text('Email'),
                  subtitle: Text('javid@example.com'),
                ),
                ListTile(
                  leading: Icon(Icons.phone),
                  title: Text('Phone'),
                  subtitle: Text('+91 9876543210'),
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

# 13. Food Item Card Example

```dart
Card(
  elevation: 4,
  margin: const EdgeInsets.all(12),
  child: ListTile(
    leading: const CircleAvatar(
      backgroundColor: Colors.orange,
      child: Icon(Icons.fastfood, color: Colors.white),
    ),
    title: const Text(
      'Chicken Biryani',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    subtitle: const Text('Spicy Hyderabadi biryani'),
    trailing: const Text(
      '₹180',
      style: TextStyle(
        color: Colors.green,
        fontWeight: FontWeight.bold,
      ),
    ),
    onTap: () {
      debugPrint('Biryani clicked');
    },
  ),
)
```

---

# 14. Quick Comparison Table

| Widget         | Main Use                                          |
| -------------- | ------------------------------------------------- |
| `Text`         | Display simple text                               |
| `RichText`     | Display text with multiple styles                 |
| `Image`        | Display images                                    |
| `Icon`         | Display icons                                     |
| `Container`    | Styling, size, padding, margin, decoration        |
| `SizedBox`     | Fixed space or fixed size                         |
| `Card`         | Group related content with Material style         |
| `CircleAvatar` | Circular profile image/icon/initials              |
| `Divider`      | Separate content with a line                      |
| `ListTile`     | Standard row with leading/title/subtitle/trailing |

---

# 15. Common Beginner Mistakes

## Mistake 1: Using `Container` for only spacing

Not wrong, but unnecessary:

```dart
Container(height: 20)
```

Better:

```dart
const SizedBox(height: 20)
```

---

## Mistake 2: Forgetting asset declaration

Wrong:

```dart
Image.asset('assets/images/logo.png')
```

without declaring in `pubspec.yaml`.

Correct:

```yaml
flutter:
  assets:
    - assets/images/
```

---

## Mistake 3: Text overflow in small width

Problem:

```dart
const Text('Very very very long text')
```

Better:

```dart
const Text(
  'Very very very long text',
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
)
```

---

## Mistake 4: Putting too many widgets inside one `Container`

Better structure:

```dart
Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: const [
        Text('Title'),
        SizedBox(height: 8),
        Text('Description'),
      ],
    ),
  ),
)
```

Use different widgets for different jobs.

---

# 16. Best Practices

```txt
Use Text for normal text.
Use RichText only when part of the text needs different styling.
Use SizedBox for spacing.
Use Container for decoration and layout styling.
Use Card for grouped information.
Use CircleAvatar for profile images or initials.
Use Divider to separate sections.
Use ListTile for standard row items.
Use Image.asset for local images and Image.network for online images.
```

---

# 17. Practice Tasks

## Task 1: Profile UI

Create a profile card using:

```txt
Card
CircleAvatar
Text
Divider
ListTile
Icon
SizedBox
```

Fields:

```txt
Name
Role
Email
Phone
Location
```

---

## Task 2: Food List

Create a `ListView` of 5 food items using:

```txt
Card
ListTile
CircleAvatar
Icon
Text
```

Each item should show:

```txt
Food name
Description
Price
Food icon
```

---

## Task 3: Offer Text

Create this using `RichText`:

```txt
Special Offer: 50% OFF Today Only
```

Make:

```txt
Special Offer: black
50% OFF: red and bold
Today Only: green
```

---

## Task 4: Product Image Card

Create a product card using:

```txt
Image
Text
Container
Card
SizedBox
```

Show:

```txt
Product image
Product name
Price
Add to cart button
```

---

# 18. Final Summary

These widgets are the foundation of Flutter UI design:

```txt
Text        → show normal text
RichText    → show multi-style text
Image       → show image
Icon        → show symbol
Container   → design box/layout
SizedBox    → create space/fixed size
Card        → show grouped content
CircleAvatar→ show circular profile
Divider     → separate sections
ListTile    → create standard list row
```

A simple professional Flutter UI often combines them like this:

```dart
Card(
  child: ListTile(
    leading: CircleAvatar(
      child: Icon(Icons.person),
    ),
    title: Text('Javid'),
    subtitle: Text('Flutter Developer'),
    trailing: Icon(Icons.arrow_forward_ios),
  ),
)
```

This combination is commonly used in profile screens, settings screens, product lists, chat lists, doctor lists, and dashboard menus.

[1]: https://docs.flutter.dev/ui/widgets?utm_source=chatgpt.com "Widget catalog"
[2]: https://api.flutter.dev/flutter/widgets/Text-class.html?utm_source=chatgpt.com "Text class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/widgets/RichText-class.html?utm_source=chatgpt.com "RichText class - widgets library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/Image-class.html?utm_source=chatgpt.com "Image class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/material/Icons-class.html?utm_source=chatgpt.com "Icons class - material library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/Container-class.html?utm_source=chatgpt.com "Container class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/widgets/SizedBox-class.html?utm_source=chatgpt.com "SizedBox class - widgets library - Dart API"
[8]: https://api.flutter.dev/flutter/material/Card-class.html?utm_source=chatgpt.com "Card class - material library - Dart API"
[9]: https://api.flutter.dev/flutter/material/CircleAvatar-class.html?utm_source=chatgpt.com "CircleAvatar class - material library - Dart API"
[10]: https://api.flutter.dev/flutter/material/Divider-class.html?utm_source=chatgpt.com "Divider class - material library - Dart API"
[11]: https://api.flutter.dev/flutter/material/ListTile-class.html?utm_source=chatgpt.com "ListTile class - material library - Dart API"
