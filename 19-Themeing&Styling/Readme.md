# Flutter Theming System

## Topics Covered

```txt
ThemeData
Light and dark themes
ColorScheme
TextTheme
ThemeExtension
Custom design tokens
```

---

# 1. Introduction

In Flutter, **theme** means the common visual style of the whole app.

A theme controls:

```txt
Colors
Text styles
Button styles
Card styles
AppBar style
Input field style
Icon colors
Dialog style
Navigation style
Spacing and custom design values
```

Instead of styling every widget manually, Flutter allows us to define a common theme in `MaterialApp`.

Flutter’s official cookbook says themes are used to share colors and font styles throughout an app, and each theme defines colors, type style, and other parameters used by Material components. ([Flutter][1])

---

# 2. Why Do We Need Themes?

Without theme:

```dart
Text(
  'Login',
  style: TextStyle(
    fontSize: 24,
    color: Colors.blue,
    fontWeight: FontWeight.bold,
  ),
)

ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
  ),
  onPressed: () {},
  child: Text('Submit'),
)
```

Problem:

```txt
Same colors repeated many times.
Same text styles repeated many times.
Difficult to change design later.
Light/dark theme becomes harder.
App design becomes inconsistent.
```

With theme:

```dart
Text(
  'Login',
  style: Theme.of(context).textTheme.headlineMedium,
)

FilledButton(
  onPressed: () {},
  child: const Text('Submit'),
)
```

Now Flutter automatically uses the app theme.

Simple meaning:

```txt
Theme = central design control system for the whole app
```

---

# 3. `ThemeData`

## What is `ThemeData`?

`ThemeData` is the main class used to define the Material theme of a Flutter app.

Simple meaning:

```txt
ThemeData = full app design configuration
```

Flutter’s `ThemeData` API describes it as the configuration of the overall visual theme for a Material app or a widget subtree. It includes colors, typography, component themes, and other visual settings. ([Flutter API Docs][2])

---

## Basic Example

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    useMaterial3: true,
    primaryColor: Colors.blue,
  ),
  home: const HomeScreen(),
)
```

Better Material 3 style:

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
    ),
  ),
  home: const HomeScreen(),
)
```

---

## Common `ThemeData` Properties

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  textTheme: const TextTheme(),
  appBarTheme: const AppBarTheme(),
  elevatedButtonTheme: ElevatedButtonThemeData(),
  inputDecorationTheme: const InputDecorationTheme(),
  cardTheme: const CardThemeData(),
)
```

| Property                  | Use                                        |
| ------------------------- | ------------------------------------------ |
| `useMaterial3`            | Enables Material 3 styling                 |
| `colorScheme`             | Main app color system                      |
| `textTheme`               | Main app text styles                       |
| `appBarTheme`             | Common AppBar styling                      |
| `filledButtonTheme`       | Common FilledButton styling                |
| `elevatedButtonTheme`     | Common ElevatedButton styling              |
| `inputDecorationTheme`    | Common TextField decoration style          |
| `cardTheme`               | Common Card style                          |
| `scaffoldBackgroundColor` | Default screen background color            |
| `extensions`              | Custom theme tokens using `ThemeExtension` |

---

# 4. Light Theme

## What is Light Theme?

Light theme is the theme used when the app background is usually light.

Example:

```dart
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.light,
  ),
);
```

Meaning:

```txt
App uses Material 3.
Theme is light.
Colors are generated from deepPurple.
```

---

# 5. Dark Theme

## What is Dark Theme?

Dark theme is the theme used when the app background is usually dark.

Example:

```dart
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.dark,
  ),
);
```

Meaning:

```txt
App uses Material 3.
Theme is dark.
Colors are generated from the same seed color.
Flutter creates dark-mode-friendly colors.
```

---

# 6. Using Light and Dark Theme in `MaterialApp`

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  themeMode: ThemeMode.system,
  theme: lightTheme,
  darkTheme: darkTheme,
  home: const HomeScreen(),
)
```

## `themeMode`

| Value              | Meaning                |
| ------------------ | ---------------------- |
| `ThemeMode.light`  | Always use light theme |
| `ThemeMode.dark`   | Always use dark theme  |
| `ThemeMode.system` | Follow device setting  |

Example:

```dart
themeMode: ThemeMode.system
```

This means:

```txt
If device is in light mode → app uses light theme.
If device is in dark mode → app uses dark theme.
```

---

# 7. Complete Light/Dark Theme Example

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const ThemeDemoApp());
}

class ThemeDemoApp extends StatelessWidget {
  const ThemeDemoApp({super.key});

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.light,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.dark,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Demo'),
      ),
      body: Center(
        child: Card(
          color: colors.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Flutter Theming',
              style: textTheme.headlineMedium,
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

# 8. `ColorScheme`

## What is `ColorScheme`?

`ColorScheme` is the official Material color system used by Flutter Material widgets.

Simple meaning:

```txt
ColorScheme = named color roles for the whole app
```

Flutter’s API describes `ColorScheme` as a set of 45 colors based on the Material specification that can configure most Material component colors. ([Flutter API Docs][3])

---

## Why Not Use Only `primaryColor`?

Older Flutter apps often used:

```dart
primaryColor: Colors.blue
```

Modern Material apps prefer:

```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Colors.blue,
)
```

Reason:

```txt
ColorScheme gives many related colors.
Material widgets automatically use these colors.
Light/dark theme becomes easier.
Material 3 components depend heavily on ColorScheme.
```

Flutter’s breaking-change documentation also notes that default component colors are derived from the overall theme’s `ColorScheme`, and older accent properties were deprecated in favor of `ColorScheme` roles. ([Flutter][4])

---

# 9. Common `ColorScheme` Roles

| Color Role                | Use                                  |
| ------------------------- | ------------------------------------ |
| `primary`                 | Main brand/action color              |
| `onPrimary`               | Text/icon color placed on `primary`  |
| `primaryContainer`        | Softer primary background            |
| `onPrimaryContainer`      | Text/icon color on primary container |
| `secondary`               | Secondary accent color               |
| `tertiary`                | Extra accent color                   |
| `surface`                 | Main surface/card/sheet color        |
| `onSurface`               | Text/icon color on surface           |
| `surfaceContainerHighest` | Higher-emphasis container surface    |
| `error`                   | Error color                          |
| `onError`                 | Text/icon color on error color       |
| `outline`                 | Border/divider outline color         |

Example:

```dart
final colors = Theme.of(context).colorScheme;

Container(
  color: colors.primary,
  child: Text(
    'Submit',
    style: TextStyle(
      color: colors.onPrimary,
    ),
  ),
)
```

Important idea:

```txt
If background is primary, text should usually use onPrimary.
If background is surface, text should usually use onSurface.
If background is error, text should usually use onError.
```

---

# 10. `ColorScheme.fromSeed`

## What is `ColorScheme.fromSeed`?

`ColorScheme.fromSeed` generates a complete Material color scheme from one seed color.

Simple meaning:

```txt
One color in → full theme color system out
```

Flutter’s API says `ColorScheme.fromSeed` generates a `ColorScheme` from a seed color using tonal palettes based on Material 3 color system. ([Flutter API Docs][3])

---

## Example

```dart
ColorScheme.fromSeed(
  seedColor: Colors.teal,
)
```

This creates related colors like:

```txt
primary
secondary
tertiary
surface
containers
error
on-colors
```

---

## Light and Dark from Same Seed

```dart
final lightColorScheme = ColorScheme.fromSeed(
  seedColor: Colors.teal,
  brightness: Brightness.light,
);

final darkColorScheme = ColorScheme.fromSeed(
  seedColor: Colors.teal,
  brightness: Brightness.dark,
);
```

This keeps brand identity consistent while adapting to light and dark modes.

---

# 11. Important Material 3 Color Role Update

Flutter introduced newer Material 3 color roles such as tone-based surfaces and containers. The migration guide says new roles include tone-based surfaces/containers and accent groups, while older roles like `background`, `onBackground`, and `surfaceVariant` are deprecated. ([Flutter][5])

Avoid:

```dart
colorScheme.background
colorScheme.onBackground
colorScheme.surfaceVariant
```

Prefer:

```dart
colorScheme.surface
colorScheme.onSurface
colorScheme.surfaceContainerHighest
```

Example:

```dart
Card(
  color: Theme.of(context).colorScheme.surfaceContainerHighest,
  child: const Text('Card Content'),
)
```

---

# 12. `TextTheme`

## What is `TextTheme`?

`TextTheme` defines common text styles for the app.

Simple meaning:

```txt
TextTheme = named text styles for headings, body text, and labels
```

Flutter’s API describes `TextTheme` as Material Design text theme definitions for typographical styles such as `labelLarge` and `bodySmall`. It also says the current text theme can be obtained with `TextTheme.of(context)` or by reading `Theme.of(context).textTheme`. ([Flutter API Docs][6])

---

## Common TextTheme Roles

| Text Style       | Common Use                    |
| ---------------- | ----------------------------- |
| `displayLarge`   | Very large display text       |
| `displayMedium`  | Large display text            |
| `displaySmall`   | Smaller display text          |
| `headlineLarge`  | Main page heading             |
| `headlineMedium` | Section heading               |
| `headlineSmall`  | Card/page heading             |
| `titleLarge`     | AppBar title, important title |
| `titleMedium`    | List/card title               |
| `titleSmall`     | Small title                   |
| `bodyLarge`      | Main paragraph text           |
| `bodyMedium`     | Normal body text              |
| `bodySmall`      | Small description text        |
| `labelLarge`     | Button text                   |
| `labelMedium`    | Small labels                  |
| `labelSmall`     | Very small labels             |

### Practical Showcase: All `TextTheme` Roles Together

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text('Display Large', style: Theme.of(context).textTheme.displaySmall),
    Text('Headline Medium', style: Theme.of(context).textTheme.headlineMedium),
    Text('Title Large', style: Theme.of(context).textTheme.titleLarge),
    Text('Body Large — main reading paragraph', style: Theme.of(context).textTheme.bodyLarge),
    Text('Body Small — helper caption', style: Theme.of(context).textTheme.bodySmall),
    Text('LABEL LARGE', style: Theme.of(context).textTheme.labelLarge),
  ],
)
```

### Granular Theme Lookups (`ColorScheme.of` & `TextTheme.of`)

In modern Flutter, `ColorScheme.of(context)` and `TextTheme.of(context)` are concise alternatives to `Theme.of(context).colorScheme` and `Theme.of(context).textTheme`:

```dart
final colors = ColorScheme.of(context);
final textTheme = TextTheme.of(context);
```

---

## Defining a TextTheme

```dart
final TextTheme appTextTheme = const TextTheme(
  headlineLarge: TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
  ),
  headlineMedium: TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w600,
  ),
  titleLarge: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
  ),
  bodyLarge: TextStyle(
    fontSize: 16,
    height: 1.5,
  ),
  bodyMedium: TextStyle(
    fontSize: 14,
    height: 1.4,
  ),
  labelLarge: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  ),
);
```

Use in theme:

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  textTheme: appTextTheme,
)
```

---

# 13. Using `TextTheme` in UI

Bad:

```dart
Text(
  'Profile',
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  ),
)
```

Better:

```dart
Text(
  'Profile',
  style: Theme.of(context).textTheme.headlineMedium,
)
```

With color:

```dart
Text(
  'Profile',
  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
)
```

---

# 14. `copyWith()` in Theme Styling

`copyWith()` is used when you want to reuse a theme style but slightly change it.

Example:

```dart
Text(
  'Error message',
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w600,
      ),
)
```

Meaning:

```txt
Use bodyMedium size and base style.
Change only color and weight.
```

This keeps the design consistent.

---

# 15. Complete ThemeData with ColorScheme and TextTheme

```dart
class AppTheme {
  static const Color seedColor = Color(0xFF4F46E5);

  static const TextTheme textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
    ),
    headlineMedium: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.4,
    ),
    labelLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    ),
    textTheme: textTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    ),
    textTheme: textTheme,
  );
}
```

Use:

```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: ThemeMode.system,
  home: const HomeScreen(),
)
```

---

# 16. Component Themes

## What are Component Themes?

Component themes allow you to style specific widgets globally.

Examples:

```txt
All AppBars
All FilledButtons
All TextFields
All Cards
All SnackBars
All Chips
All Dialogs
```

Instead of styling every button manually, define button style once.

---

## AppBar Theme

```dart
appBarTheme: const AppBarTheme(
  centerTitle: true,
  elevation: 0,
)
```

---

## FilledButton Theme

```dart
filledButtonTheme: FilledButtonThemeData(
  style: FilledButton.styleFrom(
    minimumSize: const Size(double.infinity, 52),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
  ),
)
```

---

## InputDecoration Theme

```dart
inputDecorationTheme: InputDecorationTheme(
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(width: 2),
  ),
  contentPadding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 14,
  ),
)
```

---

## Card Theme

```dart
cardTheme: CardThemeData(
  elevation: 1,
  margin: const EdgeInsets.all(8),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
)
```

---

# 17. Complete Production-Style ThemeData

```dart
class AppTheme {
  static const Color seedColor = Color(0xFF4F46E5);

  static ThemeData lightTheme = _theme(Brightness.light);
  static ThemeData darkTheme = _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,

      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),

      cardTheme: CardThemeData(
        elevation: 1,
        color: colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
```

---

# 18. `ThemeExtension`

## What is `ThemeExtension`?

`ThemeExtension` allows you to add custom values to `ThemeData`.

Simple meaning:

```txt
ThemeExtension = custom theme data for your app
```

Flutter’s API describes `ThemeExtension` as an interface for defining custom additions to `ThemeData`. It is typically used for custom colors, and you define fields, then implement `copyWith` and `lerp` for smooth theme transitions. ([Flutter API Docs][7])

---

## Why Use `ThemeExtension`?

`ColorScheme` and `TextTheme` cover standard Material design roles.

But real apps often need custom design values like:

```txt
successColor
warningColor
infoColor
premiumColor
cardGradient
spacing
radius
custom shadows
status colors
chart colors
dashboard colors
```

Instead of creating random constants everywhere, store them in a `ThemeExtension`.

---

# 19. Example: Custom App Colors with `ThemeExtension`

## Step 1: Create Extension Class

```dart
import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.premium,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color premium;

  @override
  AppColors copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? premium,
  }) {
    return AppColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      premium: premium ?? this.premium,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }

    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      premium: Color.lerp(premium, other.premium, t)!,
    );
  }
}
```

---

## Step 2: Add Extension to ThemeData

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  extensions: const [
    AppColors(
      success: Color(0xFF16A34A),
      warning: Color(0xFFF59E0B),
      info: Color(0xFF0284C7),
      premium: Color(0xFF9333EA),
    ),
  ],
)
```

Dark theme:

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.indigo,
    brightness: Brightness.dark,
  ),
  extensions: const [
    AppColors(
      success: Color(0xFF4ADE80),
      warning: Color(0xFFFBBF24),
      info: Color(0xFF38BDF8),
      premium: Color(0xFFC084FC),
    ),
  ],
)
```

---

## Step 3: Use ThemeExtension in UI

```dart
final appColors = Theme.of(context).extension<AppColors>()!;

Container(
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: appColors.success,
    borderRadius: BorderRadius.circular(12),
  ),
  child: const Text(
    'Payment Successful',
    style: TextStyle(color: Colors.white),
  ),
)
```

---

# 20. Why `copyWith()` and `lerp()` Matter

## `copyWith()`

Used to create a modified copy.

Example:

```dart
final newColors = oldColors.copyWith(
  success: Colors.green,
);
```

---

## `lerp()`

`lerp` means linear interpolation.

Simple meaning:

```txt
lerp = smooth transition between two theme values
```

When Flutter switches from light theme to dark theme, `lerp()` helps animate values smoothly.

Flutter’s ThemeExtension docs specifically mention that implementing `lerp` ensures smooth transitions when switching themes. ([Flutter API Docs][7])

---

# 21. Custom Design Tokens

## What are Design Tokens?

Design tokens are named design values used across an app.

Simple meaning:

```txt
Design tokens = reusable design values
```

Examples:

```txt
Colors
Font sizes
Spacing
Border radius
Shadows
Icon sizes
Durations
Breakpoints
Opacity values
```

Instead of writing:

```dart
EdgeInsets.all(16)
BorderRadius.circular(12)
Duration(milliseconds: 300)
```

everywhere, you create named values:

```dart
AppSpacing.md
AppRadius.lg
AppDurations.normal
```

This gives consistency.

---

# 22. Types of Custom Design Tokens

## 1. Spacing Tokens

```dart
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}
```

Usage:

```dart
Padding(
  padding: const EdgeInsets.all(AppSpacing.md),
  child: Text('Hello'),
)
```

---

## 2. Radius Tokens

```dart
class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}
```

Usage:

```dart
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadius.lg),
  ),
)
```

---

## 3. Duration Tokens

```dart
class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
}
```

Usage:

```dart
AnimatedContainer(
  duration: AppDurations.normal,
  width: 200,
  height: 100,
)
```

---

## 4. Icon Size Tokens

```dart
class AppIconSizes {
  static const double sm = 18;
  static const double md = 24;
  static const double lg = 32;
  static const double xl = 48;
}
```

Usage:

```dart
Icon(
  Icons.home,
  size: AppIconSizes.md,
)
```

---

# 23. Static Tokens vs ThemeExtension Tokens

There are two common ways to store design tokens.

## Static Constants

```dart
class AppSpacing {
  static const double md = 16;
}
```

Good for values that do not change between light and dark theme.

Examples:

```txt
Spacing
Border radius
Animation duration
Icon size
Breakpoints
```

---

## ThemeExtension

```dart
Theme.of(context).extension<AppColors>()!
```

Good for values that may change between light and dark theme.

Examples:

```txt
Custom colors
Custom shadows
Custom gradients
Status colors
Theme-specific surfaces
```

---

# 24. Design Token Decision Guide

| Token Type                      | Best Place       |
| ------------------------------- | ---------------- |
| App colors that change by theme | `ThemeExtension` |
| Status colors                   | `ThemeExtension` |
| Gradients                       | `ThemeExtension` |
| Shadows that change by theme    | `ThemeExtension` |
| Spacing                         | Static constants |
| Radius                          | Static constants |
| Durations                       | Static constants |
| Icon sizes                      | Static constants |
| Breakpoints                     | Static constants |

---

# 25. Example: Design Token File Structure

```txt
lib/
└── core/
    └── theme/
        ├── app_theme.dart
        ├── app_colors.dart
        ├── app_spacing.dart
        ├── app_radius.dart
        ├── app_text_theme.dart
        └── app_durations.dart
```

---

# 26. Example: `app_spacing.dart`

```dart
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}
```

---

# 27. Example: `app_radius.dart`

```dart
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;
}
```

---

# 28. Example: `app_colors.dart` with ThemeExtension

```dart
import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.discount,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color discount;

  static const light = AppColors(
    success: Color(0xFF16A34A),
    warning: Color(0xFFD97706),
    info: Color(0xFF0284C7),
    discount: Color(0xFFDC2626),
  );

  static const dark = AppColors(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    info: Color(0xFF38BDF8),
    discount: Color(0xFFF87171),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? discount,
  }) {
    return AppColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      discount: discount ?? this.discount,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;

    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      discount: Color.lerp(discount, other.discount, t)!,
    );
  }
}
```

---

# 29. Example: `app_theme.dart`

```dart
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';

class AppTheme {
  const AppTheme._();

  static const Color seedColor = Color(0xFF4F46E5);

  static ThemeData lightTheme = _buildTheme(
    brightness: Brightness.light,
    appColors: AppColors.light,
  );

  static ThemeData darkTheme = _buildTheme(
    brightness: Brightness.dark,
    appColors: AppColors.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColors appColors,
  }) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,

      extensions: [
        appColors,
      ],

      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),

      cardTheme: CardThemeData(
        elevation: 1,
        color: colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
```

---

# 30. Using the Theme in `main.dart`

> **Assembly note** — Combine the theme file at lib/core/theme/app_theme.dart with the HomeScreen widget.

```dart
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Theme Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
```

---

# 31. Using Custom Design Tokens in UI

```dart
import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_radius.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = Theme.of(context).extension<AppColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chicken Biryani',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Spicy Hyderabadi biryani with raita',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: appColors.discount,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Text(
                '20% OFF',
                style: TextStyle(color: Colors.white),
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

# 32. Local Theme Override

Sometimes you want to change the theme only for one part of the screen.

Use `Theme` widget.

```dart
Theme(
  data: Theme.of(context).copyWith(
    colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: Colors.red,
        ),
  ),
  child: FilledButton(
    onPressed: () {},
    child: const Text('Special Button'),
  ),
)
```

Use local theme override for:

```txt
Special section
Danger zone
Admin area
Payment section
Preview card
```

Do not overuse it. Too many local theme overrides can make the app inconsistent.

---

# 33. Theme Access Shortcuts

Common theme access:

```dart
final theme = Theme.of(context);
final colors = Theme.of(context).colorScheme;
final textTheme = Theme.of(context).textTheme;
final appColors = Theme.of(context).extension<AppColors>()!;
```

Example:

```dart
Text(
  'Welcome',
  style: textTheme.headlineMedium?.copyWith(
    color: colors.primary,
  ),
)
```

---

# 34. Common Beginner Mistakes

## Mistake 1: Hardcoding Colors Everywhere

Bad:

```dart
Container(
  color: Colors.blue,
)
```

Better:

```dart
Container(
  color: Theme.of(context).colorScheme.primary,
)
```

---

## Mistake 2: Using Wrong Text Color on Background

Bad:

```dart
Container(
  color: Theme.of(context).colorScheme.primary,
  child: Text(
    'Submit',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurface,
    ),
  ),
)
```

Better:

```dart
Container(
  color: Theme.of(context).colorScheme.primary,
  child: Text(
    'Submit',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onPrimary,
    ),
  ),
)
```

Rule:

```txt
primary background → onPrimary text
surface background → onSurface text
error background → onError text
```

---

## Mistake 3: Creating TextStyle Manually Everywhere

Bad:

```dart
Text(
  'Title',
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
)
```

Better:

```dart
Text(
  'Title',
  style: Theme.of(context).textTheme.titleLarge,
)
```

---

## Mistake 4: Putting Spacing in ThemeExtension

Not wrong, but usually unnecessary.

Better:

```dart
class AppSpacing {
  static const double md = 16;
}
```

Spacing usually does not change between light and dark mode.

---

## Mistake 5: Forgetting `lerp()` in ThemeExtension

Bad:

```dart
@override
AppColors lerp(ThemeExtension<AppColors>? other, double t) {
  return this;
}
```

Better:

```dart
@override
AppColors lerp(ThemeExtension<AppColors>? other, double t) {
  if (other is! AppColors) return this;

  return AppColors(
    success: Color.lerp(success, other.success, t)!,
    warning: Color.lerp(warning, other.warning, t)!,
    info: Color.lerp(info, other.info, t)!,
    discount: Color.lerp(discount, other.discount, t)!,
  );
}
```

---

# 35. Best Practices

```txt
Use ThemeData as the central app style system.
Use ColorScheme instead of old primary/accent color patterns.
Use ColorScheme.fromSeed for Material 3 apps.
Use lightTheme and darkTheme separately.
Use ThemeMode.system to follow device theme.
Use TextTheme for all common text styles.
Use component themes for buttons, cards, app bars, and inputs.
Use ThemeExtension for custom theme-dependent values.
Use static design tokens for spacing, radius, duration, and sizes.
Avoid hardcoded colors and repeated TextStyle values.
Use onPrimary/onSurface/onError correctly for readable contrast.
```

---

# 36. Practice Tasks

## Task 1: Create Basic Theme

Create an app theme using:

```txt
ThemeData
useMaterial3: true
ColorScheme.fromSeed
seedColor: Colors.teal
```

Apply it in `MaterialApp`.

---

## Task 2: Add Light and Dark Theme

Create:

```txt
lightTheme
darkTheme
themeMode: ThemeMode.system
```

Use same seed color for both themes.

---

## Task 3: Add TextTheme

Create custom text styles for:

```txt
headlineLarge
titleLarge
bodyMedium
labelLarge
```

Use them in a profile screen.

---

## Task 4: Add Component Themes

Create global styles for:

```txt
AppBar
FilledButton
Card
TextFormField
```

---

## Task 5: Create ThemeExtension

Create custom colors:

```txt
success
warning
info
discount
```

Use them in status cards.

---

## Task 6: Create Design Tokens

Create files:

```txt
app_spacing.dart
app_radius.dart
app_durations.dart
app_icon_sizes.dart
```

Use tokens in a product card.

---

# 37. Quick Revision

```txt
ThemeData
Main app theme configuration.

Light theme
Theme for bright UI.

Dark theme
Theme for dark UI.

ColorScheme
Material color role system.

ColorScheme.fromSeed
Creates complete color scheme from one color.

TextTheme
Named text styles for headings, body, and labels.

ThemeExtension
Adds custom theme values to ThemeData.

Design tokens
Reusable named design values like spacing, radius, colors, and durations.
```

---

# 38. Final Summary

Use this decision guide:

```txt
Need app-wide style?
Use ThemeData.

Need Material 3 colors?
Use ColorScheme.fromSeed.

Need light/dark support?
Use theme + darkTheme + ThemeMode.system.

Need consistent text?
Use TextTheme.

Need custom app-specific theme colors?
Use ThemeExtension.

Need spacing/radius/duration consistency?
Use custom design tokens.

Need widget-specific global styling?
Use component themes.
```

Most professional Flutter apps organize themes like this:

```txt
lib/core/theme/
├── app_theme.dart
├── app_colors.dart
├── app_text_theme.dart
├── app_spacing.dart
├── app_radius.dart
├── app_durations.dart
└── app_icon_sizes.dart
```

The final goal is:

```txt
Do not style every widget manually.
Create a central design system.
Use theme values everywhere.
Make light/dark mode easy.
Keep the app consistent and maintainable.
```

[1]: https://docs.flutter.dev/cookbook/design/themes "Use themes to share colors and font styles"
[2]: https://api.flutter.dev/flutter/material/ThemeData-class.html "ThemeData class - material library - Dart API"
[3]: https://api.flutter.dev/flutter/material/ColorScheme-class.html "ColorScheme class - material library - Dart API"
[4]: https://docs.flutter.dev/release/breaking-changes/theme-data-accent-properties "ThemeData's accent properties have been deprecated"
[5]: https://docs.flutter.dev/release/breaking-changes/new-color-scheme-roles "Introduce new ColorScheme roles for Material 3"
[6]: https://api.flutter.dev/flutter/material/TextTheme-class.html "TextTheme class - material library - Dart API"
[7]: https://api.flutter.dev/flutter/material/ThemeExtension-class.html "ThemeExtension class - material library - Dart API"

---

⬅️ [Previous: Module 18](../18-Material3&Cupertino/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 20](../20-Assets&Media/Readme.md) ➡️
