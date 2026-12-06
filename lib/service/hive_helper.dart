import 'package:hive_flutter/hive_flutter.dart';

import '../models/todo_model.dart';

/// Session 31 — Model Helper / Service layer.
/// Only this class talks to Hive (NoSQL). UI never opens the box directly.
class HiveHelper {
  static const String boxName = 'lecture31_todos';

  static late Box box;

  static Future<void> init() async {
    await Hive.initFlutter();
    box = Hive.isBoxOpen(boxName)
        ? Hive.box(boxName)
        : await Hive.openBox(boxName);
  }

  /// Create — user does NOT send an id.
  /// [box.add] auto-generates an int key → that becomes the todo id.
  static Future<int> addTodo(Map<String, dynamic> todo) async {
    final key = await box.add(todo);
    return key;
  }

  /// Read — attach each Hive key as `id` so the list is never id-null after load.
  static Future<List<Map<String, dynamic>>> getTodos() async {
    final result = <Map<String, dynamic>>[];
    for (final key in box.keys) {
      final currentTodo = box.get(key);
      if (currentTodo is! Map) continue;
      final map = Map<String, dynamic>.from(currentTodo);
      map['id'] = key; // solve null id: Hive key is the id
      result.add(map);
    }
    return result;
  }

  /// Convenience: typed models for the controller.
  static Future<List<TodoModel>> getTodoModels() async {
    final maps = await getTodos();
    return maps
        .map(
          (m) => TodoModel.fromMap(
            m['id'] as int,
            m,
          ),
        )
        .toList();
  }

  /// Update
  static Future<void> updateTodo(int id, Map<String, dynamic> data) async {
    await box.put(id, data);
  }

  /// Delete
  static Future<void> deleteTodo(int id) async {
    await box.delete(id);
  }
}
