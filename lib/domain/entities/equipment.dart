/// Tipo de máquina o equipo. [storage] es el valor guardado en la BD.
enum EquipmentType {
  machine('maquina'),
  cable('polea'),
  freeWeight('peso_libre'),
  bodyweight('peso_corporal'),
  cardio('cardio'),
  other('otro');

  final String storage;

  const EquipmentType(this.storage);

  static EquipmentType fromStorage(String? value) => EquipmentType.values
      .firstWhere((t) => t.storage == value, orElse: () => EquipmentType.other);
}

/// Máquina o equipo del gimnasio.
class Equipment {
  final String id;
  final String name;
  final EquipmentType type;
  final String? muscleGroupId; // grupo principal sugerido
  final bool isCustom;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Equipment({
    required this.id,
    required this.name,
    required this.type,
    this.muscleGroupId,
    this.isCustom = false,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });
}
