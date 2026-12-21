# Assembly requirements

All 33 isolated failures have a contextual note at their source. These prerequisites explain the first obstacle. Assembled builds remain unverified. See [raw diagnostics](CODE_VALIDATION.md) for original links.

- F01_882 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyFirstApp root widget.
- F02_475 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F02_497 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F02_507 — Signature only. Add a function body before running it.
- F02_521 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F02_549 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F02_667 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F02_806 — Multi-file example. Put the root widget MyApp in lib/app.dart beside lib/main.dart.
- F02_83 — Widget test. Replace my_app with the package name in pubspec.yaml and supply MyApp showing Hello Flutter.
- F03_1173 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F03_24 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F03_982 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyShoppingApp root widget.
- F07_309 — Entry-point fragment. Keep the Flutter widgets or Material import and include the MyApp root widget.
- F07_772 — Debug entry point. Keep the widgets import for runApp and supply MyApp alongside the rendering import.
- F18_1367 — Add dynamic_color to your application before running this demo.
- F18_628 — Add dynamic_color and include DynamicHomeScreen before running.
- F18_83 — Include the HomeScreen widget when assembling the app.
- F19_1484 — Combine the theme file at lib/core/theme/app_theme.dart with the HomeScreen widget.
- F20_1056 — Install cached_network_image and flutter_svg. Verify the asset paths in your own pubspec.yaml.
- F21_884 — Install flutter_screenutil and include ScreenUtilHomeScreen in the app.
- F26_1235 — Install intl and keep the Flutter widgets import and MyApp declaration.
- F26_365 — Configure flutter_localizations, generate l10n/app_localizations.dart and include HomeScreen.
- F26_801 — Configure flutter_localizations and generate l10n/app_localizations.dart from the lesson’s ARB files.
- F28_292 — Web entry point. Declare flutter_web_plugins from the Flutter SDK and include the widgets import and MyApp.
- F29_130 — Import provider and Flutter widgets. Include the CartModel from the preceding section and your MyApp.
- F29_180 — Import flutter_riverpod and Flutter widgets. Supply MyApp as the child of ProviderScope.
- F32_163 — Import supabase_flutter and Flutter widgets. Provide your app widget and project-specific public configuration.
- F32_43 — Configure firebase_core and generate firebase_options.dart for your own project. Keep your MyApp declaration.
- F35_104 — Import dart:ui for PlatformDispatcher and Flutter widgets for MyApp startup. The commented reporting calls do nothing. Only return true from the error handler after handling the error.
- F36_189 — Integration test. Add integration_test from the Flutter SDK and replace my_app with your package name.
- F36_347 — Test fragment. Import Dio, mocktail, flutter_test and your ProfileRepository implementation before running.
- F36_38 — Test file. Add mocktail as a development dependency before running flutter test.
- F39_242 — Add flutter_web_plugins from the Flutter SDK and supply the application root MyApp.
