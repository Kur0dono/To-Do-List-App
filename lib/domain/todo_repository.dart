import 'models.dart';

/// Where the to-do list is kept between app launches.
abstract interface class TodoRepository {
  List<Todo> load();
  Future<void> save(List<Todo> todos);
}
