import 'todo_model.dart';

/// One page from DummyJSON: `{ todos, total, skip, limit }`
class TodoPage {
  final List<TodoModel> todos;
  final int total;
  final int skip;
  final int limit;

  const TodoPage({
    required this.todos,
    required this.total,
    required this.skip,
    required this.limit,
  });

  bool get hasMore => skip + todos.length < total;
}
