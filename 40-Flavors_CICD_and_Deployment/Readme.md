# Flavors, Signing, CI/CD & Store Deployment

## Topics Covered

```txt
App Flavors & Environments (dev, staging, prod)
App Icons & Splash Screens (flutter_launcher_icons, flutter_native_splash)
Android Signing (Upload Keystore & key.properties)
iOS Signing (Certificates, Provisioning & PrivacyInfo.xcprivacy)
GitHub Actions CI/CD pipeline (lint, test, build, deploy)
Fastlane & Codemagic automation
Shorebird (OTA Dart code push)
Play Store & App Store submission checklist
Common mistakes & practice tasks
```

---

# 1. Introduction

Shipping reliably requires separating **development**, **staging**, and **production** apps on the same phone, automating tests/builds with **CI/CD**, and signing release binaries properly for Google Play and Apple App Store.

---

# 2. Flavors / Environments (`dev`, `staging`, `prod`)

Flavors let you install `MyApp Dev` (`com.example.app.dev`) and `MyApp` (`com.example.app`) side-by-side on one device with separate icons, Firebase projects, and API endpoints.

## 2.1 Android `productFlavors` (`android/app/build.gradle.kts`)

```kotlin
android {
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "MyApp Dev")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "MyApp")
        }
    }
}
```

## 2.2 Running & Building with `--flavor` + `--dart-define-from-file`

```bash
flutter run --flavor dev --dart-define-from-file=env/dev.json
flutter build appbundle --release --flavor prod --dart-define-from-file=env/prod.json
```

On iOS, create matching **Xcode Schemes** (`dev`, `prod`) and Build Configurations (`Debug-dev`, `Release-dev`, `Debug-prod`, `Release-prod`) with different Bundle IDs.

---

# 3. App Icons & Splash Screens

## 3.1 `flutter_launcher_icons`

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.14.3

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icons/app_icon.png"
  adaptive_icon_background: "#4F46E5"
  adaptive_icon_foreground: "assets/icons/app_icon_foreground.png"
```

```bash
dart run flutter_launcher_icons
```

## 3.2 `flutter_native_splash`

Generates Android 12+ SplashScreen API and iOS `LaunchScreen.storyboard` assets automatically:

```bash
dart run flutter_native_splash:create
```

---

# 4. Android & iOS Release Signing

## 4.1 Android Keystore

1. Generate upload keystore once (back it up safely—losing it blocks Play Store updates unless Play App Signing reset is used):

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Create `android/key.properties` (never commit to Git!):

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

3. Build signed `.aab` for Google Play:

```bash
flutter build appbundle --release
```

## 4.2 iOS Signing & Privacy Manifest

- Configure **Team**, **Bundle Identifier**, and **Provisioning Profile** (or Fastlane `match`) in Xcode.
- Add **`ios/Runner/PrivacyInfo.xcprivacy`** declaring Required Reason APIs (e.g., `UserDefaults` / file timestamps) required by Apple App Store Connect.
- Build signed IPA:

```bash
flutter build ipa --release
```

---

# 5. CI/CD with GitHub Actions

Automate `flutter analyze`, `flutter test`, and release builds on every pull request and version tag (`.github/workflows/ci.yml`):

```yaml
name: Flutter CI/CD

on:
  pull_request:
    branches: [main]
  push:
    tags: ['v*']

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.29.0'
          channel: 'stable'
          cache: true

      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage

  build-android:
    needs: verify
    if: startsWith(github.ref, 'refs/tags/v')
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
          cache: true

      - name: Decode Keystore
        env:
          KEYSTORE_BASE64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
        run: echo "$KEYSTORE_BASE64" | base64 --decode > android/upload-keystore.jks

      - run: flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

      - uses: actions/upload-artifact@v4
        with:
          name: app-release-aab
          path: build/app/outputs/bundle/release/app-release.aab
```

---

# 6. Fastlane, Codemagic & Shorebird

- **Fastlane**: Automates screenshot capture, iOS certificate syncing (`fastlane match`), and uploading builds directly to TestFlight (`deliver`) and Play Console Internal Testing (`supply`).
- **Codemagic**: Flutter-focused cloud CI/CD with managed macOS M-series runners for iOS builds without owning a Mac.
- **Shorebird (`shorebird patch`)**: Pushes urgent Dart-code bug fixes **Over-The-Air (OTA)** to already-installed Android & iOS apps without waiting days for Play/App Store review.

---

# 7. Store Release Checklist

1. Bump `version: 1.0.1+2` in `pubspec.yaml` (the `+2` build number must increase on every store upload).
2. Remove `debugShowCheckedModeBanner` / test credentials; verify release build on physical devices.
3. Update privacy policy URL, Data Safety (Google Play), and App Privacy labels (App Store).
4. Roll out via **Internal Testing / TestFlight** → **Staged Rollout (10% → 50% → 100%)**.

---

# 7A. Automated CI/CD Release Pipeline (Visual Flow & Flavor Config)

```mermaid
flowchart LR
    PR["Pull Request / Tag v1.2.0"] --> Lint["flutter analyze & dart format --set-exit-if-changed"]
    Lint --> Test["flutter test --coverage"]
    Test --> TagCheck{"Tag starts with v*?"}
    TagCheck -->|"No (PR)"| DonePR["Green PR Check"]
    TagCheck -->|"Yes (Release)"| Secrets["Decode Keystore / P12 & Env"]
    Secrets --> Build["build appbundle / ipa --flavor prod --obfuscate"]
    Build --> Upload["Upload Play Internal / TestFlight + Store Symbols"]
```

Pair separate `dev` / `prod` entrypoints cleanly with compile-time flavor config:

```dart
// lib/main_common.dart
import 'package:flutter/material.dart';

enum AppFlavor { dev, prod }

class FlavorConfig {
  const FlavorConfig({required this.flavor, required this.apiUrl, required this.bannerText});
  final AppFlavor flavor;
  final String apiUrl;
  final String bannerText;
}

void runWithFlavor(FlavorConfig config) {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: config.flavor == AppFlavor.dev,
      home: Scaffold(
        appBar: AppBar(title: Text('App (${config.bannerText})')),
        body: Center(child: Text('API Endpoint: ${config.apiUrl}')),
      ),
    ),
  );
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `needs: verify` in GitHub Actions | Guarantees broken lints or failing tests block release `.aab`/`.ipa` builds automatically |
| `FlavorConfig` | Lets `main_dev.dart` and `main_prod.dart` share 99% of your app while pointing to separate APIs and Firebase projects |
| `--split-debug-info` on release | Shrinks binary size and creates symbol files required to de-obfuscate production crash reports |

---

# 8. Common Mistakes & Best Practices

1. **Committing `upload-keystore.jks`, `key.properties`, or `.p12` certificates to Git**: Store them in GitHub Actions Encrypted Secrets / Fastlane Match.
2. **Uploading `.apk` instead of `.aab` to Google Play**: Play Store requires `.aab` (`flutter build appbundle`).
3. **Forgetting to increment `+buildNumber` in `pubspec.yaml`**: Both Google Play and App Store reject duplicate version codes.

---

# 9. Practice Tasks

1. Configure `dev` and `prod` flavors in `android/app/build.gradle.kts` with distinct app names and suffixes.
2. Add a GitHub Actions workflow `.github/workflows/ci.yml` that runs `flutter analyze` and `flutter test` on every PR.
3. Generate launcher icons with `flutter_launcher_icons`.

<details>
<summary>View Sample Solution (Task 1 — Gradle Flavor Block in build.gradle.kts)</summary>

```kotlin
flavorDimensions += "env"
productFlavors {
    create("dev") {
        dimension = "env"
        applicationIdSuffix = ".dev"
        resValue("string", "app_name", "Shop Dev")
    }
    create("prod") {
        dimension = "env"
        resValue("string", "app_name", "Shop")
    }
}
```

</details>

---

# 9A. Quick Check & Interview Questions

<details>
<summary>1. Why use --flavor with applicationIdSuffix = ".dev" instead of editing strings manually?</summary>

`applicationIdSuffix` gives `dev` and `prod` different package IDs (`com.shop.app.dev` vs `com.shop.app`), allowing QA testers and developers to keep both the live Play Store app and the staging build installed side-by-side on one phone.

</details>

<details>
<summary>2. What is the difference between an APK and an Android App Bundle (.aab)?</summary>

An `.apk` contains compiled code for all CPU architectures (`arm64`, `armeabi-v7a`, `x86_64`) and all screen densities. Google Play requires `.aab`, from which Play generates slim, device-specific APKs for each user's phone—reducing download size by ~30–50%.

</details>

<details>
<summary>3. When is Shorebird allowed vs App Store review required?</summary>

Shorebird pushes Over-The-Air patches for **Dart code** changes without changing native Android/iOS plugins, `Info.plist`, permissions, or SDK versions. Any change to native Kotlin/Swift code or app permissions still requires a normal store submission.

</details>

---

# 10. Quick Revision & Final Summary

```txt
Flavors   → separate dev/staging/prod apps with --flavor
Keystore  → required for Android release .aab signing
CI/CD     → GitHub Actions / Codemagic / Fastlane automate test + build + upload
Shorebird → OTA Dart patches between store releases
version+N → always increment build number (+N) before uploading
```

---

⬅️ [Previous: Module 39](../39-Web_Desktop_and_Embedded/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 41](../41-AI_Foundations_and_LLM_Integration/Readme.md) ➡️
