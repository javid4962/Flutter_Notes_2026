# Flutter Accessibility

## Topics Covered

```txt
Semantics widget
Screen readers
Contrast
Scalable text
Focus traversal
Tap target size
Accessibility testing
```

---

# 1. Introduction

Accessibility means making your app usable for everyone, including users who may have:

```txt
Low vision
Blindness
Color blindness
Motor difficulty
Temporary injury
Large text preference
Keyboard-only navigation need
Screen reader usage
```

In Flutter, accessibility mainly involves:

```txt
Meaningful semantic labels
Readable colors and contrast
Scalable text
Keyboard/focus support
Large enough tap targets
Correct widget roles
Screen reader testing
```

Flutter’s accessibility guide recommends testing with TalkBack on Android and VoiceOver on iOS, and says a screen reader should be able to describe all controls clearly when users tap them. It also recommends at least a 4.5:1 contrast ratio between text/controls and the background, except disabled components. ([Flutter][1])

---

# 2. What is the `Semantics` Widget?

## Simple Definition

`Semantics` is a widget that adds meaning to another widget for accessibility tools.

Simple meaning:

```txt
Semantics = extra information for screen readers
```

Flutter’s API describes `Semantics` as a widget that annotates the widget tree with the meaning of widgets. Assistive technologies, search engines, and semantic analysis tools use this information to understand the app. ([Flutter API Docs][2])

---

## Why Do We Need Semantics?

Some widgets are visually clear but not clear to screen readers.

Example:

```dart
IconButton(
  icon: const Icon(Icons.delete),
  onPressed: () {},
)
```

A sighted user can understand the trash icon. But a screen reader user needs a clear label like:

```txt
Delete item
```

Better:

```dart
IconButton(
  tooltip: 'Delete item',
  icon: const Icon(Icons.delete),
  onPressed: () {},
)
```

Or with explicit semantics:

```dart
Semantics(
  label: 'Delete item',
  button: true,
  child: IconButton(
    icon: const Icon(Icons.delete),
    onPressed: () {},
  ),
)
```

`SemanticsProperties.label` provides a textual description of the widget, and the `button` semantic property tells TalkBack or VoiceOver to treat the subtree as a button when focused. ([Flutter API Docs][3])

---

# 3. Common Semantics Properties

```dart
Semantics(
  label: 'Add product to cart',
  hint: 'Double tap to add this product to your cart',
  button: true,
  enabled: true,
  child: YourWidget(),
)
```

| Property     | Meaning                          |
| ------------ | -------------------------------- |
| `label`      | Main text read by screen reader  |
| `hint`       | Explains what action will happen |
| `button`     | Marks widget as a button         |
| `image`      | Marks widget as an image         |
| `checked`    | Checkbox-like checked state      |
| `selected`   | Selected/unselected state        |
| `toggled`    | Switch-like on/off state         |
| `enabled`    | Enabled/disabled state           |
| `header`     | Marks text as heading/header     |
| `hidden`     | Hides from accessibility tree    |
| `liveRegion` | Announces updates automatically  |

Flutter’s `SemanticsProperties` contains many state and role properties, including `button`, `checked`, `enabled`, `focusable`, `header`, `hint`, `image`, `label`, `selected`, `textField`, and `toggled`. ([Flutter API Docs][4])

### Examples for State & Live-Update `Semantics` Properties

```dart
// 1. Custom Toggle / Switch / Checkbox Semantics
Semantics(
  label: 'Dark Mode',
  toggled: isDarkMode,
  enabled: true,
  onTap: toggleDarkMode,
  child: CustomToggleWidget(isOn: isDarkMode),
)

// 2. Selected Tab / Filter Chip Semantics
Semantics(
  label: 'Vegetarian Filter',
  selected: isSelected,
  button: true,
  child: CustomChip(selected: isSelected),
)

// 3. liveRegion (Screen reader automatically announces dynamic changes like timers or errors)
Semantics(
  liveRegion: true,
  child: Text(errorMessage),
)
```

### `BlockSemantics` & `SemanticsService.announce`

- **`BlockSemantics`**: Prevents screen readers from reading widgets behind a custom modal/overlay (`blocking: true`).
- **`SemanticsService.announce`**: Programmatically triggers a screen reader announcement after an action (e.g., item added to cart):

```dart
import 'package:flutter/semantics.dart';

SemanticsService.announce('Item added to cart', TextDirection.ltr);
```

---

# 4. `label`, `value`, and `hint`

## `label`

The label describes what the widget is.

```dart
Semantics(
  label: 'Profile photo of Javid',
  image: true,
  child: CircleAvatar(
    backgroundImage: NetworkImage(profileImageUrl),
  ),
)
```

---

## `value`

The value describes the current value or state.

```dart
Semantics(
  label: 'Volume',
  value: '70 percent',
  child: Slider(
    value: 0.7,
    onChanged: (value) {},
  ),
)
```

---

## `hint`

The hint describes what happens after the action.

```dart
Semantics(
  label: 'Checkout',
  hint: 'Double tap to continue to payment',
  button: true,
  child: FilledButton(
    onPressed: () {},
    child: const Text('Checkout'),
  ),
)
```

Flutter’s `hint` property provides a brief textual description of the result of an action performed on the widget. ([Flutter API Docs][5])

---

# 5. Semantics Example: Custom Product Card

A custom card made with `GestureDetector` may not automatically announce itself well.

## Not Accessible Enough

```dart
GestureDetector(
  onTap: () {},
  child: Card(
    child: Column(
      children: [
        Image.network(productImage),
        const Text('Chicken Biryani'),
        const Text('₹180'),
      ],
    ),
  ),
)
```

A screen reader may read separate parts, but the complete action may not be clear.

---

## Better Accessible Version

```dart
Semantics(
  label: 'Chicken Biryani, price 180 rupees',
  hint: 'Double tap to view product details',
  button: true,
  child: GestureDetector(
    onTap: () {
      debugPrint('Open product details');
    },
    child: Card(
      child: Column(
        children: [
          Image.network(productImage),
          const Text('Chicken Biryani'),
          const Text('₹180'),
        ],
      ),
    ),
  ),
)
```

Now the screen reader gets a clear meaning:

```txt
Chicken Biryani, price 180 rupees, button
Double tap to view product details
```

---

# 6. `ExcludeSemantics`

## What is `ExcludeSemantics`?

`ExcludeSemantics` removes a widget subtree from the semantics tree.

Use it for decorative content.

Example:

```dart
ExcludeSemantics(
  child: Icon(
    Icons.star,
    color: Colors.orange,
  ),
)
```

Use when:

```txt
Icon is only decorative
Image does not add meaning
Background shape is decorative
Repeated text would confuse screen readers
```

Flutter’s `Semantics` API documentation lists `ExcludeSemantics` as useful when a subtree is decorative or not important to the user. ([Flutter API Docs][2])

---

# 7. `MergeSemantics`

## What is `MergeSemantics`?

`MergeSemantics` combines multiple child semantics into one accessibility node.

Simple meaning:

```txt
MergeSemantics = read a group as one item
```

Example:

```dart
MergeSemantics(
  child: Row(
    children: [
      Checkbox(
        value: accepted,
        onChanged: (value) {},
      ),
      const Expanded(
        child: Text('I accept the terms and conditions'),
      ),
    ],
  ),
)
```

Better option for this specific case:

```dart
CheckboxListTile(
  title: const Text('I accept the terms and conditions'),
  value: accepted,
  onChanged: (value) {},
)
```

`CheckboxListTile` combines a checkbox with a label, and the whole list tile is interactive, making it easier for users to tap anywhere in the row. ([Flutter API Docs][6])

---

# 8. Screen Readers

## What is a Screen Reader?

A screen reader reads the app UI aloud and allows users to interact without relying on vision.

Common screen readers:

```txt
Android → TalkBack
iOS → VoiceOver
Web/Desktop → Browser/OS screen readers
```

Flutter’s accessibility guide recommends testing apps with TalkBack on Android and VoiceOver on iOS to confirm controls are described clearly. ([Flutter][1])

---

## What Screen Readers Need

Screen readers need:

```txt
Clear labels
Correct roles
Correct states
Correct focus order
Useful hints
No duplicate/confusing announcements
No hidden important information
```

Example of a poor label:

```txt
Button
```

Better:

```txt
Add to cart, button
```

Even better:

```txt
Add Chicken Biryani to cart, button
```

---

# 9. Accessibility Labels for Images

## Informative Image

If the image gives useful information, add a label.

```dart
Semantics(
  label: 'Doctor profile photo of Dr. Ramesh',
  image: true,
  child: Image.network(doctorImageUrl),
)
```

---

## Decorative Image

If the image is only decoration, exclude it.

```dart
ExcludeSemantics(
  child: Image.asset('assets/images/background_pattern.png'),
)
```

---

## Product Image

```dart
Semantics(
  label: 'Image of Chicken Biryani',
  image: true,
  child: Image.network(product.imageUrl),
)
```

---

# 10. Accessibility for Custom Buttons

## Bad Custom Button

```dart
GestureDetector(
  onTap: () {},
  child: Container(
    padding: const EdgeInsets.all(16),
    color: Colors.blue,
    child: const Text('Pay Now'),
  ),
)
```

It works visually, but the role may not be clear enough for assistive technology.

---

## Better Custom Button

```dart
Semantics(
  button: true,
  enabled: true,
  label: 'Pay now',
  hint: 'Double tap to continue payment',
  child: GestureDetector(
    onTap: () {},
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 16,
      ),
      color: Colors.blue,
      child: const Text(
        'Pay Now',
        style: TextStyle(color: Colors.white),
      ),
    ),
  ),
)
```

---

## Best Option

Use built-in Material buttons when possible:

```dart
FilledButton(
  onPressed: () {},
  child: const Text('Pay Now'),
)
```

Built-in Material widgets usually provide better default semantics than custom containers.

---

# 11. Contrast

## What is Contrast?

Contrast is the difference between foreground and background color.

Simple meaning:

```txt
Contrast = how clearly text stands out from background
```

Bad contrast:

```txt
Light grey text on white background
Dark blue text on black background
Yellow text on white background
```

Good contrast:

```txt
Black text on white background
White text on dark blue background
Dark text on light surface
```

Flutter’s accessibility guide recommends at least a 4.5:1 contrast ratio between controls or text and the background, with the exception of disabled components. ([Flutter][1])

---

## Bad Example

```dart
Text(
  'Profile updated',
  style: TextStyle(
    color: Colors.grey.shade300,
  ),
)
```

On white background, this is difficult to read.

---

## Better Example

```dart
Text(
  'Profile updated',
  style: TextStyle(
    color: Theme.of(context).colorScheme.onSurface,
  ),
)
```

---

## Use `ColorScheme` Correctly

```dart
final colors = Theme.of(context).colorScheme;

Container(
  color: colors.primary,
  child: Text(
    'Submit',
    style: TextStyle(color: colors.onPrimary),
  ),
)
```

Important pairing:

```txt
primary background → onPrimary text
surface background → onSurface text
error background → onError text
```

---

# 12. Do Not Use Color Alone

Bad:

```txt
Green means accepted
Red means rejected
```

This is difficult for color-blind users.

Better:

```txt
Green check icon + Accepted text
Red error icon + Rejected text
```

Example:

```dart
Row(
  children: [
    Icon(
      Icons.check_circle,
      color: Colors.green,
      semanticLabel: 'Accepted',
    ),
    const SizedBox(width: 8),
    const Text('Accepted'),
  ],
)
```

---

# 13. Scalable Text

## What is Scalable Text?

Scalable text means your app respects the user’s device text-size setting.

Simple meaning:

```txt
Scalable text = text can become larger when user needs larger font
```

Flutter provides text scaling information through `MediaQuery`. The current text scaler can be accessed using `MediaQuery.textScalerOf(context)`. Flutter’s `MediaQuery` API includes specific methods like `sizeOf`, `paddingOf`, and `textScalerOf`, which rebuild only when that specific value changes. ([Flutter][7])

---

## Good Text Example

```dart
Text(
  'Welcome to Flutter',
  style: Theme.of(context).textTheme.titleLarge,
)
```

Flutter text normally responds to system text scaling unless you deliberately restrict it.

---

## Avoid Fixed Layout That Breaks Large Text

Bad:

```dart
Container(
  height: 40,
  child: const Text('Create Appointment'),
)
```

If text becomes large, it may overflow.

Better:

```dart
Padding(
  padding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  ),
  child: Text(
    'Create Appointment',
    style: Theme.of(context).textTheme.labelLarge,
  ),
)
```

---

## Use Flexible Layouts

Bad:

```dart
Row(
  children: [
    Text('Very long product name'),
    Text('₹999'),
  ],
)
```

Better:

```dart
Row(
  children: [
    Expanded(
      child: Text(
        'Very long product name',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    ),
    const SizedBox(width: 8),
    const Text('₹999'),
  ],
)
```

---

# 14. Reading Text Scale

```dart
final textScaler = MediaQuery.textScalerOf(context);
final scaledSize = textScaler.scale(16);

Text(
  'Scaled font size: $scaledSize',
)
```

Use this when you need to understand how much user text scaling is affecting your UI.

---

# 15. Focus Traversal

## What is Focus Traversal?

Focus traversal means moving keyboard focus from one widget to another.

Simple meaning:

```txt
Focus traversal = keyboard/tab navigation order
```

This is important for:

```txt
Desktop apps
Web apps
Keyboard users
TV apps
Accessibility users
Form navigation
```

Flutter’s focus documentation says `FocusTraversalGroup` should wrap subtrees that should be fully traversed before moving to another widget or group. It also says grouping related widgets can solve many tab traversal ordering problems. ([Flutter][8])

---

# 16. Basic Focus Traversal

Many built-in widgets already support focus:

```txt
TextField
ElevatedButton
FilledButton
Checkbox
Switch
Radio
Slider
DropdownMenu
```

Example:

```dart
Column(
  children: [
    TextField(
      decoration: const InputDecoration(labelText: 'Name'),
    ),
    TextField(
      decoration: const InputDecoration(labelText: 'Email'),
    ),
    FilledButton(
      onPressed: () {},
      child: const Text('Submit'),
    ),
  ],
)
```

On web/desktop, pressing Tab should move through these controls.

---

# 17. `FocusTraversalGroup`

## What is `FocusTraversalGroup`?

`FocusTraversalGroup` groups focusable widgets and applies a traversal policy to its descendants.

Flutter’s API describes `FocusTraversalGroup` as a widget that describes the inherited focus policy for its descendants, grouping them into a separate traversal group. ([Flutter API Docs][9])

---

## Example

```dart
FocusTraversalGroup(
  child: Column(
    children: [
      TextField(
        decoration: const InputDecoration(labelText: 'First name'),
      ),
      TextField(
        decoration: const InputDecoration(labelText: 'Last name'),
      ),
      FilledButton(
        onPressed: () {},
        child: const Text('Save'),
      ),
    ],
  ),
)
```

Use this when you want related controls to be navigated together.

---

# 18. Custom Focus Order

Sometimes screen layout and focus order do not match.

Example:

```txt
Visual order: 1, 2, 3, 4
Flutter focus order may become unexpected because of layout nesting
```

Use:

```txt
FocusTraversalOrder
NumericFocusOrder
OrderedTraversalPolicy
```

Flutter’s `FocusOrder` documentation describes `FocusTraversalOrder`, `NumericFocusOrder`, and `LexicalFocusOrder` as tools for assigning a traversal order used by an ordered traversal policy. ([Flutter API Docs][10])

---

## Example: Numeric Focus Order

```dart
FocusTraversalGroup(
  policy: OrderedTraversalPolicy(),
  child: Column(
    children: [
      FocusTraversalOrder(
        order: const NumericFocusOrder(1),
        child: TextField(
          decoration: const InputDecoration(labelText: 'Name'),
        ),
      ),
      FocusTraversalOrder(
        order: const NumericFocusOrder(2),
        child: TextField(
          decoration: const InputDecoration(labelText: 'Email'),
        ),
      ),
      FocusTraversalOrder(
        order: const NumericFocusOrder(3),
        child: FilledButton(
          onPressed: () {},
          child: const Text('Submit'),
        ),
      ),
    ],
  ),
)
```

---

# 19. Focus Highlight

Keyboard users need to see which widget is focused.

Built-in Material widgets usually provide focus visuals. For custom widgets, add your own focus style.

```dart
class AccessibleFocusCard extends StatefulWidget {
  const AccessibleFocusCard({super.key});

  @override
  State<AccessibleFocusCard> createState() => _AccessibleFocusCardState();
}

class _AccessibleFocusCardState extends State<AccessibleFocusCard> {
  bool isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (value) {
        setState(() {
          isFocused = value;
        });
      },
      child: GestureDetector(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isFocused ? Colors.blue : Colors.grey,
              width: isFocused ? 3 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('Focusable custom card'),
        ),
      ),
    );
  }
}
```

---

# 20. Tap Target Size

## What is Tap Target Size?

Tap target size means the clickable/tappable area of a control.

Simple meaning:

```txt
Tap target = actual area user can touch/click
```

Small tap targets are difficult for many users.

Flutter’s accessibility UI design guide says Android and iOS recommend minimum tap target sizes of 48x48 dp and 44x44 pts respectively, while W3C recommends a minimum target size of 44 by 44 CSS pixels. ([Flutter][11])

Flutter’s `MaterialTapTargetSize.padded` expands the minimum tap target size to 48px by 48px and is the default value of `ThemeData.materialTapTargetSize`. ([Flutter API Docs][12])

---

## Bad Tap Target

```dart
GestureDetector(
  onTap: () {},
  child: const Icon(
    Icons.close,
    size: 18,
  ),
)
```

The icon is small, and the tap area may also be small.

---

## Better Tap Target

```dart
SizedBox(
  width: 48,
  height: 48,
  child: IconButton(
    icon: const Icon(Icons.close),
    tooltip: 'Close',
    onPressed: () {},
  ),
)
```

---

## Custom Tap Target

```dart
Semantics(
  button: true,
  label: 'Close',
  child: GestureDetector(
    onTap: () {},
    behavior: HitTestBehavior.opaque,
    child: const SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: Icon(Icons.close),
      ),
    ),
  ),
)
```

Important:

```txt
Icon can be small.
Tap area should still be large.
```

---

# 21. Complete Accessible Login Form Example

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const AccessibleApp());
}

class AccessibleApp extends StatelessWidget {
  const AccessibleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Optional: visualize semantics during accessibility debugging.
      // showSemanticsDebugger: true,

      theme: ThemeData(
        useMaterial3: true,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
      ),
      home: const AccessibleLoginScreen(),
    );
  }
}

class AccessibleLoginScreen extends StatefulWidget {
  const AccessibleLoginScreen({super.key});

  @override
  State<AccessibleLoginScreen> createState() => _AccessibleLoginScreenState();
}

class _AccessibleLoginScreenState extends State<AccessibleLoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool rememberMe = false;
  bool obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accessible Login'),
      ),
      body: SafeArea(
        child: FocusTraversalGroup(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Login to your account',
                      style: textTheme.headlineMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  TextFormField(
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      hintText: 'Enter your email address',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email address is required';
                      }

                      if (!value.contains('@')) {
                        return 'Enter a valid email address';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    obscureText: obscurePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: obscurePassword
                            ? 'Show password'
                            : 'Hide password',
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }

                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Remember me'),
                    value: rememberMe,
                    onChanged: (value) {
                      setState(() {
                        rememberMe = value ?? false;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Login successful'),
                            ),
                          );
                        }
                      },
                      child: const Text('Login'),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Semantics(
                    button: true,
                    label: 'Forgot password',
                    hint: 'Double tap to reset your password',
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Forgot password?'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

# 22. Semantics Debugging

Flutter provides a semantics debugger overlay that helps visualize the semantics tree. The `Semantics` API documentation mentions `SemanticsDebugger`, which can be enabled using `WidgetsApp.showSemanticsDebugger`, `MaterialApp.showSemanticsDebugger`, or `CupertinoApp.showSemanticsDebugger`. ([Flutter API Docs][2])

Example:

```dart
MaterialApp(
  showSemanticsDebugger: true,
  home: const HomeScreen(),
)
```

Use this during development to check:

```txt
What labels are exposed
What widgets are focusable
What screen readers may announce
Whether decorative elements are exposed
Whether custom widgets have correct meaning
```

---

# 22.5 Automated Accessibility Testing (`meetsGuideline`)

Flutter's `flutter_test` package includes built-in accessibility guidelines that verify tap target sizes, text contrast, and labeled buttons automatically in widget tests:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Screen meets accessibility guidelines', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () {},
              child: const Text('Continue'),
            ),
          ),
        ),
      ),
    );

    // 1. Android 48x48 dp tap target check
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    // 2. iOS 44x44 pt tap target check
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    // 3. Labeled tap target check
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // 4. WCAG text contrast check
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    handle.dispose();
  });
}
```

### Manual Screen Reader Testing Checklist
- **Android**: Enable **Settings > Accessibility > TalkBack**, swipe right/left to move focus, and double-tap to activate.
- **iOS**: Enable **Settings > Accessibility > VoiceOver** on a physical iPhone (VoiceOver is not available on the iOS Simulator).

---

# 23. Accessibility Checklist

```txt
Every icon-only button has tooltip/semantic label.
Every custom clickable widget has role and label.
Images are either labeled or excluded as decorative.
Text has enough contrast against background.
UI does not rely only on color.
Text can scale without breaking layout.
Tap targets are at least around 48x48 dp on mobile.
Forms have clear labels and validation messages.
Keyboard Tab order is logical on web/desktop.
Focused control is visually visible.
Screen reader announces controls clearly.
Decorative widgets are excluded from semantics.
Built-in widgets are preferred over custom widgets when possible.
```

---

# 24. Common Beginner Mistakes

## Mistake 1: Icon Button Without Meaning

Bad:

```dart
IconButton(
  icon: const Icon(Icons.search),
  onPressed: () {},
)
```

Better:

```dart
IconButton(
  tooltip: 'Search products',
  icon: const Icon(Icons.search),
  onPressed: () {},
)
```

---

## Mistake 2: Decorative Images Read by Screen Reader

Bad:

```dart
Image.asset('assets/images/bg_pattern.png')
```

Better:

```dart
ExcludeSemantics(
  child: Image.asset('assets/images/bg_pattern.png'),
)
```

---

## Mistake 3: Small Tap Target

Bad:

```dart
GestureDetector(
  onTap: () {},
  child: const Icon(Icons.close, size: 18),
)
```

Better:

```dart
SizedBox(
  width: 48,
  height: 48,
  child: IconButton(
    icon: const Icon(Icons.close),
    tooltip: 'Close',
    onPressed: () {},
  ),
)
```

---

## Mistake 4: Fixed Height Text Containers

Bad:

```dart
SizedBox(
  height: 40,
  child: Text('Very long title'),
)
```

Better:

```dart
Padding(
  padding: const EdgeInsets.all(12),
  child: Text(
    'Very long title',
    softWrap: true,
  ),
)
```

---

## Mistake 5: Color Only Status

Bad:

```dart
Container(
  color: Colors.green,
)
```

Better:

```dart
Row(
  children: const [
    Icon(Icons.check_circle, color: Colors.green),
    SizedBox(width: 8),
    Text('Approved'),
  ],
)
```

---

## Mistake 6: Custom Button Without Semantics

Bad:

```dart
GestureDetector(
  onTap: () {},
  child: Container(
    child: const Text('Continue'),
  ),
)
```

Better:

```dart
Semantics(
  button: true,
  label: 'Continue',
  child: GestureDetector(
    onTap: () {},
    child: Container(
      child: const Text('Continue'),
    ),
  ),
)
```

Best:

```dart
FilledButton(
  onPressed: () {},
  child: const Text('Continue'),
)
```

---

# 25. Best Practices

```txt
Prefer built-in Material/Cupertino widgets because they usually include useful semantics.
Use Semantics for custom widgets.
Use ExcludeSemantics for decorative images/icons.
Use MergeSemantics for grouped controls when needed.
Add clear labels to icon-only buttons.
Use ColorScheme onPrimary/onSurface/onError correctly.
Maintain strong color contrast.
Do not rely only on color to communicate status.
Respect text scaling.
Avoid fixed heights for text-heavy UI.
Use FocusTraversalGroup for complex form/web/desktop layouts.
Use clear focus indicators for custom focusable widgets.
Keep tap targets large enough, around 48x48 dp on mobile.
Test with TalkBack and VoiceOver.
Use showSemanticsDebugger during development.
```

---

# 26. Practice Tasks

## Task 1: Semantic Icon Buttons

Create an AppBar with:

```txt
Search
Notifications
Cart
Logout
```

Each icon button should have a clear `tooltip`.

---

## Task 2: Accessible Product Card

Create a product card using:

```txt
Semantics
label
hint
button: true
GestureDetector
```

The screen reader should announce:

```txt
Chicken Biryani, price 180 rupees, button
Double tap to view product details
```

---

## Task 3: Decorative vs Informative Images

Create two images:

```txt
Background pattern → ExcludeSemantics
Doctor profile photo → Semantics label + image: true
```

---

## Task 4: Contrast Fix

Create two text examples:

```txt
Low contrast grey text on white
High contrast text using colorScheme.onSurface
```

Compare readability.

---

## Task 5: Scalable Text Layout

Create a card that still works when text size becomes large.

Use:

```txt
Flexible
Expanded
softWrap
maxLines carefully
No fixed text height
```

---

## Task 6: Focus Traversal Form

Create a web/desktop form with:

```txt
Name
Email
Phone
Submit
Cancel
```

Use:

```txt
FocusTraversalGroup
FocusTraversalOrder
NumericFocusOrder
OrderedTraversalPolicy
```

---

## Task 7: Tap Target Fix

Create a small close icon and then improve it using:

```txt
SizedBox 48x48
IconButton
tooltip
```

---

# 27. Quick Revision

```txt
Semantics
Adds meaning for accessibility tools.

Screen reader
Reads UI aloud and allows non-visual interaction.

Contrast
Difference between text/control and background.

Scalable text
Text respects user font-size preference.

Focus traversal
Keyboard navigation order through focusable controls.

Tap target size
Actual touchable area of a control.

ExcludeSemantics
Removes decorative content from screen reader tree.

MergeSemantics
Combines multiple child semantics into one node.
```

---

# 28. Final Summary

Use this decision guide:

```txt
Custom clickable widget?
Add Semantics with label, role, and hint.

Icon-only button?
Add tooltip or semantic label.

Decorative image?
Use ExcludeSemantics.

Useful image?
Use Semantics(label, image: true).

Need readable UI?
Maintain strong contrast.

Need large-font support?
Avoid fixed text heights and use flexible layouts.

Need keyboard/web/desktop accessibility?
Use FocusTraversalGroup and logical focus order.

Need easy touch interaction?
Keep tap targets around 48x48 dp on mobile.
```

Most important accessibility rule:

```txt
Do not design only for eyes and fingers.
Design also for screen readers, keyboards, large text, and users who need bigger touch areas.
```

[1]: https://docs.flutter.dev/ui/accessibility "Accessibility"
[2]: https://api.flutter.dev/flutter/widgets/Semantics-class.html "Semantics class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/semantics/SemanticsProperties/label.html "label property - SemanticsProperties class - semantics library"
[4]: https://api.flutter.dev/flutter/semantics/SemanticsProperties-class.html "SemanticsProperties class - semantics library - Dart API"
[5]: https://api.flutter.dev/flutter/semantics/SemanticsProperties/hint.html "hint property - SemanticsProperties class - semantics library"
[6]: https://api.flutter.dev/flutter/material/CheckboxListTile-class.html "CheckboxListTile class - material library - Dart API"
[7]: https://docs.flutter.dev/ui/accessibility/web-accessibility "Web accessibility"
[8]: https://docs.flutter.dev/ui/interactivity/focus "Understanding Flutter's keyboard focus system"
[9]: https://api.flutter.dev/flutter/widgets/FocusTraversalGroup-class.html "FocusTraversalGroup class - widgets library - Dart API"
[10]: https://api.flutter.dev/flutter/widgets/FocusOrder-class.html "FocusOrder class - widgets library - Dart API"
[11]: https://docs.flutter.dev/ui/accessibility/ui-design-and-styling "UI design & styling"
[12]: https://api.flutter.dev/flutter/material/MaterialTapTargetSize.html "MaterialTapTargetSize enum - material library - Dart API"

---

⬅️ [Previous: Module 24](../24-Guestures&Interactivity/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 26](../26-Internationalization/Readme.md) ➡️
