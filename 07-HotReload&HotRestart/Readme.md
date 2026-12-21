# Hot Reload, Hot Restart, State Persistence, State Reset, Debugging Workflow

## Topics :

```txt
Hot reload
Hot restart
What persists
When state resets
Debugging workflow
```

---

# 1. Introduction

Flutter gives developers two very useful development features:

```txt
Hot reload
Hot restart
```

Both are used while developing the app, but they are not the same.

Simple idea:

```txt
Hot reload = update code without losing current app state
Hot restart = restart app from the beginning and reset state
```

Flutter’s official documentation says hot reload loads code changes into the Dart VM or browser and rebuilds the widget tree while preserving app state. Hot restart loads code changes and restarts the Flutter app, so app state is lost. ([Flutter Documentation][1])

---

# 2. What is Hot Reload?

## Simple Definition

Hot reload updates the running app with new code changes without fully restarting the app.

Simple meaning:

```txt
Hot reload = quick UI/code update while keeping current app state
```

Example:

```dart
Text(
  'Hello Flutter',
  style: TextStyle(fontSize: 20),
)
```

Change it to:

```dart
Text(
  'Welcome to Flutter',
  style: TextStyle(fontSize: 30),
)
```

Then press hot reload.

The UI updates quickly.

---

## Hot Reload Shortcut

In terminal:

```txt
r
```

In VS Code:

```txt
Ctrl + F5 / hot reload button depending on setup
```

In Android Studio:

```txt
Hot Reload lightning icon
```

Flutter documentation notes that hot reload works by injecting updated source code files into the running Dart VM and then rebuilding the widget tree. ([Flutter Documentation][1])

---

# 3. What Hot Reload Preserves

Hot reload usually preserves the current app state.

Example:

```dart
int count = 10;
```

If the counter screen is currently showing:

```txt
Count: 10
```

and you change only the UI color or text style, hot reload keeps:

```txt
Count: 10
```

It does not reset back to zero.

---

## Example

```dart
Text(
  'Count: $count',
  style: const TextStyle(fontSize: 30),
)
```

Change style:

```dart
Text(
  'Count: $count',
  style: const TextStyle(
    fontSize: 40,
    color: Colors.blue,
  ),
)
```

After hot reload:

```txt
Count value remains same
Only UI style updates
```

---

# 4. What Hot Reload Does Not Do

Hot reload does not rerun:

```txt
main()
initState()
```

Flutter’s hot reload documentation clearly says hot reload does not rerun `main()` or `initState()`. ([Flutter Documentation][1])

---

## Example

```dart
@override
void initState() {
  super.initState();
  print('initState called');
}
```

When you hot reload:

```txt
initState is not called again
```

Because the existing State object is preserved.

---

# 5. When to Use Hot Reload

Use hot reload when changing:

```txt
Text
Color
Font size
Padding
Margin
Container design
Button design
AppBar title
Layout structure
Small UI logic
Widget arrangement
```

Example:

```dart
Container(
  color: Colors.red,
)
```

Change to:

```dart
Container(
  color: Colors.green,
)
```

Use hot reload.

---

# 6. What is Hot Restart?

## Simple Definition

Hot restart restarts the Flutter app from the beginning.

Simple meaning:

```txt
Hot restart = restart app and reset current state
```

Hot restart reloads code changes, restarts the Flutter app, and loses app state. ([Flutter Documentation][1])

---

## Hot Restart Shortcut

In terminal:

```txt
R
```

Capital `R`.

In IDE:

```txt
Hot Restart button
```

---

# 7. What Hot Restart Resets

Hot restart resets:

```txt
State variables
Current screen navigation stack
Text field values
Selected checkbox/radio values
Counter values
Temporary provider state
Temporary in-memory lists
Scroll position
Timers
Animation state
```

Example:

Before hot restart:

```txt
Count: 15
```

After hot restart:

```txt
Count: 0
```

because the app starts again from `main()`.

---

# 8. What Hot Restart Runs Again

Hot restart runs again:

```txt
main()
runApp()
createState()
initState()
didChangeDependencies()
build()
```

Example:

> **Assembly note** — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.

```dart
void main() {
  print('main called');
  runApp(const MyApp());
}
```

After hot restart:

```txt
main called
```

will print again.

---

# 9. Hot Reload vs Hot Restart

| Feature                          | Hot Reload  | Hot Restart                |
| -------------------------------- | ----------- | -------------------------- |
| Speed                            | Faster      | Slower than hot reload     |
| Preserves state                  | Yes         | No                         |
| Runs `main()` again              | No          | Yes                        |
| Runs `initState()` again         | No          | Yes                        |
| Keeps current screen             | Usually yes | Usually no                 |
| Resets counter/text field values | No          | Yes                        |
| Best for                         | UI changes  | App initialization changes |
| Command in terminal              | `r`         | `R`                        |

---

# 10. Simple Memory Trick

```txt
Hot reload = repaint/refresh current running app
Hot restart = restart app from main()
```

Another simple way:

```txt
Reload keeps memory.
Restart clears memory.
```

---

# 11. Example: Counter App

```dart
import 'package:flutter/material.dart';

void main() {
  print('main called');
  runApp(const CounterApp());
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CounterScreen(),
    );
  }
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int count = 0;

  @override
  void initState() {
    super.initState();
    print('initState called');
  }

  void increment() {
    setState(() {
      count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    print('build called');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hot Reload Demo'),
      ),
      body: Center(
        child: Text(
          'Count: $count',
          style: const TextStyle(fontSize: 30),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: increment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

## Test 1: Hot Reload

Steps:

```txt
Run app
Click + button 5 times
Count becomes 5
Change TextStyle fontSize from 30 to 40
Press hot reload
```

Result:

```txt
Count remains 5
UI style updates
main() is not called again
initState() is not called again
build() is called
```

---

## Test 2: Hot Restart

Steps:

```txt
Run app
Click + button 5 times
Count becomes 5
Press hot restart
```

Result:

```txt
Count becomes 0
main() runs again
initState() runs again
App starts fresh
```

---

# 12. What Persists?

## During Hot Reload

Usually persists:

```txt
State object values
Current screen
Navigation stack
Text field values
Scroll position
Provider/Bloc in-memory state
Selected tab
Checkbox/radio selections
```

Example:

```dart
int selectedIndex = 2;
```

After hot reload:

```txt
selectedIndex usually remains 2
```

---

## During Hot Restart

Usually does not persist:

```txt
State object values
Current screen
Navigation stack
Text field values
Scroll position
In-memory provider state
Temporary variables
```

After hot restart:

```txt
App starts again from initial route/home screen
```

---

## What Can Persist Even After Hot Restart?

Data saved outside app memory can persist.

Examples:

```txt
SharedPreferences
Local database
Hive
SQLite
Firebase/Firestore data
API server data
Secure storage
Files saved on device
```

Because this data is stored outside the current in-memory app state.

Example:

```txt
Counter in State variable → resets
Counter saved in SharedPreferences → can be loaded again
```

---

# 13. When State Resets

State resets when:

```txt
Hot restart is used
App is fully stopped and run again
Widget is removed from the tree
Key changes and Flutter treats widget as new
Parent rebuild replaces widget with different type
User logs out and app clears state
App process is killed
```

---

## Example: Widget Removed

```dart
if (showCounter) {
  CounterWidget();
}
```

If `showCounter` becomes false:

```txt
CounterWidget is removed
State is disposed
```

If later `showCounter` becomes true again:

```txt
New CounterWidget is created
State starts fresh
```

---

# 14. When Hot Reload May Not Work Properly

Hot reload is powerful, but not every change can be applied.

You may need hot restart when changing:

```txt
main() method logic
initState() initialization
Global variables initialization
Static field initializers
Enum/class structure changes in some cases
Plugin/native Android/iOS code
Asset declarations in pubspec.yaml
Font declarations in pubspec.yaml
Native permissions
Firebase initialization changes
Dependency/package changes
```

Flutter docs also mention that hot reload works only in debug mode. ([Flutter Documentation][2])

---

# 15. Hot Reload, Hot Restart, Full Restart

| Action       | Meaning                                | State     |
| ------------ | -------------------------------------- | --------- |
| Hot reload   | Inject code and rebuild widget tree    | Preserved |
| Hot restart  | Restart Dart app                       | Reset     |
| Full restart | Stop app and run again from device/IDE | Reset     |
| Rebuild app  | Recompile/install app again            | Reset     |

---

# 16. Practical Rule

Use this rule during development:

```txt
UI change → hot reload
State initialization change → hot restart
Native/dependency/config change → full restart
```

Examples:

| Change                            | Use                                     |
| --------------------------------- | --------------------------------------- |
| Text color                        | Hot reload                              |
| Padding                           | Hot reload                              |
| Button style                      | Hot reload                              |
| `initState()` API call logic      | Hot restart                             |
| `main()` Firebase setup           | Hot restart/full restart                |
| Add package in `pubspec.yaml`     | Stop/run again after `flutter pub get`  |
| Add permission in AndroidManifest | Full restart                            |
| Change app icon                   | Full rebuild                            |
| Add asset path                    | Usually restart after `flutter pub get` |

---

# 17. Debugging Workflow in Flutter

Debugging means finding and fixing problems in the app.

A good Flutter debugging workflow:

```txt
Read error
Reproduce issue
Check console logs
Use breakpoints
Inspect variables
Use Flutter DevTools
Fix code
Hot reload/restart
Test again
```

Flutter DevTools is Flutter’s official suite of performance and debugging tools for Dart and Flutter apps. ([Flutter DevTools][3])

---

# 18. Step-by-Step Debugging Workflow

## Step 1: Read the Error Carefully

Example error:

```txt
RenderFlex overflowed by 45 pixels on the bottom
```

Meaning:

```txt
Your UI content is larger than available space.
```

Possible fix:

```dart
SingleChildScrollView(
  child: Column(
    children: [...],
  ),
)
```

---

## Step 2: Reproduce the Problem

Ask:

```txt
When does the error happen?
On which screen?
After which button click?
On emulator or physical device?
Only after login?
Only with long text?
```

Debugging becomes easier when you know the exact steps.

---

## Step 3: Use `print()` or `debugPrint()`

Example:

```dart
debugPrint('Login button clicked');
debugPrint('Email: $email');
```

Use this to check:

```txt
Is function called?
Is value correct?
Is API response coming?
Is condition true or false?
```

Prefer `debugPrint()` for long logs because it handles long messages better than plain `print()`.

---

## Step 4: Use Breakpoints

In VS Code or Android Studio:

```txt
Click left side of code line
Run app in debug mode
When execution reaches that line, app pauses
Inspect variable values
Step over / step into code
```

Use breakpoints for:

```txt
Login logic
API response
Navigation issue
State update issue
Condition checking
Loop debugging
```

---

## Step 5: Use Flutter Inspector (With Debug Paint & Overflow Debugging)

Flutter Inspector helps inspect the live widget tree and layout constraints. You can also toggle visual helpers directly in Dart code:

> **Assembly note** — Debug entry point. Keep the widgets import for runApp and supply MyApp alongside the rendering import.

```dart
import 'package:flutter/rendering.dart';

void main() {
  debugPaintSizeEnabled = true; // Draws layout boundaries, padding, and alignment arrows
  runApp(const MyApp());
}
```

Use it to check:

```txt
Which widget is selected?
Padding/margin issue
Widget size and BoxConstraints
Layout structure
Parent-child relation
Overflow reason
```

---

## Step 6: Use DevTools & Build Modes (`kDebugMode`, `kProfileMode`, `kReleaseMode`)

Flutter DevTools can help with:

- **Widget Inspector**: Inspect properties, constraints, and rebuild counts.
- **Performance View**: Spot frame drops (jank above 16.6 ms at 60fps).
- **Memory View**: Detect undisposed controllers or image leaks.
- **Network View**: Inspect HTTP request URLs, headers, status codes, and response JSON.

### Checking Build Mode in Code

Flutter has three build modes: **Debug** (hot reload enabled), **Profile** (performance testing), and **Release** (production). Use `package:flutter/foundation.dart`:

```dart
import 'package:flutter/foundation.dart';

void logDebugOnly(String message) {
  if (kDebugMode) {
    debugPrint('[DEBUG] $message');
  }
}

// assert() runs ONLY in debug mode and is stripped completely in release builds:
assert(price >= 0, 'Price must not be negative');
```

---

# 19. Debugging Workflow Example: Button Not Working

Problem:

```txt
Button click does nothing
```

Debug steps:

## Step 1: Check `onPressed`

```dart
ElevatedButton(
  onPressed: () {
    debugPrint('Button clicked');
  },
  child: const Text('Login'),
)
```

If log does not show:

```txt
Button may be disabled or UI not receiving tap.
```

---

## Step 2: Check Function Call

```dart
void login() {
  debugPrint('login function called');
}
```

```dart
ElevatedButton(
  onPressed: login,
  child: const Text('Login'),
)
```

---

## Step 3: Check Values

```dart
debugPrint('Email: ${emailController.text}');
debugPrint('Password: ${passwordController.text}');
```

---

## Step 4: Check Conditions

```dart
if (emailController.text.isEmpty) {
  debugPrint('Email is empty');
  return;
}
```

---

## Step 5: Fix and Test

After fixing:

```txt
Hot reload if UI/logic small change
Hot restart if initialization changed
Full restart if config/dependency changed
```

---

# 20. Debugging Workflow Example: State Not Updating

Problem:

```txt
Count value changes in code but UI does not update
```

Wrong:

```dart
void increment() {
  count++;
}
```

Correct:

```dart
void increment() {
  setState(() {
    count++;
  });
}
```

Reason:

```txt
Without setState(), Flutter does not know UI should rebuild.
```

---

# 21. Debugging Workflow Example: API Repeats Again and Again

Problem:

```txt
API call repeatedly runs
```

Wrong:

```dart
@override
Widget build(BuildContext context) {
  fetchProducts();
  return Scaffold(...);
}
```

Reason:

```txt
build() can run many times.
So API call repeats.
```

Correct:

```dart
@override
void initState() {
  super.initState();
  fetchProducts();
}
```

---

# 22. Debugging Workflow Example: Hot Reload Not Updating

If hot reload does not show changes:

Check:

```txt
Did you save the file?
Are you editing the correct file?
Is the widget currently visible?
Did you change initState/main?
Did you change asset/pubspec/native config?
Is app running in debug mode?
```

Try in this order:

```txt
Hot reload
Hot restart
Stop app and run again
flutter clean
flutter pub get
flutter run
```

---

# 23. Common Commands

## Run app

```bash
flutter run
```

## Hot reload from terminal

```txt
r
```

## Hot restart from terminal

```txt
R
```

## Quit running app

```txt
q
```

## Clean build files

```bash
flutter clean
```

## Get packages

```bash
flutter pub get
```

## Run with device ID

```bash
flutter run -d device_id
```

## Analyze code

```bash
flutter analyze
```

---

# 24. Complete Demo for Class

```dart
import 'package:flutter/material.dart';

void main() {
  debugPrint('main called');
  runApp(const HotDemoApp());
}

class HotDemoApp extends StatelessWidget {
  const HotDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HotDemoScreen(),
    );
  }
}

class HotDemoScreen extends StatefulWidget {
  const HotDemoScreen({super.key});

  @override
  State<HotDemoScreen> createState() => _HotDemoScreenState();
}

class _HotDemoScreenState extends State<HotDemoScreen> {
  int count = 0;

  @override
  void initState() {
    super.initState();
    debugPrint('initState called');
  }

  void increment() {
    debugPrint('Before increment: $count');

    setState(() {
      count++;
    });

    debugPrint('After increment: $count');
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build called');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hot Reload vs Restart'),
      ),
      body: Center(
        child: Text(
          'Count: $count',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: increment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

# 25. Classroom Experiment

## Experiment 1: Hot Reload

1. Run the app.
2. Tap the plus button 3 times.
3. Count becomes 3.
4. Change `fontSize: 32` to `fontSize: 45`.
5. Press hot reload.

Expected result:

```txt
Count remains 3
Font size changes
main() does not run again
initState() does not run again
```

---

## Experiment 2: Hot Restart

1. Tap the plus button 3 times.
2. Count becomes 3.
3. Press hot restart.

Expected result:

```txt
Count resets to 0
main() runs again
initState() runs again
```

---

# 26. Best Practices

## 1. Use hot reload for UI design

Good for:

```txt
Colors
Text
Spacing
Alignment
Widgets
Small logic changes
```

---

## 2. Use hot restart after initialization changes

Use it after changing:

```txt
main()
initState()
initial provider setup
initial route
dependency injection setup
Firebase initialization
```

---

## 3. Stop and rerun for native/config changes

Use full restart after changing:

```txt
AndroidManifest.xml
Info.plist
Gradle files
pubspec assets/fonts
package dependencies
Firebase config files
native plugin setup
```

---

## 4. Do not trust debug performance

Flutter docs mention debug mode can be janky, and performance should be measured in profile mode on a real device. ([Flutter Documentation][2])

So:

```txt
Debug mode = development and debugging
Profile mode = performance checking
Release mode = final production behavior
```

---

# 27. Common Beginner Mistakes

## Mistake 1: Expecting `initState()` to run after hot reload

Wrong expectation:

```txt
I changed initState(), so hot reload should run it again.
```

Correct understanding:

```txt
Hot reload does not rerun initState().
Use hot restart.
```

---

## Mistake 2: Expecting state to stay after hot restart

Wrong expectation:

```txt
I pressed hot restart, but my counter reset.
```

Correct understanding:

```txt
Hot restart restarts the app and loses in-memory state.
```

---

## Mistake 3: Calling API inside `build()`

Wrong:

```dart
@override
Widget build(BuildContext context) {
  fetchData();
  return Scaffold();
}
```

Correct:

```dart
@override
void initState() {
  super.initState();
  fetchData();
}
```

---

## Mistake 4: Not checking console logs

Always check:

```txt
Debug Console
Terminal
Run tab
Logcat
```

Errors usually explain the issue.

---

## Mistake 5: Using hot reload after package/config changes

After changing dependencies or native configuration, hot reload is usually not enough.

Use:

```bash
flutter pub get
flutter run
```

or stop and run again.

---

# 28. Quick Revision

```txt
Hot reload:
Updates code quickly and preserves app state.

Hot restart:
Restarts the Dart app and resets app state.

State persists in hot reload:
Counter values, screen position, text fields, provider memory state.

State resets in hot restart:
State variables, navigation stack, text input, scroll position.

Hot reload does not rerun:
main()
initState()

Hot restart reruns:
main()
runApp()
initState()
build()

Debugging workflow:
Read error → reproduce → log → breakpoint → inspect → fix → reload/restart → test
```

---

# 29. Final Summary

The simplest rule is:

```txt
Hot reload = keep current state and update UI/code
Hot restart = reset app and start again from main()
```

Use this decision flow:

```txt
Changed UI only?
        ↓
Use hot reload

Changed initState(), main(), initial setup?
        ↓
Use hot restart

Changed package, native config, assets, fonts, permissions?
        ↓
Stop app and run again
```

A professional Flutter debugging workflow is not random. It follows a pattern:

```txt
Understand the error
Reproduce the issue
Check logs
Use breakpoints
Inspect widget tree
Fix code
Choose hot reload or hot restart correctly
Test again
```

[1]: https://docs.flutter.dev/tools/hot-reload "Hot reload"
[2]: https://docs.flutter.dev/testing/build-modes "Flutter's build modes"
[3]: https://docs.flutter.dev/tools/devtools "Flutter DevTools"

---

⬅️ [Previous: Module 06](../06-StatefulWidgets/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 08](../08-Keys/Readme.md) ➡️
