# Payments, OAuth2, Analytics & Production SDKs

## Topics Covered

```txt
In-App Purchases & Subscriptions (in_app_purchase & RevenueCat)
Payment Gateways (Stripe, Razorpay, UPI)
OAuth 2.0 + PKCE, Social Sign-In & Passkeys
Analytics & Event Tracking
Crash Reporting (Sentry & Crashlytics)
Feature Flags & Remote Config
Common mistakes & practice tasks
```

---

# 1. Introduction

Production apps rely on monetization, frictionless sign-in, observability (knowing when/why users crash), and remote feature toggles.

---

# 2. In-App Purchases vs Payment Gateways (Store Rules!)

| What You Are Selling | Required Payment Method | Examples |
| --- | --- | --- |
| **Digital goods / subscriptions inside app** | Apple IAP / Google Play Billing (`in_app_purchase` or `purchases_flutter`) | Pro plan, coins, unlocked courses |
| **Physical goods / real-world services** | Payment Gateway (`flutter_stripe`, `razorpay_flutter`) | Food delivery, e-commerce, doctor booking |

> [!WARNING]
> Using Stripe/Razorpay for digital subscriptions on iOS/Android violates App Store & Play Store policies and causes app rejection.

---

# 3. Payment Gateways (Stripe / Razorpay Flow)

Never confirm a payment on the client alone—always follow the **3-step server-verified flow**:

```txt
1. Flutter asks YOUR Backend to create a PaymentIntent / Order (with amount calculated on server)
2. Flutter opens Stripe PaymentSheet / Razorpay Checkout using clientSecret / orderId
3. Backend verifies webhook signature (`payment_intent.succeeded`) and marks order as PAID
```

Conceptual Stripe PaymentSheet example:

```dart
Future<void> payWithStripe(ApiClient api) async {
  // Step 1: Fetch clientSecret from YOUR backend
  final clientSecret = await api.createPaymentIntent(orderId: 'ord_123');

  // Step 2: Initialize & present native PaymentSheet
  await Stripe.instance.initPaymentSheet(
    paymentSheetParameters: SetupPaymentSheetParameters(
      paymentIntentClientSecret: clientSecret,
      merchantDisplayName: 'Food App',
    ),
  );
  await Stripe.instance.presentPaymentSheet();
}
```

---

# 4. In-App Purchases & Subscriptions (`in_app_purchase` / RevenueCat)

Apple StoreKit and Google Play Billing require:
- Querying product IDs configured in App Store Connect / Play Console
- Handling `PurchaseStatus.purchased`, `pending`, `restored`, and `error`
- **Validating receipts on a backend** (or using **RevenueCat** `purchases_flutter` to manage cross-platform entitlements, renewals, and webhooks)
- Providing a **"Restore Purchases"** button (required by Apple App Review)

---

# 5. OAuth 2.0 + PKCE, Social Sign-In & Passkeys

- **Google Sign-In (`google_sign_in`)** & **Sign in with Apple (`sign_in_with_apple`)**: Apple requires offering *Sign in with Apple* if your app offers any third-party social login on iOS.
- **OAuth 2.0 with PKCE (`flutter_appauth`)**: Opens a secure system browser (`ASWebAuthenticationSession` / Chrome Custom Tabs) and returns an authorization code via deep link without your app ever seeing the user's password.
- **Passkeys**: Passwordless biometric WebAuthn sign-in supported on Android, iOS, and Web.

---

# 6. Analytics & Funnel Tracking

Wrap analytics behind a clean interface so you can log events without coupling screens to a single vendor:

```dart
abstract class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, Object>? params});
}

// Track key conversion steps:
// analytics.logEvent('checkout_started', params: {'cart_total': 499});
// analytics.logEvent('purchase_completed', params: {'order_id': 'ord_123'});
```

---

# 7. Crash Reporting (`Sentry` & `Firebase Crashlytics`)

Capture both Flutter framework errors and uncaught async platform errors at startup:

> **Assembly note** — Import dart:ui for PlatformDispatcher and Flutter widgets for MyApp startup. The commented reporting calls do nothing. Only return true from the error handler after handling the error.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Flutter widget/layout errors
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };

  // 2. Uncaught async Dart errors outside Flutter's zone
  PlatformDispatcher.instance.onError = (error, stack) {
    // FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(const MyApp());
}
```

---

# 8. Feature Flags & Remote Kill-Switches

Use Firebase Remote Config, LaunchDarkly, or PostHog to roll out features gradually (e.g., `enable_new_checkout: true` to 10% of users) or force an update dialog when an old API version is retired.

---

# 8A. Server-Verified Payment Architecture & Checkout Example

```mermaid
sequenceDiagram
    participant App as Flutter Checkout UI
    participant API as Your Backend Server
    participant PSP as Stripe / Razorpay
    App->>API: POST /checkout { itemIds }
    Note over API: Look up authoritative prices in DB
    API->>PSP: Create PaymentIntent (amount, currency)
    PSP-->>API: client_secret
    API-->>App: { client_secret }
    App->>PSP: Present native PaymentSheet
    PSP-->>App: Payment submitted (UI feedback)
    PSP->>API: Signed Webhook (payment_intent.succeeded)
    API->>API: Mark Order PAID & fulfill
```

```dart
class CheckoutController {
  CheckoutController(this.analytics, this.api);
  final AnalyticsService analytics;
  final CheckoutApi api;

  Future<bool> startCheckout(List<String> skuIds) async {
    await analytics.logEvent('checkout_started', params: {'count': skuIds.length});
    try {
      final clientSecret = await api.createPaymentIntent(skuIds);
      await api.presentPaymentSheet(clientSecret);
      await analytics.logEvent('purchase_completed');
      return true;
    } catch (e) {
      await analytics.logEvent('checkout_failed', params: {'reason': e.runtimeType.toString()});
      return false;
    }
  }
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `createPaymentIntent(skuIds)` | Sends only product IDs—never prices—so users cannot tamper with amounts on the client |
| Webhook fulfillment | Guarantees orders are recorded even if the user's battery dies right after paying |
| `e.runtimeType.toString()` | Logs high-level error types to analytics without leaking sensitive card/user PII |

---

# 9. Common Mistakes & Best Practices

1. **Calculating prices/discounts in Flutter**: Always compute final amounts on the server before creating a PaymentIntent.
2. **Skipping webhook verification**: Users can close the app right after paying; backend webhooks guarantee orders aren't lost.
3. **Logging PII (passwords, tokens, phone numbers) in analytics/Crashlytics**: Strip sensitive fields before sending events.

---

# 10. Practice Tasks

1. Design a server-verified checkout sequence diagram for Stripe or Razorpay.
2. Add global `FlutterError.onError` and `PlatformDispatcher.instance.onError` handlers in `main.dart`.
3. Wrap an `AnalyticsService` interface and log `screen_view` and `button_tap` events cleanly.

<details>
<summary>View Sample Solution (Task 3 — Multi-Vendor Analytics Wrapper)</summary>

```dart
class CompositeAnalytics implements AnalyticsService {
  CompositeAnalytics(this.providers);
  final List<AnalyticsService> providers;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? params}) async {
    await Future.wait(providers.map((p) => p.logEvent(name, params: params)));
  }
}
```

</details>

---

# 10A. Quick Check & Interview Questions

<details>
<summary>1. Why must payment amounts be calculated on the backend instead of Flutter?</summary>

A compromised client or MITM tool can modify HTTP request bodies (`amount: 1` instead of `4999`). The backend must fetch SKU prices from its own database before creating the Stripe/Razorpay intent.

</details>

<details>
<summary>2. What is Apple's App Store policy for digital vs physical goods?</summary>

Physical goods and real-world services (food delivery, rides, e-commerce) can use Stripe/Razorpay. Digital content unlocked inside the app (subscriptions, coins, pro tiers) must use Apple In-App Purchase / Google Play Billing unless outside store-specific exceptions.

</details>

<details>
<summary>3. Why hook both FlutterError.onError and PlatformDispatcher.instance.onError?</summary>

`FlutterError.onError` captures errors caught inside Flutter's widget build/layout/paint pipeline, while `PlatformDispatcher.instance.onError` acts as the safety net for uncaught async exceptions thrown outside widget frames.

</details>

---

# 11. Quick Revision & Final Summary

```txt
Digital goods       → Apple IAP / Google Play Billing (+ Restore Purchases)
Physical goods      → Stripe / Razorpay (server-verified via webhooks)
OAuth 2.0 PKCE      → secure browser sign-in without handling passwords
Crashlytics/Sentry  → hook FlutterError.onError + PlatformDispatcher.onError
Feature flags       → toggle features safely without a new store release
```

---

⬅️ [Previous: Module 34](../34-Device_Hardware_and_Platform_Channels/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 36](../36-Testing_and_QA/Readme.md) ➡️
