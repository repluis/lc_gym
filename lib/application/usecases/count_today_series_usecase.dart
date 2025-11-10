import '../../domain/repositories/user_exercise_repository.dart';

class CountTodaySeriesUseCase {
  final UserExerciseRepository _repository;

  CountTodaySeriesUseCase(this._repository);

  Future<int> execute(String userId, String exerciseId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Obtener todas las series del usuario para este ejercicio
    final userExercises = await _repository.getByUserId(userId);
    
    // Filtrar por ejercicio y fecha de hoy
    final todaySeries = userExercises.where((ue) {
      final exerciseDate = DateTime(
        ue.date.year,
        ue.date.month,
        ue.date.day,
      );
      return ue.exerciseId == exerciseId && 
             exerciseDate.isAtSameMomentAs(today);
    }).toList();
    
    return todaySeries.length;
  }
}

