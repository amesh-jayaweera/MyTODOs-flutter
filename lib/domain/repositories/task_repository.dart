import '../models/priority.dart';
import '../models/task.dart';
import '../models/task_filter.dart';
import '../models/task_sort.dart';

abstract class TaskRepository {
  Stream<List<Task>> observeTasks({
    String? query,
    required TaskFilter filter,
    Priority? priority,
    required TaskSort sort,
  });

  Stream<Task?> getTaskById(int taskId);

  Future<int> addTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> deleteTask(int taskId);

  Future<void> toggleComplete(int taskId, bool completed);

  Future<void> markAllComplete();

  Future<void> clearCompleted();
}
