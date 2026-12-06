import 'package:flutter/material.dart';

import 'controllers/todo_controller.dart';
import 'screens/todo_screen.dart';
import 'service/hive_helper.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Session 31: init Hive + open box inside the helper/service layer.
  await HiveHelper.init();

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
      title: 'Focus Todos · Lecture 31',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: TodoScreen(controller: controller),
    );
  }
}
