# Networking, Real-Time Streams & API Integration

## Topics Covered

```txt
FutureBuilder & StreamBuilder
http package (GET, POST, PUT, DELETE, headers)
dio package (BaseOptions, Interceptors, Auth Refresh, Retry, CancelToken, Multipart)
JSON serialization (manual fromJson/toJson, json_serializable, freezed)
GraphQL in Flutter (graphql_flutter)
WebSockets & Server-Sent Events (real-time chat & live prices)
gRPC awareness
Error handling & pagination patterns
Common mistakes & practice tasks
```

---

# 1. Introduction

Almost every production Flutter app fetches data from a backend over HTTP/REST, GraphQL, or WebSockets. Understanding both **how to make requests safely** and **how to connect async responses cleanly to the UI** is essential.

---

# 2. `FutureBuilder` & `StreamBuilder`

## 2.1 `FutureBuilder` (One-Time Async Result)

`FutureBuilder` listens to a `Future` and rebuilds based on `ConnectionState` and `snapshot.hasData` / `snapshot.hasError`.

> [!IMPORTANT]
> Never create the `Future` directly inside `build()` (e.g. `FutureBuilder(future: api.fetchUsers())`), because every `setState()` or parent rebuild will fire a brand-new HTTP request! Always store the `Future` in `initState()`.

```dart
class UsersFutureScreen extends StatefulWidget {
  const UsersFutureScreen({super.key});

  @override
  State<UsersFutureScreen> createState() => _UsersFutureScreenState();
}

class _UsersFutureScreenState extends State<UsersFutureScreen> {
  late final Future<List<String>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = fetchUsers(); // Created once!
  }

  Future<List<String>> fetchUsers() async {
    await Future.delayed(const Duration(seconds: 1));
    return ['Javid', 'Rahul', 'Priya'];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final users = snapshot.data ?? [];
        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (_, i) => ListTile(title: Text(users[i])),
        );
      },
    );
  }
}
```

## 2.2 `StreamBuilder` (Continuous Async Events)

`StreamBuilder` listens to a `Stream<T>` and updates the UI whenever a new event arrives:

```dart
StreamBuilder<int>(
  stream: Stream.periodic(const Duration(seconds: 1), (n) => n + 1),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return const Text('Waiting for ticks...');
    return Text('Live tick: ${snapshot.data}', style: const TextStyle(fontSize: 24));
  },
)
```

---

# 3. `http` Package Basics

```bash
flutter pub add http
```

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> createOrder(String item, double price) async {
  final uri = Uri.parse('https://api.example.com/orders');
  final response = await http
      .post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_TOKEN',
        },
        body: jsonEncode({'item': item, 'price': price}),
      )
      .timeout(const Duration(seconds: 10));

  if (response.statusCode >= 200 && response.statusCode < 300) {
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
  throw Exception('HTTP ${response.statusCode}: ${response.body}');
}
```

---

# 4. Production HTTP Client with `dio`

`dio` adds `BaseOptions`, request/response interceptors, automatic JSON decoding, request cancellation, timeouts, and easy multipart uploads.

```bash
flutter pub add dio
```

## 4.1 `Dio` Instance & Auth/Logging Interceptor

```dart
import 'package:dio/dio.dart';

class ApiClient {
  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.example.com/v1',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer $accessToken';
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              error.requestOptions.headers['Authorization'] = 'Bearer $accessToken';
              final retryResponse = await dio.fetch(error.requestOptions);
              return handler.resolve(retryResponse);
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  late final Dio dio;
  String accessToken = '';

  Future<bool> _refreshToken() async => true; // Call /auth/refresh here
}
```

## 4.2 Multipart File Upload & Progress

```dart
Future<void> uploadAvatar(Dio dio, String filePath) async {
  final formData = FormData.fromMap({
    'avatar': await MultipartFile.fromFile(filePath, filename: 'avatar.jpg'),
  });

  await dio.post(
    '/profile/avatar',
    data: formData,
    onSendProgress: (sent, total) {
      final percent = (sent / total * 100).round();
      debugPrint('Upload progress: $percent%');
    },
  );
}
```

## 4.3 Cancelling Outdated Requests (`CancelToken`)

When typing in a search box, cancel the previous in-flight search request before starting a new one:

```dart
CancelToken? _searchCancelToken;

Future<void> searchProducts(Dio dio, String query) async {
  _searchCancelToken?.cancel('Superseded by newer search');
  _searchCancelToken = CancelToken();

  try {
    final res = await dio.get(
      '/products',
      queryParameters: {'q': query},
      cancelToken: _searchCancelToken,
    );
    debugPrint('Results: ${res.data}');
  } on DioException catch (e) {
    if (CancelToken.isCancel(e)) {
      debugPrint('Cancelled previous request');
    }
  }
}
```

---

# 5. JSON Serialization (`fromJson`, `json_serializable`, `freezed`)

## 5.1 Manual Model Class

```dart
class Product {
  final int id;
  final String name;
  final double price;

  const Product({required this.id, required this.name, required this.price});

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price};
}
```

## 5.2 Code Generation with `json_serializable` & `freezed`

For large apps, `freezed` + `json_serializable` generate `fromJson`, `toJson`, `copyWith`, `==`, and `hashCode`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
abstract class ProductDto with _$ProductDto {
  const factory ProductDto({
    required int id,
    required String name,
    @JsonKey(name: 'unit_price') required double unitPrice,
  }) = _ProductDto;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);
}
```

Run code generation:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

# 6. GraphQL in Flutter (`graphql_flutter`)

GraphQL lets the client request **exact fields** in a single query instead of multiple REST endpoints:

```dart
const String getUserQuery = r'''
  query GetUser($id: ID!) {
    user(id: $id) {
      id
      name
      email
    }
  }
''';

Query(
  options: QueryOptions(
    document: gql(getUserQuery),
    variables: const {'id': '123'},
  ),
  builder: (result, {fetchMore, refetch}) {
    if (result.isLoading) return const CircularProgressIndicator();
    if (result.hasException) return Text(result.exception.toString());
    return Text(result.data?['user']['name'] ?? '');
  },
)
```

---

# 7. WebSockets (Real-Time Chat & Live Updates)

```bash
flutter pub add web_socket_channel
```

```dart
import 'package:web_socket_channel/web_socket_channel.dart';

class LivePriceWidget extends StatefulWidget {
  const LivePriceWidget({super.key});

  @override
  State<LivePriceWidget> createState() => _LivePriceWidgetState();
}

class _LivePriceWidgetState extends State<LivePriceWidget> {
  late final WebSocketChannel _channel;

  @override
  void initState() {
    super.initState();
    _channel = WebSocketChannel.connect(Uri.parse('wss://echo.websocket.events'));
  }

  @override
  void dispose() {
    _channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _channel.stream,
      builder: (context, snapshot) => Text(snapshot.data?.toString() ?? 'Connecting...'),
    );
  }
}
```

---

# 8. gRPC Awareness

For high-throughput binary microservices, the `grpc` Dart package generates strongly typed client stubs directly from `.proto` files using HTTP/2 streaming, making payloads much smaller and faster than JSON REST APIs.

---

# 9. Common Mistakes & Best Practices

1. **Calling `fetchData()` inside `build()`**: Always store the `Future` in `initState()` or use Riverpod/Bloc.
2. **Not setting `connectTimeout` / `receiveTimeout`**: Requests hang indefinitely on poor mobile networks.
3. **Casting `json['price'] as double` when API returns integer `100`**: Always use `(json['price'] as num).toDouble()`.
4. **Never closing `WebSocketChannel.sink`**: Always close in `dispose()`.

---

# 10. Practice Tasks

1. Fetch a list of posts using `Dio` with a logging interceptor and display them in a `ListView.builder`.
2. Implement search-as-you-type with `CancelToken` and a 400ms debounce.
3. Build a `freezed` + `json_serializable` model and generate `.g.dart` / `.freezed.dart`.
4. Connect a `StreamBuilder` to a `WebSocketChannel` echo server to send and receive live messages.

---

# 11. Quick Revision & Final Summary

```txt
FutureBuilder  → one-time async Future UI (store Future in initState!)
StreamBuilder  → live Stream UI (WebSockets, Firebase, timers)
Dio            → interceptors, auth refresh, timeouts, CancelToken, multipart
freezed + json → immutable models + fromJson/toJson codegen
WebSockets     → persistent two-way real-time connection
```
