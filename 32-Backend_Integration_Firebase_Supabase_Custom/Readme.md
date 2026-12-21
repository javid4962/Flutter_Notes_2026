# Backend Integration for Flutter (Firebase, Supabase, Custom REST & Full-Stack Dart)

## Topics Covered

```txt
Backend architecture options for Flutter apps
Firebase (Auth, Firestore, Storage, Cloud Functions, FCM Push, Remote Config, App Check)
Supabase (PostgreSQL, Row-Level Security, Auth, Realtime, Edge Functions)
Custom REST Backends (Node.js / FastAPI / Spring Boot contracts, pagination, S3 signed URLs)
Full-Stack Dart with Serverpod & Dart Frog (shared DTOs & RPC)
Appwrite & PocketBase awareness
Common mistakes & practice tasks
```

---

# 1. Introduction

Flutter builds the client UI; almost every real product also needs a **backend** for authentication, database storage, file uploads, push notifications, and server-side business rules.

| Backend Choice | Best For | Key Advantage |
| --- | --- | --- |
| **Firebase** | Mobile MVPs, real-time apps, FCM push | Tight FlutterFire SDK, serverless functions |
| **Supabase** | SQL-first apps, relational queries, open source | Real PostgreSQL + Row-Level Security (RLS) |
| **Custom REST/GraphQL** (Node, FastAPI, Go, Spring) | Enterprise backends, complex microservices | Full server control |
| **Serverpod / Dart Frog** | Full-stack Dart teams | Share Dart models & validation between server & app |

---

# 2. Firebase Integration (`FlutterFire`)

## 2.1 Setup with `flutterfire_cli`

```bash
dart pub global activate flutterfire_cli
flutter pub add firebase_core firebase_auth cloud_firestore firebase_messaging
flutterfire configure
```

Initialize in `main.dart`:

> **Assembly note** — Configure firebase_core and generate firebase_options.dart for your own project. Keep your MyApp declaration.

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}
```

## 2.2 Firebase Authentication (`authStateChanges`)

Listen to `FirebaseAuth.instance.authStateChanges()` at the app root so login/logout automatically switches screens:

```dart
StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    return snapshot.hasData ? const HomeScreen() : const LoginScreen();
  },
)
```

## 2.3 Cloud Firestore (CRUD, Queries & Pagination)

```dart
final ordersRef = FirebaseFirestore.instance.collection('orders');

// 1. Create document
await ordersRef.add({
  'userId': FirebaseAuth.instance.currentUser!.uid,
  'total': 499,
  'status': 'placed',
  'createdAt': FieldValue.serverTimestamp(),
});

// 2. Real-time filtered query with pagination limit
Stream<QuerySnapshot<Map<String, dynamic>>> watchRecentOrders(String uid) {
  return ordersRef
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots();
}
```

## 2.4 Firestore Security Rules (Never Leave Test Mode in Production!)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /orders/{orderId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null
                    && request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## 2.5 Cloud Functions (Trusted Server Logic)

Never process payments, calculate discounts, or send bulk notifications inside Flutter client code—run them in Cloud Functions (`functions/src/index.ts`) and call them via `cloud_functions`:

```dart
final callable = FirebaseFunctions.instance.httpsCallable('createPaymentOrder');
final result = await callable.call({'cartId': 'cart_101'});
```

## 2.6 Push Notifications with FCM (`firebase_messaging`)

Handle all 3 app states (**foreground**, **background**, **terminated**):

```dart
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Background message: ${message.messageId}');
}

Future<void> setupPushNotifications() async {
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();
  final fcmToken = await messaging.getToken();
  debugPrint('Save FCM token to backend: $fcmToken');

  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

  // Foreground notification stream
  FirebaseMessaging.onMessage.listen((message) {
    debugPrint('Foreground title: ${message.notification?.title}');
  });

  // User tapped notification when app was in background
  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    debugPrint('Navigate to screen for: ${message.data['route']}');
  });
}
```

## 2.7 Remote Config, Crashlytics & App Check

- **Remote Config**: Toggle features or force minimum app version (`min_supported_version`) without releasing a new store build.
- **Crashlytics**: Captures uncaught Dart & native crashes (`FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError`).
- **App Check**: Verifies requests truly come from your signed app binary, blocking API abuse.

---

# 3. Supabase Integration (PostgreSQL + RLS + Realtime)

```bash
flutter pub add supabase_flutter
```

> **Assembly note** — Import supabase_flutter and Flutter widgets. Provide your app widget and project-specific public configuration.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;
```

## 3.1 Querying PostgreSQL & Realtime Streams

```dart
// Relational query with foreign-key join!
final products = await supabase
    .from('products')
    .select('id, name, price, categories(name)')
    .eq('in_stock', true)
    .order('created_at', ascending: false)
    .range(0, 19);

// Realtime live table stream
final stream = supabase
    .from('messages')
    .stream(primaryKey: ['id'])
    .eq('room_id', 'room_1')
    .order('created_at');
```

## 3.2 Row-Level Security (RLS) Policy Example

```sql
CREATE POLICY "Users read own orders"
ON public.orders
FOR SELECT
USING (auth.uid() = user_id);
```

---

# 4. Custom REST / Microservice Backends (Node.js, FastAPI, Spring Boot)

When connecting Flutter to your own custom backend:

## 4.1 Standardized API Response Envelope & Cursor Pagination

Design consistent JSON contracts so your Flutter `ApiClient` handles errors uniformly:

```json
{
  "data": [
    { "id": "ord_901", "total": 499 }
  ],
  "meta": {
    "nextCursor": "eyJpZCI6Im9yZF85MDEifQ==",
    "hasMore": true
  }
}
```

## 4.2 Direct Cloud Uploads via Pre-Signed S3 / GCS URLs

Instead of streaming large images/videos *through* your API server:

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant API as Backend API
    participant S3 as Cloud Storage (S3/GCS)
    App->>API: POST /uploads/presign { contentType }
    API-->>App: { uploadUrl (signed 5m), publicUrl }
    App->>S3: PUT uploadUrl (raw bytes + Content-Type)
    S3-->>App: 200 OK
    App->>API: POST /profile { avatarUrl: publicUrl }
    API-->>App: 200 OK
```

```dart
Future<String> uploadAvatarDirect(Dio dio, Uint8List bytes) async {
  // 1. Ask your backend for a short-lived signed PUT URL
  final presign = await dio.post('/uploads/presign', data: {'contentType': 'image/jpeg'});
  final uploadUrl = presign.data['uploadUrl'] as String;
  final publicUrl = presign.data['publicUrl'] as String;

  // 2. Upload bytes straight to object storage without overloading your API server
  await Dio().put(
    uploadUrl,
    data: Stream.fromIterable([bytes]),
    options: Options(
      headers: {
        'Content-Type': 'image/jpeg',
        'Content-Length': bytes.length,
      },
    ),
  );
  return publicUrl;
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `dio.post('/uploads/presign')` | Uses your authenticated `Dio` client so only logged-in users can request upload URLs |
| `Dio().put(uploadUrl, ...)` | Uses a clean `Dio()` instance **without** your backend `Authorization` header (S3 rejects extra auth headers that aren't part of the signature!) |
| `Content-Length` header | Required by S3/GCS pre-signed `PUT` requests when streaming raw bytes |

---

# 5. Full-Stack Dart Backends (**Serverpod** & **Dart Frog**)

With **Serverpod** or **Dart Frog**, both your Flutter client and backend API are written in Dart:

```txt
my_project/
├── my_project_server/   # Dart backend (PostgreSQL ORM, auth, Redis, cron, WebSockets)
├── my_project_client/   # Auto-generated type-safe Dart client SDK
└── my_project_flutter/  # Flutter app calling `await client.products.list()`
```

Serverpod example endpoint (`my_project_server/lib/src/endpoints/product_endpoint.dart`):

```dart
class ProductEndpoint extends Endpoint {
  Future<List<Product>> getFeatured(Session session) async {
    return await Product.db.find(
      session,
      where: (t) => t.isFeatured.equals(true),
      limit: 20,
    );
  }
}
```

Calling it from Flutter with full autocomplete and zero manual JSON boilerplate:

```dart
final featured = await client.product.getFeatured();
```

---

# 6. Appwrite & PocketBase Awareness

- **Appwrite**: Self-hosted or cloud open-source BaaS with Auth, Databases, Storage, Functions, and Realtime Dart SDK.
- **PocketBase**: Single-binary Go backend with embedded SQLite, Admin UI, Auth, and real-time subscriptions (`pocketbase` Dart package) — great for small-to-medium apps.

---

# 7. Common Mistakes & Best Practices

1. **Shipping Firebase/Supabase without Security Rules / RLS**: Anyone with your public app config could read/delete your database. Always enforce `request.auth.uid` / `auth.uid()` server-side.
2. **Putting secret keys (Stripe secret, OpenAI key, Admin SDK) inside Flutter**: Never embed server secrets in client apps; put them in Cloud Functions, Edge Functions, or your custom backend.
3. **Fetching entire collections without `.limit()`**: Always paginate queries.

---

# 8. Practice Tasks

1. Connect Firebase Auth + Firestore with a security rule allowing users to edit only their own profile document.
2. Set up FCM push notifications and print the device token + handle `onMessageOpenedApp`.
3. Build a paginated Supabase or REST API feed using cursor/range pagination.
4. Explore Serverpod (`serverpod create my_app`) to see shared Dart models across client and server.

<details>
<summary>View Sample Solution (Task 1 & 3 — Firestore Rule + Supabase RLS & Pagination)</summary>

```javascript
// Firestore Security Rule: user owns only their profile document
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

```sql
-- Supabase PostgreSQL RLS: user sees only their own orders
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own orders" ON orders
  FOR ALL USING (auth.uid() = user_id);
```

</details>

---

# 8A. Quick Check & Interview Questions

<details>
<summary>1. Why are Firebase API keys visible inside firebase_options.dart safe, whereas OpenAI/Stripe keys are NOT?</summary>

`firebase_options.dart` only identifies which Firebase project your app talks to; actual data access is protected by Firebase Auth + Security Rules (and App Check). By contrast, an OpenAI or Stripe *secret* key grants direct billing/admin privileges with zero user-level authorization checks.

</details>

<details>
<summary>2. Why upload large files via pre-signed URLs instead of sending them through your backend API?</summary>

Uploading directly from Flutter to S3/GCS avoids tying up your API server's RAM, bandwidth, and request timeouts, while scaling horizontally via cloud object storage.

</details>

<details>
<summary>3. When would you pick Supabase over Firebase Firestore?</summary>

Pick Supabase when your app needs relational joins, foreign keys, complex SQL aggregations, `pgvector` semantic search, or easy migration out of a vendor onto standard PostgreSQL.

</details>

---

# 9. Quick Revision & Final Summary

```txt
Firebase   → rapid mobile backend + Auth + Firestore + FCM + Functions
Supabase   → PostgreSQL + Row-Level Security + Realtime + Edge Functions
Custom API → full control + pre-signed S3 uploads + standardized JSON envelopes
Serverpod  → full-stack Dart with auto-generated type-safe Flutter client
Security   → NEVER put secret keys in Flutter; enforce rules/RLS on server
```

---

⬅️ [Previous: Module 31](../31-Local_Storage_and_Offline_Sync/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 33](../33-Architecture_and_Monorepos/Readme.md) ➡️
