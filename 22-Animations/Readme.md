# Flutter Animations

## Topics Covered

```txt
Implicit animations
AnimatedContainer
AnimatedOpacity
AnimatedPositioned
TweenAnimationBuilder
Hero
AnimationController
Tween
CurvedAnimation
Lottie
Rive
```

---

# 1. Introduction

Animation makes UI feel smooth, modern, and interactive.

Common animation examples:

```txt
Button grows when clicked
Card changes color smoothly
Image fades in
Widget moves from one position to another
Profile image flies from list page to detail page
Loading animation using Lottie
Interactive character animation using Rive
```

Flutter provides many animation tools. The simplest way is **implicit animation**, where Flutter automatically animates property changes. For complex animations, Flutter gives lower-level tools like `AnimationController`, `Tween`, and `CurvedAnimation`. Flutter’s official docs describe implicit animations as widgets that automatically animate changes to their properties without manually managing the intermediate animation behavior. ([Flutter][1])

---

# 2. Types of Animations in Flutter

Flutter animations can be understood in three main levels:

```txt
Beginner level       → Implicit animations
Intermediate level   → TweenAnimationBuilder
Advanced level       → AnimationController + Tween + CurvedAnimation
Special animations   → Hero, Lottie, Rive
```

---

# 3. Implicit Animations

## What are Implicit Animations?

Implicit animations are animations where you only change a property, and Flutter automatically animates from the old value to the new value.

Simple meaning:

```txt
Implicit animation = Flutter handles the animation automatically
```

Example:

```txt
Old width: 100
New width: 250
Flutter smoothly animates from 100 to 250
```

You do not need to manually create:

```txt
AnimationController
Tween
Listener
TickerProvider
```

Use implicit animations when the animation is simple and based on widget property changes.

---

# 4. `AnimatedContainer`

## What is `AnimatedContainer`?

`AnimatedContainer` is like a normal `Container`, but it automatically animates changes in its properties.

Simple meaning:

```txt
AnimatedContainer = Container with automatic animation
```

Use it to animate:

```txt
width
height
color
padding
margin
alignment
decoration
borderRadius
```

---

## Basic Example

```dart
class AnimatedContainerExample extends StatefulWidget {
  const AnimatedContainerExample({super.key});

  @override
  State<AnimatedContainerExample> createState() =>
      _AnimatedContainerExampleState();
}

class _AnimatedContainerExampleState extends State<AnimatedContainerExample> {
  bool isExpanded = false;

  void toggleBox() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AnimatedContainer'),
      ),
      body: Center(
        child: GestureDetector(
          onTap: toggleBox,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            width: isExpanded ? 250 : 120,
            height: isExpanded ? 250 : 120,
            decoration: BoxDecoration(
              color: isExpanded ? Colors.deepPurple : Colors.orange,
              borderRadius: BorderRadius.circular(
                isExpanded ? 40 : 12,
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Tap',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## Code Explanation

```dart
duration: Duration(milliseconds: 500)
```

Animation takes 500 milliseconds.

```dart
curve: Curves.easeInOut
```

Animation starts smoothly, speeds up, then slows down.

```dart
width: isExpanded ? 250 : 120
```

Width changes based on state.

```dart
setState(() {
  isExpanded = !isExpanded;
});
```

When state changes, `AnimatedContainer` animates automatically.

---

## When to Use `AnimatedContainer`

Use it for:

```txt
Expanding cards
Changing button size
Animated background color
Animated border radius
Animated dashboard cards
Profile card expansion
Selection effects
```

---

# 5. `AnimatedOpacity`

## What is `AnimatedOpacity`?

`AnimatedOpacity` smoothly changes widget visibility by animating opacity.

Simple meaning:

```txt
AnimatedOpacity = fade in / fade out animation
```

Opacity values:

```txt
1.0 → fully visible
0.5 → half visible
0.0 → invisible
```

---

## Basic Example

```dart
class AnimatedOpacityExample extends StatefulWidget {
  const AnimatedOpacityExample({super.key});

  @override
  State<AnimatedOpacityExample> createState() =>
      _AnimatedOpacityExampleState();
}

class _AnimatedOpacityExampleState extends State<AnimatedOpacityExample> {
  bool isVisible = true;

  void toggleVisibility() {
    setState(() {
      isVisible = !isVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AnimatedOpacity'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: isVisible ? 1.0 : 0.0,
              child: Container(
                width: 180,
                height: 180,
                color: Colors.blue,
                alignment: Alignment.center,
                child: const Text(
                  'Hello',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: toggleVisibility,
              child: const Text('Show / Hide'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Important Note

When opacity is `0.0`, the widget is invisible but still exists in the layout.

Meaning:

```txt
It still takes space.
It may still receive taps unless you handle it.
```

For better control:

```dart
IgnorePointer(
  ignoring: !isVisible,
  child: AnimatedOpacity(
    opacity: isVisible ? 1 : 0,
    duration: const Duration(milliseconds: 400),
    child: YourWidget(),
  ),
)
```

Use `IgnorePointer` if the hidden widget should not receive taps.

---

# 6. `AnimatedPositioned`

## What is `AnimatedPositioned`?

`AnimatedPositioned` smoothly changes the position of a widget inside a `Stack`.

Simple meaning:

```txt
AnimatedPositioned = move widget smoothly inside Stack
```

Important rule:

```txt
AnimatedPositioned must be used inside Stack.
```

Flutter’s `Positioned` documentation says a `Positioned` widget controls where a child of a `Stack` is positioned and must be a descendant of a `Stack`. `AnimatedPositioned` follows the same layout idea but animates position changes. ([Flutter API Docs][2])

---

## Basic Example

```dart
class AnimatedPositionedExample extends StatefulWidget {
  const AnimatedPositionedExample({super.key});

  @override
  State<AnimatedPositionedExample> createState() =>
      _AnimatedPositionedExampleState();
}

class _AnimatedPositionedExampleState
    extends State<AnimatedPositionedExample> {
  bool moved = false;

  void moveBox() {
    setState(() {
      moved = !moved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AnimatedPositioned'),
      ),
      body: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            top: moved ? 400 : 100,
            left: moved ? 220 : 40,
            child: GestureDetector(
              onTap: moveBox,
              child: Container(
                width: 100,
                height: 100,
                color: Colors.red,
                alignment: Alignment.center,
                child: const Text(
                  'Move',
                  style: TextStyle(color: Colors.white),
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

## When to Use `AnimatedPositioned`

Use it for:

```txt
Moving floating button
Animated badge
Sliding cards
Moving character
Custom drawer animation
Stack-based UI movement
```

---

# 7. Implicit Animation Comparison

| Widget               | Animates                                 |
| -------------------- | ---------------------------------------- |
| `AnimatedContainer`  | Size, color, margin, padding, decoration |
| `AnimatedOpacity`    | Visibility/fade                          |
| `AnimatedPositioned` | Position inside `Stack`                  |
| `AnimatedAlign`      | Alignment                                |
| `AnimatedPadding`    | Padding                                  |
| `AnimatedSwitcher`   | Switching child widgets                  |
| `AnimatedCrossFade`  | Cross-fading between two widgets         |

### Examples of Additional Implicit Animations

#### `AnimatedAlign` & `AnimatedPadding`

```dart
AnimatedAlign(
  alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
  duration: const Duration(milliseconds: 350),
  curve: Curves.easeOut,
  child: const Icon(Icons.directions_run, size: 36),
)

AnimatedPadding(
  padding: EdgeInsets.all(isExpanded ? 24 : 8),
  duration: const Duration(milliseconds: 300),
  child: const Text('Smooth padding change'),
)
```

#### `AnimatedSwitcher` (Remember to Provide Distinct `Key`s!)

`AnimatedSwitcher` animates between old and new children. When the widget type stays the same (e.g. `Text` → `Text`), give each child a `ValueKey` so Flutter detects the change:

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  transitionBuilder: (child, animation) =>
      ScaleTransition(scale: animation, child: child),
  child: Text(
    '$count',
    key: ValueKey<int>(count),
    style: const TextStyle(fontSize: 32),
  ),
)
```

#### `AnimatedCrossFade`

```dart
AnimatedCrossFade(
  firstChild: const Text('Loading...'),
  secondChild: const Text('Loaded!'),
  crossFadeState:
      isLoaded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
  duration: const Duration(milliseconds: 400),
)
```

---

# 8. `TweenAnimationBuilder`

## What is `TweenAnimationBuilder`?

`TweenAnimationBuilder` animates a value from a start value to an end value and rebuilds UI during animation.

Simple meaning:

```txt
TweenAnimationBuilder = animate any value without manually using AnimationController
```

Flutter’s API says `TweenAnimationBuilder` animates a widget property to a target value whenever that target value changes. The animated property type is defined by the tween, such as `Tween<double>`, `ColorTween`, or `RectTween`. ([Flutter API Docs][3])

---

## Basic Syntax

```dart
TweenAnimationBuilder<double>(
  tween: Tween<double>(begin: 0, end: 1),
  duration: const Duration(seconds: 1),
  builder: (context, value, child) {
    return Widget;
  },
)
```

---

## Example: Animated Progress Bar

```dart
class TweenAnimationBuilderExample extends StatelessWidget {
  const TweenAnimationBuilderExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TweenAnimationBuilder'),
      ),
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 0.75),
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(value * 100).round()}%',
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 250,
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
```

---

## Example: Scale Animation

```dart
TweenAnimationBuilder<double>(
  tween: Tween<double>(begin: 0.5, end: 1.0),
  duration: const Duration(milliseconds: 600),
  curve: Curves.elasticOut,
  builder: (context, scale, child) {
    return Transform.scale(
      scale: scale,
      child: child,
    );
  },
  child: const Icon(
    Icons.favorite,
    color: Colors.red,
    size: 80,
  ),
)
```

The `child` parameter is useful because Flutter can build the unchanged child once instead of rebuilding it on every animation tick. Flutter’s docs mention this optimization for `TweenAnimationBuilder.child`. ([Flutter API Docs][4])

---

## When to Use `TweenAnimationBuilder`

Use it when:

```txt
You want to animate numbers
You want to animate progress
You want to animate scale
You want custom animation without controller
You do not need play/pause/reverse control
```

---

# 9. `Hero` Animation

## What is `Hero`?

`Hero` creates a shared element animation between two screens.

Simple meaning:

```txt
Hero = same widget appears to fly from one screen to another
```

Flutter’s `Hero` API says a `Hero` marks its child as a candidate for hero animations. When navigating between routes, if both routes have heroes with matching tags, Flutter animates the shared visual feature from one page to the other. ([Flutter API Docs][5])

---

## Common Use Cases

```txt
Product image from list page to details page
Profile photo from contact list to profile screen
Course thumbnail to course details
Food image to food details
Doctor image to doctor profile
```

---

## Important Rule

Both screens must have:

```txt
Hero widgets with the same tag
```

Flutter’s `Hero.tag` documentation says if the tag matches another `Hero` on the route being navigated to or from, then the hero animation is triggered. ([Flutter API Docs][6])

---

## Example: Product List to Product Details

### First Screen

```dart
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const String imageUrl =
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Hero(
              tag: 'product-image-1',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            title: const Text('Special Food'),
            subtitle: const Text('Tap to view details'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProductDetailsScreen(),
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

### Second Screen

```dart
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const String imageUrl =
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'product-image-1',
            child: Image.network(
              imageUrl,
              width: double.infinity,
              height: 280,
              fit: BoxFit.cover,
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Special Food',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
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

## Hero Common Mistakes

```txt
Different tags on both screens
Duplicate Hero tags on same route
Hero child looks very different on both screens
Using Hero for unrelated widgets
Putting complex changing UI inside Hero
```

Best practice:

```txt
Use stable unique tags like product.id or user.id.
```

Example:

```dart
Hero(
  tag: 'product-${product.id}',
  child: Image.network(product.imageUrl),
)
```

---

# 10. Explicit Animations

## What are Explicit Animations?

Explicit animations give you full control over the animation.

Simple meaning:

```txt
Explicit animation = developer manually controls animation behavior
```

You use explicit animations when you need:

```txt
Start animation manually
Stop animation
Reverse animation
Repeat animation
Chain multiple animations
Control animation status
Create complex motion
```

Main tools:

```txt
AnimationController
Tween
CurvedAnimation
AnimatedBuilder
AnimatedWidget
```

---

# 11. `AnimationController`

## What is `AnimationController`?

`AnimationController` controls an animation’s progress.

Simple meaning:

```txt
AnimationController = remote control for animation
```

Flutter’s API says `AnimationController` can play an animation forward or reverse, stop it, set a value, define bounds, and create physics-based effects. By default, it produces values from `0.0` to `1.0` over a duration. ([Flutter API Docs][7])

---

## Important Methods

| Method      | Meaning                                   |
| ----------- | ----------------------------------------- |
| `forward()` | Start animation from current value to end |
| `reverse()` | Play animation backward                   |
| `repeat()`  | Repeat animation                          |
| `stop()`    | Stop animation                            |
| `reset()`   | Set animation value back to start         |
| `dispose()` | Clean up controller                       |

---

## `SingleTickerProviderStateMixin`

`AnimationController` needs `vsync`.

Simple meaning:

```txt
vsync = prevents animation from running when widget is not visible
```

Common pattern:

```dart
class _MyWidgetState extends State<MyWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
}
```

### `TickerProviderStateMixin` & `addStatusListener`

- Use **`TickerProviderStateMixin`** (instead of `SingleTickerProviderStateMixin`) whenever one `State` creates **2 or more** `AnimationController`s.
- Use **`addStatusListener`** to react when an animation finishes (`completed`) or returns to start (`dismissed`), e.g. to auto-reverse or loop:

```dart
controller.addStatusListener((status) {
  if (status == AnimationStatus.completed) {
    controller.reverse();
  } else if (status == AnimationStatus.dismissed) {
    controller.forward();
  }
});
```

---

# 12. `Tween`

## What is `Tween`?

`Tween` defines the start and end values of an animation.

Simple meaning:

```txt
Tween = from value to value
```

Flutter’s `Tween` API defines it as a linear interpolation between a beginning and ending value. It is useful when you want to interpolate across a range. ([Flutter API Docs][8])

Example:

```dart
Tween<double>(begin: 0, end: 200)
```

Meaning:

```txt
Animate from 0 to 200
```

Other tweens:

```dart
ColorTween(begin: Colors.red, end: Colors.blue)
Tween<Offset>(begin: Offset.zero, end: const Offset(1, 0))
Tween<double>(begin: 0.5, end: 1.0)
```

---

# 13. `CurvedAnimation`

## What is `CurvedAnimation`?

`CurvedAnimation` adds a curve to an animation.

Simple meaning:

```txt
CurvedAnimation = changes animation speed pattern
```

Flutter’s API says `CurvedAnimation` applies a non-linear curve to another animation and can use different curves for forward and reverse directions. ([Flutter API Docs][9])

---

## Without Curve

```txt
Animation moves at same speed from start to end.
```

## With Curve

```txt
Animation can start slow, speed up, bounce, overshoot, or slow down.
```

Common curves:

```txt
Curves.linear
Curves.easeIn
Curves.easeOut
Curves.easeInOut
Curves.bounceOut
Curves.elasticOut
Curves.fastOutSlowIn
```

---

# 14. AnimationController + Tween + CurvedAnimation Example

```dart
class ExplicitAnimationExample extends StatefulWidget {
  const ExplicitAnimationExample({super.key});

  @override
  State<ExplicitAnimationExample> createState() =>
      _ExplicitAnimationExampleState();
}

class _ExplicitAnimationExampleState extends State<ExplicitAnimationExample>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> sizeAnimation;
  late Animation<Color?> colorAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    final curvedAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    sizeAnimation = Tween<double>(
      begin: 100,
      end: 220,
    ).animate(curvedAnimation);

    colorAnimation = ColorTween(
      begin: Colors.orange,
      end: Colors.deepPurple,
    ).animate(curvedAnimation);
  }

  void playAnimation() {
    if (controller.status == AnimationStatus.completed) {
      controller.reverse();
    } else {
      controller.forward();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explicit Animation'),
      ),
      body: Center(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            return Container(
              width: sizeAnimation.value,
              height: sizeAnimation.value,
              decoration: BoxDecoration(
                color: colorAnimation.value,
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Animate',
                style: TextStyle(color: Colors.white),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: playAnimation,
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
```

---

## Code Explanation

```dart
controller = AnimationController(
  vsync: this,
  duration: Duration(seconds: 1),
);
```

Creates the animation controller.

```dart
CurvedAnimation(
  parent: controller,
  curve: Curves.easeInOut,
)
```

Makes the animation move smoothly.

```dart
Tween<double>(begin: 100, end: 220)
```

Defines the size range.

```dart
.animate(curvedAnimation)
```

Connects the tween to the animation.

```dart
AnimatedBuilder(
  animation: controller,
  builder: ...
)
```

Rebuilds only the animated UI while the animation runs.

```dart
controller.dispose();
```

Important to avoid memory leaks.

---

# 15. Explicit Animation Flow

```txt
AnimationController
        ↓
CurvedAnimation
        ↓
Tween
        ↓
AnimatedBuilder / AnimatedWidget
        ↓
Animated UI
```

Example:

```txt
Controller value: 0.0 to 1.0
Curve changes movement speed
Tween converts 0.0 to 1.0 into 100 to 220
Widget uses current tween value
```

---

# 16. Implicit vs Explicit Animations

| Feature              | Implicit Animation                     | Explicit Animation                       |
| -------------------- | -------------------------------------- | ---------------------------------------- |
| Control              | Low                                    | High                                     |
| Complexity           | Easy                                   | More code                                |
| Controller needed    | No                                     | Yes                                      |
| Good for             | Simple property changes                | Complex controlled animation             |
| Examples             | `AnimatedContainer`, `AnimatedOpacity` | `AnimationController`, `AnimatedBuilder` |
| Can repeat easily    | Not ideal                              | Yes                                      |
| Can reverse manually | Limited                                | Yes                                      |
| Can chain animations | Limited                                | Better                                   |

Use this rule:

```txt
Simple animation → implicit
Custom controlled animation → explicit
```

---

# 17. Multiple Tweens with One Controller

One controller can control many animations.

```dart
late Animation<double> fadeAnimation;
late Animation<Offset> slideAnimation;
late Animation<double> scaleAnimation;
```

Setup:

```dart
fadeAnimation = Tween<double>(
  begin: 0,
  end: 1,
).animate(controller);

slideAnimation = Tween<Offset>(
  begin: const Offset(0, 0.3),
  end: Offset.zero,
).animate(controller);

scaleAnimation = Tween<double>(
  begin: 0.8,
  end: 1,
).animate(controller);
```

Use:

```dart
FadeTransition(
  opacity: fadeAnimation,
  child: SlideTransition(
    position: slideAnimation,
    child: ScaleTransition(
      scale: scaleAnimation,
      child: const Text('Welcome'),
    ),
  ),
)
```

### Staggered Animations Using `Interval` & `AnimatedWidget`

Use `Interval(start, end)` inside `CurvedAnimation` so different properties animate during different slices of the same `0.0 → 1.0` timeline:

```dart
// Fade runs from 0% to 50% of duration; scale runs from 40% to 100%
fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
  CurvedAnimation(parent: controller, curve: const Interval(0.0, 0.5)),
);
scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
  CurvedAnimation(parent: controller, curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack)),
);
```

And you can extract clean reusable animated widgets by subclassing **`AnimatedWidget`**:

```dart
class PulsingLogo extends AnimatedWidget {
  const PulsingLogo({super.key, required Animation<double> scale})
      : super(listenable: scale);

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;
    return Transform.scale(
      scale: animation.value,
      child: const FlutterLogo(size: 80),
    );
  }
}
```

---

# 18. Lottie

## What is Lottie?

Lottie is used to show lightweight vector animations from JSON files.

Simple meaning:

```txt
Lottie = ready-made animation file used in app
```

The Flutter `lottie` package page says Lottie parses Adobe After Effects animations exported as JSON with Bodymovin and renders them in Flutter. The package works on Android, iOS, macOS, Linux, Windows, and web. ([Dart packages][10])

---

## When to Use Lottie

Use Lottie for:

```txt
Splash animations
Loading animations
Success animations
Error animations
Empty state animations
Onboarding illustrations
Payment success
Order placed animation
```

---

## Add Package

```bash
flutter pub add lottie
```

Or:

```yaml
dependencies:
  lottie: ^latest
```

Use the latest version from pub.dev.

---

## Add Asset

Folder:

```txt
assets/
└── animations/
    └── success.json
```

`pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/animations/
```

---

## Basic Lottie Asset Example

```dart
import 'package:lottie/lottie.dart';

Lottie.asset(
  'assets/animations/success.json',
  width: 200,
  height: 200,
)
```

---

## Lottie Network Example

```dart
Lottie.network(
  'https://example.com/animation.json',
  width: 200,
  height: 200,
)
```

---

## Lottie with Controller

```dart
class LottieControllerExample extends StatefulWidget {
  const LottieControllerExample({super.key});

  @override
  State<LottieControllerExample> createState() =>
      _LottieControllerExampleState();
}

class _LottieControllerExampleState extends State<LottieControllerExample>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void playAnimation() {
    controller
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Lottie.asset(
          'assets/animations/success.json',
          controller: controller,
          onLoaded: (composition) {
            controller.duration = composition.duration;
          },
        ),
        ElevatedButton(
          onPressed: playAnimation,
          child: const Text('Play'),
        ),
      ],
    );
  }
}
```

---

# 19. Rive

## What is Rive?

Rive is used for real-time, interactive vector animations.

Simple meaning:

```txt
Rive = interactive animation system for Flutter
```

The `rive` package page says Rive Flutter is a runtime library for Rive, a real-time interactive design tool, and it allows you to fully control Rive files in Flutter apps and games. ([Dart packages][11])

---

## Lottie vs Rive

| Feature         | Lottie                       | Rive                                            |
| --------------- | ---------------------------- | ----------------------------------------------- |
| File type       | JSON animation               | `.riv` file                                     |
| Best for        | Pre-made linear animations   | Interactive/state-machine animations            |
| Control         | Basic to moderate            | Strong interactive control                      |
| Use cases       | Loading, success, onboarding | Game UI, interactive icons, animated characters |
| Created using   | After Effects + Bodymovin    | Rive editor                                     |
| Flutter package | `lottie`                     | `rive`                                          |

---

## Add Package

```bash
flutter pub add rive
```

Or:

```yaml
dependencies:
  rive: ^latest
```

Use the latest version from pub.dev.

---

## Add Asset

Folder:

```txt
assets/
└── rive/
    └── character.riv
```

`pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/rive/
```

---

## Basic Rive Asset Example

```dart
import 'package:rive/rive.dart';

RiveAnimation.asset(
  'assets/rive/character.riv',
)
```

---

## Rive with Animation Name

```dart
RiveAnimation.asset(
  'assets/rive/character.riv',
  animations: ['idle'],
)
```

---

## Rive with State Machine

```dart
class RiveStateMachineExample extends StatefulWidget {
  const RiveStateMachineExample({super.key});

  @override
  State<RiveStateMachineExample> createState() =>
      _RiveStateMachineExampleState();
}

class _RiveStateMachineExampleState extends State<RiveStateMachineExample> {
  SMITrigger? jumpTrigger;

  void onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      'State Machine 1',
    );

    if (controller != null) {
      artboard.addController(controller);

      jumpTrigger = controller.findInput<bool>('jump') as SMITrigger?;
    }
  }

  void jump() {
    jumpTrigger?.fire();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 300,
          child: RiveAnimation.asset(
            'assets/rive/character.riv',
            onInit: onRiveInit,
          ),
        ),
        ElevatedButton(
          onPressed: jump,
          child: const Text('Jump'),
        ),
      ],
    );
  }
}
```

---

## When to Use Rive

Use Rive for:

```txt
Animated app mascot
Interactive login character
Animated buttons
Game UI
Reaction animations
State-based icons
Interactive onboarding
Animated progress states
```

---

# 20. Complete Animation Decision Guide

| Need                                             | Best Option             |
| ------------------------------------------------ | ----------------------- |
| Animate color/size/radius                        | `AnimatedContainer`     |
| Fade widget in/out                               | `AnimatedOpacity`       |
| Move widget inside Stack                         | `AnimatedPositioned`    |
| Animate number/progress/scale without controller | `TweenAnimationBuilder` |
| Shared image between screens                     | `Hero`                  |
| Repeat/reverse/play manually                     | `AnimationController`   |
| Convert 0–1 to custom range                      | `Tween`                 |
| Add smooth/bounce/ease movement                  | `CurvedAnimation`       |
| Ready-made JSON animation                        | `Lottie`                |
| Interactive vector animation                     | `Rive`                  |

---

# 21. Common Beginner Mistakes

## Mistake 1: Using `AnimationController` for simple animations

Not needed:

```txt
Use AnimationController just to change container color
```

Better:

```dart
AnimatedContainer(...)
```

---

## Mistake 2: Forgetting `setState()` in implicit animation

Wrong:

```dart
isExpanded = !isExpanded;
```

Correct:

```dart
setState(() {
  isExpanded = !isExpanded;
});
```

---

## Mistake 3: Forgetting to dispose controller

Wrong:

```dart
controller = AnimationController(vsync: this);
```

No dispose.

Correct:

```dart
@override
void dispose() {
  controller.dispose();
  super.dispose();
}
```

---

## Mistake 4: Using `AnimatedPositioned` outside `Stack`

Wrong:

```dart
Column(
  children: [
    AnimatedPositioned(...),
  ],
)
```

Correct:

```dart
Stack(
  children: [
    AnimatedPositioned(...),
  ],
)
```

---

## Mistake 5: Duplicate Hero tags

Wrong:

```dart
Hero(tag: 'image', child: ...)
Hero(tag: 'image', child: ...)
```

on the same screen.

Better:

```dart
Hero(tag: 'product-${product.id}', child: ...)
```

---

## Mistake 6: Large Lottie files

Problem:

```txt
Large Lottie files can slow down loading.
Too many complex animations can reduce performance.
```

Better:

```txt
Use optimized animation files.
Use Lottie only where animation adds value.
Avoid playing many animations at once in long lists.
```

---

## Mistake 7: Rive input name mismatch

If the Rive state machine input is named `Jump` but your code searches for `jump`, it will not work.

```dart
controller.findInput<bool>('jump')
```

Input names must match exactly.

---

# 22. Best Practices

```txt
Start with implicit animations for simple UI changes.
Use TweenAnimationBuilder for custom value animation without controller.
Use AnimationController only when you need full control.
Always dispose AnimationController.
Use CurvedAnimation for natural motion.
Use Hero for shared visual transitions between screens.
Use unique stable Hero tags.
Use Lottie for ready-made JSON animations like loading/success.
Use Rive for interactive animations and state-machine behavior.
Avoid overusing animations.
Keep animation duration short and purposeful.
```

---

# 23. Recommended Durations

| Animation Type              | Suggested Duration |
| --------------------------- | -----------------: |
| Button tap feedback         |         100–200 ms |
| Container size/color change |         250–500 ms |
| Fade in/out                 |         200–400 ms |
| Page transition / Hero      |         300–600 ms |
| Success Lottie              |        1–2 seconds |
| Loading Lottie              |     Loop carefully |
| Complex character animation |   Depends on asset |

---

# 24. Practice Tasks

## Task 1: AnimatedContainer Card

Create a card that changes:

```txt
width
height
color
borderRadius
```

when tapped.

---

## Task 2: AnimatedOpacity Login Error

Create an error message that fades in when login fails.

Use:

```txt
AnimatedOpacity
IgnorePointer
```

---

## Task 3: AnimatedPositioned Ball

Create a ball inside a `Stack`.

On tap:

```txt
Move from top-left to bottom-right
```

---

## Task 4: TweenAnimationBuilder Progress

Create a progress indicator that animates from:

```txt
0% to 80%
```

Display percentage text.

---

## Task 5: Hero Product Image

Create two screens:

```txt
Product list screen
Product details screen
```

Use `Hero` for product image transition.

---

## Task 6: Explicit Animation

Create a button that controls:

```txt
forward
reverse
reset
repeat
```

using `AnimationController`.

---

## Task 7: Lottie Success Animation

Add a success Lottie JSON file and play it after form submission.

---

## Task 8: Rive Button Animation

Add a Rive file and trigger an animation when button is clicked.

---

# 25. Quick Revision

```txt
AnimatedContainer
Automatically animates Container property changes.

AnimatedOpacity
Automatically fades widget in/out.

AnimatedPositioned
Automatically moves widget inside Stack.

TweenAnimationBuilder
Animates a custom tween value without manual controller.

Hero
Creates shared element transition between routes.

AnimationController
Controls animation progress manually.

Tween
Defines begin and end values.

CurvedAnimation
Applies natural movement curve.

Lottie
Displays JSON-based vector animations.

Rive
Displays and controls interactive .riv animations.
```

---

# 26. Final Summary

Use this decision guide:

```txt
Simple property animation?
Use implicit animations.

Need animate a number/value?
Use TweenAnimationBuilder.

Need shared transition between pages?
Use Hero.

Need full play/reverse/repeat control?
Use AnimationController.

Need convert 0–1 into custom values?
Use Tween.

Need natural movement?
Use CurvedAnimation.

Need ready-made success/loading animation?
Use Lottie.

Need interactive/state-machine animation?
Use Rive.
```

Most professional Flutter apps use animations like this:

```txt
Implicit animations → normal UI polish
Hero animations     → navigation polish
AnimationController → complex custom interactions
Lottie              → loading/success/empty states
Rive                → interactive illustrations and animated characters
```

Animations should improve user experience, not distract the user. Keep them smooth, meaningful, and consistent.

---

# Quick Check & Interview Questions

<details>
<summary>1. When should you pick AnimatedContainer vs AnimationController?</summary>

Pick **implicit animations** (`AnimatedContainer`, `AnimatedOpacity`, `TweenAnimationBuilder`) when you simply animate from old value A to new value B. Use explicit `AnimationController` only for looping, reversing, scrubbing gestures, or choreographed multi-widget timelines.

</details>

<details>
<summary>2. Why do screens with AnimationController pass SingleTickerProviderStateMixin?</summary>

`TickerProvider` syncs animation ticks directly to the display's VSync signal (60Hz/120Hz) and automatically mutes ticks when the subtree is inactive/off-screen.

</details>

[1]: https://docs.flutter.dev/learn/pathway/tutorial/implicit-animations "Simple animations"
[2]: https://api.flutter.dev/flutter/widgets/Positioned-class.html "Positioned class - widgets library - Dart API"
[3]: https://api.flutter.dev/flutter/widgets/TweenAnimationBuilder-class.html "TweenAnimationBuilder class - widgets library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/TweenAnimationBuilder/child.html "child property - TweenAnimationBuilder class"
[5]: https://api.flutter.dev/flutter/widgets/Hero-class.html "Hero class - widgets library - Dart API"
[6]: https://api.flutter.dev/flutter/widgets/Hero/tag.html "tag property - Hero class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/animation/AnimationController-class.html "AnimationController class - animation library - Dart API"
[8]: https://api.flutter.dev/flutter/animation/Tween-class.html "Tween class - animation library - Dart API"
[9]: https://api.flutter.dev/flutter/animation/CurvedAnimation-class.html "CurvedAnimation class - animation library - Dart API"
[10]: https://pub.dev/packages/lottie "lottie | Flutter package"
[11]: https://pub.dev/packages/rive "rive | Flutter package"

---

⬅️ [Previous: Module 21](../21-Responsive&AdaptiveUI/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 23](../23-CustomPainting/Readme.md) ➡️
