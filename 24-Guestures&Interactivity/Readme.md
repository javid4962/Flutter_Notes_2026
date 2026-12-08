# Flutter User Interaction Widgets

## Topics Covered

```txt
GestureDetector
InkWell
Draggable
DragTarget
Dismissible
InteractiveViewer
Hit testing
```

---

# 1. Introduction

Flutter apps are interactive. Users can:

```txt
Tap
Double tap
Long press
Swipe
Drag
Drop
Pinch zoom
Pan
Dismiss list items
Interact with buttons/cards/images
```

Flutter gives different widgets for different interaction needs.

| Widget              | Main Use                                    |
| ------------------- | ------------------------------------------- |
| `GestureDetector`   | Detect gestures without Material ripple     |
| `InkWell`           | Detect taps with Material ripple/splash     |
| `Draggable`         | Make a widget draggable                     |
| `DragTarget`        | Receive dropped draggable data              |
| `Dismissible`       | Swipe to remove/dismiss list item           |
| `InteractiveViewer` | Pan and zoom child content                  |
| Hit testing         | Decide which widget receives pointer events |

Flutter’s gesture documentation explains that Flutter has raw pointer events and higher-level gestures such as taps, drags, and scaling. Pointer events describe low-level touch/mouse/stylus movement, while gestures describe semantic actions made from one or more pointer movements. ([Flutter][1])

---

# 2. GestureDetector

## What is `GestureDetector`?

`GestureDetector` is used to detect user gestures on any widget.

Simple meaning:

```txt
GestureDetector = make any widget respond to touch gestures
```

Flutter’s API describes `GestureDetector` as a widget that detects gestures. It also has a `behavior` property that controls how it behaves during hit testing. ([Flutter API Docs][2])

---

## Basic Example

```dart
GestureDetector(
  onTap: () {
    debugPrint('Box tapped');
  },
  child: Container(
    width: 150,
    height: 150,
    color: Colors.blue,
    alignment: Alignment.center,
    child: const Text(
      'Tap Me',
      style: TextStyle(color: Colors.white),
    ),
  ),
)
```

---

## Common GestureDetector Callbacks

| Callback                 | Meaning                   |
| ------------------------ | ------------------------- |
| `onTap`                  | Single tap                |
| `onDoubleTap`            | Double tap                |
| `onLongPress`            | Long press                |
| `onTapDown`              | Finger/mouse touches down |
| `onTapUp`                | Finger/mouse releases     |
| `onPanUpdate`            | Drag/pan movement         |
| `onVerticalDragUpdate`   | Vertical drag             |
| `onHorizontalDragUpdate` | Horizontal drag           |
| `onScaleUpdate`          | Pinch/scale gesture       |

---

## Example: Tap, Double Tap, Long Press

```dart
GestureDetector(
  onTap: () {
    debugPrint('Single tap');
  },
  onDoubleTap: () {
    debugPrint('Double tap');
  },
  onLongPress: () {
    debugPrint('Long press');
  },
  child: Container(
    height: 120,
    width: 220,
    color: Colors.deepPurple,
    alignment: Alignment.center,
    child: const Text(
      'Try gestures',
      style: TextStyle(color: Colors.white),
    ),
  ),
)
```

---

## Example: Drag a Box Manually

```dart
class DragBoxScreen extends StatefulWidget {
  const DragBoxScreen({super.key});

  @override
  State<DragBoxScreen> createState() => _DragBoxScreenState();
}

class _DragBoxScreenState extends State<DragBoxScreen> {
  double x = 100;
  double y = 100;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GestureDetector Drag'),
      ),
      body: Stack(
        children: [
          Positioned(
            left: x,
            top: y,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  x += details.delta.dx;
                  y += details.delta.dy;
                });
              },
              child: Container(
                width: 100,
                height: 100,
                color: Colors.orange,
                alignment: Alignment.center,
                child: const Text('Drag'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## When to Use GestureDetector

Use `GestureDetector` when:

```txt
You want custom tap behavior
You do not need Material ripple effect
You need drag/pan/scale callbacks
You are building custom UI
You want to make Image/Text/Container clickable
```

Example:

```dart
GestureDetector(
  onTap: () {},
  child: Image.asset('assets/images/product.png'),
)
```

---

# 3. InkWell

## What is `InkWell`?

`InkWell` is a Material widget that responds to touch with an ink ripple/splash effect.

Simple meaning:

```txt
InkWell = clickable area with Material ripple effect
```

Flutter’s API describes `InkWell` as a rectangular area of a `Material` that responds to touch. It also notes that `InkWell` must have a `Material` widget ancestor because the ink reaction is painted on the Material itself. ([Flutter API Docs][3])

---

## Basic Example

```dart
Material(
  color: Colors.white,
  child: InkWell(
    onTap: () {
      debugPrint('Card tapped');
    },
    child: Container(
      padding: const EdgeInsets.all(20),
      child: const Text('Tap Card'),
    ),
  ),
)
```

---

## InkWell with Card

```dart
Card(
  child: InkWell(
    onTap: () {
      debugPrint('Product tapped');
    },
    borderRadius: BorderRadius.circular(12),
    child: const Padding(
      padding: EdgeInsets.all(16),
      child: ListTile(
        leading: Icon(Icons.fastfood),
        title: Text('Chicken Biryani'),
        subtitle: Text('₹180'),
      ),
    ),
  ),
)
```

---

## InkWell with Rounded Corners

```dart
Material(
  borderRadius: BorderRadius.circular(16),
  color: Colors.blue.shade50,
  child: InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () {
      debugPrint('Rounded InkWell tapped');
    },
    child: const Padding(
      padding: EdgeInsets.all(20),
      child: Text('Rounded Click Area'),
    ),
  ),
)
```

---

## GestureDetector vs InkWell

| Feature                         | `GestureDetector` | `InkWell` |
| ------------------------------- | ----------------- | --------- |
| Detects taps                    | Yes               | Yes       |
| Detects drag/pan/scale          | Yes               | Limited   |
| Material ripple                 | No                | Yes       |
| Needs Material ancestor         | No                | Yes       |
| Best for custom gestures        | Yes               | No        |
| Best for Material buttons/cards | No                | Yes       |

Use this rule:

```txt
Need ripple effect? Use InkWell.
Need custom gesture detection? Use GestureDetector.
```

---

## Common InkWell Mistake: Splash Not Visible

Problem:

```dart
Container(
  color: Colors.white,
  child: InkWell(
    onTap: () {},
    child: const Text('Tap'),
  ),
)
```

Sometimes the ripple may not appear properly because ink splashes are painted on the underlying `Material`. If an opaque `Container`, `Image`, or `DecoratedBox` is between `Material` and `InkWell`, the splash can be hidden. Flutter docs suggest using `Ink` so the decoration is painted on the Material itself. ([Flutter API Docs][3])

Better:

```dart
Material(
  child: Ink(
    color: Colors.white,
    child: InkWell(
      onTap: () {},
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Tap'),
      ),
    ),
  ),
)
```

---

# 4. Draggable

## What is `Draggable`?

`Draggable` makes a widget draggable.

Simple meaning:

```txt
Draggable = widget that user can drag
```

Flutter’s API describes `Draggable` as a widget that can be dragged to a `DragTarget`. When dragging starts, it displays a `feedback` widget that follows the user’s finger or pointer. If the user releases it over a `DragTarget`, that target can accept the data carried by the draggable. ([Flutter API Docs][4])

---

## Basic Draggable Example

```dart
Draggable<String>(
  data: 'Apple',
  feedback: Material(
    color: Colors.transparent,
    child: Container(
      width: 100,
      height: 100,
      color: Colors.red.withValues(alpha: 0.8),
      alignment: Alignment.center,
      child: const Text(
        'Apple',
        style: TextStyle(color: Colors.white),
      ),
    ),
  ),
  childWhenDragging: Container(
    width: 100,
    height: 100,
    color: Colors.grey,
    alignment: Alignment.center,
    child: const Text('Dragging...'),
  ),
  child: Container(
    width: 100,
    height: 100,
    color: Colors.red,
    alignment: Alignment.center,
    child: const Text(
      'Apple',
      style: TextStyle(color: Colors.white),
    ),
  ),
)
```

---

## Important Draggable Properties

| Property              | Meaning                                          |
| --------------------- | ------------------------------------------------ |
| `data`                | Data sent to `DragTarget`                        |
| `child`               | Normal widget                                    |
| `feedback`            | Widget shown while dragging                      |
| `childWhenDragging`   | Widget shown in original position while dragging |
| `axis`                | Restrict drag to horizontal/vertical             |
| `onDragStarted`       | Called when dragging starts                      |
| `onDragEnd`           | Called when drag ends                            |
| `onDragCompleted`     | Called when accepted by target                   |
| `onDraggableCanceled` | Called when not accepted                         |

---

## Example: Restrict Drag Direction

```dart
Draggable<String>(
  data: 'Box',
  axis: Axis.horizontal,
  feedback: Material(
    child: Container(
      width: 80,
      height: 80,
      color: Colors.blue,
    ),
  ),
  child: Container(
    width: 80,
    height: 80,
    color: Colors.blue,
  ),
)
```

Here, the widget can only be dragged horizontally.

---

# 5. DragTarget

## What is `DragTarget`?

`DragTarget` receives data from a `Draggable`.

Simple meaning:

```txt
DragTarget = drop area for draggable widget
```

Flutter’s API says `DragTarget` receives data when a `Draggable` is dropped. While a draggable is over the target, the target is asked whether it will accept the data, and if the user drops it there, the target is asked to accept the data. ([Flutter API Docs][5])

---

## Draggable + DragTarget Example

```dart
class DragTargetExample extends StatefulWidget {
  const DragTargetExample({super.key});

  @override
  State<DragTargetExample> createState() => _DragTargetExampleState();
}

class _DragTargetExampleState extends State<DragTargetExample> {
  String result = 'Drop fruit here';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Draggable & DragTarget'),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Draggable<String>(
            data: 'Apple',
            feedback: Material(
              color: Colors.transparent,
              child: Container(
                width: 100,
                height: 100,
                color: Colors.red.withValues(alpha: 0.8),
                alignment: Alignment.center,
                child: const Text(
                  'Apple',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            childWhenDragging: Container(
              width: 100,
              height: 100,
              color: Colors.grey.shade400,
              alignment: Alignment.center,
              child: const Text('Apple'),
            ),
            child: Container(
              width: 100,
              height: 100,
              color: Colors.red,
              alignment: Alignment.center,
              child: const Text(
                'Apple',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),

          const SizedBox(height: 50),

          DragTarget<String>(
            onWillAcceptWithDetails: (details) {
              return details.data == 'Apple';
            },
            onAcceptWithDetails: (details) {
              setState(() {
                result = '${details.data} accepted';
              });
            },
            builder: (context, candidateData, rejectedData) {
              final bool isHovering = candidateData.isNotEmpty;

              return Container(
                width: 220,
                height: 150,
                color: isHovering ? Colors.green : Colors.blueGrey,
                alignment: Alignment.center,
                child: Text(
                  result,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
```

---

## Important DragTarget Properties

| Property                  | Meaning                                   |
| ------------------------- | ----------------------------------------- |
| `builder`                 | Builds target UI                          |
| `onWillAcceptWithDetails` | Decide whether to accept dragged data     |
| `onAcceptWithDetails`     | Called when accepted data is dropped      |
| `onLeave`                 | Called when draggable leaves target       |
| `onMove`                  | Called when draggable moves inside target |
| `hitTestBehavior`         | Controls hit testing behavior             |

Note: Older callbacks like `onWillAccept` and `onAccept` are deprecated in favor of `onWillAcceptWithDetails` and `onAcceptWithDetails` in current Flutter API docs. ([Flutter API Docs][5])

---

## Real-Time Use Cases

Use `Draggable` and `DragTarget` for:

```txt
Drag-and-drop quiz
Kanban board
Reorder-like custom UI
Drag items into cart
Drag files/cards into zones
Puzzle game
Matching game
Dashboard customization
```

---

# 6. Dismissible

## What is `Dismissible`?

`Dismissible` allows a widget to be dismissed by dragging.

Simple meaning:

```txt
Dismissible = swipe to remove item
```

Flutter’s API describes `Dismissible` as a widget that can be dismissed by dragging in a given direction. Dragging or flinging causes the child to slide out of view, then it can animate its height or width to zero. ([Flutter API Docs][6])

---

## Basic Dismissible Example

```dart
class DismissibleExample extends StatefulWidget {
  const DismissibleExample({super.key});

  @override
  State<DismissibleExample> createState() => _DismissibleExampleState();
}

class _DismissibleExampleState extends State<DismissibleExample> {
  final List<String> items = [
    'Biryani',
    'Pizza',
    'Burger',
    'Dosa',
    'Idli',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dismissible List')),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final String item = items[index];

          return Dismissible(
            key: ValueKey(item),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
            onDismissed: (direction) {
              setState(() {
                items.removeAt(index);
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$item deleted'),
                ),
              );
            },
            child: ListTile(
              title: Text(item),
              subtitle: const Text('Swipe left to delete'),
            ),
          );
        },
      ),
    );
  }
}
```

---

## Important Dismissible Properties

| Property              | Meaning                                  |
| --------------------- | ---------------------------------------- |
| `key`                 | Required to uniquely identify item       |
| `child`               | Main visible item                        |
| `background`          | Background shown when swiping right/down |
| `secondaryBackground` | Background shown when swiping left/up    |
| `direction`           | Allowed dismiss direction                |
| `confirmDismiss`      | Confirm or cancel dismiss                |
| `onDismissed`         | Called after item is dismissed           |
| `dismissThresholds`   | How far user must drag                   |

`Dismissible.onDismissed` is called after the widget has been dismissed and after resizing finishes. ([Flutter API Docs][7])

---

## Dismissible with Confirm Dialog

```dart
Dismissible(
  key: ValueKey(item.id),
  direction: DismissDirection.endToStart,
  confirmDismiss: (direction) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this item?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  },
  background: Container(
    color: Colors.red,
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(Icons.delete, color: Colors.white),
  ),
  onDismissed: (direction) {
    setState(() {
      items.remove(item);
    });
  },
  child: ListTile(
    title: Text(item.name),
  ),
)
```

---

## Dismissible with Two Directions

```dart
Dismissible(
  key: ValueKey(item.id),
  background: Container(
    color: Colors.green,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.only(left: 20),
    child: const Icon(Icons.archive, color: Colors.white),
  ),
  secondaryBackground: Container(
    color: Colors.red,
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(Icons.delete, color: Colors.white),
  ),
  onDismissed: (direction) {
    if (direction == DismissDirection.startToEnd) {
      debugPrint('Archived');
    } else {
      debugPrint('Deleted');
    }
  },
  child: ListTile(
    title: Text(item.name),
  ),
)
```

---

## Common Dismissible Mistake

Bad:

```dart
Dismissible(
  key: ValueKey(index),
  child: ListTile(title: Text(items[index])),
)
```

Better:

```dart
Dismissible(
  key: ValueKey(item.id),
  child: ListTile(title: Text(item.name)),
)
```

Reason:

```txt
Index changes when list items are removed.
A stable item id is safer.
```

---

# 7. InteractiveViewer

## What is `InteractiveViewer`?

`InteractiveViewer` lets users pan and zoom a child widget.

Simple meaning:

```txt
InteractiveViewer = pinch zoom + drag/pan widget
```

Flutter’s API describes `InteractiveViewer` as a widget that enables pan and zoom interactions with its child; users can drag to pan or pinch to zoom. ([Flutter API Docs][8])

---

## Basic Example

```dart
InteractiveViewer(
  minScale: 0.5,
  maxScale: 4.0,
  child: Image.asset(
    'assets/images/map.png',
  ),
)
```

---

## InteractiveViewer with Large Image

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Zoom Image'),
  ),
  body: InteractiveViewer(
    minScale: 0.5,
    maxScale: 5.0,
    boundaryMargin: const EdgeInsets.all(80),
    child: Image.network(
      'https://example.com/large-image.jpg',
      fit: BoxFit.contain,
    ),
  ),
)
```

---

## Important InteractiveViewer Properties

| Property                   | Meaning                            |
| -------------------------- | ---------------------------------- |
| `child`                    | Widget to pan/zoom                 |
| `minScale`                 | Minimum zoom                       |
| `maxScale`                 | Maximum zoom                       |
| `panEnabled`               | Allow panning                      |
| `scaleEnabled`             | Allow zooming                      |
| `boundaryMargin`           | Extra panning area                 |
| `transformationController` | Programmatically control transform |
| `clipBehavior`             | Controls clipping                  |
| `onInteractionStart`       | Called when interaction starts     |
| `onInteractionUpdate`      | Called while panning/scaling       |
| `onInteractionEnd`         | Called when interaction ends       |

By default, `InteractiveViewer` clips its child using `Clip.hardEdge`. If `clipBehavior` is set to `Clip.none`, it may draw outside its original area, but it still will not receive gestures outside its original area. Flutter docs recommend ensuring the `InteractiveViewer` is the size of the area that should be interactive. ([Flutter API Docs][8])

---

## TransformationController Example

```dart
class InteractiveViewerControllerExample extends StatefulWidget {
  const InteractiveViewerControllerExample({super.key});

  @override
  State<InteractiveViewerControllerExample> createState() =>
      _InteractiveViewerControllerExampleState();
}

class _InteractiveViewerControllerExampleState
    extends State<InteractiveViewerControllerExample> {
  final TransformationController controller = TransformationController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void resetZoom() {
    controller.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InteractiveViewer'),
        actions: [
          IconButton(
            onPressed: resetZoom,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: InteractiveViewer(
        transformationController: controller,
        minScale: 0.5,
        maxScale: 4,
        child: Center(
          child: Image.asset('assets/images/map.png'),
        ),
      ),
    );
  }
}
```

---

## Use Cases

Use `InteractiveViewer` for:

```txt
Image zoom
Map-like UI
Diagram viewer
Certificate/document preview
Canvas editor
Large chart
Floor plan
Medical image preview
Product image zoom
```

---

# 8. Hit Testing

## What is Hit Testing?

Hit testing is the process Flutter uses to decide which widget is under the pointer and should receive the pointer event.

Simple meaning:

```txt
Hit testing = Flutter checks which widget user touched
```

When a user taps the screen:

```txt
Pointer touches screen
        ↓
Flutter checks widgets under that point
        ↓
Gesture system decides which recognizer wins
        ↓
Callback like onTap/onDrag is called
```

Flutter’s gesture docs explain that gesture detection sits above raw pointer events, and gesture disambiguation decides what gesture wins when multiple recognizers are involved. ([Flutter][1])

---

## HitTestBehavior

`HitTestBehavior` controls how widgets participate in hit testing.

Flutter’s API defines three important values: `deferToChild`, `opaque`, and `translucent`. `deferToChild` receives events only if a child is hit; `opaque` receives events inside its bounds and prevents targets behind it; `translucent` receives events inside its bounds and permits targets visually behind it to also be hit. ([Flutter API Docs][9])

| Value                          | Meaning                                                          |
| ------------------------------ | ---------------------------------------------------------------- |
| `HitTestBehavior.deferToChild` | Detect only when child is hit                                    |
| `HitTestBehavior.opaque`       | Detect whole area and block widgets behind                       |
| `HitTestBehavior.translucent`  | Detect whole area and allow widgets behind to also be considered |

---

## GestureDetector Behavior Example

```dart
GestureDetector(
  behavior: HitTestBehavior.opaque,
  onTap: () {
    debugPrint('Full area tapped');
  },
  child: SizedBox(
    width: 250,
    height: 100,
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text('Only text is visible'),
    ),
  ),
)
```

Without `opaque`, only the visible child area may be easy to hit depending on widget structure.

With `opaque`, the whole `SizedBox` area can receive taps.

### `HitTestBehavior.translucent` Example (Tap Passes Through to Widgets Behind)

```dart
Stack(
  children: [
    GestureDetector(
      onTap: () => debugPrint('Background tapped too!'),
      child: Container(width: 200, height: 200, color: Colors.blue.shade100),
    ),
    GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => debugPrint('Foreground overlay tapped'),
      child: const SizedBox(width: 200, height: 200),
    ),
  ],
)
```

---

# 8.5 `LongPressDraggable`, `Listener`, `IgnorePointer`, and `AbsorbPointer`

### `LongPressDraggable` (Drag Inside a Scrollable List)

Inside a `ListView`, normal `Draggable` steals vertical scroll gestures. Use `LongPressDraggable` so scrolling works normally and dragging begins only after a long press:

```dart
LongPressDraggable<String>(
  data: 'Task 1',
  feedback: const Material(child: Chip(label: Text('Moving Task 1'))),
  child: const ListTile(title: Text('Hold & drag me')),
)
```

### `Listener` (Raw Pointer Events)

When you need raw touch coordinates/pressure without Gesture Arena disambiguation:

```dart
Listener(
  onPointerDown: (event) => debugPrint('Down at ${event.position}'),
  onPointerMove: (event) => debugPrint('Moved delta ${event.delta}'),
  onPointerUp: (event) => debugPrint('Released'),
  child: Container(width: 150, height: 150, color: Colors.amber.shade100),
)
```

### `IgnorePointer` vs `AbsorbPointer`

| Widget | Blocks Child Taps? | Allows Widgets Behind to Receive Taps? |
| --- | --- | --- |
| `IgnorePointer(ignoring: true)` | Yes | **Yes** (taps pass right through) |
| `AbsorbPointer(absorbing: true)` | Yes | **No** (swallows taps so nothing behind gets clicked) |

```dart
AbsorbPointer(
  absorbing: isSubmitting,
  child: Opacity(
    opacity: isSubmitting ? 0.5 : 1.0,
    child: FilledButton(onPressed: () {}, child: const Text('Submit')),
  ),
)
```

---

## Default GestureDetector Behavior

Flutter’s `GestureDetector.behavior` docs say it defaults to `HitTestBehavior.deferToChild` when it has a child, and `HitTestBehavior.translucent` when it has no child. ([Flutter API Docs][10])

---

# 9. Gesture Arena

## What is Gesture Arena?

When multiple gesture recognizers compete for the same pointer, Flutter decides which one wins.

Simple meaning:

```txt
Gesture arena = competition between gesture recognizers
```

Example:

```txt
A child GestureDetector and parent GestureDetector both listen for tap.
User taps child.
Both enter gesture arena.
Flutter decides winner based on gesture rules.
```

This matters in cases like:

```txt
GestureDetector inside ListView
Horizontal drag inside vertical scroll
Nested clickable widgets
Draggable inside scrollable UI
InteractiveViewer inside scrollable UI
```

---

# 10. Parent and Child GestureDetector Example

```dart
GestureDetector(
  onTap: () {
    debugPrint('Parent tapped');
  },
  child: Container(
    color: Colors.blue.shade100,
    padding: const EdgeInsets.all(40),
    child: GestureDetector(
      onTap: () {
        debugPrint('Child tapped');
      },
      child: Container(
        width: 150,
        height: 100,
        color: Colors.orange,
        alignment: Alignment.center,
        child: const Text('Child'),
      ),
    ),
  ),
)
```

When tapping the child, the child gesture usually wins for that tap.

Important idea:

```txt
Hit testing finds candidates.
Gesture arena resolves conflicts.
```

---

# 11. Complete Example: Interaction Demo Screen

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const InteractionDemoApp());
}

class InteractionDemoApp extends StatelessWidget {
  const InteractionDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: InteractionDemoScreen(),
    );
  }
}

class InteractionDemoScreen extends StatefulWidget {
  const InteractionDemoScreen({super.key});

  @override
  State<InteractionDemoScreen> createState() => _InteractionDemoScreenState();
}

class _InteractionDemoScreenState extends State<InteractionDemoScreen> {
  final List<String> tasks = [
    'Learn GestureDetector',
    'Practice InkWell',
    'Try Dismissible',
  ];

  String droppedValue = 'Drop item here';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interaction Widgets'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Material(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('InkWell tapped')),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Text('InkWell with ripple'),
              ),
            ),
          ),

          const SizedBox(height: 20),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onDoubleTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Double tapped')),
              );
            },
            child: Container(
              height: 100,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('Double tap this area'),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Draggable<String>(
                data: 'Flutter',
                feedback: Material(
                  color: Colors.transparent,
                  child: Chip(
                    label: const Text('Flutter'),
                    backgroundColor: Colors.deepPurple.shade100,
                  ),
                ),
                childWhenDragging: const Chip(
                  label: Text('Dragging...'),
                ),
                child: const Chip(
                  label: Text('Drag Flutter'),
                ),
              ),

              DragTarget<String>(
                onWillAcceptWithDetails: (details) {
                  return details.data == 'Flutter';
                },
                onAcceptWithDetails: (details) {
                  setState(() {
                    droppedValue = '${details.data} dropped';
                  });
                },
                builder: (context, candidateData, rejectedData) {
                  return Container(
                    width: 160,
                    height: 80,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: candidateData.isEmpty
                          ? Colors.grey.shade300
                          : Colors.green.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(droppedValue),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Swipe task to delete',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          ...tasks.map((task) {
            return Dismissible(
              key: ValueKey(task),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (direction) {
                setState(() {
                  tasks.remove(task);
                });
              },
              child: ListTile(
                title: Text(task),
              ),
            );
          }),

          const SizedBox(height: 20),

          SizedBox(
            height: 260,
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              child: Container(
                width: 500,
                height: 500,
                color: Colors.blueGrey.shade100,
                alignment: Alignment.center,
                child: const Text(
                  'Pinch zoom / drag pan',
                  style: TextStyle(fontSize: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

# 12. Common Beginner Mistakes

## Mistake 1: Using InkWell without Material

Wrong:

```dart
InkWell(
  onTap: () {},
  child: Container(
    color: Colors.blue,
    child: const Text('Tap'),
  ),
)
```

Better:

```dart
Material(
  child: InkWell(
    onTap: () {},
    child: const Padding(
      padding: EdgeInsets.all(16),
      child: Text('Tap'),
    ),
  ),
)
```

---

## Mistake 2: Using GestureDetector when InkWell is better

Not best for Material list/card:

```dart
GestureDetector(
  onTap: () {},
  child: Card(...),
)
```

Better:

```dart
Card(
  child: InkWell(
    onTap: () {},
    child: ...
  ),
)
```

Reason:

```txt
InkWell gives user visible touch feedback.
```

---

## Mistake 3: Forgetting feedback in Draggable

Wrong:

```dart
Draggable<String>(
  data: 'Item',
  child: Text('Item'),
)
```

`feedback` is required in `Draggable`.

Correct:

```dart
Draggable<String>(
  data: 'Item',
  feedback: Material(child: Text('Item')),
  child: Text('Item'),
)
```

---

## Mistake 4: Not removing item after Dismissible

Bad:

```dart
onDismissed: (direction) {
  debugPrint('Dismissed');
}
```

Better:

```dart
onDismissed: (direction) {
  setState(() {
    items.removeAt(index);
  });
}
```

Reason:

```txt
After dismissal, the item should be removed from the list data.
```

---

## Mistake 5: Using unstable Dismissible key

Bad:

```dart
key: ValueKey(index)
```

Better:

```dart
key: ValueKey(item.id)
```

---

## Mistake 6: GestureDetector area too small

Problem:

```dart
GestureDetector(
  onTap: () {},
  child: const Text('Tap'),
)
```

Only the text area is clickable.

Better:

```dart
GestureDetector(
  behavior: HitTestBehavior.opaque,
  onTap: () {},
  child: const SizedBox(
    width: 200,
    height: 60,
    child: Center(child: Text('Tap')),
  ),
)
```

---

## Mistake 7: InteractiveViewer inside another scrollable

If `InteractiveViewer` is inside `ListView`, scrolling and panning gestures may compete.

Better strategies:

```txt
Give InteractiveViewer fixed height.
Avoid placing huge zoomable area directly inside complex scroll views.
Disable parent scroll while zooming if needed.
Use proper layout boundaries.
```

---

# 13. Best Practices

```txt
Use InkWell for Material clickable cards, list items, and buttons.
Use GestureDetector for custom gestures like drag, pan, double tap, and scale.
Use Material + Ink/InkWell when ripple is required over decorated content.
Use Draggable and DragTarget for drag-and-drop UI.
Use stable data with Draggable<T> and DragTarget<T>.
Use Dismissible for swipe-to-delete/archive list items.
Always remove dismissed items from the data list.
Use stable keys for Dismissible.
Use InteractiveViewer for zoomable images, maps, diagrams, and charts.
Use HitTestBehavior.opaque for larger invisible tap areas.
Do not over-nest gesture detectors unnecessarily.
```

---

# 14. Quick Comparison Table

| Concept             | Main Use                          |
| ------------------- | --------------------------------- |
| `GestureDetector`   | Detect custom gestures            |
| `InkWell`           | Click/tap with Material ripple    |
| `Draggable`         | Make widget draggable             |
| `DragTarget`        | Accept dragged data               |
| `Dismissible`       | Swipe to dismiss list item        |
| `InteractiveViewer` | Pan and zoom content              |
| `HitTestBehavior`   | Control pointer hit area behavior |
| Gesture arena       | Resolves competing gestures       |

---

# 15. Practice Tasks

## Task 1: GestureDetector Card

Create a `Container` wrapped with `GestureDetector`.

Handle:

```txt
onTap
onDoubleTap
onLongPress
```

Show different SnackBars for each.

---

## Task 2: InkWell Product Card

Create a product card using:

```txt
Card
Material
InkWell
ListTile
```

Show ripple effect when tapped.

---

## Task 3: Drag and Drop Quiz

Create two draggable items:

```txt
Flutter
Java
```

Create two targets:

```txt
Mobile App
Backend
```

Accept only correct matches.

---

## Task 4: Dismissible Todo List

Create todo list with `Dismissible`.

Rules:

```txt
Swipe left → delete
Show red delete background
Remove item from list
Show SnackBar after delete
```

---

## Task 5: Confirm Dismiss

Add confirmation dialog before deleting a task.

Use:

```txt
confirmDismiss
AlertDialog
```

---

## Task 6: Interactive Image Viewer

Show an image using `InteractiveViewer`.

Allow:

```txt
Pinch zoom
Pan
Reset zoom button
```

Use `TransformationController`.

---

## Task 7: Hit Testing Demo

Create a large `SizedBox` with only small text inside.

Test:

```txt
GestureDetector without behavior
GestureDetector with HitTestBehavior.opaque
```

Observe the tap area difference.

---

# 16. Final Summary

Use this decision guide:

```txt
Need custom tap/double tap/long press/drag?
Use GestureDetector.

Need Material ripple touch feedback?
Use InkWell.

Need drag an item?
Use Draggable.

Need receive dropped item?
Use DragTarget.

Need swipe to delete/archive?
Use Dismissible.

Need zoom and pan?
Use InteractiveViewer.

Need bigger invisible tap area?
Use HitTestBehavior.opaque.

Need allow widgets behind to also be hit?
Understand HitTestBehavior.translucent.
```

Most real Flutter apps use these patterns:

```txt
InkWell        → product cards, settings rows, dashboard cards
GestureDetector → custom image gestures, double-tap like, custom drag
Dismissible   → todo list, cart items, notifications, messages
Draggable     → quiz games, kanban boards, drag-to-cart UI
InteractiveViewer → maps, diagrams, zoomable images, document previews
```

The most important idea:

```txt
GestureDetector detects interaction.
InkWell adds Material touch feedback.
Hit testing decides which widget receives the touch.
Gesture arena decides which gesture wins.
```

[1]: https://docs.flutter.dev/ui/interactivity/gestures "Taps, drags, and other gestures"
[2]: https://api.flutter.dev/flutter/widgets/GestureDetector-class.html "GestureDetector class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/material/InkWell-class.html "InkWell class - material library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/Draggable-class.html "Draggable class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/widgets/DragTarget-class.html "DragTarget class - widgets library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/Dismissible-class.html "Dismissible class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/widgets/Dismissible/onDismissed.html "onDismissed property - Dismissible class - widgets library"
[8]: https://api.flutter.dev/flutter/widgets/InteractiveViewer-class.html "InteractiveViewer class - widgets library - Dart API"
[9]: https://api.flutter.dev/flutter/rendering/HitTestBehavior.html "HitTestBehavior enum - rendering library - Dart API"
[10]: https://api.flutter.dev/flutter/widgets/GestureDetector/behavior.html "behavior property - GestureDetector class - widgets library"

---

⬅️ [Previous: Module 23](../23-CustomPainting/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 25](../25-Accessibility/Readme.md) ➡️
