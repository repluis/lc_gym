import '../entities/equipment.dart';
import '../entities/exercise_template.dart';
import '../entities/muscle_group.dart';

/// Catálogo de grupos musculares, máquinas/equipos y ejercicios sugeridos.
/// Las listas devuelven solo elementos activos: personalizados primero,
/// luego por orden del catálogo base.
abstract class CatalogRepository {
  Future<List<MuscleGroup>> getMuscleGroups();
  Future<List<Equipment>> getEquipment();
  Future<List<ExerciseTemplate>> getTemplates();

  Future<void> createMuscleGroup(MuscleGroup group);
  Future<void> createEquipment(Equipment equipment);
  Future<void> createTemplate(ExerciseTemplate template);

  /// Borrado lógico. Solo afecta elementos personalizados (`is_custom = 1`);
  /// los del catálogo base no se pueden borrar. Devuelve true si se borró.
  Future<bool> deleteCustomMuscleGroup(String id);
  Future<bool> deleteCustomEquipment(String id);
  Future<bool> deleteCustomTemplate(String id);
}
