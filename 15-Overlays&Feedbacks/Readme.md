# Flutter Feedback & Overlay Widgets

## Topics Covered

```txt
Dialogs / showDialog()
BottomSheet
SnackBar
MaterialBanner
Tooltip
Toast alternatives
fluttertoast package
```

---

# 1. Introduction

In Flutter, feedback widgets are used to communicate with users.

Examples:

```txt
Confirm delete
Show success message
Show error message
Show extra options
Show help text
Show temporary notification
Show warning banner
```

Common Flutter feedback widgets:

| Widget / API     | Main Purpose                     |
| ---------------- | -------------------------------- |
| `showDialog()`   | Show modal popup dialog          |
| `BottomSheet`    | Show options/content from bottom |
| `SnackBar`       | Show short message at bottom     |
| `MaterialBanner` | Show persistent message at top   |
| `Tooltip`        | Show helper text                 |
| `fluttertoast`   | Show toast-style message         |

Flutter’s `Scaffold` provides APIs and layout slots for Material features such as drawers, snack bars, and bottom sheets. ([Flutter API Docs][1])

---

# 2. Dialogs and `showDialog()`

## What is a Dialog?

A dialog is a popup window shown above the current screen.

Simple meaning:

```txt
Dialog = popup message that asks user to read, confirm, or choose something
```

Flutter’s `showDialog()` displays a Material dialog above the current app content with Material animations and modal barrier behavior. ([Flutter API Docs][2])

---

## When to Use Dialogs

Use dialogs for important actions:

```txt
Confirm delete
Logout confirmation
Payment confirmation
Permission explanation
Warning message
Success message that needs attention
Input popup
```

---

## Basic `AlertDialog`

```dart
ElevatedButton(
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this item?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                debugPrint('Item deleted');
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  },
  child: const Text('Show Dialog'),
)
```

---

## Code Explanation

```dart
showDialog(
  context: context,
  builder: (context) {
    return AlertDialog(...);
  },
)
```

| Part          | Meaning                    |
| ------------- | -------------------------- |
| `context`     | Current widget location    |
| `builder`     | Builds the dialog UI       |
| `AlertDialog` | Ready-made Material dialog |
| `title`       | Dialog heading             |
| `content`     | Main message               |
| `actions`     | Buttons at bottom          |

---

## Closing a Dialog

To close a dialog:

```dart
Navigator.pop(context);
```

Example:

```dart
TextButton(
  onPressed: () {
    Navigator.pop(context);
  },
  child: const Text('Close'),
)
```

---

## Dialog Returning Result

A dialog can return a value.

```dart
Future<void> confirmDelete(BuildContext context) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Confirm'),
        content: const Text('Delete this record?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Yes'),
          ),
        ],
      );
    },
  );

  if (result == true) {
    debugPrint('Delete confirmed');
  } else {
    debugPrint('Delete cancelled');
  }
}
```

Here:

```txt
Navigator.pop(context, true)
```

returns `true` from the dialog.

---

# 3. Custom Dialog

You can create your own dialog UI using `Dialog`.

```dart
showDialog(
  context: context,
  builder: (context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              'Success',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your data has been saved successfully.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  },
)
```

Use custom dialogs when the default `AlertDialog` design is not enough.

### `SimpleDialog`, `barrierDismissible`, and `AlertDialog.adaptive`

```dart
// 1. SimpleDialog for choosing from a quick list of options
final choice = await showDialog<String>(
  context: context,
  barrierDismissible: false, // Prevents closing when tapping outside
  builder: (context) => SimpleDialog(
    title: const Text('Select Language'),
    children: [
      SimpleDialogOption(
        onPressed: () => Navigator.pop(context, 'English'),
        child: const Text('English'),
      ),
      SimpleDialogOption(
        onPressed: () => Navigator.pop(context, 'Hindi'),
        child: const Text('Hindi'),
      ),
    ],
  ),
);

// 2. Platform-adaptive AlertDialog (Cupertino style on iOS/macOS, Material elsewhere)
showAdaptiveDialog(
  context: context,
  builder: (context) => AlertDialog.adaptive(
    title: const Text('Log out?'),
    content: const Text('You will need to sign in again.'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Log out')),
    ],
  ),
);
```

---

# 4. BottomSheet

## What is BottomSheet?

A bottom sheet is a panel that appears from the bottom of the screen.

Simple meaning:

```txt
BottomSheet = bottom popup panel
```

Flutter’s `showModalBottomSheet()` creates a modal bottom sheet that prevents interaction with the rest of the app until dismissed. ([Flutter API Docs][3])

---

## Types of Bottom Sheets

| Type                    | Meaning                                             |
| ----------------------- | --------------------------------------------------- |
| Modal bottom sheet      | Opens over screen and blocks background interaction |
| Persistent bottom sheet | Stays attached to the scaffold                      |
| `Scaffold.bottomSheet`  | Fixed bottom sheet inside Scaffold                  |

### Fixed `Scaffold.bottomSheet` Example

```dart
Scaffold(
  appBar: AppBar(title: const Text('Checkout')),
  body: const Center(child: Text('Cart Items')),
  bottomSheet: Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    color: Colors.grey.shade100,
    child: FilledButton(
      onPressed: () {},
      child: const Text('Pay ₹499'),
    ),
  ),
)
```

---

# 5. Modal Bottom Sheet

## Basic Example

```dart
ElevatedButton(
  onPressed: () {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 250,
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.share),
                title: Text('Share'),
              ),
              const ListTile(
                leading: Icon(Icons.copy),
                title: Text('Copy Link'),
              ),
              const ListTile(
                leading: Icon(Icons.delete),
                title: Text('Delete'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  },
  child: const Text('Open Bottom Sheet'),
)
```

---

## Rounded Modal Bottom Sheet

```dart
showModalBottomSheet(
  context: context,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(24),
    ),
  ),
  builder: (context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text(
            'Choose Option',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          ListTile(
            leading: Icon(Icons.camera_alt),
            title: Text('Camera'),
          ),
          ListTile(
            leading: Icon(Icons.photo),
            title: Text('Gallery'),
          ),
        ],
      ),
    );
  },
)
```

---

## Scrollable Bottom Sheet

For long content:

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  builder: (context) {
    return DraggableScrollableSheet(
      expand: false,
      builder: (context, scrollController) {
        return ListView.builder(
          controller: scrollController,
          itemCount: 30,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text('Option ${index + 1}'),
            );
          },
        );
      },
    );
  },
)
```

Use this when the bottom sheet has many options.

---

# 6. Persistent Bottom Sheet

A persistent bottom sheet is shown from the current `Scaffold`.

Flutter’s `ScaffoldState.showBottomSheet()` shows a Material Design bottom sheet in the nearest `Scaffold` and returns a controller that can close or update it. ([Flutter API Docs][4])

```dart
ElevatedButton(
  onPressed: () {
    Scaffold.of(context).showBottomSheet(
      (context) {
        return Container(
          height: 200,
          color: Colors.blue.shade100,
          child: Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close Sheet'),
            ),
          ),
        );
      },
    );
  },
  child: const Text('Show Persistent Bottom Sheet'),
)
```

If `Scaffold.of(context)` gives context issues, wrap the button with `Builder`.

```dart
Builder(
  builder: (context) {
    return ElevatedButton(
      onPressed: () {
        Scaffold.of(context).showBottomSheet(
          (context) {
            return const SizedBox(
              height: 200,
              child: Center(
                child: Text('Persistent Bottom Sheet'),
              ),
            );
          },
        );
      },
      child: const Text('Show Sheet'),
    );
  },
)
```

---

# 7. SnackBar

## What is SnackBar?

`SnackBar` is a lightweight message shown briefly at the bottom of the screen.

Simple meaning:

```txt
SnackBar = short bottom message
```

Flutter’s `SnackBar` is described as a lightweight message with an optional action, usually displayed at the bottom of the screen. To show it, use `ScaffoldMessenger.of(context).showSnackBar()`. ([Flutter API Docs][5])

---

## Basic SnackBar

```dart
ElevatedButton(
  onPressed: () {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data saved successfully'),
      ),
    );
  },
  child: const Text('Show SnackBar'),
)
```

---

## SnackBar with Action

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: const Text('Item deleted'),
    action: SnackBarAction(
      label: 'UNDO',
      onPressed: () {
        debugPrint('Undo clicked');
      },
    ),
  ),
)
```

---

## SnackBar with Duration

```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('Profile updated'),
    duration: Duration(seconds: 2),
  ),
)
```

---

## Floating SnackBar

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: const Text('Added to cart'),
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
)
```

---

## Hide Current SnackBar

```dart
ScaffoldMessenger.of(context).hideCurrentSnackBar();
```

## Remove Current SnackBar Immediately

```dart
ScaffoldMessenger.of(context).removeCurrentSnackBar();
```

---

# 8. MaterialBanner

## What is MaterialBanner?

`MaterialBanner` is a persistent message shown at the top of the screen, usually below the app bar.

Simple meaning:

```txt
MaterialBanner = top warning/info banner
```

Flutter’s `MaterialBanner` displays an important, succinct message with actions for users to address or dismiss it. It is persistent and non-modal, and banners should appear at the top of the screen below a top app bar. ([Flutter API Docs][6])

---

## When to Use MaterialBanner

Use it for important but non-blocking messages:

```txt
No internet connection
Payment pending
Profile incomplete
App update available
Location permission needed
Email not verified
```

---

## Basic MaterialBanner

```dart
ScaffoldMessenger.of(context).showMaterialBanner(
  MaterialBanner(
    content: const Text('No internet connection'),
    leading: const Icon(Icons.wifi_off),
    actions: [
      TextButton(
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
        },
        child: const Text('DISMISS'),
      ),
    ],
  ),
)
```

---

## MaterialBanner with Action

```dart
ScaffoldMessenger.of(context).showMaterialBanner(
  MaterialBanner(
    content: const Text('Your email is not verified.'),
    leading: const Icon(Icons.warning),
    actions: [
      TextButton(
        onPressed: () {
          debugPrint('Verify clicked');
        },
        child: const Text('VERIFY'),
      ),
      TextButton(
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
        },
        child: const Text('DISMISS'),
      ),
    ],
  ),
)
```

---

# 9. Tooltip

## What is Tooltip?

`Tooltip` shows small helper text when the user long-presses, hovers, or focuses on a widget.

Simple meaning:

```txt
Tooltip = small help message for a widget
```

Flutter’s `Tooltip` provides text labels that explain the function of a button or UI action; many widgets like `IconButton`, `FloatingActionButton`, and `PopupMenuButton` already include a `tooltip` property. ([Flutter API Docs][7])

---

## Basic Tooltip

```dart
Tooltip(
  message: 'Search products',
  child: IconButton(
    icon: const Icon(Icons.search),
    onPressed: () {},
  ),
)
```

---

## IconButton Tooltip Property

```dart
IconButton(
  tooltip: 'Search products',
  icon: const Icon(Icons.search),
  onPressed: () {},
)
```

---

## Tooltip with Wait Duration

```dart
Tooltip(
  message: 'Add new item',
  waitDuration: const Duration(milliseconds: 500),
  showDuration: const Duration(seconds: 2),
  child: FloatingActionButton(
    onPressed: () {},
    child: const Icon(Icons.add),
  ),
)
```

---

## When to Use Tooltip

Use tooltips for:

```txt
Icon-only buttons
Complex controls
Desktop/web hover help
Accessibility support
Clarifying hidden actions
```

Example:

```dart
IconButton(
  tooltip: 'Delete item',
  icon: const Icon(Icons.delete),
  onPressed: () {},
)
```

---

# 9.5 `PopupMenuButton` & `OverlayPortal`

### `PopupMenuButton` (Contextual Dropdown Menu)

```dart
PopupMenuButton<String>(
  onSelected: (value) => debugPrint('Selected: $value'),
  itemBuilder: (context) => const [
    PopupMenuItem(value: 'edit', child: Text('Edit')),
    PopupMenuItem(value: 'share', child: Text('Share')),
    PopupMenuDivider(),
    PopupMenuItem(value: 'delete', child: Text('Delete')),
  ],
)
```

### `OverlayPortal` (Custom Floating Overlays)

`OverlayPortal` renders a widget above the entire screen (like custom dropdowns or coachmarks) without manually pushing routes:

```dart
class FloatingTipDemo extends StatefulWidget {
  const FloatingTipDemo({super.key});

  @override
  State<FloatingTipDemo> createState() => _FloatingTipDemoState();
}

class _FloatingTipDemoState extends State<FloatingTipDemo> {
  final OverlayPortalController _controller = OverlayPortalController();

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (context) => Positioned(
        top: 120,
        right: 24,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Custom floating overlay!'),
          ),
        ),
      ),
      child: ElevatedButton(
        onPressed: _controller.toggle,
        child: const Text('Toggle Overlay'),
      ),
    );
  }
}
```

---

# 10. Toast Alternatives in Flutter

Flutter does not have a built-in Android-style Toast widget in the Material library like native Android. Common alternatives are:

```txt
SnackBar
MaterialBanner
Custom Overlay
showDialog
fluttertoast package
toastification package
```

For most Material apps, `SnackBar` is usually the best built-in alternative for short messages because it is integrated with `ScaffoldMessenger`.

---

# 11. `fluttertoast` Package

## What is `fluttertoast`?

`fluttertoast` is a popular Flutter package for showing toast messages. The pub.dev page describes it as a toast library for Flutter and says it supports toast messages with and without `BuildContext`; the no-context style supports Android, iOS, and web but has limited UI control. ([Dart packages][8])

---

## Add Dependency

In `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  fluttertoast: ^9.1.0
```

Then run:

```bash
flutter pub get
```

---

## Basic Toast Example

```dart
import 'package:fluttertoast/fluttertoast.dart';

Fluttertoast.showToast(
  msg: 'Saved successfully',
  toastLength: Toast.LENGTH_SHORT,
  gravity: ToastGravity.BOTTOM,
);
```

---

## Styled Toast Example

```dart
Fluttertoast.showToast(
  msg: 'Added to cart',
  toastLength: Toast.LENGTH_SHORT,
  gravity: ToastGravity.BOTTOM,
  backgroundColor: Colors.black87,
  textColor: Colors.white,
  fontSize: 16,
);
```

---

## When to Use Toast

Use toast for very small temporary messages:

```txt
Copied to clipboard
Saved
Added to cart
Removed
Try again
```

Avoid toast for critical actions because it can disappear quickly.

---

# 12. SnackBar vs Toast

| Feature                     | SnackBar                   | Toast / fluttertoast          |
| --------------------------- | -------------------------- | ----------------------------- |
| Built into Flutter Material | Yes                        | No, package needed            |
| Needs ScaffoldMessenger     | Yes                        | No-context option available   |
| Can have action button      | Yes                        | Usually limited               |
| Good for Material apps      | Yes                        | Useful for native toast style |
| Customization               | Good                       | Depends on package/platform   |
| Best use                    | Undo, save, delete message | Tiny short status message     |

---

# 13. Dialog vs BottomSheet vs SnackBar vs Banner

| Feature      | Dialog          | BottomSheet                                   | SnackBar      | MaterialBanner    |
| ------------ | --------------- | --------------------------------------------- | ------------- | ----------------- |
| Position     | Center          | Bottom                                        | Bottom        | Top               |
| Blocks user? | Usually yes     | Modal sheet blocks, persistent sheet does not | No            | No                |
| Duration     | Until dismissed | Until dismissed                               | Temporary     | Persistent        |
| Best for     | Confirmation    | Options/actions                               | Short message | Important warning |
| Example      | Delete confirm  | Choose image source                           | Saved         | No internet       |

---

# 14. Complete Demo App

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const FeedbackWidgetsApp());
}

class FeedbackWidgetsApp extends StatelessWidget {
  const FeedbackWidgetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FeedbackDemoScreen(),
    );
  }
}

class FeedbackDemoScreen extends StatelessWidget {
  const FeedbackDemoScreen({super.key});

  void showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this item?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Item deleted'),
                  ),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void showOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Action',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  showDeleteDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void showSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile saved successfully'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            debugPrint('Undo clicked');
          },
        ),
      ),
    );
  }

  void showBanner(BuildContext context) {
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        leading: const Icon(Icons.wifi_off),
        content: const Text('No internet connection'),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
            },
            child: const Text('DISMISS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback Widgets'),
        actions: [
          IconButton(
            tooltip: 'Show help',
            icon: const Icon(Icons.help_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: () {
              showDeleteDialog(context);
            },
            child: const Text('Show Dialog'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              showOptionsBottomSheet(context);
            },
            child: const Text('Show Bottom Sheet'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              showSnackBar(context);
            },
            child: const Text('Show SnackBar'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              showBanner(context);
            },
            child: const Text('Show MaterialBanner'),
          ),
          const SizedBox(height: 30),
          const Tooltip(
            message: 'This text has a tooltip',
            child: Text(
              'Long press or hover on this text',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add new item',
        onPressed: () {
          showSnackBar(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

# 15. Common Beginner Mistakes

## Mistake 1: Using Dialog for Small Messages

Bad:

```txt
Show dialog for "Saved successfully"
```

Better:

```txt
Use SnackBar or toast
```

Use dialog only when user attention or confirmation is needed.

---

## Mistake 2: Forgetting `Navigator.pop(context)`

If you do not close the dialog or bottom sheet, it remains open.

Correct:

```dart
Navigator.pop(context);
```

---

## Mistake 3: Using Wrong Context

If `ScaffoldMessenger.of(context)` or `Scaffold.of(context)` fails, the `context` may be above the `Scaffold`.

Fix using `Builder`:

```dart
Builder(
  builder: (context) {
    return ElevatedButton(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Correct context'),
          ),
        );
      },
      child: const Text('Show SnackBar'),
    );
  },
)
```

---

## Mistake 4: Showing Too Many SnackBars

Before showing a new snackbar, you can hide the current one:

```dart
ScaffoldMessenger.of(context).hideCurrentSnackBar();

ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('New message'),
  ),
);
```

---

## Mistake 5: Using Toast for Important Warnings

Toast disappears quickly.

Avoid toast for:

```txt
Payment failed
Delete confirmation
Critical permission warning
Security message
```

Use:

```txt
Dialog or MaterialBanner
```

---

# 16. Best Practices

```txt
Use Dialog for confirmation and important decisions.
Use BottomSheet for options, filters, sharing, image source selection.
Use SnackBar for short feedback with optional undo action.
Use MaterialBanner for persistent top warnings.
Use Tooltip for explaining icon-only controls.
Use fluttertoast only when toast-style feedback is specifically needed.
Avoid blocking users unnecessarily.
Keep feedback messages short and clear.
```

---

# 17. Practice Tasks

## Task 1: Delete Confirmation Dialog

Create a dialog with:

```txt
Title: Delete Product
Message: Are you sure?
Buttons: Cancel, Delete
```

When Delete is clicked, close dialog and show SnackBar.

---

## Task 2: Image Picker Bottom Sheet

Create a bottom sheet with:

```txt
Camera
Gallery
Remove Photo
```

Use `ListTile` for each option.

---

## Task 3: SnackBar with Undo

Show a snackbar:

```txt
Item removed
UNDO
```

When `UNDO` is clicked, print:

```txt
Undo clicked
```

---

## Task 4: No Internet Banner

Create a MaterialBanner:

```txt
No internet connection
RETRY
DISMISS
```

---

## Task 5: Tooltip Practice

Add tooltips to these icons:

```txt
Search
Cart
Notifications
Delete
Edit
```

---

# 18. Quick Revision

```txt
showDialog()
Shows a modal popup above the current screen.

BottomSheet
Shows a panel from the bottom.

SnackBar
Shows a short temporary bottom message.

MaterialBanner
Shows persistent top message with actions.

Tooltip
Shows helper text for a widget.

fluttertoast
External package for toast-style messages.
```

---

# 19. Final Summary

Use this decision guide:

```txt
Need confirmation?
Use Dialog.

Need bottom options?
Use BottomSheet.

Need short success/error message?
Use SnackBar.

Need persistent warning at top?
Use MaterialBanner.

Need help text for icon/button?
Use Tooltip.

Need native-style toast?
Use fluttertoast.
```

Most common real-world usage:

```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('Saved successfully'),
  ),
);
```

For professional Flutter apps, prefer built-in Material feedback widgets first, then use toast packages only when the design specifically requires toast behavior.

[1]: https://api.flutter.dev/flutter/material/Scaffold-class.html "Scaffold class - material library - Dart API"
[2]: https://api.flutter.dev/flutter/material/showDialog.html "showDialog function - material library - Dart API"
[3]: https://api.flutter.dev/flutter/material/showModalBottomSheet.html "showModalBottomSheet function - material library - Dart API"
[4]: https://api.flutter.dev/flutter/material/ScaffoldState/showBottomSheet.html "showBottomSheet method - ScaffoldState class"
[5]: https://api.flutter.dev/flutter/material/SnackBar-class.html "SnackBar class - material library - Dart API"
[6]: https://api.flutter.dev/flutter/material/MaterialBanner-class.html "MaterialBanner class - material library - Dart API"
[7]: https://api.flutter.dev/flutter/material/Tooltip-class.html "Tooltip class - material library - Dart API"
[8]: https://pub.dev/packages/fluttertoast "fluttertoast | Flutter package"

---

⬅️ [Previous: Module 14](../14-AppBars&Navigation/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 16](../16-Forms&Inputs/Readme.md) ➡️
