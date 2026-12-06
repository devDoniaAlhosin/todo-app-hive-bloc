/// Todo model — Session 31 lecture style.
///
/// [id] is NOT entered by the user. It stays null until Hive assigns a key
/// after [HiveHelper.addTodo] (box.add). That solves the "id is null" case.
class TodoModel {
  /// Hive box key. Null before the todo is saved.
  final int? id;
  final String title;
  final bool isCompleted;

  const TodoModel({
    this.id,
    required this.title,
    this.isCompleted = false,
  });

  /// What we store in Hive (no id field — key is the id).
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  /// Rebuild from Hive: map data + box key as id.
  factory TodoModel.fromMap(int key, Map<dynamic, dynamic> map) {
    return TodoModel(
      id: key,
      title: map['title']?.toString() ?? '',
      isCompleted: map['isCompleted'] == true,
    );
  }

  TodoModel copyWith({
    int? id,
    String? title,
    bool? isCompleted,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
