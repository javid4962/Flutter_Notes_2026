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

## macOS Installation Steps

1. Download the Flutter SDK macOS archive matching your chip (**Apple Silicon `arm64`** or **Intel `x64`**) or install via VS Code / Homebrew (`brew install --cask flutter`).
2. Extract to a clean directory such as:

```bash
unzip ~/Downloads/flutter_macos_arm64_3.x.x-stable.zip -d ~/development/
```

3. Add Flutter to your shell `PATH` in `~/.zshrc`:

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
```

4. Reload your shell and verify:

```bash
source ~/.zshrc
flutter --version
```

5. For iOS & macOS app builds, install **Xcode** from the Mac App Store, configure command-line tools, and install **CocoaPods**:

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
sudo gem install cocoapods
```

---

## Linux Installation Steps

1. Install required system tools (Debian/Ubuntu example):

```bash
sudo apt-get update -y
sudo apt-get install -y curl git unzip xz-utils zip libglu1-mesa
```

2. For Linux desktop builds, also install:

```bash
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev
```

3. Download and extract the Flutter Linux tarball:

```bash
tar -xf ~/Downloads/flutter_linux_3.x.x-stable.tar.xz -C ~/development/
```

4. Add Flutter to `~/.bashrc` (or `~/.zshrc`):

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
```

---

## Web & Windows Desktop Setup

- **Flutter Web**: Install **Google Chrome**. Flutter automatically detects Chrome and enables `flutter run -d chrome`.
- **Windows Desktop**: Install **Visual Studio 2022** (Community or higher) and select the **"Desktop development with C++"** workload with its default components.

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

## Verbose Output (`flutter doctor -v`)

When a check fails and you need exact paths, SDK versions, or Java/JDK details, run:

```bash
flutter doctor -v
```

Example verbose snippet:

```txt
[✓] Flutter (Channel stable, 3.x.x, on Microsoft Windows [Version 10.0.22631], locale en-US)
    • Flutter version 3.x.x on channel stable at C:\src\flutter
    • Upstream repository https://github.com/flutter/flutter.git
    • Dart version 3.x.x
[✓] Android toolchain - develop for Android devices (Android SDK version 35.0.0)
    • Android SDK at C:\Users\<Name>\AppData\Local\Android\Sdk
    • Java binary at: C:\Program Files\Android\Android Studio\jbr\bin\java
```

Use `flutter doctor -v` whenever you need to verify which **Java JDK**, **Android SDK path**, or **Flutter channel** is active.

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

## C. Wireless Android Debugging (`adb pair` / `adb connect`)

On Android 11+, you can run Flutter apps over Wi-Fi without a USB cable:

1. Connect phone and laptop to the same Wi-Fi network.
2. On the phone go to **Settings > Developer options > Wireless debugging > Pair device with pairing code**.
3. Run:

```bash
adb pair 192.168.1.25:37123
# Enter the 6-digit pairing code shown on your phone
adb connect 192.168.1.25:41234
flutter devices
```

---

## D. iOS Simulator Setup (macOS Only)

1. Open the Simulator app from Xcode or terminal:

```bash
open -a Simulator
```

2. Verify Flutter sees the booted simulator:

```bash
flutter devices
# Example: iPhone 16 Pro (mobile) • <UUID> • ios • com.apple.CoreSimulator.SimRuntime.iOS-18-x (simulator)
```

3. Run the app:

```bash
flutter run
```

---

## E. Web & Desktop Targets

```bash
flutter run -d chrome    # Run in Google Chrome
flutter run -d edge      # Run in Microsoft Edge
flutter run -d windows   # Run as native Windows desktop app
flutter run -d macos     # Run as native macOS desktop app
flutter run -d linux     # Run as native Linux desktop app
```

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

### List Available & Installed Versions

```bash
fvm releases   # Show all official Flutter SDK releases
fvm list       # Show Flutter versions cached locally by FVM
fvm remove 3.22.0  # Remove an unused cached version to free disk space
```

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

## FVM Folder Structure & IDE Setup

After using `fvm use`, FVM 3.x creates `.fvmrc` (and `.fvm/`):

```txt
.fvm/
.fvmrc
```

Example `.fvmrc`:

```json
{
  "flutter": "stable"
}
```

Older FVM setups may use `.fvm/fvm_config.json`:

```json
{
  "flutterSdkVersion": "stable"
}
```

### Pointing VS Code & Android Studio to FVM

To make IDE autocomplete and debugging use the FVM SDK instead of the global SDK, add `.vscode/settings.json`:

```json
{
  "dart.flutterSdkPath": ".fvm/flutter_sdk"
}
```

In Android Studio, go to **Settings > Languages & Frameworks > Flutter** and set **Flutter SDK path** to `<project>/.fvm/flutter_sdk`. Also add `.fvm/` (except `.fvm/fvm_config.json` or `.fvmrc`) to `.gitignore`.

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

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyFirstApp root widget.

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

# 11. Important Commands (Explained with Examples)

| Command | Use |
| --- | --- |
| `flutter --version` | Check Flutter & Dart SDK versions |
| `flutter doctor` | Check setup problems |
| `flutter doctor --android-licenses` | Accept Android SDK licenses |
| `flutter devices` | Show connected devices & simulators |
| `flutter create app_name` | Create new Flutter project |
| `flutter run` | Run app in debug mode |
| `flutter pub get` | Download dependencies from `pubspec.yaml` |
| `flutter clean` | Delete `build/` and `.dart_tool/` caches |
| `flutter upgrade` | Upgrade Flutter SDK on current channel |
| `flutter channel` | View or switch SDK release channel |
| `flutter analyze` | Check code for lints and static errors |
| `flutter test` | Run unit and widget tests |
| `flutter build` | Compile release APK/AppBundle/IPA/Web |

### Detailed Command Examples

#### 1. `flutter create` (with options)

```bash
flutter create --org com.mycompany --platforms=android,ios,web shop_app
```

Creates `shop_app` with package ID `com.mycompany.shop_app` and only Android, iOS, and Web platform folders.

#### 2. `flutter run` (modes & targets)

```bash
flutter run -d emulator-5554          # Target a specific device
flutter run --profile                 # Measure real UI performance (no debug overhead)
flutter run --release                 # Run compiled release build on device
flutter run --dart-define=ENV=staging # Pass compile-time environment values
```

#### 3. `flutter pub get` & `flutter pub add`

```bash
flutter pub add http         # Adds latest compatible http package to pubspec.yaml
flutter pub add --dev mockito # Adds package under dev_dependencies
flutter pub get              # Downloads packages listed in pubspec.yaml
flutter pub outdated         # Checks for newer package versions
```

#### 4. `flutter clean`

```bash
flutter clean
flutter pub get
```

Deletes stale `build/` artifacts. Run this when native Android/iOS builds fail mysteriously after updating dependencies or assets.

#### 5. `flutter channel` & `flutter upgrade`

```bash
flutter channel         # Shows current channel (* stable, beta, master)
flutter channel stable  # Switches to stable channel
flutter upgrade         # Upgrades Flutter SDK and Dart SDK
```

#### 6. `flutter analyze` & `flutter test`

```bash
flutter analyze   # Scans lib/ and test/ for warnings, unused imports, and type errors
flutter test      # Runs all *_test.dart files inside test/
```

#### 7. `flutter build` (Release Outputs)

```bash
flutter build apk --release       # Generates release Android APK
flutter build appbundle --release # Generates Google Play .aab bundle
flutter build web --release       # Generates static web bundle in build/web/
flutter build windows --release   # Generates Windows executable
```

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

[1]: https://flutter.dev/ "Flutter - Build apps for any screen"
[2]: https://docs.flutter.dev/install "Install Flutter"
[3]: https://docs.flutter.dev/platform-integration/android/setup "Set up Android development"
[4]: https://docs.flutter.dev/tools/android-studio "Android Studio and IntelliJ"
[5]: https://pub.dev/packages/fvm "fvm | Dart package"
[6]: https://fvm.app/documentation/getting-started/installation "Installation – FVM"

---

⬅️ [Previous: Module 00](../00-Course_Introduction_AI_Mobile_and_Flutter/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 02](../02-Project_Anatomy/Readme.md) ➡️
