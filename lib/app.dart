import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'domain/repositories/task_repository.dart';
import 'presentation/screens/add_edit_task_screen.dart';
import 'presentation/screens/task_detail_screen.dart';
import 'presentation/screens/task_list_screen.dart';
import 'presentation/viewmodels/add_edit_task_view_model.dart';
import 'presentation/viewmodels/task_detail_view_model.dart';
import 'presentation/viewmodels/task_list_view_model.dart';

class MyTodosApp extends StatelessWidget {
  const MyTodosApp({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Todos',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: TaskListShell(repository: repository),
    );
  }
}

class TaskListShell extends StatelessWidget {
  const TaskListShell({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskListViewModel(repository),
      child: TaskListScreen(
        onAddTask: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (c) => ChangeNotifierProvider(
                create: (_) => AddEditTaskViewModel(repository),
                child: AddEditTaskScreen(onNavigateBack: () => Navigator.pop(c)),
              ),
            ),
          );
        },
        onTaskSelected: (taskId) {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (c) => ChangeNotifierProvider(
                create: (_) => TaskDetailViewModel(repository)..load(taskId),
                child: TaskDetailScreen(
                  onNavigateBack: () => Navigator.pop(c),
                  onEditTask: (id) {
                    Navigator.of(c).push<void>(
                      MaterialPageRoute<void>(
                        builder: (c2) => ChangeNotifierProvider(
                          create: (_) => AddEditTaskViewModel(repository)..load(id),
                          child: AddEditTaskScreen(onNavigateBack: () => Navigator.pop(c2)),
                        ),
                      ),
                    );
                  },
                  onDeleted: () => Navigator.pop(c),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
