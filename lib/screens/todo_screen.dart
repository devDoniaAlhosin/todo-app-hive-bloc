import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/todo_controller.dart';
import '../models/todo_model.dart';
import '../theme/app_colors.dart';

/// Session 31 — UI layer. Talks to [TodoController] only (never Hive).
class TodoScreen extends StatefulWidget {
  final TodoController controller;

  const TodoScreen({super.key, required this.controller});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  TodoController get controller => widget.controller;

  Future<void> _openAddDialog() async {
    final titleController = TextEditingController();
    String? errorText;

    final title = await showDialog<String>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'New task',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
              ),
              content: TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'What do you need to do?',
                  errorText: errorText,
                ),
                onSubmitted: (_) {
                  final value = titleController.text.trim();
                  if (value.isEmpty) {
                    setDialogState(() => errorText = 'Please enter a title');
                    return;
                  }
                  Navigator.of(context).pop(value);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final value = titleController.text.trim();
                    if (value.isEmpty) {
                      setDialogState(() => errorText = 'Please enter a title');
                      return;
                    }
                    Navigator.of(context).pop(value);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    if (title != null) {
      await controller.addTodo(title);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.ink,
                  AppColors.inkSoft,
                  AppColors.mistDeep,
                  AppColors.mist,
                ],
                stops: [0, 0.22, 0.45, 1],
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Focus Todos',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          controller.todos.isEmpty
                              ? 'Plan your day. Add your first task.'
                              : '${controller.doneCount} of ${controller.todos.length} completed',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lecture 31 · Model + Helper + Controller + Hive',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.55),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppColors.mist,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: _buildBody(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddDialog,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add task'),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (controller.isLoading && controller.todos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && controller.todos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            controller.errorMessage!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (controller.todos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.mistDeep,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.task_alt_rounded,
                  size: 36,
                  color: AppColors.coral,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No todos yet',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap + to capture your next task.\nId is auto-generated by Hive (not typed by you).',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.inkSoft,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      itemCount: controller.todos.length,
      itemBuilder: (context, index) {
        final todo = controller.todos[index];
        return _TodoCard(
          todo: todo,
          onToggle: () => controller.toggleTodo(todo),
          onDelete: () => controller.deleteTodo(todo),
        );
      },
    );
  }
}

class _TodoCard extends StatelessWidget {
  final TodoModel todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _TodoCard({
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          todo.title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            decoration:
                todo.isCompleted ? TextDecoration.lineThrough : null,
            color: todo.isCompleted ? AppColors.inkSoft : AppColors.ink,
          ),
        ),
        subtitle: Text(
          'id: ${todo.id}  ·  auto from Hive',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: AppColors.inkSoft,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          color: AppColors.coral,
          onPressed: onDelete,
        ),
      ),
    );
  }
}
