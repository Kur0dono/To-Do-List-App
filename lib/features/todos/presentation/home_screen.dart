import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todos_providers.dart';
import 'widgets/todo_form_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _delete(BuildContext context, WidgetRef ref, Todo todo) {
    final todos = ref.read(todosProvider.notifier);
    final (index, removed) = todos.remove(todo.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Deleted "${removed.title}"'),
        persist: false, // snack bars with an action stay forever by default
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => todos.restore(index, removed),
        ),
      ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My to-dos')),
      body: todos.isEmpty
          ? const Center(child: Text('No to-dos yet. Tap Add to create one.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88), // clear the FAB
              itemCount: todos.length,
              itemBuilder: (context, i) {
                final t = todos[i];
                return Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: colors.errorContainer,
                    alignment: Alignment.centerRight,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                    child: Icon(Icons.delete_outline,
                        color: colors.onErrorContainer),
                  ),
                  onDismissed: (_) => _delete(context, ref, t),
                  child: ListTile(
                    leading: Checkbox(
                      value: t.isDone,
                      onChanged: (_) =>
                          ref.read(todosProvider.notifier).toggle(t.id),
                    ),
                    title: Hero(
                      tag: 'todo-${t.id}',
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: theme.textTheme.bodyLarge!.copyWith(
                          color: t.isDone ? colors.outline : colors.onSurface,
                          decoration: t.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        child: Text(t.title),
                      ),
                    ),
                    subtitle: t.description.isEmpty
                        ? null
                        : Text(
                            t.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    onTap: () => context.push('/todos/${t.id}'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTodoForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
