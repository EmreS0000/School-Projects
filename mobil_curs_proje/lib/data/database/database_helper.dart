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
        created_by_user_id INTEGER,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (created_by_user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE SET NULL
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

    // Places table (include latitude/longitude for compatibility with PlaceModel)
    await db.execute('''
      CREATE TABLE ${AppConstants.placesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        owner_user_id INTEGER,
        category_id INTEGER,
        location_id INTEGER,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'Other',
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        image_path TEXT,
        is_public INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        rating REAL NOT NULL DEFAULT 0.0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (owner_user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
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
          'is_default': 1,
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

    // Add latitude/longitude columns to places table for older DBs
    if (oldVersion < 4) {
      try {
        await db.execute('ALTER TABLE ${AppConstants.placesTable} ADD COLUMN latitude REAL NOT NULL DEFAULT ${AppConstants.defaultLatitude}');
        await db.execute('ALTER TABLE ${AppConstants.placesTable} ADD COLUMN longitude REAL NOT NULL DEFAULT ${AppConstants.defaultLongitude}');
      } catch (e) {
        // If columns already exist or another error occurs, ignore to keep upgrade idempotent
      }
    }

    // Add category column to places table for older DBs
    if (oldVersion < 5) {
      try {
        await db.execute('ALTER TABLE ${AppConstants.placesTable} ADD COLUMN category TEXT NOT NULL DEFAULT \'Other\'');
      } catch (e) {
        // If column already exists or another error occurs, ignore to keep upgrade idempotent
      }
    }

    // For older DBs, rebuild the places table with the new schema to allow nullable location_id
    if (oldVersion < 6) {
      try {
        // Inspect existing columns
        final pragma = await db.rawQuery("PRAGMA table_info(${AppConstants.placesTable})");
        final existingCols = pragma.map((e) => e['name'] as String).toSet();

        // Prepare SELECT expressions for existing or default values
        final selectCols = <String>[];
        selectCols.add(existingCols.contains('id') ? 'id' : 'NULL as id');
        selectCols.add(existingCols.contains('user_id') ? 'user_id' : 'NULL as user_id');
        selectCols.add(existingCols.contains('category_id') ? 'category_id' : 'NULL as category_id');
        selectCols.add(existingCols.contains('location_id') ? 'location_id' : 'NULL as location_id');
        selectCols.add(existingCols.contains('title') ? 'title' : "'' as title");
        selectCols.add(existingCols.contains('description') ? 'description' : "'' as description");
        selectCols.add(existingCols.contains('category') ? 'category' : "'Other' as category");
        selectCols.add(existingCols.contains('latitude') ? 'latitude' : '${AppConstants.defaultLatitude} as latitude');
        selectCols.add(existingCols.contains('longitude') ? 'longitude' : '${AppConstants.defaultLongitude} as longitude');
        selectCols.add(existingCols.contains('image_path') ? 'image_path' : 'NULL as image_path');
        selectCols.add(existingCols.contains('rating') ? 'rating' : '0.0 as rating');
        selectCols.add(existingCols.contains('created_at') ? 'created_at' : "'${DateTime.now().toIso8601String()}' as created_at");
        selectCols.add(existingCols.contains('updated_at') ? 'updated_at' : "'${DateTime.now().toIso8601String()}' as updated_at");

        // Create new table with desired schema
        await db.execute('''
          CREATE TABLE ${AppConstants.placesTable}_new (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            category_id INTEGER,
            location_id INTEGER,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'Other',
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            image_path TEXT,
            rating REAL NOT NULL DEFAULT 0.0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
            FOREIGN KEY (category_id) REFERENCES ${AppConstants.categoriesTable}(id) ON DELETE SET NULL,
            FOREIGN KEY (location_id) REFERENCES ${AppConstants.locationsTable}(id) ON DELETE CASCADE
          )
        ''');

        final selectSql = selectCols.join(', ');

        await db.execute('INSERT INTO ${AppConstants.placesTable}_new (id, user_id, category_id, location_id, title, description, category, latitude, longitude, image_path, rating, created_at, updated_at) SELECT $selectSql FROM ${AppConstants.placesTable}');

        await db.execute('DROP TABLE IF EXISTS ${AppConstants.placesTable}');
        await db.execute('ALTER TABLE ${AppConstants.placesTable}_new RENAME TO ${AppConstants.placesTable}');
      } catch (e) {
        // Ignore migration errors to keep upgrade idempotent — existing DB may already have desired schema
      }
    }

    // Add owner_user_id and is_public columns and backfill owner_user_id from user_id
    if (oldVersion < 7) {
      try {
        await db.execute('ALTER TABLE ${AppConstants.placesTable} ADD COLUMN owner_user_id INTEGER');
      } catch (e) {}
      try {
        await db.execute('ALTER TABLE ${AppConstants.placesTable} ADD COLUMN is_public INTEGER NOT NULL DEFAULT 0');
      } catch (e) {}

      try {
        // If owner_user_id is null and user_id exists, copy user_id into owner_user_id
        await db.execute('UPDATE ${AppConstants.placesTable} SET owner_user_id = user_id WHERE owner_user_id IS NULL AND user_id IS NOT NULL');
      } catch (e) {}
    }

    if (oldVersion < 8) {
      try {
        await db.execute('ALTER TABLE ${AppConstants.categoriesTable} ADD COLUMN created_by_user_id INTEGER');
        await db.execute('ALTER TABLE ${AppConstants.categoriesTable} ADD COLUMN is_default INTEGER NOT NULL DEFAULT 0');
        // Set existing categories as default
        await db.execute('UPDATE ${AppConstants.categoriesTable} SET is_default = 1');
      } catch (e) {}
    }

    if (oldVersion < 9) {
      try {
        await db.execute('ALTER TABLE ${AppConstants.placesTable} ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0');
      } catch (e) {}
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
