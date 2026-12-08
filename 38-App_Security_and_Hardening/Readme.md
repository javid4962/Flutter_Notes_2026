# App Security & Production Hardening

## Topics Covered

```txt
Threat model for mobile & web apps
Secure local storage (Keychain & Keystore)
Managing API keys & environment secrets (--dart-define-from-file, envied)
OAuth 2.0 PKCE & short-lived JWT refresh tokens
SSL/TLS Certificate Pinning
Code obfuscation & symbol stripping (--obfuscate)
Jailbreak / Root detection & Screen capture protection
Common mistakes & practice tasks
```

---

# 1. Introduction

Any code shipped inside a Flutter `.apk`, `.ipa`, or `.js` bundle runs on the **user's device**—meaning attackers can decompile binaries, inspect network traffic with a proxy (Charles/mitmproxy), or read unencrypted files on rooted phones. Security requires **defense in depth** across storage, networking, and build configuration.

---

# 2. Never Hardcode Server Secrets in Flutter

> [!CAUTION]
> Anything compiled into Dart (even with `.env` files or `--dart-define`) can theoretically be extracted from memory on a compromised device. **Never put Stripe secret keys, Firebase Admin keys, OpenAI keys, or database passwords in Flutter.** Put those strictly on your backend and authenticate users via short-lived tokens.

## Safe Environment Config (`--dart-define-from-file`)

Use `--dart-define-from-file` for **public/client-side** environment URLs and public keys (`dev.json`, `prod.json` — gitignored):

`env/prod.json`:

```json
{
  "API_BASE_URL": "https://api.example.com/v1",
  "STRIPE_PUBLISHABLE_KEY": "pk_live_..."
}
```

Run/build:

```bash
flutter run --dart-define-from-file=env/prod.json
```

Read in Dart:

```dart
class EnvConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const stripeKey = String.fromEnvironment('STRIPE_PUBLISHABLE_KEY');
}
```

For light obfuscation of client config strings, packages like `envied` (`@Envied(obfuscate: true)`) XOR-encode values at build time.

---

# 3. Secure Local Storage

- Store **refresh tokens, access tokens, and user PINs** only in **`flutter_secure_storage`** (Android Keystore / iOS Keychain).
- Never store sensitive PII or tokens in `SharedPreferences` or plain SQLite files.
- Clear secure storage explicitly on logout (`await storage.deleteAll()`).

---

# 4. Network Security & SSL/TLS Certificate Pinning

Always use **`https://`** (enforce `android:usesCleartextTraffic="false"` in `AndroidManifest.xml` and default ATS on iOS).

For banking/fintech/healthcare apps, add **Certificate Pinning** so man-in-the-middle proxies with user-installed root certificates are rejected:

```dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

void configurePinnedDio(Dio dio, String expectedSha256Pem) {
  (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
    final client = HttpClient(context: SecurityContext(withTrustedRoots: false));
    client.badCertificateCallback = (X509Certificate cert, String host, int port) {
      return cert.pem == expectedSha256Pem; // Only trust your pinned server cert
    };
    return client;
  };
}
```

> [!TIP]
> Always pin **intermediate/backup certificates** or update pins via Remote Config so your app doesn't break when your server certificate rotates!

---

# 5. Code Obfuscation (`--obfuscate` + `--split-debug-info`)

Obfuscation renames Dart class, method, and symbol names in release binaries so reverse-engineering is much harder, while `--split-debug-info` saves symbol maps so you can still decode Crashlytics stack traces:

```bash
flutter build appbundle \
  --release \
  --obfuscate \
  --split-debug-info=build/symbols/android
```

Keep `build/symbols/` private (upload to Crashlytics/Sentry, do **not** commit to public Git or bundle inside the APK).

---

# 6. Screen Capture Protection & Tamper Checks

- **Block screenshots / screen recording** on sensitive screens (OTP, card numbers) using Android `WindowManager.LayoutParams.FLAG_SECURE` (e.g., via `screen_protector` or `MethodChannel`).
- **Hide app preview in OS app switcher** when `AppLifecycleState.inactive` / `paused` triggers (overlay a blur/logo screen).
- **Integrity checks**: Use **Play Integrity API** (Android) and **Apple App Attest** (iOS) via Firebase App Check rather than fragile client-only root checks.

---

# 6A. Defense-in-Depth Flow & Complete Runnable App-Switcher Privacy Overlay

```mermaid
flowchart LR
    Secrets["No API Secrets in Client"] --> Storage["Keystore/Keychain Token Storage"]
    Storage --> Network["HTTPS + TLS Certificate Pinning"]
    Network --> Binary["--obfuscate + Play Integrity / App Attest"]
    Binary --> Backend["Server-Side Auth & RLS"]
```

Hide sensitive screens (balances, OTPs, medical records) automatically whenever the OS takes a snapshot for the recent-apps switcher:

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: PrivacyShieldDemo()));

class PrivacyShieldDemo extends StatefulWidget {
  const PrivacyShieldDemo({super.key});
  @override
  State<PrivacyShieldDemo> createState() => _PrivacyShieldDemoState();
}

class _PrivacyShieldDemoState extends State<PrivacyShieldDemo> {
  late final AppLifecycleListener _listener;
  bool _hideSensitive = false;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onInactive: () => setState(() => _hideSensitive = true),
      onPause: () => setState(() => _hideSensitive = true),
      onResume: () => setState(() => _hideSensitive = false),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Account Vault')),
          body: const Center(child: Text('Balance: \$24,580.00')),
        ),
        if (_hideSensitive)
          const ColoredBox(
            color: Colors.indigo,
            child: Center(
              child: Icon(Icons.lock, size: 72, color: Colors.white),
            ),
          ),
      ],
    );
  }
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `onInactive` + `onPause` | Triggers before iOS/Android grabs the background thumbnail screenshot |
| `Stack` + `ColoredBox` | Draws an opaque lock screen over sensitive UI without losing navigation state underneath |
| `String.fromEnvironment` vs Server | Never forget: obfuscation slows reverse-engineering, **only keeping secrets off the client guarantees safety** |

---

# 7. Common Mistakes & Best Practices

1. **Committing `.env` or `key.jks` to Git**: Always add secrets and signing keystores to `.gitignore`.
2. **Allowing HTTP (`usesCleartextTraffic="true"`) in production**: Only allow HTTP in debug flavors if strictly needed for local dev.
3. **Trusting client-side role checks (`if (user.isAdmin)`)**: Always enforce authorization on the backend/Firestore/Supabase RLS.

---

# 8. Practice Tasks

1. Replace hardcoded API URLs with `--dart-define-from-file=env/dev.json`.
2. Build a release APK with `--obfuscate --split-debug-info` and inspect the generated symbol files.
3. Add a blur privacy overlay when `AppLifecycleListener` receives `onInactive`.

<details>
<summary>View Sample Solution (Task 1 — env/dev.json + Command)</summary>

```json
// env/dev.json (add env/*.json to .gitignore for private URLs)
{
  "API_BASE_URL": "https://staging-api.example.com",
  "ENABLE_ANALYTICS": false
}
```

```bash
flutter run --dart-define-from-file=env/dev.json
```

</details>

---

# 8A. Quick Check & Interview Questions

<details>
<summary>1. Does --obfuscate protect an OpenAI or Stripe secret key stored in a Dart string?</summary>

**No.** `--obfuscate` renames symbol names (classes and methods), not literal runtime strings/constants, and even obfuscated binaries can be inspected in memory. Always keep secret API keys on a backend proxy.

</details>

<details>
<summary>2. Why must you keep build/symbols/ when enabling --split-debug-info?</summary>

Because obfuscated stack traces only contain cryptic symbol addresses (`#00 abs 00412f`). Uploading the symbol directory to Crashlytics or Sentry (`flutter symbolize`) restores readable file names and line numbers.

</details>

<details>
<summary>3. What breaks if you pin only a leaf TLS certificate without a backup?</summary>

When your server renews its TLS certificate (every ~90 days with Let's Encrypt), every older app release will fail all network requests with SSL errors until users update! Pin an intermediate CA or include a rotated backup key hash.

</details>

---

# 9. Quick Revision & Final Summary

```txt
Secrets          → keep server keys on backend; use --dart-define-from-file for public config
Tokens           → store only in flutter_secure_storage (Keystore/Keychain)
HTTPS + Pinning  → reject proxy MITM certificates in sensitive apps
--obfuscate      → scramble Dart symbols in release + keep split-debug-info for crash decoding
Server Auth      → enforce all permissions & prices on backend
```

---

⬅️ [Previous: Module 37](../37-Performance_Isolates_and_Rendering/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 39](../39-Web_Desktop_and_Embedded/Readme.md) ➡️
