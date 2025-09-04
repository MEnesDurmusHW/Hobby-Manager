import 'dart:async';
import 'dart:developer' as developer;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  void _logInfo(String message) {
    developer.log('DatabaseHelper: $message', name: 'DB_INFO');
  }

  void _logError(String message, Object? error) {
    developer.log('DatabaseHelper ERROR: $message', error: error, name: 'DB_ERROR');
  }

  void _logSql(String sql, [List<Object?>? args]) {
    developer.log('SQL: $sql ${args != null ? 'ARGS: $args' : ''}', name: 'DB_SQL');
  }

  Future<void> _executeSql(Database db, String sql, [List<Object?>? args]) async {
    try {
      _logSql(sql, args);
      if (args != null) {
        await db.rawQuery(sql, args);
      } else {
        await db.execute(sql);
      }
    } catch (e) {
      _logError('Failed to execute SQL: $sql', e);
      rethrow;
    }
  }

  Future<void> _createIndexIfNotExists(Database db, String indexName, String sql) async {
    try {
      _logSql(sql);
      await db.execute(sql);
      _logInfo('Created index: $indexName');
    } catch (e) {
      if (e.toString().contains('already exists')) {
        _logInfo('Index $indexName already exists, skipping');
      } else {
        _logError('Failed to create index $indexName', e);
        rethrow;
      }
    }
  }

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hobby_manager.db');
    _logInfo('Initializing database at: $path');
    
    try {
      return await openDatabase(
        path,
        version: 3,
        onCreate: (db, version) async {
          _logInfo('Creating new database (version $version)');
          await _onCreate(db, version);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          _logInfo('Upgrading database from version $oldVersion to $newVersion');
          await _onUpgrade(db, oldVersion, newVersion);
        },
      );
    } catch (e) {
      _logError('Failed to initialize database', e);
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    _logInfo('Creating database tables...');
    
    // Ana hobi tablosu
    await _executeSql(db, '''
      CREATE TABLE main_hobbies(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        duration INTEGER NOT NULL,
        importance INTEGER NOT NULL CHECK(importance >= 1 AND importance <= 5),
        target_repeat INTEGER NOT NULL,
        repeat_importance INTEGER NOT NULL CHECK(repeat_importance >= 1 AND repeat_importance <= 3),
        location TEXT,
        energy INTEGER NOT NULL CHECK(energy >= 1 AND energy <= 3)
      )
    ''');

    // Alt hobi tablosu
    await _executeSql(db, '''
      CREATE TABLE sub_hobbies(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        main_hobby_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY (main_hobby_id) REFERENCES main_hobbies (id) ON DELETE CASCADE
      )
    ''');

    // Event tablosu
    await _executeSql(db, '''
      CREATE TABLE events(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        main_hobby_id INTEGER NOT NULL,
        sub_hobby_id INTEGER,
        name TEXT NOT NULL,
        date_time INTEGER NOT NULL,
        location TEXT,
        note TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (main_hobby_id) REFERENCES main_hobbies (id) ON DELETE CASCADE,
        FOREIGN KEY (sub_hobby_id) REFERENCES sub_hobbies (id) ON DELETE CASCADE
      )
    ''');

    // Task tablosu
    await _executeSql(db, '''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        main_hobby_id INTEGER NOT NULL,
        sub_hobby_id INTEGER,
        date INTEGER NOT NULL,
        duration INTEGER NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (main_hobby_id) REFERENCES main_hobbies (id) ON DELETE CASCADE,
        FOREIGN KEY (sub_hobby_id) REFERENCES sub_hobbies (id) ON DELETE CASCADE
      )
    ''');

    // İndeksler oluştur
    await _createIndexes(db);
    
    _logInfo('Database tables created successfully');
  }

  Future<void> _createIndexes(Database db) async {
    _logInfo('Creating database indexes...');
    
    await _createIndexIfNotExists(db, 'idx_sub_hobbies_main_hobby_id', 
        'CREATE INDEX idx_sub_hobbies_main_hobby_id ON sub_hobbies(main_hobby_id)');
    
    await _createIndexIfNotExists(db, 'idx_tasks_main_hobby_id', 
        'CREATE INDEX idx_tasks_main_hobby_id ON tasks(main_hobby_id)');
    
    await _createIndexIfNotExists(db, 'idx_tasks_sub_hobby_id', 
        'CREATE INDEX idx_tasks_sub_hobby_id ON tasks(sub_hobby_id)');
    
    await _createIndexIfNotExists(db, 'idx_tasks_date', 
        'CREATE INDEX idx_tasks_date ON tasks(date)');
    
    await _createIndexIfNotExists(db, 'idx_events_main_hobby_id', 
        'CREATE INDEX idx_events_main_hobby_id ON events(main_hobby_id)');
    
    await _createIndexIfNotExists(db, 'idx_events_sub_hobby_id', 
        'CREATE INDEX idx_events_sub_hobby_id ON events(sub_hobby_id)');
    
    await _createIndexIfNotExists(db, 'idx_events_date_time', 
        'CREATE INDEX idx_events_date_time ON events(date_time)');
    
    _logInfo('Database indexes created successfully');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      _logInfo('Starting migration from version $oldVersion to $newVersion');
      
      try {
        // Eski tabloları yeniden adlandır
        await _executeSql(db, 'ALTER TABLE hobbies RENAME TO hobbies_old');
        await _executeSql(db, 'ALTER TABLE tasks RENAME TO tasks_old');  
        await _executeSql(db, 'ALTER TABLE events RENAME TO events_old');
        
        // Ana hobi tablosu oluştur
        await _executeSql(db, '''
          CREATE TABLE main_hobbies(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            duration INTEGER NOT NULL,
            importance INTEGER NOT NULL CHECK(importance >= 1 AND importance <= 5),
            target_repeat INTEGER NOT NULL,
            repeat_importance INTEGER NOT NULL CHECK(repeat_importance >= 1 AND repeat_importance <= 3),
            location TEXT,
            energy INTEGER NOT NULL CHECK(energy >= 1 AND energy <= 3)
          )
        ''');

        // Alt hobi tablosu oluştur
        await _executeSql(db, '''
          CREATE TABLE sub_hobbies(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            main_hobby_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            FOREIGN KEY (main_hobby_id) REFERENCES main_hobbies (id) ON DELETE CASCADE
          )
        ''');

        // Yeni event tablosu oluştur
        await _executeSql(db, '''
          CREATE TABLE events(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            main_hobby_id INTEGER NOT NULL,
            sub_hobby_id INTEGER,
            name TEXT NOT NULL,
            date_time INTEGER NOT NULL,
            location TEXT,
            note TEXT,
            FOREIGN KEY (main_hobby_id) REFERENCES main_hobbies (id) ON DELETE CASCADE,
            FOREIGN KEY (sub_hobby_id) REFERENCES sub_hobbies (id) ON DELETE CASCADE
          )
        ''');

        // Yeni task tablosu oluştur
        await _executeSql(db, '''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            main_hobby_id INTEGER NOT NULL,
            sub_hobby_id INTEGER,
            date INTEGER NOT NULL,
            duration INTEGER NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (main_hobby_id) REFERENCES main_hobbies (id) ON DELETE CASCADE,
            FOREIGN KEY (sub_hobby_id) REFERENCES sub_hobbies (id) ON DELETE CASCADE
          )
        ''');
        
        _logInfo('New tables created, migrating data...');
        
        // Eski verileri yeni tabloya taşı
        await _executeSql(db, '''
          INSERT INTO main_hobbies (id, name, duration, importance, target_repeat, repeat_importance, location, energy)
          SELECT id, name, duration, importance, target_repeat, repeat_importance, location, energy
          FROM hobbies_old
        ''');
        
        // Eski task'ları güncelle
        await _executeSql(db, '''
          INSERT INTO tasks (main_hobby_id, date, duration, is_completed)
          SELECT hobby_id, date, duration, is_completed
          FROM tasks_old
        ''');

        // Eski event'ları güncelle (varsayılan olarak ilk ana hobi'ye bağla)
        await _executeSql(db, '''
          INSERT INTO events (main_hobby_id, name, date_time, location, note)
          SELECT 1, name, date_time, location, note
          FROM events_old
          WHERE EXISTS (SELECT 1 FROM main_hobbies WHERE id = 1)
        ''');
        
        _logInfo('Data migration completed, creating indexes...');
        
        // İndeksler oluştur (safe method kullanarak)
        await _createIndexes(db);
        
        _logInfo('Cleaning up old tables...');
        
        // Eski tabloları sil
        await _executeSql(db, 'DROP TABLE IF EXISTS hobbies_old');
        await _executeSql(db, 'DROP TABLE IF EXISTS tasks_old');
        await _executeSql(db, 'DROP TABLE IF EXISTS events_old');
        
        _logInfo('Migration completed successfully');
        
      } catch (e) {
        _logError('Migration failed', e);
        rethrow;
      }
    }

    // Version 3: Event tablosuna is_completed kolonu ekle
    if (oldVersion < 3 && newVersion >= 3) {
      _logInfo('Upgrading to version 3: Adding is_completed to events table');
      
      try {
        await _executeSql(db, 'ALTER TABLE events ADD COLUMN is_completed INTEGER NOT NULL DEFAULT 0');
        _logInfo('Successfully added is_completed column to events table');
      } catch (e) {
        _logError('Failed to add is_completed column to events table', e);
        rethrow;
      }
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> deleteDatabase() async {
    String path = join(await getDatabasesPath(), 'hobby_manager.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
