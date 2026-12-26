import 'package:uuid/uuid.dart';
import '../../../domain/entities/equipment.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/value_objects/text_normalizer.dart';

class AddCustomEquipmentUseCase {
  final CatalogRepository _repository;
  final Uuid _uuid = const Uuid();

  AddCustomEquipmentUseCase(this._repository);

  /// Guarda una máquina/equipo escrito por el usuario. Si ya existe uno con
  /// el mismo nombre (sin importar mayúsculas ni tildes) devuelve ese.
  Future<Equipment> execute(
    String name, {
    EquipmentType type = EquipmentType.other,
    String? muscleGroupId,
  }) async {
    final clean = name.trim();
    final key = TextNormalizer.normalize(clean);
    final existing = await _repository.getEquipment();
    for (final item in existing) {
      if (TextNormalizer.normalize(item.name) == key) return item;
    }

    final now = DateTime.now();
    final equipment = Equipment(
      id: _uuid.v4(),
      name: clean,
      type: type,
      muscleGroupId: muscleGroupId,
      isCustom: true,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createEquipment(equipment);
    return equipment;
  }
}
