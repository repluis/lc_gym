import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database_constants.dart';
import 'seeds/catalog_seed.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  /// Ruta alternativa para tests (p. ej. `inMemoryDatabasePath`).
  static String? _pathOverride;

  DatabaseHelper._init();

  /// Usa una base de datos nueva en la ruta dada (solo para tests).
  @visibleForTesting
  static Future<void> resetForTests(String path) async {
    await _database?.close();
    _database = null;
    _pathOverride = path;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(DatabaseConstants.databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final path = _pathOverride ?? join(await getDatabasesPath(), filePath);

    final db = await openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );

    // Verificar y crear tablas si no existen (para casos donde onUpgrade no se ejecutó)
    await _ensureTablesExist(db);
    await _createV9Objects(db);
    await _createV10Objects(db);
    
    // Crear registro inicial de descanso si no existe
    await _initializeRestTime(db);
    
    return db;
  }

  Future<void> _ensureTablesExist(Database db) async {
    // Verificar si la tabla exercise existe
    final exerciseTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='exercise'",
    );
    
    if (exerciseTable.isEmpty) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS exercise (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL,
          min_repetitions INTEGER,
          max_repetitions INTEGER,
          initial_weight REAL,
          max_weight REAL,
          goal REAL,
          status INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    } else {
      // Si la tabla existe, verificar y alterar columnas si es necesario
      await _migrateExerciseTable(db);
      await _addGoalColumnIfNeeded(db);
    }

    // Verificar si la tabla user_exercise existe
    final userExerciseTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='user_exercise'",
    );
    
    if (userExerciseTable.isEmpty) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_exercise (
          id TEXT PRIMARY KEY NOT NULL,
          user_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          date TEXT NOT NULL,
          time TEXT NOT NULL,
          weight REAL NOT NULL,
          repetitions INTEGER NOT NULL,
          status INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES usuario(id),
          FOREIGN KEY (exercise_id) REFERENCES exercise(id)
        )
      ''');
    }

    // Verificar si la tabla rest_time existe
    final restTimeTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='rest_time'",
    );
    
    if (restTimeTable.isEmpty) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS rest_time (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL UNIQUE,
          hours INTEGER,
          minutes INTEGER,
          seconds INTEGER,
          status INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }

    // Verificar si la tabla exercise_schedule existe
    final exerciseScheduleTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='exercise_schedule'",
    );
    
    if (exerciseScheduleTable.isEmpty) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS exercise_schedule (
          id TEXT PRIMARY KEY NOT NULL,
          user_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          day_of_week INTEGER NOT NULL,
          status INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES usuario(id),
          FOREIGN KEY (exercise_id) REFERENCES exercise(id),
          UNIQUE(user_id, exercise_id, day_of_week)
        )
      ''');
    }

    // Verificar si la tabla theme_config existe
    final themeConfigTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='theme_config'",
    );
    
    if (themeConfigTable.isEmpty) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS theme_config (
          id TEXT PRIMARY KEY NOT NULL,
          primary_color INTEGER NOT NULL,
          secondary_color INTEGER NOT NULL,
          button_color INTEGER NOT NULL,
          text_color INTEGER NOT NULL,
          icon_color INTEGER NOT NULL,
          background_color INTEGER NOT NULL,
          surface_color INTEGER NOT NULL,
          error_color INTEGER NOT NULL,
          status INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }
  }

  Future<void> _initializeRestTime(Database db) async {
    try {
      // Verificar si ya existe el registro de descanso entre series
      final existing = await db.query(
        'rest_time',
        where: 'name = ?',
        whereArgs: [DatabaseConstants.restBetweenSeriesName],
      );

      if (existing.isEmpty) {
        final now = DateTime.now().toIso8601String();
        await db.insert('rest_time', {
          'id': 'rest_series_001',
          'name': DatabaseConstants.restBetweenSeriesName,
          'hours': null,
          'minutes': 3,
          'seconds': null,
          'status': 1,
          'created_at': now,
          'updated_at': now,
        });
      }
    } catch (e) {
      // Si hay error, la tabla probablemente no existe aún
      debugPrint('Error al inicializar rest_time: $e');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuario (
        id TEXT PRIMARY KEY NOT NULL,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        status TEXT NOT NULL DEFAULT 'true',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        min_repetitions INTEGER,
        max_repetitions INTEGER,
        initial_weight REAL,
        max_weight REAL,
        goal REAL,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_exercise (
        id TEXT PRIMARY KEY NOT NULL,
        user_id TEXT NOT NULL,
        exercise_id TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        weight REAL NOT NULL,
        repetitions INTEGER NOT NULL,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES usuario(id),
        FOREIGN KEY (exercise_id) REFERENCES exercise(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE rest_time (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL UNIQUE,
        hours INTEGER,
        minutes INTEGER,
        seconds INTEGER,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Crear registro inicial de descanso entre series
    final restTimeNow = DateTime.now().toIso8601String();
    await db.insert('rest_time', {
      'id': 'rest_series_001',
      'name': DatabaseConstants.restBetweenSeriesName,
      'hours': null,
      'minutes': 3,
      'seconds': null,
      'status': 1,
      'created_at': restTimeNow,
      'updated_at': restTimeNow,
    });

    await db.execute('''
      CREATE TABLE exercise_schedule (
        id TEXT PRIMARY KEY NOT NULL,
        user_id TEXT NOT NULL,
        exercise_id TEXT NOT NULL,
        day_of_week INTEGER NOT NULL,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES usuario(id),
        FOREIGN KEY (exercise_id) REFERENCES exercise(id),
        UNIQUE(user_id, exercise_id, day_of_week)
      )
    ''');

    await db.execute('''
      CREATE TABLE theme_config (
        id TEXT PRIMARY KEY NOT NULL,
        primary_color INTEGER NOT NULL,
        secondary_color INTEGER NOT NULL,
        button_color INTEGER NOT NULL,
        text_color INTEGER NOT NULL,
        icon_color INTEGER NOT NULL,
        background_color INTEGER NOT NULL,
        surface_color INTEGER NOT NULL,
        error_color INTEGER NOT NULL,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Crear configuración de tema por defecto
    final themeNow = DateTime.now().toIso8601String();
    final defaultPrimary = 0xFF000000; // Negro
    final defaultSecondary = 0xFF424242; // Gris oscuro
    final defaultButton = 0xFF2196F3; // Azul
    final defaultText = 0xFF000000; // Negro
    final defaultIcon = 0xFF000000; // Negro
    final defaultBackground = 0xFFFFFFFF; // Blanco
    final defaultSurface = 0xFFF5F5F5; // Gris claro
    final defaultError = 0xFFD32F2F; // Rojo

        await db.insert('theme_config', {
          'id': 'theme_default',
          'primary_color': defaultPrimary,
          'secondary_color': defaultSecondary,
          'button_color': defaultButton,
          'text_color': defaultText,
          'icon_color': defaultIcon,
          'background_color': defaultBackground,
          'surface_color': defaultSurface,
          'error_color': defaultError,
          'status': 1,
          'created_at': themeNow,
          'updated_at': themeNow,
        });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS exercise (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL,
          min_repetitions INTEGER,
          max_repetitions INTEGER,
          initial_weight REAL,
          max_weight REAL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_exercise (
          id TEXT PRIMARY KEY NOT NULL,
          user_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          date TEXT NOT NULL,
          time TEXT NOT NULL,
          weight REAL NOT NULL,
          repetitions INTEGER NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES usuario(id),
          FOREIGN KEY (exercise_id) REFERENCES exercise(id)
        )
      ''');
    }
    if (oldVersion < 3) {
      // Migrar tabla exercise para permitir NULL
      await _migrateExerciseTable(db);
    }
    if (oldVersion < 4) {
      // Crear tabla rest_time
      await db.execute('''
        CREATE TABLE IF NOT EXISTS rest_time (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL UNIQUE,
          hours INTEGER,
          minutes INTEGER,
          seconds INTEGER,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      // Crear registro inicial si no existe
      final existing = await db.query(
        'rest_time',
        where: 'name = ?',
        whereArgs: [DatabaseConstants.restBetweenSeriesName],
      );

      if (existing.isEmpty) {
        final now = DateTime.now().toIso8601String();
        await db.insert('rest_time', {
          'id': 'rest_series_001',
          'name': DatabaseConstants.restBetweenSeriesName,
          'hours': null,
          'minutes': 3,
          'seconds': null,
          'created_at': now,
          'updated_at': now,
        });
      }
    }
    if (oldVersion < 5) {
      // Crear tabla exercise_schedule
      await db.execute('''
        CREATE TABLE IF NOT EXISTS exercise_schedule (
          id TEXT PRIMARY KEY NOT NULL,
          user_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          day_of_week INTEGER NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES usuario(id),
          FOREIGN KEY (exercise_id) REFERENCES exercise(id),
          UNIQUE(user_id, exercise_id, day_of_week)
        )
      ''');
    }
    if (oldVersion < 6) {
      // Agregar columna goal a exercise
      await _addGoalColumnIfNeeded(db);
    }
    if (oldVersion < 7) {
      // Crear tabla theme_config
      await db.execute('''
        CREATE TABLE IF NOT EXISTS theme_config (
          id TEXT PRIMARY KEY NOT NULL,
          primary_color INTEGER NOT NULL,
          secondary_color INTEGER NOT NULL,
          button_color INTEGER NOT NULL,
          text_color INTEGER NOT NULL,
          icon_color INTEGER NOT NULL,
          background_color INTEGER NOT NULL,
          surface_color INTEGER NOT NULL,
          error_color INTEGER NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      // Crear configuración de tema por defecto si no existe
      final existing = await db.query('theme_config');
      if (existing.isEmpty) {
        final now = DateTime.now().toIso8601String();
        final defaultPrimary = 0xFF000000; // Negro
        final defaultSecondary = 0xFF424242; // Gris oscuro
        final defaultButton = 0xFF2196F3; // Azul
        final defaultText = 0xFF000000; // Negro
        final defaultIcon = 0xFF000000; // Negro
        final defaultBackground = 0xFFFFFFFF; // Blanco
        final defaultSurface = 0xFFF5F5F5; // Gris claro
        final defaultError = 0xFFD32F2F; // Rojo

        await db.insert('theme_config', {
          'id': 'theme_default',
          'primary_color': defaultPrimary,
          'secondary_color': defaultSecondary,
          'button_color': defaultButton,
          'text_color': defaultText,
          'icon_color': defaultIcon,
          'background_color': defaultBackground,
          'surface_color': defaultSurface,
          'error_color': defaultError,
          'status': 1,
          'created_at': now,
          'updated_at': now,
        });
      }
    }
    if (oldVersion < 8) {
      // Agregar columna status a todas las tablas
      await _addStatusColumnIfNeeded(db, 'exercise');
      await _addStatusColumnIfNeeded(db, 'user_exercise');
      await _addStatusColumnIfNeeded(db, 'rest_time');
      await _addStatusColumnIfNeeded(db, 'exercise_schedule');
      await _addStatusColumnIfNeeded(db, 'theme_config');
    }
    if (oldVersion < 9) {
      // Tabla de preferencias e índices de series
      await _createV9Objects(db);
    }
    if (oldVersion < 10) {
      // Catálogo (grupos, equipos, plantillas), asistencia y columnas nuevas
      await _createV10Objects(db);
    }
  }

  /// Objetos agregados en la versión 10 (PLAN.md §7). Idempotente: crea las
  /// tablas si no existen, agrega columnas faltantes y completa la semilla.
  Future<void> _createV10Objects(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableMuscleGroup} (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        is_custom INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableEquipment} (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        muscle_group_id TEXT,
        is_custom INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (muscle_group_id) REFERENCES muscle_group(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableExerciseTemplate} (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        muscle_group_id TEXT,
        equipment_id TEXT,
        is_custom INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (muscle_group_id) REFERENCES muscle_group(id),
        FOREIGN KEY (equipment_id) REFERENCES equipment(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableGymAttendance} (
        id TEXT PRIMARY KEY NOT NULL,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES usuario(id),
        UNIQUE(user_id, date)
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_gym_attendance_user_date '
      'ON ${DatabaseConstants.tableGymAttendance}(user_id, date)',
    );

    await _addColumnIfNeeded(db, DatabaseConstants.tableExercise, 'muscle_group_id', 'TEXT');
    await _addColumnIfNeeded(db, DatabaseConstants.tableExercise, 'equipment_id', 'TEXT');
    await _addColumnIfNeeded(db, DatabaseConstants.tableExercise, 'template_id', 'TEXT');
    await _addColumnIfNeeded(db, DatabaseConstants.tableUserExercise, 'note', 'TEXT');

    await _seedCatalog(db);
  }

  /// Inserta la semilla del catálogo si falta algún elemento base.
  Future<void> _seedCatalog(Database db) async {
    final expected = CatalogSeed.muscleGroups.length +
        CatalogSeed.equipment.length +
        CatalogSeed.exerciseTemplates.length;
    final current = Sqflite.firstIntValue(await db.rawQuery('''
      SELECT
        (SELECT COUNT(*) FROM ${DatabaseConstants.tableMuscleGroup} WHERE is_custom = 0) +
        (SELECT COUNT(*) FROM ${DatabaseConstants.tableEquipment} WHERE is_custom = 0) +
        (SELECT COUNT(*) FROM ${DatabaseConstants.tableExerciseTemplate} WHERE is_custom = 0)
    '''));
    if (current != null && current >= expected) return;

    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final (i, (id, name)) in CatalogSeed.muscleGroups.indexed) {
      batch.rawInsert(
        'INSERT OR IGNORE INTO ${DatabaseConstants.tableMuscleGroup} '
        '(id, name, is_custom, sort_order, status, created_at, updated_at) '
        'VALUES (?, ?, 0, ?, 1, ?, ?)',
        [id, name, i, now, now],
      );
    }
    for (final (i, (id, name, type, groupId)) in CatalogSeed.equipment.indexed) {
      batch.rawInsert(
        'INSERT OR IGNORE INTO ${DatabaseConstants.tableEquipment} '
        '(id, name, type, muscle_group_id, is_custom, sort_order, status, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, 0, ?, 1, ?, ?)',
        [id, name, type, groupId, i, now, now],
      );
    }
    for (final (i, (id, name, groupId, equipmentId)) in CatalogSeed.exerciseTemplates.indexed) {
      batch.rawInsert(
        'INSERT OR IGNORE INTO ${DatabaseConstants.tableExerciseTemplate} '
        '(id, name, muscle_group_id, equipment_id, is_custom, sort_order, status, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, 0, ?, 1, ?, ?)',
        [id, name, groupId, equipmentId, i, now, now],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> _addColumnIfNeeded(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final exists = info.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  /// Objetos agregados en la versión 9: tabla app_setting e índices.
  /// Idempotente (IF NOT EXISTS), se usa en instalación nueva y actualización.
  Future<void> _createV9Objects(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableAppSetting} (
        id TEXT PRIMARY KEY NOT NULL,
        key TEXT NOT NULL UNIQUE,
        value TEXT NOT NULL,
        status INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_exercise_user_date '
      'ON ${DatabaseConstants.tableUserExercise}(user_id, date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_exercise_exercise_date '
      'ON ${DatabaseConstants.tableUserExercise}(exercise_id, date)',
    );
  }

  Future<void> _addStatusColumnIfNeeded(Database db, String tableName) async {
    try {
      final tableInfo = await db.rawQuery("PRAGMA table_info($tableName)");
      final columns = tableInfo.map((row) => row['name'] as String).toList();
      
      if (!columns.contains('status')) {
        await db.execute('ALTER TABLE $tableName ADD COLUMN status INTEGER NOT NULL DEFAULT 1');
      }
    } catch (e) {
      debugPrint('Error al agregar columna status a $tableName: $e');
    }
  }

  Future<void> _addGoalColumnIfNeeded(Database db) async {
    try {
      final tableInfo = await db.rawQuery("PRAGMA table_info(exercise)");
      final columns = tableInfo.map((row) => row['name'] as String).toList();
      
      if (!columns.contains('goal')) {
        await db.execute('ALTER TABLE exercise ADD COLUMN goal REAL');
      }
    } catch (e) {
      debugPrint('Error al agregar columna goal: $e');
    }
  }

  Future<void> _migrateExerciseTable(Database db) async {
    try {
      // Verificar si las columnas ya permiten NULL
      final tableInfo = await db.rawQuery("PRAGMA table_info(exercise)");
      final columns = tableInfo.map((row) => row['name'] as String).toList();
      
      // Si la tabla existe pero las columnas no permiten NULL, necesitamos recrearla
      // SQLite no soporta ALTER COLUMN directamente, así que creamos una nueva tabla
      if (columns.contains('min_repetitions')) {
        // Verificar si necesitamos migrar
        final columnInfo = tableInfo.firstWhere(
          (row) => row['name'] == 'min_repetitions',
          orElse: () => {},
        );
        
        // Si la columna existe pero no permite NULL, recreamos la tabla
        if (columnInfo.isNotEmpty && columnInfo['notnull'] == 1) {
          // Verificar si goal existe antes de recrear
          final hasGoal = columns.contains('goal');
          
          await db.execute('''
            CREATE TABLE exercise_new (
              id TEXT PRIMARY KEY NOT NULL,
              name TEXT NOT NULL,
              min_repetitions INTEGER,
              max_repetitions INTEGER,
              initial_weight REAL,
              max_weight REAL,
              goal REAL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
          
          if (hasGoal) {
            await db.execute('''
              INSERT INTO exercise_new 
              SELECT id, name, min_repetitions, max_repetitions, initial_weight, max_weight, goal, created_at, updated_at 
              FROM exercise
            ''');
          } else {
            await db.execute('''
              INSERT INTO exercise_new 
              SELECT id, name, min_repetitions, max_repetitions, initial_weight, max_weight, NULL, created_at, updated_at 
              FROM exercise
            ''');
          }
          
          await db.execute('DROP TABLE exercise');
          await db.execute('ALTER TABLE exercise_new RENAME TO exercise');
        }
      }
    } catch (e) {
      // Si hay error, la tabla probablemente ya está actualizada o no existe
      debugPrint('Error en migración de exercise: $e');
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}

