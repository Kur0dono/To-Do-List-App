import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:todo_app/domain/models.dart';
import 'package:todo_app/features/todos/data/local_todo_repository.dart';
import 'package:todo_app/features/todos/presentation/todos_providers.dart';
import 'package:todo_app/main.dart';

/// A fresh app "launch": reads saved to-dos from (in-memory) device storage.
Future<ProviderContainer> launch() async {
  final repo = await LocalTodoRepository.open();
  final container = ProviderContainer(
      overrides: [todoRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty());

  test('to-dos survive closing and reopening the app', () async {
    final first = await launch();
    first.read(todosProvider.notifier)
      ..add('Old', 'saved earlier')
      ..add('New', '');
    first.read(todosProvider.notifier).toggle(first.read(todosProvider).last.id);
    await pumpEventQueue(); // let the async writes finish
    first.dispose();

    final second = await launch();
    final todos = second.read(todosProvider);
    expect(todos.map((t) => t.title), ['New', 'Old']);
    expect(todos.map((t) => t.isDone), [false, true]);
    expect(todos.last.description, 'saved earlier');

    // New ids after a restart don't clash with saved ones.
    second.read(todosProvider.notifier).add('Newest', '');
    expect(second.read(todosProvider).map((t) => t.id).toSet().length, 3);
  });

  test('notifier: newest on top, toggle, edit, remove and restore', () async {
    final container = await launch();
    final todos = container.read(todosProvider.notifier);
    List<Todo> list() => container.read(todosProvider);

    todos.add('First', '');
    todos.add('  Second  ', 'details');
    expect(list().map((t) => t.title), ['Second', 'First']);

    final firstId = list().last.id;
    todos.toggle(firstId);
    expect(list().map((t) => t.isDone), [false, true]);

    todos.edit(firstId, 'First!', 'now with notes');
    expect(list().last.title, 'First!');
    expect(list().last.isDone, isTrue);

    final (index, removed) = todos.remove(firstId);
    expect(list().map((t) => t.title), ['Second']);
    todos.restore(index, removed);
    expect(list().map((t) => t.title), ['Second', 'First!']);
  });

  testWidgets('add, mark done, delete with undo, then edit', (tester) async {
    final repo = await LocalTodoRepository.open();
    await tester.pumpWidget(ProviderScope(
      overrides: [todoRepositoryProvider.overrideWithValue(repo)],
      child: const TodoApp(),
    ));
    expect(find.text('No to-dos yet. Tap Add to create one.'), findsOneWidget);

    // Add: the title is required.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Title is required'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'), 'Buy milk');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Description (optional)'),
        'Two litres');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    // Mark done: the title is crossed out.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    final title = tester.widget<RichText>(find.descendant(
        of: find.text('Buy milk'), matching: find.byType(RichText)));
    expect(title.text.style?.decoration, TextDecoration.lineThrough);

    // Delete with a swipe, then Undo.
    await tester.drag(find.text('Buy milk'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    // Open details, then edit.
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Two litres'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'), 'Buy oat milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy oat milk'), findsOneWidget);

    // Back home: a delete without Undo sticks, and the snack bar goes away.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.drag(find.text('Buy oat milk'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(find.text('No to-dos yet. Tap Add to create one.'), findsOneWidget);
  });
}
