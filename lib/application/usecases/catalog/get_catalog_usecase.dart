import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/value_objects/catalog.dart';

class GetCatalogUseCase {
  final CatalogRepository _repository;

  GetCatalogUseCase(this._repository);

  /// Carga grupos musculares, equipos y ejercicios sugeridos de una vez.
  Future<Catalog> execute() async {
    final (groups, equipment, templates) = await (
      _repository.getMuscleGroups(),
      _repository.getEquipment(),
      _repository.getTemplates(),
    ).wait;
    return Catalog(muscleGroups: groups, equipment: equipment, templates: templates);
  }
}
