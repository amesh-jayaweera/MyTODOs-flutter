import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/priority.dart';
import '../../domain/models/task.dart';
import '../../domain/repositories/task_repository.dart';

class AddEditTaskViewModel extends ChangeNotifier {
  AddEditTaskViewModel(this._repository);

  final TaskRepository _repository;

  int? taskId;
  String title = '';
  String description = '';
  String dueDateInput = '';
  String? dueDateError;
  Priority priority = Priority.MED;
  bool completed = false;
  bool isLoading = false;
  bool isSaved = false;
  String? titleError;

  Task? _existing;
  int? _loadedTaskId;
  StreamSubscription<Task?>? _sub;

  void load(int taskId) {
    if (taskId <= 0 || _loadedTaskId == taskId) return;
    _loadedTaskId = taskId;
    isLoading = true;
    notifyListeners();

    _sub?.cancel();
    _sub = _repository.getTaskById(taskId).listen((task) {
      _existing = task;
      if (task != null) {
        this.taskId = task.id;
        title = task.title;
        description = task.description ?? '';
        dueDateInput = task.dueDate != null ? _formatIsoLocal(task.dueDate!) : '';
        priority = task.priority;
        completed = task.completed;
      }
      isLoading = false;
      notifyListeners();
    });
  }

  String _formatIsoLocal(int millis) {
    final d = DateTime.fromMillisecondsSinceEpoch(millis);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  void updateTitle(String value) {
    title = value;
    titleError = null;
    notifyListeners();
  }

  void updateDescription(String value) {
    description = value;
    notifyListeners();
  }

  void updateDueDate(String value) {
    dueDateInput = value;
    dueDateError = null;
    notifyListeners();
  }

  void updatePriority(Priority value) {
    priority = value;
    notifyListeners();
  }

  void updateCompleted(bool value) {
    completed = value;
    notifyListeners();
  }

  Future<void> saveTask() async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 120) {
      titleError = 'Title must be 1-120 characters';
      notifyListeners();
      return;
    }

    final parsed = _parseDueDate(dueDateInput.trim());
    if (parsed.error != null) {
      dueDateError = parsed.error;
      notifyListeners();
      return;
    }
    dueDateError = null;

    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = _existing;

    if (existing != null) {
      final task = Task(
        id: existing.id,
        title: trimmedTitle,
        description: description.trim().isEmpty ? null : description.trim(),
        dueDate: parsed.millis,
        priority: priority,
        completed: completed,
        createdAt: existing.createdAt,
        updatedAt: now,
      );
      await _repository.updateTask(task);
    } else {
      final task = Task(
        title: trimmedTitle,
        description: description.trim().isEmpty ? null : description.trim(),
        dueDate: parsed.millis,
        priority: priority,
        completed: completed,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.addTask(task);
    }

    isSaved = true;
    notifyListeners();
  }

  ({int? millis, String? error}) _parseDueDate(String input) {
    if (input.isEmpty) return (millis: null, error: null);
    final parts = input.split('-');
    if (parts.length != 3) return (millis: null, error: 'Use yyyy-MM-dd');
    try {
      final y = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final d = int.parse(parts[2]);
      final date = DateTime(y, m, d);
      return (millis: date.millisecondsSinceEpoch, error: null);
    } catch (_) {
      return (millis: null, error: 'Use yyyy-MM-dd');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
