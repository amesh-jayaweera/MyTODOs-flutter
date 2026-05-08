import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/priority.dart';
import '../../domain/models/task.dart';
import '../../domain/models/task_filter.dart';
import '../../core/utils/date_utils.dart';
import '../viewmodels/task_list_view_model.dart';
import '../widgets/priority_badge.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
    required this.onAddTask,
    required this.onTaskSelected,
  });

  final VoidCallback onAddTask;
  final void Function(int taskId) onTaskSelected;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  StreamSubscription<TaskListEvent>? _eventsSub;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final vm = context.read<TaskListViewModel>();
    _searchController = TextEditingController(text: vm.searchQuery);

    _eventsSub = vm.events.listen((event) {
      if (!mounted) return;
      switch (event) {
        case TaskListShowUndoDelete(:final task):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Task deleted'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => context.read<TaskListViewModel>().undoDelete(task),
              ),
            ),
          );
        case TaskListShowMessage(:final message):
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_eventsSub?.cancel());
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskListViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todos'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onAddTask,
        tooltip: 'fab_add_task',
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              onChanged: vm.updateSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: vm.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'search_clear_button',
                        onPressed: () {
                          _searchController.clear();
                          vm.updateSearch('');
                        },
                      )
                    : null,
                hintText: 'Search tasks',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            _FilterRow(
              title: 'Status',
              selected: vm.filter,
              onSelected: vm.updateFilter,
            ),
            const SizedBox(height: 8),
            _PriorityFilterRow(
              selected: vm.priorityFilter,
              onSelected: vm.updatePriority,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: vm.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      itemCount: vm.tasks.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = vm.tasks[index];
                        return Dismissible(
                          key: ValueKey(task.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (direction) async {
                            if (direction == DismissDirection.endToStart) {
                              await vm.deleteTask(task);
                              return true;
                            }
                            return false;
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.delete, color: scheme.onErrorContainer),
                          ),
                          child: _TaskCard(
                            task: task,
                            textTheme: textTheme,
                            scheme: scheme,
                            onToggleComplete: (v) => vm.toggleTaskComplete(task, v),
                            onOpen: () => widget.onTaskSelected(task.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.title,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final TaskFilter selected;
  final ValueChanged<TaskFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: selected == TaskFilter.ALL,
              showCheckmark: false,
              onSelected: (_) => onSelected(TaskFilter.ALL),
            ),
            FilterChip(
              label: const Text('Active'),
              selected: selected == TaskFilter.ACTIVE,
              showCheckmark: false,
              onSelected: (_) => onSelected(TaskFilter.ACTIVE),
            ),
            FilterChip(
              label: const Text('Completed'),
              selected: selected == TaskFilter.COMPLETED,
              showCheckmark: false,
              onSelected: (_) => onSelected(TaskFilter.COMPLETED),
            ),
          ],
        ),
      ],
    );
  }
}

class _PriorityFilterRow extends StatelessWidget {
  const _PriorityFilterRow({
    required this.selected,
    required this.onSelected,
  });

  final Priority? selected;
  final ValueChanged<Priority?> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Priority', style: textTheme.titleMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: selected == null,
              showCheckmark: false,
              onSelected: (_) => onSelected(null),
            ),
            FilterChip(
              label: const Text('Low'),
              selected: selected == Priority.LOW,
              showCheckmark: false,
              onSelected: (_) => onSelected(Priority.LOW),
            ),
            FilterChip(
              label: const Text('Med'),
              selected: selected == Priority.MED,
              showCheckmark: false,
              onSelected: (_) => onSelected(Priority.MED),
            ),
            FilterChip(
              label: const Text('High'),
              selected: selected == Priority.HIGH,
              showCheckmark: false,
              onSelected: (_) => onSelected(Priority.HIGH),
            ),
          ],
        ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.textTheme,
    required this.scheme,
    required this.onToggleComplete,
    required this.onOpen,
  });

  final Task task;
  final TextTheme textTheme;
  final ColorScheme scheme;
  final ValueChanged<bool> onToggleComplete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final dueText = formatTaskDate(task.dueDate);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.completed,
                onChanged: (v) {
                  if (v != null) onToggleComplete(v);
                },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: textTheme.titleMedium?.copyWith(
                        decoration: task.completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (task.description != null && task.description!.trim().isNotEmpty)
                      Text(
                        task.description!,
                        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        PriorityBadge(priority: task.priority),
                        if (dueText != null)
                          Text('Due $dueText', style: textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('No tasks yet', style: textTheme.titleMedium),
          Text('Add your first task to get started', style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
