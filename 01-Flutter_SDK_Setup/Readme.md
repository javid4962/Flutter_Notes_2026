# Flutter Setup

## Topics: Install Flutter SDK, `flutter doctor`, Device/Emulator Setup, FVM, First Run

## 1. Introduction

Before writing Flutter code, a developer must prepare the development environment.

Flutter setup mainly includes:

1. Installing Flutter SDK
2. Installing Android Studio / VS Code
3. Setting environment variables
4. Running `flutter doctor`
5. Setting up emulator or physical device
6. Running the first Flutter app
7. Using FVM to manage Flutter versions

Flutter officially supports building apps from a single codebase for multiple platforms such as Android, iOS, web, desktop, and embedded devices. ([Flutter][1])

---

# 2. Install Flutter SDK

## What is Flutter SDK?

Flutter SDK is the main software package required to build Flutter applications.

It contains:

| Component                  | Purpose                                       |
| -------------------------- | --------------------------------------------- |
| Flutter framework          | UI widgets and app framework                  |
| Dart SDK                   | Dart programming language tools               |
| Flutter CLI                | Commands like `flutter doctor`, `flutter run` |
| DevTools support           | Debugging and performance tools               |
| Platform tools integration | Android, iOS, web, desktop support            |

Official Flutter installation requires setting up the SDK and adding Flutter’s `bin` folder to the system `PATH`, so the `flutter` command works from terminal. ([Flutter][2])

---

## Windows Installation Steps

### Step 1: Download Flutter SDK

Download the Flutter SDK from the official Flutter install page.

Extract it to a simple path like:

```txt
C:\src\flutter
```

Avoid paths like:

```txt
C:\Program Files\flutter
```

because spaces and admin permissions can create problems.

---

### Step 2: Add Flutter to PATH

Add this path to Environment Variables:

```txt
C:\src\flutter\bin
```

After adding PATH, restart Command Prompt / PowerShell / Android Studio.

Check installation:

```bash
flutter --version
```

---

### Step 3: Install Android Studio

Android Studio is needed mainly for:

| Tool             | Why needed                  |
| ---------------- | --------------------------- |
| Android SDK      | Build Android apps          |
| Android Emulator | Run virtual Android devices |
| Platform Tools   | Includes `adb`              |
| SDK Manager      | Manage Android APIs         |
| Device Manager   | Create and run emulators    |

Flutter documentation clearly says installing only the Android Studio Flutter plugin is not enough. You must also install the Flutter SDK and add its `bin` folder to PATH. ([Flutter][3])

---

# 3. `flutter doctor`

## What is `flutter doctor`?

`flutter doctor` checks whether your system is ready for Flutter development.

Run:

```bash
flutter doctor
```

It checks:

| Section           | Meaning                            |
| ----------------- | ---------------------------------- |
| Flutter           | Flutter SDK installation           |
| Android toolchain | Android SDK, licenses, build tools |
| Chrome            | Web development support            |
| Visual Studio     | Windows desktop support            |
| Android Studio    | IDE setup                          |
| VS Code           | VS Code Flutter extension          |
| Connected device  | Physical device/emulator           |

Flutter documentation recommends running `flutter doctor` to check Android development setup issues and then completing the tasks shown in the output. ([Flutter][3])

---

## Example Output

```bash
Doctor summary:
[✓] Flutter
[✓] Android toolchain
[✓] Chrome
[✓] Android Studio
[✓] VS Code
[✓] Connected device
```

Meaning:

```txt
Your Flutter setup is ready.
```

---

## Common `flutter doctor` Issues

### Issue 1: Android licenses not accepted

Error may look like:

```txt
Android license status unknown.
```

Fix:

```bash
flutter doctor --android-licenses
```

Then press `y` for all license agreements.

Flutter official Android setup also mentions accepting Android SDK licenses using this command. ([Flutter][3])

---

### Issue 2: Flutter command not recognized

Error:

```txt
'flutter' is not recognized as an internal or external command
```

Reason:

```txt
Flutter bin path is not added to PATH.
```

Fix:

```txt
Add C:\src\flutter\bin to Environment Variables.
```

Then restart terminal.

---

### Issue 3: No devices found

Error:

```bash
No connected devices
```

Possible reasons:

| Reason                        | Fix                                |
| ----------------------------- | ---------------------------------- |
| Emulator not started          | Start emulator from Device Manager |
| USB debugging disabled        | Enable USB debugging               |
| ADB issue                     | Run `adb devices`                  |
| Device permission not allowed | Accept RSA popup on phone          |
| Platform tools missing        | Install Android SDK Platform-Tools |

---

# 4. Device / Emulator Setup

Flutter apps can run on:

1. Android emulator
2. Physical Android device
3. Chrome browser
4. Windows/macOS/Linux desktop
5. iOS simulator, only on macOS

For Android development, Flutter supports running apps on either a physical Android device or Android Emulator. ([Flutter][3])

---

## A. Android Emulator Setup

### Step 1: Open Android Studio

Go to:

```txt
Tools > Device Manager
```

or from the welcome screen:

```txt
More Actions > Virtual Device Manager
```

---

### Step 2: Create Virtual Device

Click:

```txt
Create Device
```

Choose a device:

```txt
Pixel 7 / Pixel 8 / Medium Phone
```

---

### Step 3: Select Android System Image

Choose a recommended Android API image.

Flutter’s current Android setup documentation mentions verifying the latest Android SDK platform and required SDK tools such as Build-Tools, Command-line Tools, Emulator, Platform-Tools, CMake, and NDK Side by side. ([Flutter][3])

---

### Step 4: Start Emulator

Click the Run button in Device Manager.

Then check:

```bash
flutter devices
```

Example:

```txt
emulator-5554 • sdk gphone64 x86 64 • android-x64
```

---

## B. Physical Android Device Setup

### Step 1: Enable Developer Options

On mobile:

```txt
Settings > About phone > Tap Build number 7 times
```

---

### Step 2: Enable USB Debugging

Go to:

```txt
Settings > Developer options > USB debugging ON
```

---

### Step 3: Connect Phone Using USB

Use a good data cable.

Then run:

```bash
flutter devices
```

or:

```bash
adb devices
```

Example:

```txt
List of devices attached
10BE671GS200081 device
```

If it shows:

```txt
unauthorized
```

unlock the phone and allow USB debugging permission.

---

# 5. Android Studio / VS Code Setup

## Android Studio Flutter Plugin

Install Flutter plugin:

```txt
File > Settings > Plugins > Marketplace > Search Flutter > Install
```

The Dart plugin usually installs along with it.

Flutter’s Android Studio documentation explains installing the Flutter plugin from Marketplace and restarting the IDE after installation. ([Flutter][4])

---

## VS Code Extensions

Install:

| Extension | Purpose                     |
| --------- | --------------------------- |
| Flutter   | Flutter development support |
| Dart      | Dart language support       |

After installation, open terminal and run:

```bash
flutter doctor
```

---

# 6. FVM for Version Management

## What is FVM?

FVM means:

```txt
Flutter Version Management
```

It is used to manage multiple Flutter SDK versions on one system.

Example:

| Project         | Flutter Version       |
| --------------- | --------------------- |
| Old client app  | Flutter 3.22          |
| Current app     | Flutter 3.32          |
| New testing app | Flutter latest stable |

Without FVM, switching Flutter versions manually can become confusing.

FVM manages Flutter SDK versions per project and helps maintain consistent builds across a team. ([Dart packages][5])

---

## Why Use FVM?

Use FVM when:

1. Different projects need different Flutter versions
2. You work in a team
3. You want stable builds
4. You do not want global Flutter upgrades to break old projects
5. You test apps on beta/stable Flutter versions

FVM official documentation recommends installing Flutter globally first, then using FVM to manage Flutter versions per project. ([FVM][6])

---

## Install FVM

Using Dart pub:

```bash
dart pub global activate fvm
```

Make sure Dart pub global bin is added to PATH.

On Windows, the path is usually:

```txt
C:\Users\<YourName>\AppData\Local\Pub\Cache\bin
```

---

## Basic FVM Commands

### Check FVM version

```bash
fvm --version
```

---

### Install a Flutter version

```bash
fvm install stable
```

or:

```bash
fvm install 3.32.0
```

---

### Use Flutter version in a project

Go inside your project folder:

```bash
cd my_app
```

Run:

```bash
fvm use stable
```

or:

```bash
fvm use 3.32.0
```

This creates FVM configuration files inside the project.

---

### Run Flutter using FVM

Instead of:

```bash
flutter run
```

use:

```bash
fvm flutter run
```

Instead of:

```bash
flutter pub get
```

use:

```bash
fvm flutter pub get
```

Instead of:

```bash
flutter doctor
```

use:

```bash
fvm flutter doctor
```

---

## FVM Folder Structure

After using FVM, project may contain:

```txt
.fvm/
fvm_config.json
```

Example:

```json
{
  "flutterSdkVersion": "stable"
}
```

Meaning:

```txt
This project uses the stable Flutter SDK through FVM.
```

---

# 7. First Flutter Run

## Step 1: Create New Flutter Project

```bash
flutter create first_app
```

Using FVM:

```bash
fvm flutter create first_app
```

---

## Step 2: Open Project

```bash
cd first_app
```

---

## Step 3: Check Devices

```bash
flutter devices
```

Using FVM:

```bash
fvm flutter devices
```

Example output:

```txt
Chrome
Windows
V2339 Android device
emulator-5554
```

---

## Step 4: Run App

```bash
flutter run
```

Using FVM:

```bash
fvm flutter run
```

If multiple devices are connected:

```bash
flutter run -d emulator-5554
```

or:

```bash
flutter run -d chrome
```

---

## Step 5: Hot Reload

After the app starts, change some text in `lib/main.dart`.

Then press:

```txt
r
```

in terminal.

Hot reload updates the UI without restarting the full app.

Flutter promotes hot reload as a productivity feature that lets developers see changes quickly without losing state. ([Flutter][1])

---

# 8. First App Folder Structure

After creating a Flutter project:

```txt
first_app/
│
├── android/
├── ios/
├── lib/
│   └── main.dart
├── test/
├── pubspec.yaml
└── README.md
```

## Important Files

| File / Folder   | Meaning                     |
| --------------- | --------------------------- |
| `lib/main.dart` | Main Dart file              |
| `pubspec.yaml`  | Dependencies, assets, fonts |
| `android/`      | Android native project      |
| `ios/`          | iOS native project          |
| `test/`         | Testing files               |
| `build/`        | Generated build files       |

---

# 9. Simple First App Code

Open:

```txt
lib/main.dart
```

Replace code with:

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyFirstApp());
}

class MyFirstApp extends StatelessWidget {
  const MyFirstApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'First Flutter App',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter First Run'),
        ),
        body: const Center(
          child: Text(
            'Hello Flutter!',
            style: TextStyle(fontSize: 28),
          ),
        ),
      ),
    );
  }
}
```

---

## Code Explanation

### `main()`

```dart
void main() {
  runApp(const MyFirstApp());
}
```

`main()` is the starting point of every Dart app.

---

### `runApp()`

```dart
runApp(const MyFirstApp());
```

This loads the root widget into the screen.

---

### `MaterialApp`

```dart
MaterialApp(...)
```

Provides app-level configuration like:

| Property                     | Purpose                  |
| ---------------------------- | ------------------------ |
| `title`                      | App title                |
| `theme`                      | App theme                |
| `home`                       | First screen             |
| `routes`                     | Navigation setup         |
| `debugShowCheckedModeBanner` | Shows/hides debug banner |

---

### `Scaffold`

```dart
Scaffold(...)
```

Provides basic screen structure:

| Property               | Purpose           |
| ---------------------- | ----------------- |
| `appBar`               | Top bar           |
| `body`                 | Main content      |
| `drawer`               | Side menu         |
| `floatingActionButton` | Floating button   |
| `bottomNavigationBar`  | Bottom navigation |

---

# 10. Setup Flow Summary

```txt
Install Flutter SDK
        ↓
Add Flutter bin to PATH
        ↓
Install Android Studio
        ↓
Install Android SDK tools
        ↓
Accept Android licenses
        ↓
Run flutter doctor
        ↓
Setup emulator or physical device
        ↓
Run flutter devices
        ↓
Create Flutter project
        ↓
Run flutter run
```

---

# 11. Important Commands

| Command                             | Use                              |
| ----------------------------------- | -------------------------------- |
| `flutter --version`                 | Check Flutter version            |
| `flutter doctor`                    | Check setup problems             |
| `flutter doctor --android-licenses` | Accept Android licenses          |
| `flutter devices`                   | Show connected devices           |
| `flutter create app_name`           | Create new app                   |
| `flutter run`                       | Run app                          |
| `flutter pub get`                   | Download dependencies            |
| `flutter clean`                     | Clean build cache                |
| `flutter upgrade`                   | Upgrade Flutter                  |
| `fvm install stable`                | Install Flutter stable using FVM |
| `fvm use stable`                    | Use stable version in project    |
| `fvm flutter run`                   | Run project using FVM            |

---

# 12. Common Beginner Mistakes

## Mistake 1: Installing only Android Studio

Android Studio alone is not enough. You also need Flutter SDK.

---

## Mistake 2: Forgetting PATH

If PATH is missing, terminal cannot recognize:

```bash
flutter
```

---

## Mistake 3: Not accepting Android licenses

Always run:

```bash
flutter doctor --android-licenses
```

---

## Mistake 4: Using charging-only USB cable

Some USB cables only charge and do not transfer data.

Use a proper data cable.

---

## Mistake 5: Running app without device

Before running:

```bash
flutter run
```

check:

```bash
flutter devices
```

---

## Mistake 6: Mixing global Flutter and FVM Flutter

If project uses FVM, prefer:

```bash
fvm flutter run
```

not:

```bash
flutter run
```

---

# 13. Classroom Practice Tasks

## Task 1

Install Flutter SDK and run:

```bash
flutter --version
```

Expected result:

```txt
Flutter version should be displayed.
```

---

## Task 2

Run:

```bash
flutter doctor
```

Write down all errors and fix them one by one.

---

## Task 3

Create an emulator and verify:

```bash
flutter devices
```

---

## Task 4

Create first app:

```bash
flutter create my_first_app
cd my_first_app
flutter run
```

---

## Task 5

Change text from:

```dart
Hello Flutter!
```

to:

```dart
Welcome to Flutter Development!
```

Then press:

```txt
r
```

for hot reload.

---

# 14. Final Checklist

Before starting Flutter development, your system should pass this checklist:

| Check                                | Status |
| ------------------------------------ | ------ |
| Flutter SDK installed                | ✅      |
| Flutter added to PATH                | ✅      |
| Android Studio installed             | ✅      |
| Android SDK installed                | ✅      |
| Android licenses accepted            | ✅      |
| Emulator created                     | ✅      |
| Physical device detected             | ✅      |
| `flutter doctor` has no major errors | ✅      |
| First app runs successfully          | ✅      |
| FVM installed for version management | ✅      |

---

# 15. Simple Teaching Summary

Flutter setup is not only about installing Flutter. It is a complete environment setup.

A Flutter developer needs:

```txt
Flutter SDK + Dart + Android SDK + IDE + Device/Emulator
```

`flutter doctor` is your setup checking tool.

FVM is your version control tool for Flutter SDK.

The first successful command every beginner should aim for is:

```bash
flutter run
```

Once the first app runs successfully, the system is ready for Flutter development.

[1]: https://flutter.dev/?utm_source=chatgpt.com "Flutter - Build apps for any screen"
[2]: https://docs.flutter.dev/install "Install Flutter"
[3]: https://docs.flutter.dev/platform-integration/android/setup "Set up Android development"
[4]: https://docs.flutter.dev/tools/android-studio "Android Studio and IntelliJ"
[5]: https://pub.dev/packages/fvm "fvm | Dart package"
[6]: https://fvm.app/documentation/getting-started/installation "Installation – FVM"
