import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/domain/models.dart';
import 'package:todo_app/features/todos/presentation/todos_providers.dart';
import 'package:todo_app/main.dart';

void main() {
  test('notifier: newest on top, toggle, edit, remove and restore', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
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
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));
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
  });
}
