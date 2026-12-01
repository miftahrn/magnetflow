import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/download_item.dart';

class DatabaseService {
  static const _databaseName = 'magnetflow_lite.db';
  static const _databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE downloads (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            file_size INTEGER NOT NULL,
            progress REAL NOT NULL,
            status TEXT NOT NULL,
            speed INTEGER NOT NULL,
            source TEXT NOT NULL,
            created_at TEXT NOT NULL,
            completed_at TEXT
          )
        ''');
      },
    );
    return _database!;
  }

  Future<List<DownloadItem>> getDownloads() async {
    final rows = await (await database).query(
      'downloads',
      orderBy: 'created_at DESC',
    );
    return rows.map(DownloadItem.fromMap).toList();
  }

  Future<void> saveDownload(DownloadItem item) async {
    await (await database).insert(
      'downloads',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteDownload(String id) async {
    await (await database).delete(
      'downloads',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteCompleted() async {
    await (await database).delete(
      'downloads',
      where: 'status IN (?, ?, ?)',
      whereArgs: [
        DownloadStatus.completed.name,
        DownloadStatus.cancelled.name,
        DownloadStatus.failed.name,
      ],
    );
  }
}
