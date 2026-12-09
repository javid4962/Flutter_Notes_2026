import '../async_and_isolates.dart';
import 'models.dart';
import 'repository.dart';

/// Application service orchestrating task rules cleanly (Module 12).
class TaskService {
  TaskService(this._repo);

  final TaskRepository _repo;
  int _nextId = 1;

  Result<TaskItem> addTask(String rawTitle) {
    final title = rawTitle.trim();
    if (title.isEmpty) {
      return const Err('Task title cannot be empty');
    }
    final item = TaskItem(id: 'tsk_${_nextId++}', title: title);
    _repo.save(item);
    return Ok(item);
  }

  Result<TaskItem> toggleDone(String id) {
    final existing = _repo.findById(id);
    if (existing == null) {
      return Err('Task "$id" not found');
    }
    final updated = existing.copyWith(done: !existing.done);
    _repo.save(updated);
    return Ok(updated);
  }

  List<TaskItem> listSorted({bool incompleteFirst = true}) {
    final items = [..._repo.getAll()];
    if (incompleteFirst) {
      items.sort((a, b) => (a.done ? 1 : 0).compareTo(b.done ? 1 : 0));
    }
    return List.unmodifiable(items);
  }
}
