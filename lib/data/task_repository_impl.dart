import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../domain/models/priority.dart';
import '../domain/models/task.dart';
import '../domain/models/task_filter.dart';
import '../domain/models/task_sort.dart';
import '../domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._db);

  final Database _db;
  final StreamController<void> _updates = StreamController<void>.broadcast();

  void _notify() {
    if (!_updates.isClosed) {
      _updates.add(null);
    }
  }

  @override
  Future<int> addTask(Task task) async {
    final map = _toMap(task);
    final id = await _db.insert(
      'tasks',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _notify();
    return id;
  }

  @override
  Future<void> clearCompleted() async {
    await _db.delete('tasks', where: 'completed = ?', whereArgs: [1]);
    _notify();
  }

  @override
  Future<void> deleteTask(int taskId) async {
    await _db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
    _notify();
  }

  @override
  Stream<Task?> getTaskById(int taskId) async* {
    Future<Task?> read() async {
      final rows = await _db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
      if (rows.isEmpty) return null;
      return _fromRow(rows.first);
    }

    yield await read();
    await for (final _ in _updates.stream) {
      yield await read();
    }
  }

  @override
  Future<void> markAllComplete() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.rawUpdate(
      'UPDATE tasks SET completed = 1, updatedAt = ? WHERE completed = 0',
      [now],
    );
    _notify();
  }

  @override
  Stream<List<Task>> observeTasks({
    String? query,
    required TaskFilter filter,
    Priority? priority,
    required TaskSort sort,
  }) async* {
    Future<List<Task>> fetch() => _observeQuery(
          search: query,
          filter: filter,
          priority: priority,
          sort: sort,
        );

    yield await fetch();
    await for (final _ in _updates.stream) {
      yield await fetch();
    }
  }

  Future<List<Task>> _observeQuery({
    String? search,
    required TaskFilter filter,
    Priority? priority,
    required TaskSort sort,
  }) async {
    final priorityParam = priority?.name ?? 'ALL';
    final filterName = filter.name;
    final sortName = sort.name;

    const sql = '''
SELECT * FROM tasks
WHERE (
    ? IS NULL OR ? = ''
    OR title LIKE '%' || ? || '%'
    OR ifnull(description, '') LIKE '%' || ? || '%'
)
AND (
    ? = 'ALL'
    OR (? = 'ACTIVE' AND completed = 0)
    OR (? = 'COMPLETED' AND completed = 1)
)
AND (
    ? = 'ALL'
    OR priority = ?
)
ORDER BY
    CASE WHEN ? = 'NEWEST' THEN createdAt END DESC,
    CASE WHEN ? = 'DUE_DATE' THEN (dueDate IS NULL) END ASC,
    CASE WHEN ? = 'DUE_DATE' THEN dueDate END ASC,
    CASE WHEN ? = 'PRIORITY' THEN
        CASE priority
            WHEN 'HIGH' THEN 1
            WHEN 'MED' THEN 2
            WHEN 'LOW' THEN 3
        END
    END ASC,
    updatedAt DESC
''';

    final args = <Object?>[
      search,
      search,
      search,
      search,
      filterName,
      filterName,
      filterName,
      priorityParam,
      priorityParam,
      sortName,
      sortName,
      sortName,
      sortName,
    ];

    final rows = await _db.rawQuery(sql, args);
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> toggleComplete(int taskId, bool completed) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.update(
      'tasks',
      {'completed': completed ? 1 : 0, 'updatedAt': now},
      where: 'id = ?',
      whereArgs: [taskId],
    );
    _notify();
  }

  @override
  Future<void> updateTask(Task task) async {
    await _db.update(
      'tasks',
      _toMap(task),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    _notify();
  }

  Map<String, Object?> _toMap(Task task) {
    return {
      if (task.id != 0) 'id': task.id,
      'title': task.title,
      'description': task.description,
      'dueDate': task.dueDate,
      'priority': task.priority.name,
      'completed': task.completed ? 1 : 0,
      'createdAt': task.createdAt,
      'updatedAt': task.updatedAt,
    };
  }

  Task _fromRow(Map<String, Object?> row) {
    return Task(
      id: (row['id'] as num).toInt(),
      title: row['title']! as String,
      description: row['description'] as String?,
      dueDate: (row['dueDate'] as num?)?.toInt(),
      priority: Priority.values.byName(row['priority']! as String),
      completed: ((row['completed'] as num?)?.toInt() ?? 0) != 0,
      createdAt: (row['createdAt'] as num).toInt(),
      updatedAt: (row['updatedAt'] as num).toInt(),
    );
  }
}
