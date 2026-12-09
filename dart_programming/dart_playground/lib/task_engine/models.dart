/// Immutable task model (Module 12).
class TaskItem {
  final String id;
  final String title;
  final bool done;

  const TaskItem({
    required this.id,
    required this.title,
    this.done = false,
  });

  TaskItem copyWith({String? title, bool? done}) => TaskItem(
        id: id,
        title: title ?? this.title,
        done: done ?? this.done,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          done == other.done;

  @override
  int get hashCode => Object.hash(id, title, done);

  @override
  String toString() => 'TaskItem(id: $id, title: $title, done: $done)';
}
