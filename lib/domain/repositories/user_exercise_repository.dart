import '../entities/user_exercise.dart';

abstract class UserExerciseRepository {
  Future<String> create(UserExercise userExercise);
  Future<UserExercise?> getById(String id);
  Future<List<UserExercise>> getAll();
  Future<List<UserExercise>> getByUserId(String userId);
  Future<List<UserExercise>> getByExerciseId(String exerciseId);
  Future<List<UserExercise>> getTodayByUserAndExercise(String userId, String exerciseId);
  Future<bool> update(UserExercise userExercise);
  Future<bool> delete(String id);
}

