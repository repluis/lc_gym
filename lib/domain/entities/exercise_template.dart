/// Ejercicio sugerido del catálogo (nombre + grupo + equipo).
/// Al crear un ejercicio desde una plantilla se autocompletan grupo y equipo.
class ExerciseTemplate {
  final String id;
  final String name;
  final String? muscleGroupId;
  final String? equipmentId;
  final bool isCustom;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ExerciseTemplate({
    required this.id,
    required this.name,
    this.muscleGroupId,
    this.equipmentId,
    this.isCustom = false,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });
}
