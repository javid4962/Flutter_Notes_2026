# Flutter Project Basics

## Topics: Folder Structure, `pubspec.yaml`, `main()`, `runApp()`, `lib/` Organization, Assets & Fonts Declaration

---

# 1. Introduction

After creating a Flutter project, the first thing a developer must understand is the **project structure**.

A Flutter project is not only Dart files. It contains Android files, iOS files, web files, configuration files, assets, fonts, tests, and the main app code.

The most important beginner files are:

```txt
lib/main.dart
pubspec.yaml
assets/
android/
ios/
test/
```

Every Flutter project includes a `pubspec.yaml` file at the root of the project, and Flutter tooling uses it to understand project metadata, dependencies, assets, fonts, and other configuration. ([Flutter][1])

---

# 2. Flutter Project Folder Structure

When you create a Flutter project:

```bash
flutter create my_app
```

Flutter creates a folder structure like this:

```txt
my_app/
│
├── android/
├── ios/
├── lib/
│   └── main.dart
├── linux/
├── macos/
├── web/
├── windows/
├── test/
├── assets/
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
└── README.md
```

---

## 2.1 Important Folders

| Folder | Purpose | Key Files Inside |
| --- | --- | --- |
| `android/` | Native Android project files | `app/src/main/AndroidManifest.xml`, `app/build.gradle.kts` |
| `ios/` | Native iOS project files | `Runner/Info.plist`, `Runner/AppDelegate.swift`, `Podfile` |
| `lib/` | Main Flutter/Dart application code | `main.dart` and feature folders |
| `web/` | Web app configuration | `index.html`, `manifest.json`, `icons/` |
| `windows/` | Windows desktop configuration | `runner/main.cpp`, `CMakeLists.txt` |
| `macos/` | macOS desktop configuration | `Runner/Info.plist`, `Runner.xcodeproj` |
| `linux/` | Linux desktop configuration | `runner/main.cc`, `CMakeLists.txt` |
| `test/` | Unit and widget test files | `widget_test.dart` |
| `assets/` | Images, icons, JSON files, fonts (created by you) | `images/`, `fonts/`, `json/` |
| `build/` & `.dart_tool/` | Generated build artifacts and package caches (auto-generated) | Do not edit manually; keep in `.gitignore` |

### Detailed Breakdown of Key Folders

- **`android/`**: Holds Android-specific settings such as app permissions (`INTERNET`, `CAMERA` in `AndroidManifest.xml`), `applicationId`, `minSdk`, `targetSdk`, and signing configuration in `android/app/build.gradle.kts`.
- **`ios/`**: Holds iOS bundle identifier, camera/photo privacy descriptions (`NSCameraUsageDescription` in `ios/Runner/Info.plist`), and CocoaPods dependencies (`ios/Podfile`).
- **`web/`**: Holds `index.html` (initial loader, meta tags, title) and `manifest.json` (PWA icon and theme configuration).
- **`windows/`, `macos/`, `linux/`**: Native desktop shell runners (`C++`, `Swift`, `GTK/C++`) that host your compiled Flutter engine on desktop platforms.
- **`test/`**: Holds automated tests run with `flutter test`. Example `test/widget_test.dart`:

> **Assembly note** — Widget test. Replace my_app with the package name in pubspec.yaml and supply MyApp showing Hello Flutter.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Shows welcome title', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Hello Flutter'), findsOneWidget);
  });
}
```

---

## 2.2 Most Important Folder: `lib/`

The `lib/` folder is where Flutter developers spend most of their time.

Example:

```txt
lib/
└── main.dart
```

`main.dart` is usually the starting file of a Flutter app.

For a small app, keeping everything in `main.dart` is acceptable.

For a real app, we should organize `lib/` into multiple folders.

---

# 3. Important Project Files

## 3.1 `pubspec.yaml`

This is one of the most important files in a Flutter project.

It controls:

| Section          | Purpose                               |
| ---------------- | ------------------------------------- |
| Project name     | App/package name                      |
| Description      | Short project description             |
| Version          | App version                           |
| Environment      | Dart SDK constraints                  |
| Dependencies     | Packages used by the app              |
| Dev dependencies | Packages used only during development |
| Flutter section  | Assets, fonts, material design config |

Flutter documentation describes the pubspec as a YAML file containing metadata that Dart and Flutter tooling needs to know. YAML is human readable, but whitespace matters, so indentation must be correct. ([Flutter][1])

---

## 3.2 `pubspec.lock`

This file stores the exact resolved versions (and transitive dependencies) of packages installed in your project.

Example snippet:

```yaml
packages:
  http:
    dependency: "direct main"
    version: "1.5.0"
  provider:
    dependency: "direct main"
    version: "6.1.5"
```

- **For Flutter apps**: Commit `pubspec.lock` to Git so every developer and CI server builds with the exact same package versions.
- **For reusable Dart/Flutter packages**: Usually gitignored so package consumers resolve latest compatible versions.
- Never edit `pubspec.lock` manually; it updates automatically when you run `flutter pub get` or `flutter pub upgrade`.

---

## 3.3 `analysis_options.yaml`

This file controls Dart analyzer lints and compiler checks to catch bugs early and enforce clean code style.

Example with custom rules:

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"

linter:
  rules:
    prefer_const_constructors: true
    prefer_single_quotes: true
    avoid_print: true
    always_declare_return_types: true
```

Run checks anytime with:

```bash
flutter analyze
```

---

## 3.4 `README.md`, `.gitignore`, and `.metadata`

- **`README.md`**: Documents what the app does, setup steps, screenshots, and commands for GitHub visitors and teammates.
- **`.gitignore`**: Tells Git not to upload generated folders like `build/`, `.dart_tool/`, `.fvm/flutter_sdk`, or secret `.env` files.
- **`.metadata`**: Auto-generated by Flutter CLI to track the Flutter version and project type during `flutter create` / `flutter upgrade` migrations. Do not edit manually.

---

# 4. Understanding `pubspec.yaml`

A simple `pubspec.yaml` file looks like this:

```yaml
name: my_app
description: A new Flutter project.
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.8.0

dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
```

---

## 4.1 `name`

```yaml
name: my_app
```

This is the project/package name.

Rules:

```txt
Use lowercase letters.
Use underscores instead of spaces.
Do not use special symbols.
```

Correct:

```yaml
name: food_delivery_app
```

Wrong:

```yaml
name: Food Delivery App
```

---

## 4.2 `description`

```yaml
description: A new Flutter project.
```

This gives a short description of the project.

Example:

```yaml
description: A food ordering application built with Flutter.
```

---

## 4.3 `publish_to`

```yaml
publish_to: 'none'
```

This means the project is private and will not be published as a Dart package.

For normal Flutter apps, this is commonly kept as:

```yaml
publish_to: 'none'
```

---

## 4.4 `version`

```yaml
version: 1.0.0+1
```

This contains two parts:

```txt
1.0.0 + 1
```

| Part    | Meaning                  |
| ------- | ------------------------ |
| `1.0.0` | User-visible app version |
| `+1`    | Internal build number    |

Example:

```yaml
version: 1.0.1+2
```

Meaning:

```txt
Version name: 1.0.1
Build number: 2
```

---

## 4.5 `environment`

```yaml
environment:
  sdk: ^3.8.0
```

This tells which Dart SDK version range the project supports.

---

## 4.6 `dependencies`

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
```

Dependencies are packages required by the app.

Example:

```yaml
dependencies:
  flutter:
    sdk: flutter

  provider: ^6.1.5
  http: ^1.5.0
```

After adding packages, run:

```bash
flutter pub get
```

### Version Constraints & Dependency Sources Explained

| Syntax | Meaning | Example |
| --- | --- | --- |
| Caret (`^1.5.0`) | Compatible updates (`>=1.5.0 <2.0.0`) | `http: ^1.5.0` |
| Exact (`1.5.0`) | Locks strictly to `1.5.0` | `intl: 0.20.2` |
| `any` | Lets another SDK package pin the version | `intl: any` |
| Local `path` | Uses a local package folder on your machine | `path: ../shared_ui` |
| `git` | Pulls directly from a Git repository | `url: https://github.com/...` |

Useful CLI shortcuts:

```bash
flutter pub add provider          # Adds latest compatible version
flutter pub remove provider       # Removes package from pubspec.yaml
flutter pub outdated              # Lists newer available versions
flutter pub upgrade               # Upgrades packages within constraints
```

---

## 4.7 `dev_dependencies`

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^5.0.0
```

These packages are used during development and testing.

They are not usually part of the final app logic.

---

## 4.8 `flutter` Section

```yaml
flutter:
  uses-material-design: true
```

This section is used for Flutter-specific configuration.

Examples:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/

  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
```

Flutter uses `pubspec.yaml` to identify assets required by the app, and asset paths are written relative to the `pubspec.yaml` file. ([Flutter][2])

---

# 5. YAML Indentation Rules

`pubspec.yaml` is very sensitive to spaces.

Correct:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

Wrong:

```yaml
flutter:
uses-material-design: true
assets:
- assets/images/
```

## Important Rules

1. Use spaces, not tabs.
2. Keep proper indentation.
3. Child properties must be indented.
4. List items use `-`.
5. After editing `pubspec.yaml`, run:

```bash
flutter pub get
```

---

# 6. `main()` Function

## What is `main()`?

`main()` is the entry point of a Dart program.

In Flutter, app execution starts from `main()`.

Example:

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
void main() {
  runApp(const MyApp());
}
```

When you run the app, Dart first executes the `main()` function.

---

## Simple Real-Life Meaning

Think of `main()` like the **main gate** of a building.

Before entering a building, people come through the main gate.

Similarly, before a Flutter app starts, execution enters through `main()`.

---

## Example

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}
```

Here:

> **Assembly note** — Signature only. Add a function body before running it.

```dart
void main()
```

means:

```txt
This function starts the application.
```

### Async `main()` and `WidgetsFlutterBinding.ensureInitialized()`

When your app needs to initialize plugins (such as `SharedPreferences`, `Firebase.initializeApp()`, or orientation locks) **before** calling `runApp()`, make `main()` `async` and call `WidgetsFlutterBinding.ensureInitialized()` first:

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safe to call platform channels / plugins now
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const MyApp());
}
```

---

# 7. `runApp()`

## What is `runApp()`?

`runApp()` is a Flutter function that takes a widget and attaches it to the screen.

The official Flutter API describes `runApp()` as a function that inflates the given widget and attaches it to the view. ([Flutter API Docs][3])

Example:

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
void main() {
  runApp(const MyApp());
}
```

Here:

```dart
const MyApp()
```

is the root widget of the application.

---

## Simple Meaning

```dart
runApp(const MyApp());
```

means:

```txt
Flutter, please start the app and show MyApp on the screen.
```

---

## Important Point

`runApp()` needs a widget.

Correct:

```dart
runApp(const MyApp());
```

Wrong:

```dart
runApp();
```

Wrong:

```dart
runApp("Hello");
```

Because `"Hello"` is a String, not a Widget.

---

# 8. Complete First App Example

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Folder Structure Demo',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('My First App'),
        ),
        body: const Center(
          child: Text(
            'Hello Flutter',
            style: TextStyle(fontSize: 26),
          ),
        ),
      ),
    );
  }
}
```

---

## Code Explanation

### Import Material Package

```dart
import 'package:flutter/material.dart';
```

This gives access to common Material Design widgets like:

```txt
MaterialApp
Scaffold
AppBar
Text
Center
Column
Row
Container
```

`MaterialApp` is a convenience widget for apps that use Material Design and wraps common widgets needed for Material-style applications. ([Flutter API Docs][4])

---

### `main()`

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
void main() {
  runApp(const MyApp());
}
```

This starts the app.

---

### `MyApp`

```dart
class MyApp extends StatelessWidget
```

This creates a custom widget.

A `StatelessWidget` is a widget that does not require mutable state and describes part of the UI by building other widgets. ([Flutter API Docs][5])

---

### `build()`

```dart
Widget build(BuildContext context)
```

The `build()` method returns the UI.

---

### `MaterialApp`

```dart
return MaterialApp(...)
```

This provides app-level setup.

Common properties:

| Property                     | Use                    |
| ---------------------------- | ---------------------- |
| `title`                      | App title              |
| `home`                       | First screen           |
| `theme`                      | App theme              |
| `routes`                     | Navigation routes      |
| `debugShowCheckedModeBanner` | Hide/show debug banner |

---

### `Scaffold`

```dart
home: Scaffold(...)
```

`Scaffold` provides a basic screen layout.

It can contain:

```txt
AppBar
Body
Drawer
FloatingActionButton
BottomNavigationBar
```

---

# 9. `lib/` Folder Organization

For small apps:

```txt
lib/
└── main.dart
```

For real apps, this becomes hard to manage.

So we divide the code into folders.

---

## 9.1 Beginner-Friendly `lib/` Structure

```txt
lib/
│
├── main.dart
├── app.dart
│
├── screens/
│   ├── home_screen.dart
│   ├── login_screen.dart
│   └── profile_screen.dart
│
├── widgets/
│   ├── custom_button.dart
│   └── custom_text_field.dart
│
├── models/
│   └── product_model.dart
│
├── services/
│   └── api_service.dart
│
├── providers/
│   └── auth_provider.dart
│
├── utils/
│   ├── app_colors.dart
│   └── app_constants.dart
│
└── routes/
    └── app_routes.dart
```

---

## 9.2 Folder Meanings

| Folder       | Purpose                            |
| ------------ | ---------------------------------- |
| `screens/`   | Full pages/screens                 |
| `widgets/`   | Reusable UI components             |
| `models/`    | Data classes                       |
| `services/`  | API, Firebase, local storage logic |
| `providers/` | State management classes           |
| `utils/`     | Constants, colors, helpers         |
| `routes/`    | App navigation routes              |

---

## 9.3 Example: `main.dart`

> **Assembly note** — Multi-file example. Put the root widget MyApp in lib/app.dart beside lib/main.dart.

```dart
import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  runApp(const MyApp());
}
```

---

## 9.4 Example: `app.dart`

```dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Organized App',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
```

---

## 9.5 Example: `screens/home_screen.dart`

```dart
import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen'),
      ),
      body: Center(
        child: CustomButton(
          title: 'Click Me',
          onPressed: () {
            print('Button clicked');
          },
        ),
      ),
    );
  }
}
```

---

## 9.6 Example: `widgets/custom_button.dart`

```dart
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const CustomButton({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(title),
    );
  }
}
```

---

# 10. Why Organize `lib/`?

## Bad Structure

```txt
lib/
└── main.dart
```

If all code is inside `main.dart`, the file becomes very long.

Problems:

```txt
Hard to read
Hard to debug
Hard to reuse widgets
Hard to maintain
Hard for team development
```

---

## Good Structure

```txt
lib/
├── main.dart
├── screens/
├── widgets/
├── models/
├── services/
└── utils/
```

Benefits:

```txt
Clean code
Easy maintenance
Reusable widgets
Better teamwork
Easy debugging
Professional project structure
```

---

# 11. Assets in Flutter

## What are Assets?

Assets are files bundled with your app.

Examples:

```txt
Images
Icons
JSON files
Audio files
Videos
Fonts
```

Common asset folder:

```txt
assets/
├── images/
├── icons/
├── fonts/
└── json/
```

Flutter uses the `pubspec.yaml` file at the project root to identify assets needed by the app. ([Flutter][2])

---

## 11.1 Asset Folder Example

```txt
my_app/
│
├── assets/
│   ├── images/
│   │   ├── logo.png
│   │   └── food.png
│   │
│   ├── icons/
│   │   └── home_icon.png
│   │
│   └── json/
│       └── products.json
│
└── pubspec.yaml
```

---

## 11.2 Declaring Assets in `pubspec.yaml`

### Single File Declaration

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/logo.png
```

---

### Full Folder Declaration

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/icons/
    - assets/json/
```

To include all assets under a directory, Flutter supports specifying the directory path with `/` at the end. ([Flutter][2])

---

## 11.3 Using Image Asset

```dart
Image.asset('assets/images/logo.png')
```

Example:

```dart
import 'package:flutter/material.dart';

class ImageExampleScreen extends StatelessWidget {
  const ImageExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Image Example'),
      ),
      body: Center(
        child: Image.asset(
          'assets/images/logo.png',
          width: 180,
          height: 180,
        ),
      ),
    );
  }
}
```

### Loading JSON or Text Assets with `rootBundle`

Assets are not limited to images. To read a JSON or text file declared under `assets:` in `pubspec.yaml`, use `rootBundle.loadString`:

```dart
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

Future<List<dynamic>> loadProductsJson() async {
  final jsonString = await rootBundle.loadString('assets/json/products.json');
  return jsonDecode(jsonString) as List<dynamic>;
}
```

---

# 12. Common Asset Errors

## Error 1: Unable to load asset

```txt
Unable to load asset: assets/images/logo.png
```

Possible reasons:

| Reason                        | Fix                                 |
| ----------------------------- | ----------------------------------- |
| File path is wrong            | Check exact folder and file name    |
| Asset not declared            | Add it in `pubspec.yaml`            |
| Indentation mistake           | Fix YAML spaces                     |
| Did not run `flutter pub get` | Run `flutter pub get`               |
| File extension mismatch       | Check `.png`, `.jpg`, `.jpeg`, etc. |

---

## Correct Example

Folder:

```txt
assets/images/logo.png
```

`pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/logo.png
```

Dart code:

```dart
Image.asset('assets/images/logo.png')
```

All three paths must match.

---

# 13. Fonts in Flutter

## What are Fonts?

Fonts control the style of text in the app.

Examples:

```txt
Poppins
Roboto
Montserrat
OpenSans
Lato
Nunito
```

Flutter lets you apply a custom font across the whole app or to individual widgets. The usual process is to import font files, declare them in `pubspec.yaml`, and then use them in the app. ([Flutter][7])

---

## 13.1 Font Folder Structure

```txt
assets/
└── fonts/
    ├── Poppins-Regular.ttf
    ├── Poppins-Bold.ttf
    └── Poppins-Italic.ttf
```

---

## 13.2 Declaring Fonts in `pubspec.yaml`

```yaml
flutter:
  uses-material-design: true

  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
        - asset: assets/fonts/Poppins-Italic.ttf
          style: italic
```

The font asset value is a relative path from `pubspec.yaml` to the font file, and Flutter includes declared font files in the app’s asset bundle during build. ([Flutter][7])

### Font Weights & Styles Reference

Map every `.ttf`/`.otf` file to its numeric `weight` (`100`–`900`) and `style` (`normal` or `italic`) so `FontWeight.w600` or `FontStyle.italic` picks the exact font file instead of faking bold/italic:

| `pubspec.yaml` `weight` | Dart `FontWeight` | Typical Filename |
| --- | --- | --- |
| `300` | `FontWeight.w300` | `Poppins-Light.ttf` |
| `400` (default) | `FontWeight.w400` / `FontWeight.normal` | `Poppins-Regular.ttf` |
| `500` | `FontWeight.w500` | `Poppins-Medium.ttf` |
| `600` | `FontWeight.w600` | `Poppins-SemiBold.ttf` |
| `700` | `FontWeight.w700` / `FontWeight.bold` | `Poppins-Bold.ttf` |

---

## 13.3 Apply Font to Whole App

```dart
MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    fontFamily: 'Poppins',
  ),
  home: const HomeScreen(),
)
```

---

## 13.4 Apply Font to One Text Widget

```dart
Text(
  'Hello Flutter',
  style: TextStyle(
    fontFamily: 'Poppins',
    fontSize: 28,
    fontWeight: FontWeight.bold,
  ),
)
```

---

# 14. Full Example with Assets and Fonts

## Folder Structure

```txt
my_app/
│
├── assets/
│   ├── images/
│   │   └── flutter_logo.png
│   │
│   └── fonts/
│       ├── Poppins-Regular.ttf
│       └── Poppins-Bold.ttf
│
├── lib/
│   └── main.dart
│
└── pubspec.yaml
```

---

## `pubspec.yaml`

```yaml
name: my_app
description: A Flutter project with assets and fonts.
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.8.0

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter

flutter:
  uses-material-design: true

  assets:
    - assets/images/

  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
```

---

## `lib/main.dart`

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assets and Fonts Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assets & Fonts'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/flutter_logo.png',
              width: 150,
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome to Flutter',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Using custom assets and fonts',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

# 15. Recommended Professional `lib/` Structure for Beginners

For your Flutter learning projects, use this structure:

```txt
lib/
│
├── main.dart
├── app.dart
│
├── screens/
│   ├── splash_screen.dart
│   ├── home_screen.dart
│   └── profile_screen.dart
│
├── widgets/
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   └── product_card.dart
│
├── models/
│   └── product_model.dart
│
├── utils/
│   ├── app_colors.dart
│   ├── app_text_styles.dart
│   └── app_images.dart
│
└── services/
    └── api_service.dart
```

---

## Example: `utils/app_images.dart`

```dart
class AppImages {
  static const String logo = 'assets/images/logo.png';
  static const String food = 'assets/images/food.png';
  static const String profile = 'assets/images/profile.png';
}
```

Usage:

```dart
Image.asset(AppImages.logo)
```

This avoids writing image paths again and again.

---

## Example: `utils/app_colors.dart`

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Colors.blue;
  static const Color background = Color(0xFFF5F5F5);
  static const Color textDark = Color(0xFF222222);
}
```

Usage:

```dart
Container(
  color: AppColors.background,
)
```

---

# 16. Best Practices

## For Folder Structure

Use clear names:

```txt
screens
widgets
models
services
utils
```

Avoid confusing names:

```txt
files
data1
newfolder
abc
common_stuff
```

---

## For `pubspec.yaml`

Always check indentation.

Correct:

```yaml
assets:
  - assets/images/
```

Wrong:

```yaml
assets:
- assets/images/
```

---

## For Assets

Use lowercase names.

Correct:

```txt
profile_image.png
home_banner.jpg
app_logo.png
```

Avoid:

```txt
Profile Image.PNG
Home Banner Final New.png
```

---

## For Fonts

Use proper font family names.

Example:

```yaml
fonts:
  - family: Poppins
    fonts:
      - asset: assets/fonts/Poppins-Regular.ttf
```

Then use:

```dart
fontFamily: 'Poppins'
```

The family name in Dart must match the family name in `pubspec.yaml`.

---

# 17. Common Beginner Mistakes

## Mistake 1: Wrong Asset Path

Folder:

```txt
assets/images/logo.png
```

Wrong code:

```dart
Image.asset('images/logo.png')
```

Correct code:

```dart
Image.asset('assets/images/logo.png')
```

---

## Mistake 2: Not Running `flutter pub get`

After editing `pubspec.yaml`, run:

```bash
flutter pub get
```

---

## Mistake 3: Wrong YAML Indentation

Wrong:

```yaml
flutter:
assets:
  - assets/images/
```

Correct:

```yaml
flutter:
  assets:
    - assets/images/
```

---

## Mistake 4: Font Family Name Mismatch

`pubspec.yaml`:

```yaml
family: Poppins
```

Wrong Dart:

```dart
fontFamily: 'poppins'
```

Correct Dart:

```dart
fontFamily: 'Poppins'
```

---

## Mistake 5: Keeping Everything in `main.dart`

Bad for large apps:

```txt
main.dart contains 2000 lines
```

Better:

```txt
main.dart
app.dart
screens/
widgets/
models/
services/
utils/
```

---

# 18. Practice Tasks

## Task 1: Create Project Structure

Create this structure:

```txt
lib/
├── main.dart
├── app.dart
├── screens/
│   └── home_screen.dart
└── widgets/
    └── custom_button.dart
```

---

## Task 2: Add Image Asset

Create:

```txt
assets/images/logo.png
```

Declare it:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/
```

Use it:

```dart
Image.asset('assets/images/logo.png')
```

---

## Task 3: Add Custom Font

Create:

```txt
assets/fonts/Poppins-Regular.ttf
```

Declare:

```yaml
flutter:
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
```

Use:

```dart
Text(
  'Custom Font Text',
  style: TextStyle(fontFamily: 'Poppins'),
)
```

---

## Task 4: Move Home Screen to Separate File

Create:

```txt
lib/screens/home_screen.dart
```

Move your `Scaffold` code there.

Then import it in `app.dart`.

---

# 19. Quick Revision

| Concept           | Meaning                                          |
| ----------------- | ------------------------------------------------ |
| Folder structure  | Organizes project files                          |
| `pubspec.yaml`    | Main project configuration file                  |
| `main()`          | Starting point of the app                        |
| `runApp()`        | Loads the root widget on screen                  |
| `lib/`            | Main Dart/Flutter code folder                    |
| `assets/`         | Images, icons, JSON, audio, etc.                 |
| Fonts             | Custom text styles used in app                   |
| `flutter pub get` | Downloads packages and updates asset/font config |

---

# 20. Final Summary

A Flutter project becomes easy to manage when the folder structure is clean.

The most important beginner flow is:

```txt
Create project
    ↓
Understand folders
    ↓
Write app code in lib/
    ↓
Manage dependencies in pubspec.yaml
    ↓
Declare assets and fonts
    ↓
Use assets in widgets
    ↓
Run flutter pub get
    ↓
Run the app
```

For every Flutter beginner, these files are the foundation:

```txt
lib/main.dart
pubspec.yaml
assets/
```

Once you understand these properly, learning widgets, navigation, state management, Firebase, and API integration becomes much easier.

[1]: https://docs.flutter.dev/tools/pubspec "Flutter pubspec options"
[2]: https://docs.flutter.dev/ui/assets/assets-and-images "Adding assets and images"
[3]: https://api.flutter.dev/flutter/widgets/runApp.html "runApp function - widgets library - Dart API"
[4]: https://api.flutter.dev/flutter/material/MaterialApp-class.html "MaterialApp class - material library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html "StatelessWidget class - widgets library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/Image-class.html "Image class - widgets library - Dart API"
[7]: https://docs.flutter.dev/cookbook/design/fonts "Use a custom font"

---

⬅️ [Previous: Module 01](../01-Flutter_SDK_Setup/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 03](../03-App_entry&MaterialApp/Readme.md) ➡️
