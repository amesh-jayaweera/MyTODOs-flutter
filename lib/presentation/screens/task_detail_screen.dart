import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_utils.dart';
import '../viewmodels/task_detail_view_model.dart';
import '../widgets/priority_badge.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({
    super.key,
    required this.onNavigateBack,
    required this.onEditTask,
    required this.onDeleted,
  });

  final VoidCallback onNavigateBack;
  final void Function(int taskId) onEditTask;
  final VoidCallback onDeleted;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  StreamSubscription<TaskDetailEvent>? _eventsSub;

  @override
  void initState() {
    super.initState();
    _eventsSub = context.read<TaskDetailViewModel>().events.listen((event) {
      if (!mounted) return;
      if (event == TaskDetailEvent.deleted) {
        widget.onDeleted();
      }
    });
  }

  @override
  void dispose() {
    unawaited(_eventsSub?.cancel());
    super.dispose();
  }

  Future<void> _confirmDelete(TaskDetailViewModel vm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await vm.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskDetailViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final task = vm.task;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'nav_back_button',
          onPressed: widget.onNavigateBack,
        ),
        actions: [
          if (task != null) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'edit_task_button',
              onPressed: () => widget.onEditTask(task.id),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'delete_task_button',
              onPressed: () => _confirmDelete(vm),
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Builder(
          builder: (context) {
            if (task == null) {
              return Text(vm.isLoading ? 'Loading...' : 'Task not found');
            }

            final due = formatTaskDate(task.dueDate);

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(task.title, style: textTheme.titleLarge),
                  if (task.description != null && task.description!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(task.description!, style: textTheme.bodyLarge),
                    ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              PriorityBadge(priority: task.priority),
                              const SizedBox(width: 8),
                              Expanded(child: Text(due != null ? 'Due $due' : 'No due date')),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(task.completed ? 'Completed' : 'Active'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Created ${formatTaskDateTime(task.createdAt)}'),
                          const SizedBox(height: 4),
                          Text('Updated ${formatTaskDateTime(task.updatedAt)}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async => vm.toggleCompleted(),
                    icon: const Icon(Icons.task_alt),
                    label: Text(task.completed ? 'Mark as active' : 'Mark as complete'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
