import 'priority.dart';

class Task {
  const Task({
    this.id = 0,
    required this.title,
    this.description,
    this.dueDate,
    this.priority = Priority.MED,
    this.completed = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String? description;
  final int? dueDate;
  final Priority priority;
  final bool completed;
  final int createdAt;
  final int updatedAt;

  Task copyWith({
    int? id,
    String? title,
    String? description,
    int? dueDate,
    Priority? priority,
    bool? completed,
    int? createdAt,
    int? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
