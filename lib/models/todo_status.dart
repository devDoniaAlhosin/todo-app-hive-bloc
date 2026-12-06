enum TodoStatus {
  pending,
  inProgress,
  done,
}

extension TodoStatusX on TodoStatus {
  String get label => switch (this) {
        TodoStatus.pending => 'Pending',
        TodoStatus.inProgress => 'In Progress',
        TodoStatus.done => 'Done',
      };

  String get storageValue => name;

  static TodoStatus fromStorage(Object? value, {bool isCompleted = false}) {
    if (value is String) {
      return TodoStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => isCompleted ? TodoStatus.done : TodoStatus.pending,
      );
    }
    return isCompleted ? TodoStatus.done : TodoStatus.pending;
  }
}
