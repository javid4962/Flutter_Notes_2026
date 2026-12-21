# Flutter Notes playground

From this folder, run the following commands using the Flutter SDK. The verified environment is recorded in the [audit](../docs/audit/VERSION_VERIFICATION.md).

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

If no target appears, start an emulator or enable a supported desktop or browser target. Choose a listed device with `flutter run -d DEVICE_ID`.

| Tab | Try this | Source |
|---|---|---|
| Layout | Change the window width and toggle the theme. | [Widgets](lib/demos/core_widgets_demo.dart) |
| Forms | Submit an invalid email, correct it and submit again. | [Validation](lib/demos/forms_validation_demo.dart) |
| Animations | Identify what changes on each frame. | [Painting](lib/demos/animations_paint_demo.dart) |
| State | Add two items and clear the cart. | [ChangeNotifier](lib/demos/state_cart_demo.dart) |
| AI Chat | Stop a reply and inspect the approval control. | [Offline simulation](lib/demos/ai_chat_demo.dart) |

The chat simulates streaming locally. No paid account or API key is required. Read the [widget tests](test/widget_test.dart) to see which interactions are checked. The [cart workshop](../projects/shopping_cart/README.md) has separate dependencies.
