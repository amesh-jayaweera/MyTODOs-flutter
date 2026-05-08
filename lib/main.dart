import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/task_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openTaskDatabase();
  final repository = TaskRepositoryImpl(db);
  runApp(MyTodosApp(repository: repository));
}
