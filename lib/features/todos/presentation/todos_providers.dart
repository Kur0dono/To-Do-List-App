import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';

/// Opened before the app starts and supplied in main() with overrideWithValue.
final todoRepositoryProvider = Provider<TodoRepository>(
  (ref) => throw UnimplementedError('Override todoRepositoryProvider'),
);

/// All to-dos, newest first. Saved to the device after every change.
class TodosNotifier extends Notifier<List<Todo>> {
  late int _nextId;

  @override
  List<Todo> build() {
    final repo = ref.watch(todoRepositoryProvider);
    listenSelf((_, todos) => repo.save(todos));
    final todos = repo.load();
    _nextId = todos.fold(0, (n, t) => max(n, int.parse(t.id) + 1));
    return todos;
  }

  void add(String title, String description) => state = [
        Todo(
          id: '${_nextId++}',
          title: title.trim(),
          description: description.trim(),
        ),
        ...state,
      ];

  void edit(String id, String title, String description) => _update(
      id,
      (t) => t.copyWith(title: title.trim(), description: description.trim()));

  void toggle(String id) => _update(id, (t) => t.copyWith(isDone: !t.isDone));

  /// Removes a to-do and returns it with its position, so it can be restored.
  (int, Todo) remove(String id) {
    final index = state.indexWhere((t) => t.id == id);
    final todo = state[index];
    state = [...state]..removeAt(index);
    return (index, todo);
  }

  /// Undo for [remove]: puts the to-do back where it was.
  void restore(int index, Todo todo) =>
      state = [...state]..insert(min(index, state.length), todo);

  void _update(String id, Todo Function(Todo) change) => state = [
        for (final t in state)
          if (t.id == id) change(t) else t,
      ];
}

final todosProvider =
    NotifierProvider<TodosNotifier, List<Todo>>(TodosNotifier.new);

/// One to-do by id, or null if there is none (for example a stale link).
final todoProvider = Provider.family<Todo?, String>(
  (ref, id) => ref.watch(todosProvider).where((t) => t.id == id).firstOrNull,
);
