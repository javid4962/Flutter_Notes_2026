# Flutter Notes 2026 — AI-Powered Mobile Application Development Using Flutter

A structured, beginner-to-production Flutter learning guide covering core Flutter widgets, state management, backend integration, testing, CI/CD, and **AI-powered Mobile Application Development using Flutter** — with detailed explanations and runnable code examples for every concept, topic, and subtopic.

> **Teaching this as a course?** Start with the [AI-Powered Flutter Course Syllabus & Teaching Guide](AI_POWERED_FLUTTER_SYLLABUS.md).
>
> **Complete Pure Dart Track (`01`–`12`):** Master fundamentals through SOLID & Patterns in the dedicated **[Complete Dart Programming Curriculum](dart_programming/README.md)** (with runnable `dart test` playground).
>
> **Quick Reference:** Bookmark the 1-page **[Flutter & AI Cheatsheet](CHEATSHEET.md)** for Dart 3, Layout Rules, State Management, Security, AI Patterns, and CLI commands.

---

## How to Use These Notes

1. **Follow the modules in order** (`00` → `46`) if you are learning Flutter from scratch, or jump straight to **Part 9 (`41`–`45`)** if you already know Flutter and are focusing on AI mobile app development.
2. **Every module includes**:
   - Clear definitions and real-world mental models
   - Detailed breakdown of **every topic and subtopic** (constructors, properties, callbacks, enums, and edge cases)
   - Practical, copy-paste-ready Dart/Flutter examples
   - Common beginner mistakes and how to fix them
   - Best practices, practice tasks, and quick revision summaries
3. **Try code snippets locally** inside [`demo_app/lib/main.dart`](demo_app/lib/main.dart) by running `flutter run` inside the `demo_app/` folder.

---

## Curriculum Index

### Part 1: Foundations & Core Architecture
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 00 | [Course Introduction: AI, Mobile & Flutter Architecture](00-Course_Introduction_AI_Mobile_and_Flutter/Readme.md) | 10-Stage Course Roadmap, What is AI & Mobile App Dev, 5 Development Approaches, Cross-Platform Frameworks & Student Portal Code Comparison (Flutter vs React Native vs .NET MAUI), Flutter Architecture Visualizations, Programming & Dart Fundamentals |
| 01 | [Flutter SDK Setup](01-Flutter_SDK_Setup/Readme.md) | Flutter SDK (Windows/macOS/Linux), `flutter doctor`, Emulators & Physical Devices, IDE setup, FVM, CLI commands, First Run |
| 02 | [Project Anatomy](02-Project_Anatomy/Readme.md) | Folder structure, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `main()`, `runApp()`, `lib/` organization, Assets & Fonts |
| 03 | [App Entry & MaterialApp](03-App_entry&MaterialApp/Readme.md) | `MaterialApp`, `Scaffold`, `AppBar`, `body`, `title`, `debugShowCheckedModeBanner`, `routes`, `initialRoute`, `onUnknownRoute` |
| 04 | [Widget Tree Concept](04-Widget_Tree_Concept/Readme.md) | Everything is a Widget, Composition over Inheritance, Widget Tree vs Element Tree vs Render Tree, Rebuild lifecycle |
| 05 | [StatelessWidget](05-StatelessWidget/Readme.md) | `build()`, Immutability, `StatelessWidget` vs `StatefulWidget`, `BuildContext`, `const` widgets, Passing data via constructor |
| 06 | [StatefulWidgets](06-StatefulWidgets/Readme.md) | `StatefulWidget`, `State`, `createState()`, `initState()`, `didChangeDependencies()`, `build()`, `setState()`, `didUpdateWidget()`, `deactivate()`, `dispose()`, `mounted` |
| 07 | [Hot Reload & Hot Restart](07-HotReload&HotRestart/Readme.md) | Hot Reload, Hot Restart, Full Restart, State persistence vs reset, Flutter Inspector & DevTools debugging workflow |
| 08 | [Keys](08-Keys/Readme.md) | `LocalKey`, `ValueKey`, `ObjectKey`, `UniqueKey`, `GlobalKey`, `PageStorageKey`, Keys in dynamic & reorderable lists |

### Part 2: Widgets, Layout & Scrolling
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 09 | [Basic Widgets](09-BasicWidgets/Readme.md) | `Text`, `RichText` & `Text.rich`, `Image`, `Icon`, `Container`, `SizedBox`, `Card`, `CircleAvatar`, `Divider`, `ListTile` |
| 10 | [Layout Widgets](10-LayoutWidgets/Readme.md) | `Row`, `Column`, `MainAxisAlignment`, `CrossAxisAlignment`, `Expanded`, `Flexible`, `Spacer`, `Stack`, `Positioned`, `Wrap`, `Flow`, `Padding`, `Center`, `Align` |
| 11 | [Constraints](11-Contraints/Readme.md) | "Constraints go down, sizes go up", `BoxConstraints`, `ConstrainedBox`, `UnconstrainedBox`, `LimitedBox`, `AspectRatio`, `IntrinsicHeight` / `IntrinsicWidth`, `FractionallySizedBox` |
| 12 | [Lists & Grids](12-Lists&Grids/Readme.md) | `ListView`, `ListView.builder`, `ListView.separated`, `ListView.custom`, `ListTile`, `GridView.count/extent/builder`, `ScrollPhysics`, `shrinkWrap`, `itemExtent`, `ScrollController` |
| 13 | [Scrolling & Slivers](13-Scrolling&Slivers/Readme.md) | `SingleChildScrollView`, `CustomScrollView`, `SliverAppBar` (`pinned`, `floating`, `snap`, `stretch`), `SliverList`, `SliverFixedExtentList`, `SliverGrid`, `SliverToBoxAdapter`, `SliverPadding`, `SliverPersistentHeader` |

### Part 3: Navigation, Feedback, Forms & Design Systems
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 14 | [AppBars & Navigation](14-AppBars&Navigation/Readme.md) | `AppBar`, `BottomNavigationBar`, `NavigationBar` (M3), `NavigationRail`, `NavigationDrawer` & `Drawer`, `TabBar` & `TabController`, `FloatingActionButton` & `BottomAppBar` |
| 15 | [Overlays & Feedbacks](15-Overlays&Feedbacks/Readme.md) | `AlertDialog`, `SimpleDialog`, `showDialog()`, `showModalBottomSheet()`, `showBottomSheet()`, `DraggableScrollableSheet`, `SnackBar`, `MaterialBanner`, `Tooltip`, `PopupMenuButton`, `fluttertoast` |
| 16 | [Forms & Inputs](16-Forms&Inputs/Readme.md) | `TextField`, `TextEditingController`, `InputDecoration`, `TextFormField`, `Form`, `GlobalKey<FormState>`, `AutovalidateMode`, `DropdownButton` & `DropdownMenu`, `Checkbox`, `Radio`, `Switch`, `Slider` & `RangeSlider` |
| 17 | [Pickers & Device Inputs](17-Pickers&Device_inputs/Readme.md) | `showDatePicker`, `showDateRangePicker`, `showTimePicker`, `file_picker`, `image_picker`, `TextInputFormatter`, `TextInputType`, `TextInputAction`, `FocusNode` & `FocusScope` |
| 18 | [Material 3 & Cupertino](18-Material3&Cupertino/Readme.md) | Material 3 (`FilledButton`, `OutlinedButton`, `TextButton`, `SegmentedButton`, `Badge`, `SearchBar`), `ColorScheme.fromSeed`, `dynamic_color`, `CupertinoApp`, Cupertino widgets, `.adaptive` widgets |
| 19 | [Theming & Styling](19-Themeing&Styling/Readme.md) | `ThemeData`, Light/Dark themes & `ThemeMode`, `ColorScheme` roles, `TextTheme` scale, `copyWith()`, Component themes, `ThemeExtension` (`copyWith` & `lerp`), Design tokens |

### Part 4: Media, Responsiveness, Motion & Quality
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 20 | [Assets & Media](20-Assets&Media/Readme.md) | `Image.asset/network/file/memory`, `BoxFit`, `flutter_svg`, Custom fonts & weights, `cached_network_image`, Asset variants (`2.0x`/`3.0x`), `rootBundle`, `precacheImage` |
| 21 | [Responsive & Adaptive UI](21-Responsive&AdaptiveUI/Readme.md) | Responsive vs Adaptive, `MediaQuery` (`*Of` methods), `LayoutBuilder`, `OrientationBuilder`, `SafeArea`, Breakpoints, `FittedBox`, Adaptive navigation, `flutter_screenutil` |
| 22 | [Animations](22-Animations/Readme.md) | Implicit animations (`AnimatedContainer`, `AnimatedOpacity`, `AnimatedPositioned`, `AnimatedAlign`, `AnimatedPadding`, `AnimatedSwitcher`, `AnimatedCrossFade`), `TweenAnimationBuilder`, `Hero`, `AnimationController`, `Tween`, `CurvedAnimation`, `AnimatedWidget`, Staggered animations, `Lottie`, `Rive` |
| 23 | [Custom Painting](23-CustomPainting/Readme.md) | `CustomPaint`, `CustomPainter`, `Canvas` methods & transforms, `Paint`, `Path` & Bezier curves, `TextPainter`, `shouldRepaint`, `ClipPath`, `ClipRRect`/`ClipOval`, `CustomClipper`, Gradient & Fragment Shaders |
| 24 | [Gestures & Interactivity](24-Guestures&Interactivity/Readme.md) | `GestureDetector`, `InkWell` & `InkResponse`, `Draggable` & `LongPressDraggable`, `DragTarget`, `Dismissible`, `InteractiveViewer`, `HitTestBehavior`, `Listener`, `IgnorePointer` vs `AbsorbPointer` |
| 25 | [Accessibility](25-Accessibility/Readme.md) | `Semantics` & all `SemanticsProperties`, `ExcludeSemantics`, `MergeSemantics`, `BlockSemantics`, `SemanticsService.announce`, Screen readers, WCAG contrast, `TextScaler`, `FocusTraversalGroup` & policies, Tap target size, `showSemanticsDebugger` & automated accessibility tests |
| 26 | [Internationalization](26-Internationalization/Readme.md) | `intl` package, ARB files, `flutter gen-l10n`, `AppLocalizations`, Parameters/Plurals/Selects, Locale switching & persistence, RTL & Directional widgets, `DateFormat`, `NumberFormat`, Currency & Percentage formatting |

### Part 5: Dart Essentials, Declarative Routing & State Management
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 27 | [Dart Essentials for Flutter](27-Dart_Essentials_for_Flutter/Readme.md) | Null safety, OOP, `mixin`, `extension` & extension types, Generics, Dart 3 Records, Pattern Matching, `sealed` classes, `Future`, `Stream`, `Isolate.run()` |
| 28 | [Navigation & Deep Linking](28-Navigation_and_Deep_Linking/Readme.md) | `Navigator` stack, `PageRouteBuilder`, `go_router`, path & query params, `StatefulShellRoute`, auth redirect guards, `auto_route`, App Links & Universal Links, `usePathUrlStrategy` |
| 29 | [State Management](29-State_Management/Readme.md) | Ephemeral vs App state, `ValueNotifier`, `ChangeNotifier`, `InheritedNotifier`, `Provider` (`watch`/`read`/`select`), `Riverpod` (`Notifier`, `AsyncNotifier`, `FutureProvider`), `Bloc` & `Cubit` |

### Part 6: Networking, Local Storage & Backend Integration
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 30 | [Networking & APIs](30-Networking_and_APIs/Readme.md) | `FutureBuilder`, `StreamBuilder`, `http`, `dio` (interceptors, token refresh, `CancelToken`, multipart), JSON serialization (`json_serializable`, `freezed`), GraphQL, WebSockets, gRPC |
| 31 | [Local Storage & Offline Sync](31-Local_Storage_and_Offline_Sync/Readme.md) | `shared_preferences`, `flutter_secure_storage`, `drift` reactive SQLite, `sqflite`, `hive_ce`/`isar`, `path_provider`, Offline-first Stale-While-Revalidate sync |
| 32 | [Backend Integration (Firebase, Supabase & Custom)](32-Backend_Integration_Firebase_Supabase_Custom/Readme.md) | Firebase (Auth, Firestore, Security Rules, Cloud Functions, FCM Push, Crashlytics, Remote Config, App Check), Supabase (PostgreSQL, RLS, Realtime), Custom REST & signed S3 URLs, Serverpod / Dart Frog, Appwrite & PocketBase |

### Part 7: Architecture, Native Hardware, Payments & QA
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 33 | [Architecture & Monorepos](33-Architecture_and_Monorepos/Readme.md) | Feature-first structure, Clean Architecture & Repository pattern, `Result<T>` sealed errors, `get_it` & `injectable`, `build_runner`, Dart Pub Workspaces / Melos, `pub.dev` publishing |
| 34 | [Device Hardware & Platform Channels](34-Device_Hardware_and_Platform_Channels/Readme.md) | `permission_handler`, `geolocator` & Maps, `local_auth`, Camera/Audio/Video/BLE/NFC, `AppLifecycleListener`, `workmanager`, `MethodChannel`, `EventChannel`, `pigeon`, `dart:ffi` / `ffigen` / `jnigen` |
| 35 | [Payments, Auth & Analytics](35-Payments_Analytics_and_Auth_Flows/Readme.md) | `in_app_purchase` & RevenueCat, Stripe / Razorpay server-verified checkout, OAuth 2.0 PKCE, Social Sign-In & Passkeys, Analytics, Crashlytics / Sentry, Feature flags |
| 36 | [Testing & QA](36-Testing_and_QA/Readme.md) | Unit testing (`mocktail`), Widget testing (`pump` vs `pumpAndSettle`), Golden visual regression tests, `integration_test` & `patrol`, Platform channel mocking, `--coverage` |

### Part 8: Performance, Security, Multi-Platform & CI/CD
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 37 | [Performance, Isolates & Rendering](37-Performance_Isolates_and_Rendering/Readme.md) | Frame budget, Impeller vs Skia, rebuild scoping, `RepaintBoundary`, `AutomaticKeepAliveClientMixin`, `Isolate.run` & `SendPort`/`ReceivePort`, Custom `RenderBox`, `--profile` DevTools, Bundle size analysis |
| 38 | [App Security & Hardening](38-App_Security_and_Hardening/Readme.md) | Client vs server secrets, `--dart-define-from-file`, `envied`, `flutter_secure_storage`, SSL/TLS Certificate Pinning, `--obfuscate --split-debug-info`, `FLAG_SECURE`, Play Integrity & App Attest |
| 39 | [Web, Desktop & Multi-Platform](39-Web_Desktop_and_Embedded/Readme.md) | CanvasKit vs Skwasm (`--wasm`), `usePathUrlStrategy`, SEO & CORS, PWA, `Shortcuts` & `Actions`, `PlatformMenuBar`, `window_manager`, `kIsWeb` guards, `home_widget` & Wear OS |
| 40 | [Flavors, CI/CD & Deployment](40-Flavors_CICD_and_Deployment/Readme.md) | Android/iOS Flavors (`--flavor`), `flutter_launcher_icons`, `flutter_native_splash`, Android Keystore & iOS signing/`PrivacyInfo.xcprivacy`, GitHub Actions CI/CD, Fastlane, Codemagic, Shorebird OTA, Store Checklist |

### Part 9: AI-Powered Mobile Application Development Using Flutter
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 41 | [AI Foundations & LLM Integration](41-AI_Foundations_and_LLM_Integration/Readme.md) | Cloud vs Edge vs Hybrid AI, Tokens/Context/Temperature, Firebase AI Logic (`firebase_ai`) + App Check, Backend Proxy SSE streaming (`Dio` + `CancelToken`), Production Markdown Chat UI, Sliding memory |
| 42 | [Structured Output, Tools & Agents](42-Structured_Output_Tools_and_Agents/Readme.md) | `responseSchema` JSON extraction, `FunctionDeclaration` & tool-call loop, Actionable Flutter UI cards, Human-in-the-loop confirmation sheets, Agent state machines |
| 43 | [Multimodal Vision, Voice & RAG](43-Multimodal_Vision_Voice_and_RAG/Readme.md) | Vision (`InlineDataPart` + `flutter_image_compress`), PDF Q&A, Voice AI (`speech_to_text` + `flutter_tts`), RAG pipelines (`pgvector` / Firestore Vector), Source citations UI |
| 44 | [On-Device AI & Edge ML](44-OnDevice_AI_and_ML_in_Flutter/Readme.md) | Google ML Kit (OCR, Barcode/QR, Face, Labeling, Translation), `tflite_flutter` inside Isolates, On-device SLMs (Gemma/MediaPipe), Hybrid OCR-to-Cloud routing |
| 45 | [AI Production Guardrails & Capstone](45-AI_Production_Guardrails_and_Capstone/Readme.md) | Cost control & caching, PII redaction, Prompt injection defense, Responsible AI UX, Mocking AI streams in tests & prompt evals, Full Capstone Blueprint |

### Part 10: 2D Game Development
| # | Module | Key Topics Covered |
| --- | --- | --- |
| 46 | [2D Games with Flame](46-2D_Games_with_Flame/Readme.md) | `FlameGame`, `GameWidget`, `Component` lifecycle, `dt` movement, `TapCallbacks`, Collision detection, Flutter HUD overlays (`overlayBuilderMap`) |

---

## Quick Run Check (`demo_app`)

```bash
cd demo_app
flutter pub get
flutter run
```
