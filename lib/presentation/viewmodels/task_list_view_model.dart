import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/priority.dart';
import '../../domain/models/task.dart';
import '../../domain/models/task_filter.dart';
import '../../domain/models/task_sort.dart';
import '../../domain/repositories/task_repository.dart';

sealed class TaskListEvent {
  const TaskListEvent();
}

final class TaskListShowUndoDelete extends TaskListEvent {
  const TaskListShowUndoDelete(this.task);

  final Task task;
}

final class TaskListShowMessage extends TaskListEvent {
  const TaskListShowMessage(this.message);

  final String message;
}

class TaskListViewModel extends ChangeNotifier {
  TaskListViewModel(this._repository) {
    _subscribe();
  }

  final TaskRepository _repository;
  StreamSubscription<List<Task>>? _tasksSub;

  final StreamController<TaskListEvent> _events = StreamController<TaskListEvent>.broadcast();
  Stream<TaskListEvent> get events => _events.stream;

  String searchQuery = '';
  TaskFilter filter = TaskFilter.ALL;
  Priority? priorityFilter;
  TaskSort sort = TaskSort.NEWEST;

  List<Task> tasks = [];
  bool isEmpty = false;

  void _subscribe() {
    _tasksSub?.cancel();
    _tasksSub = _repository
        .observeTasks(
          query: searchQuery.isEmpty ? null : searchQuery,
          filter: filter,
          priority: priorityFilter,
          sort: sort,
        )
        .listen((list) {
      tasks = list;
      isEmpty = list.isEmpty;
      notifyListeners();
    });
  }

  void updateSearch(String query) {
    searchQuery = query;
    _subscribe();
    notifyListeners();
  }

  void updateFilter(TaskFilter value) {
    filter = value;
    _subscribe();
    notifyListeners();
  }

  void updatePriority(Priority? value) {
    priorityFilter = value;
    _subscribe();
    notifyListeners();
  }

  void updateSort(TaskSort value) {
    sort = value;
    _subscribe();
    notifyListeners();
  }

  Future<void> toggleTaskComplete(Task task, bool completed) async {
    await _repository.toggleComplete(task.id, completed);
  }

  Future<void> deleteTask(Task task) async {
    await _repository.deleteTask(task.id);
    _events.add(TaskListShowUndoDelete(task));
  }

  Future<void> undoDelete(Task task) async {
    await _repository.addTask(task);
  }

  Future<void> markAllComplete() async {
    await _repository.markAllComplete();
    _events.add(const TaskListShowMessage('All tasks marked complete'));
  }

  Future<void> clearCompleted() async {
    await _repository.clearCompleted();
    _events.add(const TaskListShowMessage('Completed tasks cleared'));
  }

  @override
  void dispose() {
    _tasksSub?.cancel();
    unawaited(_events.close());
    super.dispose();
  }
}
