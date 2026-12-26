import '../application/usecases/add_exercise_to_schedule_usecase.dart';
import '../application/usecases/check_users_exist_usecase.dart';
import '../application/usecases/count_today_series_usecase.dart';
import '../application/usecases/create_exercise_usecase.dart';
import '../application/usecases/create_user_exercise_usecase.dart';
import '../application/usecases/create_user_usecase.dart';
import '../application/usecases/delete_exercise_usecase.dart';
import '../application/usecases/delete_series_usecase.dart';
import '../application/usecases/get_all_exercises_usecase.dart';
import '../application/usecases/get_deleted_exercises_usecase.dart';
import '../application/usecases/get_first_user_usecase.dart';
import '../application/usecases/get_rest_time_by_name_usecase.dart';
import '../application/usecases/get_scheduled_exercise_ids_usecase.dart';
import '../application/usecases/get_theme_mode_usecase.dart';
import '../application/usecases/get_today_scheduled_exercises_usecase.dart';
import '../application/usecases/get_today_series_usecase.dart';
import '../application/usecases/recalculate_exercise_stats_usecase.dart';
import '../application/usecases/remove_exercise_from_schedule_usecase.dart';
import '../application/usecases/restore_exercise_usecase.dart';
import '../application/usecases/save_theme_mode_usecase.dart';
import '../application/usecases/update_exercise_usecase.dart';
import '../application/usecases/update_rest_time_usecase.dart';
import '../application/usecases/update_series_usecase.dart';
import '../application/usecases/update_user_usecase.dart';
import '../domain/repositories/app_setting_repository.dart';
import '../domain/repositories/exercise_repository.dart';
import '../domain/repositories/exercise_schedule_repository.dart';
import '../domain/repositories/rest_time_repository.dart';
import '../domain/repositories/user_exercise_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../infrastructure/repositories/app_setting_repository_impl.dart';
import '../infrastructure/repositories/exercise_repository_impl.dart';
import '../infrastructure/repositories/exercise_schedule_repository_impl.dart';
import '../infrastructure/repositories/rest_time_repository_impl.dart';
import '../infrastructure/repositories/user_exercise_repository_impl.dart';
import '../infrastructure/repositories/user_repository_impl.dart';
import '../presentation/theme/theme_controller.dart';

/// Raíz de composición: único lugar que crea repositorios y casos de uso
/// (ARQUITECTURA.md §1, regla 3). Las pantallas solo reciben casos de uso.
class AppDependencies {
  // Repositorios (privados: las pantallas no deben usarlos)
  final UserRepository _userRepository = UserRepositoryImpl();
  final ExerciseRepository _exerciseRepository = ExerciseRepositoryImpl();
  final UserExerciseRepository _userExerciseRepository = UserExerciseRepositoryImpl();
  final RestTimeRepository _restTimeRepository = RestTimeRepositoryImpl();
  final ExerciseScheduleRepository _scheduleRepository = ExerciseScheduleRepositoryImpl();
  final AppSettingRepository _appSettingRepository = AppSettingRepositoryImpl();

  // Usuario
  late final checkUsersExist = CheckUsersExistUseCase(_userRepository);
  late final createUser = CreateUserUseCase(_userRepository);
  late final getFirstUser = GetFirstUserUseCase(_userRepository);
  late final updateUser = UpdateUserUseCase(_userRepository);

  // Ejercicios
  late final createExercise = CreateExerciseUseCase(_exerciseRepository);
  late final getAllExercises = GetAllExercisesUseCase(_exerciseRepository);
  late final updateExercise = UpdateExerciseUseCase(_exerciseRepository);
  late final deleteExercise = DeleteExerciseUseCase(_exerciseRepository);
  late final getDeletedExercises = GetDeletedExercisesUseCase(_exerciseRepository);
  late final restoreExercise = RestoreExerciseUseCase(_exerciseRepository);

  // Series
  late final createUserExercise =
      CreateUserExerciseUseCase(_userExerciseRepository, _exerciseRepository);
  late final countTodaySeries = CountTodaySeriesUseCase(_userExerciseRepository);
  late final getTodaySeries = GetTodaySeriesUseCase(_userExerciseRepository);
  late final _recalculateExerciseStats =
      RecalculateExerciseStatsUseCase(_userExerciseRepository, _exerciseRepository);
  late final updateSeries =
      UpdateSeriesUseCase(_userExerciseRepository, _recalculateExerciseStats);
  late final deleteSeries =
      DeleteSeriesUseCase(_userExerciseRepository, _recalculateExerciseStats);

  // Programación semanal
  late final getTodayScheduledExercises =
      GetTodayScheduledExercisesUseCase(_scheduleRepository, _exerciseRepository);
  late final getScheduledExerciseIds = GetScheduledExerciseIdsUseCase(_scheduleRepository);
  late final addExerciseToSchedule = AddExerciseToScheduleUseCase(_scheduleRepository);
  late final removeExerciseFromSchedule =
      RemoveExerciseFromScheduleUseCase(_scheduleRepository);

  // Descanso
  late final getRestTimeByName = GetRestTimeByNameUseCase(_restTimeRepository);
  late final updateRestTime = UpdateRestTimeUseCase(_restTimeRepository);

  // Apariencia
  late final themeController = ThemeController(
    GetThemeModeUseCase(_appSettingRepository),
    SaveThemeModeUseCase(_appSettingRepository),
  );
}
