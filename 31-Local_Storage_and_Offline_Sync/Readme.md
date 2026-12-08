# Local Storage, Caching & Offline-First Architecture

## Topics Covered

```txt
Choosing the right local storage tool
shared_preferences (simple key-value settings)
flutter_secure_storage (encrypted tokens & secrets)
drift (type-safe reactive SQLite ORM)
sqflite (raw SQLite queries)
hive_ce / isar / objectbox (NoSQL local databases)
path_provider & dart:io (local files & cache directories)
Offline-first sync & caching strategies
Common mistakes & practice tasks
```

---

# 1. Introduction

Apps frequently need to store data on the device—for user preferences, authentication tokens, offline product catalogs, or cached API responses. Picking the right storage engine prevents security leaks and performance bottlenecks.

---

# 2. Storage Comparison Guide

| Storage Type | Best For | Encrypted? | Reactive Streams? |
| --- | --- | --- | --- |
| `shared_preferences` | Small flags (theme, onboarding seen, locale) | No (plain XML/plist) | No |
| `flutter_secure_storage` | JWT tokens, refresh tokens, PINs, API keys | **Yes** (Keystore/Keychain) | No |
| `drift` (SQLite) | Relational data, complex queries, joins, offline sync | Optional (SQLCipher) | **Yes** |
| `sqflite` | Direct SQL queries without codegen | Optional | No |
| `hive_ce` / `isar` / `objectbox` | Fast NoSQL object storage | Optional | Yes |
| `path_provider` + `File` | Downloaded PDFs, images, audio, logs | OS sandbox | No |

---

# 3. `shared_preferences` (Simple Key-Value Settings)

```bash
flutter pub add shared_preferences
```

> [!WARNING]
> Never store passwords, JWT tokens, or credit card details in `SharedPreferences`—it is stored unencrypted on the device.

```dart
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferencesAsync();
    await prefs.setBool('is_dark_mode', isDark);
  }

  Future<bool> isDarkMode() async {
    final prefs = await SharedPreferencesAsync();
    return await prefs.getBool('is_dark_mode') ?? false;
  }
}
```

---

# 4. `flutter_secure_storage` (Sensitive Tokens & Secrets)

Uses **EncryptedSharedPreferences / Android Keystore** on Android and **iOS Keychain** on Apple devices:

```bash
flutter pub add flutter_secure_storage
```

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyAccessToken = 'access_token';

  Future<void> saveToken(String token) =>
      _storage.write(key: _keyAccessToken, value: token);

  Future<String?> readToken() =>
      _storage.read(key: _keyAccessToken);

  Future<void> clearAll() => _storage.deleteAll();
}
```

---

# 5. Reactive SQLite with `drift` (Recommended for Structured Offline Data)

`drift` compiles SQL/Dart table definitions into type-safe queries and gives you **`watch()` streams** that automatically update your Flutter UI whenever a row changes.

```bash
flutter pub add drift drift_flutter path_provider
flutter pub add --dev drift_dev build_runner
```

## 5.1 Define Table & Database

```dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Todos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Todos])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'app_db'));

  @override
  int get schemaVersion => 1;

  // Reactive stream: UI auto-updates on insert/update/delete!
  Stream<List<Todo>> watchAllTodos() => select(todos).watch();

  Future<int> addTodo(String title) =>
      into(todos).insert(TodosCompanion.insert(title: title));

  Future<void> toggleTodo(Todo todo) => update(todos).replace(
        todo.copyWith(completed: !todo.completed),
      );
}
```

## 5.2 Connect `drift` Stream to Flutter UI

```dart
StreamBuilder<List<Todo>>(
  stream: db.watchAllTodos(),
  builder: (context, snapshot) {
    final items = snapshot.data ?? [];
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (_, i) => CheckboxListTile(
        title: Text(items[i].title),
        value: items[i].completed,
        onChanged: (_) => db.toggleTodo(items[i]),
      ),
    );
  },
)
```

---

# 6. `sqflite` (Direct SQLite Without Codegen)

```dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openAppDb() async {
  final dbPath = await getDatabasesPath();
  return openDatabase(
    join(dbPath, 'notes.db'),
    version: 1,
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE notes(id INTEGER PRIMARY KEY AUTOINCREMENT, body TEXT)',
      );
    },
  );
}
```

---

# 7. NoSQL Local Storage (`hive_ce` / `isar` / `objectbox`)

NoSQL boxes store Dart objects directly without SQL tables and are very fast for key-value caches or offline feeds:

```dart
// Example using hive_ce:
final box = await Hive.openBox<String>('api_cache');
await box.put('products_json', rawJsonString);
final cached = box.get('products_json');
```

---

# 8. File System & `path_provider`

`path_provider` locates platform-approved directories:

| Directory Getter | Purpose | OS May Clear? |
| --- | --- | --- |
| `getApplicationDocumentsDirectory()` | User-created files, databases | No |
| `getTemporaryDirectory()` | Disposable cache (thumbnails, temp PDFs) | **Yes** |
| `getApplicationSupportDirectory()` | App config/internal files hidden from user | No |

```dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<File> saveReceiptFile(String content) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/receipt.txt');
  return file.writeAsString(content);
}
```

---

# 9. Offline-First Sync Strategy

A reliable offline-first repository follows **Stale-While-Revalidate** + **Pending Mutation Queue**:

```txt
1. UI asks Repository for data
2. Repository immediately emits cached rows from Drift/SQLite (0ms load)
3. Repository fetches latest data from API in background
4. Repository updates local DB -> Drift stream auto-refreshes UI
5. Offline edits go into a `pending_sync` table and flush when connectivity returns
```

```dart
class ProductRepository {
  ProductRepository(this.db, this.api);
  final AppDatabase db;
  final ApiClient api;

  Stream<List<Todo>> watchTodos() => db.watchAllTodos();

  Future<void> syncFromServer() async {
    try {
      final remoteItems = await api.fetchTodos();
      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(db.todos, remoteItems);
      });
    } catch (_) {
      // Offline: UI still displays cached local rows seamlessly
    }
  }
}
```

---

# 10. Common Mistakes & Best Practices

1. **Storing auth tokens in `SharedPreferences`**: Always use `flutter_secure_storage`.
2. **Storing large lists as one giant JSON string in `SharedPreferences`**: Use `drift`, `sqflite`, or `hive_ce`.
3. **Forgetting database migrations (`onUpgrade` / `MigrationStrategy`)**: Increment `schemaVersion` and write `ALTER TABLE` / `m.addColumn(...)` before shipping updates, or existing users will crash.

---

# 11. Practice Tasks

1. Store and read an auth token using `flutter_secure_storage`.
2. Create a `drift` database with a `Notes` table and bind `watchAllNotes()` to a `StreamBuilder`.
3. Implement a repository that returns local cached data immediately and syncs from an API in the background.

---

# 12. Quick Revision & Final Summary

```txt
shared_preferences     → small non-sensitive settings
flutter_secure_storage → encrypted auth tokens & secrets
drift                  → type-safe reactive SQLite database
path_provider          → safe Documents / Temp file paths
Offline-first          → read local DB stream first, sync API in background
```
