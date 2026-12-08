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

```mermaid
sequenceDiagram
    participant UI as Notes Screen (StreamBuilder)
    participant Repo as Repository
    participant DB as Drift / SQLite (Local)
    participant API as Remote REST API
    UI->>Repo: watchNotes()
    Repo->>DB: SELECT * FROM notes (stream)
    DB-->>UI: Immediate cached notes (0ms)
    Note over Repo,API: Background Sync
    Repo->>API: GET /notes + Flush pending_sync queue
    API-->>Repo: 200 OK [updated notes]
    Repo->>DB: upsert notes in batch()
    DB-->>UI: Stream auto-emits fresh rows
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

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `db.watchAllTodos()` | Returns a reactive `Stream` that emits automatically whenever SQLite rows insert, update, or delete |
| `insertAllOnConflictUpdate` | Upserts server items atomically inside one SQLite transaction (`batch`) for high speed |
| Empty `catch (_)` | Keeps local cached UI intact when offline instead of crashing or clearing visible notes |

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

<details>
<summary>View Sample Solution (Task 1 & 2 — SecureStorage + Drift Migration)</summary>

```dart
// Task 1: Token Storage Wrapper
class TokenVault {
  final _storage = const FlutterSecureStorage();
  Future<void> saveJwt(String token) => _storage.write(key: 'jwt', value: token);
  Future<String?> readJwt() => _storage.read(key: 'jwt');
  Future<void> clear() => _storage.delete(key: 'jwt');
}

// Task 2: Drift Migration Strategy
@override
int get schemaVersion => 2;

@override
MigrationStrategy get migration => MigrationStrategy(
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      await m.addColumn(notes, notes.isPinned);
    }
  },
);
```

</details>

---

# 11A. Quick Check & Interview Questions

<details>
<summary>1. Why must JWT tokens NEVER be stored in SharedPreferences?</summary>

`SharedPreferences` stores data in plain XML (Android) or `.plist` (iOS) files that can be read on rooted/jailbroken devices or via unencrypted backups. `flutter_secure_storage` encrypts values using Android Keystore and iOS Keychain.

</details>

<details>
<summary>2. What is the difference between getTemporaryDirectory() and getApplicationDocumentsDirectory()?</summary>

The OS can delete files inside `getTemporaryDirectory()` at any time when device storage runs low (ideal for disposable image caches). `getApplicationDocumentsDirectory()` persists user-created files and databases until the app is uninstalled.

</details>

<details>
<summary>3. How do you handle offline edits that conflict with server updates?</summary>

Store mutations in an outbox (`pending_sync` table) with client timestamps or version numbers (`etag`/`updatedAt`), send them in FIFO order when connectivity returns, and apply a clear conflict rule (server-wins, last-write-wins, or prompt user merge).

</details>

---

# 12. Quick Revision & Final Summary

```txt
shared_preferences     → small non-sensitive settings
flutter_secure_storage → encrypted auth tokens & secrets
drift                  → type-safe reactive SQLite database
path_provider          → safe Documents / Temp file paths
Offline-first          → read local DB stream first, sync API in background
```

---

⬅️ [Previous: Module 30](../30-Networking_and_APIs/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 32](../32-Backend_Integration_Firebase_Supabase_Custom/Readme.md) ➡️
