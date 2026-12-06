import 'package:flutter/foundation.dart';

import '../models/todo_model.dart';
import '../models/todo_status.dart';
import '../service/api_helper.dart';

/// Session 33 — Controller (brain between UI and ApiHelper).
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
      todos = await ApiHelper.getTodos();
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

  /// User enters title + status. Id comes from the API response.
  Future<void> addTodo(
    String title, {
    TodoStatus status = TodoStatus.pending,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    try {
      final created = await ApiHelper.addTodo(title: trimmed, status: status);
      todos = [created, ...todos];
      _revealAfterStatusChange(status);
      errorMessage = null;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> changeStatus(TodoModel todo, TodoStatus status) async {
    final id = todo.id;
    if (id == null) return;
    try {
      final updated = await ApiHelper.updateTodo(todo.copyWith(status: status));
      todos = todos.map((t) => t.id == id ? updated : t).toList();
      _revealAfterStatusChange(status);
      errorMessage = null;
      notifyListeners();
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
      await ApiHelper.deleteTodo(id);
      todos = todos.where((t) => t.id != id).toList();
      errorMessage = null;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _revealAfterStatusChange(TodoStatus newStatus) {
    if (filter != null && filter != newStatus) {
      filter = null;
    }
  }
}
