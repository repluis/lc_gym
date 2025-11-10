import '../../domain/entities/rest_time.dart';
import '../../domain/repositories/rest_time_repository.dart';

class UpdateRestTimeUseCase {
  final RestTimeRepository _repository;

  UpdateRestTimeUseCase(this._repository);

  Future<bool> execute(RestTime restTime) async {
    final updatedRestTime = restTime.copyWith(
      updatedAt: DateTime.now(),
    );
    return await _repository.update(updatedRestTime);
  }
}

