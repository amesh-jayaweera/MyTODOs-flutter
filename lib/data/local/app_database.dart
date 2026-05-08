import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openTaskDatabase() async {
  final databasesPath = await getDatabasesPath();
  final dbPath = join(databasesPath, 'my_todos.db');
  return openDatabase(
    dbPath,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  dueDate INTEGER,
  priority TEXT NOT NULL,
  completed INTEGER NOT NULL,
  createdAt INTEGER NOT NULL,
  updatedAt INTEGER NOT NULL
)
''');
    },
  );
}
