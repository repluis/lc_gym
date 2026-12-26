/// Grupo muscular (Pecho, Espalda...). Los del catálogo base tienen
/// `isCustom = false`; los que escribe el usuario, `true`.
class MuscleGroup {
  final String id;
  final String name;
  final bool isCustom;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MuscleGroup({
    required this.id,
    required this.name,
    this.isCustom = false,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });
}
