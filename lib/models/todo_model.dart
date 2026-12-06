import 'todo_status.dart';

/// Todo model — Session 31 lecture style (Map ↔ Hive).
/// [id] is never entered by the user; Hive assigns it on save.
class TodoModel {
  final int? id;
  final String title;
  final TodoStatus status;

  const TodoModel({
    this.id,
    required this.title,
    this.status = TodoStatus.pending,
  });

  bool get isCompleted => status == TodoStatus.done;

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'status': status.storageValue,
      'isCompleted': isCompleted,
    };
  }

  factory TodoModel.fromMap(int key, Map<dynamic, dynamic> map) {
    final isCompleted = map['isCompleted'] == true;
    return TodoModel(
      id: key,
      title: map['title']?.toString() ?? '',
      status: TodoStatusX.fromStorage(
        map['status'],
        isCompleted: isCompleted,
      ),
    );
  }

  TodoModel copyWith({
    int? id,
    String? title,
    TodoStatus? status,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
    );
  }
}
