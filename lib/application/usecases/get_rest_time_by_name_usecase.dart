import '../../domain/entities/rest_time.dart';
import '../../domain/repositories/rest_time_repository.dart';

class GetRestTimeByNameUseCase {
  final RestTimeRepository _repository;

  GetRestTimeByNameUseCase(this._repository);

  Future<RestTime?> execute(String name) async {
    return await _repository.getByName(name);
  }
}

