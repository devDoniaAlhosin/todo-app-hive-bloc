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
  String? actionMessage;

  int total = 0;
  int currentPage = 1;

  int get pageSize => ApiHelper.pageSize;

  int get totalPages {
    if (total <= 0) return 1;
    return (total / pageSize).ceil();
  }

  bool get canGoPrevious => currentPage > 1;
  bool get canGoNext => currentPage < totalPages;

  /// Pagination bar only when there is more than one page.
  bool get showPagination => total > pageSize;

  bool get hasNetworkError =>
      errorMessage != null && errorMessage!.toLowerCase().contains('internet');

  List<TodoModel> get visibleTodos {
    final current = filter;
    if (current == null) return todos;
    return todos.where((t) => t.status == current).toList();
  }

  int countByStatus(TodoStatus status) =>
      todos.where((t) => t.status == status).length;

  int get doneCount => countByStatus(TodoStatus.done);

  /// Load a specific page (1-based). Default = page 1 / refresh.
  /// Non-silent loads clear the list so the UI can show skeletons.
  Future<void> loadTodos({int? page, bool silent = false}) async {
    if (isLoading) return;
    final targetPage = page ?? 1;
    if (!silent) {
      isLoading = true;
      todos = [];
      errorMessage = null;
      actionMessage = null;
      notifyListeners();
    }
    try {
      final result = await ApiHelper.getTodos(
        limit: pageSize,
        skip: (targetPage - 1) * pageSize,
      );
      todos = result.todos;
      total = result.total;
      currentPage = targetPage;

      if (todos.isEmpty && total > 0 && currentPage > totalPages) {
        currentPage = totalPages;
        isLoading = false;
        await loadTodos(page: currentPage, silent: true);
        return;
      }
      errorMessage = null;
    } catch (e) {
      if (todos.isEmpty) {
        errorMessage = e.toString();
      } else {
        actionMessage = e.toString();
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> nextPage() async {
    if (!canGoNext || isLoading) return;
    await loadTodos(page: currentPage + 1);
  }

  Future<void> previousPage() async {
    if (!canGoPrevious || isLoading) return;
    await loadTodos(page: currentPage - 1);
  }

  void clearActionMessage() {
    actionMessage = null;
  }

  void setFilter(TodoStatus? status) {
    filter = status;
    notifyListeners();
  }

  Future<void> addTodo(
    String title, {
    TodoStatus status = TodoStatus.pending,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    try {
      final created = await ApiHelper.addTodo(title: trimmed, status: status);
      _revealAfterStatusChange(status);
      await loadTodos(page: 1, silent: true);
      // DummyJSON may not persist POST — keep the created item visible on page 1.
      if (!todos.any((t) => t.id == created.id)) {
        todos = [created, ...todos].take(pageSize).toList();
        notifyListeners();
      }
      actionMessage = null;
    } catch (e) {
      actionMessage = e.toString();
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
      actionMessage = null;
      notifyListeners();
    } catch (e) {
      actionMessage = e.toString();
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
      actionMessage = null;
      await loadTodos(page: currentPage, silent: true);
      if (todos.isEmpty && canGoPrevious) {
        await loadTodos(page: currentPage - 1, silent: true);
      }
    } catch (e) {
      actionMessage = e.toString();
      notifyListeners();
    }
  }

  void _revealAfterStatusChange(TodoStatus newStatus) {
    if (filter != null && filter != newStatus) {
      filter = null;
    }
  }
}
