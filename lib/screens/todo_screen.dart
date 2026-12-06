import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/todo_controller.dart';
import '../models/todo_model.dart';
import '../models/todo_status.dart';
import '../theme/app_colors.dart';

class TodoScreen extends StatefulWidget {
  final TodoController controller;

  const TodoScreen({super.key, required this.controller});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  TodoController get controller => widget.controller;

  Future<void> _openAddDialog() async {
    final result = await showDialog<({String title, TodoStatus status})>(
      context: context,
      builder: (_) => const _AddTodoDialog(),
    );
    if (!mounted || result == null) return;
    await controller.addTodo(result.title, status: result.status);
  }

  Future<void> _pickStatus(TodoModel todo) async {
    final next = await showModalBottomSheet<TodoStatus>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  'Change status',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ...TodoStatus.values.map((status) {
                final selected = todo.status == status;
                return ListTile(
                  leading: Icon(
                    Icons.circle,
                    size: 14,
                    color: AppColors.statusColor(status),
                  ),
                  title: Text(
                    status.label,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_rounded, color: AppColors.coral)
                      : null,
                  onTap: () => Navigator.of(context).pop(status),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (next == null || next == todo.status) return;
    await controller.changeStatus(todo, next);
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
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterPill(
                            label: 'All',
                            count: controller.todos.length,
                            selected: controller.filter == null,
                            onTap: () => controller.setFilter(null),
                          ),
                          ...TodoStatus.values.map((status) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: _FilterPill(
                                label: status.label,
                                count: controller.countByStatus(status),
                                selected: controller.filter == status,
                                accent: AppColors.statusColor(status),
                                onTap: () => controller.setFilter(status),
                              ),
                            );
                          }),
                        ],
                      ),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Could not load todos',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.inkSoft,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => controller.loadTodos(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.todos.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.loadTodos(silent: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            _EmptyState(
              title: 'No todos yet',
              subtitle: 'Tap + to capture your next task.',
            ),
          ],
        ),
      );
    }

    final visible = controller.visibleTodos;
    if (visible.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.loadTodos(silent: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            _EmptyState(
              title: 'Nothing here',
              subtitle: 'No todos match this status filter.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.loadTodos(silent: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        itemCount: visible.length,
        itemBuilder: (context, index) {
          final todo = visible[index];
          return _TodoCard(
            key: ValueKey('${todo.id}-${todo.status}'),
            todo: todo,
            onToggle: () => controller.toggleTodo(todo),
            onDelete: () => controller.deleteTodo(todo),
            onStatusTap: () => _pickStatus(todo),
          );
        },
      ),
    );
  }
}

class _AddTodoDialog extends StatefulWidget {
  const _AddTodoDialog();

  @override
  State<_AddTodoDialog> createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<_AddTodoDialog> {
  final _titleController = TextEditingController();
  String? _errorText;
  TodoStatus _status = TodoStatus.pending;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _titleController.text.trim();
    if (value.isEmpty) {
      setState(() => _errorText = 'Please enter a title');
      return;
    }
    Navigator.of(context).pop((title: value, status: _status));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'New task',
        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'What do you need to do?',
              errorText: _errorText,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Text(
            'Status',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TodoStatus.values.map((status) {
              final selected = _status == status;
              return ChoiceChip(
                label: Text(status.label),
                selected: selected,
                selectedColor: AppColors.statusColor(status),
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.ink,
                ),
                onSelected: (_) => setState(() => _status = status),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color? accent;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? (accent ?? AppColors.coral) : Colors.white;
    final fg = selected ? Colors.white : AppColors.inkSoft;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: selected
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.65)),
          ),
          child: Text(
            '$label ($count)',
            style: GoogleFonts.plusJakartaSans(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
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
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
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
}

class _TodoCard extends StatelessWidget {
  final TodoModel todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onStatusTap;

  const _TodoCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onStatusTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.statusColor(todo.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: accent),
            Checkbox(
              value: todo.isCompleted,
              onChanged: (_) => onToggle(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 8, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: todo.isCompleted
                            ? AppColors.inkSoft
                            : AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: AppColors.statusBackground(todo.status),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        onTap: onStatusTap,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Text(
                            todo.status.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppColors.coral,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
