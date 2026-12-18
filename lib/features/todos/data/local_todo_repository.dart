import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';

/// Saves the to-do list on the device as one JSON string in shared_preferences.
class LocalTodoRepository implements TodoRepository {
  LocalTodoRepository(this._prefs);

  static const _key = 'todos';

  final SharedPreferencesWithCache _prefs;

  /// Reads storage once at startup, so [load] can then answer synchronously.
  static Future<LocalTodoRepository> open() async =>
      LocalTodoRepository(await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_key},
        ),
      ));

  @override
  List<Todo> load() {
    final json = _prefs.getString(_key);
    if (json == null) return const [];
    return [
      for (final item in jsonDecode(json) as List)
        Todo.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> save(List<Todo> todos) =>
      _prefs.setString(_key, jsonEncode([for (final t in todos) t.toJson()]));
}
