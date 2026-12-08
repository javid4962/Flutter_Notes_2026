# Device Hardware, Lifecycle, Platform Channels & FFI

## Topics Covered

```txt
Runtime permissions (permission_handler)
Location & Maps (geolocator, google_maps_flutter)
Camera, Video & Audio playback
Biometrics (local_auth) & Local Notifications
Bluetooth (BLE) & NFC awareness
AppLifecycleListener (resumed, inactive, paused, detached)
Background work (workmanager)
Platform Channels (MethodChannel, EventChannel)
Type-safe native bridges with Pigeon
dart:ffi / ffigen / jnigen (C, Rust, Kotlin, Swift)
Common mistakes & practice tasks
```

---

# 1. Introduction

When an app needs device hardware (camera, GPS, biometrics, Bluetooth) or native OS SDKs that have no Dart package yet, Flutter communicates with native Android (Kotlin/Java) and iOS (Swift/Objective-C) through plugins, Platform Channels, Pigeon, or FFI.

---

# 2. Runtime Permissions (`permission_handler`)

```bash
flutter pub add permission_handler
```

Always declare permissions in `android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`, then request at runtime right before the user needs the feature:

```dart
import 'package:permission_handler/permission_handler.dart';

Future<bool> requestCameraPermission() async {
  final status = await Permission.camera.request();
  if (status.isGranted) return true;
  if (status.isPermanentlyDenied) {
    await openAppSettings(); // Guides user to OS settings
  }
  return false;
}
```

---

# 3. Location (`geolocator`) & Maps (`google_maps_flutter`)

```dart
import 'package:geolocator/geolocator.dart';

Future<Position> getCurrentLocation() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) throw Exception('Location services are disabled.');

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permissions permanently denied.');
  }

  return await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );
}
```

---

# 4. Biometrics (`local_auth`) & Local Notifications

## 4.1 Fingerprint / Face ID (`local_auth`)

```dart
import 'package:local_auth/local_auth.dart';

Future<bool> authenticateWithBiometrics() async {
  final auth = LocalAuthentication();
  final canCheck = await auth.canCheckBiometrics || await auth.isDeviceSupported();
  if (!canCheck) return false;

  return await auth.authenticate(
    localizedReason: 'Verify your identity to confirm payment',
    options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
  );
}
```

## 4.2 Local Notifications (`flutter_local_notifications`)

Used to display scheduled reminders or foreground FCM alerts on Android (`NotificationChannel`) and iOS (`DarwinNotificationDetails`).

---

# 5. Camera, Video, Audio, BLE & NFC

- **`camera`**: Live camera preview (`CameraController`), taking photos, recording video, and streaming frames (`startImageStream`) for barcode/ML scanning.
- **`video_player` / `chewie`**: Hardware-accelerated MP4/HLS playback.
- **`just_audio`**: Gapless audio & background playlist streaming.
- **`flutter_blue_plus`**: Scanning and reading GATT characteristics from Bluetooth Low Energy devices.
- **`nfc_manager`**: Reading/writing NDEF NFC tags.

---

# 6. App Lifecycle (`AppLifecycleListener`) & Background Work

Use `AppLifecycleListener` (Flutter 3.13+) to pause timers/videos when backgrounded or lock sensitive screens:

```dart
class LifecycleWatcher extends StatefulWidget {
  const LifecycleWatcher({super.key});

  @override
  State<LifecycleWatcher> createState() => _LifecycleWatcherState();
}

class _LifecycleWatcherState extends State<LifecycleWatcher> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: () => debugPrint('App resumed to foreground'),
      onInactive: () => debugPrint('App inactive (e.g. incoming call / app switcher)'),
      onPause: () => debugPrint('App moved to background'),
      onDetach: () => debugPrint('App engine detaching'),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
```

For periodic OS-scheduled background sync even when the app is closed, use **`workmanager`** (Android WorkManager / iOS BGTaskScheduler).

---

# 7. Platform Channels (`MethodChannel` & `EventChannel`)

Platform Channels send asynchronous messages between Dart and native Kotlin/Swift code.

```txt
Flutter (Dart)  <--- MethodChannel (request/response) --->  Android (Kotlin) / iOS (Swift)
Flutter (Dart)  <--- EventChannel (continuous stream)  ---  Native Sensors / Battery
```

## 7.1 Dart Side (`MethodChannel`)

```dart
import 'package:flutter/services.dart';

class BatteryService {
  static const _channel = MethodChannel('com.example.app/battery');

  Future<int?> getBatteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('getBatteryLevel');
    } on PlatformException catch (e) {
      debugPrint('Native call failed: ${e.message}');
      return null;
    }
  }
}
```

## 7.2 Android Native Side (`MainActivity.kt`)

```kotlin
import android.content.Context
import android.os.BatteryManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val channelName = "com.example.app/battery"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
      .setMethodCallHandler { call, result ->
        if (call.method == "getBatteryLevel") {
          val bm = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
          val level = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
          result.success(level)
        } else {
          result.notImplemented()
        }
      }
  }
}
```

## 7.3 Streaming Native Events (`EventChannel`)

```dart
const EventChannel _chargingChannel = EventChannel('com.example.app/charging');

Stream<String> watchChargingStatus() =>
    _chargingChannel.receiveBroadcastStream().map((event) => event.toString());
```

---

# 8. Type-Safe Native Bridges with `pigeon`

Handwriting string method names (`'getBatteryLevel'`) and untyped maps is error-prone. **`pigeon`** reads a Dart interface file and generates **compile-time type-safe** Dart, Kotlin, and Swift classes automatically:

```dart
// pigeons/device_api.dart
import 'package:pigeon/pigeon.dart';

@HostApi()
abstract class DeviceHostApi {
  int getBatteryLevel();
}
```

---

# 9. `dart:ffi`, `ffigen`, and `jnigen` (Direct C/Rust/Native Interop)

- **`dart:ffi`**: Lets Dart call C/C++/Rust compiled shared libraries (`.so`, `.dylib`, `.dll`) **synchronously** with zero serialization overhead (used for SQLite, audio DSP, OpenCV, Rust crypto).
- **`ffigen`**: Generates Dart FFI bindings automatically from C/Objective-C header files.
- **`jnigen`**: Generates Dart FFI bindings directly to Android Java/Kotlin APIs.

---

# 10. Common Mistakes & Best Practices

1. **Requesting permissions on app launch before explaining why**: Ask contextually when the user taps the camera/location button.
2. **Mismatched channel names**: The string `'com.example.app/battery'` must match character-for-character between Dart, Kotlin, and Swift (or use `pigeon`).
3. **Forgetting to dispose `AppLifecycleListener` or `CameraController`**: Always release hardware in `dispose()`.

---

# 11. Practice Tasks

1. Implement a runtime camera permission check that opens OS settings if permanently denied.
2. Build an `AppLifecycleListener` that pauses a stopwatch timer when the app enters `onPause`.
3. Create a `MethodChannel` returning device battery level or OS version from `MainActivity.kt` / `AppDelegate.swift`.

---

# 12. Quick Revision & Final Summary

```txt
permission_handler   → runtime OS permissions
geolocator           → GPS coordinates & location streams
local_auth           → Face ID / Fingerprint authentication
AppLifecycleListener → react to foreground/background transitions
MethodChannel        → one-off request/response to Kotlin/Swift
EventChannel         → continuous native event stream
Pigeon               → auto-generated type-safe platform channels
dart:ffi             → high-speed direct C/C++/Rust interop
```
