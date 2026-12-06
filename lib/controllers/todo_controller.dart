import 'package:flutter/foundation.dart';

import '../models/todo_model.dart';
import '../service/hive_helper.dart';

/// Session 31 — Controller (brain between UI and HiveHelper).
/// UI calls controller methods; controller calls the service helper only.
class TodoController extends ChangeNotifier {
  List<TodoModel> todos = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadTodos() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      todos = await HiveHelper.getTodoModels();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// User only provides [title]. Id is created by Hive (not by the user).
  Future<void> addTodo(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    try {
      await HiveHelper.addTodo({
        'title': trimmed,
        'isCompleted': false,
      });
      await loadTodos();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleTodo(TodoModel todo) async {
    final id = todo.id;
    if (id == null) return; // cannot update before Hive assigned a key
    try {
      await HiveHelper.updateTodo(id, {
        'title': todo.title,
        'isCompleted': !todo.isCompleted,
      });
      await loadTodos();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTodo(TodoModel todo) async {
    final id = todo.id;
    if (id == null) return;
    try {
      await HiveHelper.deleteTodo(id);
      await loadTodos();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  int get doneCount => todos.where((t) => t.isCompleted).length;
}
