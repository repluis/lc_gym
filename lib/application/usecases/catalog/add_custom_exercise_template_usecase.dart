import 'package:uuid/uuid.dart';
import '../../../domain/entities/exercise_template.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/value_objects/text_normalizer.dart';

class AddCustomExerciseTemplateUseCase {
  final CatalogRepository _repository;
  final Uuid _uuid = const Uuid();

  AddCustomExerciseTemplateUseCase(this._repository);

  /// Guarda un nombre de ejercicio escrito por el usuario para que aparezca
  /// en el catálogo la próxima vez. Si ya existe, devuelve el existente.
  Future<ExerciseTemplate> execute(
    String name, {
    String? muscleGroupId,
    String? equipmentId,
  }) async {
    final clean = name.trim();
    final key = TextNormalizer.normalize(clean);
    final existing = await _repository.getTemplates();
    for (final template in existing) {
      if (TextNormalizer.normalize(template.name) == key) return template;
    }

    final now = DateTime.now();
    final template = ExerciseTemplate(
      id: _uuid.v4(),
      name: clean,
      muscleGroupId: muscleGroupId,
      equipmentId: equipmentId,
      isCustom: true,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createTemplate(template);
    return template;
  }
}
