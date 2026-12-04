
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance =
      DatabaseHelper._internal();

  static const _dbName = 'todo_app.db';
  static const _dbVersion = 2;

  Database? _database;

  Future<Database> get database async =>
      _database ??= await _open();

  Future<Database> _open() async {
    final path = p.join(
      await getDatabasesPath(),
      _dbName,
    );

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) =>
          db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await _createV1(db);

    if (version >= 2) {
      await _migrateV2(db);
    }
  }

  Future<void> _onUpgrade(
    Database db,
    int oldV,
    int newV,
  ) async {
    debugPrint('Migrasi database v$oldV -> v$newV');

    if (oldV < 2) {
      await _migrateV2(db);
    }
  }

  Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        priority INTEGER NOT NULL DEFAULT 1,
        due_date TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id)
          REFERENCES categories(id)
          ON DELETE CASCADE
      )
    ''');

    final batch = db.batch();

    for (final (name, color) in [
      ('Kuliah', '#3F51B5'),
      ('Kerja', '#00897B'),
      ('Pribadi', '#F57C00'),
    ]) {
      batch.insert('categories', {
        'name': name,
        'color_hex': color,
      });
    }

    await batch.commit(noResult: true);
  }

  Future<void> _migrateV2(Database db) async {
    await db.execute(
      'CREATE INDEX idx_tasks_category ON tasks(category_id)',
    );

    await db.execute(
      'CREATE INDEX idx_tasks_due ON tasks(due_date)',
    );
  }
}
