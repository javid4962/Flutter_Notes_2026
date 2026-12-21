# Flutter Web, Desktop & Multi-Platform Essentials

## Topics Covered

```txt
Flutter Web (CanvasKit vs Skwasm/WasmGC renderers)
Web URL routing, SEO & Semantics, CORS, PWA
Flutter Desktop (Windows, macOS, Linux)
Shortcuts & Actions (keyboard commands)
PlatformMenuBar (native macOS/desktop menus)
Window management, system tray & file drag-and-drop
Home screen widgets & Wear OS awareness
Common mistakes & practice tasks
```

---

# 1. Introduction

Flutter compiles from a single Dart codebase to **Android, iOS, Web, Windows, macOS, and Linux** (plus embedded Linux). However, Web and Desktop users expect keyboard shortcuts, clean browser URLs, native menus, and responsive window resizing.

---

# 2. Flutter Web

## 2.1 Web Renderers (`CanvasKit` vs `Skwasm` / WebAssembly)

| Renderer | Engine | Best For |
| --- | --- | --- |
| **CanvasKit** (default) | Skia compiled to WebAssembly + WebGL | Consistent pixel-perfect rendering across browsers |
| **Skwasm (`--wasm`)** | Multi-threaded WasmGC + Skia/Impeller | Fastest startup and frame performance in modern Chromium/Firefox |

Build with WebAssembly:

```bash
flutter build web --wasm
```

## 2.2 Clean URLs, SEO & Semantics

- Call `usePathUrlStrategy()` before `runApp()` so URLs look like `/products/10` instead of `/#/products/10`.
- For **SEO**: Flutter Web renders onto `<canvas>`, so use standard HTML landing pages (`/` marketing site) for public SEO and host the Flutter web app at `/app`, or enable `SemanticsBinding.instance.ensureSemantics()` + `SelectionArea` so text is selectable and accessible.
- **CORS**: Browser requests to `https://api.example.com` require `Access-Control-Allow-Origin` headers on your backend server.

## 2.3 Progressive Web App (`web/manifest.json`)

Edit `web/manifest.json` and `web/index.html` to set app name, theme color, icons, and offline service worker support so users can "Install" your Flutter Web app to their desktop/home screen.

---

# 3. Flutter Desktop (Windows, macOS, Linux)

## 3.1 Keyboard `Shortcuts` & `Actions`

Desktop and Web power users expect `Ctrl+S` / `Cmd+S`, `Ctrl+K` (command palette), and `Escape`:

```dart
class SaveIntent extends Intent {
  const SaveIntent();
}

class DesktopShortcutsDemo extends StatelessWidget {
  const DesktopShortcutsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyS):
            const SaveIntent(),
        LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyS):
            const SaveIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          SaveIntent: CallbackAction<SaveIntent>(
            onInvoke: (_) {
              debugPrint('Document saved via keyboard shortcut!');
              return null;
            },
          ),
        },
        child: const Focus(
          autofocus: true,
          child: Center(child: Text('Press Ctrl+S or Cmd+S')),
        ),
      ),
    );
  }
}
```

## 3.2 Native Menu Bar (`PlatformMenuBar`)

On macOS, `PlatformMenuBar` renders real native menus in the top macOS system bar:

```dart
PlatformMenuBar(
  menus: [
    PlatformMenu(
      label: 'File',
      menus: [
        PlatformMenuItem(
          label: 'New Note',
          shortcut: const SingleActivator(LogicalKeyboardKey.keyN, meta: true),
          onSelected: () => debugPrint('New Note'),
        ),
      ],
    ),
  ],
  child: const Scaffold(body: Center(child: Text('Desktop App'))),
)
```

## 3.3 Window Sizing, System Tray & Drag-and-Drop

- **`window_manager`**: Set minimum window size (`setMinimumSize(Size(800, 600))`), custom title bars, and full-screen toggles.
- **`tray_manager`**: Add a system tray icon with right-click context menu.
- **`desktop_drop`**: Drag files from Finder/Explorer directly onto a Flutter widget.

---

# 4. Platform Guards (`kIsWeb` vs `defaultTargetPlatform`)

> [!WARNING]
> Importing `dart:io` (`Platform.isAndroid`) **crashes on Flutter Web**! Always check `kIsWeb` from `package:flutter/foundation.dart` or use `Theme.of(context).platform` / `defaultTargetPlatform`.

```dart
import 'package:flutter/foundation.dart';

if (kIsWeb) {
  debugPrint('Running in Browser');
} else if (defaultTargetPlatform == TargetPlatform.windows) {
  debugPrint('Running on Windows Desktop');
}
```

---

# 5. Home Screen Widgets & Wear OS Awareness

- **`home_widget`**: Bridges Flutter data (`UserDefaults` / `SharedPreferences`) to native iOS WidgetKit (SwiftUI) and Android Glance/AppWidgets so users see live balances or order status on their phone home screen.
- **Wear OS / WatchOS**: Flutter UIs can run directly on Wear OS watches using `RotaryScroll` and `AmbientMode` (`wear_plus`).

---

# 5A. Complete Runnable Example: Desktop & Web Ergonomics (`Scrollbar` + `SelectionArea` + Shortcut)

Desktop and Web users expect selectable text, visible scrollbars, pointer hover feedback, and `Ctrl+K` / `Cmd+K` shortcuts:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: DesktopDocsViewer()));

class DesktopDocsViewer extends StatefulWidget {
  const DesktopDocsViewer({super.key});
  @override
  State<DesktopDocsViewer> createState() => _DesktopDocsViewerState();
}

class _DesktopDocsViewerState extends State<DesktopDocsViewer> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _openQuickFind() {
    showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        title: Text('Command Palette'),
        content: Text('Triggered via Ctrl+K or Cmd+K!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _openQuickFind,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _openQuickFind,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(title: const Text('Web & Desktop Ergonomics (Press Ctrl+K)')),
          body: SelectionArea(
            child: Scrollbar(
              controller: _scrollCtrl,
              thumbVisibility: true,
              child: ListView.builder(
                controller: _scrollCtrl,
                itemCount: 30,
                itemBuilder: (_, i) => ListTile(
                  title: Text('Selectable Doc Section #$i'),
                  subtitle: const Text('Drag with mouse to copy text across rows.'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `CallbackShortcuts` | Maps keyboard chords (`Ctrl+K` on Windows/Linux, `Meta+K` on macOS) cleanly without manual `Shortcuts` + `Actions` classes |
| `SelectionArea` | Enables native drag-to-highlight text selection across multiple `Text` widgets on Web/Desktop |
| `thumbVisibility: true` | Keeps the scrollbar visible so desktop mouse users can grab and drag the thumb directly |

---

# 6. Common Mistakes & Best Practices

1. **Using `dart:io`'s `Platform.isIOS` in shared code**: Breaks Flutter Web builds; use `kIsWeb` + `defaultTargetPlatform`.
2. **Ignoring hover & mouse cursors on Web/Desktop**: Wrap clickable custom widgets with `MouseRegion(cursor: SystemMouseCursors.click)` or `InkWell`.
3. **Forgetting `Scrollbar` on Desktop/Web**: Desktop users expect visible scrollbars (`Scrollbar(child: ListView(...))`).

---

# 7. Practice Tasks

1. Add `Shortcuts` + `Actions` (`Ctrl+K` / `Cmd+K`) to open a search dialog.
2. Add `usePathUrlStrategy()` and test deep URL routes in Chrome.
3. Wrap a `ListView` with `Scrollbar` and `SelectionArea` for Desktop/Web usability.

<details>
<summary>View Sample Solution (Task 2 — Web Clean URLs + Safe Platform Check)</summary>

> **Assembly note** — Add flutter_web_plugins from the Flutter SDK and supply the application root MyApp.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() {
  if (kIsWeb) {
    usePathUrlStrategy();
  }
  runApp(const MyApp());
}
```

</details>

---

# 7A. Quick Check & Interview Questions

<details>
<summary>1. Why does importing dart:io break Flutter Web compilation?</summary>

`dart:io` relies on native OS sockets, file handles, and `Platform.isAndroid` bindings that do not exist inside browser JavaScript/Wasm sandboxes. Use `kIsWeb` and `defaultTargetPlatform` from `package:flutter/foundation.dart`, or conditional imports (`import 'stub.dart' if (dart.library.io) 'io.dart'`).

</details>

<details>
<summary>2. What advantage does flutter build web --wasm bring in Flutter 3.24+?</summary>

Compiling Dart directly to **WebAssembly Garbage Collection (WasmGC)** eliminates JavaScript translation overhead, reducing startup latency and improving frame consistency for animation-heavy or canvas-heavy web apps.

</details>

<details>
<summary>3. Why wrap Web/Desktop screens in SelectionArea?</summary>

By default, Flutter `Text` widgets behave like mobile labels and cannot be highlighted with a mouse. `SelectionArea` opts an entire page subtree into desktop-style text selection and `Ctrl+C`/`Cmd+C` copy behavior.

</details>

---

# 8. Quick Revision & Final Summary

```txt
--wasm            → fast WasmGC Web builds
usePathUrlStrategy→ clean browser URLs without '#'
kIsWeb            → safe platform check (never use dart:io Platform on Web)
Shortcuts/Actions → desktop keyboard commands (Ctrl+S / Cmd+S)
PlatformMenuBar   → native macOS system menu bar
```

---

⬅️ [Previous: Module 38](../38-App_Security_and_Hardening/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 40](../40-Flavors_CICD_and_Deployment/Readme.md) ➡️
