# Custom Painting, Canvas, Paths, ClipPath, and Shaders in Flutter

## Topics Covered

```txt
CustomPainter
CustomPaint
Canvas
Paint
Path
ClipPath
CustomClipper
Shaders
Fragment shaders awareness
```

---

# 1. Introduction

Flutter already gives many ready-made widgets:

```txt
Container
Card
CircleAvatar
ClipRRect
Image
Icon
Divider
Stack
```

But sometimes default widgets are not enough.

Examples:

```txt
Wave background
Curved header
Custom progress indicator
Graph/chart
Signature pad
Ticket shape
Custom bottom navigation shape
Blob background
Decorative lines and shapes
Gradient effects
```

For these cases, Flutter provides lower-level drawing tools:

```txt
CustomPaint
CustomPainter
Canvas
Paint
Path
ClipPath
Shaders
```

`CustomPaint` gives a canvas to draw during the paint phase, and `CustomPainter` is the class that performs the drawing logic. The `CustomPaint` widget first asks its painter to paint, then paints its child, and then optionally asks a foreground painter to paint above the child. ([Flutter API Docs][1])

---

# 2. Big Picture

```txt
CustomPaint
   ↓
CustomPainter
   ↓
paint(Canvas canvas, Size size)
   ↓
Canvas drawing commands
   ↓
Paint defines style
   ↓
Path defines custom shapes
```

Simple meaning:

```txt
CustomPaint = drawing area
CustomPainter = drawing logic
Canvas = surface where we draw
Paint = brush style
Path = custom shape route
```

---

# 3. `CustomPaint`

## What is `CustomPaint`?

`CustomPaint` is a widget that provides a canvas where you can draw custom graphics.

Simple meaning:

```txt
CustomPaint = widget used to show custom drawing
```

Basic syntax:

```dart
CustomPaint(
  size: const Size(300, 200),
  painter: MyPainter(),
)
```

---

## Important Properties

| Property            | Meaning                          |
| ------------------- | -------------------------------- |
| `painter`           | Paints behind the child          |
| `foregroundPainter` | Paints above the child           |
| `child`             | Normal widget inside CustomPaint |
| `size`              | Size when there is no child      |

Example:

```dart
CustomPaint(
  size: const Size(300, 200),
  painter: MyPainter(),
)
```

If `CustomPaint` has no child, it uses the given `size`.

---

# 4. `CustomPainter`

## What is `CustomPainter`?

`CustomPainter` contains the actual drawing code.

Simple meaning:

```txt
CustomPainter = class where we write drawing instructions
```

A custom painter usually overrides two methods:

```dart
@override
void paint(Canvas canvas, Size size) {}

@override
bool shouldRepaint(covariant CustomPainter oldDelegate) {
  return false;
}
```

Flutter calls the `paint(Canvas canvas, Size size)` method whenever the object needs to paint. The canvas coordinate system starts at the top-left corner of the box, and the `size` argument gives the painting area. ([Flutter API Docs][2])

---

## Basic CustomPainter Example

```dart
class SimpleCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    final Offset center = Offset(size.width / 2, size.height / 2);
    const double radius = 60;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant SimpleCirclePainter oldDelegate) {
    return false;
  }
}
```

Use it:

```dart
CustomPaint(
  size: const Size(250, 250),
  painter: SimpleCirclePainter(),
)
```

---

# 5. `Canvas`

## What is Canvas?

`Canvas` is the drawing surface.

Simple meaning:

```txt
Canvas = drawing board
```

You draw on it using methods like:

```dart
canvas.drawLine(...)
canvas.drawCircle(...)
canvas.drawRect(...)
canvas.drawRRect(...)
canvas.drawOval(...)
canvas.drawPath(...)
canvas.drawArc(...)
canvas.drawPaint(...)
```

Flutter’s `Canvas` class supports drawing commands and also supports clipping and transformation operations like `clipRect`, `clipRRect`, `clipPath`, `save`, `saveLayer`, and `restore`. ([Flutter API Docs][3])

---

## Canvas Coordinate System

```txt
Top-left corner = (0, 0)

x increases → right side
y increases → down side
```

Example:

```txt
(0,0) ------------------ x
  |
  |
  |
  y
```

So:

```dart
Offset(0, 0)
```

means top-left.

```dart
Offset(size.width / 2, size.height / 2)
```

means center.

---

# 6. `Paint`

## What is Paint?

`Paint` defines how something is drawn.

Simple meaning:

```txt
Paint = brush settings
```

It controls:

```txt
Color
Stroke width
Fill or stroke
Shader/gradient
Line cap
Blend mode
Anti-aliasing
```

Example:

```dart
final Paint paint = Paint()
  ..color = Colors.red
  ..strokeWidth = 4
  ..style = PaintingStyle.stroke;
```

---

## Fill vs Stroke

### Fill

```dart
final Paint paint = Paint()
  ..color = Colors.blue
  ..style = PaintingStyle.fill;
```

Meaning:

```txt
Fill the inside of the shape.
```

### Stroke

```dart
final Paint paint = Paint()
  ..color = Colors.blue
  ..style = PaintingStyle.stroke
  ..strokeWidth = 5;
```

Meaning:

```txt
Draw only the outline of the shape.
```

---

# 7. Drawing Basic Shapes

## Draw Line

```dart
class LinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 4;

    canvas.drawLine(
      const Offset(20, 20),
      Offset(size.width - 20, size.height - 20),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant LinePainter oldDelegate) {
    return false;
  }
}
```

---

## Draw Circle

```dart
class CirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      70,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CirclePainter oldDelegate) {
    return false;
  }
}
```

---

## Draw Rectangle

```dart
class RectanglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(30, 40, size.width - 60, 120),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant RectanglePainter oldDelegate) {
    return false;
  }
}
```

---

## Draw Rounded Rectangle

```dart
class RoundedRectanglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.deepPurple
      ..style = PaintingStyle.fill;

    final RRect roundedRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(30, 40, size.width - 60, 120),
      const Radius.circular(24),
    );

    canvas.drawRRect(roundedRect, paint);
  }

  @override
  bool shouldRepaint(covariant RoundedRectanglePainter oldDelegate) {
    return false;
  }
}
```

---

# 8. `Path`

## What is Path?

`Path` is used to create custom shapes.

Simple meaning:

```txt
Path = route/outline of a custom shape
```

A path can contain:

```txt
Straight lines
Curves
Arcs
Complex custom shapes
```

Common path methods:

| Method                   | Meaning                                  |
| ------------------------ | ---------------------------------------- |
| `moveTo(x, y)`           | Move starting point                      |
| `lineTo(x, y)`           | Draw straight line                       |
| `quadraticBezierTo(...)` | Draw smooth curve with one control point |
| `cubicTo(...)`           | Draw curve with two control points       |
| `arcTo(...)`             | Draw arc                                 |
| `close()`                | Close the shape                          |

---

# 9. Basic Path Example: Triangle

```dart
class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    final Path path = Path();

    path.moveTo(size.width / 2, 20);
    path.lineTo(20, size.height - 20);
    path.lineTo(size.width - 20, size.height - 20);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant TrianglePainter oldDelegate) {
    return false;
  }
}
```

Explanation:

```txt
moveTo() → starting point
lineTo() → draw line to next point
close()  → connect last point to first point
```

---

# 10. Curved Path Example: Wave Header

```dart
class WaveHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.deepPurple
      ..style = PaintingStyle.fill;

    final Path path = Path();

    path.lineTo(0, size.height * 0.75);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height * 0.75,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.5,
      size.width,
      size.height * 0.75,
    );

    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WaveHeaderPainter oldDelegate) {
    return false;
  }
}
```

Use it:

```dart
SizedBox(
  height: 250,
  width: double.infinity,
  child: CustomPaint(
    painter: WaveHeaderPainter(),
  ),
)
```

---

## Understanding `quadraticBezierTo`

```dart
path.quadraticBezierTo(
  controlPointX,
  controlPointY,
  endPointX,
  endPointY,
);
```

Simple meaning:

```txt
control point decides curve shape
end point decides where curve ends
```

---

# 11. Gradient Painting

You can use a gradient as a shader inside `Paint`.

```dart
class GradientCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final Paint paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.purple,
          Colors.blue,
        ],
      ).createShader(rect);

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      90,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant GradientCirclePainter oldDelegate) {
    return false;
  }
}
```

Here:

```txt
Paint.shader = gradient brush
```

---

# 12. `shouldRepaint`

## What is `shouldRepaint`?

`shouldRepaint` tells Flutter whether the painter should paint again when a new painter object is provided.

Simple meaning:

```txt
shouldRepaint = should Flutter redraw this custom painting?
```

Example:

```dart
@override
bool shouldRepaint(covariant MyPainter oldDelegate) {
  return false;
}
```

Use `false` when painting does not depend on changing values.

---

## Example with Changing Color

```dart
class ColorCirclePainter extends CustomPainter {
  ColorCirclePainter({
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      80,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ColorCirclePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
```

Meaning:

```txt
If color changes, repaint.
If color is same, no need to repaint.
```

---

# 13. CustomPaint with Child

You can draw behind a normal widget.

```dart
CustomPaint(
  painter: CardBackgroundPainter(),
  child: const SizedBox(
    width: 300,
    height: 180,
    child: Center(
      child: Text(
        'Premium Card',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
        ),
      ),
    ),
  ),
)
```

Painter:

```dart
class CardBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.deepPurple,
          Colors.indigo,
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    final RRect rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(24),
    );

    canvas.drawRRect(rRect, paint);

    final Paint circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15);

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.2),
      70,
      circlePaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.9),
      90,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CardBackgroundPainter oldDelegate) {
    return false;
  }
}
```

---

# 14. `ClipPath`

## What is `ClipPath`?

`ClipPath` cuts a widget into a custom shape.

Simple meaning:

```txt
ClipPath = crop child using custom path
```

Flutter’s API describes `ClipPath` as a widget that clips its child using a path. The child is prevented from painting outside that path. ([Flutter API Docs][4])

---

## Difference Between CustomPaint and ClipPath

| Concept       | Use                                      |
| ------------- | ---------------------------------------- |
| `CustomPaint` | Draw custom graphics                     |
| `ClipPath`    | Cut/crop an existing widget into a shape |

Example:

```txt
CustomPaint → draw a wave
ClipPath → cut an image into wave shape
```

---

# 15. `CustomClipper`

## What is `CustomClipper`?

`CustomClipper` provides the path used by `ClipPath`.

Simple meaning:

```txt
CustomClipper = shape logic for clipping
```

Flutter’s API describes `CustomClipper` as an interface for providing custom clips, used by widgets such as `ClipRect` and `ClipPath`. Its `getClip` method is called when the clip needs to be updated, and `shouldReclip` checks whether a new clip is different. ([Flutter API Docs][5])

---

# 16. ClipPath Example: Wave Image

```dart
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();

    path.lineTo(0, size.height * 0.75);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height * 0.75,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.5,
      size.width,
      size.height * 0.75,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant WaveClipper oldClipper) {
    return false;
  }
}
```

Use it:

```dart
ClipPath(
  clipper: WaveClipper(),
  child: Image.asset(
    'assets/images/banner.jpg',
    width: double.infinity,
    height: 250,
    fit: BoxFit.cover,
  ),
)
```

---

# 17. ClipPath Example: Custom Header

```dart
class CurvedHeader extends StatelessWidget {
  const CurvedHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: WaveClipper(),
      child: Container(
        height: 260,
        width: double.infinity,
        color: Colors.deepPurple,
        alignment: Alignment.center,
        child: const Text(
          'Welcome',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
```

---

# 18. ClipPath Performance Note

Clipping to a path can be expensive. Flutter’s API recommends using optimized clip widgets for common shapes: `ClipRect` for rectangles, `ClipOval` for circles/ovals, and `ClipRRect` for rounded rectangles. ([Flutter API Docs][4])

Decision guide:

```txt
Rectangle clip       → ClipRect
Rounded rectangle    → ClipRRect
Circle/oval          → ClipOval
Custom wave/blob     → ClipPath
```

### Examples of `ClipRect`, `ClipRRect`, and `ClipOval`

```dart
// 1. ClipRRect (rounded image corners)
ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: Image.network('https://example.com/photo.jpg', width: 120, height: 120, fit: BoxFit.cover),
)

// 2. ClipOval (circular/oval crop)
ClipOval(
  child: Image.network('https://example.com/avatar.jpg', width: 80, height: 80, fit: BoxFit.cover),
)
```

---

# 18.5 Canvas Transforms (`save`, `restore`, `translate`, `rotate`) & `TextPainter`

When drawing rotated or translated elements on `Canvas`, wrap them with `canvas.save()` and `canvas.restore()` so transforms don't affect later shapes. Use `TextPainter` to render text directly on `Canvas`:

```dart
void paintLabelAndRotatedBox(Canvas canvas, Size size) {
  canvas.save();
  canvas.translate(size.width / 2, size.height / 2);
  canvas.rotate(0.4); // Radians
  canvas.drawRect(
    const Rect.fromLTWH(-40, -20, 80, 40),
    Paint()..color = Colors.teal,
  );
  canvas.restore(); // Resets translate/rotate back to (0, 0)

  final textPainter = TextPainter(
    text: const TextSpan(
      text: 'Canvas Text',
      style: TextStyle(color: Colors.black, fontSize: 16),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  textPainter.paint(canvas, const Offset(16, 16));
}
```

---

# 19. CustomPaint vs ClipPath Example

## CustomPaint Draws Shape

```dart
CustomPaint(
  size: const Size(double.infinity, 250),
  painter: WaveHeaderPainter(),
)
```

Meaning:

```txt
Draws a wave shape.
```

## ClipPath Clips Widget

```dart
ClipPath(
  clipper: WaveClipper(),
  child: Image.asset('assets/images/banner.jpg'),
)
```

Meaning:

```txt
Cuts image into wave shape.
```

---

# 20. Combining ClipPath and CustomPaint

```dart
Stack(
  children: [
    ClipPath(
      clipper: WaveClipper(),
      child: Container(
        height: 280,
        color: Colors.deepPurple,
      ),
    ),
    SizedBox(
      height: 280,
      child: CustomPaint(
        painter: DecorativeCirclePainter(),
        child: const Center(
          child: Text(
            'Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
            ),
          ),
        ),
      ),
    ),
  ],
)
```

This creates:

```txt
Custom clipped background
Decorative circles
Centered title
```

---

# 21. Animated CustomPainter

Custom painting can also be animated.

Example: Animated circular progress.

```dart
class CircularProgressPainter extends CustomPainter {
  CircularProgressPainter({
    required this.progress,
  });

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 10;

    final Paint backgroundPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    final Paint progressPaint = Paint()
      ..color = Colors.deepPurple
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      6.28318 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
```

Use with `TweenAnimationBuilder`:

```dart
TweenAnimationBuilder<double>(
  tween: Tween<double>(begin: 0, end: 0.75),
  duration: const Duration(seconds: 2),
  builder: (context, value, child) {
    return CustomPaint(
      size: const Size(180, 180),
      painter: CircularProgressPainter(progress: value),
      child: Center(
        child: Text(
          '${(value * 100).round()}%',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  },
)
```

---

# 22. Real-Time Use Cases of CustomPainter

Use `CustomPainter` for:

```txt
Charts
Graphs
Progress indicators
Custom backgrounds
Wave headers
Dashboard decorations
Signature drawing
Audio waveforms
Map overlays
Custom sliders
Custom clocks
Game UI
Data visualization
```

Avoid `CustomPainter` when normal widgets can solve the problem easily.

Example:

```txt
Need rounded image? Use ClipRRect.
Need simple circle? Use CircleAvatar or Container shape.
Need divider line? Use Divider.
Need simple gradient card? Use Container decoration.
```

---

# 23. Shaders

## What is a Shader?

A shader is a program or object that computes colors for pixels.

Simple meaning:

```txt
Shader = advanced coloring/effect logic
```

In basic Flutter, you already use shader-like behavior when creating gradients:

```dart
Paint()
  ..shader = LinearGradient(
    colors: [Colors.blue, Colors.purple],
  ).createShader(rect);
```

Common shader-like effects:

```txt
Gradients
Image effects
Blur-like visual effects
Noise
Glow
Waves
Liquid effects
Animated backgrounds
```

---

# 24. Fragment Shaders Awareness

## What is a Fragment Shader?

A fragment shader calculates the output color for pixels/fragments.

Simple meaning:

```txt
Fragment shader = GPU-powered pixel color program
```

Flutter’s official fragment shader docs explain that a `FragmentProgram` can create one or more `FragmentShader` instances. A `FragmentShader` represents a fragment program plus its uniforms/configuration parameters. ([Flutter][6])

The API also says a `FragmentShader` is generated from a `FragmentProgram`, and float uniforms can be set using `setFloat`, while sampler uniforms are set using `setImageSampler`. ([Flutter API Docs][7])

---

# 25. Fragment Shader Mental Model

```txt
Dart/Flutter widget
   ↓
Load FragmentProgram from asset
   ↓
Create FragmentShader
   ↓
Set uniforms such as time, width, height, color
   ↓
Use shader in Paint
   ↓
Draw rect/path/circle with Canvas
```

Simple example flow:

```txt
FragmentProgram = compiled shader file
FragmentShader = shader instance with values
Uniforms = values passed from Dart to shader
Paint.shader = uses shader as brush
Canvas.drawRect = paints shader to screen
```

---

# 26. Shader Asset Awareness

Flutter supports shader assets through `.frag` files.

Example folder:

```txt
assets/
└── shaders/
    └── gradient.frag
```

In `pubspec.yaml`:

```yaml
flutter:
  shaders:
    - assets/shaders/gradient.frag
```

Conceptual Dart loading:

```dart
final FragmentProgram program =
    await FragmentProgram.fromAsset('assets/shaders/gradient.frag');

final FragmentShader shader = program.fragmentShader();
```

### Example GLSL `.frag` File & Setting Uniforms in Dart

`assets/shaders/gradient.frag`:

```glsl
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float wave = 0.5 + 0.5 * sin(uTime + uv.x * 6.2831);
  fragColor = vec4(uv.x, wave, uv.y, 1.0);
}
```

Passing `uSize` (indices `0`, `1`) and `uTime` (index `2`) from Dart:

```dart
shader.setFloat(0, size.width);
shader.setFloat(1, size.height);
shader.setFloat(2, elapsedSeconds);

canvas.drawRect(
  Offset.zero & size,
  Paint()..shader = shader,
);
```

`FragmentProgram` creates shader objects used by `Paint.shader`, and the API provides `FragmentProgram.fromAsset` for loading shader programs from assets. ([Flutter API Docs][8])

---

# 27. Simple Shader Painter Awareness Example

This is a simplified awareness-level example.

```dart
import 'dart:ui';

import 'package:flutter/material.dart';

class ShaderPainter extends CustomPainter {
  ShaderPainter({
    required this.shader,
  });

  final FragmentShader shader;

  @override
  void paint(Canvas canvas, Size size) {
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);

    final Paint paint = Paint()
      ..shader = shader;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ShaderPainter oldDelegate) {
    return oldDelegate.shader != shader;
  }
}
```

Important idea:

```txt
Shader is usually painted through Paint.shader.
Canvas draws shape using that shader.
```

---

# 28. When to Use Fragment Shaders

Use fragment shaders when you need advanced GPU-powered effects:

```txt
Animated gradient background
Liquid/wave effect
Noise texture
Glow effect
Distortion effect
Pixel-level image effects
Real-time visual effects
Game-like UI
Music visualizer
```

Avoid shaders for normal UI:

```txt
Simple card
Simple button
Normal image
Basic gradient
Basic clipping
Simple animation
```

For normal gradients, use:

```dart
LinearGradient
RadialGradient
SweepGradient
```

Do not jump directly to fragment shaders.

---

# 29. Shader vs Gradient

| Feature     | Gradient                    | Fragment Shader                          |
| ----------- | --------------------------- | ---------------------------------------- |
| Difficulty  | Easy                        | Advanced                                 |
| Use         | Basic color transition      | Pixel-level effects                      |
| Written in  | Dart                        | GLSL-like shader code                    |
| Performance | Good                        | GPU-powered but must be used carefully   |
| Best for    | Buttons, cards, backgrounds | Visual effects, distortion, animated art |

---

# 30. Complete Example: Custom Painted Wave Header

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const CustomPaintDemoApp());
}

class CustomPaintDemoApp extends StatelessWidget {
  const CustomPaintDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CustomPaintHomeScreen(),
    );
  }
}

class CustomPaintHomeScreen extends StatelessWidget {
  const CustomPaintHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: const [
          SizedBox(
            height: 280,
            width: double.infinity,
            child: CustomPaint(
              painter: DashboardHeaderPainter(),
              child: SafeArea(
                child: Center(
                  child: Text(
                    'Custom Painter',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 30),
          Text(
            'This header is drawn using Canvas and Path.',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class DashboardHeaderPainter extends CustomPainter {
  const DashboardHeaderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final Paint paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.deepPurple,
          Colors.indigo,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final Path path = Path()
      ..lineTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height,
        size.width * 0.5,
        size.height * 0.82,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.65,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);

    final Paint circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15);

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.22),
      80,
      circlePaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.78),
      60,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant DashboardHeaderPainter oldDelegate) {
    return false;
  }
}
```

---

# 31. Complete Example: ClipPath Wave Header

```dart
import 'package:flutter/material.dart';

class ClipPathWaveScreen extends StatelessWidget {
  const ClipPathWaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ClipPath(
        clipper: BottomWaveClipper(),
        child: Container(
          height: 280,
          width: double.infinity,
          color: Colors.deepOrange,
          alignment: Alignment.center,
          child: const SafeArea(
            child: Text(
              'ClipPath Header',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BottomWaveClipper extends CustomClipper<Path> {
  const BottomWaveClipper();

  @override
  Path getClip(Size size) {
    final Path path = Path();

    path.lineTo(0, size.height * 0.75);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height * 0.75,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.5,
      size.width,
      size.height * 0.75,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant BottomWaveClipper oldClipper) {
    return false;
  }
}
```

---

# 32. CustomPainter vs ClipPath vs Shader

| Concept         | Main Use                      |
| --------------- | ----------------------------- |
| `CustomPainter` | Draw custom graphics          |
| `Canvas`        | Drawing surface               |
| `Paint`         | Brush/style for drawing       |
| `Path`          | Custom shape outline          |
| `ClipPath`      | Cut child into custom shape   |
| `CustomClipper` | Provides clipping path        |
| Gradient shader | Easy shader-like color effect |
| Fragment shader | Advanced GPU pixel effect     |

---

# 33. Common Beginner Mistakes

## Mistake 1: Using CustomPainter for simple UI

Bad idea:

```txt
Use CustomPainter for a normal rounded card.
```

Better:

```dart
Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
)
```

Use `CustomPainter` only when normal widgets are not enough.

---

## Mistake 2: Forgetting `size`

Wrong:

```dart
CustomPaint(
  painter: MyPainter(),
)
```

If there is no child and no size, it may not show as expected.

Better:

```dart
CustomPaint(
  size: const Size(300, 200),
  painter: MyPainter(),
)
```

or:

```dart
SizedBox(
  width: 300,
  height: 200,
  child: CustomPaint(
    painter: MyPainter(),
  ),
)
```

---

## Mistake 3: Wrong `shouldRepaint`

Bad:

```dart
@override
bool shouldRepaint(covariant MyPainter oldDelegate) {
  return true;
}
```

This repaints unnecessarily.

Better:

```dart
@override
bool shouldRepaint(covariant MyPainter oldDelegate) {
  return oldDelegate.value != value;
}
```

---

## Mistake 4: Confusing drawing and clipping

Wrong thinking:

```txt
ClipPath draws a shape.
```

Correct:

```txt
ClipPath clips/cuts child.
CustomPainter draws shape.
```

---

## Mistake 5: Using ClipPath for simple rounded corners

Bad:

```dart
ClipPath(
  clipper: CustomRoundedClipper(),
  child: Image.asset(...),
)
```

Better:

```dart
ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: Image.asset(...),
)
```

---

## Mistake 6: Complex shaders for simple gradients

Bad idea:

```txt
Use fragment shader for simple linear gradient.
```

Better:

```dart
LinearGradient(...)
```

Use fragment shaders only when basic gradients and normal painting cannot create the effect.

---

# 34. Performance Best Practices

```txt
Use CustomPainter only when needed.
Avoid repainting unnecessarily.
Implement shouldRepaint correctly.
Use RepaintBoundary around expensive custom paintings when useful.
Avoid heavy calculations inside paint().
Precompute paths if possible.
Use ClipRect/ClipOval/ClipRRect for common clips.
Use ClipPath only for custom shapes.
Avoid very complex paths in large lists.
Use shaders carefully and test on real devices.
```

Example:

```dart
RepaintBoundary(
  child: CustomPaint(
    painter: MyPainter(),
  ),
)
```

Use `RepaintBoundary` when an expensive painting area should be isolated from unrelated parent repaints.

---

# 35. Best Practices

```txt
Use Canvas for drawing.
Use Paint for brush style.
Use Path for custom shapes.
Use CustomPaint to display custom drawings.
Use CustomPainter for drawing logic.
Use ClipPath to cut widgets into custom shapes.
Use CustomClipper to define clipping paths.
Use gradients through Paint.shader for simple shader-like effects.
Learn fragment shaders for advanced GPU effects, but do not overuse them.
Prefer normal widgets when they solve the design cleanly.
```

---

# 36. Practice Tasks

## Task 1: Draw Basic Shapes

Create a `CustomPainter` that draws:

```txt
Line
Circle
Rectangle
Rounded rectangle
```

Use different colors.

---

## Task 2: Draw a Triangle

Create a triangle using:

```txt
Path
moveTo
lineTo
close
canvas.drawPath
```

---

## Task 3: Wave Header

Create a wave header using:

```txt
CustomPainter
Canvas
Path
quadraticBezierTo
LinearGradient
```

---

## Task 4: ClipPath Banner

Create a banner image clipped using:

```txt
ClipPath
CustomClipper<Path>
Wave path
```

---

## Task 5: Circular Progress

Create an animated circular progress indicator using:

```txt
CustomPainter
drawCircle
drawArc
TweenAnimationBuilder
```

---

## Task 6: Ticket Shape

Create a ticket card using `CustomPainter`.

Requirements:

```txt
Rounded rectangle body
Two circular cutouts on left and right
Dashed separator line
```

---

## Task 7: Shader Awareness

Create a simple gradient background using:

```txt
Paint.shader
LinearGradient.createShader()
```

Then read about fragment shaders and understand:

```txt
FragmentProgram
FragmentShader
uniforms
Paint.shader
```

---

# 37. Quick Revision

```txt
CustomPaint
Widget that gives a canvas for custom drawing.

CustomPainter
Class where drawing logic is written.

Canvas
Drawing board.

Paint
Brush style.

Path
Custom shape route.

ClipPath
Clips child into custom shape.

CustomClipper
Provides path for ClipPath.

Shader
Advanced color/effect logic.

Fragment shader
GPU pixel-level effect program.
```

---

# 38. Final Summary

Use this decision guide:

```txt
Need to draw custom shape?
Use CustomPaint + CustomPainter + Canvas.

Need custom outline?
Use Path.

Need to cut a widget into custom shape?
Use ClipPath + CustomClipper.

Need rounded image?
Use ClipRRect, not ClipPath.

Need circle image?
Use ClipOval or CircleAvatar.

Need simple gradient?
Use LinearGradient/RadialGradient.

Need advanced pixel effect?
Learn FragmentShader and FragmentProgram.
```

Most important mental model:

```txt
CustomPaint draws.
ClipPath cuts.
Canvas is the drawing board.
Paint is the brush.
Path is the custom shape.
Shader is the advanced coloring/effect system.
```

[1]: https://api.flutter.dev/flutter/widgets/CustomPaint-class.html "CustomPaint class - widgets library - Dart API"
[2]: https://api.flutter.dev/flutter/rendering/CustomPainter/paint.html "paint method - CustomPainter class - rendering library"
[3]: https://api.flutter.dev/flutter/dart-ui/Canvas-class.html "Canvas class - dart:ui library"
[4]: https://api.flutter.dev/flutter/widgets/ClipPath-class.html "ClipPath class - widgets library - Dart API"
[5]: https://api.flutter.dev/flutter/rendering/CustomClipper-class.html "CustomClipper class - rendering library - Dart API"
[6]: https://docs.flutter.dev/ui/design/graphics/fragment-shaders "Writing and using fragment shaders"
[7]: https://api.flutter.dev/flutter/dart-ui/FragmentShader-class.html "FragmentShader class - dart:ui library"
[8]: https://api.flutter.dev/flutter/dart-ui/FragmentProgram-class.html "FragmentProgram class - dart:ui library"

---

⬅️ [Previous: Module 22](../22-Animations/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 24](../24-Guestures&Interactivity/Readme.md) ➡️
