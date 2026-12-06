import 'package:flutter/foundation.dart';

import '../models/todo_model.dart';
import '../models/todo_status.dart';
import '../service/hive_helper.dart';

/// Session 31 — Controller (brain between UI and HiveHelper).
class TodoController extends ChangeNotifier {
  List<TodoModel> todos = [];
  TodoStatus? filter;
  bool isLoading = false;
  String? errorMessage;

  List<TodoModel> get visibleTodos {
    final current = filter;
    if (current == null) return todos;
    return todos.where((t) => t.status == current).toList();
  }

  int countByStatus(TodoStatus status) =>
      todos.where((t) => t.status == status).length;

  int get doneCount => countByStatus(TodoStatus.done);

  Future<void> loadTodos({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
    }
    try {
      todos = await HiveHelper.getTodoModels();
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(TodoStatus? status) {
    filter = status;
    notifyListeners();
  }

  /// User enters title + status. Id is created by Hive.
  Future<void> addTodo(
    String title, {
    TodoStatus status = TodoStatus.pending,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    try {
      final todo = TodoModel(title: trimmed, status: status);
      await HiveHelper.addTodo(todo.toMap());
      _revealAfterStatusChange(status);
      await loadTodos(silent: true);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> changeStatus(TodoModel todo, TodoStatus status) async {
    final id = todo.id;
    if (id == null) return;
    try {
      final updated = todo.copyWith(status: status);
      await HiveHelper.updateTodo(id, updated.toMap());
      _revealAfterStatusChange(status);
      await loadTodos(silent: true);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleTodo(TodoModel todo) async {
    final next = todo.status == TodoStatus.done
        ? TodoStatus.pending
        : TodoStatus.done;
    await changeStatus(todo, next);
  }

  Future<void> deleteTodo(TodoModel todo) async {
    final id = todo.id;
    if (id == null) return;
    try {
      await HiveHelper.deleteTodo(id);
      await loadTodos(silent: true);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Keep the updated task visible (jump to All if filter would hide it).
  void _revealAfterStatusChange(TodoStatus newStatus) {
    if (filter != null && filter != newStatus) {
      filter = null;
    }
  }
}
