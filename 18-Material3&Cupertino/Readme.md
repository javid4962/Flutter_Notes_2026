# Material 3, Dynamic Color, and Cupertino Widgets in Flutter

## Topics Covered

```txt
Material 3 components
ColorScheme.fromSeed
Dynamic color
CupertinoApp
iOS-style widgets
Material vs Cupertino
```

---

# 1. Introduction

Flutter supports multiple design systems. The two most common are:

```txt
Material Design → Android/Google-style UI
Cupertino Design → iOS/Apple-style UI
```

Material widgets come from:

```dart
import 'package:flutter/material.dart';
```

Cupertino widgets come from:

```dart
import 'package:flutter/cupertino.dart';
```

Flutter’s Cupertino library contains widgets that implement the current iOS design language, while the docs recommend Material widgets for apps that target multiple operating systems unless iOS-specific behavior is required. ([Flutter API Docs][1])

---

# 2. What is Material 3?

Material 3, also called Material You, is the newer Material Design system. In Flutter, Material 3 affects many widgets, including:

```txt
NavigationBar
NavigationDrawer
FilledButton
ElevatedButton
OutlinedButton
TextButton
FloatingActionButton
Card
Dialog
SnackBar
SearchBar
SegmentedButton
Badge
MenuAnchor
DatePicker
TimePicker
```

Material 3 mainly improves:

```txt
Color system
Rounded shapes
Component styling
Navigation components
Button styles
Adaptive surfaces
Light/dark theme behavior
```

Flutter’s `ThemeData` is the main place where app-wide Material styling is configured, and Material components usually depend on `colorScheme` and `textTheme`. ([Flutter API Docs][2])

---

# 3. Basic Material 3 Setup

> **Assembly note** — Include the HomeScreen widget when assembling the app.

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const Material3DemoApp());
}

class Material3DemoApp extends StatelessWidget {
  const Material3DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material 3 Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
```

Important part:

```dart
theme: ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
  ),
)
```

This tells Flutter:

```txt
Use Material 3 styling.
Generate app colors from deepPurple.
```

---

# 4. `ColorScheme`

## What is `ColorScheme`?

`ColorScheme` is a collection of colors used by Material widgets.

Simple meaning:

```txt
ColorScheme = app color system
```

Instead of manually setting different colors for every widget, you define a color scheme and let Material widgets use it consistently.

Common color roles:

```txt
primary
onPrimary
primaryContainer
onPrimaryContainer
secondary
tertiary
surface
onSurface
error
onError
outline
surfaceContainer
surfaceContainerHighest
```

Flutter’s `ColorScheme` has many Material color roles, and Flutter’s Material 3 updates added tone-based surface/container roles while deprecating older roles such as `background`, `onBackground`, and `surfaceVariant`. ([Flutter][3])

---

# 5. `ColorScheme.fromSeed`

## What is `ColorScheme.fromSeed`?

`ColorScheme.fromSeed` generates a complete color scheme from one seed color.

Simple meaning:

```txt
Give one main color → Flutter creates a full matching theme
```

Flutter’s API says `ColorScheme.fromSeed` generates a `ColorScheme` from a `seedColor`. It constructs tonal palettes based on the Material 3 color system and provides colors designed to work together and meet accessibility contrast requirements. ([Flutter API Docs][4])

---

## Basic Example

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.teal,
  ),
)
```

This generates colors like:

```txt
primary
secondary
tertiary
surface
error
containers
on-colors
```

---

## Light and Dark Theme Example

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  themeMode: ThemeMode.system,

  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.light,
    ),
  ),

  darkTheme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    ),
  ),

  home: const HomeScreen(),
)
```

Here:

```txt
Light theme uses blue seed with light brightness.
Dark theme uses blue seed with dark brightness.
themeMode: ThemeMode.system follows device theme.
```

---

# 6. Using ColorScheme Inside UI

Instead of hardcoding colors:

```dart
Container(
  color: Colors.blue,
)
```

Use theme colors:

```dart
Container(
  color: Theme.of(context).colorScheme.primary,
)
```

Full example:

```dart
class ColorSchemeExample extends StatelessWidget {
  const ColorSchemeExample({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ColorScheme Example'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: Center(
        child: Card(
          color: colors.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Material 3 Themed Card',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 20,
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

# 7. Material 3 Components

## 7.1 `FilledButton`

`FilledButton` is commonly used for strong primary actions.

```dart
FilledButton(
  onPressed: () {},
  child: const Text('Continue'),
)
```

Use for:

```txt
Submit
Continue
Save
Confirm
```

---

## 7.2 `OutlinedButton`

Use for secondary actions.

```dart
OutlinedButton(
  onPressed: () {},
  child: const Text('Cancel'),
)
```

---

## 7.3 `TextButton`

Use for low-emphasis actions.

```dart
TextButton(
  onPressed: () {},
  child: const Text('Learn More'),
)
```

---

## 7.4 `NavigationBar`

`NavigationBar` is the Material 3 bottom navigation component. Flutter’s API examples show `NavigationBar` used inside `Scaffold`, with `NavigationDestination` items and `selectedIndex` changed through `onDestinationSelected`. ([Flutter API Docs][5])

```dart
class Material3NavigationBarExample extends StatefulWidget {
  const Material3NavigationBarExample({super.key});

  @override
  State<Material3NavigationBarExample> createState() =>
      _Material3NavigationBarExampleState();
}

class _Material3NavigationBarExampleState
    extends State<Material3NavigationBarExample> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    Center(child: Text('Home')),
    Center(child: Text('Orders')),
    Center(child: Text('Profile')),
  ];

  @override
  Widget build(BuildContext context) {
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

---

## 7.5 `BottomNavigationBar` vs `NavigationBar`

| Widget                | Design System | Use                           |
| --------------------- | ------------- | ----------------------------- |
| `BottomNavigationBar` | Material 2    | Older bottom navigation style |
| `NavigationBar`       | Material 3    | Preferred for Material 3 apps |

Flutter’s `BottomNavigationBar` API states that `NavigationBar` is the updated component preferred for new applications and apps configured for Material 3. ([Flutter API Docs][6])

---

## 7.6 `SegmentedButton`

`SegmentedButton` is useful when the user selects one or more options from a small group.

Example:

```dart
class SegmentedButtonExample extends StatefulWidget {
  const SegmentedButtonExample({super.key});

  @override
  State<SegmentedButtonExample> createState() => _SegmentedButtonExampleState();
}

class _SegmentedButtonExampleState extends State<SegmentedButtonExample> {
  Set<String> selected = {'day'};

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(
          value: 'day',
          label: Text('Day'),
          icon: Icon(Icons.wb_sunny),
        ),
        ButtonSegment(
          value: 'week',
          label: Text('Week'),
          icon: Icon(Icons.calendar_view_week),
        ),
        ButtonSegment(
          value: 'month',
          label: Text('Month'),
          icon: Icon(Icons.calendar_month),
        ),
      ],
      selected: selected,
      onSelectionChanged: (newSelection) {
        setState(() {
          selected = newSelection;
        });
      },
    );
  }
}
```

Use for:

```txt
Day / Week / Month
List / Grid
Small / Medium / Large
Veg / Non-veg
Online / Offline
```

---

## 7.7 `Badge`

`Badge` shows a small count or indicator on another widget.

```dart
Badge(
  label: const Text('3'),
  child: IconButton(
    icon: const Icon(Icons.notifications),
    onPressed: () {},
  ),
)
```

Use for:

```txt
Cart count
Notification count
Unread messages
Pending orders
```

---

## 7.8 `SearchBar`

```dart
SearchBar(
  hintText: 'Search products',
  leading: const Icon(Icons.search),
  onChanged: (value) {
    debugPrint('Searching: $value');
  },
)
```

Use for:

```txt
Product search
Medicine search
Doctor search
Course search
City search
```

---

# 8. Material 3 Theme Customization

## App-wide Button Theme

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.indigo,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
)
```

---

## AppBar Theme

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.green,
  ),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    elevation: 0,
  ),
)
```

---

## Card Theme

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepOrange,
  ),
  cardTheme: CardThemeData(
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
)
```

---

# 9. Dynamic Color

## What is Dynamic Color?

Dynamic color means the app theme can be generated from the device’s system colors, such as Android wallpaper colors or desktop accent colors.

Simple meaning:

```txt
Dynamic color = app colors adapt to user's device theme/accent colors
```

The `dynamic_color` package creates Material color schemes from a platform’s dynamic color implementation. It currently supports Android S+ wallpaper color, Linux GTK theme selected color, macOS accent color, and Windows accent/window colors. ([Dart packages][7])

---

## Add Package

Use this command:

```bash
flutter pub add dynamic_color
```

Import it:

```dart
import 'package:dynamic_color/dynamic_color.dart';
```

The package documentation shows `flutter pub add dynamic_color` and importing `package:dynamic_color/dynamic_color.dart`. ([Dart packages][7])

---

## Basic Dynamic Color Example

> **Assembly note** — Add dynamic_color and include DynamicHomeScreen before running.

```dart
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const DynamicColorDemoApp());
}

class DynamicColorDemoApp extends StatelessWidget {
  const DynamicColorDemoApp({super.key});

  static const Color fallbackSeedColor = Colors.deepPurple;

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        final ColorScheme lightScheme =
            lightDynamic ??
            ColorScheme.fromSeed(
              seedColor: fallbackSeedColor,
              brightness: Brightness.light,
            );

        final ColorScheme darkScheme =
            darkDynamic ??
            ColorScheme.fromSeed(
              seedColor: fallbackSeedColor,
              brightness: Brightness.dark,
            );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: lightScheme,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: darkScheme,
          ),
          home: const DynamicHomeScreen(),
        );
      },
    );
  }
}
```

`DynamicColorBuilder` gives light and dark `ColorScheme` objects when platform dynamic colors are available, so the common production pattern is to use dynamic schemes when non-null and fallback `ColorScheme.fromSeed` when null. ([Dart packages][7])

---

## Why Use Fallback Color?

Dynamic color may not be available on every device or platform.

So always provide fallback:

```dart
lightDynamic ??
ColorScheme.fromSeed(
  seedColor: Colors.deepPurple,
  brightness: Brightness.light,
)
```

This means:

```txt
If system dynamic color exists → use it.
Otherwise → use app seed color.
```

---

# 10. Dynamic Color + Custom Brand Color

Sometimes your app has a brand color, but you still want it to feel natural with the user’s system theme.

The `dynamic_color` package supports harmonization, which shifts custom colors slightly so they feel more cohesive with the dynamic color scheme. ([Dart packages][7])

Example:

```dart
final Color brandColor = Colors.red;
final Color harmonizedBrandColor =
    brandColor.harmonizeWith(colorScheme.primary);
```

Use this when:

```txt
You have a fixed brand color.
You also support user dynamic colors.
You want both to look visually consistent.
```

---

# 11. Complete Material 3 Demo Screen

```dart
class DynamicHomeScreen extends StatelessWidget {
  const DynamicHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Material 3 Demo'),
        actions: [
          Badge(
            label: const Text('4'),
            child: IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SearchBar(
            hintText: 'Search here',
            leading: const Icon(Icons.search),
            onChanged: (value) {},
          ),

          const SizedBox(height: 20),

          Card(
            color: colors.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'This card uses Material 3 colors.',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 18,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          FilledButton(
            onPressed: () {},
            child: const Text('Filled Button'),
          ),

          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: () {},
            child: const Text('Outlined Button'),
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: () {},
            child: const Text('Text Button'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

# 12. CupertinoApp

## What is `CupertinoApp`?

`CupertinoApp` is the iOS-style root app widget.

Simple meaning:

```txt
CupertinoApp = iOS-style version of MaterialApp
```

Flutter’s API describes `CupertinoApp` as an application that uses Cupertino design. It wraps widgets commonly required for an iOS-design application and adds iOS-specific defaults such as fonts and scrolling physics. ([Flutter API Docs][8])

---

## Basic CupertinoApp Example

```dart
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const CupertinoDemoApp());
}

class CupertinoDemoApp extends StatelessWidget {
  const CupertinoDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      home: CupertinoHomeScreen(),
    );
  }
}

class CupertinoHomeScreen extends StatelessWidget {
  const CupertinoHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Cupertino App'),
      ),
      child: Center(
        child: CupertinoButton.filled(
          onPressed: null,
          child: Text('iOS Style Button'),
        ),
      ),
    );
  }
}
```

---

# 13. Common Cupertino Widgets

| Material Widget                   | Cupertino Widget             |
| --------------------------------- | ---------------------------- |
| `MaterialApp`                     | `CupertinoApp`               |
| `Scaffold`                        | `CupertinoPageScaffold`      |
| `AppBar`                          | `CupertinoNavigationBar`     |
| `ElevatedButton` / `FilledButton` | `CupertinoButton`            |
| `TextField`                       | `CupertinoTextField`         |
| `Switch`                          | `CupertinoSwitch`            |
| `AlertDialog`                     | `CupertinoAlertDialog`       |
| `BottomNavigationBar`             | `CupertinoTabScaffold`       |
| `TabBar`                          | `CupertinoTabBar`            |
| `Slider`                          | `CupertinoSlider`            |
| `ActivityIndicator`               | `CupertinoActivityIndicator` |
| `DatePicker`                      | `CupertinoDatePicker`        |

Flutter’s Cupertino library provides iOS-style widgets and is used by importing `package:flutter/cupertino.dart`. ([Flutter API Docs][1])

---

# 14. Cupertino Page Scaffold

Material screen:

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

Cupertino screen:

```dart
CupertinoPageScaffold(
  navigationBar: const CupertinoNavigationBar(
    middle: Text('Home'),
  ),
  child: const Center(
    child: Text('Hello'),
  ),
)
```

Simple comparison:

```txt
Scaffold + AppBar → Material screen
CupertinoPageScaffold + CupertinoNavigationBar → iOS-style screen
```

---

# 15. Cupertino Button

```dart
CupertinoButton(
  onPressed: () {},
  child: const Text('Normal Button'),
)
```

Filled button:

```dart
CupertinoButton.filled(
  onPressed: () {},
  child: const Text('Continue'),
)
```

---

# 16. Cupertino Text Field

```dart
const CupertinoTextField(
  placeholder: 'Enter name',
  prefix: Padding(
    padding: EdgeInsets.only(left: 8),
    child: Icon(CupertinoIcons.person),
  ),
)
```

Use for iOS-style input fields.

---

# 17. Cupertino Switch

```dart
class CupertinoSwitchExample extends StatefulWidget {
  const CupertinoSwitchExample({super.key});

  @override
  State<CupertinoSwitchExample> createState() => _CupertinoSwitchExampleState();
}

class _CupertinoSwitchExampleState extends State<CupertinoSwitchExample> {
  bool enabled = true;

  @override
  Widget build(BuildContext context) {
    return CupertinoSwitch(
      value: enabled,
      onChanged: (value) {
        setState(() {
          enabled = value;
        });
      },
    );
  }
}
```

---

# 18. Cupertino Alert Dialog

```dart
void showCupertinoConfirmDialog(BuildContext context) {
  showCupertinoDialog(
    context: context,
    builder: (context) {
      return CupertinoAlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      );
    },
  );
}
```

---

# 19. Cupertino Date Picker

```dart
class CupertinoDatePickerExample extends StatefulWidget {
  const CupertinoDatePickerExample({super.key});

  @override
  State<CupertinoDatePickerExample> createState() =>
      _CupertinoDatePickerExampleState();
}

class _CupertinoDatePickerExampleState
    extends State<CupertinoDatePickerExample> {
  DateTime selectedDate = DateTime.now();

  void showPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return Container(
          height: 250,
          color: CupertinoColors.systemBackground.resolveFrom(context),
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: selectedDate,
            onDateTimeChanged: (date) {
              setState(() {
                selectedDate = date;
              });
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      onPressed: showPicker,
      child: const Text('Pick Date'),
    );
  }
}
```

---

# 20. Cupertino Tab App

```dart
class CupertinoTabExample extends StatelessWidget {
  const CupertinoTabExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            label: 'Profile',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return CupertinoTabView(
          builder: (context) {
            if (index == 0) {
              return const CupertinoPageScaffold(
                navigationBar: CupertinoNavigationBar(
                  middle: Text('Home'),
                ),
                child: Center(child: Text('Home')),
              );
            }

            if (index == 1) {
              return const CupertinoPageScaffold(
                navigationBar: CupertinoNavigationBar(
                  middle: Text('Search'),
                ),
                child: Center(child: Text('Search')),
              );
            }

            return const CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Profile'),
              ),
              child: Center(child: Text('Profile')),
            );
          },
        );
      },
    );
  }
}
```

---

# 20.5 More Cupertino Widgets (`CupertinoSlider`, `CupertinoActivityIndicator`, `CupertinoActionSheet`, `CupertinoPicker`)

```dart
// 1. CupertinoSlider
CupertinoSlider(
  value: 0.5,
  onChanged: (v) {},
)

// 2. CupertinoActivityIndicator (iOS spinner)
const CupertinoActivityIndicator(radius: 14)

// 3. CupertinoActionSheet (iOS bottom action sheet)
void openCupertinoSheet(BuildContext context) {
  showCupertinoModalPopup(
    context: context,
    builder: (context) => CupertinoActionSheet(
      title: const Text('Photo Options'),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Choose from Library'),
        ),
        CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Delete Photo'),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    ),
  );
}

// 4. CupertinoPicker (iOS wheel picker)
SizedBox(
  height: 150,
  child: CupertinoPicker(
    itemExtent: 36,
    onSelectedItemChanged: (index) => debugPrint('Picked index: $index'),
    children: const [
      Center(child: Text('Small')),
      Center(child: Text('Medium')),
      Center(child: Text('Large')),
    ],
  ),
)
```

### Built-In `.adaptive` Constructors

Flutter also provides `.adaptive` constructors that automatically render Material on Android/Web/Windows and Cupertino on iOS/macOS without manual `Platform.isIOS` checks:

```dart
Switch.adaptive(value: true, onChanged: (v) {})
Slider.adaptive(value: 0.4, onChanged: (v) {})
const CircularProgressIndicator.adaptive()
```

---

# 21. `MaterialApp` vs `CupertinoApp`

| Feature         | `MaterialApp`                        | `CupertinoApp`           |
| --------------- | ------------------------------------ | ------------------------ |
| Design style    | Material Design                      | iOS-style design         |
| Main scaffold   | `Scaffold`                           | `CupertinoPageScaffold`  |
| Top bar         | `AppBar`                             | `CupertinoNavigationBar` |
| Theme           | `ThemeData`                          | `CupertinoThemeData`     |
| Navigation feel | Material transitions                 | iOS-style transitions    |
| Best for        | Android-first or cross-platform apps | iOS-style apps           |

Flutter’s `CupertinoApp` is not strictly required for Cupertino widgets, but many Cupertino widgets depend on `CupertinoTheme`, which `CupertinoApp` composes. The docs also note that `MaterialApp` creates dependencies needed by Cupertino widgets when Material widgets are used. ([Flutter API Docs][8])

---

# 22. Cupertino Theme

```dart
CupertinoApp(
  debugShowCheckedModeBanner: false,
  theme: const CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: CupertinoColors.systemBlue,
  ),
  home: const CupertinoHomeScreen(),
)
```

Dark theme example:

```dart
CupertinoApp(
  theme: const CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: CupertinoColors.systemOrange,
  ),
  home: const CupertinoHomeScreen(),
)
```

Flutter’s API examples show `CupertinoApp` with `CupertinoThemeData`, including `brightness` and `primaryColor`. ([Flutter API Docs][8])

---

# 23. Mixing Material and Cupertino

You can use some Cupertino widgets inside a Material app.

Example:

```dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MixedDesignScreen extends StatefulWidget {
  const MixedDesignScreen({super.key});

  @override
  State<MixedDesignScreen> createState() => _MixedDesignScreenState();
}

class _MixedDesignScreenState extends State<MixedDesignScreen> {
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mixed UI'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Material Switch'),
            value: notifications,
            onChanged: (value) {
              setState(() {
                notifications = value;
              });
            },
          ),
          ListTile(
            title: const Text('Cupertino Switch'),
            trailing: CupertinoSwitch(
              value: notifications,
              onChanged: (value) {
                setState(() {
                  notifications = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

This is common when an app mostly uses Material but needs a few iOS-style controls.

---

# 24. Platform-Adaptive UI

Sometimes you want Android users to see Material widgets and iOS users to see Cupertino widgets.

```dart
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AdaptiveButton extends StatelessWidget {
  const AdaptiveButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return CupertinoButton.filled(
        onPressed: onPressed,
        child: Text(text),
      );
    }

    return FilledButton(
      onPressed: onPressed,
      child: Text(text),
    );
  }
}
```

Usage:

```dart
AdaptiveButton(
  text: 'Continue',
  onPressed: () {},
)
```

---

# 25. Important Warning About Cupertino on Android

Flutter’s `CupertinoApp` docs warn that using Cupertino behavior on Android can create unexpected behavior for Android users, such as iOS-style back swipe, iOS-style spring overscroll, and possible font behavior differences. ([Flutter API Docs][8])

Simple rule:

```txt
Use CupertinoApp when building an iOS-style app.
Use MaterialApp for most cross-platform apps.
Use selected Cupertino widgets carefully inside MaterialApp when needed.
```

---

# 26. Complete Example: Material 3 + Dynamic Color App

> **Assembly note** — Add dynamic_color to your application before running this demo.

```dart
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyMaterial3App());
}

class MyMaterial3App extends StatelessWidget {
  const MyMaterial3App({super.key});

  static const Color fallbackSeedColor = Color(0xFF6750A4);

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final lightColorScheme =
            lightDynamic ??
            ColorScheme.fromSeed(
              seedColor: fallbackSeedColor,
              brightness: Brightness.light,
            );

        final darkColorScheme =
            darkDynamic ??
            ColorScheme.fromSeed(
              seedColor: fallbackSeedColor,
              brightness: Brightness.dark,
            );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: lightColorScheme,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: darkColorScheme,
          ),
          home: const Material3HomeScreen(),
        );
      },
    );
  }
}

class Material3HomeScreen extends StatefulWidget {
  const Material3HomeScreen({super.key});

  @override
  State<Material3HomeScreen> createState() => _Material3HomeScreenState();
}

class _Material3HomeScreenState extends State<Material3HomeScreen> {
  int selectedIndex = 0;

  final screens = const [
    Center(child: Text('Home')),
    Center(child: Text('Search')),
    Center(child: Text('Profile')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material 3')),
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
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Create'),
      ),
    );
  }
}
```

---

# 27. Complete Example: Pure Cupertino App

```dart
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const MyCupertinoApp());
}

class MyCupertinoApp extends StatelessWidget {
  const MyCupertinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        primaryColor: CupertinoColors.systemBlue,
      ),
      home: CupertinoMainScreen(),
    );
  }
}

class CupertinoMainScreen extends StatefulWidget {
  const CupertinoMainScreen({super.key});

  @override
  State<CupertinoMainScreen> createState() => _CupertinoMainScreenState();
}

class _CupertinoMainScreenState extends State<CupertinoMainScreen> {
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('iOS Style App'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CupertinoTextField(
              placeholder: 'Search',
              prefix: Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(CupertinoIcons.search),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Notifications'),
                CupertinoSwitch(
                  value: notifications,
                  onChanged: (value) {
                    setState(() {
                      notifications = value;
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            CupertinoButton.filled(
              onPressed: () {},
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

# 28. Common Beginner Mistakes

## Mistake 1: Hardcoding Colors Everywhere

Bad:

```dart
Text(
  'Hello',
  style: TextStyle(color: Colors.blue),
)
```

Better:

```dart
Text(
  'Hello',
  style: TextStyle(
    color: Theme.of(context).colorScheme.primary,
  ),
)
```

Why?

```txt
Theme colors adapt to light mode, dark mode, seed color, and dynamic color.
```

---

## Mistake 2: Using Old Color Roles

Avoid old roles:

```dart
colorScheme.background
colorScheme.onBackground
colorScheme.surfaceVariant
```

Use newer Material 3 roles:

```dart
colorScheme.surface
colorScheme.onSurface
colorScheme.surfaceContainerHighest
```

Flutter’s Material 3 color scheme migration guide says `background`, `onBackground`, and `surfaceVariant` are deprecated and should be replaced with `surface`, `onSurface`, and `surfaceContainerHighest`. ([Flutter][3])

---

## Mistake 3: Not Providing Dynamic Color Fallback

Bad:

```dart
theme: ThemeData(
  colorScheme: lightDynamic,
)
```

If `lightDynamic` is null, this breaks.

Better:

```dart
final scheme = lightDynamic ??
    ColorScheme.fromSeed(seedColor: Colors.deepPurple);
```

---

## Mistake 4: Using CupertinoApp for Android-First App Without Reason

`CupertinoApp` gives iOS-style behavior. For a normal Android/cross-platform app, use `MaterialApp`.

---

## Mistake 5: Mixing Material and Cupertino Randomly

Bad design:

```txt
Material AppBar
Cupertino tab bar
Material drawer
Cupertino dialog
Material buttons
```

This can make the app feel inconsistent.

Better:

```txt
Use Material as main design system.
Use Cupertino widgets only where platform-specific UI is needed.
```

---

# 29. Best Practices

```txt
Use ThemeData for app-wide design.
Use ColorScheme.fromSeed instead of manually setting many colors.
Use light and dark ColorScheme separately.
Use Theme.of(context).colorScheme inside custom widgets.
Use NavigationBar for Material 3 bottom navigation.
Use FilledButton for strong primary actions.
Use dynamic_color only with fallback ColorScheme.
Use CupertinoApp for full iOS-style apps.
Use Cupertino widgets carefully inside MaterialApp.
Do not mix design systems without a clear reason.
```

---

# 30. Practice Tasks

## Task 1: Material 3 Theme

Create a Material 3 app using:

```txt
ThemeData
useMaterial3: true
ColorScheme.fromSeed
NavigationBar
FilledButton
Card
FloatingActionButton
```

---

## Task 2: Light and Dark Theme

Create light and dark themes using:

```txt
ColorScheme.fromSeed
Brightness.light
Brightness.dark
ThemeMode.system
```

---

## Task 3: Dynamic Color

Install `dynamic_color`.

Create an app that:

```txt
Uses system dynamic colors if available
Uses fallback seed color if not available
Supports light and dark theme
```

---

## Task 4: Cupertino Login Screen

Create an iOS-style login screen using:

```txt
CupertinoApp
CupertinoPageScaffold
CupertinoNavigationBar
CupertinoTextField
CupertinoButton.filled
```

---

## Task 5: Adaptive Button

Create a reusable `AdaptiveButton`.

Rules:

```txt
iOS → CupertinoButton.filled
Android/other → FilledButton
```

---

# 31. Quick Revision

```txt
Material 3
Modern Material Design system with updated colors, shapes, and components.

ColorScheme.fromSeed
Generates a complete Material 3 color scheme from one seed color.

Dynamic color
Uses device/system colors when available.

dynamic_color
Package that provides dynamic light and dark ColorScheme values.

CupertinoApp
iOS-style root app widget.

Cupertino widgets
Flutter widgets that follow iOS design language.

MaterialApp
Best default for Android-first and cross-platform apps.

CupertinoApp
Best for iOS-style apps.
```

---

# 32. Final Summary

Use this decision guide:

```txt
Building normal cross-platform app?
Use MaterialApp + Material 3.

Need modern Material theme?
Use ThemeData(useMaterial3: true).

Need automatic app colors?
Use ColorScheme.fromSeed.

Need user system colors?
Use dynamic_color with fallback seed color.

Need iOS-style app?
Use CupertinoApp.

Need only a few iOS controls?
Use Cupertino widgets inside MaterialApp carefully.
```

Most professional Flutter apps use this base:

```dart
MaterialApp(
  themeMode: ThemeMode.system,
  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.light,
    ),
  ),
  darkTheme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.dark,
    ),
  ),
  home: const HomeScreen(),
)
```

This gives a clean, modern, maintainable theme system for Flutter applications.

[1]: https://api.flutter.dev/flutter/cupertino/ "cupertino library - Dart API"
[2]: https://api.flutter.dev/flutter/material/ThemeData-class.html "ThemeData class - material library - Dart API"
[3]: https://docs.flutter.dev/release/breaking-changes/new-color-scheme-roles "Introduce new ColorScheme roles for Material 3"
[4]: https://api.flutter.dev/flutter/material/ColorScheme/ColorScheme.fromSeed.html "ColorScheme.fromSeed constructor - ColorScheme - material library - Dart API"
[5]: https://api.flutter.dev/flutter/material/NavigationBar-class.html "NavigationBar class - material library - Dart API"
[6]: https://api.flutter.dev/flutter/material/BottomNavigationBar-class.html "BottomNavigationBar class - material library - Dart API"
[7]: https://pub.dev/packages/dynamic_color "dynamic_color | Flutter package"
[8]: https://api.flutter.dev/flutter/cupertino/CupertinoApp-class.html "CupertinoApp class - cupertino library - Dart API"

---

⬅️ [Previous: Module 17](../17-Pickers&Device_inputs/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 19](../19-Themeing&Styling/Readme.md) ➡️
