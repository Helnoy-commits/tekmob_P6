import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            content TEXT,
            latitude TEXT,
            longitude TEXT,
            image_path TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await initDb();
    return await db.insert('notes', note);
  }

  static Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await initDb();
    return await db.query('notes', orderBy: 'id DESC');
  }
}