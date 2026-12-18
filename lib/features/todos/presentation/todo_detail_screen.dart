import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import 'todos_providers.dart';
import 'widgets/todo_form_sheet.dart';

/// Opened with /todos/:id when a to-do is tapped on the Home screen.
class TodoDetailScreen extends ConsumerWidget {
  const TodoDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todo = ref.watch(todoProvider(id));
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('To-do details'),
        actions: [
          if (todo != null)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showTodoForm(context, todo: todo),
            ),
        ],
      ),
      body: todo == null
          ? const Center(child: Text('To-do not found.'))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                Hero(
                  tag: 'todo-$id',
                  // Material gives the title a text style while it flies.
                  child: Material(
                    type: MaterialType.transparency,
                    child: Text(
                      todo.title,
                      style: theme.headlineSmall?.copyWith(
                        decoration:
                            todo.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  todo.isDone ? 'Completed' : 'Not completed',
                  style: theme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.l),
                Text(
                  todo.description.isEmpty
                      ? 'No description.'
                      : todo.description,
                  style: theme.bodyLarge,
                ),
              ],
            ),
    );
  }
}
