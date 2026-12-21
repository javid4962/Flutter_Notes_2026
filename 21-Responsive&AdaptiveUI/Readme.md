# Responsive & Adaptive Flutter UI

## Topics Covered

```txt
MediaQuery
LayoutBuilder
SafeArea
Breakpoints
flutter_screenutil
Adaptive vs responsive design
```

---

# 1. Introduction

Flutter apps can run on many screen sizes:

```txt
Small phones
Large phones
Tablets
Foldables
Desktop
Web browser windows
Landscape screens
Split-screen mode
```

So the UI should not be designed for only one fixed screen size.

Good Flutter UI should handle:

```txt
Different widths
Different heights
Different pixel densities
Status bar/notch areas
Keyboard opening
Portrait and landscape
Tablet and desktop layouts
Text scaling/accessibility
```

Flutter’s official adaptive/responsive guide explains the difference like this: responsive design adjusts the placement of design elements to fit available space, while adaptive design selects an appropriate layout and input style for the device or available space. ([Flutter][1])

---

# 2. Responsive vs Adaptive Design

## Responsive Design

Responsive design means the same UI adjusts smoothly according to screen size.

Simple meaning:

```txt
Responsive = same layout adjusts itself
```

Example:

```txt
Mobile width  → 1 column
Tablet width  → 2 columns
Desktop width → 4 columns
```

Responsive design mainly answers:

```txt
How should this UI fit in the available space?
```

---

## Adaptive Design

Adaptive design means the app may choose a different layout or component depending on device type, platform, or available space.

Simple meaning:

```txt
Adaptive = choose a different UI pattern when needed
```

Example:

```txt
Mobile       → BottomNavigationBar / NavigationBar
Tablet       → NavigationRail
Desktop/Web  → Side navigation drawer or sidebar
```

Adaptive design mainly answers:

```txt
What UI pattern is best for this device or space?
```

---

## Responsive vs Adaptive Table

| Concept          | Meaning                                  | Example                                  |
| ---------------- | ---------------------------------------- | ---------------------------------------- |
| Responsive       | UI adjusts to available size             | Grid changes from 2 columns to 4 columns |
| Adaptive         | UI changes pattern based on device/space | Bottom navigation becomes NavigationRail |
| Responsive focus | Fit the UI                               | Resize, wrap, reflow                     |
| Adaptive focus   | Improve usability                        | Different navigation, input, layout      |

---

# 3. `MediaQuery`

## What is `MediaQuery`?

`MediaQuery` gives information about the screen and environment.

Simple meaning:

```txt
MediaQuery = screen/device information provider
```

Flutter’s `MediaQuery` API says it establishes a subtree where media queries resolve to data, and you can use methods such as `MediaQuery.sizeOf(context)` to get the current view size. It also notes that specific methods such as `sizeOf` and `paddingOf` rebuild only when that specific property changes. ([Flutter API Docs][2])

---

## Common MediaQuery Values

```dart
final Size size = MediaQuery.sizeOf(context);
final double width = size.width;
final double height = size.height;

final EdgeInsets padding = MediaQuery.paddingOf(context);
final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);

final double textScaleFactor = MediaQuery.textScalerOf(context).scale(1);
final Orientation orientation = MediaQuery.orientationOf(context);
```

Common uses:

| Value              | Use                              |
| ------------------ | -------------------------------- |
| `size.width`       | Screen width                     |
| `size.height`      | Screen height                    |
| `padding`          | Safe areas like status bar/notch |
| `viewInsets`       | Keyboard/system overlays         |
| `orientation`      | Portrait/landscape               |
| `devicePixelRatio` | Logical-to-physical pixel ratio  |
| `textScaler`       | Accessibility text scaling       |

Flutter’s `MediaQueryData.size` is the size of the media in logical pixels; logical pixels are roughly the same visual size across devices, while physical pixels are actual hardware pixels. ([Flutter API Docs][3])

---

# 4. Old Style vs New Style MediaQuery

Older style:

```dart
final size = MediaQuery.of(context).size;
final padding = MediaQuery.of(context).padding;
```

Newer recommended style for specific values:

```dart
final size = MediaQuery.sizeOf(context);
final padding = MediaQuery.paddingOf(context);
```

Why the newer style is useful:

```txt
It listens only to the specific value you need.
This can reduce unnecessary rebuilds.
```

Example:

```dart
final double screenWidth = MediaQuery.sizeOf(context).width;
```

---

# 5. Basic MediaQuery Example

```dart
class MediaQueryDemo extends StatelessWidget {
  const MediaQueryDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double width = size.width;
    final double height = size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MediaQuery Demo'),
      ),
      body: Center(
        child: Text(
          'Width: $width\nHeight: $height',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
```

Output idea:

```txt
Width: 392.7
Height: 825.5
```

The exact values depend on the device.

---

# 6. Responsive Width with MediaQuery

Example: Button width as 80% of screen width.

```dart
class ResponsiveButton extends StatelessWidget {
  const ResponsiveButton({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;

    return SizedBox(
      width: screenWidth * 0.8,
      height: 52,
      child: FilledButton(
        onPressed: () {},
        child: const Text('Continue'),
      ),
    );
  }
}
```

Meaning:

```txt
Button width = 80% of screen width
```

---

# 7. Responsive Layout with MediaQuery

```dart
class ResponsiveHomeScreen extends StatelessWidget {
  const ResponsiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    if (width < 600) {
      return const MobileLayout();
    }

    if (width < 1024) {
      return const TabletLayout();
    }

    return const DesktopLayout();
  }
}
```

Simple logic:

```txt
Width below 600      → mobile layout
Width 600 to 1023    → tablet layout
Width 1024 and above → desktop layout
```

---

# 8. `LayoutBuilder`

## What is `LayoutBuilder`?

`LayoutBuilder` builds UI based on the parent widget’s constraints.

Simple meaning:

```txt
LayoutBuilder = tells how much space this widget gets from its parent
```

Flutter’s `LayoutBuilder` API describes it as a widget that builds a widget tree depending on the parent widget’s size. Its builder receives `BoxConstraints`, which include values like `maxWidth` and `maxHeight`. ([Flutter API Docs][4])

---

## MediaQuery vs LayoutBuilder

| Feature  | `MediaQuery`                    | `LayoutBuilder`                                   |
| -------- | ------------------------------- | ------------------------------------------------- |
| Gives    | Whole screen/window information | Parent constraints                                |
| Best for | App-level layout decisions      | Widget-level layout decisions                     |
| Example  | Mobile/tablet/desktop screen    | Card changes layout based on available card width |
| Uses     | `MediaQuery.sizeOf(context)`    | `constraints.maxWidth`                            |

---

## Simple LayoutBuilder Example

```dart
LayoutBuilder(
  builder: (context, constraints) {
    return Text(
      'Available width: ${constraints.maxWidth}',
    );
  },
)
```

---

## Practical Example: Card Layout Changes

```dart
class ResponsiveProductCard extends StatelessWidget {
  const ResponsiveProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 400;

        if (isNarrow) {
          return const ColumnProductCard();
        }

        return const RowProductCard();
      },
    );
  }
}
```

Meaning:

```txt
If card gets small width → use vertical card
If card gets large width → use horizontal card
```

---

# 9. Full LayoutBuilder Example

```dart
class ResponsiveCardDemo extends StatelessWidget {
  const ResponsiveCardDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool useColumn = constraints.maxWidth < 500;

          if (useColumn) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  color: Colors.orange,
                  child: const Icon(
                    Icons.fastfood,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Chicken Biryani',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              ],
            );
          }

          return Row(
            children: [
              Container(
                width: 180,
                height: 140,
                color: Colors.orange,
                child: const Icon(
                  Icons.fastfood,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Chicken Biryani\nSpicy Hyderabadi biryani',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
```

---

# 10. `SafeArea`

## What is `SafeArea`?

`SafeArea` prevents UI from going behind system areas like the status bar, notch, camera cutout, or navigation bar.

Simple meaning:

```txt
SafeArea = keeps content inside safe visible area
```

Flutter’s `SafeArea` API says it insets its child with enough padding to avoid operating system intrusions. ([Flutter API Docs][5])

---

## Basic SafeArea Example

```dart
Scaffold(
  body: SafeArea(
    child: Text('This content is safe'),
  ),
)
```

Without `SafeArea`, content may appear behind:

```txt
Status bar
Notch
Dynamic island
Navigation bar
Gesture area
```

---

## SafeArea with Specific Sides

```dart
SafeArea(
  top: true,
  bottom: true,
  left: false,
  right: false,
  child: ListView(
    children: const [
      ListTile(title: Text('Item 1')),
      ListTile(title: Text('Item 2')),
    ],
  ),
)
```

---

## SafeArea Common Use Cases

Use `SafeArea` for:

```txt
Full-screen pages
Custom app bars
Camera preview screens
Onboarding screens
Bottom navigation screens
Screens without Scaffold AppBar
```

Usually not required if:

```txt
You are using normal Scaffold + AppBar correctly.
```

But it is very useful for custom full-screen UI.

---

# 11. `SafeArea` vs `MediaQuery.padding`

`SafeArea` uses padding automatically.

Manual way:

```dart
final padding = MediaQuery.paddingOf(context);

Padding(
  padding: EdgeInsets.only(top: padding.top),
  child: child,
)
```

Better simple way:

```dart
SafeArea(
  child: child,
)
```

Use `SafeArea` when you simply want to avoid system intrusions.

Use `MediaQuery.paddingOf(context)` when you need custom calculations.

---

# 11.5 `OrientationBuilder`, `FittedBox`, and `MediaQuery.viewInsetsOf` (Keyboard)

### `OrientationBuilder`

Builds different UIs depending on whether the **parent constraints** are portrait or landscape:

```dart
OrientationBuilder(
  builder: (context, orientation) {
    return GridView.count(
      crossAxisCount: orientation == Orientation.portrait ? 2 : 4,
      children: List.generate(8, (i) => Card(child: Center(child: Text('Item $i')))),
    );
  },
)
```

### `FittedBox`

Scales its child down (or up) to fit inside constrained space — great for preventing text/logo overflow on narrow watches or small phones:

```dart
const SizedBox(
  width: 140,
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text('Long Dashboard Heading', style: TextStyle(fontSize: 28)),
  ),
)
```

### `MediaQuery.viewInsetsOf(context)` (Keyboard Height)

When the software keyboard opens, `viewInsets.bottom` grows to the keyboard's height. Add it as bottom padding inside modals or custom bottom bars so input fields are never hidden:

```dart
Padding(
  padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
  child: const TextField(decoration: InputDecoration(labelText: 'Comment')),
)
```

---

# 12. Breakpoints

## What are Breakpoints?

Breakpoints are width values where layout changes.

Simple meaning:

```txt
Breakpoint = screen width limit where UI changes
```

Example:

```txt
Below 600       → mobile layout
600 to 1023     → tablet layout
1024 and above  → desktop layout
```

Breakpoints are not fixed laws. They are design decisions. Use them based on your app’s layout needs.

---

## Common Breakpoint Example

```dart
class AppBreakpoints {
  const AppBreakpoints._();

  static const double mobile = 600;
  static const double tablet = 1024;
  static const double desktop = 1440;
}
```

Usage:

```dart
final width = MediaQuery.sizeOf(context).width;

if (width < AppBreakpoints.mobile) {
  return const MobileLayout();
}

if (width < AppBreakpoints.tablet) {
  return const TabletLayout();
}

return const DesktopLayout();
```

---

# 13. Breakpoint Helper Class

```dart
class ResponsiveHelper {
  const ResponsiveHelper._();

  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width < 600;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 600 && width < 1024;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 1024;
  }
}
```

Usage:

```dart
if (ResponsiveHelper.isMobile(context)) {
  return const MobileLayout();
}

if (ResponsiveHelper.isTablet(context)) {
  return const TabletLayout();
}

return const DesktopLayout();
```

---

# 14. Responsive Grid with Breakpoints

```dart
class ResponsiveGridScreen extends StatelessWidget {
  const ResponsiveGridScreen({super.key});

  int getCrossAxisCount(double width) {
    if (width < 600) {
      return 2;
    }

    if (width < 1024) {
      return 3;
    }

    return 5;
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final int crossAxisCount = getCrossAxisCount(width);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 30,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        return Card(
          child: Center(
            child: Text('Item ${index + 1}'),
          ),
        );
      },
    );
  }
}
```

Logic:

```txt
Mobile  → 2 columns
Tablet  → 3 columns
Desktop → 5 columns
```

---

# 15. Adaptive Navigation Example

```dart
class AdaptiveNavigationScreen extends StatefulWidget {
  const AdaptiveNavigationScreen({super.key});

  @override
  State<AdaptiveNavigationScreen> createState() =>
      _AdaptiveNavigationScreenState();
}

class _AdaptiveNavigationScreenState extends State<AdaptiveNavigationScreen> {
  int selectedIndex = 0;

  final screens = const [
    Center(child: Text('Home')),
    Center(child: Text('Orders')),
    Center(child: Text('Profile')),
  ];

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool useRail = width >= 700;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: Text('Orders'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: screens[selectedIndex],
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

This is adaptive design:

```txt
Mobile  → bottom NavigationBar
Tablet/Desktop → NavigationRail
```

---

# 16. `flutter_screenutil`

## What is `flutter_screenutil`?

`flutter_screenutil` is a package for adapting screen and font size across different screen sizes.

Simple meaning:

```txt
flutter_screenutil = scale sizes based on design screen size
```

The package description says it is a Flutter plugin for adapting screen and font size and helping UI display reasonably on different models. The pub.dev package currently shows version `5.9.3` for the stable `flutter_screenutil` package. ([Dart packages][6])

---

## Add Package

Use command:

```bash
flutter pub add flutter_screenutil
```

Or add in `pubspec.yaml`:

```yaml
dependencies:
  flutter_screenutil: ^5.9.3
```

Then run:

```bash
flutter pub get
```

Use the current version from pub.dev when creating a new project.

---

# 17. Setup `ScreenUtilInit`

> **Assembly note** — Install flutter_screenutil and include ScreenUtilHomeScreen in the app.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  runApp(const ScreenUtilDemoApp());
}

class ScreenUtilDemoApp extends StatelessWidget {
  const ScreenUtilDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: child,
        );
      },
      child: const ScreenUtilHomeScreen(),
    );
  }
}
```

Important:

```txt
designSize should match the design file size.
Example: Figma design uses iPhone 13 size → use Size(390, 844).
```

---

# 18. Using `flutter_screenutil`

```dart
Container(
  width: 200.w,
  height: 100.h,
  padding: EdgeInsets.all(16.r),
  child: Text(
    'Hello',
    style: TextStyle(fontSize: 18.sp),
  ),
)
```

Common extensions:

| Extension | Meaning                  |
| --------- | ------------------------ |
| `.w`      | Width scaling            |
| `.h`      | Height scaling           |
| `.sp`     | Font size scaling        |
| `.r`      | Radius/general scaling   |
| `.sw`     | Screen width percentage  |
| `.sh`     | Screen height percentage |

Example:

```dart
SizedBox(height: 20.h)
```

```dart
Text(
  'Responsive Text',
  style: TextStyle(fontSize: 18.sp),
)
```

```dart
Container(
  width: 0.8.sw,
)
```

---

# 19. Complete ScreenUtil Example

```dart
class ScreenUtilHomeScreen extends StatelessWidget {
  const ScreenUtilHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ScreenUtil Demo',
          style: TextStyle(fontSize: 20.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 180.h,
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Center(
                child: Text(
                  'Responsive Box',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: FilledButton(
                onPressed: () {},
                child: Text(
                  'Continue',
                  style: TextStyle(fontSize: 16.sp),
                ),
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

# 20. Should You Always Use `flutter_screenutil`?

No.

Flutter already uses logical pixels, flexible constraints, `Expanded`, `Flexible`, `LayoutBuilder`, `MediaQuery`, and adaptive widgets. For many apps, those are enough.

Use `flutter_screenutil` when:

```txt
You are following a strict Figma design
You want proportional scaling from a base design size
Your design team gives exact sizes
You want quick scaling for font, width, height, and radius
```

Avoid overusing it when:

```txt
Layout should reflow instead of only scale
App supports desktop/web heavily
Accessibility text scaling is important
You need true adaptive layout patterns
```

Important idea:

```txt
ScreenUtil scales sizes.
It does not automatically create good tablet/desktop layouts.
```

For professional apps, combine:

```txt
Breakpoints + LayoutBuilder + flexible widgets + ScreenUtil carefully
```

---

# 21. Better Responsive Strategy

A strong responsive Flutter strategy uses all of these:

```txt
MediaQuery      → screen-level decisions
LayoutBuilder   → widget-level decisions
SafeArea        → avoid system UI intrusions
Breakpoints     → layout switching
Flexible widgets→ natural resizing
ScreenUtil      → design-size-based scaling when needed
```

---

# 22. Responsive Login Page Example

```dart
class ResponsiveLoginScreen extends StatelessWidget {
  const ResponsiveLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    final double formWidth;
    if (width < 600) {
      formWidth = double.infinity;
    } else if (width < 1024) {
      formWidth = 500;
    } else {
      formWidth = 420;
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: formWidth == double.infinity ? width : formWidth,
              ),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Login',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 24),
                      const TextField(
                        decoration: InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const TextField(
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {},
                          child: const Text('Login'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

Behavior:

```txt
Mobile  → form takes full available width
Tablet  → form max width around 500
Desktop → form max width around 420 and stays centered
```

---

# 23. Responsive Dashboard Example

```dart
class ResponsiveDashboard extends StatelessWidget {
  const ResponsiveDashboard({super.key});

  int getColumns(double width) {
    if (width < 600) return 1;
    if (width < 900) return 2;
    if (width < 1200) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = getColumns(constraints.maxWidth);

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 12,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
          ),
          itemBuilder: (context, index) {
            return Card(
              child: Center(
                child: Text('Card ${index + 1}'),
              ),
            );
          },
        );
      },
    );
  }
}
```

This uses `LayoutBuilder` because the grid should respond to the space given to the dashboard area, not necessarily the whole screen.

---

# 24. Orientation Handling

## Using MediaQuery Orientation

```dart
final orientation = MediaQuery.orientationOf(context);

if (orientation == Orientation.portrait) {
  return const PortraitLayout();
}

return const LandscapeLayout();
```

---

## Better: Use Width Instead of Orientation

Sometimes width is more important than orientation.

Example:

```dart
final width = MediaQuery.sizeOf(context).width;

if (width < 600) {
  return const CompactLayout();
}

return const WideLayout();
```

Why?

```txt
A small phone in landscape may still not have enough space for desktop layout.
A tablet in portrait may have enough space for a wider layout.
```

So use width-based breakpoints more often than orientation-only logic.

---

# 25. Common Beginner Mistakes

## Mistake 1: Hardcoding fixed width

Bad:

```dart
Container(
  width: 400,
)
```

Problem:

```txt
May overflow on small phones.
May look too small on tablets/desktops.
```

Better:

```dart
ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 400),
  child: Container(
    width: double.infinity,
  ),
)
```

---

## Mistake 2: Using MediaQuery everywhere

Bad:

```dart
width: MediaQuery.sizeOf(context).width * 0.95
```

in every widget.

Better:

```txt
Use flexible layout widgets first.
Use MediaQuery only for important layout decisions.
```

Good widgets:

```txt
Expanded
Flexible
Wrap
LayoutBuilder
ConstrainedBox
FractionallySizedBox
AspectRatio
```

---

## Mistake 3: Ignoring SafeArea

Bad:

```dart
Scaffold(
  body: Column(
    children: [
      Text('Top content'),
    ],
  ),
)
```

Content may go behind status bar/notch.

Better:

```dart
Scaffold(
  body: SafeArea(
    child: Column(
      children: [
        Text('Top content'),
      ],
    ),
  ),
)
```

---

## Mistake 4: Thinking ScreenUtil replaces responsive design

Wrong thinking:

```txt
I used .w, .h, .sp, so my app is responsive.
```

Correct thinking:

```txt
ScreenUtil scales sizes.
Responsive design also needs layout changes, wrapping, breakpoints, and adaptive navigation.
```

---

## Mistake 5: Using one design for all devices

Bad:

```txt
Mobile UI stretched to desktop width
```

Better:

```txt
Mobile → bottom navigation and single column
Tablet → NavigationRail and two columns
Desktop → sidebar and multi-column dashboard
```

---

# 26. Best Practices

```txt
Use SafeArea for full-screen custom layouts.
Use MediaQuery for screen-level decisions.
Use LayoutBuilder for widget/parent-level decisions.
Use breakpoints for mobile/tablet/desktop layout changes.
Use width-based decisions more often than orientation-only decisions.
Use NavigationBar on compact screens and NavigationRail on wide screens.
Use ConstrainedBox to avoid very wide forms on desktop.
Use Wrap/GridView for responsive item layouts.
Use flutter_screenutil carefully for Figma-based scaling.
Do not replace flexible layouts with only fixed scaled values.
Test on small phone, large phone, tablet, desktop/web, and landscape.
```

---

# 27. Practice Tasks

## Task 1: MediaQuery Screen Info

Create a screen that shows:

```txt
Screen width
Screen height
Orientation
Safe top padding
Safe bottom padding
```

Use:

```dart
MediaQuery.sizeOf(context)
MediaQuery.paddingOf(context)
MediaQuery.orientationOf(context)
```

---

## Task 2: LayoutBuilder Card

Create a product card using `LayoutBuilder`.

Rules:

```txt
Width < 400  → Column layout
Width >= 400 → Row layout
```

---

## Task 3: SafeArea Screen

Create a full-screen onboarding screen.

Use:

```txt
SafeArea
Column
Image
Text
Button
```

Make sure content does not go behind status bar or bottom gesture area.

---

## Task 4: Responsive Grid

Create a product grid.

Rules:

```txt
Width < 600       → 2 columns
600 to 1023       → 3 columns
1024 and above    → 5 columns
```

---

## Task 5: Adaptive Navigation

Create a layout where:

```txt
Width < 700   → NavigationBar
Width >= 700  → NavigationRail
```

---

## Task 6: ScreenUtil Demo

Install `flutter_screenutil`.

Create a login screen using:

```txt
ScreenUtilInit
.w
.h
.sp
.r
```

Then compare it with a version using only normal Flutter responsive widgets.

---

# 28. Quick Revision

```txt
MediaQuery
Gets screen/window information like width, height, padding, orientation.

LayoutBuilder
Builds layout based on parent constraints.

SafeArea
Protects UI from notch, status bar, and system navigation areas.

Breakpoints
Screen width limits where UI layout changes.

flutter_screenutil
Package for design-size-based width, height, font, and radius scaling.

Responsive design
UI adjusts to available space.

Adaptive design
UI chooses better patterns for device/space.
```

---

# 29. Final Summary

Use this decision guide:

```txt
Need screen size?
Use MediaQuery.

Need parent widget available size?
Use LayoutBuilder.

Need avoid notch/status/navigation bar?
Use SafeArea.

Need mobile/tablet/desktop layout changes?
Use breakpoints.

Need Figma-size-based scaling?
Use flutter_screenutil carefully.

Need UI to fit space?
Responsive design.

Need UI pattern to change by device/space?
Adaptive design.
```

Professional Flutter apps usually combine these:

```dart
SafeArea(
  child: LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 600) {
        return const MobileLayout();
      }

      if (constraints.maxWidth < 1024) {
        return const TabletLayout();
      }

      return const DesktopLayout();
    },
  ),
)
```

This approach gives a clean, maintainable, and production-ready responsive UI structure.

[1]: https://docs.flutter.dev/ui/adaptive-responsive "Adaptive and responsive design in Flutter"
[2]: https://api.flutter.dev/flutter/widgets/MediaQuery-class.html "MediaQuery class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/widgets/MediaQueryData/size.html "size property - MediaQueryData class - widgets library"
[4]: https://api.flutter.dev/flutter/widgets/LayoutBuilder-class.html "LayoutBuilder class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/SafeArea-class.html "SafeArea class - widgets library - Dart API"
[6]: https://pub.dev/packages/flutter_screenutil/example "flutter_screenutil example | Flutter package"

---

⬅️ [Previous: Module 20](../20-Assets&Media/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 22](../22-Animations/Readme.md) ➡️
