import 'package:flutter/material.dart';

import 'controllers/todo_controller.dart';
import 'screens/todo_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Session 33: load real todos from the API via the controller → ApiHelper.
  final controller = TodoController();
  await controller.loadTodos();

  runApp(MyApp(controller: controller));
}

class MyApp extends StatelessWidget {
  final TodoController controller;

  const MyApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focus Todos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: TodoScreen(controller: controller),
    );
  }
}
