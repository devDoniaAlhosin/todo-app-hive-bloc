import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:w9_assign_2_s18_todo_app/controllers/todo_controller.dart';
import 'package:w9_assign_2_s18_todo_app/screens/todo_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Todo app shows Focus Todos title', (WidgetTester tester) async {
    final controller = TodoController();

    await tester.pumpWidget(
      MaterialApp(
        home: TodoScreen(controller: controller),
      ),
    );

    await tester.pump();

    expect(find.text('Focus Todos'), findsOneWidget);
    expect(find.text('No todos yet'), findsOneWidget);
  });
}
