import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../domain/models.dart';
import '../todos_providers.dart';

/// Opens the add form, or the edit form when [todo] is given.
Future<void> showTodoForm(BuildContext context, {Todo? todo}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true, // lets the sheet rise above the keyboard
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TodoFormSheet(todo: todo),
    );

class TodoFormSheet extends ConsumerStatefulWidget {
  const TodoFormSheet({super.key, this.todo});

  final Todo? todo;

  @override
  ConsumerState<TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends ConsumerState<TodoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.todo?.title);
  late final _description =
      TextEditingController(text: widget.todo?.description);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final todos = ref.read(todosProvider.notifier);
    final todo = widget.todo;
    if (todo == null) {
      todos.add(_title.text, _description.text);
    } else {
      todos.edit(todo.id, _title.text, _description.text);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.m, 0, AppSpacing.m,
          AppSpacing.m + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.todo == null ? 'New to-do' : 'Edit to-do',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.m),
            TextFormField(
              controller: _title,
              autofocus: true,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: AppSpacing.m),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
