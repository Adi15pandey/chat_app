import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/message_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('chat_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        isSent INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertMessage(MessageModel message) async {
    final db = await database;
    return await db.insert('messages', message.toMap());
  }

  Future<List<MessageModel>> getAllMessages() async {
    final db = await database;
    final result = await db.query(
      'messages',
      orderBy: 'timestamp ASC',
    );
    return result.map((map) => MessageModel.fromMap(map)).toList();
  }

  Future<int> deleteAllMessages() async {
    final db = await database;
    return await db.delete('messages');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

