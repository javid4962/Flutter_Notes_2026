# Verification environment · 2026-12-21

Windows baseline Flutter 3.50.1 with Dart 3.14.0. Stable [Flutter manifest](https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json) reported 3.50.3 with Dart 3.14.3. The standalone [Dart manifest](https://storage.googleapis.com/dart-archive/channels/stable/release/latest/VERSION) reported 3.14.4. These links advance over time.

The [playground](../../dart_programming/dart_playground/pubspec.yaml) requires Dart ^3.12.0, locks test 1.34.0 and lints 5.1.1. The [demo](../../demo_app/pubspec.yaml) requires Dart ^3.12.2 and Flutter SDK, with flutter_lints 6.0.0. See adjacent lockfiles for full resolution.

Baseline with existing package resolution, both analyzers clean, 13 Dart and 4 widget tests passed. Native builds, web, physical devices, lower bounds, latest stable and optional packages remain unverified. The installed analyzer reports Material barrel deprecation in extracted examples. Check minimum Flutter support before changing imports.
