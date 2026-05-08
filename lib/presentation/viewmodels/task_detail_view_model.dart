import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/task.dart';
import '../../domain/repositories/task_repository.dart';

enum TaskDetailEvent { deleted }

class TaskDetailViewModel extends ChangeNotifier {
  TaskDetailViewModel(this._repository);

  final TaskRepository _repository;

  Task? task;
  bool isLoading = false;

  int? _loadedTaskId;
  StreamSubscription<Task?>? _sub;

  final StreamController<TaskDetailEvent> _events = StreamController<TaskDetailEvent>.broadcast();
  Stream<TaskDetailEvent> get events => _events.stream;

  void load(int taskId) {
    if (taskId <= 0 || _loadedTaskId == taskId) return;
    _loadedTaskId = taskId;
    isLoading = true;
    notifyListeners();

    _sub?.cancel();
    _sub = _repository.getTaskById(taskId).listen((value) {
      task = value;
      isLoading = false;
      notifyListeners();
    });
  }

  Future<void> toggleCompleted() async {
    final current = task;
    if (current == null) return;
    await _repository.toggleComplete(current.id, !current.completed);
  }

  Future<void> delete() async {
    final current = task;
    if (current == null) return;
    await _repository.deleteTask(current.id);
    _events.add(TaskDetailEvent.deleted);
  }

  @override
  void dispose() {
    _sub?.cancel();
    unawaited(_events.close());
    super.dispose();
  }
}
