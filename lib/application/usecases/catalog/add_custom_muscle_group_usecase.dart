import 'package:uuid/uuid.dart';
import '../../../domain/entities/muscle_group.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/value_objects/text_normalizer.dart';

class AddCustomMuscleGroupUseCase {
  final CatalogRepository _repository;
  final Uuid _uuid = const Uuid();

  AddCustomMuscleGroupUseCase(this._repository);

  /// Guarda un grupo escrito por el usuario. Si ya existe uno con el mismo
  /// nombre (sin importar mayúsculas ni tildes) devuelve ese.
  Future<MuscleGroup> execute(String name) async {
    final clean = name.trim();
    final key = TextNormalizer.normalize(clean);
    final existing = await _repository.getMuscleGroups();
    for (final group in existing) {
      if (TextNormalizer.normalize(group.name) == key) return group;
    }

    final now = DateTime.now();
    final group = MuscleGroup(
      id: _uuid.v4(),
      name: clean,
      isCustom: true,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createMuscleGroup(group);
    return group;
  }
}
