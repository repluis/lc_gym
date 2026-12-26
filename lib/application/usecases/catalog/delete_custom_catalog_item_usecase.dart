import '../../../domain/repositories/catalog_repository.dart';

enum CatalogItemKind { muscleGroup, equipment, template }

class DeleteCustomCatalogItemUseCase {
  final CatalogRepository _repository;

  DeleteCustomCatalogItemUseCase(this._repository);

  /// Borrado lógico de un elemento personalizado. Los del catálogo base no
  /// se borran (devuelve false). Los ejercicios que lo usan no cambian.
  Future<bool> execute(CatalogItemKind kind, String id) {
    return switch (kind) {
      CatalogItemKind.muscleGroup => _repository.deleteCustomMuscleGroup(id),
      CatalogItemKind.equipment => _repository.deleteCustomEquipment(id),
      CatalogItemKind.template => _repository.deleteCustomTemplate(id),
    };
  }
}
