/// A single to-do item (immutable: change it with copyWith).
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
  });

  final String id;
  final String title;
  final String description;
  final bool isDone;

  Todo copyWith({String? title, String? description, bool? isDone}) => Todo(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        isDone: isDone ?? this.isDone,
      );

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        isDone: json['isDone'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'isDone': isDone,
      };
}
