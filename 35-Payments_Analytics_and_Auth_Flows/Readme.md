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

# 9. Common Mistakes & Best Practices

1. **Calculating prices/discounts in Flutter**: Always compute final amounts on the server before creating a PaymentIntent.
2. **Skipping webhook verification**: Users can close the app right after paying; backend webhooks guarantee orders aren't lost.
3. **Logging PII (passwords, tokens, phone numbers) in analytics/Crashlytics**: Strip sensitive fields before sending events.

---

# 10. Practice Tasks

1. Design a server-verified checkout sequence diagram for Stripe or Razorpay.
2. Add global `FlutterError.onError` and `PlatformDispatcher.instance.onError` handlers in `main.dart`.
3. Wrap an `AnalyticsService` interface and log `screen_view` and `button_tap` events cleanly.

---

# 11. Quick Revision & Final Summary

```txt
Digital goods       → Apple IAP / Google Play Billing (+ Restore Purchases)
Physical goods      → Stripe / Razorpay (server-verified via webhooks)
OAuth 2.0 PKCE      → secure browser sign-in without handling passwords
Crashlytics/Sentry  → hook FlutterError.onError + PlatformDispatcher.onError
Feature flags       → toggle features safely without a new store release
```
