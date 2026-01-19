import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('book_library.db');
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
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        publishedYear TEXT,
        coverId TEXT,
        isRead INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // Generate a unique ID for a book based on title and author
  String _generateBookId(String title, String author) {
    return '${title}_$author'.replaceAll(' ', '_').toLowerCase();
  }

  // Save or update book read status
  Future<void> saveBookStatus(String title, String author, bool isRead) async {
    final db = await database;
    final id = _generateBookId(title, author);

    await db.insert(
      'books',
      {
        'id': id,
        'title': title,
        'author': author,
        'isRead': isRead ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get book read status
  Future<bool> getBookStatus(String title, String author) async {
    final db = await database;
    final id = _generateBookId(title, author);

    final result = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return result.first['isRead'] == 1;
    }
    return false;
  }

  // Get all books with their read status
  Future<Map<String, bool>> getAllBookStatuses() async {
    final db = await database;
    final result = await db.query('books');

    final Map<String, bool> statuses = {};
    for (var row in result) {
      final id = row['id'] as String;
      final isRead = row['isRead'] == 1;
      statuses[id] = isRead;
    }
    return statuses;
  }

  // Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
