import 'todo_status.dart';

/// Todo model — Session 33 maps API JSON ↔ app model.
/// [id] is never entered by the user; the API assigns it.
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

  /// JSONPlaceholder shape: `{ id, title, completed, userId }`
  factory TodoModel.fromApi(Map<String, dynamic> json) {
    final completed = json['completed'] == true;
    return TodoModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      title: json['title']?.toString() ?? '',
      status: completed ? TodoStatus.done : TodoStatus.pending,
    );
  }

  Map<String, dynamic> toApiBody() {
    return {
      'title': title,
      'completed': status == TodoStatus.done,
      'userId': 1,
    };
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
