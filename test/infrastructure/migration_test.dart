import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_rep_app/infrastructure/database/database_constants.dart';
import 'package:gym_rep_app/infrastructure/database/database_helper.dart';
import 'package:gym_rep_app/infrastructure/repositories/exercise_repository_impl.dart';
import 'package:gym_rep_app/infrastructure/repositories/user_exercise_repository_impl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_database.dart';

/// Esquema tal como quedaba una instalación en la versión 8 (antes de la Fase 0).
const _v8Schema = [
  '''CREATE TABLE usuario (id TEXT PRIMARY KEY NOT NULL, first_name TEXT NOT NULL,
     last_name TEXT NOT NULL, email TEXT UNIQUE NOT NULL, password TEXT NOT NULL,
     phone TEXT, address TEXT, status TEXT NOT NULL DEFAULT 'true',
     created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''',
  '''CREATE TABLE exercise (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL,
     min_repetitions INTEGER, max_repetitions INTEGER, initial_weight REAL,
     max_weight REAL, goal REAL, status INTEGER NOT NULL DEFAULT 1,
     created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''',
  '''CREATE TABLE user_exercise (id TEXT PRIMARY KEY NOT NULL, user_id TEXT NOT NULL,
     exercise_id TEXT NOT NULL, date TEXT NOT NULL, time TEXT NOT NULL,
     weight REAL NOT NULL, repetitions INTEGER NOT NULL, status INTEGER NOT NULL DEFAULT 1,
     created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''',
  '''CREATE TABLE rest_time (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL UNIQUE,
     hours INTEGER, minutes INTEGER, seconds INTEGER, status INTEGER NOT NULL DEFAULT 1,
     created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''',
  '''CREATE TABLE exercise_schedule (id TEXT PRIMARY KEY NOT NULL, user_id TEXT NOT NULL,
     exercise_id TEXT NOT NULL, day_of_week INTEGER NOT NULL, status INTEGER NOT NULL DEFAULT 1,
     created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
     UNIQUE(user_id, exercise_id, day_of_week))''',
  '''CREATE TABLE theme_config (id TEXT PRIMARY KEY NOT NULL, primary_color INTEGER NOT NULL,
     secondary_color INTEGER NOT NULL, button_color INTEGER NOT NULL, text_color INTEGER NOT NULL,
     icon_color INTEGER NOT NULL, background_color INTEGER NOT NULL, surface_color INTEGER NOT NULL,
     error_color INTEGER NOT NULL, status INTEGER NOT NULL DEFAULT 1,
     created_at TEXT NOT NULL, updated_at TEXT NOT NULL)''',
];

void main() {
  initTestDatabaseFactory();

  test('una base v8 con datos se actualiza a la versión actual sin perder nada', () async {
    final dir = await Directory.systemTemp.createTemp('lc_gym_migration');
    final path = p.join(dir.path, 'v8.db');
    const now = '2026-12-20T10:00:00.000';

    // 1. Crear una base v8 con un ejercicio y una serie.
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 8,
        onCreate: (db, _) async {
          for (final sql in _v8Schema) {
            await db.execute(sql);
          }
          await db.insert('exercise', {
            'id': 'ex1', 'name': 'Prensa', 'max_weight': 120.0, 'status': 1,
            'created_at': now, 'updated_at': now,
          });
          await db.insert('user_exercise', {
            'id': 's1', 'user_id': 'u1', 'exercise_id': 'ex1',
            'date': '2026-12-20T00:00:00.000', 'time': '00:00:40',
            'weight': 120.0, 'repetitions': 8, 'status': 1,
            'created_at': now, 'updated_at': now,
          });
        },
      ),
    );
    await old.close();

    // 2. Abrirla con la app actual (dispara onUpgrade 8 → actual).
    await DatabaseHelper.resetForTests(path);
    final db = await DatabaseHelper.instance.database;
    expect(await db.getVersion(), DatabaseConstants.databaseVersion);

    // 3. Los datos siguen ahí y se leen con las columnas nuevas vacías.
    final exercise = await ExerciseRepositoryImpl().getById('ex1');
    expect(exercise, isNotNull);
    expect(exercise!.maxWeight, 120);
    expect(exercise.muscleGroupId, isNull);
    final summary = await UserExerciseRepositoryImpl().getSummaryByExercise('ex1');
    expect(summary.seriesCount, 1);

    // 4. Tablas e índices nuevos existen y el catálogo está cargado.
    final tables = (await db.rawQuery("SELECT name FROM sqlite_master WHERE type IN ('table','index')"))
        .map((r) => r['name'])
        .toSet();
    expect(tables, containsAll([
      'app_setting', 'muscle_group', 'equipment', 'exercise_template', 'gym_attendance',
      'idx_user_exercise_user_date', 'idx_user_exercise_exercise_date',
    ]));
    final groups = await db.rawQuery('SELECT COUNT(*) AS n FROM muscle_group');
    expect(groups.first['n'] as int, greaterThan(0));

    await DatabaseHelper.resetForTests(inMemoryDatabasePath);
    await dir.delete(recursive: true);
  });
}
