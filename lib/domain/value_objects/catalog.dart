import '../entities/equipment.dart';
import '../entities/exercise_template.dart';
import '../entities/muscle_group.dart';

/// Catálogo completo cargado de una vez, con búsquedas por id.
/// Cada lista viene con los personalizados primero y luego el orden base.
class Catalog {
  final List<MuscleGroup> muscleGroups;
  final List<Equipment> equipment;
  final List<ExerciseTemplate> templates;

  late final Map<String, MuscleGroup> _groupsById = {
    for (final g in muscleGroups) g.id: g,
  };
  late final Map<String, Equipment> _equipmentById = {
    for (final e in equipment) e.id: e,
  };

  Catalog({
    required this.muscleGroups,
    required this.equipment,
    required this.templates,
  });

  static final Catalog empty = Catalog(muscleGroups: [], equipment: [], templates: []);

  MuscleGroup? groupById(String? id) => id == null ? null : _groupsById[id];
  Equipment? equipmentById(String? id) => id == null ? null : _equipmentById[id];

  /// "Cuádriceps · Prensa de piernas 45°" (omite lo que falte).
  String describe({String? muscleGroupId, String? equipmentId}) {
    return [
      groupById(muscleGroupId)?.name,
      equipmentById(equipmentId)?.name,
    ].whereType<String>().join(' · ');
  }
}
