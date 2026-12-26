import 'package:gym_rep_app/infrastructure/database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Inicializa sqflite para tests de escritorio (una vez por archivo).
void initTestDatabaseFactory() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Base de datos nueva y vacía en memoria (llamar en `setUp`).
Future<void> resetTestDatabase() async {
  await DatabaseHelper.resetForTests(inMemoryDatabasePath);
  await DatabaseHelper.instance.database;
}
