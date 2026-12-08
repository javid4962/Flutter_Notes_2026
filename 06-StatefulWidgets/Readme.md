# StatefulWidget Lifecycle in Flutter

## Topics Covered

```txt
StatefulWidget
lifecycle
State
setState()
initState()
didChangeDependencies()
didUpdateWidget()
dispose()
mounted
```

---

# 1. Introduction

In Flutter, widgets are used to build UI. Some widgets show fixed UI, and some widgets need to update when data changes.

For example:

```txt
Counter value changes
Password visibility changes
Checkbox selection changes
API loading status changes
Form validation message changes
Timer value changes
```

For these cases, Flutter uses **StatefulWidget**.

A `StatefulWidget` is useful when a widget can change dynamically during its lifetime. Flutter stores the changing information inside a separate `State` object. ([Flutter API Docs][1])

---

# 2. What is `StatefulWidget`?

## Simple Definition

A `StatefulWidget` is a widget whose UI can change after it is displayed.

Simple meaning:

```txt
StatefulWidget = widget with changeable UI
```

Example situations:

| Situation                       | StatefulWidget Needed? |
| ------------------------------- | ---------------------- |
| Counter value increases         | Yes                    |
| Password show/hide              | Yes                    |
| Checkbox selected/unselected    | Yes                    |
| Loading spinner changes to data | Yes                    |
| Static welcome text             | No                     |
| Static logo image               | No                     |

---

## Basic Syntax

```dart
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return Text('Count: $count');
  }
}
```

A `StatefulWidget` has two classes:

```txt
StatefulWidget class
State class
```

---

# 3. What is `State`?

## Simple Definition

`State` is the object that stores changeable data for a `StatefulWidget`.

Flutter’s `State` class stores information that can be read during build and can change during the widget’s lifetime. ([Flutter API Docs][2])

Simple meaning:

```txt
State = memory of a StatefulWidget
```

Example:

```dart
class _CounterScreenState extends State<CounterScreen> {
  int count = 0;
}
```

Here:

```txt
count = state variable
```

When `count` changes, UI should update.

---

# 4. StatefulWidget and State Relationship

```txt
CounterScreen             → StatefulWidget
_CounterScreenState       → State object
count                     → mutable data
build()                   → creates UI
setState()                → tells Flutter to rebuild UI
```

Example:

```dart
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}
```

```dart
class _CounterScreenState extends State<CounterScreen> {
  int count = 0;
}
```

The widget itself is still immutable. The changing data is stored inside the `State` object.

---

# 5. Why StatefulWidget Has Two Classes

A `StatefulWidget` is immutable, but its `State` object is mutable.

| Part             | Responsibility                        |
| ---------------- | ------------------------------------- |
| `StatefulWidget` | Configuration                         |
| `State`          | Changeable data and lifecycle methods |

Example:

```dart
class ProfileScreen extends StatefulWidget {
  final String userId;

  const ProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
```

```dart
class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoading = true;
  String userName = '';

  @override
  Widget build(BuildContext context) {
    return Text(userName);
  }
}
```

Here:

```txt
userId = widget configuration
isLoading, userName = mutable state
```

---

# 6. StatefulWidget Lifecycle Overview

A `StatefulWidget` goes through a lifecycle from creation to removal.

```mermaid
stateDiagram-v2
    [*] --> createState: Widget inserted
    createState --> initState: mounted = true
    initState --> didChangeDependencies
    didChangeDependencies --> build
    build --> build: setState() / parent didUpdateWidget()
    build --> deactivate: Removed temporarily / reparented
    deactivate --> dispose: Permanently removed (mounted = false)
    dispose --> [*]
```

The most important methods for beginners are:

```txt
initState()
didChangeDependencies()
build()
setState()
didUpdateWidget()
dispose()
mounted
```

---

# 7. `createState()`

## What is `createState()`?

`createState()` creates the `State` object for a `StatefulWidget`.

Example:

```dart
@override
State<CounterScreen> createState() => _CounterScreenState();
```

Simple meaning:

```txt
createState() = create memory/state object for this widget
```

Usually, we do not write logic inside `createState()`. We only return the State class object.

---

# 8. `initState()`

## What is `initState()`?

`initState()` is called once when the `State` object is inserted into the widget tree. Flutter’s API says it is called exactly once for each `State` object. ([Flutter API Docs][3])

Simple meaning:

```txt
initState() = first-time setup method
```

---

## Syntax

```dart
@override
void initState() {
  super.initState();

  // first-time setup code here
}
```

Always call:

```dart
super.initState();
```

---

## When to Use `initState()`

Use `initState()` for one-time setup:

```txt
Call API first time
Initialize controller
Start timer
Add listener
Load local data
Initialize animation controller
Prepare initial values
```

---

## Example: API Loading Simulation

```dart
class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  String userName = 'Loading...';

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() {
    userName = 'Javid';
  }

  @override
  Widget build(BuildContext context) {
    return Text(userName);
  }
}
```

Here:

```txt
initState() runs once
loadUser() runs once
userName gets initial value
```

---

## Important Rule

Do not use `BuildContext.dependOnInheritedWidgetOfExactType()` inside `initState()`. Flutter’s documentation says `didChangeDependencies()` is called immediately after `initState()`, and dependency-based context access can be used there. ([Flutter API Docs][3])

So:

```txt
initState() = normal setup
didChangeDependencies() = setup that depends on inherited widgets/context
```

---

# 9. `didChangeDependencies()`

## What is `didChangeDependencies()`?

`didChangeDependencies()` is called after `initState()` and also when an inherited dependency changes.

Simple meaning:

```txt
didChangeDependencies() = called when context-based dependencies change
```

Examples of dependencies:

```txt
Theme
MediaQuery
Localizations
InheritedWidget
Provider-like inherited data
```

---

## Syntax

```dart
@override
void didChangeDependencies() {
  super.didChangeDependencies();

  // dependency-based code here
}
```

---

## When to Use `didChangeDependencies()`

Use it when your logic depends on `BuildContext` inherited data.

Example cases:

```txt
Read MediaQuery safely
Read inherited widget data
React when app theme changes
React when locale/language changes
Precache images using context
```

---

## Example

```dart
class DependencyExampleScreen extends StatefulWidget {
  const DependencyExampleScreen({super.key});

  @override
  State<DependencyExampleScreen> createState() =>
      _DependencyExampleScreenState();
}

class _DependencyExampleScreenState extends State<DependencyExampleScreen> {
  double screenWidth = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    screenWidth = MediaQuery.of(context).size.width;
  }

  @override
  Widget build(BuildContext context) {
    return Text('Screen width: $screenWidth');
  }
}
```

Here:

```txt
MediaQuery depends on BuildContext
didChangeDependencies() is safe for this type of dependency
```

---

# 10. `build()`

## What is `build()`?

`build()` returns the UI of the widget.

Simple meaning:

```txt
build() = creates UI
```

Example:

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Home'),
    ),
    body: const Center(
      child: Text('Hello'),
    ),
  );
}
```

---

## When is `build()` Called?

`build()` can be called many times:

```txt
First time widget appears
After setState()
When parent rebuilds
When dependencies change
When screen/theme/media changes
```

So, do not put heavy work directly inside `build()`.

Bad:

```dart
@override
Widget build(BuildContext context) {
  fetchUsers(); // bad
  return const Scaffold();
}
```

Good:

```dart
@override
void initState() {
  super.initState();
  fetchUsers();
}
```

---

# 11. `setState()`

## What is `setState()`?

`setState()` tells Flutter that some internal state changed and the UI needs to rebuild.

Flutter’s API says calling `setState()` notifies the framework that internal state has changed in a way that might affect the UI, so Flutter schedules a build for that `State` object. ([Flutter API Docs][4])

Simple meaning:

```txt
setState() = update state + rebuild UI
```

---

## Syntax

```dart
setState(() {
  // change state variable here
});
```

---

## Example: Counter

```dart
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int count = 0;

  void increment() {
    setState(() {
      count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter'),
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

Flow:

```txt
Button clicked
    ↓
increment() called
    ↓
setState() called
    ↓
count increases
    ↓
build() runs again
    ↓
updated count appears on screen
```

---

## Important Rule: Do Not Make `setState()` Async

Flutter’s API says the callback passed to `setState()` is called synchronously and must not return a Future. ([Flutter API Docs][4])

Wrong:

```dart
setState(() async {
  count++;
});
```

Correct:

```dart
final data = await fetchData();

setState(() {
  userData = data;
});
```

---

## Keep `setState()` Small

Bad:

```dart
setState(() {
  count++;
  fetchProducts();
  calculateLargeReport();
  saveToDatabase();
});
```

Good:

```dart
final report = calculateReport();

setState(() {
  count++;
  result = report;
});
```

Only state-changing assignments should be inside `setState()`.

---

# 12. `didUpdateWidget()`

## What is `didUpdateWidget()`?

`didUpdateWidget()` is called when the parent rebuilds and gives this `State` object a new widget configuration with the same runtime type and key. Flutter passes the previous widget as `oldWidget`. ([Flutter API Docs][5])

Simple meaning:

```txt
didUpdateWidget() = called when parent sends new values to the same StatefulWidget
```

---

## Syntax

```dart
@override
void didUpdateWidget(covariant MyWidget oldWidget) {
  super.didUpdateWidget(oldWidget);

  // compare oldWidget values with widget values
}
```

---

## When to Use `didUpdateWidget()`

Use it when:

```txt
Parent passes new data to child
Child must react to changed constructor values
Need to update animation when input changes
Need to unsubscribe from old object and subscribe to new object
Need to update controller when widget configuration changes
```

Flutter’s docs specifically recommend this pattern: subscribe in `initState`, unsubscribe from the old object and subscribe to the new object in `didUpdateWidget` when configuration changes, and unsubscribe in `dispose`. ([Flutter API Docs][3])

---

## Example: Parent Passes Updated Color

```dart
class ColorBox extends StatefulWidget {
  final Color color;

  const ColorBox({
    super.key,
    required this.color,
  });

  @override
  State<ColorBox> createState() => _ColorBoxState();
}

class _ColorBoxState extends State<ColorBox> {
  @override
  void didUpdateWidget(covariant ColorBox oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.color != widget.color) {
      print('Color changed from ${oldWidget.color} to ${widget.color}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      width: 100,
      color: widget.color,
    );
  }
}
```

Here:

```txt
oldWidget.color = previous color
widget.color = new color
```

---

## Example: Updating Local State When Constructor Value Changes

```dart
class NameEditor extends StatefulWidget {
  final String initialName;

  const NameEditor({
    super.key,
    required this.initialName,
  });

  @override
  State<NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends State<NameEditor> {
  late TextEditingController nameController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void didUpdateWidget(covariant NameEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialName != widget.initialName) {
      nameController.text = widget.initialName;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: nameController,
    );
  }
}
```

This is a practical use case of:

```txt
initState()
didUpdateWidget()
dispose()
```

---

# 13. `dispose()`

## What is `dispose()`?

`dispose()` is called when the `State` object is permanently removed from the widget tree. After `dispose()`, Flutter will not call `build()` for that `State` again. ([Flutter API Docs][6])

Simple meaning:

```txt
dispose() = cleanup before widget is destroyed
```

---

## Syntax

```dart
@override
void dispose() {
  // cleanup code here

  super.dispose();
}
```

Flutter’s documentation says implementations should end with `super.dispose()`. ([Flutter API Docs][7])

---

## When to Use `dispose()`

Use it to clean resources:

```txt
Dispose TextEditingController
Dispose AnimationController
Cancel Timer
Cancel StreamSubscription
Remove listener
Close FocusNode
Close ScrollController
```

---

## Example: TextEditingController

```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: emailController,
      decoration: const InputDecoration(
        labelText: 'Email',
      ),
    );
  }
}
```

Why needed?

```txt
Controller uses memory/resources
dispose() releases them
This prevents memory leaks
```

### Example: `StreamSubscription` Lifecycle (`initState` + `dispose`)

Always store subscriptions so you can cancel them in `dispose()`:

```dart
import 'dart:async';
import 'package:flutter/material.dart';

class ClockWatcher extends StatefulWidget {
  const ClockWatcher({super.key});

  @override
  State<ClockWatcher> createState() => _ClockWatcherState();
}

class _ClockWatcherState extends State<ClockWatcher> {
  late StreamSubscription<int> _subscription;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _subscription = Stream.periodic(
      const Duration(seconds: 1),
      (count) => count + 1,
    ).listen((tick) {
      if (!mounted) return;
      setState(() => _seconds = tick);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text('Elapsed: $_seconds s');
  }
}
```

---

# 13.5 `deactivate()` and `reassemble()`

### `deactivate()`

`deactivate()` is called when the framework temporarily or permanently removes the `State` object from the widget tree (for example, right before `dispose()`, or when a `GlobalKey` moves a widget to a different parent in the same frame):

```dart
@override
void deactivate() {
  debugPrint('State deactivated from current tree location');
  super.deactivate();
}
```

If the widget is NOT reinserted into the tree by the end of the frame, Flutter next calls `dispose()`.

### `reassemble()`

`reassemble()` is called only in **debug mode** whenever you trigger **Hot Reload**. It lets you refresh debug caches without losing state:

```dart
@override
void reassemble() {
  super.reassemble();
  debugPrint('Hot reload triggered!');
}
```

---

# 14. `mounted`

## What is `mounted`?

`mounted` tells whether the `State` object is currently in the widget tree.

Flutter’s API says the framework mounts the `State` object before `initState()` by associating it with a `BuildContext`, and it remains mounted until `dispose()` is called. It is an error to call `setState()` unless `mounted` is true. ([Flutter API Docs][6])

Simple meaning:

```txt
mounted = is this State object still alive in the widget tree?
```

---

## Syntax

```dart
if (mounted) {
  setState(() {
    // update UI
  });
}
```

---

## Why `mounted` is Important

Sometimes async work finishes after the screen is closed.

Example:

```txt
User opens ProfileScreen
API call starts
User presses back
ProfileScreen is disposed
API result returns
Code tries to call setState()
Error happens
```

To avoid this, check `mounted`.

---

## Example

```dart
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = 'Loading...';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      name = 'Javid';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(name);
  }
}
```

Here:

```dart
if (!mounted) return;
```

means:

```txt
If screen is already removed, do not update UI.
```

---

# 15. Full Lifecycle Example

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const LifecycleApp());
}

class LifecycleApp extends StatelessWidget {
  const LifecycleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LifecycleScreen(title: 'Lifecycle Demo'),
    );
  }
}

class LifecycleScreen extends StatefulWidget {
  final String title;

  const LifecycleScreen({
    super.key,
    required this.title,
  });

  @override
  State<LifecycleScreen> createState() => _LifecycleScreenState();
}

class _LifecycleScreenState extends State<LifecycleScreen> {
  int count = 0;

  @override
  void initState() {
    super.initState();
    print('1. initState called');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('2. didChangeDependencies called');
  }

  @override
  void didUpdateWidget(covariant LifecycleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    print('didUpdateWidget called');
  }

  void increaseCount() {
    setState(() {
      count++;
    });
    print('setState called');
  }

  @override
  void dispose() {
    print('dispose called');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('3. build called');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Center(
        child: Text(
          'Count: $count',
          style: const TextStyle(fontSize: 30),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: increaseCount,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

# 16. Expected Console Output

When screen opens first time:

```txt
1. initState called
2. didChangeDependencies called
3. build called
```

When button is clicked:

```txt
setState called
3. build called
```

When screen is removed:

```txt
dispose called
```

---

# 17. Lifecycle Method Summary Table

| Method / Property         | Called When                                      | Main Use                          |
| ------------------------- | ------------------------------------------------ | --------------------------------- |
| `createState()`           | StatefulWidget creates State object              | Create State class                |
| `initState()`             | Once when State is inserted                      | Initial setup                     |
| `didChangeDependencies()` | After `initState()` and when dependencies change | Context dependency setup          |
| `build()`                 | Many times                                       | Return UI                         |
| `setState()`              | When state changes                               | Rebuild UI                        |
| `didUpdateWidget()`       | Parent gives new widget configuration            | React to changed constructor data |
| `dispose()`               | State permanently removed                        | Cleanup resources                 |
| `mounted`                 | Property available during lifecycle              | Check if State is still active    |

---

# 18. Lifecycle Flow Diagram

```txt
StatefulWidget created
        ↓
createState()
        ↓
State object created
        ↓
mounted = true
        ↓
initState()
        ↓
didChangeDependencies()
        ↓
build()
        ↓
User action / data change
        ↓
setState()
        ↓
build()
        ↓
Parent updates widget config
        ↓
didUpdateWidget()
        ↓
build()
        ↓
Widget removed permanently
        ↓
dispose()
        ↓
mounted = false
```

---

# 19. Real-Time Example: Password Visibility Toggle

```dart
import 'package:flutter/material.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  bool isHidden = true;
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    print('Password screen initialized');
  }

  @override
  void dispose() {
    passwordController.dispose();
    print('Password controller disposed');
    super.dispose();
  }

  void togglePassword() {
    setState(() {
      isHidden = !isHidden;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: passwordController,
      obscureText: isHidden,
      decoration: InputDecoration(
        labelText: 'Password',
        suffixIcon: IconButton(
          icon: Icon(
            isHidden ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: togglePassword,
        ),
      ),
    );
  }
}
```

Concepts used:

```txt
StatefulWidget → because password visibility changes
State → stores isHidden
initState() → first-time setup
setState() → updates UI
dispose() → cleans controller
build() → displays TextField
```

---

# 20. Real-Time Example: Timer

```dart
import 'dart:async';
import 'package:flutter/material.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int seconds = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        seconds++;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      'Seconds: $seconds',
      style: const TextStyle(fontSize: 30),
    );
  }
}
```

Important:

```txt
Timer starts in initState()
Timer updates UI using setState()
Timer is cancelled in dispose()
mounted prevents unsafe UI update
```

---

# 21. Real-Time Example: API Call with `mounted`

```dart
class UserDataScreen extends StatefulWidget {
  const UserDataScreen({super.key});

  @override
  State<UserDataScreen> createState() => _UserDataScreenState();
}

class _UserDataScreenState extends State<UserDataScreen> {
  bool isLoading = true;
  String userName = '';

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  Future<void> fetchUser() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      userName = 'Javid';
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const CircularProgressIndicator();
    }

    return Text('Welcome $userName');
  }
}
```

This prevents calling `setState()` after the screen is closed.

---

# 22. Common Beginner Mistakes

## Mistake 1: Forgetting `super.initState()`

Wrong:

```dart
@override
void initState() {
  loadData();
}
```

Correct:

```dart
@override
void initState() {
  super.initState();
  loadData();
}
```

---

## Mistake 2: Calling `setState()` after `dispose()`

Wrong:

```dart
Future<void> loadData() async {
  await Future.delayed(const Duration(seconds: 2));

  setState(() {
    name = 'Javid';
  });
}
```

Better:

```dart
Future<void> loadData() async {
  await Future.delayed(const Duration(seconds: 2));

  if (!mounted) return;

  setState(() {
    name = 'Javid';
  });
}
```

---

## Mistake 3: Not Disposing Controllers

Wrong:

```dart
final TextEditingController controller = TextEditingController();
```

No dispose method.

Correct:

```dart
final TextEditingController controller = TextEditingController();

@override
void dispose() {
  controller.dispose();
  super.dispose();
}
```

---

## Mistake 4: Calling API Directly in `build()`

Wrong:

```dart
@override
Widget build(BuildContext context) {
  fetchUser();
  return const Scaffold();
}
```

Correct:

```dart
@override
void initState() {
  super.initState();
  fetchUser();
}
```

---

## Mistake 5: Updating Variable Without `setState()`

Wrong:

```dart
void increment() {
  count++;
}
```

The value changes, but UI may not update.

Correct:

```dart
void increment() {
  setState(() {
    count++;
  });
}
```

---

# 23. Best Practices

## 1. Use `StatefulWidget` only when needed

Use `StatefulWidget` for changing UI.

Use `StatelessWidget` for fixed UI.

---

## 2. Keep `setState()` small

Good:

```dart
setState(() {
  isLoading = false;
});
```

Avoid putting heavy logic inside it.

---

## 3. Initialize once in `initState()`

Good for:

```txt
API call
Controller setup
Timer setup
Listener setup
```

---

## 4. Clean resources in `dispose()`

Dispose:

```txt
TextEditingController
AnimationController
ScrollController
FocusNode
Timer
StreamSubscription
```

---

## 5. Use `didUpdateWidget()` for changed constructor values

Use it when a parent passes new values and the child must react.

---

## 6. Check `mounted` after async work

Especially before calling:

```dart
setState(() {});
Navigator.of(context);
ScaffoldMessenger.of(context);
```

after an `await`.

---

# 24. Practice Task 1: Counter App

Create a counter app using:

```txt
StatefulWidget
State
setState()
build()
```

Requirements:

```txt
Show count value
Add button
Increase count on button click
Print "build called" inside build()
```

---

# 25. Practice Task 2: Login Form

Create a login form using:

```txt
TextEditingController
initState()
dispose()
StatefulWidget
```

Requirements:

```txt
Email field
Password field
Show/hide password
Dispose controllers
```

---

# 26. Practice Task 3: Timer App

Create a timer app using:

```txt
initState()
Timer.periodic()
setState()
dispose()
mounted
```

Requirements:

```txt
Start timer automatically
Increase seconds every second
Cancel timer in dispose()
```

---

# 27. Practice Task 4: didUpdateWidget Demo

Create a parent widget that changes a color value.

Pass that color to a child `StatefulWidget`.

Inside child:

```txt
Use didUpdateWidget()
Compare old color and new color
Print message when color changes
```

---

# 28. Quick Revision

```txt
StatefulWidget
Used when UI changes during runtime.

State
Stores mutable data for a StatefulWidget.

initState()
Runs once for first-time setup.

didChangeDependencies()
Runs after initState and when inherited dependencies change.

build()
Returns UI and can run many times.

setState()
Changes state and asks Flutter to rebuild UI.

didUpdateWidget()
Runs when parent passes new configuration to same widget.

dispose()
Runs when widget is permanently removed; clean resources here.

mounted
Checks whether State is still active in widget tree.
```

---

# 29. Final Summary

The main StatefulWidget lifecycle is:

```txt
createState()
    ↓
initState()
    ↓
didChangeDependencies()
    ↓
build()
    ↓
setState() → build()
    ↓
didUpdateWidget()
    ↓
dispose()
```

The most important rule:

```txt
Initialize in initState()
Update UI using setState()
Clean resources in dispose()
Check mounted after async work
```

A professional Flutter developer must understand this lifecycle because it helps prevent:

```txt
Unnecessary rebuilds
Memory leaks
setState after dispose errors
Repeated API calls
Controller leaks
Unexpected UI bugs
```

---

# Quick Check & Interview Questions

<details>
<summary>1. Why can you NOT call MediaQuery.of(context) or Theme.of(context) safely inside initState()?</summary>

`initState()` runs before the `State` is subscribed to inherited dependencies. Inherited lookups belong in `didChangeDependencies()` or `build()`, whereas one-time controller/stream setup belongs in `initState()`.

</details>

<details>
<summary>2. Why does State live separately from the StatefulWidget class?</summary>

Because Flutter throws away and recreates immutable `StatefulWidget` instances on every parent rebuild, while keeping the mutable `State` object attached to the `Element` so counters, scroll offsets, and `TextEditingController` values survive.

</details>

[1]: https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html "StatefulWidget class - widgets library - Dart API"
[2]: https://api.flutter.dev/flutter/widgets/State-class.html "State class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/widgets/State/initState.html "initState method - State class - widgets library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/State/setState.html "setState method - State class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/State/didUpdateWidget.html "didUpdateWidget method - State class - widgets library"
[6]: https://api.flutter.dev/flutter/widgets/State/mounted.html "mounted property - State class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/widgets/State/dispose.html "dispose method - State class - widgets library - Dart API"

---

⬅️ [Previous: Module 05](../05-StatelessWidget/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 07](../07-HotReload&HotRestart/Readme.md) ➡️
