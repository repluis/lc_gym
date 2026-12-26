import '../../domain/entities/rest_time.dart';

/// Constantes para nombres de tablas y columnas de la base de datos.
/// Todos los repositorios deben usar estas constantes (ver ARQUITECTURA.md §4).
class DatabaseConstants {
  static const String databaseName = 'gym_rep_db.db';
  static const int databaseVersion = 10;

  // Nombres de tablas
  static const String tableUser = 'usuario';
  static const String tableExercise = 'exercise';
  static const String tableUserExercise = 'user_exercise';
  static const String tableRestTime = 'rest_time';
  static const String tableExerciseSchedule = 'exercise_schedule';
  static const String tableThemeConfig = 'theme_config'; // en desuso desde v9
  static const String tableAppSetting = 'app_setting';
  static const String tableMuscleGroup = 'muscle_group';
  static const String tableEquipment = 'equipment';
  static const String tableExerciseTemplate = 'exercise_template';
  static const String tableGymAttendance = 'gym_attendance';

  // Columnas comunes (presentes en todas las tablas)
  static const String columnId = 'id';
  static const String columnStatus = 'status';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  // Valores de status
  static const int statusActive = 1;
  static const int statusDeleted = 0;
  // La tabla usuario guarda status como TEXT ('true' / 'false')
  static const String userStatusActive = 'true';
  static const String userStatusDeleted = 'false';

  // Columnas de tabla usuario
  static const String columnFirstName = 'first_name';
  static const String columnLastName = 'last_name';
  static const String columnEmail = 'email';
  static const String columnPassword = 'password';
  static const String columnPhone = 'phone';
  static const String columnAddress = 'address';

  // Columnas de tabla exercise
  static const String columnName = 'name';
  static const String columnMinRepetitions = 'min_repetitions';
  static const String columnMaxRepetitions = 'max_repetitions';
  static const String columnInitialWeight = 'initial_weight';
  static const String columnMaxWeight = 'max_weight';
  static const String columnGoal = 'goal';
  static const String columnMuscleGroupId = 'muscle_group_id'; // v10
  static const String columnEquipmentId = 'equipment_id'; // v10
  static const String columnTemplateId = 'template_id'; // v10

  // Columnas de catálogo (muscle_group, equipment, exercise_template)
  static const String columnIsCustom = 'is_custom';
  static const String columnSortOrder = 'sort_order';
  static const String columnType = 'type';

  // Columnas de gym_attendance / user_exercise
  static const String columnNote = 'note';

  // Columnas de tabla user_exercise
  static const String columnUserId = 'user_id';
  static const String columnExerciseId = 'exercise_id';
  static const String columnDate = 'date';
  static const String columnTime = 'time';
  static const String columnWeight = 'weight';
  static const String columnRepetitions = 'repetitions';

  // Columnas de tabla rest_time
  static const String columnHours = 'hours';
  static const String columnMinutes = 'minutes';
  static const String columnSeconds = 'seconds';

  // Columnas de tabla exercise_schedule
  static const String columnDayOfWeek = 'day_of_week';

  // Columnas de tabla app_setting
  static const String columnKey = 'key';
  static const String columnValue = 'value';

  // Nombre del registro de descanso entre series
  static const String restBetweenSeriesName = RestTime.betweenSeriesName;
}
