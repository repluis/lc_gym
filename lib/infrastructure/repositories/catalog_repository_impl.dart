import '../../domain/entities/equipment.dart';
import '../../domain/entities/exercise_template.dart';
import '../../domain/entities/muscle_group.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

typedef _Db = DatabaseConstants;

class CatalogRepositoryImpl implements CatalogRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _active = '${_Db.columnStatus} = ${_Db.statusActive}';
  static const String _order =
      '${_Db.columnIsCustom} DESC, ${_Db.columnSortOrder} ASC, ${_Db.columnName} COLLATE NOCASE ASC';

  // ---------- Lectura ----------

  @override
  Future<List<MuscleGroup>> getMuscleGroups() async {
    final rows = await _query(_Db.tableMuscleGroup);
    return rows
        .map((m) => MuscleGroup(
              id: m[_Db.columnId] as String,
              name: m[_Db.columnName] as String,
              isCustom: m[_Db.columnIsCustom] == 1,
              sortOrder: m[_Db.columnSortOrder] as int,
              createdAt: DateTime.parse(m[_Db.columnCreatedAt] as String),
              updatedAt: DateTime.parse(m[_Db.columnUpdatedAt] as String),
            ))
        .toList();
  }

  @override
  Future<List<Equipment>> getEquipment() async {
    final rows = await _query(_Db.tableEquipment);
    return rows
        .map((m) => Equipment(
              id: m[_Db.columnId] as String,
              name: m[_Db.columnName] as String,
              type: EquipmentType.fromStorage(m[_Db.columnType] as String?),
              muscleGroupId: m[_Db.columnMuscleGroupId] as String?,
              isCustom: m[_Db.columnIsCustom] == 1,
              sortOrder: m[_Db.columnSortOrder] as int,
              createdAt: DateTime.parse(m[_Db.columnCreatedAt] as String),
              updatedAt: DateTime.parse(m[_Db.columnUpdatedAt] as String),
            ))
        .toList();
  }

  @override
  Future<List<ExerciseTemplate>> getTemplates() async {
    final rows = await _query(_Db.tableExerciseTemplate);
    return rows
        .map((m) => ExerciseTemplate(
              id: m[_Db.columnId] as String,
              name: m[_Db.columnName] as String,
              muscleGroupId: m[_Db.columnMuscleGroupId] as String?,
              equipmentId: m[_Db.columnEquipmentId] as String?,
              isCustom: m[_Db.columnIsCustom] == 1,
              sortOrder: m[_Db.columnSortOrder] as int,
              createdAt: DateTime.parse(m[_Db.columnCreatedAt] as String),
              updatedAt: DateTime.parse(m[_Db.columnUpdatedAt] as String),
            ))
        .toList();
  }

  Future<List<Map<String, Object?>>> _query(String table) async {
    final db = await _dbHelper.database;
    return db.query(table, where: _active, orderBy: _order);
  }

  // ---------- Creación (elementos personalizados) ----------

  @override
  Future<void> createMuscleGroup(MuscleGroup group) => _insert(_Db.tableMuscleGroup, {
        _Db.columnId: group.id,
        _Db.columnName: group.name,
        _Db.columnIsCustom: group.isCustom ? 1 : 0,
        _Db.columnSortOrder: group.sortOrder,
        _Db.columnCreatedAt: group.createdAt.toIso8601String(),
        _Db.columnUpdatedAt: group.updatedAt.toIso8601String(),
      });

  @override
  Future<void> createEquipment(Equipment equipment) => _insert(_Db.tableEquipment, {
        _Db.columnId: equipment.id,
        _Db.columnName: equipment.name,
        _Db.columnType: equipment.type.storage,
        _Db.columnMuscleGroupId: equipment.muscleGroupId,
        _Db.columnIsCustom: equipment.isCustom ? 1 : 0,
        _Db.columnSortOrder: equipment.sortOrder,
        _Db.columnCreatedAt: equipment.createdAt.toIso8601String(),
        _Db.columnUpdatedAt: equipment.updatedAt.toIso8601String(),
      });

  @override
  Future<void> createTemplate(ExerciseTemplate template) =>
      _insert(_Db.tableExerciseTemplate, {
        _Db.columnId: template.id,
        _Db.columnName: template.name,
        _Db.columnMuscleGroupId: template.muscleGroupId,
        _Db.columnEquipmentId: template.equipmentId,
        _Db.columnIsCustom: template.isCustom ? 1 : 0,
        _Db.columnSortOrder: template.sortOrder,
        _Db.columnCreatedAt: template.createdAt.toIso8601String(),
        _Db.columnUpdatedAt: template.updatedAt.toIso8601String(),
      });

  Future<void> _insert(String table, Map<String, Object?> row) async {
    final db = await _dbHelper.database;
    await db.insert(table, {...row, _Db.columnStatus: _Db.statusActive});
  }

  // ---------- Borrado lógico (solo personalizados) ----------

  @override
  Future<bool> deleteCustomMuscleGroup(String id) => _deleteCustom(_Db.tableMuscleGroup, id);

  @override
  Future<bool> deleteCustomEquipment(String id) => _deleteCustom(_Db.tableEquipment, id);

  @override
  Future<bool> deleteCustomTemplate(String id) => _deleteCustom(_Db.tableExerciseTemplate, id);

  Future<bool> _deleteCustom(String table, String id) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      table,
      {
        _Db.columnStatus: _Db.statusDeleted,
        _Db.columnUpdatedAt: DateTime.now().toIso8601String(),
      },
      where: '${_Db.columnId} = ? AND ${_Db.columnIsCustom} = 1',
      whereArgs: [id],
    );
    return count > 0;
  }
}
