import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(AppConstants.databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE ${AppConstants.usersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        full_name TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE ${AppConstants.categoriesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT,
        icon TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Locations table
    await db.execute('''
      CREATE TABLE ${AppConstants.locationsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        address TEXT,
        city TEXT,
        country TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Places table
    await db.execute('''
      CREATE TABLE ${AppConstants.placesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category_id INTEGER,
        location_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        image_path TEXT,
        rating REAL NOT NULL DEFAULT 0.0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES ${AppConstants.categoriesTable}(id) ON DELETE SET NULL,
        FOREIGN KEY (location_id) REFERENCES ${AppConstants.locationsTable}(id) ON DELETE CASCADE
      )
    ''');

    // Place Photos table
    await db.execute('''
      CREATE TABLE ${AppConstants.placePhotosTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        place_id INTEGER NOT NULL,
        photo_path TEXT NOT NULL,
        caption TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (place_id) REFERENCES ${AppConstants.placesTable}(id) ON DELETE CASCADE
      )
    ''');

    // Notes table
    await db.execute('''
      CREATE TABLE ${AppConstants.notesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        place_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        note_text TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (place_id) REFERENCES ${AppConstants.placesTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE
      )
    ''');

    // Ratings table
    await db.execute('''
      CREATE TABLE ${AppConstants.ratingsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        place_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        rating REAL NOT NULL CHECK(rating >= 0 AND rating <= 5),
        comment TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (place_id) REFERENCES ${AppConstants.placesTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
        UNIQUE(place_id, user_id)
      )
    ''');

    // Visit Logs table
    await db.execute('''
      CREATE TABLE ${AppConstants.visitLogsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        place_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        visit_date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (place_id) REFERENCES ${AppConstants.placesTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE
      )
    ''');

    // Tags table
    await db.execute('''
      CREATE TABLE ${AppConstants.tagsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Place Tags table (many-to-many)
    await db.execute('''
      CREATE TABLE ${AppConstants.placeTagsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        place_id INTEGER NOT NULL,
        tag_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (place_id) REFERENCES ${AppConstants.placesTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (tag_id) REFERENCES ${AppConstants.tagsTable}(id) ON DELETE CASCADE,
        UNIQUE(place_id, tag_id)
      )
    ''');

    // Insert default categories
    await _insertDefaultCategories(db);
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final categories = AppConstants.placeCategories;
    for (final category in categories) {
      await db.insert(
        AppConstants.categoriesTable,
        {
          'name': category,
          'description': '$category category',
          'created_at': DateTime.now().toIso8601String(),
        },
      );
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // Drop old tables if they exist
      await db.execute('DROP TABLE IF EXISTS ${AppConstants.placesTable}');
      
      // Recreate all tables with new schema
      await _createDB(db, newVersion);
    }
  }

  // Generic CRUD methods
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    return await db.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<int> rawInsert(String sql, [List<Object?>? arguments]) async {
    final db = await database;
    return await db.rawInsert(sql, arguments);
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<Object?>? arguments]) async {
    final db = await database;
    return await db.rawQuery(sql, arguments);
  }

  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) async {
    final db = await database;
    return await db.rawUpdate(sql, arguments);
  }

  Future<int> rawDelete(String sql, [List<Object?>? arguments]) async {
    final db = await database;
    return await db.rawDelete(sql, arguments);
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
