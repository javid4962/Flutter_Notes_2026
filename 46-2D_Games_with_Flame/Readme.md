# 2D Game Development in Flutter with Flame

## Topics Covered

```txt
What is Flame & when to use it
FlameGame & GameWidget setup
Component system (PositionComponent, SpriteComponent, CircleComponent)
Game loop & Delta Time (dt)
Player input (TapCallbacks, DragCallbacks)
Collision detection (HasCollisionDetection & Hitboxes)
Flutter HUD overlays (overlayBuilderMap)
Common mistakes & practice tasks
```

---

# 1. Introduction

**Flame** is a modular 2D game engine built on top of Flutter. Because it renders inside a standard `GameWidget`, you can embed mini-games, interactive physics simulations, or full 2D arcade games directly inside any Flutter app and use normal Flutter widgets for menus, scoreboards, and dialogs.

---

# 2. Setup

```bash
flutter pub add flame
```

---

# 3. `FlameGame`, `Component` Lifecycle & Delta Time (`dt`)

Every object in a Flame world (player, enemy, coin, background) is a `Component` added to a `FlameGame`:
- `onLoad()`: Async initialization (load sprites, add initial components).
- `update(double dt)`: Called every frame; `dt` is seconds elapsed since the previous frame. Always multiply speeds by `dt` so movement stays identical on 60Hz and 120Hz screens!

```dart
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class BouncingBallGame extends FlameGame with TapCallbacks {
  late CircleComponent ball;
  double velocityY = 220;

  @override
  Future<void> onLoad() async {
    ball = CircleComponent(
      radius: 28,
      position: Vector2(size.x / 2, 100),
      anchor: Anchor.center,
      paint: Paint()..color = Colors.orange,
    );
    add(ball);
  }

  @override
  void update(double dt) {
    super.update(dt);
    ball.position.y += velocityY * dt;
    if (ball.position.y > size.y - 40 || ball.position.y < 40) {
      velocityY = -velocityY;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    // Bounce ball upward on tap
    velocityY = -280;
  }
}
```

---

# 4. Flutter HUD Overlays (`overlayBuilderMap`)

Use Flutter widgets for pause menus, score counters, and Game Over screens on top of your Flame canvas:

```dart
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<BouncingBallGame>(
        game: BouncingBallGame(),
        overlayBuilderMap: {
          'PauseMenu': (context, game) => Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: FilledButton(
                      onPressed: () {
                        game.resumeEngine();
                        game.overlays.remove('PauseMenu');
                      },
                      child: const Text('Resume Game'),
                    ),
                  ),
                ),
              ),
        },
      ),
    );
  }
}
```

---

# 5. Sprites & Collision Detection

- **`SpriteComponent`**: Loads images from `assets/images/` via `await loadSprite('player.png')`.
- **Collisions**: Mix `HasCollisionDetection` into `FlameGame` and `CollisionCallbacks` + `CircleHitbox()` / `RectangleHitbox()` into components to handle `onCollisionStart` when a player collects a coin or hits an obstacle.

---

# 6. Common Beginner Mistakes

1. **Ignoring `dt` in `update(double dt)`**: Writing `ball.y += 5` makes the game run twice as fast on 120Hz phones as on 60Hz phones.
2. **Loading assets repeatedly in `update()`**: Load sprites once in `onLoad()`.
3. **Forgetting to remove off-screen bullets/obstacles**: Call `removeFromParent()` so memory stays bounded.

---

# 7. Practice Tasks

1. Embed `BouncingBallGame` inside a `Scaffold` and add a top-right Pause button using `game.pauseEngine()` + `game.overlays.add('PauseMenu')`.
2. Add a score counter using `ValueNotifier<int>` updated whenever the user taps to bounce the ball.

---

# 8. Quick Revision & Final Summary

```txt
FlameGame         → main game world & update(dt) loop
dt (delta time)   → keeps movement frame-rate independent (60Hz vs 120Hz)
TapCallbacks      → handle taps directly inside Flame components
overlayBuilderMap → render normal Flutter UI menus/HUD over the game
```
