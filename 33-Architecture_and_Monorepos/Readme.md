# Architecture, Clean Code, Code Generation & Monorepos

## Topics Covered

```txt
Feature-first vs Layer-first folder architecture
Clean Architecture & MVVM & Repository pattern
Dependency Injection (get_it & injectable)
Typed error handling (Result / Failure sealed classes)
Code generation (build_runner, freezed, envied)
Monorepos & Dart Workspaces / Melos
Creating & publishing packages to pub.dev
Common mistakes & practice tasks
```

---

# 1. Introduction

As an app grows past 5–10 screens, putting API calls inside widgets creates tangled spaghetti code. Clean architecture separates **UI**, **State/Presentation**, **Business/Domain logic**, and **Data sources** so each layer is testable and easy to maintain.

---

# 2. Feature-First vs Layer-First Structure

## Layer-First (Fine for Small Apps)

```txt
lib/
├── models/
├── screens/
└── services/
```

## Feature-First (Recommended for Medium & Large Apps)

Each feature owns its `data`, `domain`, and `presentation` folders:

```txt
lib/
├── core/
│   ├── network/dio_client.dart
│   ├── theme/app_theme.dart
│   └── router/app_router.dart
└── features/
    ├── auth/
    │   ├── data/auth_repository_impl.dart
    │   ├── domain/auth_repository.dart
    │   └── presentation/login_screen.dart
    └── products/
        ├── data/
        ├── domain/
        └── presentation/
```

---

# 3. Repository Pattern & Typed `Result<T>` Error Handling

Instead of throwing raw exceptions directly into widgets, return a `sealed class Result<T>` from repositories:

```dart
sealed class AppFailure {
  final String message;
  const AppFailure(this.message);
}
class NetworkFailure extends AppFailure {
  const NetworkFailure() : super('No internet connection');
}
class ServerFailure extends AppFailure {
  const ServerFailure(super.message);
}

sealed class Result<T> {
  const Result();
}
class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}
class Failure<T> extends Result<T> {
  final AppFailure error;
  const Failure(this.error);
}
```

Repository implementation:

```dart
abstract class ProductRepository {
  Future<Result<List<String>>> fetchProducts();
}

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<Result<List<String>>> fetchProducts() async {
    try {
      final response = await _dio.get('/products');
      final list = List<String>.from(response.data as List);
      return Success(list);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError) {
        return const Failure(NetworkFailure());
      }
      return Failure(ServerFailure(e.message ?? 'Unknown error'));
    }
  }
}
```

---

# 4. Dependency Injection (`get_it` & `injectable`)

Dependency Injection (DI) lets you register services/repositories once and inject mocks easily during unit tests:

```bash
flutter pub add get_it
```

```dart
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Singleton: created once and shared app-wide
  getIt.registerLazySingleton<Dio>(() => Dio(BaseOptions(baseUrl: 'https://api.example.com')));
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt<Dio>()),
  );

  // Factory: creates a fresh instance every time it is requested
  // getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<AuthRepository>()));
}
```

With `injectable` + `build_runner`, annotations like `@lazySingleton` and `@injectable` auto-generate `setupDependencies()`.

---

# 5. Code Generation (`build_runner`, `freezed`, `envied`)

```bash
# One-time build
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs
```

Common codegen packages:
- **`freezed`**: Immutable data classes, unions, `copyWith`.
- **`json_serializable`**: Type-safe `fromJson`/`toJson`.
- **`drift_dev`**: Type-safe SQL queries.
- **`riverpod_generator`**: Clean `@riverpod` provider definitions.
- **`envied`**: Obfuscated environment variables generated from `.env`.

---

# 6. Monorepos, Dart Workspaces & Packages (`pub.dev`)

Large teams split shared UI kits, network clients, and feature modules into separate local packages inside one Git repository:

```txt
my_monorepo/
├── pubspec.yaml          # Root Dart workspace (resolution: workspace)
├── packages/
│   ├── core_ui/          # Shared Theme, Buttons, Design Tokens
│   └── core_network/     # Shared Dio client & interceptors
└── apps/
    ├── customer_app/
    └── rider_app/
```

Dart 3.5+ supports **Pub Workspaces** natively in root `pubspec.yaml`:

```yaml
name: my_workspace
environment:
  sdk: ^3.6.0
workspace:
  - packages/core_ui
  - packages/core_network
  - apps/customer_app
  - apps/rider_app
```

For multi-package scripts (`melos test`, `melos analyze`), teams use **Melos** (`dart pub global activate melos`).

---

# 7. Creating & Publishing a Package (`flutter create --template=package`)

```bash
flutter create --template=package my_awesome_widget
dart pub publish --dry-run   # Validates README, CHANGELOG, LICENSE, and analysis
dart pub publish             # Publishes to pub.dev
```

---

# 8. Common Mistakes & Best Practices

1. **Importing `Dio` or `FirebaseFirestore` directly inside `StatelessWidget` / `StatefulWidget`**: Keep network/DB calls inside `data/` repositories so you can swap APIs or mock tests effortlessly.
2. **Tightly coupling features to each other**: Features should communicate via shared `core/` interfaces or router navigation.
3. **Editing `*.g.dart` or `*.freezed.dart` manually**: Always re-run `build_runner` instead.

---

# 9. Practice Tasks

1. Refactor a single-file screen into `data/`, `domain/`, and `presentation/` folders.
2. Implement `sealed class Result<T>` and handle `Success` / `Failure` in UI with a `switch` expression.
3. Register a repository with `get_it` and swap it with a fake repository in a unit test.

---

# 10. Quick Revision & Final Summary

```txt
Feature-first  → organize folders by feature (auth, products, cart)
Repository     → hides API/DB details behind clean interfaces
Result<T>      → forces exhaustive success/error handling
get_it         → decouples object creation from widgets
Pub Workspaces → share core_ui & core_network across multiple apps
```
