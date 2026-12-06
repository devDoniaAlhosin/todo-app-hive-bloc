import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:w9_assign_2_s18_todo_app/controllers/todo_controller.dart';
import 'package:w9_assign_2_s18_todo_app/screens/todo_screen.dart';
import 'package:w9_assign_2_s18_todo_app/service/hive_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TodoController controller;

  setUp(() async {
    final tempDir = await Directory.systemTemp.createTemp('lecture31_hive_');
    Hive.init(tempDir.path);
    HiveHelper.box = await Hive.openBox(HiveHelper.boxName);
    controller = TodoController();
    await controller.loadTodos();
  });

  tearDown(() async {
    await HiveHelper.box.clear();
    await Hive.close();
  });

  testWidgets('Todo app shows Focus Todos title', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TodoScreen(controller: controller),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Focus Todos'), findsOneWidget);
    expect(find.text('No todos yet'), findsOneWidget);
  });
}
