import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/todo_model.dart';
import '../models/todo_status.dart';

/// Session 33 / Week 17 — API Service layer.
/// Only this class talks to the network. UI never calls HTTP directly.
///
/// Real API: [JSONPlaceholder Todos](https://jsonplaceholder.typicode.com/todos)
class ApiHelper {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const int fetchLimit = 30;

  static final http.Client _client = http.Client();

  /// Read — GET real todos from the API.
  static Future<List<TodoModel>> getTodos() async {
    final uri = Uri.parse('$baseUrl/todos').replace(
      queryParameters: {'_limit': '$fetchLimit'},
    );
    final response = await _client.get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to load todos (${response.statusCode})');
    }
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => TodoModel.fromApi(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  /// Create — POST a new todo. Id comes from the API response (not the user).
  static Future<TodoModel> addTodo({
    required String title,
    TodoStatus status = TodoStatus.pending,
  }) async {
    final uri = Uri.parse('$baseUrl/todos');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'title': title,
        'completed': status == TodoStatus.done,
        'userId': 1,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to add todo (${response.statusCode})');
    }
    final map = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    // Keep the status the user picked (API only has completed bool).
    return TodoModel.fromApi(map).copyWith(status: status);
  }

  /// Update — PATCH title / completed on the API.
  static Future<TodoModel> updateTodo(TodoModel todo) async {
    final id = todo.id;
    if (id == null) {
      throw Exception('Cannot update a todo without an id');
    }
    final uri = Uri.parse('$baseUrl/todos/$id');
    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'title': todo.title,
        'completed': todo.status == TodoStatus.done,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to update todo (${response.statusCode})');
    }
    final map = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    return TodoModel.fromApi(map).copyWith(status: todo.status);
  }

  /// Delete — DELETE todo by id.
  static Future<void> deleteTodo(int id) async {
    final uri = Uri.parse('$baseUrl/todos/$id');
    final response = await _client.delete(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to delete todo (${response.statusCode})');
    }
  }
}
