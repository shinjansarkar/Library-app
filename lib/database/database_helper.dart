import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/book.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('library.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Initialize FFI for desktop platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getApplicationDocumentsDirectory();
    final path = p.join(dbPath.path, 'LibManagerPro', filePath);
    
    // Ensure the parent directory exists
    final file = File(path);
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        writer TEXT NOT NULL,
        category TEXT NOT NULL,
        cost_price REAL NOT NULL,
        selling_price REAL,
        stock INTEGER NOT NULL,
        date_added TEXT NOT NULL,
        description TEXT,
        cover_color_index INTEGER NOT NULL DEFAULT 0,
        cover_image_path TEXT
      )
    ''');

    // Add some premium mock data for initial catalog
    await _insertInitialMockData(db);
  }

  Future<void> _insertInitialMockData(Database db) async {
    final mockBooks = [
      Book(
        name: 'The Midnight Library',
        writer: 'Matt Haig',
        category: 'Fiction',
        costPrice: 18.50,
        sellingPrice: 24.99,
        stock: 124,
        dateAdded: DateTime.now().subtract(const Duration(days: 41)),
        description: 'Between life and death there is a library, and within that library, the shelves go on forever. Every book provides a chance to try another life you could have lived.',
        coverColorIndex: 0,
      ),
      Book(
        name: 'Atomic Habits',
        writer: 'James Clear',
        category: 'Self-Help',
        costPrice: 22.00,
        sellingPrice: 28.00,
        stock: 12,
        dateAdded: DateTime.now().subtract(const Duration(days: 35)),
        description: 'An easy and proven way to build good habits and break bad ones. Tiny Changes, Remarkable Results.',
        coverColorIndex: 1,
      ),
      Book(
        name: 'Project Hail Mary',
        writer: 'Andy Weir',
        category: 'Sci-Fi',
        costPrice: 25.99,
        sellingPrice: 32.50,
        stock: 2,
        dateAdded: DateTime.now().subtract(const Duration(days: 28)),
        description: 'Ryland Grace is the sole survivor on a desperate, last-chance mission to save both humanity and the earth itself.',
        coverColorIndex: 2,
      ),
      Book(
        name: 'Clean Code',
        writer: 'Robert C. Martin',
        category: 'Technology',
        costPrice: 42.10,
        sellingPrice: 55.00,
        stock: 45,
        dateAdded: DateTime.now().subtract(const Duration(days: 15)),
        description: 'A Handbook of Agile Software Craftsmanship. Even bad code can function. But if code isn\'t clean, it can bring a development organization to its knees.',
        coverColorIndex: 3,
      ),
      Book(
        name: 'The Psychology of Money',
        writer: 'Morgan Housel',
        category: 'Finance',
        costPrice: 15.75,
        sellingPrice: 21.00,
        stock: 89,
        dateAdded: DateTime.now().subtract(const Duration(days: 50)),
        description: 'Doing well with money isn\'t necessarily about what you know. It\'s about how you behave. And behavior is hard to teach, even to really smart people.',
        coverColorIndex: 4,
      ),
      Book(
        name: 'The Silent Patient',
        writer: 'Alex Michaelides',
        category: 'Thriller',
        costPrice: 16.99,
        sellingPrice: 22.99,
        stock: 24,
        dateAdded: DateTime.now().subtract(const Duration(days: 12)),
        description: 'Alicia Berenson\'s life is seemingly perfect. A famous painter married to an in-demand fashion photographer, she lives in a grand house with big windows overlooking a park in one of London\'s most desirable areas.',
        coverColorIndex: 5,
      ),
      Book(
        name: 'Dune: Part One',
        writer: 'Frank Herbert',
        category: 'Sci-Fi',
        costPrice: 19.99,
        sellingPrice: 25.00,
        stock: 42,
        dateAdded: DateTime.now().subtract(const Duration(days: 8)),
        description: 'Set in the far future amidst a sprawling feudal interstellar empire, Dune tells the story of young Paul Atreides as he and his family accept control of the desert planet Arrakis.',
        coverColorIndex: 2,
      ),
      Book(
        name: 'Thinking, Fast and Slow',
        writer: 'Daniel Kahneman',
        category: 'Psychology',
        costPrice: 14.50,
        sellingPrice: 19.99,
        stock: 2,
        dateAdded: DateTime.now().subtract(const Duration(days: 3)),
        description: 'Daniel Kahneman, recipient of the Nobel Prize in Economic Sciences, takes us on a groundbreaking tour of the mind and explains the two systems that drive the way we think.',
        coverColorIndex: 6,
      ),
      Book(
        name: 'The Great Gatsby',
        writer: 'F. Scott Fitzgerald',
        category: 'Fiction',
        costPrice: 9.99,
        sellingPrice: 14.99,
        stock: 4,
        dateAdded: DateTime.now().subtract(const Duration(days: 2)),
        description: 'The story of the mysteriously wealthy Jay Gatsby and his love for the beautiful Daisy Buchanan, The Great Gatsby is a classic of twentieth-century literature.',
        coverColorIndex: 0,
      ),
      Book(
        name: 'Zero to One',
        writer: 'Peter Thiel',
        category: 'Business',
        costPrice: 16.00,
        sellingPrice: 22.50,
        stock: 3,
        dateAdded: DateTime.now().subtract(const Duration(days: 1)),
        description: 'If you want to build a better future, you must believe in secrets. The great secret of our time is that there are still uncharted frontiers to explore and new inventions to create.',
        coverColorIndex: 7,
      ),
    ];

    for (final book in mockBooks) {
      await db.insert('books', book.toMap());
    }
  }

  // --- CRUD METHODS ---

  Future<int> insertBook(Book book) async {
    final db = await instance.database;
    return await db.insert('books', book.toMap());
  }

  Future<int> updateBook(Book book) async {
    final db = await instance.database;
    return await db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  Future<int> deleteBook(int id) async {
    final db = await instance.database;
    return await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Book>> getAllBooks() async {
    final db = await instance.database;
    final maps = await db.query('books', orderBy: 'id DESC');
    return maps.map((map) => Book.fromMap(map)).toList();
  }

  Future<Book?> getBookById(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Book.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Book>> searchBooks(String query) async {
    final db = await instance.database;
    if (query.trim().isEmpty) {
      return await getAllBooks();
    }
    final maps = await db.query(
      'books',
      where: 'name LIKE ? OR writer LIKE ? OR category LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'id DESC',
    );
    return maps.map((map) => Book.fromMap(map)).toList();
  }

  // --- BACKUP & RESTORE METHODS ---

  Future<String> exportDatabase(String targetDirectoryPath) async {
    final db = await instance.database;
    final dbPath = db.path;
    
    final sourceFile = File(dbPath);
    final targetPath = p.join(targetDirectoryPath, 'LibManagerPro_Backup_${DateTime.now().millisecondsSinceEpoch}.db');
    
    if (await sourceFile.exists()) {
      await sourceFile.copy(targetPath);
      return targetPath;
    } else {
      throw Exception('Source database file not found.');
    }
  }

  Future<void> importDatabase(String sourceBackupPath) async {
    // Close existing database connection
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    final dbDirectory = await getApplicationDocumentsDirectory();
    final targetPath = p.join(dbDirectory.path, 'LibManagerPro', 'library.db');
    
    final backupFile = File(sourceBackupPath);
    if (await backupFile.exists()) {
      // Create destination folder if not exists
      final targetFile = File(targetPath);
      if (!await targetFile.parent.exists()) {
        await targetFile.parent.create(recursive: true);
      }
      // Copy backup over standard database
      await backupFile.copy(targetPath);
      // Re-initialize database
      _database = await _initDB('library.db');
    } else {
      throw Exception('Backup file does not exist.');
    }
  }
}
