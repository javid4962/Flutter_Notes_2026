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

# 5A. Flame Engine Lifecycle & Complete HUD Score Example

```mermaid
flowchart LR
    Load["onLoad() (Load Sprites & Hitboxes Once)"] --> Loop["Game Loop"]
    Loop --> Update["update(dt) (Move Physics by velocity * dt)"]
    Update --> Render["render(canvas) (Draw Components)"]
    Render --> Loop
    Loop -.->|"Pause / Game Over"| Overlay["Flutter overlayBuilderMap HUD"]
```

### Code Explanation (`BouncingBallGame` + `GameScreen`)

| Line / Symbol | What It Does |
| --- | --- |
| `onLoad()` | Runs asynchronously once before the game starts—ideal for `loadSprite()` and `add(...)` |
| `velocityY * dt` | Scales motion by elapsed frame seconds (`dt`) so 60Hz and 120Hz phones move identically |
| `overlayBuilderMap` | Mounts standard Material/Cupertino Flutter widgets (`PauseMenu`, `ScoreHUD`) cleanly over the Flame canvas |

---

# 6. Common Beginner Mistakes

1. **Ignoring `dt` in `update(double dt)`**: Writing `ball.y += 5` makes the game run twice as fast on 120Hz phones as on 60Hz phones.
2. **Loading assets repeatedly in `update()`**: Load sprites once in `onLoad()`.
3. **Forgetting to remove off-screen bullets/obstacles**: Call `removeFromParent()` so memory stays bounded.

---

# 7. Practice Tasks

1. Embed `BouncingBallGame` inside a `Scaffold` and add a top-right Pause button using `game.pauseEngine()` + `game.overlays.add('PauseMenu')`.
2. Add a score counter using `ValueNotifier<int>` updated whenever the user taps to bounce the ball.

<details>
<summary>View Sample Solution (Tasks 1 & 2 — Score Notifier + Pause Overlay HUD)</summary>

```dart
// Inside BouncingBallGame:
final ValueNotifier<int> score = ValueNotifier<int>(0);

@override
void onTapDown(TapDownEvent event) {
  velocityY = -280;
  score.value++;
}

// Inside GameScreen Stack:
Stack(
  children: [
    GameWidget(game: game, overlayBuilderMap: { /* PauseMenu */ }),
    Positioned(
      top: 40,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder<int>(
            valueListenable: game.score,
            builder: (_, val, __) => Chip(label: Text('Score: $val')),
          ),
          IconButton.filled(
            onPressed: () {
              game.pauseEngine();
              game.overlays.add('PauseMenu');
            },
            icon: const Icon(Icons.pause),
          ),
        ],
      ),
    ),
  ],
)
```

</details>

---

# 7A. Quick Check & Interview Questions

<details>
<summary>1. Why must velocity always be multiplied by dt inside update(double dt)?</summary>

Different devices refresh at 60Hz (`dt ≈ 0.0167s`), 90Hz, or 120Hz (`dt ≈ 0.0083s`). Multiplying speed in pixels-per-second by `dt` guarantees identical real-world movement speed regardless of screen refresh rate.

</details>

<details>
<summary>2. Why use Flutter overlays instead of drawing Pause/Shop menus manually on Flame Canvas?</summary>

Flutter already provides responsive layout, accessibility, Material 3 buttons, text inputs, and themes. Rendering menus via `overlayBuilderMap` lets you keep pure 2D game rendering in Flame and rich UI menus in Flutter.

</details>

<details>
<summary>3. Why call removeFromParent() on bullets or coins after they leave the screen?</summary>

Every live `Component` stays in Flame's component tree and executes `update(dt)` and collision checks each frame, leaking memory and dropping FPS over long play sessions unless removed.

</details>

---

# 8. Quick Revision & Final Summary

```txt
FlameGame         → main game world & update(dt) loop
dt (delta time)   → keeps movement frame-rate independent (60Hz vs 120Hz)
TapCallbacks      → handle taps directly inside Flame components
overlayBuilderMap → render normal Flutter UI menus/HUD over the game
```

---

⬅️ [Previous: Module 45](../45-AI_Production_Guardrails_and_Capstone/Readme.md) | 🏠 [Curriculum Index](../README.md)
