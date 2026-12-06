import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/todo_model.dart';
import '../models/todo_page.dart';
import '../models/todo_status.dart';

/// Friendly API / network failure for the UI.
class ApiException implements Exception {
  final String message;
  final bool isNetwork;

  const ApiException(this.message, {this.isNetwork = false});

  @override
  String toString() => message;
}

/// Session 33 / Week 17 — API Service layer.
/// Real API: [DummyJSON Todos](https://dummyjson.com/docs/todos)
class ApiHelper {
  static const String baseUrl = 'https://dummyjson.com';
  /// Show 4 todos per page, then page controls.
  static const int pageSize = 4;
  static const Duration timeout = Duration(seconds: 12);

  static final http.Client _client = http.Client();

  /// Read with pagination — `GET /todos?limit=&skip=`
  static Future<TodoPage> getTodos({
    int limit = pageSize,
    int skip = 0,
  }) async {
    final uri = Uri.parse('$baseUrl/todos').replace(
      queryParameters: {
        'limit': '$limit',
        'skip': '$skip',
      },
    );
    final response = await _send(() => _client.get(uri));
    _ensureOk(response, 'Failed to load todos');

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = body['todos'] as List<dynamic>? ?? [];
    final todos = list
        .map((item) => TodoModel.fromApi(Map<String, dynamic>.from(item as Map)))
        .toList();

    return TodoPage(
      todos: todos,
      total: body['total'] is int
          ? body['total'] as int
          : int.tryParse('${body['total']}') ?? todos.length,
      skip: body['skip'] is int
          ? body['skip'] as int
          : int.tryParse('${body['skip']}') ?? skip,
      limit: body['limit'] is int
          ? body['limit'] as int
          : int.tryParse('${body['limit']}') ?? limit,
    );
  }

  /// Create — `POST /todos/add`
  static Future<TodoModel> addTodo({
    required String title,
    TodoStatus status = TodoStatus.pending,
  }) async {
    final uri = Uri.parse('$baseUrl/todos/add');
    final response = await _send(
      () => _client.post(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'todo': title,
          'completed': status == TodoStatus.done,
          'userId': 1,
        }),
      ),
    );
    _ensureOk(response, 'Failed to add todo');
    final map = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    return TodoModel.fromApi(map).copyWith(status: status);
  }

  /// Update — `PUT /todos/{id}`
  static Future<TodoModel> updateTodo(TodoModel todo) async {
    final id = todo.id;
    if (id == null) {
      throw const ApiException('Cannot update a todo without an id');
    }
    final uri = Uri.parse('$baseUrl/todos/$id');
    final response = await _send(
      () => _client.put(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'todo': todo.title,
          'completed': todo.status == TodoStatus.done,
        }),
      ),
    );
    _ensureOk(response, 'Failed to update todo');
    final map = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    return TodoModel.fromApi(map).copyWith(status: todo.status);
  }

  /// Delete — `DELETE /todos/{id}`
  static Future<void> deleteTodo(int id) async {
    final uri = Uri.parse('$baseUrl/todos/$id');
    final response = await _send(() => _client.delete(uri));
    _ensureOk(response, 'Failed to delete todo');
  }

  static Future<http.Response> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request().timeout(timeout);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Check Wi‑Fi or mobile data and try again.',
        isNetwork: true,
      );
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
        isNetwork: true,
      );
    } on http.ClientException catch (e) {
      final raw = e.message.toLowerCase();
      if (raw.contains('failed host lookup') ||
          raw.contains('network is unreachable') ||
          raw.contains('connection')) {
        throw const ApiException(
          'No internet connection. Check Wi‑Fi or mobile data and try again.',
          isNetwork: true,
        );
      }
      throw ApiException('Network error: ${e.message}', isNetwork: true);
    } on FormatException {
      throw const ApiException('Got an invalid response from the server.');
    }
  }

  static void _ensureOk(http.Response response, String action) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('$action (${response.statusCode})');
    }
  }
}
