import 'dart:async';

import 'models.dart';

/// Repository abstraction following Dependency Inversion & ISP (Module 12).
abstract interface class TaskRepository {
  List<TaskItem> getAll();
  TaskItem? findById(String id);
  void save(TaskItem item);
  Stream<List<TaskItem>> watchAll();
}

/// Deterministic in-memory repository emitting changes over a broadcast [Stream].
class InMemoryTaskRepository implements TaskRepository {
  final Map<String, TaskItem> _store = {};
  final StreamController<List<TaskItem>> _changes =
      StreamController<List<TaskItem>>.broadcast();

  @override
  List<TaskItem> getAll() => List.unmodifiable(_store.values);

  @override
  TaskItem? findById(String id) => _store[id];

  @override
  void save(TaskItem item) {
    _store[item.id] = item;
    _changes.add(getAll());
  }

  @override
  Stream<List<TaskItem>> watchAll() => _changes.stream;

  Future<void> dispose() => _changes.close();
}
